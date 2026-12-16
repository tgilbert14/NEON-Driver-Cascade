# ===========================================================================
# Repository/data contract tests for the complete cascade artifact family.
# These are intentionally dependency-light and fail on the first broken
# invariant. They never switch to a machine-specific checkout.
# ===========================================================================
setwd_repo_root <- function() {
  if (file.exists("global.R")) return(invisible(normalizePath(".", winslash = "/")))
  arg <- grep("^--file=", commandArgs(trailingOnly = FALSE), value = TRUE)
  if (length(arg)) {
    script <- normalizePath(sub("^--file=", "", arg[1]), winslash = "/", mustWork = TRUE)
    root <- dirname(dirname(script))
    if (file.exists(file.path(root, "global.R"))) {
      setwd(root)
      return(invisible(root))
    }
  }
  stop("cannot locate repository root (global.R)", call. = FALSE)
}
ROOT <- setwd_repo_root()

suppressPackageStartupMessages(library(dplyr))
eval(parse(file = "R/cascade_helpers.R", encoding = "UTF-8", keep.source = FALSE), envir = .GlobalEnv)
eval(parse(file = "R/site_metadata.R", encoding = "UTF-8", keep.source = FALSE), envir = .GlobalEnv)
eval(parse(file = "R/source_adapters.R", encoding = "UTF-8", keep.source = FALSE), envir = .GlobalEnv)

ok <- function(label, detail = "OK") cat(sprintf("[PASS] %-55s %s\n", label, detail))
fail <- function(label, detail = "")
  stop(sprintf("[FAIL] %s%s", label, if (nzchar(detail)) paste0(": ", detail) else ""), call. = FALSE)
check <- function(value, label, detail = "") {
  if (!isTRUE(value)) fail(label, detail)
  ok(label, detail)
  invisible(TRUE)
}
check_cols <- function(x, cols, label) {
  missing <- setdiff(cols, names(x))
  check(!length(missing), label,
        if (length(missing)) paste("missing", paste(missing, collapse = ", ")) else sprintf("%d columns", length(cols)))
}
is_integerish <- function(x) all(is.na(x) | (is.finite(x) & x == floor(x)))
same_num <- function(a, b, tolerance = 1e-10) {
  length(a) == length(b) && all((is.na(a) & is.na(b)) |
    (is.finite(a) & is.finite(b) & abs(a - b) <= tolerance))
}

# Independent fruiting oracle. This is deliberately test-owned: production
# builders are never sourced, and raw sibling overlays are treated as inert data.
# Weather no longer comes from these overlays (it comes from data/climate.rds and
# is checked by the weather oracle below); only the opportunistic fruiting peak
# and its two support counts are read from them.
oracle_fruiting_bundle <- function(e, site = "TEST", min_year = -Inf, max_year = Inf) {
  required <- c("fruiting_pct", "fruiting_pct_n")
  missing <- setdiff(required, names(e))
  if (length(missing) || !any(c("date", "ym") %in% names(e)))
    stop(sprintf("fruiting fixture lacks required field(s): %s",
                 paste(c(missing,
                         if (!any(c("date", "ym") %in% names(e))) "date/ym"),
                       collapse = ", ")), call. = FALSE)
  e$.date <- as.Date(if ("date" %in% names(e)) e$date else paste0(e$ym, "-01"))
  e$year <- suppressWarnings(as.integer(format(e$.date, "%Y")))
  e$month <- suppressWarnings(as.integer(format(e$.date, "%m")))
  e <- e[is.finite(e$year) & is.finite(e$month) &
           e$year >= min_year & e$year <= max_year, , drop = FALSE]
  if (!nrow(e)) return(NULL)
  if (anyDuplicated(paste(e$year, e$month, sep = "-")))
    stop("fruiting fixture has duplicate year-month rows", call. = FALSE)
  rows <- lapply(split(e, e$year), function(y) {
    eligible <- is.finite(y$fruiting_pct) & is.finite(y$fruiting_pct_n) &
      y$fruiting_pct_n >= 5
    peak <- if (any(eligible)) max(y$fruiting_pct[eligible]) else NA_real_
    data.frame(
      site = site, year = y$year[1],
      fruiting_n_eligible_months = sum(eligible),
      fruiting_peak_n_individuals = if (any(eligible))
        min(y$fruiting_pct_n[eligible & y$fruiting_pct == peak]) else NA_real_,
      fruiting_pct = peak, stringsAsFactors = FALSE)
  })
  out <- do.call(rbind, rows)
  out <- out[order(out$year), , drop = FALSE]
  rownames(out) <- NULL
  out
}

# Synthetic fixtures make every branch non-vacuous: a qualifying month, a tie at
# the peak, a year in which no month reaches five individuals, and the cutoff.
fruit_fixture <- expand.grid(year = 2019:2021, month = 1:12, KEEP.OUT.ATTRS = FALSE)
fruit_fixture$date <- as.Date(sprintf("%04d-%02d-01", fruit_fixture$year, fruit_fixture$month))
fruit_fixture$fruiting_pct <- ifelse(fruit_fixture$month == 6, 70, 99)
fruit_fixture$fruiting_pct_n <- ifelse(fruit_fixture$month == 6, 5L, 4L)
fruit_tie <- fruit_fixture$year == 2020 & fruit_fixture$month == 7
fruit_fixture$fruiting_pct[fruit_tie] <- 70
fruit_fixture$fruiting_pct_n[fruit_tie] <- 7L
fruit_fixture$fruiting_pct_n[fruit_fixture$year == 2020 & fruit_fixture$month == 6] <- 9L
fruit_fixture$fruiting_pct_n[fruit_fixture$year == 2021] <- 4L
fruit_oracle <- oracle_fruiting_bundle(fruit_fixture)
fruit_row <- function(year) fruit_oracle[fruit_oracle$year == year, , drop = FALSE]
check(nrow(fruit_oracle) == 3L && fruit_row(2019)$fruiting_pct == 70 &&
        fruit_row(2019)$fruiting_n_eligible_months == 1L &&
        fruit_row(2019)$fruiting_peak_n_individuals == 5L,
      "fruiting oracle keeps the peak among months with five or more individuals")
check(fruit_row(2020)$fruiting_pct == 70 && fruit_row(2020)$fruiting_n_eligible_months == 2L &&
        fruit_row(2020)$fruiting_peak_n_individuals == 7L,
      "fruiting oracle reports the smaller support among months tied at the peak")
check(is.na(fruit_row(2021)$fruiting_pct) && fruit_row(2021)$fruiting_n_eligible_months == 0L &&
        is.na(fruit_row(2021)$fruiting_peak_n_individuals),
      "fruiting oracle gives no peak when no month reaches five individuals")
check(identical(oracle_fruiting_bundle(fruit_fixture, min_year = 2020, max_year = 2020)$year, 2020L),
      "fruiting oracle applies the year cutoff")

# Independent weather oracle. The Atlas takes every weather window from the suite
# climate bundle's seasonal table (Daymet). This recomputes each window from the
# bundle's monthly table with test-owned month lists, so a wrong column map, a
# wrong year rule or a stale seasonal table fails here. A window is a sum or a
# mean of whole months; one that starts late in a year belongs to the year in
# which it ends; a window missing a month is NA.
ORACLE_WINDOWS <- list(
  precip          = list(var = "precip_mm", months = 1:12,             stat = "sum"),
  temp            = list(var = "temp_c",    months = 1:12,             stat = "mean"),
  precip_winter   = list(var = "precip_mm", months = c(10:12, 1:3),    stat = "sum"),
  precip_monsoon  = list(var = "precip_mm", months = 7:9,              stat = "sum"),
  temp_spring     = list(var = "temp_c",    months = 3:5,              stat = "mean"),
  precip_cool     = list(var = "precip_mm", months = c(10:12, 1:5),    stat = "sum"),
  precip_gs       = list(var = "precip_mm", months = 4:9,              stat = "sum"),
  temp_summer     = list(var = "temp_c",    months = 6:8,              stat = "mean"),
  precip_wet_trop = list(var = "precip_mm", months = 8:11,             stat = "sum"))
oracle_window <- function(monthly_site, var, months, stat) {
  last <- months[length(months)]
  carried <- months[months > last]          # October to December of an October to March window
  x <- monthly_site[monthly_site$month %in% months, , drop = FALSE]
  if (!nrow(x)) return(data.frame(year = integer(), value = numeric()))
  end_year <- ifelse(x$month %in% carried, x$year + 1L, x$year)
  f <- if (identical(stat, "sum")) sum else mean
  v <- tapply(x[[var]], end_year, function(z)
    if (length(z) == length(months) && all(is.finite(z))) f(z) else NA_real_)
  data.frame(year = as.integer(names(v)), value = as.numeric(v))
}
# Day of a 365-day year to its month, and the three months that end in a month.
ORACLE_MONTH_DAYS <- c(31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31)
oracle_month_of_day <- function(doy)
  findInterval(min(max(round(doy), 1), 365), c(0, cumsum(ORACLE_MONTH_DAYS)), left.open = TRUE)
oracle_three_months_to <- function(k) {
  m <- c(k - 2L, k - 1L, k)
  m[m < 1L] <- m[m < 1L] + 12L
  as.integer(m)
}

# Hand arithmetic on a three-year fixture: precipitation is the month number plus
# 100 for each year after 2001, temperature is the month number.
window_fixture <- expand.grid(month = 1:12, year = 2001:2003, KEEP.OUT.ATTRS = FALSE)
window_fixture$precip_mm <- window_fixture$month + 100 * (window_fixture$year - 2001)
window_fixture$temp_c <- window_fixture$month
window_value <- function(key, year, data = window_fixture) {
  w <- ORACLE_WINDOWS[[key]]
  o <- oracle_window(data, w$var, w$months, w$stat)
  o$value[o$year == year]
}
check(window_value("precip", 2001) == 78 && window_value("precip_monsoon", 2002) == 324 &&
        window_value("precip_gs", 2003) == 1239 && window_value("temp", 2002) == 6.5 &&
        window_value("temp_spring", 2003) == 4 && window_value("temp_summer", 2001) == 7 &&
        window_value("precip_wet_trop", 2002) == 438,
      "weather oracle sums and averages whole calendar windows (hand arithmetic)")
check(is.na(window_value("precip_winter", 2001)) && window_value("precip_winter", 2002) == 339 &&
        is.na(window_value("precip_cool", 2001)) && window_value("precip_cool", 2002) == 548 &&
        is.na(window_value("precip_winter", 2004)),
      "weather oracle credits October to December to the year the window ends; a window cut short at either end is NA")
check(is.na(window_value("precip_monsoon", 2002,
                         window_fixture[!(window_fixture$year == 2002 & window_fixture$month == 8), ])),
      "weather oracle leaves a window with a missing month NA")
check(identical(vapply(c(1, 31, 32, 59, 60, 62.4, 151, 152, 365, 400), oracle_month_of_day, numeric(1)),
                c(1, 1, 2, 2, 3, 3, 5, 6, 12, 12)) &&
        identical(oracle_three_months_to(3L), 1:3) && identical(oracle_three_months_to(1L), c(11L, 12L, 1L)) &&
        identical(oracle_three_months_to(2L), c(12L, 1L, 2L)),
      "pre-season oracle maps a day of year to its month and takes that month and the two before")
preseason_fixture <- oracle_window(window_fixture, "temp_c", c(12L, 1L, 2L), "mean")
check(is.na(preseason_fixture$value[preseason_fixture$year == 2001]) &&
        preseason_fixture$value[preseason_fixture$year == 2002] == 5,
      "a pre-season window that starts in December belongs to the year it ends")


# Unit fixtures exercise the reviewed local source adapters themselves.
phen_fixture <- data.frame(
  individualID = c("A", "A", "A", "B", "B", "C", "D"),
  scientificName = c(rep("Species alpha", 3), rep("Species beta", 2),
                     "Species gamma", "Species delta"),
  growthForm = "tree",
  phenophaseName = c(rep(GREENUP[1], 5), "Open flowers", GREENUP[1]),
  year = 2020L,
  status = c("no", "yes", "yes", "yes", "no", "yes", "no"),
  dayOfYear = c(100, 110, 115, 120, 130, 90, 80),
  stringsAsFactors = FALSE)
phen_onset <- cascade_onset(phen_fixture, GREENUP)
phen_a <- phen_onset[phen_onset$individualID == "A", , drop = FALSE]
phen_b <- phen_onset[phen_onset$individualID == "B", , drop = FALSE]
check(nrow(phen_onset) == 2L && phen_a$onset_doy == 105 &&
        identical(phen_a$left_censored, FALSE) && phen_a$first_yes == 110 &&
        phen_b$onset_doy == 120 && identical(phen_b$left_censored, TRUE),
      "local phenology adapter reconstructs bounded and left-censored onset records")

# Order-adversarial phase rows exercise the production collapse used by ann_phe.
# Each group's first row is later than two tied minima; one later tied row is
# censored and another is the widest bounded interval.
phen_tie_fixture <- data.frame(
  individualID = rep(c("CENSORED", "WIDE"), each = 3),
  scientificName = rep(c("Species alpha", "Species beta"), each = 3),
  year = 2020L,
  onset_doy = c(120, 100, 100, 140, 110, 110),
  left_censored = c(FALSE, FALSE, TRUE, FALSE, FALSE, FALSE),
  first_yes = c(122, 110, 100, 142, 115, 125),
  stringsAsFactors = FALSE)
phen_tie_collapsed <- cascade_individual_year_onset(phen_tie_fixture)
phen_tie_censored <- phen_tie_collapsed[
  phen_tie_collapsed$individualID == "CENSORED", , drop = FALSE]
phen_tie_wide <- phen_tie_collapsed[
  phen_tie_collapsed$individualID == "WIDE", , drop = FALSE]
check(nrow(phen_tie_collapsed) == 2L &&
        phen_tie_censored$onset_doy == 100 &&
        identical(phen_tie_censored$left_censored, TRUE) &&
        phen_tie_censored$onset_interval_days == 20 &&
        phen_tie_wide$onset_doy == 110 &&
        identical(phen_tie_wide$left_censored, FALSE) &&
        phen_tie_wide$onset_interval_days == 30,
      paste("production phenology collapse uses all raw tied-minimum phases",
            "independently of input order"))
phen_empty_warnings <- character()
phen_empty_collapse <- withCallingHandlers(
  cascade_individual_year_onset(phen_tie_fixture[0, , drop = FALSE]),
  warning = function(w) {
    phen_empty_warnings <<- c(phen_empty_warnings, conditionMessage(w))
    invokeRestart("muffleWarning")
  })
check(!length(phen_empty_warnings) && !nrow(phen_empty_collapse) &&
        identical(names(phen_empty_collapse),
                  c("individualID", "year", "onset_doy", "left_censored",
                    "scientificName", "onset_interval_days")),
      "zero phase-level rows return a typed empty onset table without warnings")

expect_error <- function(expr) inherits(try(force(expr), silent = TRUE), "try-error")

# ---------------------------------------------------------------------------
# Feeds, contract neon-annual-signals-v1. Small mammals, plants, birds,
# mosquitoes and ground beetles reach the Atlas as the yearly numbers each product
# app publishes in its own data/annual_signals.rds. The Atlas validates a feed and computes none
# of its numbers. These fixtures are built here, so every rule runs without a
# sibling checkout; the real feeds are checked against the bundle further down.
# ---------------------------------------------------------------------------
feed_fixture <- function(product, sites = c("SRER", "HARV"), years = 2018:2022) {
  reg <- CASCADE_FEED_REGISTRY[CASCADE_FEED_REGISTRY$product == product, , drop = FALSE]
  d <- expand.grid(site = sites, year = as.integer(years), signal = reg$feed_signal,
                   KEEP.OUT.ATTRS = FALSE, stringsAsFactors = FALSE)
  d <- d[order(d$site, d$year, d$signal), , drop = FALSE]
  by_site <- reg$unit_by_site[match(d$signal, reg$feed_signal)]
  d$value <- seq_len(nrow(d)) / 10
  d$unit <- ifelse(by_site, paste("units of", d$signal, "at", d$site), paste("units of", d$signal))
  d$effort <- 100 + seq_len(nrow(d))
  d$effort_unit <- paste("effort of", d$signal)
  d$thin <- FALSE
  d$note <- ""
  rownames(d) <- NULL
  attr(d, "contract") <- CASCADE_FEED_CONTRACT
  attr(d, "product") <- unname(CASCADE_FEED_PRODUCTS[[product]])
  attr(d, "release") <- "RELEASE-2026"
  attr(d, "data_through") <- "2022-12"
  attr(d, "thin_rule") <- "A year is thin when its effort is under 100."
  attr(d, "signals") <- stats::setNames(sprintf("One sentence about %s.", reg$feed_signal), reg$feed_signal)
  if ("survey_month" %in% CASCADE_FEED_ATTRS_EXTRA[[product]])
    attr(d, "survey_month") <- stats::setNames(rep(NA_integer_, length(sites)), sites)
  d
}
feed_keep <- function(new, old) {            # a changed copy keeps the feed's attributes
  for (a in setdiff(names(attributes(old)), c("names", "class", "row.names")))
    attr(new, a) <- attr(old, a)
  new
}
feed_names <- names(CASCADE_FEED_PRODUCTS)
feed_clean <- stats::setNames(lapply(feed_names, feed_fixture), feed_names)
check(identical(feed_names, c("mammal", "plant", "bird", "mosq", "beetle", "veg", "water", "inv")) &&
        identical(unname(CASCADE_FEED_PRODUCTS),
                  c("DP1.10072.001", "DP1.10058.001", "DP1.10003.001", "DP1.10043.001",
                    "DP1.10022.001", "DP1.10098.001", "DP1.20093.001", "DP1.20120.001")) &&
        identical(CASCADE_FEED_AND_SITES, "veg") &&
        identical(CASCADE_AQUATIC_PRODUCTS, c("water", "inv")) &&
        identical(CASCADE_FEED_ATTRS_EXTRA, list(plant = "survey_month", inv = "survey_month")) &&
        identical(CASCADE_FEED_CONTRACT, "neon-annual-signals-v1") &&
        identical(CASCADE_FEED_FILE, "data/annual_signals.rds") &&
        identical(names(CASCADE_FEED_COLUMNS),
                  c("site", "year", "signal", "value", "unit", "effort", "effort_unit", "thin", "note")) &&
        all(vapply(feed_names, function(p) !length(cascade_feed_problems(feed_clean[[p]], p)), logical(1))),
      "a well-formed feed passes the contract for each of the eight feed products")

# Which feed signal becomes which Atlas column, and which yearly measure it is tested as,
# is a decision, so it is written out here by hand and the registry must match it.
# Aquatic signals are never a column of the terrestrial analysis table (wide FALSE).
registry_oracle <- data.frame(
  product = c("mammal", "mammal", "plant", "plant", "bird", "bird", "mosq", "mosq", "mosq", "mosq",
              "beetle", "beetle", "veg", "water", "water", "inv", "inv"),
  feed_signal = c("mammal_cpue", "mammal_cpue_pooled", "plant_richness_m2", "plant_intro_pct",
                  "bird_index", "bird_richness_rare", "mosq_activity_night", "mosq_activity_pooled",
                  "mosq_richness_rare", "mosq_culex_share", "beetle_activity", "beetle_richness_rare",
                  "veg_dbh_increment", "swc_spc", "swc_doc", "inv_density", "inv_ept_share"),
  key = c("mammal_cpue", "mammal_cpue_pooled", "plant_richness", "plant_intro_pct",
          "bird_index", "bird_richness", "mosq_activity", "mosq_activity_pooled",
          "mosq_richness", "mosq_culex", "beetle_activity", "beetle_richness",
          "veg_dbh_increment", "swc_spc", "swc_doc", "inv_density", "inv_ept_share"),
  response = c("mammal_cpue", "", "plant_richness_m2", "plant_intro_pct", "bird_index", "",
               "mosq_activity", "", "", "", "beetle_activity", "", "veg_dbh_increment",
               "swc_spc", "swc_doc", "inv_density", "inv_ept_share"),
  wide = c(TRUE, FALSE, TRUE, TRUE, TRUE, TRUE, TRUE, FALSE, TRUE, TRUE, TRUE, TRUE, TRUE,
           FALSE, FALSE, FALSE, FALSE),
  stringsAsFactors = FALSE)
feed_resp <- CASCADE_FEED_REGISTRY[nzchar(CASCADE_FEED_REGISTRY$response), , drop = FALSE]
feed_resp_land <- feed_resp[!feed_resp$product %in% CASCADE_AQUATIC_PRODUCTS, , drop = FALSE]
feed_resp_water <- feed_resp[feed_resp$product %in% CASCADE_AQUATIC_PRODUCTS, , drop = FALSE]
feed_is_aquatic <- CASCADE_FEED_REGISTRY$product %in% CASCADE_AQUATIC_PRODUCTS
check(identical(CASCADE_FEED_REGISTRY[names(registry_oracle)], registry_oracle) &&
        !anyDuplicated(CASCADE_FEED_REGISTRY$key) &&
        identical(CASCADE_RESPONSES$signal[match(feed_resp_land$response, CASCADE_RESPONSES$response)],
                  feed_resp_land$key) &&
        identical(feed_resp_water$response, CASCADE_AQUATIC_RESPONSES$response) &&
        identical(feed_resp_water$product, CASCADE_AQUATIC_RESPONSES$product) &&
        all(CASCADE_FEED_REGISTRY$layer[!feed_is_aquatic] %in% c("producer", "consumer")) &&
        all(CASCADE_FEED_REGISTRY$layer[feed_is_aquatic] == "aquatic") &&
        all(nzchar(CASCADE_FEED_REGISTRY$label)) && all(nzchar(CASCADE_FEED_REGISTRY$unit)) &&
        all(nzchar(CASCADE_FEED_REGISTRY$higher_is)),
      "the feed registry maps each feed signal to the Atlas column and measure written out by hand")
# The ground beetle rows as the beetle specialist signed them (2026-12-06), written
# out by hand: activity is drawn and tested; rarefied richness, a within-site index,
# is never drawn on the timeline or tested. The activity card's reason line is hers.
beetle_reg <- CASCADE_FEED_REGISTRY[CASCADE_FEED_REGISTRY$product == "beetle", , drop = FALSE]
check(identical(beetle_reg$feed_signal, c("beetle_activity", "beetle_richness_rare")) &&
        identical(beetle_reg$ladder, c(TRUE, FALSE)) &&
        identical(beetle_reg$unit, c("beetles caught per 100 trap-nights",
                                     "expected species in 50 beetles named to species")) &&
        identical(beetle_reg$higher_is, c("more beetles caught per trap-night",
                                          "more species among 50 beetles")) &&
        identical(CASCADE_RESPONSES$ready_reason[CASCADE_RESPONSES$response == "beetle_activity"],
                  paste("Ground beetles caught per 100 trap-nights, counting every sampled plot-bout",
                        "including those that caught none, as the Ground Beetle app publishes it.",
                        "Traps left open more than 21 days are left out. Catch reflects how active",
                        "beetles are as well as how many there are.")),
      "the ground beetle rows carry the signed units, wording, ladder flags and activity reason line")

# Every way a feed can fail the contract, as (what is wrong, the phrase the
# validator must use, a function that breaks a clean feed that way).
feed_breaks <- list(
  list("columns out of order", "in that order", function(d)
    feed_keep(d[c("year", "site", "signal", "value", "unit", "effort", "effort_unit", "thin", "note")], d)),
  list("year stored as a double", "wrong type", function(d) { d$year <- as.numeric(d$year); d }),
  list("a thin flag that is text", "wrong type", function(d) { d$thin <- as.character(d$thin); d }),
  list("a missing note", "note has missing values", function(d) { d$note[2] <- NA; d }),
  list("a missing unit", "unit has missing values", function(d) { d$unit[2] <- NA; d }),
  list("text that is not UTF-8", "not valid UTF-8", function(d) {
    d$unit[2] <- rawToChar(as.raw(c(0x63, 0x61, 0x66, 0xe9))); d }),
  list("a missing value on a row that is not thin", "not thin", function(d) { d$value[3] <- NA; d }),
  list("a missing value with no note", "carries no note", function(d) {
    d$value[3] <- NA; d$thin[3] <- TRUE; d }),
  list("an infinite value", "infinite", function(d) { d$value[3] <- Inf; d }),
  list("negative effort", "effort is not finite", function(d) { d$effort[3] <- -1; d }),
  list("two rows for one site, year and signal", "more than once", function(d)
    feed_keep(rbind(d, d[1, ]), d)),
  list("a site code that is not four capital letters", "four-letter", function(d) {
    d$site[d$site == "HARV"] <- "harv"; d }),
  list("two units for one signal at one site", "more than one unit string", function(d) {
    d$unit[2] <- "another unit"; d }),
  list("two effort units for one signal", "more than one effort unit", function(d) {
    d$effort_unit[2] <- "another effort unit"; d }),
  list("the wrong contract", "contract is", function(d) { attr(d, "contract") <- "neon-annual-signals-v2"; d }),
  list("the wrong product", "product is", function(d) { attr(d, "product") <- "DP1.00000.001"; d }),
  list("a built_at attribute", "attributes are", function(d) { attr(d, "built_at") <- "2026-12-05"; d }),
  list("no thin_rule attribute", "attributes are", function(d) { attr(d, "thin_rule") <- NULL; d }),
  list("a signals attribute that misses a signal", "differ from the signals", function(d) {
    attr(d, "signals") <- attr(d, "signals")[-1]; d }),
  list("a signal the registry does not know", "not in the registry", function(d) {
    first <- d$signal[1]; d$signal[d$signal == first] <- "a_new_signal"
    s <- attr(d, "signals"); names(s)[names(s) == first] <- "a_new_signal"; attr(d, "signals") <- s; d }),
  list("a required signal missing", "required signal", function(d) {
    first <- d$signal[1]; s <- attr(d, "signals")
    out <- feed_keep(d[d$signal != first, , drop = FALSE], d)
    attr(out, "signals") <- s[names(s) != first]; out }),
  list("no rows", "no rows", function(d) feed_keep(d[0, , drop = FALSE], d)),
  list("a tibble", "plain data frame", function(d) { class(d) <- c("tbl_df", "tbl", "data.frame"); d }),
  list("a list", "plain data frame", function(d) as.list(d)))
feed_missed <- character()
for (b in feed_breaks) for (p in feed_names) {
  res <- cascade_feed_problems(b[[3]](feed_clean[[p]]), p)
  # A feed with one signal (tree growth) left without it has no rows at all.
  want <- if (identical(b[[1]], "a required signal missing") &&
              sum(CASCADE_FEED_REGISTRY$product == p) == 1L) "no rows" else b[[2]]
  if (!any(grepl(want, res, fixed = TRUE))) feed_missed <- c(feed_missed, sprintf("%s (%s)", b[[1]], p))
}
check(!length(feed_missed) &&
        all(vapply(feed_names, function(p) expect_error(cascade_feed_validate(
          feed_breaks[[1]][[3]](feed_clean[[p]]), p)), logical(1))) &&
        identical(cascade_feed_problems(feed_clean$mammal, "phe"),
                  "'phe' is not a product that reads a feed"),
      sprintf("each of %d ways a feed can break the contract is refused by name, for all eight feed products",
              length(feed_breaks)),
      paste(feed_missed, collapse = "; "))

# Rules that belong to one product, and the two places a unit may differ by site.
feed_extra <- list(
  list("plant", "survey_month", function(d) { attr(d, "survey_month") <- NULL; d }),
  list("plant", "survey_month", function(d) { attr(d, "survey_month") <- c(SRER = 13L, HARV = 6L); d }),
  list("plant", "survey_month", function(d) { attr(d, "survey_month") <- c(SRER = 7L); d }),
  list("inv", "survey_month", function(d) { attr(d, "survey_month") <- NULL; d }),
  list("inv", "survey_month", function(d) { attr(d, "survey_month") <- c(SRER = 0L, HARV = 6L); d }),
  list("mammal", "attributes are", function(d) { attr(d, "survey_month") <- c(SRER = 7L, HARV = 6L); d }),
  list("water", "attributes are", function(d) { attr(d, "survey_month") <- c(SRER = 7L, HARV = 6L); d }),
  list("veg", "attributes are", function(d) { attr(d, "survey_month") <- c(SRER = 7L, HARV = 6L); d }),
  list("bird", "must have one unit", function(d) {
    d$unit[d$signal == "bird_index" & d$site == "HARV"] <- "another unit"; d }),
  list("mammal", "must have one unit", function(d) {
    d$unit[d$signal == "mammal_cpue" & d$site == "HARV"] <- "another unit"; d }))
feed_extra_missed <- vapply(feed_extra, function(b)
  !any(grepl(b[[2]], cascade_feed_problems(b[[3]](feed_clean[[b[[1]]]]), b[[1]]), fixed = TRUE)), logical(1))
plant_months <- feed_clean$plant; attr(plant_months, "survey_month") <- c(SRER = 7L, HARV = NA_integer_)
inv_months <- feed_clean$inv; attr(inv_months, "survey_month") <- c(SRER = 4L, HARV = 9L)
check(!any(feed_extra_missed) &&
        !length(cascade_feed_problems(plant_months, "plant")) &&
        !length(cascade_feed_problems(inv_months, "inv")) &&
        !length(cascade_feed_problems(feed_clean$bird, "bird")) &&
        length(unique(feed_clean$bird$unit[feed_clean$bird$signal == "bird_richness_rare"])) == 2L &&
        length(unique(feed_clean$mosq$unit[feed_clean$mosq$signal == "mosq_richness_rare"])) == 2L &&
        all(CASCADE_FEED_REGISTRY$unit_by_site[CASCADE_FEED_REGISTRY$feed_signal %in%
              c("bird_richness_rare", "mosq_richness_rare")]) &&
        sum(CASCADE_FEED_REGISTRY$unit_by_site) == 2L,
      "survey_month is required of plants and aquatic invertebrates only; only rarefied richness may change unit between sites")

# A feed on disk: read, marked as UTF-8, validated; a missing, damaged or
# mismatched file stops the build and there is no fallback reader.
feed_file <- tempfile(fileext = ".rds")
saveRDS(feed_clean$mammal, feed_file)
feed_back <- cascade_feed_read(feed_file, "mammal")
feed_unmarked <- feed_clean$mammal
feed_unmarked$unit <- rep(rawToChar(as.raw(c(0x6d, 0xc2, 0xb2))), nrow(feed_unmarked))
feed_marked <- cascade_feed_mark_utf8(feed_unmarked)
feed_damaged <- tempfile(fileext = ".rds"); writeLines("this is not an rds file", feed_damaged)
check(identical(feed_back$value, feed_clean$mammal$value) &&
        identical(attr(feed_back, "contract"), CASCADE_FEED_CONTRACT) &&
        expect_error(cascade_feed_read(tempfile(fileext = ".rds"), "mammal")) &&
        expect_error(cascade_feed_read(feed_damaged, "mammal")) &&
        expect_error(cascade_feed_read(feed_file, "plant")) &&
        all(Encoding(feed_marked$unit) == "UTF-8") && all(validUTF8(feed_marked$unit)) &&
        identical(feed_marked$unit[1], "m²") &&
        identical(cascade_feed_release(feed_clean$mammal)$release, "RELEASE-2026") &&
        identical(cascade_feed_release(feed_clean$mammal)$data_through, "2022-12"),
      "a feed file is read, marked UTF-8 and validated; a missing, damaged or wrong-product file stops the build")

# A feed's release splits into its tag and the date its provisional data begin.
# Expectations are written by hand from the two forms the feeds use (the Water
# Chemistry feed states "RELEASE-2026, and PROVISIONAL from 2025-01-06"); any
# other form stops the build, so the compound string never reaches a page.
feed_water_prov <- feed_clean$water
attr(feed_water_prov, "release") <- "RELEASE-2026, and PROVISIONAL from 2025-01-06"
rel_water <- cascade_feed_release(feed_water_prov, "water")
feed_bad_release <- feed_clean$mammal
attr(feed_bad_release, "release") <- "RELEASE-2026 + provisional"
rel_forms_refused <- c(
  "PROVISIONAL", "RELEASE-2026 and PROVISIONAL from 2025-01-06", "release-2026",
  "RELEASE-2026, and provisional from 2025-01-06", "RELEASE-2026; RELEASE-2025",
  "RELEASE-2026, and PROVISIONAL from 2025-13-01", "RELEASE-2026, and PROVISIONAL from 2025-01-06 ",
  "RELEASE-2026, and PROVISIONAL", "RELEASE-26", "")
check(identical(cascade_release_parts("RELEASE-2026"),
                list(release = "RELEASE-2026", provisional_from = NA_character_)) &&
        identical(cascade_release_parts("RELEASE-2026, and PROVISIONAL from 2025-01-06"),
                  list(release = "RELEASE-2026", provisional_from = "2025-01-06")) &&
        identical(cascade_release_parts("RELEASE-2027, and PROVISIONAL from 2026-01"),
                  list(release = "RELEASE-2027", provisional_from = "2026-01")) &&
        all(vapply(rel_forms_refused, function(x) is.null(cascade_release_parts(x)), logical(1))) &&
        is.null(cascade_release_parts(NA_character_)) &&
        is.null(cascade_release_parts(c("RELEASE-2026", "RELEASE-2025"))) &&
        identical(rel_water$release, "RELEASE-2026") && identical(rel_water$provisional_from, "2025-01-06") &&
        identical(rel_water$data_through, "2022-12") && is.na(rel_water$doi) &&
        identical(rel_water$schema, CASCADE_FEED_CONTRACT) &&
        is.na(cascade_feed_release(feed_clean$mammal)$provisional_from) &&
        expect_error(cascade_feed_release(feed_bad_release, "mammal")),
      "a feed's release splits into its tag and the date its provisional data begin; any other form stops the build",
      sprintf("%d forms refused", length(rel_forms_refused) + 2L))

# Thin years. A thin row stays in annual_long with its value; the analysis table
# holds it as NA, so it forms no year-pair and enters no mean or spread.
feed_thin <- feed_clean
thin_row <- with(feed_thin$mammal, site == "SRER" & year == 2020L & signal == "mammal_cpue")
feed_thin$mammal$thin[thin_row] <- TRUE
feed_thin$mammal$note[thin_row] <- "below the effort floor"
thin_plant <- with(feed_thin$plant, site == "HARV" & year == 2021L & signal == "plant_richness_m2")
feed_thin$plant$thin[thin_plant] <- TRUE
feed_thin$plant$value[thin_plant] <- NA_real_
feed_thin$plant$note[thin_plant] <- "no value: 4 plots surveyed"
check(!length(cascade_feed_problems(feed_thin$mammal, "mammal")) &&
        !length(cascade_feed_problems(feed_thin$plant, "plant")),
      "a thin year may carry a value, or none with a note saying why")
feed_two <- CASCADE_FEED_REGISTRY[CASCADE_FEED_REGISTRY$product %in% c("mammal", "plant"), , drop = FALSE]
feed_in <- cascade_feed_assemble(feed_thin[c("mammal", "plant")], scope = c("SRER", "HARV"),
                                 min_year = 2019L, last_year = 2022L, registry = feed_two)
feed_long <- feed_in$long; feed_wide <- feed_in$wide
feed_at <- function(d, site, year) which(d$site == site & d$year == year)
long_thin <- feed_long[feed_long$site == "SRER" & feed_long$year == 2020L & feed_long$key == "mammal_cpue", ]
check(identical(names(feed_long), CASCADE_ANNUAL_LONG_COLS) &&
        setequal(unique(feed_long$key),
                 c("mammal_cpue", "mammal_cpue_pooled", "plant_richness", "plant_intro_pct")) &&
        all(feed_long$year >= 2019L & feed_long$year <= 2022L) &&
        identical(feed_long$feed_signal[feed_long$key == "plant_richness"][1], "plant_richness_m2") &&
        identical(order(feed_long$site, feed_long$year, feed_long$key, method = "radix"),
                  seq_len(nrow(feed_long))) &&
        nrow(long_thin) == 1L && isTRUE(long_thin$thin) && is.finite(long_thin$value) &&
        identical(long_thin$note, "below the effort floor") &&
        is.na(feed_long$value[feed_long$site == "HARV" & feed_long$year == 2021L &
                                feed_long$key == "plant_richness"]) &&
        !is.na(is.na(feed_long$value[feed_long$site == "HARV" & feed_long$year == 2021L &
                                       feed_long$key == "plant_intro_pct"])),
      "annual_long keeps every registered row for the sites and years in scope, thin years with their value and note")
check(is.na(feed_wide$mammal_cpue[feed_at(feed_wide, "SRER", 2020L)]) &&
        is.na(feed_wide$mammal_cpue_effort[feed_at(feed_wide, "SRER", 2020L)]) &&
        all(is.finite(feed_wide$mammal_cpue[feed_wide$year != 2020L | feed_wide$site != "SRER"])) &&
        is.na(feed_wide$plant_richness[feed_at(feed_wide, "HARV", 2021L)]) &&
        is.finite(feed_wide$plant_intro_pct[feed_at(feed_wide, "HARV", 2021L)]) &&
        !"mammal_cpue_pooled" %in% names(feed_wide) &&
        identical(names(feed_wide)[1:2], c("site", "year")) &&
        setequal(names(feed_wide), c("site", "year", "mammal_cpue", "plant_richness", "plant_intro_pct",
                                     "mammal_cpue_effort", "plant_richness_effort", "plant_intro_pct_effort")) &&
        nrow(feed_wide) == 8L && !anyDuplicated(feed_wide[c("site", "year")]) &&
        identical(feed_wide$mammal_cpue[feed_at(feed_wide, "HARV", 2019L)],
                  feed_long$value[feed_long$site == "HARV" & feed_long$year == 2019L &
                                    feed_long$key == "mammal_cpue"]) &&
        is.null(cascade_annual_long_problem(feed_long, feed_wide)),
      "the analysis table holds a thin year as NA, with its effort NA, and a pooled signal only in annual_long")
feed_narrow <- cascade_feed_assemble(feed_thin[c("mammal", "plant")], scope = "SRER",
                                     min_year = 2018L, last_year = 2022L, registry = feed_two)
check(identical(unique(feed_narrow$long$site), "SRER") && nrow(feed_narrow$wide) == 5L &&
        min(feed_narrow$long$year) == 2018L,
      "sites and years outside the Atlas scope are dropped")
# The check that the analysis table is annual_long with thin years left out.
wide_bad_thin <- feed_wide; wide_bad_thin$mammal_cpue[feed_at(wide_bad_thin, "SRER", 2020L)] <- 1
wide_bad_value <- feed_wide; wide_bad_value$mammal_cpue[feed_at(wide_bad_value, "HARV", 2019L)] <- 99
wide_bad_extra <- feed_wide; wide_bad_extra$plant_richness[feed_at(wide_bad_extra, "HARV", 2021L)] <- 3
long_dup <- rbind(feed_long, feed_long[1, ])
long_nonthin_na <- feed_long; long_nonthin_na$value[1] <- NA
long_no_note <- feed_long; long_no_note$note[1] <- NA
check(all(vapply(list(
          cascade_annual_long_problem(feed_long, wide_bad_thin),
          cascade_annual_long_problem(feed_long, wide_bad_value),
          cascade_annual_long_problem(feed_long, wide_bad_extra),
          cascade_annual_long_problem(long_dup, feed_wide),
          cascade_annual_long_problem(long_nonthin_na, feed_wide),
          cascade_annual_long_problem(long_no_note, feed_wide),
          cascade_annual_long_problem(feed_long[0, ], feed_wide),
          cascade_annual_long_problem(NULL, feed_wide)), is.character, logical(1))),
      "the bundle refuses an analysis table that carries a thin year or differs from annual_long")

cutoff_epoch <- as.numeric(as.POSIXct(
  "2026-07-01 00:00:00", tz = "UTC"))
cutoff_default <- cascade_resolve_last_complete_year("", cutoff_epoch)
cutoff_explicit <- cascade_resolve_last_complete_year("2024", cutoff_epoch)
check(identical(cutoff_default$year, 2025L) &&
        identical(cutoff_default$source_year, 2025L) &&
        identical(cutoff_default$basis,
                  "UTC year(max source commit epoch) - 1") &&
        identical(cutoff_explicit$year, 2024L) &&
        identical(cutoff_explicit$basis,
                  "explicit CASCADE_LAST_COMPLETE_YEAR") &&
        all(vapply(c("2026", "9999", " 2024", "2024 ", "abcd", ""),
          function(value) {
            if (!nzchar(value))
              return(expect_error(cascade_resolve_last_complete_year(
                value, cutoff_epoch, min_year = 2026L)))
            expect_error(cascade_resolve_last_complete_year(value, cutoff_epoch))
          }, logical(1))),
      "complete-year resolver is deterministic and rejects malformed/future overrides")

# Same individualID in different plots is two design records. A giant live shrub
# with a stemDiameter must not leak into the selected forest size design, and a
# record-bearing plot without a qualifying live stem must remain an audited
# denominator without being imputed as a zero.
tree_fixture <- data.frame(
  individualID = c("T1", "T1", "T2", "T2", "T3", "T1", "T4", "T5"),
  plotID = c("P1", "P1", "P2", "P2", "P2", "P2", "P1", "P3"),
  date = as.Date(c("2020-01-01", "2021-01-01", "2021-01-01",
                   "2021-01-01", "2021-01-01", "2020-06-01",
                   "2021-01-01", "2021-01-01")),
  scientificName = c("Species alpha", "Species alpha", "Species beta",
                     "Species beta", "Species gamma", "Species alpha",
                     "Species delta", "Species epsilon"),
  live = c(TRUE, TRUE, TRUE, TRUE, FALSE, TRUE, TRUE, FALSE),
  growthForm = c("single bole tree", "single bole tree",
                 "single bole tree", "single bole tree", "single shrub",
                 "single bole tree", "single shrub", "single bole tree"),
  stemDiameter = c(10, 12, 20, 15, NA, 10, 100, 30),
  basalStemDiameter = c(NA, NA, NA, NA, 40, NA, 1, NA),
  stringsAsFactors = FALSE)
tree_snapshot_fixture <- cascade_tree_snapshot(tree_fixture)
tree_plots <- data.frame(plotID = c("P1", "P2", "P3"),
                         area_trees = c(1000, 1000, 1000),
                         area_shrub = c(100, 100, 100))
tree_evidence <- cascade_structure_evidence(tree_snapshot_fixture, tree_plots)
tree_type <- cascade_classify_structure(tree_snapshot_fixture, tree_plots)
tree_spec <- cascade_size_spec(tree_type)
tree_selected <- cascade_woody_only(cascade_live_only(tree_snapshot_fixture),
                                    tree_spec)
tree_site <- cascade_stand_site(tree_snapshot_fixture, tree_plots, tree_spec)
expected_p1 <- pi * (12 / 200)^2 / 0.1
expected_p2 <- pi * ((20 / 200)^2 + (15 / 200)^2 + (10 / 200)^2) / 0.1
check(nrow(tree_snapshot_fixture) == 7L &&
        sum(tree_snapshot_fixture$individualID == "T1") == 2L &&
        sum(tree_snapshot_fixture$individualID == "T2") == 2L &&
        tree_type == "forest" && nrow(tree_selected) == 4L &&
        tree_site$n_plots == 2L && tree_site$n_record_plots == 3L &&
        tree_site$n_area_eligible_plots == 3L &&
        isTRUE(all.equal(tree_site$ba_ha, mean(c(expected_p1, expected_p2)),
                         tolerance = 1e-15)) &&
        isTRUE(all.equal(tree_site$ba_se,
                         stats::sd(c(expected_p1, expected_p2)) / sqrt(2),
                         tolerance = 1e-15)) &&
        identical(tree_site$basis, CASCADE_VEG_STAND_BASIS),
      "vegetation adapter uses composite identities, selected forms, and explicit conditional denominators")
stem_state_fixture <- tree_fixture[3:4, , drop = FALSE]
stem_state_fixture$live[2] <- FALSE
stem_state_fixture$growthForm[2] <- "single shrub"
species_conflict_fixture <- tree_fixture[3:4, , drop = FALSE]
species_conflict_fixture$scientificName[2] <- "Different species"
check(nrow(cascade_tree_snapshot(stem_state_fixture)) == 2L &&
        expect_error(cascade_tree_snapshot(species_conflict_fixture)),
      "latest stem rows retain stem-specific state but reject conflicting whole-plant species")

duplicate_plots <- rbind(tree_plots, tree_plots[1, , drop = FALSE])
conflicting_plots <- rbind(
  tree_plots,
  transform(tree_plots[1, , drop = FALSE], area_trees = 2000))
check(expect_error(cascade_stand_site(tree_snapshot_fixture, duplicate_plots,
                                      tree_spec)) &&
        expect_error(cascade_stand_site(tree_snapshot_fixture, conflicting_plots,
                                        tree_spec)),
      "vegetation adapter rejects duplicate and conflicting plot-area records")

complete_support <- cascade_vegetation_design_support(
  tree_snapshot_fixture, tree_plots)
no_overlap_plots <- transform(tree_plots, plotID = paste0("Q", seq_len(nrow(tree_plots))))
no_overlap_support <- cascade_vegetation_design_support(
  tree_snapshot_fixture, no_overlap_plots)
partial_plots <- tree_plots
partial_plots$plotID[partial_plots$plotID == "P3"] <- "Q3"
partial_support <- cascade_vegetation_design_support(
  tree_snapshot_fixture, partial_plots)
check(isTRUE(complete_support$supported) &&
        nrow(complete_support$snapshot) == nrow(tree_snapshot_fixture) &&
        complete_support$n_record_plots == 3L &&
        complete_support$n_matched_record_plots == 3L &&
        complete_support$n_unmatched_record_plots == 0L &&
        !isTRUE(no_overlap_support$supported) &&
        nrow(no_overlap_support$snapshot) == 0L &&
        no_overlap_support$n_record_plots == 3L &&
        no_overlap_support$n_matched_record_plots == 0L &&
        no_overlap_support$n_unmatched_record_plots == 3L &&
        no_overlap_support$n_unmatched_record_rows == nrow(tree_snapshot_fixture) &&
        !isTRUE(partial_support$supported) &&
        nrow(partial_support$snapshot) == 0L &&
        partial_support$n_matched_record_plots == 2L &&
        partial_support$n_unmatched_record_plots == 1L &&
        partial_support$n_unmatched_record_rows == 1L &&
        identical(partial_support$basis, CASCADE_VEG_DESIGN_BASIS) &&
        expect_error(cascade_vegetation_design_support(
          tree_snapshot_fixture, duplicate_plots)) &&
        expect_error(cascade_structure_evidence(
          tree_snapshot_fixture, partial_plots)),
      "vegetation design support refuses area imputation and any partial-site estimate")

# Raw summed BA favors the tree, but normalizing each design by its own area
# correctly selects shrubland.
flip_snap <- data.frame(
  individualID = c("TREE", "SHRUB"), plotID = c("PT", "PS"),
  date = as.Date(c("2021-01-01", "2021-01-01")), live = TRUE,
  growthForm = c("single bole tree", "single shrub"),
  stemDiameter = c(20, NA), basalStemDiameter = c(NA, 10))
flip_plots <- data.frame(
  plotID = c("PT", "PS"), area_trees = c(10000, 10000),
  area_shrub = c(100, 100))
flip_evidence <- cascade_structure_evidence(flip_snap, flip_plots)
check(pi * (20 / 200)^2 > pi * (10 / 200)^2 &&
        flip_evidence$tree_ba_ha < flip_evidence$shrub_ba_ha &&
        identical(flip_evidence$type, "shrubland") &&
        identical(flip_evidence$basis, CASCADE_VEG_CLASSIFICATION_BASIS),
      "vegetation structure classification compares design-area-normalized evidence")

# ---- Vegetation plot-event contract (NEON-VST-DP1.10098.001-v2) ----
# An ABBY-shaped synthetic v2 bundle. Every expected value below is test-owned
# arithmetic written out by hand; no production helper derives an expectation.
#   ABBY_001: three events; vst_ABBY_2016 is dated 2017-03-29 (pre-2020 vintage,
#     admitted, area_shrub 80); 2019 sampled (area_shrub 400, T1 measured twice
#     in the event); 2024 held_sampling_impractical for extreme weather (excluded,
#     later non-logistical hold). Selected: 2019. T3 (2016 only) is not carried.
#   ABBY_002: one vintage event admitted only because it has tree rows.
#   ABBY_003: 2019 vintage with no rows and no recorded absence is excluded, so
#     the plot falls back to its 2016 event.
#   ABBY_004: 2019 vintage with no rows but recorded absence is selected as zero
#     stems and blocks the fallback to the 2016 stem.
#   ABBY_005: 2019 vintage whose only row is a status-only row (growthForm NA)
#     for a tree known at the plot; it is admissible, so the removed tree does
#     not resurrect from 2016.
#   ABBY_006: only event held_sampling_impractical (logistical): no admissible event.
#   ABBY_007: held_metric_invalid admitted; its invalid (NA diameter) row is dropped.
#   ABBY_008: 2019 dataCollected=partial is held; falls back to 2016.
#   ABBY_009: 2019 sampled but area_trees 40 m2 (<=50) is not admissible; falls
#     back to 2016.
v2_event <- function(plotID, eventID, date, tree_support, tree_reason,
                     area_trees = 400, area_shrub = 400, dataCollected = NA_character_,
                     treesPresent = "Y", shrubsPresent = "Y",
                     samplingImpractical = NA_character_, records = 1L)
  data.frame(plotID = plotID, eventID = eventID, date = as.Date(date),
             dataCollected = dataCollected, samplingImpractical = samplingImpractical,
             treesPresent = treesPresent, shrubsPresent = shrubsPresent,
             area_trees = area_trees, area_shrub = area_shrub,
             tree_support = tree_support, tree_support_reason = tree_reason,
             shrub_support = tree_support, shrub_support_reason = tree_reason,
             tree_records = records, shrub_records = records,
             tree_identity_conflict_keys = 0L, shrub_identity_conflict_keys = 0L,
             stringsAsFactors = FALSE)
v2_vintage <- "samplingImpractical is missing"
v2_plots <- rbind(
  v2_event("ABBY_001", "vst_ABBY_2016", "2017-03-29", "held_opportunity_unknown", v2_vintage,
           area_shrub = 80, records = 3L),
  v2_event("ABBY_001", "vst_ABBY_2019", "2019-08-01", "sampled_with_records", "sampled", records = 4L),
  v2_event("ABBY_001", "vst_ABBY_2024", "2024-07-01", "held_sampling_impractical",
           "samplingImpractical=extreme weather", samplingImpractical = "extreme weather"),
  v2_event("ABBY_002", "vst_ABBY_2016", "2016-07-01", "held_opportunity_unknown", v2_vintage,
           dataCollected = "allGrowthForms"),
  v2_event("ABBY_003", "vst_ABBY_2016", "2016-06-01", "sampled_with_records", "sampled"),
  v2_event("ABBY_003", "vst_ABBY_2019", "2019-06-01", "held_opportunity_unknown", v2_vintage,
           treesPresent = NA_character_, shrubsPresent = NA_character_, records = 0L),
  v2_event("ABBY_004", "vst_ABBY_2016", "2016-06-01", "sampled_with_records", "sampled"),
  v2_event("ABBY_004", "vst_ABBY_2019", "2019-06-01", "held_opportunity_unknown", v2_vintage,
           treesPresent = "N", shrubsPresent = "N", records = 0L),
  v2_event("ABBY_005", "vst_ABBY_2016", "2016-06-01", "sampled_with_records", "sampled"),
  v2_event("ABBY_005", "vst_ABBY_2019", "2019-06-01", "held_opportunity_unknown", v2_vintage,
           records = 0L),
  v2_event("ABBY_006", "vst_ABBY_2019", "2019-06-01", "held_sampling_impractical",
           "samplingImpractical=logistical", samplingImpractical = "logistical"),
  v2_event("ABBY_007", "vst_ABBY_2019", "2019-07-15", "held_metric_invalid",
           "1 live channel record lacks a finite positive threshold-compatible diameter", records = 2L),
  v2_event("ABBY_008", "vst_ABBY_2016", "2016-06-01", "sampled_with_records", "sampled"),
  v2_event("ABBY_008", "vst_ABBY_2019", "2019-06-01", "held_opportunity_unknown",
           "dataCollected=partial", dataCollected = "partial"),
  v2_event("ABBY_009", "vst_ABBY_2016", "2016-06-01", "sampled_with_records", "sampled"),
  v2_event("ABBY_009", "vst_ABBY_2019", "2019-06-01", "sampled_with_records", "sampled",
           area_trees = 40))
v2_tree <- function(plotID, eventID, individualID, date, d, live = TRUE,
                    growthForm = "single bole tree", bsd = NA_real_)
  data.frame(individualID = individualID, plotID = plotID, eventID = eventID,
             date = as.Date(date), scientificName = paste("Species", individualID),
             live = live, growthForm = growthForm, stemDiameter = d,
             basalStemDiameter = bsd, stringsAsFactors = FALSE)
v2_trees <- rbind(
  v2_tree("ABBY_001", "vst_ABBY_2016", "T1", "2017-03-29", 28),
  v2_tree("ABBY_001", "vst_ABBY_2016", "T3", "2017-03-29", 50),
  v2_tree("ABBY_001", "vst_ABBY_2016", "S1", "2017-03-29", NA, growthForm = "single shrub", bsd = 3),
  v2_tree("ABBY_001", "vst_ABBY_2019", "T1", "2019-07-01", 30),
  v2_tree("ABBY_001", "vst_ABBY_2019", "T1", "2019-08-01", 32),
  v2_tree("ABBY_001", "vst_ABBY_2019", "T2", "2019-08-01", 20),
  v2_tree("ABBY_001", "vst_ABBY_2019", "S1", "2019-08-01", NA, growthForm = "single shrub", bsd = 4),
  v2_tree("ABBY_001", "vst_ABBY_2024", "T1", "2024-07-01", 40),
  v2_tree("ABBY_002", "vst_ABBY_2016", "T20", "2016-07-01", 24),
  v2_tree("ABBY_003", "vst_ABBY_2016", "T30", "2016-06-01", 20),
  v2_tree("ABBY_004", "vst_ABBY_2016", "T40", "2016-06-01", 25),
  v2_tree("ABBY_005", "vst_ABBY_2016", "T50", "2016-06-01", 40),
  v2_tree("ABBY_005", "vst_ABBY_2019", "T50", "2019-06-01", NA, live = FALSE, growthForm = NA),
  v2_tree("ABBY_006", "vst_ABBY_2019", "T60", "2019-06-01", 30),
  v2_tree("ABBY_007", "vst_ABBY_2019", "T70", "2019-07-15", 30),
  v2_tree("ABBY_007", "vst_ABBY_2019", "T71", "2019-07-15", NA),
  v2_tree("ABBY_008", "vst_ABBY_2016", "T80", "2016-06-01", 15),
  v2_tree("ABBY_008", "vst_ABBY_2019", "T80", "2019-06-01", 50),
  v2_tree("ABBY_009", "vst_ABBY_2016", "T90", "2016-06-01", 12),
  v2_tree("ABBY_009", "vst_ABBY_2019", "T90", "2019-06-01", 60))
v2_contract <- list(id = "NEON-VST-DP1.10098.001-v2", version = 2L)
v2_bundle <- list(trees = v2_trees, plots = v2_plots, contract = v2_contract)
# Hand arithmetic. Per-plot basal area / pi (m2/ha) = sum((d/200)^2) / 0.04 ha:
#   ABBY_001 (32, 20) 0.89; ABBY_002 (24) 0.36; ABBY_003 (20) 0.25;
#   ABBY_007 (30) 0.5625; ABBY_008 (15) 0.140625; ABBY_009 (12) 0.09.
v2_per_plot <- pi * c(0.89, 0.36, 0.25, 0.5625, 0.140625, 0.09)
v2_expected_ba <- mean(v2_per_plot)
v2_expected_se <- stats::sd(v2_per_plot) / sqrt(6)
# Tree component: pi * 0.091725 m2 over six 400 m2 plots (0.24 ha).
v2_expected_tree_class <- pi * 0.091725 / 0.24
# Shrub component: S1 at 4 cm in the 2019 event over that event's 400 m2 (the
# 2016 event's 3 cm over its 80 m2 would give pi * 0.000225 / 0.008 instead).
v2_expected_shrub_class <- pi * 0.0004 / 0.04
v2_site <- cascade_veg_event_site(v2_trees, v2_plots, "ABBY")
v2_tree_sel <- cascade_veg_event_selection(v2_plots, v2_trees, "tree", "ABBY")
v2_selected <- setNames(v2_tree_sel$selected$eventID, v2_tree_sel$selected$plotID)
check(identical(cascade_veg_bundle_shape(v2_bundle, "ABBY"), "v2") &&
        identical(cascade_veg_event_disposition(v2_plots, v2_trees, "tree", "ABBY"),
                  c("admit", "admit", "excl_held_sampling_impractical", "admit",
                    "admit", "excl_vintage_no_channel_rows", "admit", "absence",
                    "admit", "admit", "excl_held_sampling_impractical", "admit",
                    "admit", "excl_partial_hold", "admit", "excl_area_missing_or_le50")) &&
        identical(unname(v2_selected[c("ABBY_001", "ABBY_002", "ABBY_003", "ABBY_004",
                                       "ABBY_005", "ABBY_007", "ABBY_008", "ABBY_009")]),
                  c("vst_ABBY_2019", "vst_ABBY_2016", "vst_ABBY_2016", "vst_ABBY_2019",
                    "vst_ABBY_2019", "vst_ABBY_2019", "vst_ABBY_2016", "vst_ABBY_2016")) &&
        !"ABBY_006" %in% names(v2_selected),
      "vegetation v2 dispositions and one latest admissible event per plot (fixture)")
v2_snap <- v2_tree_sel$snapshot
check(sum(v2_snap$plotID == "ABBY_001" & v2_snap$individualID == "T1") == 1L &&
        v2_snap$stemDiameter[v2_snap$plotID == "ABBY_001" & v2_snap$individualID == "T1"] == 32 &&
        !any(v2_snap$individualID %in% c("T3", "T40", "T60")) &&
        identical(v2_snap$live[v2_snap$individualID == "T50"], FALSE) &&
        all(v2_snap$stemDiameter[v2_snap$individualID == "T80"] == 15) &&
        all(v2_snap$stemDiameter[v2_snap$individualID == "T90"] == 12),
      "vegetation v2 stems come from the selected event only, latest date per individual")
check(isTRUE(v2_site$supported) && identical(v2_site$type, "forest") &&
        isTRUE(all.equal(v2_site$stand$ba_ha, v2_expected_ba, tolerance = 1e-14)) &&
        isTRUE(all.equal(v2_site$stand$ba_se, v2_expected_se, tolerance = 1e-14)) &&
        v2_site$stand$n_plots == 6L &&
        isTRUE(all.equal(v2_site$structure$tree_ba_ha, v2_expected_tree_class, tolerance = 1e-14)) &&
        isTRUE(all.equal(v2_site$structure$shrub_ba_ha, v2_expected_shrub_class, tolerance = 1e-14)) &&
        v2_site$structure$tree_n_plots == 6L && v2_site$structure$shrub_n_plots == 1L,
      "vegetation v2 stand and per-channel classification match hand arithmetic",
      sprintf("%.6f m2/ha from 6 plots", v2_expected_ba))
v2_audit <- v2_site$audit
check(v2_site$record_plots == 9L && v2_site$matched_record_plots == 9L &&
        v2_site$unmatched_record_plots == 0L && v2_site$unmatched_record_rows == 0L &&
        v2_audit$plot_events == 16L && v2_audit$admitted_events == 10L &&
        v2_audit$absence_events == 1L &&
        identical(v2_audit$excluded_events,
                  "excl_area_missing_or_le50=1;excl_held_sampling_impractical=2;excl_partial_hold=1;excl_vintage_no_channel_rows=1") &&
        v2_audit$selected_plots == 8L && v2_audit$selected_absence_plots == 1L &&
        v2_audit$selected_vintage_plots == 3L && v2_audit$later_held_plots == 4L &&
        v2_audit$no_admissible_event_plots == 1L && v2_audit$area_eligible_plots == 8L &&
        v2_audit$event_year_min == 2016 && v2_audit$event_year_median == 2016 &&
        v2_audit$event_year_max == 2019 && v2_audit$later_nonlogistical_hold_plots == 1L,
      "vegetation v2 audit counts match the fixture's hand counts")

# Ruling R3: a record-bearing plot whose every event lacks its opportunity source
# makes the whole site unsupported (no subset, no imputation).
v2_missing_plots <- v2_plots
v2_missing_plots$tree_support[v2_missing_plots$plotID == "ABBY_006"] <- "held_opportunity_source_missing"
v2_missing_plots$shrub_support[v2_missing_plots$plotID == "ABBY_006"] <- "held_opportunity_source_missing"
v2_missing <- cascade_veg_event_site(v2_trees, v2_missing_plots, "ABBY")
check(identical(v2_missing$supported, FALSE) && is.null(v2_missing$stand) &&
        v2_missing$unmatched_record_plots == 1L && v2_missing$unmatched_record_rows == 1L &&
        v2_missing$matched_record_plots == 8L,
      "vegetation v2 site with an all-source-missing record plot is unsupported")

v2_stop <- function(trees = v2_trees, plots = v2_plots, contract = v2_contract)
  expect_error({
    b <- list(trees = trees, plots = plots, contract = contract)
    cascade_veg_bundle_shape(b, "ABBY")
    cascade_veg_event_site(trees, plots, "ABBY")
  })
v2_dup <- rbind(v2_plots, v2_plots[1, , drop = FALSE])
v2_blank_plot <- v2_plots; v2_blank_plot$eventID[2] <- " "
v2_blank_tree <- v2_trees; v2_blank_tree$eventID[1] <- NA_character_
v2_orphan <- v2_trees; v2_orphan$eventID[1] <- "vst_ABBY_2015"
v2_bad_state <- v2_plots; v2_bad_state$tree_support[2] <- "sampled_maybe"
v2_bad_reason <- v2_plots; v2_bad_reason$tree_support_reason[4] <- "an unforeseen reason"
v2_no_date <- v2_plots; v2_no_date$date[v2_no_date$plotID == "ABBY_004" &
                                         v2_no_date$eventID == "vst_ABBY_2019"] <- NA
check(v2_stop(plots = v2_dup) && v2_stop(plots = v2_blank_plot) &&
        v2_stop(trees = v2_blank_tree) && v2_stop(trees = v2_orphan) &&
        v2_stop(plots = v2_bad_state) && v2_stop(plots = v2_bad_reason) &&
        v2_stop(plots = v2_no_date) &&
        v2_stop(contract = list(id = "NEON-VST-DP1.10098.001-v3", version = 2L)) &&
        v2_stop(contract = list(id = "NEON-VST-DP1.10098.001-v2", version = 3L)) &&
        expect_error(cascade_veg_bundle_shape(
          list(trees = tree_fixture, plots = duplicate_plots), "ABBY")) &&
        expect_error(cascade_veg_resolve_shape(list(ABBY = "legacy", BART = "v2"))) &&
        identical(cascade_veg_bundle_shape(list(trees = tree_fixture, plots = tree_plots),
                                           "ABBY"), "legacy") &&
        identical(cascade_veg_resolve_shape(list(ABBY = "v2", BART = NULL, SRER = "v2")), "v2"),
      "vegetation v2 contract fails closed on malformed keys, states, reasons, dates, ids and mixed shapes")

# Test-owned vegetation oracle: no production adapter call is used to derive the
# expected raw-source values below.
oracle_veg_legacy_bundle <- function(b, site) {
  tree_need <- c("individualID", "plotID", "date", "scientificName",
                 "live", "growthForm", "stemDiameter", "basalStemDiameter")
  plot_need <- c("plotID", "area_trees", "area_shrub")
  if (!is.list(b) || is.data.frame(b) ||
      !is.data.frame(b$trees) || !is.data.frame(b$plots) ||
      length(setdiff(tree_need, names(b$trees))) ||
      length(setdiff(plot_need, names(b$plots))))
    stop(sprintf("%s vegetation oracle received a malformed bundle", site),
         call. = FALSE)
  trees <- b$trees
  plots <- b$plots
  if (!nrow(trees)) return(NULL)
  bad_key <- is.na(trees$plotID) | !nzchar(trimws(as.character(trees$plotID))) |
    is.na(trees$individualID) |
    !nzchar(trimws(as.character(trees$individualID)))
  measurement_date <- tryCatch(as.Date(trees$date), error = function(e)
    rep(as.Date(NA), nrow(trees)))
  if (any(bad_key) || anyNA(measurement_date) ||
      anyNA(plots$plotID) || any(!nzchar(trimws(as.character(plots$plotID)))) ||
      anyDuplicated(as.character(plots$plotID)))
    stop(sprintf("%s vegetation oracle found invalid keys/dates/plot areas", site),
         call. = FALSE)
  composite <- paste(trees$plotID, trees$individualID, sep = "\r")
  date_number <- as.numeric(measurement_date)
  latest <- ave(date_number, composite, FUN = max)
  snap <- trees[date_number == latest, , drop = FALSE]
  snap_composite <- paste(snap$plotID, snap$individualID, sep = "\r")
  species <- ifelse(is.na(snap$scientificName), "<NA>",
                    trimws(as.character(snap$scientificName)))
  species_n <- tapply(species, snap_composite,
                      function(x) length(unique(x)))
  if (any(species_n != 1L))
    stop(sprintf("%s vegetation oracle found conflicting latest species", site),
         call. = FALSE)
  record_plot <- as.character(snap$plotID)
  record_ids <- unique(record_plot)
  row_match <- match(record_plot, as.character(plots$plotID))
  record_match <- match(record_ids, as.character(plots$plotID))
  n_unmatched_plots <- sum(is.na(record_match))
  n_unmatched_rows <- sum(is.na(row_match))
  if (n_unmatched_plots > 0L) {
    # Literal test-owned eligibility rules quantify the source evidence, but no
    # class or per-hectare value is derived when any record plot lacks an area.
    tree_d <- suppressWarnings(as.numeric(snap$stemDiameter))
    shrub_d <- suppressWarnings(as.numeric(snap$basalStemDiameter))
    qualifying <- snap$live %in% TRUE & (
      (snap$growthForm %in% c("single bole tree", "multi-bole tree", "small tree") &
         is.finite(tree_d) & tree_d > 0 & tree_d >= 10) |
      (snap$growthForm %in% c("single shrub", "small shrub", "sapling", "small tree") &
         is.finite(shrub_d) & shrub_d > 0))
    return(data.frame(
      site = site, expected_ba = NA_real_, expected_se = NA_real_,
      expected_type = NA_character_, expected_n_plots = 0L,
      expected_record_plots = length(record_ids),
      expected_matched_record_plots = sum(!is.na(record_match)),
      expected_area_eligible_plots = 0L,
      expected_unmatched_record_plots = n_unmatched_plots,
      expected_unmatched_record_rows = n_unmatched_rows,
      expected_tree_class_ba_ha = NA_real_,
      expected_shrub_class_ba_ha = NA_real_,
      expected_tree_class_plots = NA_integer_,
      expected_shrub_class_plots = NA_integer_,
      expected_stand_basis = CASCADE_VEG_STAND_BASIS,
      expected_class_basis = CASCADE_VEG_CLASSIFICATION_BASIS,
      expected_design_status = "unsupported-unmatched-plots",
      expected_design_basis = CASCADE_VEG_DESIGN_BASIS,
      source_unmatched_qualifying_rows = sum(qualifying & is.na(row_match)),
      source_unmatched_plot_ids = paste(sort(record_ids[is.na(record_match)]),
                                          collapse = ','),
      stringsAsFactors = FALSE))
  }

  component <- function(forms, diameter, minimum, area_name) {
    x <- suppressWarnings(as.numeric(snap[[diameter]]))
    keep <- snap$live %in% TRUE & snap$growthForm %in% forms &
      is.finite(x) & x > 0 & x >= minimum
    stems <- snap[keep, , drop = FALSE]
    x <- x[keep]
    if (!nrow(stems)) return(list(ba_ha = 0, n_plots = 0L))
    used <- unique(as.character(stems$plotID))
    area <- suppressWarnings(as.numeric(
      plots[[area_name]][match(used, as.character(plots$plotID))]))
    if (any(!is.finite(area) | area <= 0))
      stop(sprintf("%s vegetation oracle found invalid used area", site),
           call. = FALSE)
    eligible <- area > 50
    if (!any(eligible)) return(list(ba_ha = 0, n_plots = 0L))
    keep_stem <- as.character(stems$plotID) %in% used[eligible]
    list(ba_ha = sum(pi * (x[keep_stem] / 200)^2) /
           (sum(area[eligible]) / 10000),
         n_plots = as.integer(sum(eligible)))
  }
  tree <- component(c("single bole tree", "multi-bole tree", "small tree"),
                    "stemDiameter", 10, "area_trees")
  shrub <- component(c("single shrub", "small shrub", "sapling", "small tree"),
                     "basalStemDiameter", 0, "area_shrub")
  type <- if (tree$ba_ha == 0 && shrub$ba_ha == 0) "forest" else
    if (tree$ba_ha >= shrub$ba_ha) "forest" else "shrubland"
  spec <- if (type == "forest")
    list(forms = c("single bole tree", "multi-bole tree", "small tree"),
         diameter = "stemDiameter", minimum = 10, area = "area_trees") else
    list(forms = c("single shrub", "small shrub", "sapling", "small tree"),
         diameter = "basalStemDiameter", minimum = 0, area = "area_shrub")
  diameter <- suppressWarnings(as.numeric(snap[[spec$diameter]]))
  selected <- snap$live %in% TRUE & snap$growthForm %in% spec$forms &
    is.finite(diameter) & diameter > 0 & diameter >= spec$minimum
  stems <- snap[selected, , drop = FALSE]
  diameter <- diameter[selected]
  if (!nrow(stems)) return(NULL)
  by_plot <- split(seq_len(nrow(stems)), as.character(stems$plotID))
  ba_m2 <- vapply(by_plot, function(ix)
    sum(pi * (diameter[ix] / 200)^2), numeric(1))
  used <- names(ba_m2)
  area <- suppressWarnings(as.numeric(
    plots[[spec$area]][match(used, as.character(plots$plotID))]))
  if (any(!is.finite(area) | area <= 0))
    stop(sprintf("%s vegetation oracle found invalid stand area", site),
         call. = FALSE)
  eligible <- area > 50
  if (!any(eligible)) return(NULL)
  ba_ha <- ba_m2[eligible] / (area[eligible] / 10000)
  record_ids <- unique(as.character(snap$plotID))
  record_area <- suppressWarnings(as.numeric(
    plots[[spec$area]][match(record_ids, as.character(plots$plotID))]))
  data.frame(
    site = site, expected_ba = mean(ba_ha),
    expected_se = if (length(ba_ha) > 1L)
      stats::sd(ba_ha) / sqrt(length(ba_ha)) else NA_real_,
    expected_type = type, expected_n_plots = length(ba_ha),
    expected_record_plots = length(record_ids),
    expected_matched_record_plots = length(record_ids),
    expected_area_eligible_plots =
      sum(is.finite(record_area) & record_area > 50),
    expected_unmatched_record_plots = 0L,
    expected_unmatched_record_rows = 0L,
    expected_tree_class_ba_ha = tree$ba_ha,
    expected_shrub_class_ba_ha = shrub$ba_ha,
    expected_tree_class_plots = tree$n_plots,
    expected_shrub_class_plots = shrub$n_plots,
    expected_stand_basis = CASCADE_VEG_STAND_BASIS,
    expected_class_basis = CASCADE_VEG_CLASSIFICATION_BASIS,
    expected_design_status = "supported",
    expected_design_basis = CASCADE_VEG_DESIGN_BASIS,
    source_unmatched_qualifying_rows = 0L,
    source_unmatched_plot_ids = '',
    stringsAsFactors = FALSE)
}

# Test-owned plot-event (contract v2 and v3) oracle. A literal, loop-by-event
# re-implementation of rulings R1 to R4 and V3-1 to V3-4 written without any
# production adapter helper; the basis constants are only the expected labels.
oracle_veg_event_bundle <- function(b, site) {
  trees <- as.data.frame(b$trees, stringsAsFactors = FALSE)
  plots <- as.data.frame(b$plots, stringsAsFactors = FALSE)
  if (!nrow(trees)) return(NULL)
  is_v3 <- identical(b$contract$id, "NEON-VST-DP1.10098.001-v3")
  tree_forms <- c("single bole tree", "multi-bole tree", "small tree")
  shrub_forms <- c("single shrub", "small shrub", "sapling", "small tree")
  states <- c("sampled_with_records", "sampled_absence", "held_sampling_impractical",
              "held_dendrometer_only", "held_missing_area", "held_opportunity_unknown",
              "held_metric_invalid", "held_identity_conflict",
              "held_presence_record_conflict", "held_opportunity_source_missing")
  if (is_v3) states <- c(states, "supported_legacy_schema", "held_snapshot_event_mismatch")
  pkey <- paste(plots$plotID, plots$eventID, sep = "|")
  tkey <- paste(trees$plotID, trees$eventID, sep = "|")
  tdate <- as.numeric(as.Date(trees$date))
  if (anyDuplicated(pkey) || any(!tkey %in% pkey) || anyNA(tdate))
    stop(sprintf("%s vegetation event oracle found invalid keys or dates", site), call. = FALSE)
  rows_of <- split(seq_len(nrow(trees)), factor(tkey, levels = pkey))
  edate <- vapply(seq_len(nrow(plots)), function(i) {
    ix <- rows_of[[i]]
    if (length(ix)) max(tdate[ix]) else as.numeric(as.Date(plots$date[i]))
  }, numeric(1))
  token <- function(x) { x <- ifelse(is.na(x), "", tolower(trimws(as.character(x))))
    gsub("[^a-z]", "", x) }
  says_absent <- function(x) { t <- token(x)
    t %in% c("n", "no", "absent") | grepl("notpresent", t) | grepl("absent", t) }
  plant <- paste(trees$plotID, trees$individualID, sep = "|")
  channel_info <- list(
    tree = list(forms = tree_forms, d = "stemDiameter", min = 10, area = "area_trees",
                support = "tree_support", reason = "tree_support_reason",
                records = "tree_records", conflict = "tree_identity_conflict_keys",
                own = "treesPresent"),
    shrub = list(forms = shrub_forms, d = "basalStemDiameter", min = 0, area = "area_shrub",
                 support = "shrub_support", reason = "shrub_support_reason",
                 records = "shrub_records", conflict = "shrub_identity_conflict_keys",
                 own = "shrubsPresent"))
  disposition <- function(ch) {
    info <- channel_info[[ch]]
    known <- unique(plant[trees$growthForm %in% info$forms])
    counts_row <- trees$growthForm %in% info$forms |
      (is.na(trees$growthForm) & plant %in% known)
    out <- character(nrow(plots))
    for (i in seq_len(nrow(plots))) {
      st <- plots[[info$support]][i]
      rs <- plots[[info$reason]][i]
      if (is.na(st) || !st %in% states)
        stop(sprintf("%s event oracle met an unknown support state", site), call. = FALSE)
      n_rows <- sum(counts_row[rows_of[[i]]])
      n_form_rows <- sum(trees$growthForm[rows_of[[i]]] %in% info$forms)
      absent_here <- if (ch == "tree") says_absent(plots$treesPresent[i]) else
        says_absent(plots$shrubsPresent[i]) && says_absent(plots$treesPresent[i])
      partial_token <- !token(plots$dataCollected[i]) %in% c("", "allgrowthforms")
      hold <- if (is_v3 && isTRUE(plots[[paste0(ch, "_channel_complete")]][i]))
        "excl_partial_hold_sibling_complete" else "excl_partial_hold"
      vintage_branch <- function() {
        if (partial_token) "excl_vintage_partial"
        else if (as.integer(plots[[info$conflict]][i]) > 0L) "excl_vintage_identity_conflict"
        else if (as.integer(plots[[info$records]][i]) > 0L && absent_here)
          "excl_vintage_presence_conflict"
        else if (n_rows > 0L) "admit"
        else if (absent_here) "absence"
        else "excl_vintage_no_channel_rows"
      }
      if (st == "sampled_with_records" || st == "held_metric_invalid") {
        o <- "admit"
      } else if (st == "sampled_absence") {
        o <- "absence"
      } else if (st == "supported_legacy_schema") {
        o <- vintage_branch()
      } else if (st == "held_opportunity_unknown") {
        if (!is.na(rs) && rs %in% c("samplingImpractical is missing", "dataCollected is missing")) {
          o <- vintage_branch()
        } else if (!is.na(rs) && (startsWith(rs, "dataCollected=") ||
                                  (is_v3 && grepl("dataCollected=partial reviewed as", rs, fixed = TRUE)))) {
          o <- hold
        } else if (identical(rs, "no records and presence does not establish sampled absence")) {
          o <- if (n_form_rows > 0L) "admit" else "excl_no_records_unknown_presence"
        } else stop(sprintf("%s event oracle met an unknown hold reason", site), call. = FALSE)
      } else {
        o <- paste0("excl_", st)
      }
      if (o %in% c("admit", "absence") && partial_token) o <- hold
      a <- suppressWarnings(as.numeric(plots[[info$area]][i]))
      if (o %in% c("admit", "absence") && !(is.finite(a) && a > 50)) o <- "excl_area_missing_or_le50"
      out[i] <- o
    }
    out
  }
  choose <- function(disp) {
    picked <- integer()
    for (p in sort(unique(as.character(plots$plotID)), method = "radix")) {
      ix <- which(plots$plotID == p & disp %in% c("admit", "absence"))
      if (!length(ix)) next
      if (anyNA(edate[ix])) stop(sprintf("%s event oracle met an undated event", site), call. = FALSE)
      best <- ix[edate[ix] == max(edate[ix])]
      if (length(best) > 1L) best <- best[plots$eventID[best] ==
                                             sort(plots$eventID[best], method = "radix")[length(best)]]
      picked <- c(picked, best)
    }
    picked
  }
  # Latest-date rows per individual inside each picked event, then qualifying stems.
  stems_of <- function(picked, info) {
    ix <- unlist(rows_of[picked], use.names = FALSE)
    if (!length(ix)) return(trees[0, , drop = FALSE])
    ev <- trees[ix, , drop = FALSE]
    d0 <- as.numeric(as.Date(ev$date))
    who <- paste(ev$plotID, ev$individualID, sep = "|")
    latest <- ave(d0, who, FUN = max)
    ev <- ev[d0 == latest, , drop = FALSE]
    who <- paste(ev$plotID, ev$individualID, sep = "|")
    sp <- ifelse(is.na(ev$scientificName), "<NA>", trimws(as.character(ev$scientificName)))
    if (any(tapply(sp, who, function(x) length(unique(x))) != 1L))
      stop(sprintf("%s event oracle found conflicting latest species", site), call. = FALSE)
    d <- suppressWarnings(as.numeric(ev[[info$d]]))
    ev$.d <- d
    ev[ev$live %in% TRUE & ev$growthForm %in% info$forms & is.finite(d) & d > 0 &
         d >= info$min, , drop = FALSE]
  }
  area_of <- function(picked, info, plot_ids)
    suppressWarnings(as.numeric(plots[[info$area]][picked][match(plot_ids, plots$plotID[picked])]))
  record_ids <- sort(unique(as.character(trees$plotID)), method = "radix")
  missing_event <- plots$tree_support == "held_opportunity_source_missing" |
    plots$shrub_support == "held_opportunity_source_missing"
  unmatched_ids <- record_ids[vapply(record_ids, function(p)
    all(missing_event[plots$plotID == p]), logical(1))]
  count_string <- function(x) {
    x <- x[!x %in% c("admit", "absence")]
    if (!length(x)) return("")
    u <- sort(unique(x), method = "radix")
    paste(sprintf("%s=%d", u, vapply(u, function(k) sum(x == k), integer(1))), collapse = ";")
  }
  audit <- function(ch, disp, picked, contributing) {
    sup <- plots[[channel_info[[ch]]$support]]
    later <- vapply(picked, function(i)
      edate[i] < max(edate[plots$plotID == plots$plotID[i]], na.rm = TRUE), logical(1))
    at <- edate[picked][match(contributing, plots$plotID[picked])]
    years <- as.integer(format(as.Date(at, origin = "1970-01-01"), "%Y"))
    held_nonlogistical <- sup == "held_sampling_impractical" &
      tolower(trimws(as.character(plots$samplingImpractical))) %in%
        c("extreme weather", "location flooded", "other")
    dist <- sum(vapply(seq_along(contributing), function(k)
      any(plots$plotID == contributing[k] & held_nonlogistical & !is.na(edate) & edate > at[k]),
      logical(1)))
    data.frame(
      expected_source_contract = if (is_v3) "NEON-VST-DP1.10098.001-v3" else
        "NEON-VST-DP1.10098.001-v2",
      expected_event_basis = if (is_v3) CASCADE_VEG_V3_EVENT_RULE else CASCADE_VEG_EVENT_RULE,
      expected_admitted_states = if (is_v3) CASCADE_VEG_V3_EVENT_ADMITTED_STATES else
        CASCADE_VEG_EVENT_ADMITTED_STATES,
      expected_plot_events = nrow(plots),
      expected_admitted_events = sum(disp == "admit"),
      expected_absence_events = sum(disp == "absence"),
      expected_excluded_events = count_string(disp),
      expected_selected_absence_plots = sum(disp[picked] == "absence"),
      expected_selected_vintage_plots = sum(sup[picked] %in% c("held_opportunity_unknown",
                                                              "supported_legacy_schema")),
      expected_later_held_plots = sum(later),
      expected_no_admissible_event_plots = sum(!record_ids %in% plots$plotID[picked]),
      expected_event_year_min = if (length(years)) min(years) else NA_real_,
      expected_event_year_median = if (length(years)) stats::median(years) else NA_real_,
      expected_event_year_max = if (length(years)) max(years) else NA_real_,
      expected_later_nonlogistical_hold_plots = dist,
      stringsAsFactors = FALSE)
  }
  stand_basis <- if (is_v3) CASCADE_VEG_V3_EVENT_STAND_BASIS else CASCADE_VEG_EVENT_STAND_BASIS
  design_basis <- if (is_v3) CASCADE_VEG_V3_EVENT_DESIGN_BASIS else CASCADE_VEG_EVENT_DESIGN_BASIS
  if (length(unmatched_ids)) {
    un_rows <- trees$plotID %in% unmatched_ids
    td <- suppressWarnings(as.numeric(trees$stemDiameter))
    sd0 <- suppressWarnings(as.numeric(trees$basalStemDiameter))
    qualifying <- trees$live %in% TRUE & (
      (trees$growthForm %in% tree_forms & is.finite(td) & td > 0 & td >= 10) |
      (trees$growthForm %in% shrub_forms & is.finite(sd0) & sd0 > 0))
    return(cbind(data.frame(
      site = site, expected_ba = NA_real_, expected_se = NA_real_,
      expected_type = NA_character_, expected_n_plots = 0L,
      expected_record_plots = length(record_ids),
      expected_matched_record_plots = length(record_ids) - length(unmatched_ids),
      expected_area_eligible_plots = 0L,
      expected_unmatched_record_plots = length(unmatched_ids),
      expected_unmatched_record_rows = sum(un_rows),
      expected_tree_class_ba_ha = NA_real_, expected_shrub_class_ba_ha = NA_real_,
      expected_tree_class_plots = NA_integer_, expected_shrub_class_plots = NA_integer_,
      expected_stand_basis = stand_basis,
      expected_class_basis = CASCADE_VEG_EVENT_CLASSIFICATION_BASIS,
      expected_design_status = "unsupported-unmatched-plots",
      expected_design_basis = design_basis,
      source_unmatched_qualifying_rows = sum(qualifying & un_rows),
      source_unmatched_plot_ids = paste(unmatched_ids, collapse = ","),
      stringsAsFactors = FALSE), audit("tree", disposition("tree"), integer(), character())))
  }
  disp <- list(tree = disposition("tree"), shrub = disposition("shrub"))
  picked <- list(tree = choose(disp$tree), shrub = choose(disp$shrub))
  component <- function(ch) {
    info <- channel_info[[ch]]
    s <- stems_of(picked[[ch]], info)
    if (!nrow(s)) return(list(ba_ha = 0, n_plots = 0L))
    used <- unique(as.character(s$plotID))
    a <- area_of(picked[[ch]], info, used)
    if (any(!is.finite(a) | a <= 0)) stop(sprintf("%s event oracle met an invalid area", site), call. = FALSE)
    ok <- a > 50
    if (!any(ok)) return(list(ba_ha = 0, n_plots = 0L))
    keep <- s$plotID %in% used[ok]
    list(ba_ha = sum(pi * (s$.d[keep] / 200)^2) / (sum(a[ok]) / 10000), n_plots = sum(ok))
  }
  tree <- component("tree")
  shrub <- component("shrub")
  type <- if (tree$ba_ha == 0 && shrub$ba_ha == 0) "forest" else
    if (tree$ba_ha >= shrub$ba_ha) "forest" else "shrubland"
  ch <- if (type == "forest") "tree" else "shrub"
  info <- channel_info[[ch]]
  s <- stems_of(picked[[ch]], info)
  if (!nrow(s)) return(NULL)
  ba_m2 <- tapply(pi * (s$.d / 200)^2, as.character(s$plotID), sum)
  a <- area_of(picked[[ch]], info, names(ba_m2))
  ok <- is.finite(a) & a > 50
  if (!any(ok)) return(NULL)
  per <- unname(ba_m2[ok] / (a[ok] / 10000))
  cbind(data.frame(
    site = site, expected_ba = mean(per),
    expected_se = if (length(per) > 1L) stats::sd(per) / sqrt(length(per)) else NA_real_,
    expected_type = type, expected_n_plots = length(per),
    expected_record_plots = length(record_ids),
    expected_matched_record_plots = length(record_ids),
    expected_area_eligible_plots = sum(record_ids %in% plots$plotID[picked[[ch]]]),
    expected_unmatched_record_plots = 0L, expected_unmatched_record_rows = 0L,
    expected_tree_class_ba_ha = tree$ba_ha, expected_shrub_class_ba_ha = shrub$ba_ha,
    expected_tree_class_plots = as.integer(tree$n_plots),
    expected_shrub_class_plots = as.integer(shrub$n_plots),
    expected_stand_basis = stand_basis,
    expected_class_basis = CASCADE_VEG_EVENT_CLASSIFICATION_BASIS,
    expected_design_status = "supported",
    expected_design_basis = design_basis,
    source_unmatched_qualifying_rows = 0L, source_unmatched_plot_ids = "",
    stringsAsFactors = FALSE),
    audit(ch, disp[[ch]], picked[[ch]], names(ba_m2)[ok]))
}

# Source-shape dispatcher for the test-owned oracles. The legacy oracle above is
# unchanged; its rows gain the literal legacy values of the event audit columns.
oracle_veg_bundle <- function(b, site) {
  if (!is.null(b[["contract"]])) return(oracle_veg_event_bundle(b, site))
  out <- oracle_veg_legacy_bundle(b, site)
  if (is.null(out)) return(NULL)
  cbind(out, data.frame(
    expected_source_contract = "legacy-one-row-per-plot",
    expected_event_basis = "none: the legacy source has one row per plot and no plot events",
    expected_admitted_states = NA_character_, expected_plot_events = NA_integer_,
    expected_admitted_events = NA_integer_, expected_absence_events = NA_integer_,
    expected_excluded_events = NA_character_, expected_selected_absence_plots = NA_integer_,
    expected_selected_vintage_plots = NA_integer_, expected_later_held_plots = NA_integer_,
    expected_no_admissible_event_plots = NA_integer_, expected_event_year_min = NA_real_,
    expected_event_year_median = NA_real_, expected_event_year_max = NA_real_,
    expected_later_nonlogistical_hold_plots = NA_integer_, stringsAsFactors = FALSE))
}
# Hand-check the event oracle against the synthetic fixture's hand arithmetic.
v2_oracle <- oracle_veg_event_bundle(v2_bundle, "ABBY")
check(isTRUE(all.equal(v2_oracle$expected_ba, v2_expected_ba, tolerance = 1e-14)) &&
        isTRUE(all.equal(v2_oracle$expected_se, v2_expected_se, tolerance = 1e-14)) &&
        isTRUE(all.equal(v2_oracle$expected_tree_class_ba_ha, v2_expected_tree_class, tolerance = 1e-14)) &&
        isTRUE(all.equal(v2_oracle$expected_shrub_class_ba_ha, v2_expected_shrub_class, tolerance = 1e-14)) &&
        v2_oracle$expected_n_plots == 6L && v2_oracle$expected_area_eligible_plots == 8L &&
        v2_oracle$expected_later_held_plots == 4L && v2_oracle$expected_selected_vintage_plots == 3L &&
        v2_oracle$expected_later_nonlogistical_hold_plots == 1L &&
        identical(v2_oracle$expected_excluded_events, v2_audit$excluded_events),
      "test-owned vegetation event oracle reproduces the fixture's hand arithmetic")

# Referee D1 and D2 (cedar, 2026-10-22). A second ABBY-shaped v2 fixture:
#   ABBY_010: pre-2020 vintage event with shrubsPresent N but treesPresent Y and a
#     sapling (bsd 2) plus a small tree (bsd 3). Saplings and small trees are tree
#     juveniles, so the shrub channel is not in presence conflict (D1): admitted.
#   ABBY_011: the same with both presence fields N: presence conflict in both channels.
#   ABBY_012: 2016 sampled (shrub S12 bsd 5, tree T12 d 20); 2023 no-records event
#     whose only row is status-only (growthForm NA) for S12. Status-only rows do not
#     admit a no-records event (D2), so the shrub channel falls back to 2016.
#   ABBY_013: no-records event with one small tree row (bsd 2): admitted in both channels.
d12_no_records <- "no records and presence does not establish sampled absence"
d12_plots <- rbind(
  v2_event("ABBY_010", "vst_ABBY_2017", "2017-06-01", "held_opportunity_unknown", v2_vintage,
           treesPresent = "Y", shrubsPresent = "N", records = 2L),
  v2_event("ABBY_011", "vst_ABBY_2017", "2017-06-01", "held_opportunity_unknown", v2_vintage,
           treesPresent = "N", shrubsPresent = "N", records = 1L),
  v2_event("ABBY_012", "vst_ABBY_2016", "2016-06-01", "sampled_with_records", "sampled", records = 2L),
  v2_event("ABBY_012", "vst_ABBY_2023", "2023-06-01", "held_opportunity_unknown", d12_no_records,
           records = 0L),
  v2_event("ABBY_013", "vst_ABBY_2023", "2023-06-01", "held_opportunity_unknown", d12_no_records,
           records = 0L))
d12_trees <- rbind(
  v2_tree("ABBY_010", "vst_ABBY_2017", "P10", "2017-06-01", NA, growthForm = "sapling", bsd = 2),
  v2_tree("ABBY_010", "vst_ABBY_2017", "Q10", "2017-06-01", NA, growthForm = "small tree", bsd = 3),
  v2_tree("ABBY_011", "vst_ABBY_2017", "P11", "2017-06-01", NA, growthForm = "sapling", bsd = 2),
  v2_tree("ABBY_012", "vst_ABBY_2016", "S12", "2016-06-01", NA, growthForm = "single shrub", bsd = 5),
  v2_tree("ABBY_012", "vst_ABBY_2016", "T12", "2016-06-01", 20),
  v2_tree("ABBY_012", "vst_ABBY_2023", "S12", "2023-06-01", NA, live = FALSE, growthForm = NA),
  v2_tree("ABBY_013", "vst_ABBY_2023", "Q13", "2023-06-01", NA, growthForm = "small tree", bsd = 2))
d12_bundle <- list(trees = d12_trees, plots = d12_plots, contract = v2_contract)
# Hand arithmetic. Shrub component / pi: ABBY_010 (2, 3) 0.000325 + ABBY_012 2016
# (5) 0.000625 + ABBY_013 (2) 0.0001 = 0.00105 m2 over three 400 m2 plots (0.12 ha).
# Tree component: T12 (20) 0.01 / pi m2 over ABBY_012 (0.04 ha), so the site is forest.
d12_expected_shrub <- pi * 0.00105 / 0.12
d12_expected_tree <- pi * 0.01 / 0.04
d12_site <- cascade_veg_event_site(d12_trees, d12_plots, "ABBY")
d12_oracle <- oracle_veg_event_bundle(d12_bundle, "ABBY")
d12_shrub_sel <- cascade_veg_event_selection(d12_plots, d12_trees, "shrub", "ABBY")
check(identical(cascade_veg_event_disposition(d12_plots, d12_trees, "shrub", "ABBY"),
                c("admit", "excl_vintage_presence_conflict", "admit",
                  "excl_no_records_unknown_presence", "admit")) &&
        identical(cascade_veg_event_disposition(d12_plots, d12_trees, "tree", "ABBY"),
                  c("admit", "excl_vintage_presence_conflict", "admit",
                    "excl_no_records_unknown_presence", "admit")) &&
        identical(d12_shrub_sel$selected$eventID[d12_shrub_sel$selected$plotID == "ABBY_012"],
                  "vst_ABBY_2016"),
      "vegetation v2 shrub presence conflict reads both presence fields and status-only rows do not admit a no-records event")
check(identical(d12_site$type, "forest") &&
        isTRUE(all.equal(d12_site$structure$shrub_ba_ha, d12_expected_shrub, tolerance = 1e-14)) &&
        isTRUE(all.equal(d12_site$structure$tree_ba_ha, d12_expected_tree, tolerance = 1e-14)) &&
        d12_site$structure$shrub_n_plots == 3L && d12_site$structure$tree_n_plots == 1L &&
        isTRUE(all.equal(d12_oracle$expected_shrub_class_ba_ha, d12_expected_shrub, tolerance = 1e-14)) &&
        isTRUE(all.equal(d12_oracle$expected_tree_class_ba_ha, d12_expected_tree, tolerance = 1e-14)) &&
        d12_oracle$expected_shrub_class_plots == 3L &&
        identical(d12_oracle$expected_excluded_events,
                  "excl_no_records_unknown_presence=1;excl_vintage_presence_conflict=1") &&
        identical(d12_oracle$expected_excluded_events, d12_site$audit$excluded_events),
      "vegetation v2 D1/D2 fixture: adapter and test-owned oracle match hand arithmetic")

# ---- Vegetation contract v3 (NEON-VST-DP1.10098.001-v3, rulings V3-1 to V3-6) ----
# The v2 fixture relabelled the way the sibling's v3 build relabels it, plus:
#   ABBY_001: the 2019 T1 row at 2019-07-01 is flagged superseded (the date rule
#     drops it anyway) and T2 gains a same-date duplicate flagged duplicate_of_uid
#     (exact duplicates are retained, so it counts twice, as under v2).
#   ABBY_007: a same-date row T72 (10 cm) flagged superseded is still a stem.
#   ABBY_014: supported_legacy_schema with dataCollected=partial: held.
#   ABBY_015: held_snapshot_event_mismatch only: no admissible event.
#   ABBY_016: 2021 sampled_with_records, dataCollected=partial, tree channel
#     complete: held as excl_partial_hold_sibling_complete; falls back to 2016.
#   ABBY_017: the same with the tree channel not complete: excl_partial_hold.
v3_legacy_reason <-
  "legacy schema before 2020-03-10: sampling opportunity assumed (NEON changelog 16306)"
v3_plots <- rbind(
  v2_plots,
  v2_event("ABBY_014", "vst_ABBY_2018", "2018-06-01", "held_opportunity_unknown", v2_vintage,
           dataCollected = "partial"),
  v2_event("ABBY_015", "vst_ABBY_2022", "2022-06-01", "held_snapshot_event_mismatch",
           "snapshot rows disagree with the event table"),
  v2_event("ABBY_016", "vst_ABBY_2016", "2016-06-01", "sampled_with_records", "sampled"),
  v2_event("ABBY_016", "vst_ABBY_2021", "2021-06-01", "sampled_with_records", "sampled",
           dataCollected = "partial"),
  v2_event("ABBY_017", "vst_ABBY_2016", "2016-06-01", "sampled_with_records", "sampled"),
  v2_event("ABBY_017", "vst_ABBY_2021", "2021-06-01", "sampled_with_records", "sampled",
           dataCollected = "partial"))
v3_relabel <- v3_plots$tree_support == "held_opportunity_unknown" &
  v3_plots$tree_support_reason == v2_vintage
v3_plots$tree_support[v3_relabel] <- "supported_legacy_schema"
v3_plots$shrub_support[v3_relabel] <- "supported_legacy_schema"
v3_plots$tree_support_reason[v3_relabel] <- v3_legacy_reason
v3_plots$shrub_support_reason[v3_relabel] <- v3_legacy_reason
v3_plots$partial_event_rule_id <- NA_character_
v3_plots$tree_channel_complete <- NA
v3_plots$shrub_channel_complete <- NA
v3_partial <- !is.na(v3_plots$dataCollected) & v3_plots$dataCollected == "partial"
v3_plots$partial_event_rule_id[v3_partial] <- "VST-PARTIAL-TEST"
v3_plots$tree_channel_complete[v3_partial] <- FALSE
v3_plots$shrub_channel_complete[v3_partial] <- FALSE
v3_plots$tree_channel_complete[v3_plots$plotID == "ABBY_016" &
                                 v3_plots$eventID == "vst_ABBY_2021"] <- TRUE
v3_trees <- rbind(
  v2_trees,
  v2_tree("ABBY_001", "vst_ABBY_2019", "T2", "2019-08-01", 20),
  v2_tree("ABBY_007", "vst_ABBY_2019", "T72", "2019-07-15", 10),
  v2_tree("ABBY_014", "vst_ABBY_2018", "T140", "2018-06-01", 30),
  v2_tree("ABBY_015", "vst_ABBY_2022", "T150", "2022-06-01", 30),
  v2_tree("ABBY_016", "vst_ABBY_2016", "T160", "2016-06-01", 16),
  v2_tree("ABBY_016", "vst_ABBY_2021", "T160", "2021-06-01", 50),
  v2_tree("ABBY_017", "vst_ABBY_2016", "T170", "2016-06-01", 18),
  v2_tree("ABBY_017", "vst_ABBY_2021", "T170", "2021-06-01", 60))
v3_trees$plant_id <- paste(v3_trees$plotID, v3_trees$individualID, sep = ":")
v3_trees$superseded_in_event <- (v3_trees$plotID == "ABBY_001" & v3_trees$individualID == "T1" &
                                   v3_trees$date == as.Date("2019-07-01")) |
  v3_trees$individualID == "T72"
v3_trees$duplicate_of_uid <- ""
v3_trees$duplicate_of_uid[nrow(v2_trees) + 1L] <- "uid-ABBY_001-T2-2019"
v3_contract <- list(id = "NEON-VST-DP1.10098.001-v3", version = 3L)
v3_bundle <- list(trees = v3_trees, plots = v3_plots, contract = v3_contract)
# Hand arithmetic. Per-plot basal area / pi (m2/ha) = sum((d/200)^2) / 0.04 ha:
#   ABBY_001 (32, 20, 20) 1.14; ABBY_002 (24) 0.36; ABBY_003 (20) 0.25;
#   ABBY_007 (30, 10) 0.625; ABBY_008 (15) 0.140625; ABBY_009 (12) 0.09;
#   ABBY_016 (16) 0.16; ABBY_017 (18) 0.2025.
v3_per_plot <- pi * c(1.14, 0.36, 0.25, 0.625, 0.140625, 0.09, 0.16, 0.2025)
v3_expected_ba <- mean(v3_per_plot)
v3_expected_se <- stats::sd(v3_per_plot) / sqrt(8)
# Tree component: pi * 0.118725 m2 over eight 400 m2 plots (0.32 ha).
v3_expected_tree_class <- pi * 0.118725 / 0.32
v3_site <- cascade_veg_event_site(v3_trees, v3_plots, "ABBY", "v3")
v3_oracle <- oracle_veg_event_bundle(v3_bundle, "ABBY")
v3_tree_disp <- cascade_veg_event_disposition(v3_plots, v3_trees, "tree", "ABBY", "v3")
v3_shrub_disp <- cascade_veg_event_disposition(v3_plots, v3_trees, "shrub", "ABBY", "v3")
v3_stop <- function(trees = v3_trees, plots = v3_plots, contract = v3_contract)
  expect_error({
    b <- list(trees = trees, plots = plots, contract = contract)
    shape <- cascade_veg_bundle_shape(b, "ABBY")
    cascade_veg_event_site(trees, plots, "ABBY", shape)
  })
v3_bad_state <- v3_plots; v3_bad_state$tree_support[2] <- "supported_maybe"
v3_no_complete <- v3_plots; v3_no_complete$tree_channel_complete <- NULL
check(identical(cascade_veg_bundle_shape(v3_bundle, "ABBY"), "v3") &&
        identical(cascade_veg_resolve_shape(list(ABBY = "v3", BART = NULL, SRER = "v3")), "v3") &&
        v3_stop(contract = list(id = "NEON-VST-DP1.10098.001-v3", version = 2L)) &&
        v3_stop(contract = list(id = "NEON-VST-DP1.10098.001-v4", version = 4L)) &&
        v3_stop(plots = v3_bad_state) && v3_stop(plots = v3_no_complete) &&
        expect_error(cascade_veg_resolve_shape(list(ABBY = "v2", BART = "v3"))) &&
        expect_error(cascade_veg_event_site(v3_trees, v3_plots, "ABBY", "v2")) &&
        expect_error(cascade_veg_event_site(v3_trees, v3_plots, "ABBY", "v4")),
      "vegetation v3 shape resolves; wrong version, unknown id or state, a v2/v3 mix and v3 states read as v2 stop")
check(identical(v3_tree_disp,
                c("admit", "admit", "excl_held_sampling_impractical", "admit",
                  "admit", "excl_vintage_no_channel_rows", "admit", "absence",
                  "admit", "admit", "excl_held_sampling_impractical", "admit",
                  "admit", "excl_partial_hold", "admit", "excl_area_missing_or_le50",
                  "excl_vintage_partial", "excl_held_snapshot_event_mismatch",
                  "admit", "excl_partial_hold_sibling_complete",
                  "admit", "excl_partial_hold")) &&
        identical(v3_shrub_disp[20], "excl_partial_hold") &&
        identical(v3_tree_disp[1:16],
                  cascade_veg_event_disposition(v2_plots, v2_trees, "tree", "ABBY")),
      "vegetation v3 supported_legacy_schema takes the v2 vintage outcome; partial events are held, sibling-complete ones countably")
check(isTRUE(v3_site$supported) && identical(v3_site$type, "forest") &&
        isTRUE(all.equal(v3_site$stand$ba_ha, v3_expected_ba, tolerance = 1e-14)) &&
        isTRUE(all.equal(v3_site$stand$ba_se, v3_expected_se, tolerance = 1e-14)) &&
        v3_site$stand$n_plots == 8L &&
        isTRUE(all.equal(v3_site$structure$tree_ba_ha, v3_expected_tree_class, tolerance = 1e-14)) &&
        isTRUE(all.equal(v3_site$structure$shrub_ba_ha, v2_expected_shrub_class, tolerance = 1e-14)) &&
        v3_site$audit$superseded_rows == 1L && v3_site$audit$duplicate_rows == 1L &&
        is.na(v2_site$audit$superseded_rows) && is.na(v2_site$audit$duplicate_rows) &&
        identical(v3_site$audit$excluded_events,
                  paste0("excl_area_missing_or_le50=1;excl_held_sampling_impractical=2;",
                         "excl_held_snapshot_event_mismatch=1;excl_partial_hold=2;",
                         "excl_partial_hold_sibling_complete=1;excl_vintage_no_channel_rows=1;",
                         "excl_vintage_partial=1")) &&
        v3_site$audit$selected_vintage_plots == 3L &&
        v3_site$audit$no_admissible_event_plots == 3L,
      "vegetation v3 stand counts flagged duplicate and superseded rows exactly as v2 does (hand arithmetic)",
      sprintf("%.6f m2/ha from 8 plots", v3_expected_ba))
v3_audit_cols <- c("plot_events", "admitted_events", "absence_events", "excluded_events",
                   "selected_absence_plots", "selected_vintage_plots", "later_held_plots",
                   "no_admissible_event_plots", "event_year_min", "event_year_median",
                   "event_year_max", "later_nonlogistical_hold_plots")
check(isTRUE(all.equal(v3_oracle$expected_ba, v3_expected_ba, tolerance = 1e-14)) &&
        isTRUE(all.equal(v3_oracle$expected_ba, v3_site$stand$ba_ha, tolerance = 1e-14)) &&
        isTRUE(all.equal(v3_oracle$expected_se, v3_site$stand$ba_se, tolerance = 1e-14)) &&
        v3_oracle$expected_n_plots == v3_site$stand$n_plots &&
        identical(v3_oracle$expected_type, v3_site$type) &&
        isTRUE(all.equal(v3_oracle$expected_tree_class_ba_ha, v3_site$structure$tree_ba_ha,
                         tolerance = 1e-14)) &&
        isTRUE(all.equal(v3_oracle$expected_shrub_class_ba_ha, v3_site$structure$shrub_ba_ha,
                         tolerance = 1e-14)) &&
        v3_oracle$expected_area_eligible_plots == v3_site$audit$area_eligible_plots &&
        all(vapply(v3_audit_cols, function(k)
          identical(as.character(v3_oracle[[paste0("expected_", k)]]),
                    as.character(v3_site$audit[[k]])), logical(1))) &&
        identical(v3_oracle$expected_source_contract, "NEON-VST-DP1.10098.001-v3"),
      "vegetation v3 fixture: adapter equals the test-owned oracle on stand, classification and audit")
v3_text <- cascade_veg_event_text("v3")
v2_text <- cascade_veg_event_text("v2")
check(identical(v3_text$contract, "NEON-VST-DP1.10098.001-v3") &&
        grepl("(contract v3)", v3_text$stand, fixed = TRUE) &&
        grepl("contract v3 support", v3_text$design, fixed = TRUE) &&
        grepl("supported_legacy_schema", v3_text$admitted, fixed = TRUE) &&
        grepl("pre-2020 field gap", v3_text$admitted, fixed = TRUE) &&
        !any(grepl("contract v2", unlist(v3_text), fixed = TRUE)) &&
        identical(v2_text, list(
          contract = "NEON-VST-DP1.10098.001-v2", rule = CASCADE_VEG_EVENT_RULE,
          admitted = CASCADE_VEG_EVENT_ADMITTED_STATES, stand = CASCADE_VEG_EVENT_STAND_BASIS,
          class = CASCADE_VEG_EVENT_CLASSIFICATION_BASIS, design = CASCADE_VEG_EVENT_DESIGN_BASIS)) &&
        identical(CASCADE_VEG_EVENT_STAND_BASIS, paste(
          "mean live basal area per hectare over plots whose selected event has at",
          "least one qualifying live stem; per plot and channel the selected event is",
          "the latest admissible NEON plot event (contract v2), its latest-date rows",
          "per individual are stems, exact duplicate rows retained, each divided by",
          "that event's own channel area (>50 m2); stems are never carried across",
          "events, and plots without a qualifying stem are not imputed as zero")),
      "vegetation basis texts name contract v3 under v3 and stay the v2 strings under v2")

adapter_source <- paste(readLines("R/source_adapters.R", warn = FALSE), collapse = "\n")
helper_source_text <- paste(readLines("R/cascade_helpers.R", warn = FALSE), collapse = "\n")
build_source <- paste(readLines("scripts/build_cascade.R", warn = FALSE), collapse = "\n")
check(!grepl("source\\s*\\(", adapter_source),
      "reviewed source adapters never execute sibling repository code")
check(all(vapply(c(
        'cascade_bundle_table(b, "trees", "vegetation", site)',
        'cascade_bundle_table(b, "plots", "vegetation", site)'),
      grepl, logical(1), x = build_source, fixed = TRUE)),
      "every existing vegetation bundle fails closed")
# The eight feed products are read through the validator, from the feed file only;
# the readers that recomputed their numbers are gone and nothing calls them. The
# aquatic feeds are assembled apart and never join the terrestrial table.
adapter_gone <- c("ann_plant", "ann_mammal", "ann_bird", "ann_mosq", "cascade_mammal_",
                  "CASCADE_MAMMAL_", "CASCADE_PLANT_OCC_REQUIRED", "CASCADE_BIRD_OBS_REQUIRED",
                  "CASCADE_MOSQ_", "cascade_mosq_effort", "mammal_mnka", "MAMMAL_SHAPE",
                  "ann_beetle", "CASCADE_BEETLE_REQUIRED", "beetle_catch_event_trap_nights",
                  "beetle_total_catch")
check(grepl("cascade_feed_read(file.path(APP[[p]], CASCADE_FEED_FILE), p, label = p)", build_source, fixed = TRUE) &&
        grepl("TERRESTRIAL_FEEDS <- FEEDS[setdiff(names(FEEDS), CASCADE_AQUATIC_PRODUCTS)]",
              build_source, fixed = TRUE) &&
        grepl("cascade_feed_assemble(TERRESTRIAL_FEEDS,", build_source, fixed = TRUE) &&
        grepl("cascade_feed_assemble(AQUATIC_FEEDS, AQUATIC_SITES,", build_source, fixed = TRUE) &&
        !grepl("cascade_feed_assemble(FEEDS,", build_source, fixed = TRUE) &&
        !any(vapply(adapter_gone, grepl, logical(1), x = paste(adapter_source, build_source,
                                                                 helper_source_text, collapse = "\n"),
                    fixed = TRUE)),
      "eight products are read from their feeds, the aquatic two apart; the old readers are gone")
check(!grepl("round\\s*\\(", build_source),
      "analytical annual fields retain full precision in the built artifact")
check(!any(vapply(list(oracle_veg_bundle, oracle_veg_legacy_bundle, oracle_veg_event_bundle),
                  function(f) grepl("cascade_(tree_snapshot|classify_structure|stand|woody|vegetation_design|structure_evidence|live_only|plot_design|size_spec|veg_)",
                                    paste(deparse(body(f)), collapse = "\n")), logical(1))),
      "vegetation source oracle is independent of production adapter formulas")

required_files <- c("data/cascade.rds", "data/search_index.rds",
                    "data/cascade_meta.rds", "data/neon-cascade-codebook.csv")
check(all(file.exists(required_files)), "all generated artifacts exist",
      paste(basename(required_files), collapse = ", "))

cascade <- readRDS("data/cascade.rds")
search <- readRDS("data/search_index.rds")
meta_companion <- readRDS("data/cascade_meta.rds")
check(!length(cascade_artifact_text_issues(cascade, "cascade")) &&
        !length(cascade_artifact_text_issues(search, "search")) &&
        !length(cascade_artifact_text_issues(meta_companion, "meta")),
      "all RDS character fields satisfy the UTF-8 serialization contract")
cross_locale_read <- local({
  old_ctype <- Sys.getlocale("LC_CTYPE")
  on.exit(suppressWarnings(Sys.setlocale("LC_CTYPE", old_ctype)), add = TRUE)
  active <- ""
  for (candidate in c(".UTF-8", "C.UTF-8", "en_US.UTF-8")) {
    selected <- suppressWarnings(Sys.setlocale("LC_CTYPE", candidate))
    if (!is.na(selected) && nzchar(selected) && grepl("UTF-?8", selected, ignore.case = TRUE)) {
      active <- selected
      break
    }
  }
  if (!nzchar(active)) return(list(ok = FALSE, locale = "no UTF-8 locale available"))
  reopened <- tryCatch(
    lapply(c("data/cascade.rds", "data/search_index.rds", "data/cascade_meta.rds"), readRDS),
    error = identity)
  ok <- is.list(reopened) && !inherits(reopened, "error") &&
    !length(cascade_artifact_text_issues(reopened, "cross-locale"))
  list(ok = ok, locale = active)
})
check(cross_locale_read$ok, "RDS artifacts reopen under an independent UTF-8 locale",
      cross_locale_read$locale)
raw_arrow <- rawToChar(as.raw(c(0xE2, 0x86, 0x92)))
raw_dash <- rawToChar(as.raw(c(0xE2, 0x80, 0x93)))
encoding_fixture <- list(arrow = raw_arrow, dash = raw_dash)
encoding_issues <- cascade_artifact_text_issues(encoding_fixture, "unknown")
check(sum(grepl("unmarked non-ASCII", encoding_issues, fixed = TRUE)) == 2L,
      "unmarked UTF-8 text is rejected consistently across locales")
foreign_fixture <- rawToChar(as.raw(c(0xE2, 0x86, 0x92)))
Encoding(foreign_fixture) <- "latin1"
foreign_issues <- cascade_artifact_text_issues(list(arrow = foreign_fixture), "foreign-mark")
check(sum(grepl("unmarked non-ASCII", foreign_issues, fixed = TRUE)) == 1L &&
        sum(grepl("changes during UTF-8 serialization", foreign_issues, fixed = TRUE)) == 1L,
      "foreign-marked text that changes during UTF-8 serialization is rejected")
encoding_fixture <- cascade_normalize_artifact_text(encoding_fixture)
check(!length(cascade_artifact_text_issues(encoding_fixture, "normalized")) &&
        identical(Encoding(encoding_fixture$arrow), "UTF-8") &&
        identical(charToRaw(enc2utf8(encoding_fixture$arrow)), as.raw(c(0xE2, 0x86, 0x92))),
      "artifact normalization preserves bytes and marks non-ASCII UTF-8")
control_fixture <- list(label = paste0("bad", intToUtf8(6L), intToUtf8(18L)))
check(length(cascade_artifact_text_issues(control_fixture, "control")) == 1L &&
        grepl("6,18", cascade_artifact_text_issues(control_fixture, "control"), fixed = TRUE),
      "artifact text contract rejects C0 control code points")
bundle_md5 <- unname(tools::md5sum("data/cascade.rds"))

check_cols(cascade, c("annual", "annual_long", "signals", "priors", "settings", "codebook", "suite_links",
                      "pooled", "response_summary", "cards", "link_pairs", "site_meta", "meta"),
           "cascade top-level schema")
check(identical(cascade$meta$schema_version, CASCADE_BUNDLE_SCHEMA_VERSION), "cascade schema version",
      cascade$meta$schema_version %||% "<missing>")
check(identical(cascade$meta$tier_rule, TIER_RULE_VERSION), "bundle/helper tier-rule parity",
      TIER_RULE_VERSION)
check(identical(cascade$meta$priors_status, PRIOR_TABLE_STATUS) &&
        grepl("not a fresh test", PRIOR_TABLE_STATUS, fixed = TRUE),
      "bundle carries the disclosure that the driver table was not written blind")
# The Atlas holds no driver list and no climate rule of its own. The bundle names
# the suite climate bundle and the driver table it was built from, byte for byte.
clim <- readRDS("data/climate.rds")
same_table <- function(a, b) {
  utf8 <- function(d) {
    d <- as.data.frame(d, stringsAsFactors = FALSE)
    chr <- vapply(d, is.character, logical(1))
    d[chr] <- lapply(d[chr], enc2utf8)
    rownames(d) <- NULL
    d
  }
  isTRUE(all.equal(utf8(a), utf8(b), check.attributes = FALSE))
}
# The weather file keeps the copy of the table it was built with (2026-12-1); the
# layer reads the stated drivers from data/driver_priors.csv beside it, so the
# table the bundle names is the CSV's, whose md5 the layer itself pins.
priors_csv <- utils::read.csv("data/driver_priors.csv", stringsAsFactors = FALSE,
                              fileEncoding = "UTF-8")
layer_pins <- new.env()
eval(parse(text = grep("^CLIMATE_PRIORS_(MD5|VERSION) <- ",
                       readLines("R/climate.R", warn = FALSE), value = TRUE)), envir = layer_pins)
check(identical(clim$meta$schema, CASCADE_CLIMATE_SCHEMA) &&
        identical(cascade$meta$climate_schema, CASCADE_CLIMATE_SCHEMA) &&
        identical(cascade$meta$climate_md5, unname(tools::md5sum("data/climate.rds"))) &&
        identical(cascade$meta$priors_md5, unname(tools::md5sum("data/driver_priors.csv"))) &&
        identical(cascade$meta$priors_md5, layer_pins$CLIMATE_PRIORS_MD5) &&
        identical(cascade$meta$priors_version, layer_pins$CLIMATE_PRIORS_VERSION) &&
        identical(cascade$meta$priors_version, unique(as.character(priors_csv$version))) &&
        identical(cascade$meta$climate_aquatic_md5, unname(tools::md5sum("data/climate_aquatic.rds"))) &&
        identical(cascade$meta$climate_doi, clim$meta$doi) &&
        identical(as.integer(cascade$meta$climate_years), as.integer(clim$meta$years)),
      "bundle names the exact climate bundle and driver table it was built from",
      sprintf("driver table %s", cascade$meta$priors_version))
removed_names <- c("link_stat", "site_links", "perm_p_circular", "perm_circular_result",
                   "circular_block_boot_cor", "stable_link_seed", "pooled_links",
                   "signmatch_score", "exp_adj_p", "biome_class", "biome_of", "biome_label",
                   "pulse_paths", "PRIOR_FAMILY_VERSION", "PRIOR_FAMILY_STATUS",
                   "BIOME_CLASS_METHOD", "ESTIMATOR_SENSITIVITY_VERSION",
                   "ann_plant", "ann_mammal", "ann_bird", "ann_mosq", "cascade_mammal_annual",
                   "cascade_mammal_effort_events", "cascade_mammal_month_index",
                   "cascade_mammal_bundle_shape", "cascade_mosq_effort_text",
                   "CASCADE_MAMMAL_REQUIRED", "CASCADE_PLANT_OCC_REQUIRED",
                   "CASCADE_BIRD_OBS_REQUIRED", "CASCADE_MOSQ_OBS_REQUIRED")
helper_source <- paste(readLines("R/cascade_helpers.R", warn = FALSE), collapse = "\n")
check(!any(vapply(removed_names, exists, logical(1), envir = .GlobalEnv, inherits = FALSE)) &&
        !any(c("prior_family_version", "prior_family_status", "vote_overlap",
               "estimator_sensitivity_version") %in% names(cascade$meta)) &&
        !grepl("tribble\\s*\\(\\s*~from", build_source) &&
        !grepl("perm_circular|circular_block_boot|PRIOR_FAMILY|biome_class", build_source) &&
        !grepl("\\bsample\\s*\\(|set\\.seed\\s*\\(", build_source) &&
        !grepl("\\bsample\\s*\\(|set\\.seed\\s*\\(", helper_source) &&
        grepl('climate_load("data/climate.rds")', build_source, fixed = TRUE) &&
        grepl("cascade_site_stated_links(CLIM", build_source, fixed = TRUE) &&
        grepl("climate_driver_test(", helper_source, fixed = TRUE),
      "the Atlas's own prior family, circular-shift null and biome heuristic are gone; the suite test is the only test")
check(identical(cascade$meta$greenup_index_version, GREENUP_INDEX_VERSION) &&
        identical(cascade$meta$greenup_index_note, GREENUP_INDEX_NOTE) &&
        grepl("future refreshes can revise historical", cascade$meta$greenup_index_note,
              fixed = TRUE),
      "bundle carries retrospective green-up snapshot lineage")
check(identical(cascade$meta$trend_sensitivity_version, TREND_SENSITIVITY_VERSION) &&
        identical(cascade$meta$trend_sensitivity_note, TREND_SENSITIVITY_NOTE),
      "bundle carries exact trend-sensitivity lineage")
check(identical(cascade$meta$spatial_sensitivity_version, SPATIAL_SENSITIVITY_VERSION) &&
        identical(cascade$meta$spatial_sensitivity_note, SPATIAL_SENSITIVITY_NOTE) &&
        identical(unname(cascade$meta$data_caveats[["spatial_sensitivity"]]),
                  SPATIAL_SENSITIVITY_NOTE),
      "bundle carries exact spatial-sensitivity lineage")
check(is.finite(cascade$meta$last_complete_year), "last-complete-year recorded",
      as.character(cascade$meta$last_complete_year))
check(grepl(clim$meta$doi, unname(cascade$meta$data_caveats[["weather"]]), fixed = TRUE) &&
        grepl(sprintf("%d to %d", as.integer(clim$meta$years[1]), as.integer(clim$meta$years[2])),
              unname(cascade$meta$data_caveats[["weather"]]), fixed = TRUE) &&
        grepl("modelled", unname(cascade$meta$data_caveats[["weather"]]), fixed = TRUE),
      "weather caveat names Daymet's DOI and years from the climate bundle and says the grid is modelled")

annual <- cascade$annual
signals <- cascade$signals
priors <- cascade$priors
settings <- cascade$settings
suite <- cascade$suite_links
pooled <- cascade$pooled
response_summary <- cascade$response_summary
cards <- cascade$cards
link_pairs <- cascade$link_pairs
site_meta <- cascade$site_meta

annual_sites <- sort(unique(annual$site))
check(!anyDuplicated(site_meta$site) && setequal(site_meta$site, annual_sites) &&
        setequal(site_meta$site, unique(suite$site)) &&
        !anyDuplicated(settings$site) && setequal(settings$site, annual_sites),
      "site metadata, climate settings, annual rows and stated links cover the same sites",
      sprintf("%d sites", length(annual_sites)))
domain_row <- match(site_meta$site, neon_sites$site)
expected_domain <- as.character(neon_sites$domain[domain_row])
clim_set <- clim$settings[match(site_meta$site, clim$settings$site), , drop = FALSE]
check(!anyNA(domain_row) && !anyNA(expected_domain) &&
        identical(as.character(site_meta$domain), expected_domain) &&
        !anyNA(clim_set$site) &&
        identical(enc2utf8(as.character(site_meta$setting)), enc2utf8(as.character(clim_set$setting))) &&
        identical(enc2utf8(as.character(site_meta$setting_label)),
                  enc2utf8(as.character(clim_set$setting_label))) &&
        identical(enc2utf8(as.character(site_meta$setting_fact)), enc2utf8(as.character(clim_set$fact))) &&
        identical(enc2utf8(as.character(site_meta$setting_rule)), enc2utf8(as.character(clim_set$rule))),
      "each site's NEON domain is the site table's and its climate setting is the climate bundle's")
# The driver table is the one the layer's own loader reads: the terrestrial rows of
# data/driver_priors.csv, never the older copy kept inside the weather file.
layer_env <- new.env()
eval(parse(file = "R/climate.R", encoding = "UTF-8", keep.source = FALSE), envir = layer_env)
clim_loaded <- layer_env$climate_load("data/climate.rds")
check(same_table(settings, clim$settings[clim$settings$site %in% annual_sites, , drop = FALSE]) &&
        !is.null(clim_loaded) && same_table(priors, clim_loaded$priors) &&
        identical(unique(as.character(priors$version)), cascade$meta$priors_version) &&
        nrow(priors) < nrow(priors_csv),
      "the bundle's climate settings and driver table are the suite's, unchanged",
      sprintf("%d settings, %d terrestrial driver rows of %d", nrow(settings), nrow(priors), nrow(priors_csv)))
# The page keeps a statistic on one line with a copy of the layer's climate_nbsp()
# in R/cascade_helpers.R (the layer is never deployed). The copy must be the
# layer's function and give the layer's bytes on every line stored in the bundle,
# and the stored lines stay plain: the downloads, the report and the PDF read them.
stored_text <- function(x) {
  if (is.factor(x)) x <- as.character(x)
  if (is.character(x)) return(x[!is.na(x)])
  if (is.list(x)) return(unlist(lapply(unname(x), stored_text), use.names = FALSE))
  character()
}
stored_lines <- unique(stored_text(cascade))
nbsp_char <- intToUtf8(160L)
has_copy <- exists("climate_nbsp", envir = .GlobalEnv, mode = "function", inherits = FALSE) &&
  is.function(layer_env$climate_nbsp)
page_copy <- if (has_copy) climate_nbsp(stored_lines) else character()
page_layer <- if (has_copy) layer_env$climate_nbsp(stored_lines) else character()
check(has_copy &&
        identical(deparse(climate_nbsp), deparse(layer_env$climate_nbsp)) &&
        identical(.CLIM_NBSP, layer_env$.CLIM_NBSP) && identical(.CLIM_DEG_C, layer_env$.CLIM_DEG_C) &&
        identical(page_copy, page_layer) &&
        identical(lapply(page_copy, charToRaw), lapply(page_layer, charToRaw)) &&
        identical(Encoding(page_copy), Encoding(page_layer)) &&
        !any(grepl(nbsp_char, stored_lines, fixed = TRUE)) &&
        sum(page_copy != stored_lines) > 0L,
      "the page's climate_nbsp() is the layer's, byte for byte, and the stored lines stay plain",
      if (has_copy) sprintf("%d stored lines, %d of them change on the page", length(stored_lines),
                            sum(page_copy != stored_lines))
      else "climate_nbsp() is missing from R/cascade_helpers.R")
check(!any(grepl("^biome", names(site_meta))) && !any(grepl("biome", names(suite))) &&
        !any(grepl("biome", names(cascade$meta$data_caveats))) &&
        !any(grepl("biome", names(neon_sites))),
      "no keyword or site-list climate class remains in the bundle or the site table")
# Named sites, as the suite states them. These expectations are written here, not
# derived from the producer: Santa Rita and Jornada are monsoon deserts, Harvard
# Forest a temperate forest, Konza grassland, Utqiagvik cold before it is dry.
named_setting <- c(SRER = "monsoon_desert", JORN = "monsoon_desert", HARV = "temperate_forest",
                   KONZ = "grassland_savanna", BARR = "cold_snowbound", MOAB = "cold_desert",
                   SJER = "mediterranean")
check(identical(as.character(site_meta$setting[match(names(named_setting), site_meta$site)]),
                unname(named_setting)),
      "named sites sit in the climate setting the suite states for them",
      paste(sprintf("%s %s", names(named_setting), named_setting), collapse = "; "))
check_cols(site_meta,
  c("veg_ba_ha", "veg_ba_se", "veg_type", "veg_n_plots",
    "veg_record_plots", "veg_matched_record_plots",
    "veg_area_eligible_plots", "veg_unmatched_record_plots",
    "veg_unmatched_record_rows", "veg_class_tree_ba_ha",
    "veg_class_shrub_ba_ha", "veg_class_tree_plots",
    "veg_class_shrub_plots", "veg_stand_basis", "veg_class_basis",
    "veg_design_status", "veg_design_basis",
    "veg_source_contract", "veg_event_basis", "veg_admitted_states",
    "veg_plot_events", "veg_admitted_events", "veg_absence_events",
    "veg_excluded_events", "veg_selected_absence_plots",
    "veg_selected_vintage_plots", "veg_later_held_plots",
    "veg_no_admissible_event_plots", "veg_event_year_min",
    "veg_event_year_median", "veg_event_year_max",
    "veg_later_nonlogistical_hold_plots"),
  "vegetation conditional-estimand audit schema")
veg_present <- is.finite(site_meta$veg_ba_ha)
veg_supported <- site_meta$veg_design_status %in% "supported"
veg_unsupported <- site_meta$veg_design_status %in%
  "unsupported-unmatched-plots"
# One family carries one vegetation source shape; its basis texts follow it.
veg_contracts <- unique(stats::na.omit(as.character(site_meta$veg_source_contract)))
veg_event_shape <- if (identical(veg_contracts, CASCADE_VEG_V2_CONTRACT_ID)) "v2" else
  if (identical(veg_contracts, CASCADE_VEG_V3_CONTRACT_ID)) "v3" else NA_character_
veg_event_family <- !is.na(veg_event_shape)
veg_event_text <- if (veg_event_family) cascade_veg_event_text(veg_event_shape) else NULL
check(length(veg_contracts) == 1L &&
        veg_contracts %in% c(CASCADE_VEG_V2_CONTRACT_ID, CASCADE_VEG_V3_CONTRACT_ID,
                             CASCADE_VEG_LEGACY_CONTRACT),
      "vegetation family resolves to exactly one source shape",
      paste(veg_contracts, collapse = ","))
expected_stand_basis <- if (veg_event_family) veg_event_text$stand else CASCADE_VEG_STAND_BASIS
expected_class_basis <- if (veg_event_family) veg_event_text$class else
  CASCADE_VEG_CLASSIFICATION_BASIS
expected_design_basis <- if (veg_event_family) veg_event_text$design else CASCADE_VEG_DESIGN_BASIS
veg_rows <- veg_supported | veg_unsupported
check(all(!veg_rows | (
        if (veg_event_family)
          is.finite(site_meta$veg_plot_events) &
            site_meta$veg_admitted_events + site_meta$veg_absence_events <= site_meta$veg_plot_events &
            site_meta$veg_selected_absence_plots <= site_meta$veg_absence_events &
            !is.na(site_meta$veg_excluded_events) &
            site_meta$veg_event_basis == veg_event_text$rule &
            site_meta$veg_admitted_states == veg_event_text$admitted &
            (!veg_present | (site_meta$veg_event_year_min <= site_meta$veg_event_year_median &
                               site_meta$veg_event_year_median <= site_meta$veg_event_year_max &
                               site_meta$veg_later_nonlogistical_hold_plots <= site_meta$veg_n_plots))
        else
          is.na(site_meta$veg_plot_events) & is.na(site_meta$veg_event_year_min) &
            is.na(site_meta$veg_later_nonlogistical_hold_plots))),
      "vegetation event audit columns match the family's source shape")
check(all(!veg_present |
        (veg_supported & site_meta$veg_n_plots >= 1L &
          site_meta$veg_n_plots <= site_meta$veg_area_eligible_plots &
          site_meta$veg_area_eligible_plots <= site_meta$veg_record_plots &
          site_meta$veg_matched_record_plots == site_meta$veg_record_plots &
          site_meta$veg_unmatched_record_plots == 0L &
          site_meta$veg_unmatched_record_rows == 0L &
          site_meta$veg_stand_basis == expected_stand_basis &
          site_meta$veg_class_basis == expected_class_basis)) &&
        all(!veg_unsupported |
          (!veg_present & is.na(site_meta$veg_type) &
            site_meta$veg_n_plots == 0L &
            site_meta$veg_area_eligible_plots == 0L &
            site_meta$veg_unmatched_record_plots > 0L &
            site_meta$veg_matched_record_plots +
              site_meta$veg_unmatched_record_plots ==
                site_meta$veg_record_plots)) &&
        all(!(veg_supported | veg_unsupported) |
          site_meta$veg_design_basis == expected_design_basis) &&
        identical(unname(cascade$meta$data_caveats[["veg_ba_ha"]]),
                  expected_stand_basis) &&
        identical(unname(cascade$meta$data_caveats[["veg_type"]]),
                  expected_class_basis) &&
        identical(unname(cascade$meta$data_caveats[["veg_design_support"]]),
                  expected_design_basis) &&
        identical(unname(cascade$meta$data_caveats[["veg_later_nonlogistical_hold_plots"]]),
                  CASCADE_VEG_NONLOGISTICAL_HOLD_BASIS),
      "vegetation context fails closed with used/eligible/record/design audits")
signal_cols <- as.character(signals$key)
support_cols <- c(
  "fruiting_n_eligible_months", "fruiting_peak_n_individuals",
  "greenup_doy_additive",
  "greenup_onset_interval_median_days", "greenup_onset_interval_p90_days",
  "greenup_onset_interval_max_days",
  "greenup_n_onsets", "greenup_n_left_censored", "greenup_n_taxon_excluded",
  "greenup_n_individuals", "greenup_n_species", "greenup_reference_doy",
  paste0(CASCADE_FEED_REGISTRY$key[CASCADE_FEED_REGISTRY$wide], "_effort"))
check_cols(annual, c("site", "year", signal_cols, support_cols), "annual signal/support schema")
emitted_cols <- setdiff(names(annual), c("site", "year"))
check(setequal(emitted_cols, c(signal_cols, support_cols)),
      "annual emits only documented signal/support fields",
      sprintf("%d fields", length(emitted_cols)))
check(!any(c("temp_n_months", "precip_n_months", "precip_winter_n_months",
             "precip_monsoon_n_months", "temp_spring_n_months") %in% names(annual)),
      "no tower or gauge month-count column remains in the annual table")
check(!anyDuplicated(paste(annual$site, annual$year, sep = "|")), "annual site-year key is unique",
      sprintf("%d rows", nrow(annual)))
check(all(annual$year >= cascade$meta$min_year & annual$year <= cascade$meta$last_complete_year),
      "annual years obey recorded cutoff",
      sprintf("%d-%d", min(annual$year), max(annual$year)))

# Weather is Daymet (data/climate.rds) for every site and every year of the Atlas
# window that the climate bundle covers. Nothing here reads a NEON tower or gauge.
weather_keys <- c("precip", "temp", "precip_winter", "precip_monsoon", "temp_spring",
                  "temp_preseason", "precip_cool", "precip_gs", "temp_summer",
                  "precip_wet_trop", "swe_max_mm", "melt_doy")
check(identical(as.character(signals$key[signals$layer == "climate"]), weather_keys),
      "weather signal inventory", sprintf("%d signals", length(weather_keys)))
weather_years <- seq(as.integer(cascade$meta$min_year),
                     min(as.integer(cascade$meta$last_complete_year), as.integer(clim$meta$years[2])))
weather_calendar <- as.vector(outer(annual_sites, weather_years, paste, sep = "|"))
in_weather_years <- annual$year %in% weather_years
check(length(weather_years) > 0L &&
        all(weather_calendar %in% paste(annual$site, annual$year, sep = "|")) &&
        all(vapply(setdiff(weather_keys, "melt_doy"), function(key)
          all(is.finite(annual[[key]][in_weather_years])), logical(1))),
      "every weather window is present for every site and year the climate bundle covers",
      sprintf("%d sites x %d years", length(annual_sites), length(weather_years)))
weather_oracle <- do.call(rbind, lapply(annual_sites, function(s) {
  monthly_site <- clim$monthly[clim$monthly$site == s, , drop = FALSE]
  a <- annual[annual$site == s & in_weather_years, c("site", "year", names(ORACLE_WINDOWS)), drop = FALSE]
  for (key in names(ORACLE_WINDOWS)) {
    w <- ORACLE_WINDOWS[[key]]
    o <- oracle_window(monthly_site, w$var, w$months, w$stat)
    a[[paste0(key, ".oracle")]] <- o$value[match(a$year, o$year)]
  }
  a
}))
# The suite bundle holds its seasonal values to two decimals, hence the tolerance.
weather_gap <- vapply(names(ORACLE_WINDOWS), function(key)
  max(abs(weather_oracle[[key]] - weather_oracle[[paste0(key, ".oracle")]])), numeric(1))
check(nrow(weather_oracle) == length(weather_calendar) && all(is.finite(weather_gap)) &&
        all(weather_gap <= 0.0051),
      "every fixed weather window recomputes from the climate bundle's monthly table",
      sprintf("%d site-years x %d windows, largest difference %.4f",
              nrow(weather_oracle), length(ORACLE_WINDOWS), max(weather_gap)))
# The pre-season window. At a site with green-up years it ends in the month the
# site's median green-up day falls in and covers that month and the two before
# (the window green-up is tested against). Elsewhere it is the window the climate
# bundle states for the setting. Kept to two decimals, as the suite method holds it.
preseason_oracle <- lapply(stats::setNames(annual_sites, annual_sites), function(s) {
  a <- annual[annual$site == s, , drop = FALSE]
  greenup <- a$greenup_doy[is.finite(a$greenup_doy)]
  months <- if (length(greenup)) oracle_three_months_to(oracle_month_of_day(stats::median(greenup))) else
    as.integer(strsplit(clim$settings$preseason_months[clim$settings$site == s], ",", fixed = TRUE)[[1]])
  o <- oracle_window(clim$monthly[clim$monthly$site == s, , drop = FALSE], "temp_c", months, "mean")
  o$value <- round(o$value, 2)
  list(from_greenup = length(greenup) > 0L, months = months, series = o,
       label = paste(month.name[months[1]], "to", month.name[months[3]]),
       gap = max(abs(a$temp_preseason[a$year %in% weather_years] -
                       o$value[match(a$year[a$year %in% weather_years], o$year)])))
})
preseason_gap <- vapply(preseason_oracle, `[[`, numeric(1), "gap")
preseason_label <- vapply(preseason_oracle, `[[`, character(1), "label")
check(all(is.finite(preseason_gap)) && all(preseason_gap <= 1e-9) &&
        identical(as.character(site_meta$preseason_label[match(annual_sites, site_meta$site)]),
                  unname(preseason_label)) &&
        sum(vapply(preseason_oracle, `[[`, logical(1), "from_greenup")) ==
          length(unique(annual$site[is.finite(annual$greenup_doy)])),
      "the pre-season window ends in the month green-up usually falls, and recomputes from monthly Daymet",
      sprintf("%d sites from their green-up dates, %d from the setting",
              sum(vapply(preseason_oracle, `[[`, logical(1), "from_greenup")),
              sum(!vapply(preseason_oracle, `[[`, logical(1), "from_greenup"))))
seasonal_row <- match(paste(annual$site, annual$year), paste(clim$seasonal$site, clim$seasonal$year))
check(!anyNA(seasonal_row[in_weather_years]) &&
        same_num(annual$swe_max_mm, as.numeric(clim$seasonal$swe_max_mm[seasonal_row]), tolerance = 0) &&
        same_num(annual$melt_doy, as.numeric(clim$seasonal$melt_doy[seasonal_row]), tolerance = 0) &&
        all(is.na(annual$melt_doy) | (annual$melt_doy >= 1 & annual$melt_doy <= 365)) &&
        all(annual$swe_max_mm[in_weather_years] >= 0),
      "modelled snow values are the climate bundle's own, unchanged")
srer_monsoon <- annual[annual$site == "SRER", c("year", "precip_monsoon"), drop = FALSE]
check(nrow(srer_monsoon) > 0L &&
        srer_monsoon$year[which.min(srer_monsoon$precip_monsoon)] == 2020L &&
        srer_monsoon$precip_monsoon[srer_monsoon$year == 2020L] < 30 &&
        srer_monsoon$year[which.max(srer_monsoon$precip_monsoon)] == 2021L &&
        srer_monsoon$precip_monsoon[srer_monsoon$year == 2021L] > 400,
      "at Santa Rita the 2020 monsoon is the driest and the 2021 monsoon the wettest of the Atlas years")

fruiting_opportunity <- annual$fruiting_n_eligible_months
fruiting_present <- is.finite(annual$fruiting_pct)
check(is_integerish(fruiting_opportunity) &&
        all(is.na(fruiting_opportunity) |
              fruiting_opportunity >= 0 & fruiting_opportunity <= 12) &&
        all(!fruiting_present |
              (fruiting_opportunity >= 1L &
                 is.finite(annual$fruiting_peak_n_individuals) &
                 annual$fruiting_peak_n_individuals >= 5)) &&
        all(fruiting_present |
              is.na(annual$fruiting_peak_n_individuals)),
      "opportunistic fruiting peak exposes eligible-month and peak-individual support")
check(grepl("Opportunistic maximum", unname(
        cascade$meta$data_caveats[["fruiting_pct"]]), fixed = TRUE),
      "fruiting caveat rejects fixed-season annual interpretation")

check(all(is.na(annual$plant_intro_pct) | annual$plant_intro_pct >= 0 & annual$plant_intro_pct <= 100),
      "introduced-cover range is valid")
greenup_present <- is.finite(annual$greenup_doy)
greenup_support <- is.finite(annual$greenup_n_onsets)
greenup_count_cols <- c("greenup_n_onsets", "greenup_n_left_censored",
                        "greenup_n_taxon_excluded", "greenup_n_individuals",
                        "greenup_n_species")
check(all(vapply(annual[greenup_count_cols], is_integerish, logical(1))) &&
        all(!greenup_support | (annual$greenup_n_onsets ==
          annual$greenup_n_left_censored + annual$greenup_n_taxon_excluded +
            annual$greenup_n_individuals)),
      "green-up censor/taxon/contributor audit buckets reconcile exactly")
check(all(!greenup_present) ||
        all(annual$greenup_n_individuals[greenup_present] >= 6L &
              annual$greenup_n_species[greenup_present] >= 2L &
              is.finite(annual$greenup_reference_doy[greenup_present])),
      "green-up index obeys connected repeated-species and contributor gates")
reference_counts <- vapply(split(annual$greenup_reference_doy, annual$site), function(x)
  length(unique(x[is.finite(x)])), integer(1))
check(all(reference_counts <= 1L), "green-up DOY reference is fixed within each site")
check(identical(is.finite(annual$greenup_doy), is.finite(annual$greenup_doy_additive)),
      "primary/additive green-up estimators have exactly the same finite keys")
greenup_width_cols <- c("greenup_onset_interval_median_days",
                        "greenup_onset_interval_p90_days",
                        "greenup_onset_interval_max_days")
has_greenup_contributors <- is.finite(annual$greenup_n_individuals) &
  annual$greenup_n_individuals > 0L
check(all(vapply(annual[greenup_width_cols], function(x)
          identical(is.finite(x), has_greenup_contributors), logical(1))) &&
        all(!has_greenup_contributors |
              (annual$greenup_onset_interval_median_days >= 0 &
                 annual$greenup_onset_interval_median_days <=
                   annual$greenup_onset_interval_p90_days &
                 annual$greenup_onset_interval_p90_days <=
                   annual$greenup_onset_interval_max_days)),
      "green-up contributor interval-width keys and ordering reconcile exactly")
# The six terrestrial feed products: annual_long holds the feeds' rows; the analysis
# table holds the same numbers with each thin year as NA, and the effort behind every
# number beside it. The numbers themselves are the product apps' own and are compared
# with the feed files further down when the source snapshot is present. The two
# aquatic feeds are held apart, in aquatic_long, at their own sites.
feed_long <- cascade$annual_long
land_oracle <- registry_oracle[!registry_oracle$product %in% CASCADE_AQUATIC_PRODUCTS, , drop = FALSE]
water_oracle <- registry_oracle[registry_oracle$product %in% CASCADE_AQUATIC_PRODUCTS, , drop = FALSE]
land_feed_products <- setdiff(names(CASCADE_FEED_PRODUCTS), CASCADE_AQUATIC_PRODUCTS)
feed_wide_keys <- land_oracle$key[land_oracle$wide]
feed_thin_key <- paste(feed_long$site, feed_long$year, feed_long$key)[feed_long$thin]
check(is.null(cascade_annual_long_problem(feed_long, annual)) &&
        setequal(unique(feed_long$key), land_oracle$key) &&
        all(feed_long$site %in% annual_sites) &&
        all(feed_long$year >= cascade$meta$min_year & feed_long$year <= cascade$meta$last_complete_year) &&
        any(feed_long$thin) && any(!feed_long$thin) &&
        all(nzchar(feed_long$unit)) && all(nzchar(feed_long$effort_unit)) &&
        identical(sort(unique(feed_long$product)), sort(land_feed_products)),
      "annual_long holds every registered feed row, thin years included, and the analysis table is exactly that with thin years as NA",
      sprintf("%d rows, %d thin", nrow(feed_long), sum(feed_long$thin)))
aq_long <- cascade$aquatic_long
aq_set <- readRDS("data/climate_aquatic.rds")$settings
check(identical(names(aq_long), CASCADE_ANNUAL_LONG_COLS) && nrow(aq_long) > 0L &&
        setequal(unique(aq_long$key), water_oracle$key) &&
        identical(sort(unique(aq_long$product)), sort(CASCADE_AQUATIC_PRODUCTS)) &&
        all(aq_long$site %in% aq_set$site) && !any(aq_long$site %in% annual_sites) &&
        !any(water_oracle$key %in% names(annual)) &&
        !anyDuplicated(aq_long[c("site", "year", "key")]) &&
        all(is.finite(aq_long$value) | aq_long$thin) && any(aq_long$thin) &&
        identical(order(aq_long$site, aq_long$year, aq_long$key, method = "radix"), seq_len(nrow(aq_long))),
      "the aquatic feeds are held apart at their own sites and never join the terrestrial table",
      sprintf("%d rows at %d aquatic sites, %d thin, years %d to %d", nrow(aq_long),
              length(unique(aq_long$site)), sum(aq_long$thin), min(aq_long$year), max(aq_long$year)))
check(all(vapply(feed_wide_keys, function(k)
          identical(is.finite(annual[[k]]), is.finite(annual[[paste0(k, "_effort")]])) &&
            all(annual[[paste0(k, "_effort")]][is.finite(annual[[paste0(k, "_effort")]])] >= 0), logical(1))) &&
        all(vapply(feed_wide_keys, function(k) !any(paste(annual$site, annual$year, k)[is.finite(annual[[k]])] %in%
                                                    feed_thin_key), logical(1))),
      "every feed number in the analysis table has its effort beside it, and no thin year holds a number")
check(all(is.na(annual$mosq_culex) | annual$mosq_culex >= 0 & annual$mosq_culex <= 100) &&
        all(is.na(annual$mosq_activity) | annual$mosq_activity >= 0) &&
        all(is.na(annual$bird_index) | annual$bird_index >= 0) &&
        all(is.na(annual$bird_richness) | annual$bird_richness >= 0) &&
        all(is.na(annual$plant_richness) | annual$plant_richness >= 0) &&
        all(is.na(annual$mosq_richness) | annual$mosq_richness >= 0),
      "feed numbers are within their natural ranges")
# A thin year forms no year-pair: no stated link uses a response year the feed marks thin.
pair_signal <- CASCADE_RESPONSES$signal[match(link_pairs$response, CASCADE_RESPONSES$response)]
check(nrow(link_pairs) > 0L &&
        !any(paste(link_pairs$site, link_pairs$response_year, pair_signal) %in% feed_thin_key),
      "no year-pair behind a stated link uses a thin year",
      sprintf("%d year-pairs, %d thin site-years", nrow(link_pairs), length(feed_thin_key)))
# Two real site-years where the Atlas's own number used to differ from the app's. Santa
# Rita (SRER) 2020 small mammals: one trapped month in the COVID year, so the app marks it
# thin, and the Atlas used to count it. Lyndon B. Johnson National Grassland (CLBJ) 2022
# plants: 4 plots against the site's floor of 10, thin, and the Atlas used to count a
# species total over those 4 plots. Each keeps its value in annual_long and is NA in the
# analysis table, with no effort there.
srer_2020 <- feed_long[feed_long$site == "SRER" & feed_long$year == 2020L & feed_long$key == "mammal_cpue", ]
clbj_2022 <- feed_long[feed_long$site == "CLBJ" & feed_long$year == 2022L &
                         feed_long$key %in% c("plant_richness", "plant_intro_pct"), ]
srer_row <- annual[annual$site == "SRER" & annual$year == 2020L, ]
clbj_row <- annual[annual$site == "CLBJ" & annual$year == 2022L, ]
check(nrow(srer_2020) == 1L && isTRUE(srer_2020$thin) && is.finite(srer_2020$value) && nzchar(srer_2020$note) &&
        nrow(srer_row) == 1L && is.na(srer_row$mammal_cpue) && is.na(srer_row$mammal_cpue_effort) &&
        sum(is.finite(annual$mammal_cpue[annual$site == "SRER"])) == sum(
          !feed_long$thin[feed_long$site == "SRER" & feed_long$key == "mammal_cpue"]),
      "Santa Rita 2020 small mammals: thin in the app's feed, kept in annual_long, left out of the analysis table",
      sprintf("value %.2f over %.0f trap-nights; %s", srer_2020$value, srer_2020$effort, srer_2020$note))
check(nrow(clbj_2022) == 2L && all(clbj_2022$thin) && all(is.finite(clbj_2022$value)) &&
        nrow(clbj_row) == 1L && is.na(clbj_row$plant_richness) && is.na(clbj_row$plant_intro_pct) &&
        is.na(clbj_row$plant_richness_effort),
      "Lyndon B. Johnson grassland 2022 plants: thin in the app's feed, kept in annual_long, left out of the analysis table",
      sprintf("%.1f species per m2 over %.0f quadrat-visits", clbj_2022$value[clbj_2022$key == "plant_richness"],
              clbj_2022$effort[1]))
# Birds and mosquitoes, the same two ways. Sterling (STER) 2013 birds: 5 valid counts against
# a site median of 18, thin; the Atlas used to count that year (12 birds a count). Jornada (JORN)
# 2020 mosquitoes: 3 weeks sampled, thin; the Atlas used to count it. And a year both count: the
# Atlas's mosquito number is the feed's night-interval activity, not the day-and-night pooled
# rate beside it (Central Plains, CPER, 2022: the old Atlas read neither); its bird number is the
# feed's own (Wind River, WREF, 2024: the old Atlas read 838 birds over 90 counts, 9.3).
fl <- function(site, year, key) feed_long[feed_long$site == site & feed_long$year == year & feed_long$key == key, ]
an <- function(site, year) annual[annual$site == site & annual$year == year, ]
ster_2013 <- fl("STER", 2013L, "bird_index"); jorn_2020 <- fl("JORN", 2020L, "mosq_activity")
wref_2024 <- fl("WREF", 2024L, "bird_index")
cper_night <- fl("CPER", 2022L, "mosq_activity"); cper_pooled <- fl("CPER", 2022L, "mosq_activity_pooled")
check(nrow(ster_2013) == 1L && isTRUE(ster_2013$thin) && is.finite(ster_2013$value) && nzchar(ster_2013$note) &&
        nrow(an("STER", 2013L)) == 1L && is.na(an("STER", 2013L)$bird_index) && is.na(an("STER", 2013L)$bird_index_effort) &&
        nrow(jorn_2020) == 1L && isTRUE(jorn_2020$thin) && is.finite(jorn_2020$value) && nzchar(jorn_2020$note) &&
        nrow(an("JORN", 2020L)) == 1L && is.na(an("JORN", 2020L)$mosq_activity) && is.na(an("JORN", 2020L)$mosq_activity_effort),
      "Sterling 2013 birds and Jornada 2020 mosquitoes: thin in the app's feed, kept in annual_long, left out of the analysis table",
      sprintf("STER 2013: %.0f valid counts; JORN 2020: %.1f 24-trap-hour units", ster_2013$effort, jorn_2020$effort))
check(nrow(wref_2024) == 1L && !wref_2024$thin && identical(an("WREF", 2024L)$bird_index, wref_2024$value) &&
        identical(an("WREF", 2024L)$bird_index_effort, wref_2024$effort) &&
        nrow(cper_night) == 1L && nrow(cper_pooled) == 1L && !cper_night$thin &&
        identical(an("CPER", 2022L)$mosq_activity, cper_night$value) &&
        cper_night$value != cper_pooled$value && !"mosq_activity_pooled" %in% names(annual) &&
        identical(cper_night$effort_unit, cper_pooled$effort_unit),
      "Wind River 2024 birds and Central Plains 2022 mosquitoes carry the app's own number; the pooled mosquito rate stays in annual_long",
      sprintf("WREF 2024 %.2f birds a count; CPER 2022 night %.2f against day and night %.2f per 24 trap-hours",
              wref_2024$value, cper_night$value, cper_pooled$value))
# Ground beetles. A site-year in which no sampled plot-bout holds a carabid record is
# not a confirmed zero: the bundle keeps only carabid sorting rows, so it cannot tell
# "sorted, none found" from "no sorting record". The Ground Beetle feed gives such a
# year no rate (DSNY and OSBS 2013; lead, 2026-12-06), so a tested zero here means a
# feed brought one back, and the family is refused.
beetle_tested <- feed_long[feed_long$key == "beetle_activity" & !feed_long$thin, , drop = FALSE]
check(nrow(beetle_tested) > 0L && all(is.finite(beetle_tested$value)) && all(beetle_tested$value > 0) &&
        all(annual$beetle_activity[is.finite(annual$beetle_activity)] > 0),
      "no tested ground-beetle activity value is zero",
      sprintf("%d tested site-years at %d sites, the lowest %s per 100 trap-nights", nrow(beetle_tested),
              length(unique(beetle_tested$site)),
              if (nrow(beetle_tested)) format(min(beetle_tested$value), digits = 3) else "none"))
# Rarefied beetle richness is blank in every year at a site where too few beetles
# were named to species, and that site's annual CSV says why in the specialist's
# words, read from the feed's own notes. A hand fixture first (Guanica's rows as the
# feed holds them: at most 16 named to species, in 2019), then the family: every
# site whose richness is blank in every year gets the line, and no other site does.
blank_fixture <- data.frame(
  site = "TEST", year = 2015:2019, key = "beetle_richness", value = NA_real_, thin = TRUE,
  note = c("1,120 trap-nights, under half this site's median year (5,432); 0 species-level individuals, under the 50 needed to rarefy",
           "0 species-level individuals, under the 50 needed to rarefy",
           "10 plot-bouts with traps open more than 21 days left out; 5 species-level individuals, under the 50 needed to rarefy",
           "2 species-level individuals, under the 50 needed to rarefy",
           "16 species-level individuals, under the 50 needed to rarefy"),
  stringsAsFactors = FALSE)
blank_valued <- blank_fixture; blank_valued$value[2] <- 4.2
blank_other <- blank_fixture; blank_other$note[3] <- "a note that gives another reason"
blank_two_needs <- blank_fixture; blank_two_needs$note[4] <- "2 species-level individuals, under the 40 needed to rarefy"
br_long <- feed_long[feed_long$key == "beetle_richness", , drop = FALSE]
br_sites <- sort(unique(br_long$site))
br_blank <- br_sites[!br_sites %in% br_long$site[is.finite(br_long$value)]]
br_lines <- Filter(Negate(is.null), stats::setNames(lapply(br_sites, function(s)
  beetle_richness_blank_line(feed_long, s)), br_sites))
check(identical(beetle_richness_blank_line(blank_fixture, "TEST"),
                paste("Too few ground beetles were caught to compare species: at most 16 named to",
                      "species in a year, and the measure needs 50.")) &&
        is.null(beetle_richness_blank_line(blank_valued, "TEST")) &&
        is.null(beetle_richness_blank_line(blank_other, "TEST")) &&
        is.null(beetle_richness_blank_line(blank_two_needs, "TEST")) &&
        is.null(beetle_richness_blank_line(blank_fixture, "SRER")) &&
        length(br_blank) > 0L && identical(sort(names(br_lines)), br_blank) &&
        all(startsWith(unlist(br_lines), "Too few ground beetles were caught to compare species: at most ")),
      "a site whose rarefied beetle richness is blank in every year says why, in the signed words",
      paste(sprintf("%s: %s", names(br_lines), unlist(br_lines)), collapse = "; "))

# All nine source products must have exact, nonempty provenance and output coverage.
products <- c("mammal", "plant", "veg", "bird", "phe", "mosq", "beetle", "water", "inv")
expected_origins <- c(
  mammal = "github.com/tgilbert14/neon-small-mammal-tracker-app",
  plant = "github.com/tgilbert14/neon-plant-diversity",
  veg = "github.com/tgilbert14/neon-vegetation-structure-explorer",
  bird = "github.com/tgilbert14/neon-breeding-birds",
  phe = "github.com/tgilbert14/neon-plant-phenology-explorer",
  mosq = "github.com/tgilbert14/neon-mosquito-pulse",
  beetle = "github.com/tgilbert14/neon-ground-beetle-tracker",
  water = "github.com/tgilbert14/neon-waterchemistry-analyte-viewer-app",
  inv = "github.com/tgilbert14/neon-my-little-inverts")
sp <- cascade$meta$source_products
pc <- cascade$meta$product_coverage
si <- cascade$meta$source_inputs
lbi <- cascade$meta$local_build_inputs
bt <- cascade$meta$build_toolchain

check_cols(sp, c("product", "repo", "origin", "commit", "commit_epoch",
                 "clean", "n_site_files", "input_kind"), "source-product provenance schema")
# Seven products reach the Atlas as one feed file each; vegetation as its feed and its
# site bundles (the stand context); phenology as site bundles.
expected_kind <- c(mammal = "feed", plant = "feed", veg = "feed+sites", bird = "feed",
                   phe = "sites", mosq = "feed", beetle = "feed", water = "feed", inv = "feed")
aq_settings_n <- nrow(readRDS("data/climate_aquatic.rds")$settings)
check(identical(as.character(sp$input_kind), unname(expected_kind[as.character(sp$product)])) &&
        all(sp$n_site_files[sp$input_kind == "feed"] == 1L) &&
        all(sp$n_site_files[sp$input_kind == "sites"] > 1L) &&
        all(sp$n_site_files[sp$input_kind == "feed+sites"] > 2L) &&
        identical(cascade$meta$feed_contract, CASCADE_FEED_CONTRACT) &&
        identical(as.character(cascade$meta$feeds$product), names(CASCADE_FEED_PRODUCTS)) &&
        identical(as.character(cascade$meta$feeds$dpid), unname(CASCADE_FEED_PRODUCTS)) &&
        identical(as.character(cascade$meta$feeds$site_set),
                  ifelse(names(CASCADE_FEED_PRODUCTS) %in% CASCADE_AQUATIC_PRODUCTS, "aquatic", "terrestrial")) &&
        all(cascade$meta$feeds$contract == CASCADE_FEED_CONTRACT) &&
        all(nzchar(cascade$meta$feeds$thin_rule)) && all(cascade$meta$feeds$n_rows > 0L) &&
        all(cascade$meta$feeds$n_sites_in_scope[cascade$meta$feeds$site_set == "terrestrial"] <= length(annual_sites)) &&
        all(cascade$meta$feeds$n_sites_in_scope[cascade$meta$feeds$site_set == "aquatic"] <= aq_settings_n) &&
        identical(as.integer(cascade$meta$n_aquatic_sites), aq_settings_n),
      "eight products are read from their feed files and each feed's contract, release, thin rule and site set are recorded",
      paste(sprintf("%s %s", cascade$meta$feeds$product, cascade$meta$feeds$data_through), collapse = "; "))
# F16 release basis: test-owned synthetic bundles with hand-written expectations.
rel_a <- list(obs = data.frame(collectDate = as.Date(c("2024-06-01", "2025-03-10"))),
              meta = list(release = "RELEASE-2026", doi = "10.48443/abcd-1234",
                          schema_version = "mosquito-pulse-opportunity-v1"))
rel_b <- list(obs = data.frame(year = c(2023L, 2026L)), meta = list(site = "X"))
rel_veg <- list(trees = data.frame(date = as.Date("2024-12-15")),
                meta = list(source_receipt = list(neon_release = "RELEASE-2026",
                                                  release_doi = "https://doi.org/10.48443/pypa-qf12")),
                contract = list(id = "NEON-VST-DP1.10098.001-v2", release = "RELEASE-2026"))
rel_year <- list(obs = data.frame(year = 2025L))
rel_ab <- cascade_product_release(list(rel_a, rel_b, NULL), 2013L, 2025L)
rel_v <- cascade_product_release(list(rel_veg), 2013L, 2025L)
rel_y <- cascade_product_release(list(rel_year), 2013L, 2025L)
check(identical(rel_ab$release, "RELEASE-2026; unrecorded") &&
        identical(rel_ab$doi, "10.48443/abcd-1234") &&
        identical(rel_ab$schema, "mosquito-pulse-opportunity-v1") &&
        identical(rel_ab$data_through, "2025-03") && identical(rel_ab$provisional_from, "2025-03") &&
        identical(rel_v$release, "RELEASE-2026") && identical(rel_v$doi, "10.48443/pypa-qf12") &&
        identical(rel_v$schema, "NEON-VST-DP1.10098.001-v2") &&
        identical(rel_v$data_through, "2024-12") && is.na(rel_v$provisional_from) &&
        identical(rel_y$release, "unrecorded") && is.na(rel_y$doi) && is.na(rel_y$schema) &&
        identical(rel_y$data_through, "2025") && identical(rel_y$provisional_from, "2025"),
      "release basis reads only what bundles record and dates provisional months after 2024-12")
# A feed states its own data-through date, to the day, the month or the year.
period_ok <- function(x) is.na(x) | grepl("^[0-9]{4}(-(0[1-9]|1[0-2])(-(0[1-9]|[12][0-9]|3[01]))?)?$", x)
check(all(c("release", "doi", "schema", "data_through", "provisional_from") %in% names(sp)) &&
        !anyNA(sp$release) && all(nzchar(sp$release)) &&
        all(is.na(sp$doi) | grepl("^10[.][0-9]{4,}/", sp$doi)) &&
        all(period_ok(sp$data_through)) && all(period_ok(sp$provisional_from)) &&
        "release_basis" %in% names(cascade$meta$data_caveats),
      "source products carry release, DOI, schema, data-through and provisional-from fields")
# The seven products whose release comes from their feed hold one release tag; the date
# provisional data begin is its own field, so no release names provisional data.
sp_feed_release <- c("mammal", "plant", "bird", "mosq", "beetle", "water", "inv")
check(!any(grepl("provisional", sp$release, ignore.case = TRUE)) &&
        all(grepl("^RELEASE-[0-9]{4}$", sp$release[sp$product %in% sp_feed_release])) &&
        sum(sp$product %in% sp_feed_release) == length(sp_feed_release),
      "a feed product's release is one tag, and no release names provisional data",
      paste(sprintf("%s %s%s", sp$product, sp$release,
                    ifelse(is.na(sp$provisional_from), "", paste0(" + provisional from ", sp$provisional_from))),
            collapse = "; "))
check(nrow(sp) == length(products) && !anyDuplicated(sp$product) &&
        setequal(as.character(sp$product), products),
      "exactly nine source products are fingerprinted",
      paste(sort(sp$product), collapse = ", "))
check(!anyNA(sp$repo) && all(nzchar(as.character(sp$repo))) &&
        !anyNA(sp$origin) && all(nzchar(as.character(sp$origin))) &&
        setequal(paste(sp$product, sp$origin, sep = "|"),
                 paste(names(expected_origins), expected_origins, sep = "|")),
      "source repositories carry exact canonical origins")
check(!anyNA(sp$commit) && all(grepl("^[0-9a-f]{40}$", sp$commit)),
      "all source git commits are recorded")
check(is.numeric(sp$commit_epoch) && !anyNA(sp$commit_epoch) &&
        all(is.finite(sp$commit_epoch) & sp$commit_epoch >= 0),
      "all source commit epochs are finite")
check(is.numeric(sp$n_site_files) && !anyNA(sp$n_site_files) &&
        all(is.finite(sp$n_site_files) &
              sp$n_site_files == floor(sp$n_site_files) &
              sp$n_site_files > 0),
      "all source products contain a positive integer count of site bundles")
check(is.logical(sp$clean) && !anyNA(sp$clean) && all(sp$clean),
      "all fingerprinted source repositories were clean")
expected_built_when <- format(
  as.POSIXct(max(sp$commit_epoch), origin = "1970-01-01", tz = "UTC"),
  "%Y-%m-%d %H:%M:%S UTC", tz = "UTC")
check(identical(cascade$meta$built_when, expected_built_when),
      "bundle build timestamp is a deterministic function of source commits",
      expected_built_when)
check(identical(cascade$meta$source_snapshot_method,
                "git-archive-recorded-commit-v1"),
      "bundle records immutable Git-object source materialization")
expected_cutoff_epoch <- max(sp$commit_epoch)
expected_source_cutoff <- as.integer(format(
  as.POSIXct(expected_cutoff_epoch, origin = "1970-01-01", tz = "UTC"),
  "%Y", tz = "UTC")) - 1L
check(identical(as.numeric(cascade$meta$last_complete_year_source_epoch),
                as.numeric(expected_cutoff_epoch)) &&
        cascade$meta$last_complete_year_basis %in%
          c("UTC year(max source commit epoch) - 1",
            "explicit CASCADE_LAST_COMPLETE_YEAR") &&
        as.integer(cascade$meta$last_complete_year) <= expected_source_cutoff &&
        (cascade$meta$last_complete_year_basis !=
           "UTC year(max source commit epoch) - 1" ||
           identical(as.integer(cascade$meta$last_complete_year),
                     expected_source_cutoff)) &&
        grepl("cascade_resolve_last_complete_year(", build_source, fixed = TRUE),
      "cutoff is strict and deterministic from source provenance unless explicitly overridden")
expected_local_build_paths <- c(
  "scripts/build_cascade.R", "scripts/generation_guard.R",
  "scripts/source_snapshot.R", "R/cascade_helpers.R",
  "R/site_metadata.R", "R/source_adapters.R",
  "R/climate.R", "data/climate.rds", "data/climate_aquatic.rds", "data/driver_priors.csv")
check(is.data.frame(lbi) &&
        identical(names(lbi), c("relative_path", "md5")) &&
        identical(as.character(lbi$relative_path),
                  expected_local_build_paths) &&
        identical(as.character(lbi$md5),
                  unname(tools::md5sum(expected_local_build_paths))) &&
        identical(cascade$meta$build_script_md5,
                  lbi$md5[lbi$relative_path == "scripts/build_cascade.R"]) &&
        identical(cascade$meta$source_adapters_md5,
                  lbi$md5[lbi$relative_path == "R/source_adapters.R"]),
      "bundle fingerprints every local executable build input")

check_cols(si, c("product", "relative_path", "md5", "bytes"),
           "source-input fingerprint schema")
input_key <- paste(si$product, si$relative_path, sep = "|")
check(nrow(si) > 0L && !anyNA(si$product) &&
        all(nzchar(as.character(si$product))) &&
        setequal(as.character(si$product), products) &&
        !anyNA(si$relative_path) && all(nzchar(as.character(si$relative_path))) &&
        !anyDuplicated(input_key) && !anyNA(si$md5) &&
        all(grepl("^[0-9a-f]{32}$", as.character(si$md5))) &&
        is.numeric(si$bytes) && !anyNA(si$bytes) &&
        all(is.finite(si$bytes) & si$bytes >= 0 &
              si$bytes == floor(si$bytes)) &&
        all(table(factor(si$product, levels = products)) > 0L) &&
        all(vapply(names(CASCADE_FEED_PRODUCTS), function(p)
          "data/annual_signals.rds" %in% si$relative_path[si$product == p], logical(1))) &&
        all(si$relative_path[si$product %in% c("plant", "bird", "mosq", "water", "inv")] ==
              "data/annual_signals.rds") &&
        all(grepl("^data/(annual_signals\\.rds|sites/[A-Z]{4}\\.rds)$", si$relative_path[si$product == "veg"])) &&
        sum(grepl("^data/sites/", si$relative_path[si$product == "veg"])) > 1L &&
        all(grepl("^data/(annual_signals\\.rds|env/[A-Z]{4}\\.rds)$", si$relative_path[si$product == "mammal"])),
      "every required tracked source input has one exact nonempty fingerprint, and each feed file is among them",
      sprintf("%d files", nrow(si)))

check_cols(bt, c("component", "version"), "bundle build-toolchain schema")
check(nrow(bt) == 3L && !anyDuplicated(bt$component) &&
        setequal(as.character(bt$component), c("R", "dplyr", "tibble")) &&
        !anyNA(bt$version) && all(nzchar(as.character(bt$version))),
      "bundle records the complete nonempty R/dplyr/tibble build toolchain")

check_cols(pc, c("product", "signal", "n_nonmissing", "n_sites"),
           "product-coverage schema")
expected_coverage_keys <- c(
  "mammal|mammal_cpue", "plant|plant_richness", "bird|bird_index",
  "phe|greenup_doy", "mosq|mosq_activity", "beetle|beetle_activity",
  "veg|veg_dbh_increment",
  paste("climate", weather_keys, sep = "|"), "veg|veg_ba_ha",
  "water|swc_spc", "water|swc_doc", "inv|inv_density", "inv|inv_ept_share")
coverage_key <- paste(pc$product, pc$signal, sep = "|")
check(nrow(pc) == length(expected_coverage_keys) &&
        !anyDuplicated(coverage_key) &&
        setequal(coverage_key, expected_coverage_keys) &&
        setequal(as.character(pc$product), c(products, "climate")),
      "product coverage has the exact product-signal inventory")
coverage_expected <- lapply(seq_len(nrow(pc)), function(i) {
  key <- as.character(pc$signal[i])
  if (key %in% water_oracle$key) {
    r <- aq_long[aq_long$key == key & !aq_long$thin & is.finite(aq_long$value), , drop = FALSE]
    c(n_nonmissing = nrow(r), n_sites = length(unique(r$site)))
  } else if (identical(key, "veg_ba_ha")) {
    c(n_nonmissing = sum(is.finite(site_meta$veg_ba_ha)),
      n_sites = sum(is.finite(site_meta$veg_ba_ha)))
  } else {
    c(n_nonmissing = sum(is.finite(annual[[key]])),
      n_sites = length(unique(annual$site[is.finite(annual[[key]])])))
  }
})
coverage_expected <- do.call(rbind, coverage_expected)
check(identical(as.integer(pc$n_nonmissing),
                as.integer(coverage_expected[, "n_nonmissing"])) &&
        identical(as.integer(pc$n_sites),
                  as.integer(coverage_expected[, "n_sites"])) &&
        all(pc$n_nonmissing > 0 & pc$n_sites > 0),
      "every product coverage row is non-vacuous and exactly recomputed")
# Until December 2026 weather came from NEON tower and gauge months and was
# missing for most site-years. These are the counts of the last family built that
# way (commit 77068b8), written here so a return to a thinner record fails.
weather_before <- c(temp = 326L, precip = 108L, temp_spring = 351L,
                    precip_winter = 119L, precip_monsoon = 148L)
weather_now <- stats::setNames(
  as.integer(pc$n_nonmissing[match(paste("climate", names(weather_before), sep = "|"), coverage_key)]),
  names(weather_before))
climate_coverage <- pc[pc$product == "climate", , drop = FALSE]
check(!anyNA(weather_now) && all(weather_now > weather_before) &&
        all(climate_coverage$n_sites[climate_coverage$signal != "melt_doy"] == length(annual_sites)) &&
        all(climate_coverage$n_nonmissing[climate_coverage$signal != "melt_doy"] ==
              sum(in_weather_years)),
      "every weather signal covers every site and more site-years than the tower and gauge record did",
      paste(sprintf("%s %d to %d", names(weather_before), weather_before, weather_now), collapse = "; "))


# ---------------------------------------------------------------------------
# Stated links (suite_links), the cards and the year-pairs behind them.
# Everything here is recomputed with test-owned code from three inputs: the
# suite's table of stated drivers, the annual table and the climate bundle. The
# producer's joining and counting helpers are never called in this section.
# ---------------------------------------------------------------------------
check(identical(names(suite), CASCADE_LINK_COLS) &&
        all(c("site", "response", "role", "driver", "lag", "tier", "n", "r", "p", "p_adj",
              "lo", "hi", "r_detrended", "years") %in% names(suite)),
      "stated-link table carries its key, tier, pairs, r, both p values, interval, detrended r and years",
      sprintf("%d columns", ncol(suite)))
link_key <- function(x) paste(x$site, x$response, x$role, x$driver, x$lag, sep = "|")
check(nrow(suite) > 0L && !anyDuplicated(link_key(suite)) &&
        is.integer(suite$lag) && is.integer(suite$n) && is.integer(suite$vote) &&
        is.integer(suite$vote_detrended) && is.logical(suite$vote_eligible) &&
        is.logical(suite$site_row) && is.logical(suite$ready) && is.logical(suite$rule_d) &&
        identical(unique(suite$priors_version), cascade$meta$priors_version),
      "stated-link key (site, response, role, driver, lag) is unique and typed",
      sprintf("%d rows", nrow(suite)))

# The eight yearly measures, the annual column that holds each today, whether that
# number may be read (rule c) and the month a same-year driver window must end by
# (rule d). Written here by hand: changing which measure is ready is a decision,
# so it has to be made in the registry and here. Tree growth is in the table and
# ready, but the suite table marks it not testable in this release.
test_responses <- data.frame(
  response = c("mammal_cpue", "greenup_doy", "plant_richness_m2", "plant_intro_pct",
               "beetle_activity", "mosq_activity", "bird_index", "veg_dbh_increment"),
  signal = c("mammal_cpue", "greenup_doy", "plant_richness", "plant_intro_pct",
             "beetle_activity", "mosq_activity", "bird_index", "veg_dbh_increment"),
  ready = c(TRUE, TRUE, TRUE, TRUE, TRUE, TRUE, TRUE, TRUE),
  usual_month = c(NA, NA, NA, 6L, 9L, 9L, 6L, NA),
  testable = c(TRUE, TRUE, TRUE, TRUE, TRUE, TRUE, TRUE, FALSE),
  stringsAsFactors = FALSE)
check(identical(CASCADE_RESPONSES$response, test_responses$response) &&
        identical(CASCADE_RESPONSES$signal, test_responses$signal) &&
        identical(CASCADE_RESPONSES$ready, test_responses$ready) &&
        identical(as.integer(CASCADE_RESPONSES$usual_month), as.integer(test_responses$usual_month)) &&
        all(test_responses$signal %in% names(annual)) &&
        setequal(test_responses$response, unique(priors$response)) &&
        identical(test_responses$response[!test_responses$testable],
                  sort(unique(priors$response[priors$testable %in% "no"]))) &&
        all(priors$testable[priors$response %in% test_responses$response[test_responses$testable]] == "yes") &&
        all(grepl("^Not ready: ", CASCADE_RESPONSES$ready_reason[!test_responses$ready])) &&
        !any(grepl("^Not ready", CASCADE_RESPONSES$ready_reason[test_responses$ready])),
      "the eight yearly measures: none is held as not ready; tree growth is not testable in this release",
      paste(test_responses$response[!test_responses$ready], collapse = ", "))
# The survey month. The plant holds at the two monsoon-desert sites are lifted:
# the Plant Diversity feed now states each site's survey month and the layer picks
# the rain season by it (rule of record, lead 2026-12-05). Written here by hand for
# the two sites. Santa Rita's survey is usually in August, under the summer monsoon,
# so species per m2 leads with the same year's monsoon rain (the table's second row
# for that setting) and the winter row stays only inside that lead's second p: it is
# never listed and never given a tier. Introduced cover is stated only for winter rain,
# so at an August survey no driver is stated and the card waits for a spring survey.
# The Jornada reads the same way since 2026-12-15: the Plant Diversity app's yearly
# series there uses the late-summer survey, usually in September, not the April one.
sm_tab <- cascade$meta$survey_months
check(is.data.frame(sm_tab) && identical(names(sm_tab), c("product", "site", "survey_month")) &&
        setequal(unique(sm_tab$product), c("plant", "inv")) &&
        all(sm_tab$site[sm_tab$product == "plant"] %in% annual_sites) &&
        !any(sm_tab$site[sm_tab$product == "inv"] %in% annual_sites) &&
        all(is.na(sm_tab$survey_month) | sm_tab$survey_month %in% 1:12) &&
        identical(sm_tab$survey_month[sm_tab$product == "plant" & sm_tab$site == "SRER"], 8L) &&
        identical(sm_tab$survey_month[sm_tab$product == "plant" & sm_tab$site == "JORN"], 9L) &&
        !exists("CASCADE_RESPONSE_HOLDS") && !exists("cascade_response_hold"),
      "the bundle keeps the survey month each feed states; the monsoon-desert plant holds are gone",
      sprintf("%d plant sites, %d aquatic sites; SRER August, JORN September",
              sum(sm_tab$product == "plant"), sum(sm_tab$product == "inv")))
plant_sm <- stats::setNames(sm_tab$survey_month[sm_tab$product == "plant"], sm_tab$site[sm_tab$product == "plant"])
survey_oracle <- function(site, response, p) {
  month <- c(SRER = "August", JORN = "September")
  if (site %in% names(month) && identical(response, "plant_richness_m2")) {
    p <- p[!(p$driver == "precip_winter" & p$lag_years %in% 0L), , drop = FALSE]
    p$tier[p$driver == "precip_monsoon" & p$lag_years %in% 0L] <- "lead"
  } else if (site %in% names(month) && identical(response, "plant_intro_pct")) {
    i <- which(p$tier == "lead" & p$driver == "precip_winter" & p$lag_years %in% 0L)
    p$tier[i] <- "none"; p$driver[i] <- ""; p$sign[i] <- ""; p$lag_years[i] <- NA; p$confidence[i] <- ""
    p$reason[i] <- paste("A link with winter rain is expected only in a spring survey; NEON's yearly",
                         sprintf("survey here is usually in %s, during the summer monsoon", month[[site]]))
    p$waiting_for[i] <- "a spring survey"
  }
  p
}

# Which driver-table rows apply at a site: the rows for its climate setting that
# hold for every site, plus any written for that site. Where a main driver is
# stated the "none" row is not shown.
expected_links <- do.call(rbind, lapply(annual_sites, function(s) {
  site_setting <- as.character(settings$setting[settings$site == s])
  do.call(rbind, lapply(seq_len(nrow(test_responses)), function(i) {
    p <- priors[priors$setting == site_setting & priors$response == test_responses$response[i] &
                  priors$site %in% c("", s), , drop = FALSE]
    p <- survey_oracle(s, test_responses$response[i], p)
    if (!nrow(p)) return(NULL)
    if (any(p$tier == "lead")) p <- p[p$tier != "none", , drop = FALSE]
    data.frame(site = s, response = test_responses$response[i], signal = test_responses$signal[i],
               role = as.character(p$tier), driver = as.character(p$driver),
               lag = as.integer(p$lag_years), expected = as.character(p$sign),
               confidence = as.character(p$confidence), basis = as.character(p$basis),
               reason = as.character(p$reason), waiting_for = as.character(p$waiting_for),
               source_label = as.character(p$source_label), source_url = as.character(p$source_url),
               site_row = nzchar(as.character(p$site)), stringsAsFactors = FALSE)
  }))
}))
expected_row <- match(link_key(suite), link_key(expected_links))
utf8_same <- function(a, b) identical(enc2utf8(as.character(a)), enc2utf8(as.character(b)))
check(nrow(expected_links) == nrow(suite) && !anyDuplicated(link_key(expected_links)) &&
        !anyNA(expected_row) && setequal(link_key(expected_links), link_key(suite)),
      "suite_links holds every row the driver table states for each site's setting, and no other",
      sprintf("%d rows from %d driver rows at %d sites", nrow(suite), nrow(priors), length(annual_sites)))
check(utf8_same(suite$signal, expected_links$signal[expected_row]) &&
        utf8_same(suite$expected, expected_links$expected[expected_row]) &&
        utf8_same(suite$confidence, expected_links$confidence[expected_row]) &&
        utf8_same(suite$basis, expected_links$basis[expected_row]) &&
        utf8_same(suite$reason, expected_links$reason[expected_row]) &&
        utf8_same(suite$waiting_for, expected_links$waiting_for[expected_row]) &&
        utf8_same(suite$source_label, expected_links$source_label[expected_row]) &&
        utf8_same(suite$source_url, expected_links$source_url[expected_row]) &&
        identical(suite$site_row, expected_links$site_row[expected_row]) &&
        identical(as.character(suite$setting),
                  as.character(settings$setting[match(suite$site, settings$site)])) &&
        identical(as.character(suite$domain),
                  as.character(site_meta$domain[match(suite$site, site_meta$site)])) &&
        identical(suite$ready, test_responses$ready[match(suite$response, test_responses$response)]),
      "each stated link carries the driver table's sign, confidence, basis, reason and source unchanged")
site_response <- paste(suite$site, suite$response, sep = "|")
lead_or_none <- table(factor(site_response[suite$role %in% c("lead", "none")],
                             levels = as.vector(outer(annual_sites, test_responses$response, paste, sep = "|"))))
check(all(suite$role %in% c("lead", "second", "none")) && all(lead_or_none == 1L) &&
        all(suite$expected[suite$role != "none"] %in% c("+", "-")) &&
        all(is.finite(suite$lag[suite$role != "none"]) & suite$lag[suite$role != "none"] >= 0L) &&
        all(nzchar(suite$driver[suite$role != "none"]) & nzchar(suite$label[suite$role != "none"])) &&
        all(suite$driver[suite$role == "none"] == "" & is.na(suite$lag[suite$role == "none"]) &
              suite$tier[suite$role == "none"] == "none" & is.na(suite$n[suite$role == "none"]) &
              suite$years[suite$role == "none"] == "" & is.na(suite$first_year[suite$role == "none"]) &
              is.na(suite$last_year[suite$role == "none"])) &&
        all(nzchar(suite$reason)),
      "every site and measure has exactly one expected main driver or one stated 'no weather driver'",
      sprintf("%d with a main driver, %d with none stated", sum(suite$role == "lead"),
              sum(suite$role == "none")))

# No number under six year-pairs, nor where the yearly number is not ready or not
# measured: r, both p values, the interval, the detrended r and the vote are blank.
result_tiers <- c("supported", "suggestive", "no_clear_link", "opposite")
number_cols <- c("r", "p", "p_adj", "lo", "hi", "r_detrended")
has_number <- Reduce(`|`, lapply(number_cols, function(k) !is.na(suite[[k]])))
has_result <- suite$tier %in% result_tiers
check(all(suite$tier %in% c(result_tiers, "too_few", "none", "not_measured", "not_ready", "not_tested")) &&
        !any(has_number & !has_result) &&
        !any(has_number & (is.na(suite$n) | suite$n < 6L)) &&
        all(!has_result | (is.finite(suite$n) & suite$n >= 6L & is.finite(suite$r) &
                             is.finite(suite$p) & is.finite(suite$p_adj))) &&
        all(is.na(suite$vote[!has_result]) & is.na(suite$vote_detrended[!has_result])) &&
        all(suite$tier[suite$role != "none" & !suite$ready] == "not_ready") &&
        any(suite$tier == "too_few") && any(suite$tier == "not_measured"),
      "no r, p, interval or vote is stored under six year-pairs or where the number is not ready or not measured",
      sprintf("%d rows with a result, %d without", sum(has_result), sum(!has_result & suite$role != "none")))

# Plant species per m2 and introduced cover at the two monsoon-desert sites (Santa Rita
# and the Jornada) are no longer held: each is read at the site's survey month. The kept
# winter row at each late-summer survey is counted in the lead's second p and named
# there, and appears nowhere else: no row of its own, no tier, no pairs, no vote.
desert_plant <- suite[suite$site %in% c("SRER", "JORN") &
                        suite$response %in% c("plant_richness_m2", "plant_intro_pct"), , drop = FALSE]
dp <- function(site, response, role) desert_plant[desert_plant$site == site & desert_plant$response == response &
                                                     desert_plant$role == role, , drop = FALSE]
srer_rich <- dp("SRER", "plant_richness_m2", "lead"); jorn_rich <- dp("JORN", "plant_richness_m2", "lead")
srer_intro <- dp("SRER", "plant_intro_pct", "none"); jorn_intro <- dp("JORN", "plant_intro_pct", "none")
desert_cards <- cards[cards$site %in% c("SRER", "JORN") &
                        cards$response %in% c("plant_richness_m2", "plant_intro_pct"), , drop = FALSE]
dc <- function(site, response) desert_cards[desert_cards$site == site & desert_cards$response == response, , drop = FALSE]
check(all(desert_plant$ready) && !any(desert_plant$tier == "not_ready") &&
        nrow(desert_plant) == 4L && !any(desert_plant$role == "second") &&
        nrow(srer_rich) == 1L && identical(srer_rich$driver, "precip_monsoon") && identical(srer_rich$lag, 0L) &&
        identical(srer_rich$p_adj_also_counts, "precip_winter") && srer_rich$tier %in% result_tiers &&
        is.finite(srer_rich$p_adj) && srer_rich$p_adj >= srer_rich$p &&
        nrow(jorn_rich) == 1L && identical(jorn_rich$driver, "precip_monsoon") && identical(jorn_rich$lag, 0L) &&
        identical(jorn_rich$p_adj_also_counts, "precip_winter") && jorn_rich$tier %in% result_tiers &&
        nrow(srer_intro) == 1L && identical(srer_intro$waiting_for, "a spring survey") &&
        nrow(jorn_intro) == 1L && identical(jorn_intro$waiting_for, "a spring survey") &&
        !any(link_pairs$site %in% c("SRER", "JORN") & link_pairs$response == "plant_richness_m2" & link_pairs$driver == "precip_winter") &&
        !any(suite$driver[suite$role == "second" & suite$lag %in% 0L &
                            paste(suite$site, suite$response) %in% paste(suite$site, suite$response)[nzchar(suite$p_adj_also_counts)]] %in%
               unlist(strsplit(suite$p_adj_also_counts[nzchar(suite$p_adj_also_counts)], ","))) &&
        grepl("both seasonal drivers on this card are counted", dc("SRER", "plant_richness_m2")$caveat_line, fixed = TRUE) &&
        grepl("usually in August", dc("SRER", "plant_richness_m2")$note_line, fixed = TRUE) &&
        identical(dc("SRER", "plant_intro_pct")$caveat_line, "Waiting for a spring survey.") &&
        grepl("usually in September", dc("JORN", "plant_richness_m2")$note_line, fixed = TRUE) &&
        identical(dc("JORN", "plant_intro_pct")$caveat_line, "Waiting for a spring survey."),
      "Santa Rita and Jornada plants are read at their survey month; the kept winter row is counted only in the lead's second p",
      sprintf("SRER species: %s, p %s and %s; JORN species: %s; introduced cover waits for a spring survey at both",
              srer_rich$tier, format(srer_rich$p), format(srer_rich$p_adj), jorn_rich$tier))

# The year-pairs, r, the detrended r and the interval, recomputed for every row.
# The driver in year t is paired with the response in year t + lag; a response
# year that is missing drops its pair. Drivers come from the climate bundle's
# seasonal table (all Daymet years, so a lag-1 pair may use the year before the
# Atlas's first year); the pre-season window is the oracle series built above.
oracle_driver <- function(site, driver) {
  if (identical(driver, "temp_preseason")) {
    o <- preseason_oracle[[site]]$series
    return(data.frame(year = as.integer(o$year), x = as.numeric(o$value)))
  }
  s <- clim$seasonal[clim$seasonal$site == site, , drop = FALSE]
  if (!driver %in% names(s)) return(data.frame(year = integer(), x = numeric()))
  data.frame(year = as.integer(s$year), x = as.numeric(s[[driver]]))
}
oracle_pairs <- function(site, signal, driver, lag) {
  a <- annual[annual$site == site, , drop = FALSE]
  y <- data.frame(response_year = as.integer(a$year), y = as.numeric(a[[signal]]))
  y <- y[is.finite(y$y), , drop = FALSE]
  x <- oracle_driver(site, driver)
  y$year <- y$response_year - as.integer(lag)
  y$x <- x$x[match(y$year, x$year)]
  y <- y[is.finite(y$x), , drop = FALSE]
  y[order(y$year), c("year", "response_year", "x", "y"), drop = FALSE]
}
oracle_stats <- function(m) {
  n <- nrow(m)
  r <- if (n >= 3L) suppressWarnings(stats::cor(m$x, m$y)) else NA_real_
  detrended <- if (n >= 5L) {
    design <- cbind(1, m$year)
    suppressWarnings(stats::cor(stats::lm.fit(design, m$x)$residuals,
                                stats::lm.fit(design, m$y)$residuals))
  } else NA_real_
  half <- if (n > 3L) 1.96 / sqrt(n - 3) else NA_real_
  list(n = n, r = r, r_detrended = detrended,
       lo = if (is.finite(r) && abs(r) < 1) tanh(atanh(r) - half) else NA_real_,
       hi = if (is.finite(r) && abs(r) < 1) tanh(atanh(r) + half) else NA_real_)
}
stated <- which(suite$role != "none")
oracle_link <- lapply(stated, function(i)
  oracle_pairs(suite$site[i], suite$signal[i], suite$driver[i], suite$lag[i]))
oracle_stat <- lapply(oracle_link, oracle_stats)
oracle_n <- vapply(oracle_stat, `[[`, numeric(1), "n")
oracle_r <- vapply(oracle_stat, `[[`, numeric(1), "r")
oracle_years <- vapply(oracle_link, function(m) paste(m$response_year, collapse = ","), character(1))
# The state of every stated row: held as not ready, not measured at the site,
# under six year-pairs (or no correlation to compute), or a result.
measured_here <- vapply(stated, function(i)
  any(is.finite(annual[[suite$signal[i]]][annual$site == suite$site[i]])), logical(1))
testable_here <- test_responses$testable[match(suite$response[stated], test_responses$response)]
expected_state <- ifelse(!testable_here & !measured_here, "not_measured",
                  ifelse(!testable_here, "not_tested",
                  ifelse(!suite$ready[stated], "not_ready",
                  ifelse(!measured_here, "not_measured",
                  ifelse(oracle_n < 6L | !is.finite(oracle_r), "too_few", "result")))))
check(identical(as.integer(suite$n[stated]), as.integer(oracle_n)) &&
        identical(as.character(suite$years[stated]), oracle_years) &&
        identical(suite$first_year[stated], vapply(oracle_link, function(m)
          if (nrow(m)) min(m$response_year) else NA_integer_, integer(1))) &&
        identical(suite$last_year[stated], vapply(oracle_link, function(m)
          if (nrow(m)) max(m$response_year) else NA_integer_, integer(1))) &&
        identical(ifelse(has_result[stated], "result", as.character(suite$tier[stated])), expected_state),
      "year-pairs, their years and each row's state recompute from the annual table and the climate bundle",
      sprintf("%d rows, %d year-pairs", length(stated), sum(oracle_n)))
# The suite method stores r, the interval and the detrended r to two decimals.
shown <- has_result[stated]
rounded_gap <- function(stored, exact) abs(stored - exact) <= 0.005 + 1e-9
check(sum(shown) > 0L &&
        all(rounded_gap(suite$r[stated][shown], oracle_r[shown])) &&
        all(rounded_gap(suite$r_detrended[stated][shown],
                        vapply(oracle_stat[shown], `[[`, numeric(1), "r_detrended"))) &&
        all(rounded_gap(suite$lo[stated][shown], vapply(oracle_stat[shown], `[[`, numeric(1), "lo"))) &&
        all(rounded_gap(suite$hi[stated][shown], vapply(oracle_stat[shown], `[[`, numeric(1), "hi"))) &&
        all(suite$p[stated][shown] > 0 & suite$p[stated][shown] <= 1) &&
        all(abs(suite$p[stated][shown] * 1000 - round(suite$p[stated][shown] * 1000)) < 1e-6 |
              suite$p[stated][shown] < 0.0005) &&
        all(suite$p_adj[stated][shown] >= suite$p[stated][shown] - 1e-9 & suite$p_adj[stated][shown] <= 1) &&
        identical(unname(cascade_fmt_p(c(1 / 2001, 0.0004))), c("p under 0.001", "p under 0.001")),
      "r, its 95% interval and r with the trend removed recompute for every row with six or more year-pairs",
      sprintf("%d rows; p is stored to three places, and one that would round to zero keeps its value (a shuffle p is never zero) and prints as 'p under 0.001' (%d rows)",
              sum(shown), sum(suite$p[stated][shown] < 0.0005)))

# The tier follows the suite rule. Stored values are rounded, so each condition is
# checked with half a rounding step of slack; exact parity with the suite method
# is checked on a sample of sites further down.
stated_sign <- ifelse(suite$expected == "+", 1L, ifelse(suite$expected == "-", -1L, NA_integer_))
use_p <- ifelse(suite$role == "lead", suite$p, suite$p_adj)
tier_ok <- vapply(seq_len(nrow(suite)), function(i) {
  if (!has_result[i]) return(TRUE)
  tier <- suite$tier[i]; r <- suite$r[i]
  went <- sign(r) == stated_sign[i] || abs(r) < 0.005
  against <- sign(r) != stated_sign[i] || abs(r) < 0.005
  switch(tier,
    no_clear_link = use_p[i] >= 0.05 - 0.0005,
    opposite = use_p[i] < 0.05 + 0.0005 && against,
    suggestive = use_p[i] < 0.05 + 0.0005 && went,
    supported = identical(suite$role[i], "lead") && suite$n[i] >= 10L && suite$p[i] < 0.01 + 0.0005 && went &&
      suite$lo[i] * suite$hi[i] >= 0 && is.finite(suite$r_detrended[i]) &&
      (sign(suite$r_detrended[i]) == sign(r) || abs(suite$r_detrended[i]) < 0.005),
    FALSE)
}, logical(1))
check(all(tier_ok) && !any(suite$tier == "supported" & suite$role != "lead"),
      "every tier satisfies the suite rule; only an expected main driver is ever supported",
      paste(sprintf("%s %d", result_tiers, vapply(result_tiers, function(t) sum(suite$tier == t), integer(1))),
            collapse = ", "))

# One vote per site, from a setting-wide main driver with six or more year-pairs:
# did r go the stated way. The size of r plays no part; an r that rounds to zero
# abstains; second drivers and rows written for one site never vote.
voteable <- suite$role == "lead" & !suite$site_row & has_result
expected_vote <- ifelse(voteable, as.integer(sign(suite$r)) * stated_sign, NA_integer_)
expected_vote_detrended <- ifelse(voteable & is.finite(suite$r_detrended),
                                  as.integer(sign(suite$r_detrended)) * stated_sign, NA_integer_)
oracle_r_all <- rep(NA_real_, nrow(suite))
oracle_r_all[stated] <- oracle_r
clear_vote <- voteable & is.finite(oracle_r_all) & abs(oracle_r_all) >= 0.005
check(identical(suite$vote, as.integer(expected_vote)) &&
        identical(suite$vote_detrended, as.integer(expected_vote_detrended)) &&
        all(suite$vote[clear_vote] == as.integer(sign(oracle_r_all[clear_vote])) * stated_sign[clear_vote]) &&
        all(is.na(suite$vote[suite$role != "lead" | suite$site_row])) &&
        sum(!is.na(suite$vote)) > 0L,
      "one vote per site: the sign of r against the stated sign, for a setting-wide main driver with six or more pairs",
      sprintf("%d votes: %d the stated way, %d against, %d flat", sum(!is.na(suite$vote)),
              sum(suite$vote %in% 1L), sum(suite$vote %in% -1L), sum(suite$vote %in% 0L)))

# Vote eligibility, rules (a) to (d). (a) a setting-wide main driver; (b) stated
# with moderate or strong confidence; (c) the yearly number is ready; (d) the
# driver comes first: a lag of a year or more, the pre-season window for green-up,
# or a same-year window that ends in or before the month the response is usually
# measured. The last month of each fixed window is written here by hand.
window_end_month <- c(precip_monsoon = 9L, precip_winter = 3L, precip_cool = 5L, precip_wy = 9L,
                      precip_gs = 9L, precip_spring = 5L, precip_wet_trop = 11L, precip_cal = 12L,
                      temp_spring = 5L, temp_summer = 8L, temp_winter = 2L, temp_cal = 12L, wb_gs = 9L)
# Where the plant feed states a site's survey month, that month replaces the
# response's usual month at the site.
expected_rule_d <- vapply(seq_len(nrow(suite)), function(i) {
  if (suite$role[i] == "none" || is.na(suite$lag[i])) return(FALSE)
  if (suite$lag[i] >= 1L) return(TRUE)
  if (suite$driver[i] == "temp_preseason" && suite$response[i] == "greenup_doy") return(TRUE)
  usual <- test_responses$usual_month[test_responses$response == suite$response[i]]
  if (suite$response[i] %in% c("plant_richness_m2", "plant_intro_pct") &&
      suite$site[i] %in% names(plant_sm) && is.finite(plant_sm[[suite$site[i]]]))
    usual <- plant_sm[[suite$site[i]]]
  end <- unname(window_end_month[suite$driver[i]])
  !is.na(usual) && !is.na(end) && end <= usual
}, logical(1))
expected_eligible <- suite$role == "lead" & !suite$site_row &
  suite$confidence %in% c("moderate", "strong") & suite$ready & expected_rule_d &
  test_responses$testable[match(suite$response, test_responses$response)]
suite_testable <- test_responses$testable[match(suite$response, test_responses$response)]
check(identical(suite$rule_d, expected_rule_d) && identical(suite$vote_eligible, expected_eligible) &&
        all(nzchar(suite$ineligible_reason) == !suite$vote_eligible) &&
        all(suite$ineligible_reason[suite$role == "lead" & !suite$site_row & suite$confidence == "low" &
                                      suite_testable] == "stated with low confidence") &&
        all(suite$ineligible_reason[suite$role == "lead" & !suite$site_row & !suite_testable] ==
              "not tested in this release") &&
        sum(expected_eligible) > 0L,
      "vote eligibility follows rules (a) to (d): setting-wide main driver, moderate or strong, ready, driver first",
      sprintf("%d of %d main-driver rows", sum(expected_eligible), sum(suite$role == "lead")))

# ---------------------------------------------------------------------------
# The count across sites. A stated link is one measure, one kind of driver, one
# direction and one timing; the same link stated in several settings is one
# question. Recounted here from suite_links.
# ---------------------------------------------------------------------------
driver_kind <- c(precip_monsoon = "water", precip_winter = "water", precip_cool = "water",
                 precip_wy = "water", precip_gs = "water", precip_spring = "water",
                 precip_wet_trop = "water", precip_cal = "water", wb_gs = "water",
                 temp_spring = "temperature", temp_summer = "temperature", temp_winter = "temperature",
                 temp_cal = "temperature", temp_preseason = "temperature",
                 swe_max_mm = "snow", melt_doy = "snow", monsoon_onset_doy = "monsoon timing")
check_cols(pooled, CASCADE_POOLED_COLS, "count-across-sites schema")
# A response the table marks not testable (tree growth) enters no count.
pool_at <- suite$role == "lead" & !suite$site_row & suite_testable
pool_rows <- suite[pool_at, , drop = FALSE]
pool_rows$kind <- unname(driver_kind[pool_rows$driver])
pool_rows$class <- ifelse(expected_eligible[pool_at], "eligible",
                          ifelse(pool_rows$confidence == "low", "low_confidence", "not_ready"))
pool_rows$unit <- paste(pool_rows$response, pool_rows$kind, pool_rows$expected, pool_rows$lag, sep = "|")
tail_p <- function(went, voting) sum(stats::dbinom(went:voting, voting, 0.5))
test_holm <- function(p) {
  o <- order(p); m <- length(p)
  adjusted <- pmin(1, cummax((m - seq_along(p) + 1L) * p[o]))
  out <- numeric(m); out[o] <- adjusted
  out
}
pool_key <- unique(pool_rows[, c("unit", "class")])
recount <- do.call(rbind, lapply(seq_len(nrow(pool_key)), function(i) {
  d <- pool_rows[pool_rows$unit == pool_key$unit[i] & pool_rows$class == pool_key$class[i], , drop = FALSE]
  d <- d[order(d$site), , drop = FALSE]
  v <- d[d$vote %in% c(-1L, 1L), , drop = FALSE]
  vd <- v[v$vote_detrended %in% c(-1L, 1L), , drop = FALSE]
  margin <- if (nrow(v)) tapply(v$vote, v$domain, sum) else integer()
  voting <- nrow(v); went <- sum(v$vote == 1L)
  data.frame(unit = pool_key$unit[i], class = pool_key$class[i],
             sites_stated = nrow(d), sites_measured = sum(d$tier != "not_measured"),
             sites_waiting = sum(d$tier == "too_few"), sites_voting = voting, went = went,
             against = voting - went, abstain = sum(d$vote %in% 0L),
             voting_detrended = nrow(vd), went_detrended = sum(vd$vote_detrended == 1L),
             domains = sum(margin != 0), domains_went = sum(margin > 0), domain_ties = sum(margin == 0),
             p = if (voting >= 5L) tail_p(went, voting) else NA_real_,
             voting_sites = paste(v$site, collapse = ","),
             against_sites = paste(v$site[v$vote == -1L], collapse = ", "),
             settings = paste(sort(unique(d$setting)), collapse = ","),
             drivers = paste(sort(unique(d$driver)), collapse = ","),
             stringsAsFactors = FALSE)
}))
recount$tested <- recount$class == "eligible" & recount$sites_voting >= 5L
recount$p_sign <- ifelse(recount$class == "eligible", recount$p, NA_real_)
recount$p_exploratory <- ifelse(recount$class == "low_confidence", recount$p, NA_real_)
recount$p_holm <- NA_real_
if (any(recount$tested)) recount$p_holm[recount$tested] <- test_holm(recount$p_sign[recount$tested])
recount$display <- ifelse(recount$class != "eligible", recount$class,
                   ifelse(recount$sites_voting >= 5L, "tested",
                   ifelse(recount$sites_voting >= 3L, "counted",
                   ifelse(recount$sites_voting >= 1L, "named", "waiting"))))
recount$holds <- recount$tested & !is.na(recount$p_holm) & recount$p_holm < 0.05 &
  2 * recount$went_detrended > recount$voting_detrended & 2 * recount$domains_went > recount$domains
pooled_row <- match(paste(recount$unit, recount$class), paste(pooled$unit, pooled$class))
pooled_at <- pooled[pooled_row, , drop = FALSE]
count_cols <- c("sites_stated", "sites_measured", "sites_waiting", "sites_voting", "went", "against",
                "abstain", "voting_detrended", "went_detrended", "domains", "domains_went", "domain_ties")
check(!anyNA(pool_rows$kind) && nrow(pooled) == nrow(recount) && !anyNA(pooled_row) &&
        !anyDuplicated(paste(pooled$unit, pooled$class)) &&
        all(vapply(count_cols, function(k) identical(as.integer(pooled_at[[k]]), as.integer(recount[[k]])),
                   logical(1))) &&
        identical(as.character(pooled_at$display), recount$display) &&
        identical(as.character(pooled_at$settings), recount$settings) &&
        identical(as.character(pooled_at$drivers), recount$drivers) &&
        identical(as.character(pooled_at$against_sites), recount$against_sites) &&
        identical(gsub(" \\([a-z_]+\\)", "", gsub(", ", ",", pooled_at$voting_sites)), recount$voting_sites) &&
        sum(pooled$sites_stated) == nrow(pool_rows),
      "the count across sites recounts from suite_links: one vote per site, 'none' rows outside every denominator",
      sprintf("%d stated links and classes over %d main-driver rows", nrow(pooled), nrow(pool_rows)))
check(same_num(pooled_at$p_sign, recount$p_sign, tolerance = 1e-12) &&
        same_num(pooled_at$p_holm, recount$p_holm, tolerance = 1e-12) &&
        same_num(pooled_at$p_exploratory, recount$p_exploratory, tolerance = 1e-12) &&
        all(is.na(pooled$p_sign) == !(pooled$class == "eligible" & pooled$sites_voting >= 5L)) &&
        all(is.na(pooled$p_holm) == is.na(pooled$p_sign)) &&
        all(is.na(pooled$p_sign[pooled$class != "eligible"]) & is.na(pooled$p_holm[pooled$class != "eligible"])) &&
        all(is.na(pooled$p_exploratory[pooled$class != "low_confidence"])) &&
        all(pooled$family_size == sum(recount$tested)) &&
        identical(as.logical(pooled_at$holds), as.logical(recount$holds)) &&
        all(pooled$p_sign[!is.na(pooled$p_sign)] > 0),
      "exact one-sided sign test only at five or more voting sites, Holm across that family, low-confidence rows untested",
      sprintf("family of %d; %d low-confidence rows carry an exploratory p for the export only",
              sum(recount$tested), sum(!is.na(pooled$p_exploratory))))
check(all(nzchar(pooled$phrase)) && !any(grepl("\\b(drives|causes|explains)\\b", pooled$phrase, ignore.case = TRUE)) &&
        all(nzchar(pooled$setting_counts)) && all(pooled$why[pooled$class == "eligible"] == "") &&
        all(nzchar(pooled$why[pooled$class != "eligible"])) &&
        identical(unique(pooled$priors_version), cascade$meta$priors_version),
      "every counted link is worded, says why it is not tested where it is not, and names the driver-table version")

check_cols(response_summary, c("response", "measure", "n_sites", "sites_measured", "sites_lead", "sites_six",
                               "sites_went", "sites_against", "sites_waiting", "sites_unmeasured",
                               "sites_not_ready", "sites_not_tested", "sites_no_lead", "sites_none_row"),
           "per-measure summary schema")
summary_recount <- do.call(rbind, lapply(seq_len(nrow(test_responses)), function(i) {
  d <- suite[suite$response == test_responses$response[i], , drop = FALSE]
  lead <- d[d$role == "lead", , drop = FALSE]
  data.frame(response = test_responses$response[i], n_sites = length(annual_sites),
             sites_measured = length(unique(annual$site[is.finite(annual[[test_responses$signal[i]]])])),
             sites_lead = nrow(lead), sites_six = sum(lead$tier %in% result_tiers),
             sites_went = sum(lead$vote %in% 1L), sites_against = sum(lead$vote %in% -1L),
             sites_waiting = sum(lead$tier == "too_few"), sites_unmeasured = sum(lead$tier == "not_measured"),
             sites_not_ready = sum(lead$tier == "not_ready"),
             sites_not_tested = sum(lead$tier == "not_tested"),
             sites_no_lead = length(annual_sites) - nrow(lead),
             sites_none_row = sum(d$role == "none"), stringsAsFactors = FALSE)
}))
check(identical(as.character(response_summary$response), test_responses$response) &&
        all(vapply(setdiff(names(summary_recount), "response"), function(k)
          identical(as.integer(response_summary[[k]]), as.integer(summary_recount[[k]])), logical(1))) &&
        all(response_summary$sites_lead + response_summary$sites_no_lead == length(annual_sites)),
      "per-measure summary recounts: sites with a main driver, with six or more pairs, and with none stated",
      paste(sprintf("%s %d/%d", response_summary$response, response_summary$sites_lead,
                    response_summary$sites_no_lead), collapse = "; "))

# ---------------------------------------------------------------------------
# Cards: the three lines the page shows for a site and measure, in the suite's
# wording. A card never shows a number its link does not hold.
# ---------------------------------------------------------------------------
check_cols(cards, c("site", "response", "tier", "setting_line", "driver_line", "caveat_line",
                    "confidence_line"), "card schema")
card_key <- paste(cards$site, cards$response, sep = "|")
lead_at <- match(card_key, site_response[suite$role == "lead"])
lead_suite <- suite[suite$role == "lead", , drop = FALSE][lead_at, , drop = FALSE]
card_tier <- ifelse(is.na(lead_at), "none", lead_suite$tier)
card_text <- paste(cards$driver_line, cards$caveat_line)
shows_number <- grepl("r = |p = |P = |p under|P under", card_text)
fmt_r_test <- function(r) sprintf("r = %s%.2f", ifelse(r >= 0, "+", "−"), abs(r))
card_has_result <- card_tier %in% result_tiers
check(nrow(cards) == length(annual_sites) * nrow(test_responses) && !anyDuplicated(card_key) &&
        setequal(card_key, unique(site_response)) &&
        identical(as.character(cards$tier), card_tier) &&
        utf8_same(cards$setting_line, settings$fact[match(cards$site, settings$site)]),
      "one card per site and measure, in the state of its main driver, opening with the site's climate line",
      sprintf("%d cards", nrow(cards)))
check(!any(shows_number & !card_has_result) && all(shows_number[card_has_result]) &&
        all(vapply(which(card_has_result), function(i)
          grepl(fmt_r_test(lead_suite$r[i]), card_text[i], fixed = TRUE), logical(1))) &&
        all(grepl("^([0-9]+ of 6|0 usable) (years|year-pairs) so far\\.$|did not change over these",
                  cards$caveat_line[card_tier == "too_few"])) &&
        all(grepl("^Not ready: ", cards$caveat_line[card_tier == "not_ready"])) &&
        all(grepl("^Not tested in this release: ([0-9]+ years? on file|[0-9]+ of 6 years so far)\\.$",
                  cards$caveat_line[card_tier == "not_tested"])) &&
        all(grepl("^The Atlas holds no yearly value for ", cards$caveat_line[card_tier == "not_measured"])),
      "a card shows r and p only with six or more year-pairs, and then the stored r",
      sprintf("%d cards with a number, %d without", sum(card_has_result), sum(!card_has_result)))
check(all(grepl("^Expected main driver: ", cards$driver_line[card_tier != "none"])) &&
        all(grepl("^No weather driver is stated for ", cards$driver_line[card_tier == "none"])) &&
        all(grepl(", the year before\\.", cards$driver_line[card_tier != "none" & lead_suite$lag %in% 1L])) &&
        !any(grepl(", the year before\\.", cards$driver_line[card_tier != "none" & lead_suite$lag %in% 0L])) &&
        !any(grepl("\\b(drives|causes|explains)\\b",
                   paste(cards$setting_line, card_text, cards$confidence_line), ignore.case = TRUE)) &&
        !any(grepl("\\b(drives|causes|explains)\\b",
                   c(suite$reason, suite$waiting_for, suite$label, suite$more), ignore.case = TRUE)) &&
        identical(nzchar(cards$confidence_line),
                  !card_tier %in% c("none", "not_tested") & lead_suite$confidence %in% "low" &
                    test_responses$testable[match(cards$response, test_responses$response)]),
      "cards say 'Expected main driver' or 'No weather driver is stated', never drives, causes or explains")
# A low-confidence lead with a result was tested at its site and is counted in the
# All sites tally; its card says so, and that it can never read supported. Without
# a result it says only the second half. The strings are written out here, not
# read from the helper, and every tested low-confidence card is one lead the tally
# counts (the tally's own test is below).
low_card <- nzchar(cards$confidence_line)
low_tested <- low_card & card_tier %in% result_tiers
low_tally_leads <- sum(suite$role == "lead" & suite$tier %in% result_tiers & suite$confidence %in% "low")
check(all(cards$confidence_line[low_tested] ==
            "Stated with low confidence: it is tested at this site and counted in the All sites tally, but it can never read supported.") &&
        all(cards$confidence_line[low_card & !low_tested] == "Stated with low confidence, so it can never read supported.") &&
        sum(low_tested) == low_tally_leads &&
        !any(card_tier[low_card] == "supported") &&
        !any(grepl("tested verdict", cards$confidence_line, fixed = TRUE)),
      "a low-confidence card with a result says it is tested and counted in the tally but can never read supported",
      sprintf("%d low-confidence cards, %d with a result (%d low-confidence leads in the tally)",
              sum(low_card), sum(low_tested), low_tally_leads))

check_cols(link_pairs, c("site", "response", "role", "driver", "lag", "year", "response_year", "x", "y",
                         "words"), "year-pair schema")
pair_key <- paste(link_pairs$site, link_pairs$response, link_pairs$role, link_pairs$driver,
                  link_pairs$lag, sep = "|")
pair_count <- table(factor(pair_key, levels = link_key(suite)))
expects_pairs <- suite$role != "none" & !suite$tier %in% c("not_ready", "not_tested")
oracle_pair_table <- do.call(rbind, lapply(which(expects_pairs[stated]), function(j) {
  m <- oracle_link[[j]]
  if (!nrow(m)) return(NULL)
  cbind(key = link_key(suite[stated[j], , drop = FALSE]), m, stringsAsFactors = FALSE)
}))
pair_order <- order(pair_key, link_pairs$year)
oracle_order <- order(oracle_pair_table$key, oracle_pair_table$year)
check(all(pair_key %in% link_key(suite)) &&
        identical(as.integer(pair_count[expects_pairs]), as.integer(suite$n[expects_pairs])) &&
        all(pair_count[!expects_pairs] == 0L) &&
        all(link_pairs$response_year - link_pairs$year == link_pairs$lag) &&
        nrow(link_pairs) == nrow(oracle_pair_table) &&
        identical(pair_key[pair_order], oracle_pair_table$key[oracle_order]) &&
        identical(as.integer(link_pairs$year[pair_order]), as.integer(oracle_pair_table$year[oracle_order])) &&
        same_num(link_pairs$x[pair_order], oracle_pair_table$x[oracle_order], tolerance = 1e-9) &&
        same_num(link_pairs$y[pair_order], oracle_pair_table$y[oracle_order], tolerance = 0) &&
        all(nzchar(link_pairs$words)),
      "the year-pairs behind each link are the driver and response years, with under-six links still listed",
      sprintf("%d year-pairs behind %d links", nrow(link_pairs), sum(pair_count > 0L)))

# Exact parity with the suite method on a sample: the four sites the page is
# checked at and the first site of every climate setting. R/climate.R is loaded
# into its own environment so nothing of it leaks into the checks above.
suite_method <- new.env(parent = globalenv())
eval(parse(file = "R/climate.R", encoding = "UTF-8", keep.source = FALSE), envir = suite_method)
suite_clim <- suite_method$climate_load("data/climate.rds")
parity_sites <- sort(unique(c("SRER", "HARV", "KONZ", "TEAK",
  vapply(split(as.character(settings$site), as.character(settings$setting)), function(s) sort(s)[1],
         character(1)))))
parity_cols <- c("n", "r", "p", "p_adj", "lo", "hi", "r_detrended")
parity <- do.call(rbind, lapply(parity_sites, function(s) {
  a <- annual[annual$site == s, , drop = FALSE]
  do.call(rbind, lapply(seq_len(nrow(test_responses)), function(i) {
    y <- data.frame(year = a$year, value = as.numeric(a[[test_responses$signal[i]]]))
    y <- y[is.finite(y$value), , drop = FALSE]
    b <- suite_clim
    if (identical(test_responses$response[i], "greenup_doy") && nrow(y))
      b <- suite_method$climate_with_onset(suite_clim, s, stats::median(y$value))
    sm <- if (test_responses$response[i] %in% c("plant_richness_m2", "plant_intro_pct") &&
              s %in% names(plant_sm)) plant_sm[[s]] else NA_integer_
    t <- suite_method$climate_driver_test(b, s, test_responses$response[i], y, nperm = 2000L,
                                          survey_month = sm)
    if (is.null(t) || is.null(t$links)) return(NULL)
    lk <- t$links
    # The kept season at a late survey is counted in the lead's second p only.
    if (isTRUE(t$survey$kept))
      lk <- lk[!(lk$role == "second" & lk$driver %in% t$survey$other & lk$lag %in% 0L), , drop = FALSE]
    if (!nrow(lk)) return(NULL)
    cbind(site = s, response = test_responses$response[i], lk, stringsAsFactors = FALSE)
  }))
}))
parity_row <- match(link_key(parity), link_key(suite))
parity_suite <- suite[parity_row, , drop = FALSE]
parity_shown <- parity_suite$tier %in% result_tiers
check(!anyNA(parity_row) &&
        nrow(parity) == sum(suite$site %in% parity_sites & suite$role != "none") &&
        identical(as.integer(parity$n), parity_suite$n) &&
        identical(as.character(parity$years), as.character(parity_suite$years)) &&
        utf8_same(parity$label, parity_suite$label) && utf8_same(parity$more, parity_suite$more) &&
        all(vapply(parity_cols[-1], function(k)
          same_num(parity[[k]][parity_shown], parity_suite[[k]][parity_shown], tolerance = 1e-12),
          logical(1))) &&
        identical(as.character(parity$tier[parity_shown]), as.character(parity_suite$tier[parity_shown])) &&
        all(parity$tier[!parity_shown & parity_suite$tier == "too_few"] == "too_few") &&
        sum(parity_shown) > 0L,
      "per-site numbers and tiers are the suite method's own (climate_driver_test, 2,000 shuffles), unchanged",
      sprintf("%d sites, %d links, %d with a result", length(parity_sites), nrow(parity), sum(parity_shown)))

# A measure held as not ready. None is held today (ground beetles were, until the
# Atlas read the Ground Beetle app's own rate on 2026-12-06), so this test makes a
# hold: the production join, run at Santa Rita with ground beetles marked not ready.
# The lead keeps its driver, its year-pair count and its years, but stores no r, p,
# interval or vote, cannot vote and draws no year-pair; its card names the driver
# and gives the reason. The family above holds the same lead with a result.
hold_env <- new.env(parent = suite_method)
hold_env$CASCADE_RESPONSES <- CASCADE_RESPONSES[CASCADE_RESPONSES$response == "beetle_activity", , drop = FALSE]
hold_env$CASCADE_RESPONSES$ready <- FALSE
hold_env$CASCADE_RESPONSES$ready_reason <- "Not ready: a hold made by this test."
held_join <- cascade_site_stated_links
environment(held_join) <- hold_env
held <- held_join(suite_clim, "SRER", annual[annual$site == "SRER", , drop = FALSE],
                  domain = site_meta$domain[site_meta$site == "SRER"], nperm = 2000L,
                  long_site = feed_long[feed_long$site == "SRER", , drop = FALSE])
held_lead <- held$links[held$links$role == "lead", , drop = FALSE]
free_lead <- suite[suite$site == "SRER" & suite$response == "beetle_activity" & suite$role == "lead", , drop = FALSE]
check(nrow(held_lead) == 1L && nrow(free_lead) == 1L &&
        identical(held_lead$tier, "not_ready") && free_lead$tier %in% result_tiers &&
        identical(held_lead$driver, free_lead$driver) && identical(held_lead$n, free_lead$n) &&
        identical(held_lead$years, free_lead$years) && identical(held_lead$ready, FALSE) &&
        all(is.na(unlist(held_lead[number_cols]))) &&
        is.na(held_lead$vote) && is.na(held_lead$vote_detrended) && identical(held_lead$vote_eligible, FALSE) &&
        (is.null(held$pairs) || !nrow(held$pairs)) && (is.null(held$thin_pairs) || !nrow(held$thin_pairs)) &&
        nrow(held$cards) == 1L && identical(held$cards$tier, "not_ready") &&
        identical(held$cards$caveat_line, "Not ready: a hold made by this test.") &&
        identical(held$cards$driver_line, sprintf("Expected main driver: %s.", free_lead$label)),
      "a measure held as not ready keeps its driver and years but stores and shows no result (a hold the test makes)",
      sprintf("Santa Rita ground beetles: %s with %d year-pairs in the family, not ready under the hold",
              free_lead$tier, free_lead$n))

# Thin years on the scatter. A year the product app marks thin is drawn beside its
# link with the app's own value and never enters the year-pairs behind r.
thin_pairs <- cascade$link_thin_pairs
tp_signal <- test_responses$signal[match(thin_pairs$response, test_responses$response)]
tp_long <- match(paste(thin_pairs$site, thin_pairs$response_year, tp_signal),
                 paste(feed_long$site, feed_long$year, feed_long$key))
check(is.data.frame(thin_pairs) && identical(names(thin_pairs), CASCADE_THIN_PAIR_COLS) && nrow(thin_pairs) > 0L &&
        all(paste(thin_pairs$site, thin_pairs$response_year, tp_signal) %in% feed_thin_key) &&
        !anyNA(tp_long) && identical(as.numeric(thin_pairs$y), as.numeric(feed_long$value[tp_long])) &&
        identical(as.character(thin_pairs$note), as.character(feed_long$note[tp_long])) &&
        all(link_key(thin_pairs) %in% link_key(suite)) &&
        !any(paste(link_key(thin_pairs), thin_pairs$response_year) %in%
               paste(link_key(link_pairs), link_pairs$response_year)) &&
        all(suite$tier[match(link_key(thin_pairs), link_key(suite))] %in% c(result_tiers, "too_few")),
      "a thin year is drawn beside its link with the app's value and note, and never enters the year-pairs behind r",
      sprintf("%d thin points on %d links", nrow(thin_pairs), length(unique(link_key(thin_pairs)))))

# Puerto Rico and Hurricane Maria (climate layer notes, section 0.7). Daymet reads
# September 2017 as drier than usual at the Puerto Rico sites, so it misses the
# storm. The 2017 pairs are kept, and every land link there with a 2017 weather year
# carries one line saying so; no card anywhere else does. The sentence is written here.
maria_line <- paste("The weather record here does not hold Hurricane Maria in September 2017,",
                    "so a year-pair with 2017 weather is kept but misses the storm.")
pr_land <- c("GUAN", "LAJA")
pr_pairs <- rbind(link_pairs[, c("site", "response", "year")], thin_pairs[, c("site", "response", "year")])
maria_due <- unique(paste(pr_pairs$site, pr_pairs$response)[pr_pairs$site %in% pr_land & pr_pairs$year == 2017L])
maria_has <- paste(cards$site, cards$response)[grepl(maria_line, cards$note_line, fixed = TRUE)]
check(identical(CASCADE_MARIA_LINE, maria_line) && length(maria_due) > 0L && setequal(maria_due, maria_has) &&
        !any(grepl("Hurricane Maria", cards$note_line[!cards$site %in% pr_land], fixed = TRUE)) &&
        any(link_pairs$site %in% pr_land & link_pairs$year == 2017L),
      "a Puerto Rico link with a 2017 weather year keeps that pair and says the weather record misses Hurricane Maria",
      paste(sort(maria_has), collapse = ", "))

# The per-site results counted across sites, with what chance alone would give.
# A hand fixture first: five leads with a result (one supported, two suggestive, one
# no clear link, one opposite), a second row and two leads with no result, which
# are not counted. Three of the five have ten or more pairs and are not stated with
# low confidence, so only those three could be supported. 0.025 x 5 = 0.125 and
# 0.005 x 3 = 0.015: fewer than one each.
tally_fixture <- data.frame(
  role = c("lead", "lead", "lead", "lead", "lead", "second", "lead", "lead"),
  tier = c("supported", "suggestive", "suggestive", "no_clear_link", "opposite", "suggestive", "too_few", "not_tested"),
  n = c(12L, 8L, 11L, 10L, 6L, 9L, 4L, 7L),
  confidence = c("strong", "low", "moderate", "moderate", "strong", "moderate", "moderate", "moderate"),
  stringsAsFactors = FALSE)
tt <- cascade_tier_tally(tally_fixture)
tally_leads <- function(n, confidence, tier = "no_clear_link")
  data.frame(role = "lead", tier = tier, n = n, confidence = confidence, stringsAsFactors = FALSE)
tt_big <- cascade_tier_tally(tally_leads(rep(10L, 120L), "moderate"))
# 400 leads that could all be supported: 0.025 x 400 = 10 and 0.005 x 400 = 2.
tt_400 <- cascade_tier_tally(tally_leads(rep(10L, 400L), "strong"))
# 107 leads, 16 of them with ten or more pairs and every one of those stated with
# low confidence (the December 2026 snapshot's shape): 0.025 x 107 = 2.675, about
# 3, and none can be supported, for that reason.
none_fixture <- data.frame(role = "lead", tier = rep(c("suggestive", "no_clear_link"), c(22L, 85L)),
                           n = rep(c(8L, 10L), c(91L, 16L)),
                           confidence = rep(c("moderate", "low"), c(91L, 16L)),
                           stringsAsFactors = FALSE)
tt_none <- cascade_tier_tally(none_fixture)
# The conditional: one of the sixteen restated with moderate confidence, the
# record the second sentence names stops being true and the sentence changes.
flip_fixture <- none_fixture; flip_fixture$confidence[92L] <- "moderate"
tt_flip <- cascade_tier_tally(flip_fixture)
# No record of ten years at all, one such record (low), and no lead with a result.
tt_short <- cascade_tier_tally(tally_leads(rep(8L, 30L), "moderate"))
tt_one <- cascade_tier_tally(tally_leads(c(rep(8L, 29L), 12L), rep(c("moderate", "low"), c(29L, 1L))))
tt_empty <- cascade_tier_tally(tally_leads(7L, "moderate", tier = "too_few"))
supported_needs <- "ten or more year-pairs and an expectation stated with moderate or strong confidence"
# The split by stated confidence, each group beside 2.5% of itself, rounded the
# same way. The December 2026 snapshot's shape: 27 leads stated with moderate or
# strong confidence, 8 of them suggestive (0.025 x 27 = 0.675, fewer than one),
# and 80 stated with low confidence, 14 suggestive (0.025 x 80 = 2, about 2); the
# 16 with ten or more pairs are all low.
snap_fixture <- rbind(
  tally_leads(rep(8L, 27L), rep(c("moderate", "strong", "moderate", "strong"), c(4L, 4L, 12L, 7L)),
              tier = rep(c("suggestive", "no_clear_link"), c(8L, 19L))),
  tally_leads(rep(c(8L, 10L), c(64L, 16L)), "low", tier = rep(c("suggestive", "no_clear_link"), c(14L, 66L))))
tt_snap <- cascade_tier_tally(snap_fixture)
# Only low-confidence leads (0.025 x 40 = 1), and one result in each group.
tt_low <- cascade_tier_tally(tally_leads(rep(8L, 40L), "low", tier = rep(c("suggestive", "no_clear_link"), c(3L, 37L))))
tt_sing <- cascade_tier_tally(rbind(
  tally_leads(rep(8L, 10L), "moderate", tier = rep(c("suggestive", "no_clear_link"), c(1L, 9L))),
  tally_leads(rep(8L, 50L), "low", tier = rep(c("suggestive", "no_clear_link"), c(1L, 49L)))))
all_chance <- unlist(lapply(list(tt, tt_big, tt_400, tt_none, tt_flip, tt_short, tt_one, tt_snap, tt_low, tt_sing),
                            function(x) c(x$chance, x$split_line, x$supported_line)))
check(tt$leads == 5L && tt$leads_ten == 3L && tt$leads_ten_any == 3L && tt$supported == 1L && tt$suggestive == 2L &&
        tt$no_clear_link == 1L && tt$opposite == 1L &&
        same_num(tt$expected_suggestive, 0.125, 0) && same_num(tt$expected_supported, 0.015, 0) &&
        identical(tt$tally, paste("Of the 5 expected main drivers with six or more year-pairs at their site,",
                                  "1 is supported, 2 suggestive, 1 shows no clear link and 1 runs opposite to what was expected.")) &&
        identical(tt$chance, paste("By chance alone, with no link at any site, fewer than one of these 5 would read",
                                   "suggestive or supported and fewer than one opposite.")) &&
        identical(tt$supported_line, paste0("Supported needs ", supported_needs, "; 3 of these 5 qualify, and by chance",
                                            " alone fewer than one would read supported.")) &&
        identical(tt_big$chance, paste("By chance alone, with no link at any site, about 3 of these 120 would read",
                                       "suggestive or supported and about 3 opposite.")) &&
        identical(tt_big$supported_line, paste0("Supported needs ", supported_needs, "; 120 of these 120 qualify, and",
                                                " by chance alone fewer than one would read supported.")) &&
        identical(tt_400$chance, paste("By chance alone, with no link at any site, about 10 of these 400 would read",
                                       "suggestive or supported and about 10 opposite.")) &&
        identical(tt_400$supported_line, paste0("Supported needs ", supported_needs, "; 400 of these 400 qualify, and",
                                                " by chance alone about 2 would read supported.")) &&
        !any(grepl("\\bp\\b|\\b(drives|causes|explains)\\b", all_chance, ignore.case = TRUE)) &&
        !any(grepl(intToUtf8(8212L), all_chance, fixed = TRUE)),
      "the chance sentences give 2.5% each way and 0.5% of the leads that could be supported, rounded (hand fixture)")
check(tt_none$leads == 107L && tt_none$leads_ten == 0L && tt_none$leads_ten_any == 16L &&
        identical(tt_none$tally, paste("Of the 107 expected main drivers with six or more year-pairs at their site,",
                                       "0 are supported, 22 suggestive, 85 show no clear link and 0 run opposite to what was expected.")) &&
        identical(tt_none$chance, paste("By chance alone, with no link at any site, about 3 of these 107 would read",
                                        "suggestive and about 3 opposite.")) &&
        identical(tt_none$supported_line, paste0("None can read supported: that needs ", supported_needs, ", and all 16",
                                                 " of these with ten or more year-pairs were stated with low confidence.")) &&
        identical(cascade_tally_chance_text(tt_none), paste(tt_none$chance, tt_none$split_line, tt_none$supported_line)) &&
        tt_flip$leads_ten == 1L &&
        identical(tt_flip$chance, paste("By chance alone, with no link at any site, about 3 of these 107 would read",
                                        "suggestive or supported and about 3 opposite.")) &&
        identical(tt_flip$supported_line, paste0("Supported needs ", supported_needs, "; 1 of these 107 qualifies, and",
                                                 " by chance alone fewer than one would read supported.")) &&
        !grepl("low confidence", tt_flip$supported_line, fixed = TRUE) &&
        identical(tt_short$supported_line,
                  "None can read supported yet: that needs ten or more year-pairs, and none of these has that many.") &&
        identical(tt_one$supported_line, paste0("None can read supported: that needs ", supported_needs, ", and the one",
                                                " of these with ten or more year-pairs was stated with low confidence.")) &&
        tt_empty$leads == 0L && identical(tt_empty$chance, "") && identical(tt_empty$supported_line, "") &&
        identical(tt_empty$split_line, "") && identical(cascade_tally_chance_text(tt_empty), ""),
      "why none is supported is counted, not written in: the sentence names the low-confidence records only while every record of ten or more is one (hand fixture)")
check(tt_snap$leads_firm == 27L && tt_snap$suggestive_firm == 8L && tt_snap$leads_low == 80L &&
        tt_snap$suggestive_low == 14L && same_num(tt_snap$expected_firm, 0.675, 1e-12) &&
        same_num(tt_snap$expected_low, 2, 1e-12) &&
        identical(tt_snap$split_line, paste("Of the 27 stated with moderate or strong confidence, 8 read suggestive, where",
                                            "fewer than one would by chance; of the 80 stated with low confidence, 14 do,",
                                            "where about 2 would.")) &&
        identical(cascade_tally_chance_text(tt_snap), paste(
          "By chance alone, with no link at any site, about 3 of these 107 would read suggestive and about 3 opposite.",
          tt_snap$split_line,
          paste0("None can read supported: that needs ", supported_needs, ", and all 16 of these with ten or more",
                 " year-pairs were stated with low confidence."))) &&
        identical(tt$split_line, paste("Of the 4 stated with moderate or strong confidence, 2 read suggestive or",
                                       "supported, where fewer than one would by chance; of the 1 stated with low",
                                       "confidence, 1 does, where fewer than one would.")) &&
        identical(tt_none$split_line, paste("Of the 91 stated with moderate or strong confidence, 22 read suggestive,",
                                            "where about 2 would by chance; of the 16 stated with low confidence, 0 do,",
                                            "where fewer than one would.")) &&
        identical(tt_big$split_line, paste("Of the 120 stated with moderate or strong confidence, 0 read suggestive or",
                                           "supported, where about 3 would by chance.")) &&
        identical(tt_low$split_line, "Of the 40 stated with low confidence, 3 read suggestive, where about 1 would by chance.") &&
        identical(tt_sing$split_line, paste("Of the 10 stated with moderate or strong confidence, 1 reads suggestive, where",
                                            "fewer than one would by chance; of the 50 stated with low confidence, 1 does,",
                                            "where about 1 would.")) &&
        all(vapply(list(tt, tt_big, tt_400, tt_none, tt_flip, tt_snap, tt_low, tt_sing), function(x)
          x$leads_firm + x$leads_low == x$leads && x$suggestive_firm + x$suggestive_low == x$suggestive + x$supported,
          logical(1))),
      "the split by stated confidence gives each group its own chance count and drops the half of an empty group (hand fixture)")

# The aquatic context: each card is the one the product app shows, recomputed here
# with the layer's own calls from aquatic_long (thin years left out; My Little Inverts
# passes each site's survey month). The nouns are the ones the apps pass.
aq_clim <- suite_method$climate_load("data/climate_aquatic.rds")
aq_words <- data.frame(response = c("swc_spc", "swc_doc", "inv_density", "inv_ept_share"),
                       noun = c("Specific conductance", "Dissolved organic carbon", "Collection density", "EPT share"),
                       plural = c("specific conductance", "dissolved organic carbon", "collection density", "EPT share"),
                       inv = c(FALSE, FALSE, TRUE, TRUE), stringsAsFactors = FALSE)
inv_sm <- stats::setNames(sm_tab$survey_month[sm_tab$product == "inv"], sm_tab$site[sm_tab$product == "inv"])
aq_cards <- cascade$aquatic_cards
aq_links <- cascade$aquatic_links
aq_recomputed <- do.call(rbind, lapply(sort(as.character(aq_clim$settings$site)), function(s)
  do.call(rbind, lapply(seq_len(nrow(aq_words)), function(i) {
    f <- aq_long[aq_long$site == s & aq_long$key == aq_words$response[i], , drop = FALSE]
    y <- f[!f$thin & is.finite(f$value), c("year", "value"), drop = FALSE]
    sm <- if (aq_words$inv[i] && s %in% names(inv_sm)) as.integer(inv_sm[[s]]) else NA_integer_
    t <- suite_method$climate_driver_test(aq_clim, s, aq_words$response[i], y, nperm = 2000L, survey_month = sm)
    if (is.null(t)) return(NULL)
    cl <- suite_method$climate_card_lines(t, aq_words$noun[i], aq_words$plural[i])
    tier <- cl$tier %||% "none"
    if (!nrow(f) && !identical(tier, "none")) tier <- "not_measured"
    data.frame(site = s, response = aq_words$response[i], tier = tier, driver_line = cl$driver %||% "",
               caveat_line = if (identical(tier, "not_measured")) NA_character_ else cl$caveat %||% "",
               stringsAsFactors = FALSE)
  }))))
aq_row <- match(paste(aq_recomputed$site, aq_recomputed$response), paste(aq_cards$site, aq_cards$response))
aq_caveat_ok <- is.na(aq_recomputed$caveat_line) | aq_recomputed$caveat_line == aq_cards$caveat_line[aq_row]
check(is.data.frame(aq_cards) && identical(names(aq_cards), CASCADE_AQUATIC_CARD_COLS) &&
        nrow(aq_recomputed) == nrow(aq_cards) && !anyNA(aq_row) && !anyDuplicated(aq_row) &&
        identical(aq_recomputed$tier, as.character(aq_cards$tier[aq_row])) &&
        utf8_same(aq_recomputed$driver_line, aq_cards$driver_line[aq_row]) && all(aq_caveat_ok) &&
        !any(aq_cards$site %in% annual_sites) &&
        all(grepl("water year", paste(aq_cards$driver_line, aq_cards$caveat_line)[
          aq_cards$response %in% c("swc_spc", "swc_doc") & aq_cards$tier %in% result_tiers], fixed = TRUE)),
      "each aquatic card is the product app's own card, rebuilt here with the layer, at its own aquatic site",
      sprintf("%d cards at %d aquatic sites: %s", nrow(aq_cards), length(unique(aq_cards$site)),
              paste(sprintf("%s %d", names(table(aq_cards$tier)), as.integer(table(aq_cards$tier))), collapse = ", ")))
check(is.data.frame(aq_links) && identical(names(aq_links), CASCADE_AQUATIC_LINK_COLS) &&
        all(aq_links$site %in% aq_cards$site) && !any(aq_links$site %in% annual_sites) &&
        all(is.na(aq_links$r[aq_links$n < 6L])) && all(is.na(aq_links$p[aq_links$n < 6L])) &&
        identical(unique(as.character(aq_links$priors_version)), cascade$meta$priors_version) &&
        !any(aq_links$tier == "supported" & (aq_links$confidence == "low" | aq_links$n < 10L)),
      "the aquatic links carry no r or p under six years and no low-confidence lead past suggestive; they never vote",
      sprintf("%d rows", nrow(aq_links)))

# The suite's own tests of R/climate.R and data/climate.rds, run as shipped.
climate_test <- suppressWarnings(system2(file.path(R.home("bin"), "Rscript"),
                                         c("--vanilla", "scripts/test_climate.R"),
                                         stdout = TRUE, stderr = TRUE))
climate_test_status <- attr(climate_test, "status")
check((is.null(climate_test_status) || identical(as.integer(climate_test_status), 0L)) &&
        any(grepl("^All [0-9]+ climate checks passed(\\.|; [0-9]+ skipped in this copy: .*\\.)$", climate_test)) &&
        !any(grepl("^FAIL", climate_test)),
      "the suite's climate tests (scripts/test_climate.R) pass against the copied climate files",
      utils::tail(climate_test[nzchar(climate_test)], 1L))

# ---------------------------------------------------------------------------
# The search index: a projection of the bundle's stated links for the all-sites
# grid. It adds no number of its own, so every cell is recounted from suite_links.
# ---------------------------------------------------------------------------
check_cols(search, c("grid", "link_catalog", "site_strength", "schema_version", "source_bundle_md5",
                     "source_bundle_rows", "source_bundle_priors", "priors_version", "tier_rule",
                     "trend_sensitivity_version", "trend_sensitivity_note",
                     "spatial_sensitivity_version", "spatial_sensitivity_note",
                     "greenup_index_version", "greenup_index_note", "built", "n_sites", "n_links"),
           "search index schema")
check(identical(search$schema_version, SEARCH_INDEX_SCHEMA_VERSION) &&
        identical(search$source_bundle_md5, bundle_md5) &&
        identical(as.integer(search$source_bundle_rows), nrow(suite)) &&
        identical(as.integer(search$source_bundle_priors), nrow(priors)) &&
        identical(search$priors_version, cascade$meta$priors_version) &&
        identical(search$tier_rule, TIER_RULE_VERSION) &&
        identical(search$trend_sensitivity_version, TREND_SENSITIVITY_VERSION) &&
        identical(search$trend_sensitivity_note, TREND_SENSITIVITY_NOTE) &&
        identical(search$spatial_sensitivity_version, SPATIAL_SENSITIVITY_VERSION) &&
        identical(search$spatial_sensitivity_note, SPATIAL_SENSITIVITY_NOTE) &&
        identical(search$greenup_index_version, GREENUP_INDEX_VERSION) &&
        identical(search$greenup_index_note, GREENUP_INDEX_NOTE) &&
        identical(search$built, cascade$meta$built_when) &&
        identical(as.integer(search$n_sites), length(annual_sites)) &&
        identical(as.integer(search$n_links), nrow(pooled)),
      "search index is stamped with the exact bundle, driver table and rule versions it was built from")

grid <- search$grid
check_cols(grid, c("site", "setting", "response", "measure", "state", "direction", "driver", "label",
                   "lag", "n", "r", "p", "confidence", "vote_eligible", "has_second"),
           "all-sites grid schema")
grid_key <- paste(grid$site, grid$response, sep = "|")
all_leads <- suite[suite$role == "lead", , drop = FALSE]
grid_lead <- match(grid_key, paste(all_leads$site, all_leads$response, sep = "|"))
grid_state <- ifelse(is.na(grid_lead), "none", all_leads$tier[grid_lead])
grid_vote <- all_leads$vote[grid_lead]
grid_direction <- ifelse(is.na(grid_vote), "",
                         ifelse(grid_vote == 1L, "as stated", ifelse(grid_vote == -1L, "other way", "flat")))
grid_second <- grid_key %in% site_response[suite$role == "second"]
empty_states <- c("none", "too_few", "not_measured", "not_ready", "not_tested")
check(nrow(grid) == length(annual_sites) * nrow(test_responses) && !anyDuplicated(grid_key) &&
        setequal(grid_key, unique(site_response)) &&
        identical(as.character(grid$state), grid_state) &&
        identical(as.character(grid$direction), grid_direction) &&
        identical(as.logical(grid$has_second), grid_second) &&
        identical(as.character(grid$setting),
                  as.character(settings$setting[match(grid$site, settings$site)])) &&
        identical(as.integer(grid$n[!is.na(grid_lead)]), all_leads$n[grid_lead[!is.na(grid_lead)]]) &&
        same_num(grid$r, ifelse(is.na(grid_lead), NA_real_, all_leads$r[grid_lead]), tolerance = 0) &&
        same_num(grid$p, ifelse(is.na(grid_lead), NA_real_, all_leads$p[grid_lead]), tolerance = 0) &&
        !any(!is.na(grid$r) & !grid$state %in% result_tiers) &&
        !any(!is.na(grid$p) & !grid$state %in% result_tiers) &&
        all(grid$direction[!grid$state %in% result_tiers] == ""),
      "each grid cell is the state of that site's main driver, with r and p only where six or more pairs exist",
      sprintf("%d cells", nrow(grid)))
tier_cols <- vapply(TIER_META, `[[`, character(1), "col")
tier_labs <- vapply(TIER_META, `[[`, character(1), "lab")
check(setequal(names(TIER_META), c(result_tiers, empty_states)) &&
        all(unique(grid$state) %in% names(TIER_META)) &&
        all(setdiff(empty_states, "not_ready") %in% grid$state) &&
        !anyDuplicated(unname(tier_cols)) && !anyDuplicated(unname(tier_labs)) &&
        identical(unname(tier_labs[["none"]]), "No weather driver stated"),
      "the five kinds of empty cell are five different states with five different colours (none is held as not ready today; the key stays for a future hold)",
      paste(sprintf("%s %d", empty_states, vapply(empty_states, function(s) sum(grid$state == s), integer(1))),
            collapse = ", "))
# The tally on the All sites tab counts the grid's cells: one main driver per site
# and measure. Only a lead with ten or more pairs, not stated with low confidence,
# can be supported, and none stated with low confidence is promoted past suggestive.
bundle_tt <- cascade_tier_tally(suite)
grid_result <- grid[grid$state %in% result_tiers, , drop = FALSE]
check(bundle_tt$leads == nrow(grid_result) &&
        bundle_tt$leads_ten == sum(grid_result$n >= 10L & grid_result$confidence != "low") &&
        bundle_tt$supported == sum(grid$state == "supported") && bundle_tt$suggestive == sum(grid$state == "suggestive") &&
        bundle_tt$no_clear_link == sum(grid$state == "no_clear_link") && bundle_tt$opposite == sum(grid$state == "opposite") &&
        same_num(bundle_tt$expected_suggestive, 0.025 * nrow(grid_result), 1e-12) &&
        !any(grid$state == "supported" & (grid$confidence == "low" | grid$n < 10L)),
      "the tally counts each site's main driver once, beside what chance alone would give, and promotes no low-confidence lead",
      sprintf("%d leads: %d supported, %d suggestive, %d no clear link, %d opposite; by chance about %.1f and %.2f",
              bundle_tt$leads, bundle_tt$supported, bundle_tt$suggestive, bundle_tt$no_clear_link,
              bundle_tt$opposite, bundle_tt$expected_suggestive, bundle_tt$expected_supported))
# The two sentences beside it, recounted from the grid: the chance count rounded
# from 2.5% of the leads, and the reason none can be supported only while the
# grid bears it out (records of ten or more exist and every one is low confidence).
# Every lead in the tally states its confidence, so "moderate or strong" is exact.
grid_long <- grid_result$n >= 10L
grid_k10 <- sum(grid_long & grid_result$confidence %in% c("moderate", "strong"))
about_n <- function(x) if (x < 1) "fewer than one" else sprintf("about %d", as.integer(round(x)))
expect_supported_line <- if (!nrow(grid_result)) {
  ""
} else if (grid_k10 > 0L) {
  sprintf("Supported needs ten or more year-pairs and an expectation stated with moderate or strong confidence; %d of these %d %s, and by chance alone %s would read supported.",
          grid_k10, nrow(grid_result), if (grid_k10 == 1L) "qualifies" else "qualify", about_n(0.005 * grid_k10))
} else if (any(grid_long)) {
  sprintf("None can read supported: that needs ten or more year-pairs and an expectation stated with moderate or strong confidence, and %s with ten or more year-pairs %s stated with low confidence.",
          if (sum(grid_long) == 1L) "the one of these" else sprintf("all %d of these", sum(grid_long)),
          if (sum(grid_long) == 1L) "was" else "were")
} else {
  "None can read supported yet: that needs ten or more year-pairs, and none of these has that many."
}
# The split by stated confidence, recounted from the grid with its own words.
grid_firm <- grid_result$confidence %in% c("moderate", "strong")
grid_hit <- grid_result$state %in% c("suggestive", "supported")
n_gf <- sum(grid_firm); h_gf <- sum(grid_firm & grid_hit); n_gl <- sum(!grid_firm); h_gl <- sum(!grid_firm & grid_hit)
split_halves <- c(
  if (n_gf > 0L) sprintf("of the %d stated with moderate or strong confidence, %d %s %s, where %s would by chance",
                         n_gf, h_gf, if (h_gf == 1L) "reads" else "read",
                         if (grid_k10 > 0L) "suggestive or supported" else "suggestive", about_n(0.025 * n_gf)),
  if (n_gl > 0L && n_gf > 0L) sprintf("of the %d stated with low confidence, %d %s, where %s would",
                                      n_gl, h_gl, if (h_gl == 1L) "does" else "do", about_n(0.025 * n_gl)),
  if (n_gl > 0L && n_gf == 0L) sprintf("of the %d stated with low confidence, %d %s suggestive, where %s would by chance",
                                       n_gl, h_gl, if (h_gl == 1L) "reads" else "read", about_n(0.025 * n_gl)))
expect_split <- if (!nrow(grid_result)) "" else {
  s <- paste(split_halves, collapse = "; ")
  paste0(toupper(substr(s, 1L, 1L)), substr(s, 2L, nchar(s)), ".")
}
check(identical(bundle_tt$split_line, expect_split) &&
        bundle_tt$leads_firm == n_gf && bundle_tt$leads_low == n_gl &&
        bundle_tt$suggestive_firm == h_gf && bundle_tt$suggestive_low == h_gl &&
        n_gf + n_gl == nrow(grid_result) &&
        identical(cascade_tally_chance_text(bundle_tt),
                  paste(c(bundle_tt$chance, bundle_tt$split_line, bundle_tt$supported_line)[
                    nzchar(c(bundle_tt$chance, bundle_tt$split_line, bundle_tt$supported_line))], collapse = " ")),
      "beside the tally: the results split by stated confidence, each beside what chance alone would give it, recounted from the grid",
      bundle_tt$split_line)
check(all(grid_result$confidence %in% c("low", "moderate", "strong")) &&
        bundle_tt$leads_ten == grid_k10 && bundle_tt$leads_ten_any == sum(grid_long) &&
        identical(bundle_tt$chance, if (!nrow(grid_result)) "" else
          sprintf("By chance alone, with no link at any site, %s of these %d would read %s and %s opposite.",
                  about_n(0.025 * nrow(grid_result)), nrow(grid_result),
                  if (grid_k10 > 0L) "suggestive or supported" else "suggestive", about_n(0.025 * nrow(grid_result)))) &&
        identical(bundle_tt$supported_line, expect_supported_line) &&
        (grid_k10 > 0L || bundle_tt$supported == 0L),
      "beside the tally: what chance alone would give, then why none can read supported, recounted from the grid",
      bundle_tt$supported_line)

catalog <- search$link_catalog
check_cols(catalog, c("link_id", "unit", "class", "display", "response", "measure", "kind", "expected",
                      "lag", "phrase", "labels", "settings", "confidence", "sites_stated",
                      "sites_voting", "went"), "link catalogue schema")
check(nrow(catalog) == nrow(pooled) && !anyDuplicated(catalog$link_id) &&
        identical(as.character(catalog$link_id), paste(pooled$unit, pooled$class, sep = "|")) &&
        identical(as.character(catalog$display), as.character(pooled$display)) &&
        identical(as.character(catalog$phrase), as.character(pooled$phrase)) &&
        identical(as.integer(catalog$sites_voting), as.integer(pooled$sites_voting)) &&
        identical(as.integer(catalog$went), as.integer(pooled$went)) &&
        !any(grepl("^p$|^p_", names(catalog))) && !any(grepl("^p$|^p_", names(search$site_strength))),
      "link catalogue mirrors the count across sites and carries no p value")

strength <- search$site_strength
state_count_cols <- paste0("n_", names(TIER_META))
check_cols(strength, c("site", "setting", "n_stated", "n_as_stated", "n_other_way", state_count_cols),
           "site-strength schema")
strength_row <- match(annual_sites, strength$site)
strength_recount <- function(test) vapply(annual_sites, function(s) sum(test[grid$site == s]), integer(1))
check(nrow(strength) == length(annual_sites) && !anyNA(strength_row) &&
        identical(as.integer(strength$n_stated[strength_row]), unname(strength_recount(grid$state != "none"))) &&
        identical(as.integer(strength$n_as_stated[strength_row]),
                  unname(strength_recount(grid$direction == "as stated"))) &&
        identical(as.integer(strength$n_other_way[strength_row]),
                  unname(strength_recount(grid$direction == "other way"))) &&
        all(vapply(names(TIER_META), function(state)
          identical(as.integer(strength[[paste0("n_", state)]][strength_row]),
                    unname(strength_recount(grid$state == state))), logical(1))) &&
        all(rowSums(strength[, state_count_cols, drop = FALSE]) == nrow(test_responses)),
      "site-strength counts recount from the grid: eight measures per site, split by state")

# ---------------------------------------------------------------------------
# The companion: for every tested link, the same count with the years NEON
# sampled less left out. Counts only: it holds no pooled correlation and no p.
# ---------------------------------------------------------------------------
tested_units <- as.character(pooled$unit[pooled$display == "tested"])
meta_attr <- function(name) attr(meta_companion, name, exact = TRUE)
check(is.list(meta_companion) && length(meta_companion) == length(tested_units) &&
        identical(as.character(names(meta_companion) %||% character()), tested_units),
      "companion holds one entry per tested link", sprintf("%d tested", length(tested_units)))
check(identical(meta_attr("schema_version"), CASCADE_META_SCHEMA_VERSION) &&
        identical(meta_attr("inference_schema"), "cascade-companion-leave-years-out-count-v1") &&
        identical(meta_attr("leave_out"), list(`2020` = 2020L, `2020_2021` = c(2020L, 2021L))) &&
        grepl("COVID-19", meta_attr("leave_out_reason"), fixed = TRUE) &&
        grepl("under six pairs does not vote", meta_attr("leave_out_reason"), fixed = TRUE),
      "companion states which years it leaves out and why")
meta_source_local_build_inputs <- meta_attr("source_local_build_inputs")
meta_local_inputs <- meta_attr("local_meta_inputs")
meta_local_paths <- c("scripts/cascade_meta.R", "scripts/generation_guard.R", "R/cascade_helpers.R")
meta_toolchain <- meta_attr("build_toolchain")
check(identical(meta_attr("source_bundle_md5"), bundle_md5) &&
        identical(meta_attr("source_bundle_schema"), CASCADE_BUNDLE_SCHEMA_VERSION) &&
        identical(meta_attr("tier_rule"), TIER_RULE_VERSION) &&
        identical(meta_attr("priors_version"), cascade$meta$priors_version) &&
        identical(meta_attr("greenup_index_version"), GREENUP_INDEX_VERSION) &&
        identical(meta_attr("greenup_index_note"), GREENUP_INDEX_NOTE) &&
        identical(meta_attr("trend_sensitivity_version"), TREND_SENSITIVITY_VERSION) &&
        identical(meta_attr("trend_sensitivity_note"), TREND_SENSITIVITY_NOTE) &&
        identical(meta_attr("spatial_sensitivity_version"), SPATIAL_SENSITIVITY_VERSION) &&
        identical(meta_attr("spatial_sensitivity_note"), SPATIAL_SENSITIVITY_NOTE) &&
        identical(meta_attr("built"), cascade$meta$built_when) &&
        identical(meta_attr("source_snapshot_method"), cascade$meta$source_snapshot_method) &&
        identical(meta_attr("source_build_script_md5"), cascade$meta$build_script_md5) &&
        identical(meta_attr("source_adapters_md5"), cascade$meta$source_adapters_md5) &&
        identical(meta_source_local_build_inputs, lbi),
      "companion is stamped with the exact bundle, build inputs and rule versions it was counted from")
check(is.data.frame(meta_local_inputs) &&
        identical(names(meta_local_inputs), c("relative_path", "md5")) &&
        identical(as.character(meta_local_inputs$relative_path), meta_local_paths) &&
        identical(as.character(meta_local_inputs$md5), unname(tools::md5sum(meta_local_paths))) &&
        identical(meta_attr("meta_script_md5"), unname(tools::md5sum("scripts/cascade_meta.R"))) &&
        is.data.frame(meta_toolchain) && identical(as.character(meta_toolchain$component), "R") &&
        identical(as.character(meta_toolchain$version),
                  as.character(bt$version[bt$component == "R"])) &&
        identical(meta_attr("r_version"), as.character(meta_toolchain$version)),
      "companion fingerprints its own executable inputs and uses the bundle's R version")

# Test-owned recount from the year-pairs. A site votes in a leave-out count only
# with six or more pairs left; r is rounded to two places before its sign is read.
leave_out_recount <- function(unit, drop_years) {
  rows <- pool_rows[pool_rows$unit == unit & pool_rows$class == "eligible" &
                      pool_rows$vote %in% c(-1L, 1L), , drop = FALSE]
  rows <- rows[order(rows$site), , drop = FALSE]
  votes <- vapply(seq_len(nrow(rows)), function(i) {
    m <- link_pairs[link_pairs$site == rows$site[i] & link_pairs$response == rows$response[i] &
                      link_pairs$role == "lead" & link_pairs$driver == rows$driver[i] &
                      link_pairs$lag == rows$lag[i] & !link_pairs$response_year %in% drop_years, , drop = FALSE]
    if (nrow(m) < 6L) return(NA_integer_)
    r <- round(suppressWarnings(stats::cor(m$x, m$y)), 2)
    if (!is.finite(r)) return(NA_integer_)
    as.integer(sign(r)) * (if (identical(rows$expected[i], "-")) -1L else 1L)
  }, integer(1))
  list(sites = nrow(rows), under_six = sum(is.na(votes)), abstain = sum(votes %in% 0L),
       voting = sum(votes %in% c(-1L, 1L)), went = sum(votes %in% 1L),
       against = sort(rows$site[votes %in% -1L]))
}
companion_ok <- vapply(meta_companion, function(x) {
  u <- pooled[pooled$unit == x$unit & pooled$display == "tested", , drop = FALSE]
  whole <- leave_out_recount(x$unit, integer())
  sets <- meta_attr("leave_out")
  nrow(u) == 1L && identical(as.integer(x$sites_voting), as.integer(u$sites_voting)) &&
    identical(as.integer(x$went), as.integer(u$went)) && identical(x$phrase, u$phrase) &&
    whole$under_six == 0L && whole$voting == u$sites_voting && whole$went == u$went &&
    identical(names(x$leave_out), names(sets)) &&
    all(vapply(names(sets), function(set) {
      got <- x$leave_out[[set]]; want <- leave_out_recount(x$unit, sets[[set]])
      identical(as.integer(got$years), as.integer(sets[[set]])) &&
        identical(as.integer(got$sites), as.integer(want$sites)) &&
        identical(as.integer(got$under_six), as.integer(want$under_six)) &&
        identical(as.integer(got$abstain), as.integer(want$abstain)) &&
        identical(as.integer(got$voting), as.integer(want$voting)) &&
        identical(as.integer(got$went), as.integer(want$went)) &&
        identical(sort(strsplit(got$against_sites, ",", fixed = TRUE)[[1]]), want$against) &&
        got$sites == got$under_six + got$abstain + got$voting
    }, logical(1)))
}, logical(1))
companion_names <- unique(unlist(lapply(meta_companion, function(x)
  c(names(x), unlist(lapply(x$leave_out, names))))))
check(all(companion_ok) &&
        !any(grepl("^p$|^p_|pval|p_value|^r$|pooled_r|estimate|tau", companion_names)),
      "leave-years-out counts recount from the year-pairs; the companion holds no p and no pooled r",
      if (length(meta_companion)) paste(vapply(meta_companion, function(x)
        paste(vapply(x$leave_out, function(lo) sprintf("%s left out %d of %d",
                                                        paste(lo$years, collapse = " and "), lo$went, lo$voting),
                     character(1)), collapse = "; "), character(1)), collapse = " | ") else "no tested link")
meta_source <- paste(readLines("scripts/cascade_meta.R", warn = FALSE), collapse = "\n")
global_source <- paste(readLines("global.R", warn = FALSE), collapse = "\n")
server_source <- paste(readLines("server.R", warn = FALSE), collapse = "\n")
check(!grepl("library\\s*\\(|requireNamespace\\s*\\(|metafor::|brms::|\\brma\\s*\\(", meta_source) &&
        !grepl("library\\s*\\(\\s*metafor|requireNamespace\\s*\\(\\s*[\"']metafor|metafor::",
               paste(global_source, server_source)) &&
        grepl("cascade_leave_out_counts(", meta_source, fixed = TRUE),
      "companion and runtime load no meta-analysis package: r is never averaged between sites")
# 2026-12-06: a new site or link clears scatterYear() before the outputs run
# (priority above 0). The year picker and the year detail read scatterYear()
# beside input$site and input$linkPick; cleared after them, they were invalidated
# again in the flush they had just run in, and Shiny 1.14's browser refuses a
# flush that sends a value for such an output when it was reported hidden in the
# same message (Water Chemistry on a phone).
server_calls <- function(exprs, pred) {
  hits <- list()
  walk <- function(x) {
    if (!is.call(x)) return(invisible())
    if (pred(x)) hits[[length(hits) + 1L]] <<- x
    for (i in seq_along(x)[-1L]) if (!identical(x[[i]], quote(expr = ))) walk(x[[i]])
  }
  for (x in exprs) walk(x)
  hits
}
year_clears <- lapply(server_calls(parse("server.R", keep.source = FALSE), function(x)
  identical(x[[1]], as.name("observeEvent"))), function(x) match.call(shiny::observeEvent, x))
year_clears <- Filter(function(m) identical(m$handlerExpr, quote(scatterYear(NULL))), year_clears)
year_clear_on <- vapply(year_clears, function(m) paste(deparse(m$eventExpr), collapse = ""), character(1))
year_clear_priority <- vapply(year_clears, function(m)
  if (is.numeric(m$priority) && length(m$priority) == 1L) m$priority else 0, numeric(1))
check(length(year_clears) == 2L && setequal(year_clear_on, c("input$site", "input$linkPick")) &&
        all(year_clear_priority > 0),
      "a new site or link clears scatterYear() before the outputs run (priority above 0)",
      paste(sprintf("%s at priority %s", year_clear_on, year_clear_priority), collapse = "; "))

csv_codebook <- utils::read.csv("data/neon-cascade-codebook.csv", stringsAsFactors = FALSE,
                                check.names = FALSE, encoding = "UTF-8")
check(!length(cascade_artifact_text_issues(csv_codebook, "codebook CSV")),
      "codebook CSV satisfies the UTF-8 serialization contract")
check(identical(as.data.frame(cascade$codebook), csv_codebook), "RDS/CSV codebook parity")
check(!anyDuplicated(cascade$codebook$key), "codebook keys are unique")
check(setequal(cascade$codebook$key, emitted_cols),
      "codebook exactly covers annual signal/support fields",
      sprintf("%d fields", nrow(cascade$codebook)))
check(all(!is.na(cascade$codebook$unit) & nzchar(cascade$codebook$unit) &
            !is.na(cascade$codebook$na_meaning) & nzchar(cascade$codebook$na_meaning) &
            !is.na(cascade$codebook$n_gate) & nzchar(cascade$codebook$n_gate)),
      "every codebook field publishes unit, NA meaning, and gate")
weather_codebook <- cascade$codebook[match(weather_keys, cascade$codebook$key), , drop = FALSE]
snow_keys <- c("swe_max_mm", "melt_doy")
check(!anyNA(weather_codebook$key) &&
        all(weather_codebook$n_gate[!weather_codebook$key %in% snow_keys] == "Daymet: every month present") &&
        all(weather_codebook$n_gate[weather_codebook$key %in% snow_keys] == "Daymet: every day present") &&
        all(grepl("Daymet", weather_codebook$na_meaning, fixed = TRUE)) &&
        all(grepl("modelled", weather_codebook$na_meaning[weather_codebook$key %in% snow_keys], fixed = TRUE)) &&
        all(grepl("never a stated driver",
                  weather_codebook$na_meaning[weather_codebook$key %in% c("precip", "temp")], fixed = TRUE)) &&
        grepl("month green-up usually falls in",
              weather_codebook$na_meaning[weather_codebook$key == "temp_preseason"], fixed = TRUE) &&
        !any(grepl("tower|gauge|12 of 12", paste(weather_codebook$na_meaning, weather_codebook$n_gate))),
      "codebook names Daymet as the source and the gate of every weather window")
fruiting_codebook <- cascade$codebook[cascade$codebook$key %in%
  c("fruiting_pct", "fruiting_n_eligible_months",
    "fruiting_peak_n_individuals"), , drop = FALSE]
check(nrow(fruiting_codebook) == 3L &&
        grepl("Opportunistic observed-month",
              fruiting_codebook$label[fruiting_codebook$key == "fruiting_pct"],
              fixed = TRUE) &&
        all(grepl("context.?only|audit", fruiting_codebook$n_gate)),
      "codebook names fruiting as an opportunistic context-only peak with support")
greenup_codebook <- cascade$codebook[cascade$codebook$key %in%
  c("greenup_doy", "greenup_doy_additive"), , drop = FALSE]
check(nrow(greenup_codebook) == 2L &&
        all(grepl("future refreshes can revise historical",
                  greenup_codebook$na_meaning, fixed = TRUE)),
      "both green-up estimators disclose retrospective snapshot revision")
# The feed numbers and their efforts: the codebook says where each comes from, quotes the
# product app's own thin rule, and gives the effort's unit as the feed states it.
feed_cb <- stats::setNames(seq_len(nrow(cascade$codebook)), cascade$codebook$key)
feed_cb_value <- cascade$codebook[feed_cb[feed_wide_keys], , drop = FALSE]
feed_cb_effort <- cascade$codebook[feed_cb[paste0(feed_wide_keys, "_effort")], , drop = FALSE]
feed_product_of <- registry_oracle$product[match(feed_wide_keys, registry_oracle$key)]
feed_rule_of <- cascade$meta$feeds$thin_rule[match(feed_product_of, cascade$meta$feeds$product)]
feed_effort_unit_of <- vapply(feed_wide_keys, function(k)
  unique(cascade$annual_long$effort_unit[cascade$annual_long$key == k])[1], character(1))
check(!anyNA(feed_cb_value$key) && !anyNA(feed_cb_effort$key) &&
        all(feed_cb_value$n_gate == ifelse(feed_cb_value$key %in% test_responses$signal[!test_responses$testable],
                                           "feed: a thin site-year is left out; not tested in this release",
                                           "feed: a thin site-year is left out")) &&
        all(vapply(seq_along(feed_wide_keys), function(i)
          grepl(feed_rule_of[i], feed_cb_value$na_meaning[i], fixed = TRUE), logical(1))) &&
        all(grepl("audit denominator from the feed", feed_cb_effort$n_gate)) &&
        identical(feed_cb_effort$unit, unname(feed_effort_unit_of)) &&
        identical(feed_cb_value$unit, CASCADE_FEED_REGISTRY$unit[match(feed_wide_keys, CASCADE_FEED_REGISTRY$key)]),
      "codebook states each feed number's thin rule, and each effort column's unit as the feed gives it")
check(!any(c("mammal_mnka", "mammal_trap_nights", "mammal_captures", "plant_unknown_pct",
             "bird_observed_point_visits", "mosq_trap_nights", "mosq_total_catch") %in% cascade$codebook$key),
      "the codebook holds none of the columns the Atlas used to recompute from the product bundles")

# ---------------------------------------------------------------------------
# Helper regressions on hand-built fixtures: the count across sites, its wording
# and the sentences the page prints. Expected values are hand arithmetic.
# ---------------------------------------------------------------------------
fixture_links <- function(site, vote, response = "greenup_doy", driver = "temp_preseason",
                          expected = "-", lag = 0L, role = "lead", confidence = "moderate",
                          tier = "no_clear_link", domain = "D01", setting = "temperate_forest",
                          site_row = FALSE, ready = TRUE, vote_detrended = vote,
                          label = "March to May temperature") {
  eligible <- role == "lead" & !site_row & confidence %in% c("moderate", "strong") & ready
  data.frame(site = site, setting = setting, domain = domain, response = response, role = role,
             driver = driver, label = label, lag = as.integer(lag), expected = expected,
             tier = tier, confidence = confidence, site_row = site_row, ready = ready,
             vote_eligible = eligible, vote = as.integer(vote), vote_detrended = as.integer(vote_detrended),
             ineligible_reason = ifelse(eligible, "", ifelse(role != "lead", "only a lead votes",
                                 ifelse(site_row, "a row written for one site does not vote",
                                 ifelse(confidence == "low", "stated with low confidence", "response not ready")))),
             priors_version = "fixture", stringsAsFactors = FALSE)
}
pool_fixture <- rbind(
  # A: six sites the stated way in three domains, and one site whose r is zero.
  fixture_links(sprintf("A%d", 1:6), 1L, domain = rep(c("D01", "D02", "D03"), each = 2)),
  fixture_links("A7", 0L, domain = "D04"),
  # B: five sites, four the stated way, a year ahead.
  fixture_links(sprintf("B%d", 1:5), c(1L, 1L, 1L, 1L, -1L), response = "mammal_cpue",
                driver = "precip_monsoon", expected = "+", lag = 1L, setting = "monsoon_desert",
                domain = sprintf("D1%d", 1:5), label = "July to September rain"),
  # A second driver and a row written for one site in B: neither votes.
  fixture_links("B1", 1L, response = "mammal_cpue", driver = "precip_winter", expected = "+", lag = 1L,
                role = "second", setting = "monsoon_desert", label = "October to March rain"),
  fixture_links("B9", 1L, response = "mammal_cpue", driver = "precip_monsoon", expected = "+", lag = 1L,
                site_row = TRUE, setting = "monsoon_desert", label = "July to September rain"),
  # C: four voting sites, counted and not tested. D: two, named. E: none yet.
  fixture_links(sprintf("C%d", 1:4), c(1L, 1L, 1L, -1L), response = "mosq_activity",
                driver = "precip_gs", expected = "+", label = "April to September rain"),
  fixture_links(c("JORN", "SRER"), c(1L, 1L), response = "plant_intro_pct", driver = "precip_cool",
                expected = "+", tier = c("suggestive", "no_clear_link"), setting = "cold_desert",
                label = c("October to May rain", "October to May rain and snow")),
  fixture_links("E1", NA_integer_, response = "bird_index", driver = "precip_winter", expected = "+",
                tier = "too_few", label = "October to March rain"),
  # Low confidence: five of five the stated way, shown as a count and never tested.
  fixture_links(sprintf("L%d", 1:5), 1L, confidence = "low", setting = "mediterranean",
                label = "January to March temperature"),
  # A measure that is not ready: no vote at all.
  fixture_links(c("N1", "N2"), NA_integer_, response = "plant_richness_m2", driver = "precip_winter",
                expected = "+", tier = "not_ready", ready = FALSE, label = "October to March rain"))
pool_fixture$vote_detrended[pool_fixture$site == "A6"] <- -1L
pooled_fixture <- cascade_pooled_stated(pool_fixture, c(temperate_forest = "Temperate forest",
                                                        mediterranean = "Winter-wet, summer-dry"))
pf <- function(unit, class = "eligible") pooled_fixture[pooled_fixture$unit == unit & pooled_fixture$class == class, ]
pf_a <- pf("greenup_doy|temperature|-|0"); pf_b <- pf("mammal_cpue|water|+|1")
pf_c <- pf("mosq_activity|water|+|0"); pf_d <- pf("plant_intro_pct|water|+|0")
pf_e <- pf("bird_index|water|+|0"); pf_low <- pf("greenup_doy|temperature|-|0", "low_confidence")
pf_nr <- pf("plant_richness_m2|water|+|0", "not_ready")
check(identical(names(pooled_fixture), CASCADE_POOLED_COLS) && nrow(pooled_fixture) == 7L &&
        identical(pooled_fixture$display, c("tested", "tested", "counted", "named", "waiting",
                                            "low_confidence", "not_ready")) &&
        all(pooled_fixture$family_size == 2L),
      "pooled fixture: tested at five or more voting sites, counted at three or four, named at one or two")
check(pf_a$sites_stated == 7L && pf_a$sites_voting == 6L && pf_a$went == 6L && pf_a$abstain == 1L &&
        isTRUE(all.equal(pf_a$p_sign, 1 / 64)) && isTRUE(all.equal(pf_a$p_holm, 2 / 64)) &&
        pf_a$voting_detrended == 6L && pf_a$went_detrended == 5L &&
        pf_a$domains == 3L && pf_a$domains_went == 3L && isTRUE(pf_a$holds) &&
        pf_b$sites_stated == 5L && pf_b$sites_voting == 5L && pf_b$went == 4L && pf_b$against == 1L &&
        isTRUE(all.equal(pf_b$p_sign, 6 / 32)) && isTRUE(all.equal(pf_b$p_holm, 6 / 32)) &&
        !isTRUE(pf_b$holds) && identical(pf_b$against_sites, "B5"),
      "exact one-sided sign test with Holm across the tested family; a zero r abstains; second and site rows never vote",
      "6 of 6: p = 1/64, corrected 2/64; 4 of 5: p = 6/32")
check(pf_c$sites_voting == 4L && pf_c$went == 3L && is.na(pf_c$p_sign) && is.na(pf_c$p_holm) &&
        pf_d$sites_voting == 2L && is.na(pf_d$p_sign) &&
        identical(pf_d$voting_sites, "JORN (suggestive), SRER (no_clear_link)") &&
        pf_e$sites_voting == 0L && pf_e$sites_waiting == 1L && is.na(pf_e$p_sign) &&
        !any(c(pf_c$holds, pf_d$holds, pf_e$holds)),
      "under five voting sites a link is counted or named and gets no p")
check(pf_low$sites_voting == 5L && pf_low$went == 5L && is.na(pf_low$p_sign) && is.na(pf_low$p_holm) &&
        isTRUE(all.equal(pf_low$p_exploratory, 1 / 32)) && !isTRUE(pf_low$holds) &&
        identical(pf_low$why, "stated with low confidence") &&
        pf_nr$sites_stated == 2L && pf_nr$sites_voting == 0L && is.na(pf_nr$p_exploratory) &&
        identical(pf_nr$why, "response not ready") && grepl("not ready", pf_nr$setting_counts, fixed = TRUE) &&
        all(is.na(pooled_fixture$p_exploratory[pooled_fixture$class != "low_confidence"])),
      "a low-confidence link is counted, kept out of the tested family and holds an exploratory p for the export only")
# "Holds across sites" needs all of: a corrected p under 0.05, most sites the same
# way with the trend removed, and most NEON domains the same way.
holds_fixture <- function(...) cascade_pooled_stated(fixture_links(...))
one_domain_against <- holds_fixture(sprintf("H%d", 1:9), c(rep(1L, 8), -1L), domain = c(rep("D01", 8), "D02"))
trend_split <- holds_fixture(sprintf("H%d", 1:6), 1L, domain = sprintf("D0%d", 1:6),
                             vote_detrended = c(1L, 1L, 1L, -1L, -1L, -1L))
all_clear <- holds_fixture(sprintf("H%d", 1:6), 1L, domain = sprintf("D0%d", 1:6))
check(isTRUE(all.equal(one_domain_against$p_holm, 10 / 512)) && one_domain_against$domains == 2L &&
        one_domain_against$domains_went == 1L && !isTRUE(one_domain_against$holds) &&
        trend_split$p_holm < 0.05 && trend_split$went_detrended == 3L && !isTRUE(trend_split$holds) &&
        isTRUE(all_clear$holds) && all_clear$family_size == 1L,
      "a link holds across sites only with a small corrected p, a detrended majority and a domain majority")

check(identical(cascade_unit_phrase("greenup_doy", "temperature", "-", 0L,
                                    c("March to May temperature", "February to April temperature")),
                "Green-up came earlier after a warmer pre-season") &&
        identical(cascade_unit_phrase("mammal_cpue", "water", "+", 1L, "July to September rain"),
                  "Catch rate was higher the year after a wetter July to September") &&
        identical(cascade_unit_phrase("plant_intro_pct", "water", "+", 0L,
                                      c("October to May rain", "October to May rain and snow")),
                  "Introduced cover was higher in years with a wetter October to May") &&
        identical(cascade_unit_phrase("mosq_activity", "water", "+", 0L,
                                      c("July to September rain", "April to September rain")),
                  "Mosquito catch was higher in years with more rain in each site's stated season") &&
        identical(cascade_unit_phrase("mosq_activity", "temperature", "+", 0L, "June to August temperature"),
                  "Mosquito catch was higher in years with a warmer June to August") &&
        identical(cascade_unit_phrase("not_a_response", "water", "+", 0L, "x"), "") &&
        identical(pf_d$phrase, "Introduced cover was higher in years with a wetter October to May"),
      "a counted link is worded from its measure, direction, timing and window; rain and 'rain and snow' are one window")
check(identical(unname(cascade_fmt_p(c(0.0000179, 0.0004, 0.001, 0.0461, 0.2266, NA))),
                c("p under 0.001", "p under 0.001", "p = 0.001", "p = 0.046", "p = 0.23", "p not available")) &&
        identical(cascade_fmt_r(c(0.66, -0.3, NA, 0)),
                  c("r = +0.66", "r = −0.30", "", "r = +0.00")),
      "p is never printed as zero; r is printed to two places with its sign")

summary_grid <- data.frame(
  site = "FIX", setting = "monsoon_desert", response = CASCADE_RESPONSES$response,
  state = c("suggestive", "none", "not_ready", "no_clear_link", "not_ready", "too_few", "none", "not_tested"),
  stringsAsFactors = FALSE)
check(identical(cascade_site_summary(summary_grid),
                c("Six of the eight yearly measures here have a weather driver stated in advance.",
                  "Small mammals went the expected way: suggestive, not settled.",
                  "Introduced plant cover shows no clear link yet.",
                  "Mosquitoes have under six years so far.",
                  "Plant species and ground beetles are not ready to read yet.",
                  "Tree growth is shown as context and not tested in this release.",
                  "No weather driver is stated for green-up or birds.")) &&
        identical(cascade_site_summary(transform(summary_grid, state = "none")),
                  "No weather driver is stated in advance for any of the eight yearly measures here.") &&
        identical(cascade_site_summary(transform(summary_grid,
                    state = c("supported", rep("none", 7))))[1:2],
                  c("One of the eight yearly measures here has a weather driver stated in advance.",
                    "Small mammals are supported at this site.")) &&
        !length(cascade_site_summary(summary_grid[0, ])),
      "a site's first sentences count the stated drivers and give 'none stated' its own sentence")

network_summary <- data.frame(response = CASCADE_RESPONSES$response, measure = CASCADE_RESPONSES$measure,
                              n_sites = 46L,
                              sites_no_lead = c(30L, 4L, 30L, 42L, 44L, 2L, 41L, 32L),
                              sites_not_tested = c(0L, 0L, 0L, 0L, 0L, 0L, 0L, 14L),
                              stringsAsFactors = FALSE)
network_summary$sites_lead <- network_summary$n_sites - network_summary$sites_no_lead
network_companion <- list(list(unit = "greenup_doy|temperature|-|0", leave_out = list(
  `2020` = list(years = 2020L, went = 6L, voting = 6L),
  `2020_2021` = list(years = c(2020L, 2021L), went = 4L, voting = 5L))))
network_fixture <- cascade_network_lines(pooled_fixture, network_summary, network_companion)
network_low <- unlist(network_fixture[c("low", "not_ready", "counted", "named", "waiting")])
has_p <- function(x) grepl("p = |p under|P = |p not available", x)
network_tested <- stats::setNames(network_fixture$tested,
                                  vapply(network_fixture$tested, `[[`, character(1), "unit"))
network_a <- network_tested[["greenup_doy|temperature|-|0"]]
network_b <- network_tested[["mammal_cpue|water|+|1"]]
check(length(network_fixture$tested) == 2L && is.null(network_fixture$only) &&
        identical(network_a$headline, "Green-up came earlier after a warmer March to May at 6 of 6 sites") &&
        grepl("one-sided sign test p = 0\\.016, and p = 0\\.03[12] corrected for 2 pooled tests", network_a$detail) &&
        grepl("3 of 3 NEON domains; 5 of 6 with the trend removed; 6 of 6 with 2020 left out; 4 of 5 with 2020 and 2021 left out",
              network_a$detail, fixed = TRUE) &&
        grepl("^Holds across sites", network_a$verdict) && is.null(network_a$against) &&
        identical(network_b$verdict, "4 of 5 sites, not enough to say.") &&
        identical(network_b$against, "Went the other way: B5.") &&
        !grepl("left out", network_b$detail, fixed = TRUE),
      "a tested link prints its count, the sign-test p, the corrected p with the family size, and the counts beside it")
check(identical(network_fixture$counted,
                "mosquito catch was higher in years with a wetter April to September at 3 of 4 sites") &&
        identical(network_fixture$named,
                  "introduced cover higher in years with a wetter October to May: JORN (suggestive), SRER (no clear link, stated way)") &&
        identical(network_fixture$waiting,
                  "bird count higher in years with a wetter October to March: stated at 1 site, none with six years yet") &&
        identical(network_fixture$low,
                  "green-up came earlier after a warmer January to March at 5 of 5 sites") &&
        identical(network_fixture$not_ready,
                  "species count higher in years with a wetter October to March: stated at 2 sites") &&
        !any(has_p(network_low)) &&
        identical(network_fixture$none_line,
                  "No weather driver leads at 30 of 46 sites for small mammals, 4 for green-up, 30 for plant species, 42 for introduced plant cover, 44 for ground beetles, 2 for mosquitoes, 41 for birds and 32 for trees.") &&
        identical(network_fixture$context,
                  "Tree growth: an expected main driver is stated at 14 sites; it is shown as context and not tested in this release") &&
        !has_p(network_fixture$context),
      "counted, named, waiting, low-confidence and not-ready links print no p; 'none stated' has its own line")
one_tested <- cascade_network_lines(all_clear, network_summary)
none_tested <- cascade_network_lines(pooled_fixture[pooled_fixture$display != "tested", ], network_summary)
check(identical(one_tested$only, "It is the only stated link with enough sites to test.") &&
        grepl("one-sided sign test p = 0.016, corrected for 1 pooled test", one_tested$tested[[1]]$detail,
              fixed = TRUE) &&
        identical(none_tested$only, "No stated link has five voting sites yet, so none is tested.") &&
        !length(none_tested$tested),
      "the page prints the family size, and says so when one link or no link can be tested")

grid_fixture <- cascade_site_grid(transform(pool_fixture, n = 8L, r = 0.4, p = 0.2,
                                            signal = pool_fixture$response))
check(nrow(grid_fixture) == nrow(unique(pool_fixture[c("site", "response")])) &&
        identical(grid_fixture$direction[grid_fixture$site == "B5"], "other way") &&
        identical(grid_fixture$direction[grid_fixture$site == "A7"], "flat") &&
        identical(grid_fixture$direction[grid_fixture$site == "A1"], "as stated") &&
        identical(grid_fixture$direction[grid_fixture$site == "E1"], "") &&
        identical(grid_fixture$state[grid_fixture$site == "N1"], "not_ready") &&
        isTRUE(grid_fixture$has_second[grid_fixture$site == "B1"]),
      "grid cells read a main driver's direction from its vote and never from the size of r")

leave_links <- fixture_links(sprintf("S%d", 1:6), 1L, response = "mammal_cpue", driver = "precip_monsoon",
                             expected = "+", lag = 1L, domain = sprintf("D0%d", 1:6))
leave_pairs <- do.call(rbind, lapply(leave_links$site, function(s) {
  short <- s %in% c("S5", "S6")
  years <- if (short) 2016:2021 else 2014:2021
  y <- seq_along(years) + if (identical(s, "S4")) c(rep(0, length(years) - 2L), -20, -20) else 0
  data.frame(site = s, response = "mammal_cpue", role = "lead", driver = "precip_monsoon", lag = 1L,
             year = years - 1L, response_year = years, x = seq_along(years), y = y, stringsAsFactors = FALSE)
}))
leave_whole <- cascade_leave_out_counts(leave_links, leave_pairs, "mammal_cpue|water|+|1", integer())
leave_2020 <- cascade_leave_out_counts(leave_links, leave_pairs, "mammal_cpue|water|+|1", 2020L)
leave_both <- cascade_leave_out_counts(leave_links, leave_pairs, "mammal_cpue|water|+|1", c(2020L, 2021L))
check(leave_whole$sites == 6L && leave_whole$under_six == 0L && leave_whole$voting == 6L &&
        leave_whole$went == 5L && identical(leave_whole$against_sites, "S4") &&
        leave_2020$under_six == 2L && leave_2020$voting == 4L && leave_2020$went == 3L &&
        leave_both$under_six == 2L && leave_both$voting == 4L && leave_both$went == 4L &&
        identical(leave_both$against_sites, ""),
      "leave-years-out counts drop a site left with under six pairs and re-read each remaining site's sign")

spatial_fixture <- data.frame(
  domain = c("D01", "D01", "D02", "D02", "D03"),
  sign_match = c(TRUE, FALSE, TRUE, TRUE, FALSE))
spatial_fixture_count <- domain_majority_counts(spatial_fixture)
check(identical(spatial_fixture_count,
                list(domains = 2L, k_domain = 1L, domain_ties = 1L)),
      "NEON-domain sensitivity gives one majority vote and makes ties abstain")

phen_qc_fixture <- data.frame(
  year = c(2020L, 2021L), greenup_doy = c(150, 152),
  greenup_n_onsets = c(11L, 11L), greenup_n_left_censored = c(3L, 3L),
  greenup_n_taxon_excluded = c(2L, 2L), greenup_n_individuals = c(6L, 6L),
  greenup_n_species = c(2L, 2L),
  greenup_onset_interval_median_days = c(6, 16),
  greenup_onset_interval_p90_days = c(12, 18),
  greenup_onset_interval_max_days = c(45, 20))
phen_qc <- cascade_qc(phen_qc_fixture, data.frame(), site = "QC")
phen_qc_keys <- vapply(phen_qc$flags, `[[`, character(1), "key")
check(all(c("greenup_censor_burden", "greenup_composition_exclusions",
            "greenup_wide_typical_intervals", "greenup_wide_intervals") %in% phen_qc_keys) &&
        all(c("greenup_censor_burden", "greenup_composition_exclusions",
              "greenup_wide_typical_intervals", "greenup_wide_intervals") %in% names(phen_qc$sets)),
      "phenology QC exposes censor, composition-exclusion, typical-width, and extreme-width audits")
phen_jump <- phen_qc$sets$greenup_interval_width_jump
check("greenup_interval_width_jump" %in% phen_qc_keys && nrow(phen_jump) == 1L &&
        phen_jump$year == 2021L && phen_jump$change_days == 10 &&
        !"greenup_interval_width_jump" %in% vapply(cascade_qc(transform(phen_qc_fixture,
          year = c(2019L, 2021L)), data.frame(), site = "QC")$flags, `[[`, character(1), "key"),
      "phenology QC flags a 3-day-or-more median interval-width step between consecutive years only")
# Stated links that cannot be read yet are listed as information, never as a fault.
qc_links <- data.frame(
  response = c("mammal_cpue", "plant_richness_m2", "greenup_doy", "mosq_activity"),
  signal = c("mammal_cpue", "plant_richness", "greenup_doy", "mosq_activity"),
  role = c("lead", "lead", "second", "lead"),
  label = c("July to September rain", "October to March rain", "Snow-free date (modelled)",
            "July to September rain"),
  lag = c(1L, 0L, 0L, 0L), n = c(4L, 9L, 3L, 9L), confidence = c("moderate", "moderate", "low", "moderate"),
  tier = c("too_few", "not_ready", "too_few", "no_clear_link"),
  years = c("2017,2018,2019,2020", "", "2019,2020,2021", "2015,2016,2017,2018,2019,2020,2021,2022,2023"),
  stringsAsFactors = FALSE)
link_qc <- cascade_qc(data.frame(year = 2015:2020, temp = 10), qc_links, site = "QC")
link_qc_by_key <- stats::setNames(link_qc$flags, vapply(link_qc$flags, `[[`, character(1), "key"))
check(identical(names(link_qc_by_key), c("lead_too_few", "lead_not_ready")) &&
        identical(link_qc_by_key$lead_too_few$level, "info") && link_qc_by_key$lead_too_few$n == 1L &&
        identical(link_qc$sets$lead_too_few$response, "mammal_cpue") &&
        identical(names(link_qc$sets$lead_too_few), c("response", "label", "lag", "n", "confidence")) &&
        grepl("Six are needed", link_qc_by_key$lead_too_few$detail, fixed = TRUE) &&
        identical(link_qc_by_key$lead_not_ready$level, "info") && link_qc_by_key$lead_not_ready$n == 1L &&
        identical(link_qc$sets$lead_not_ready$response, "plant_richness_m2"),
      "link QC lists main drivers under six year-pairs and main drivers whose number is not ready, as information")
# A synthetic outlier year is flagged with its total, its effort and whether a
# link with six or more year-pairs uses that year.
out_fixture <- data.frame(site = "QC", year = 2015:2021,
                          temp = c(10, 11, 10.5, 9.8, 10.2, 10.9, NA),
                          mammal_cpue = c(5, 5.5, 6, 5.2, 5.8, 60, 5.4),
                          mammal_cpue_effort = 1000)
out_links <- data.frame(response = "mammal_cpue", signal = "mammal_cpue", role = "lead",
                        label = "July to September rain", lag = 1L, n = 6L, confidence = "moderate",
                        tier = "no_clear_link", years = "2015,2016,2017,2018,2019,2020",
                        stringsAsFactors = FALSE)
out_qc <- cascade_qc(out_fixture, out_links, site = "QC")
out_set <- out_qc$sets$unusual_year
out_by_key <- stats::setNames(out_qc$flags, vapply(out_qc$flags, `[[`, character(1), "key"))
check(identical(out_by_key$unusual_year$level, "warn") && nrow(out_set) == 1L && out_set$year == 2020L &&
        out_set$index == "mammal_cpue" && is.na(out_set$total) && out_set$effort == 1000 &&
        isTRUE(out_set$enters_link) && out_set$robust_z > 3.5 &&
        !isTRUE(cascade_qc(out_fixture, transform(out_links, tier = "too_few", n = 5L),
                           site = "QC")$sets$unusual_year$enters_link) &&
        is.null(cascade_qc(transform(out_fixture, mammal_cpue = c(5, 5.5, 6, 5.2, 5.8, 6.1, 5.4)),
                           out_links, site = "QC")$sets$unusual_year),
      "unusual-year QC flags a within-site robust outlier with its total, effort and link use")
# Weather is Daymet, so there is no weather-gap flag. The one weather flag is a
# year with a living record after the last Daymet year, which cannot enter a link.
check(identical(out_by_key$weather_after_record$level, "info") && out_by_key$weather_after_record$n == 1L &&
        identical(out_qc$sets$weather_after_record$year, 2021L) &&
        !any(c("climate_na", "climate_not_sampled", "apparent_ci0") %in% names(out_by_key)),
      "weather QC lists only years after the Daymet record ends; the tower-gap and apparent-link flags are gone")
clean_qc <- cascade_qc(data.frame(year = 2015:2020, temp = 10, mammal_cpue = c(5, 5.5, 6, 5.2, 5.8, 6.1)),
                       out_links, site = "QC")
check(length(clean_qc$flags) == 1L && identical(clean_qc$flags[[1]]$key, "clean") &&
        identical(clean_qc$flags[[1]]$level, "clean") && !length(clean_qc$sets),
      "a site with nothing to check gets the clean line")
# Base rates in the family this ships with: how many of the sites each flag fires
# at. No flag is "high", every flag's rows are exposed, and the report has one
# row per flag.
family_qc <- lapply(annual_sites, function(s)
  cascade_qc(annual[annual$site == s, , drop = FALSE], suite[suite$site == s, , drop = FALSE], signals, s))
family_flags <- do.call(rbind, lapply(seq_along(family_qc), function(i)
  data.frame(site = annual_sites[i],
             key = vapply(family_qc[[i]]$flags, `[[`, character(1), "key"),
             level = vapply(family_qc[[i]]$flags, `[[`, character(1), "level"),
             n = vapply(family_qc[[i]]$flags, function(f) as.integer(f$n), integer(1)),
             stringsAsFactors = FALSE)))
flag_sites <- table(family_flags$key)
too_few_sites <- sort(unique(suite$site[suite$role == "lead" & suite$tier == "too_few"]))
not_ready_sites <- sort(unique(suite$site[suite$role == "lead" & suite$tier == "not_ready"]))
family_report <- cascade_qc_report(annual[annual$site == "SRER", , drop = FALSE],
                                   suite[suite$site == "SRER", , drop = FALSE], signals, "SRER")
check(!any(family_flags$level == "high") &&
        all(family_flags$level %in% c("warn", "info", "clean")) &&
        !any(c("climate_na", "climate_not_sampled", "apparent_ci0") %in% family_flags$key) &&
        identical(sort(family_flags$site[family_flags$key == "lead_too_few"]), too_few_sites) &&
        identical(sort(family_flags$site[family_flags$key == "lead_not_ready"]), not_ready_sites) &&
        all(vapply(seq_along(family_qc), function(i) all(vapply(family_qc[[i]]$flags, function(f)
          f$n == 0L || (f$key %in% names(family_qc[[i]]$sets) && nrow(family_qc[[i]]$sets[[f$key]]) == f$n),
          logical(1))), logical(1))) &&
        is.data.frame(family_report) &&
        identical(names(family_report), c("site", "level", "flag", "n_rows", "detail")),
      "QC across the family: no flag is high, every flag exposes its rows, link flags match the link table",
      paste(sprintf("%s %d/%d", names(flag_sites), as.integer(flag_sites), length(annual_sites)), collapse = "; "))

# When sibling sources are available, recompute corrected aggregations from their
# committed schemas rather than merely checking arithmetic within the derived file.
source_root <- Sys.getenv("CASCADE_ROOT", unset = "")
generation_capability_present <- any(nzchar(Sys.getenv(
  c("CASCADE_GENERATION_ROOT", "CASCADE_GENERATION_TOKEN"), unset = "")))
if (generation_capability_present &&
    (!nzchar(source_root) || !dir.exists(source_root)))
  fail("source-level product recomputations",
       "CASCADE_ROOT is mandatory during capability-authorized release generation")
if (nzchar(source_root) && !dir.exists(source_root))
  fail("source-level product recomputations",
       sprintf("CASCADE_ROOT does not exist: %s", source_root))
if (nzchar(source_root)) {
  # The reviewed Driver site scope (owner disposition 2026-09-24, HOLD at 46)
  # excludes upstream sites such as PUUM, which Mosquito and Breeding Birds now
  # publish. Every product expectation is restricted to the site universe the
  # build assembled, as the vegetation section below already does, so a
  # sibling adding an out-of-scope site cannot fail calendar parity; the
  # excluded upstream sites are printed so the exclusion stays visible.
  build_window <- function(x) {
    outside <- sort(unique(as.character(x$site[!x$site %in% annual_sites])))
    if (length(outside))
      cat(sprintf("[INFO] source rows outside the assembled site scope ignored: %s\n",
                  paste(outside, collapse = ", ")))
    x[x$site %in% annual_sites & is.finite(x$year) &
        x$year >= cascade$meta$min_year &
        x$year <= cascade$meta$last_complete_year, , drop = FALSE]
  }
  product_key <- function(x) paste(x$site, x$year, sep = "|")
  check_calendar <- function(derived, expected, label) {
    dk <- product_key(derived); ek <- product_key(expected)
    check(!anyDuplicated(dk) && !anyDuplicated(ek) && setequal(dk, ek), label,
          sprintf("%d site-years", length(ek)))
  }

  # Recompute the opportunistic fruiting peak and its two support counts from the
  # inert monthly Small Mammal overlays. Weather no longer comes from these
  # overlays: it is Daymet, recomputed from the climate bundle's months above.
  env_dir <- file.path(source_root, "App-NEON-Small-Mammal-Tracker",
                       "data", "env")
  env_files <- list.files(env_dir, pattern = "\\.rds$", full.names = TRUE)
  fruit_expected <- dplyr::bind_rows(lapply(env_files, function(path) {
    site <- sub("\\.rds$", "", basename(path))
    if (!site %in% annual_sites) return(NULL)
    oracle_fruiting_bundle(readRDS(path), site = site,
                           min_year = cascade$meta$min_year,
                           max_year = cascade$meta$last_complete_year)
  }))
  fruit_expected <- build_window(fruit_expected)
  fruit_fields <- c("fruiting_pct", "fruiting_n_eligible_months",
                    "fruiting_peak_n_individuals")
  fruit_derived <- annual[is.finite(annual$fruiting_n_eligible_months),
                          c("site", "year", fruit_fields), drop = FALSE]
  check(nrow(fruit_expected) > 0L && any(is.finite(fruit_expected$fruiting_pct)) &&
          any(fruit_expected$fruiting_n_eligible_months == 0L),
        "raw fruiting oracle has non-vacuous coverage, with and without an eligible month",
        sprintf("%d source site-years", nrow(fruit_expected)))
  check_calendar(fruit_derived, fruit_expected,
                 "raw fruiting/derived support-calendar parity")
  observed_fruit <- merge(fruit_derived, fruit_expected, by = c("site", "year"),
                          all = FALSE, suffixes = c(".derived", ".expected"))
  fruit_exact <- vapply(fruit_fields, function(key) {
    same_num(observed_fruit[[paste0(key, ".derived")]],
             observed_fruit[[paste0(key, ".expected")]], tolerance = 1e-15)
  }, logical(1))
  check(nrow(observed_fruit) == nrow(fruit_expected) && all(fruit_exact),
        "the fruiting peak and its support counts match the raw overlays",
        paste(fruit_fields[!fruit_exact], collapse = ", "))

  # The eight feeds, read straight from the source snapshot with readRDS and compared
  # with what the bundle holds. Nothing here calls the producer's reader or its
  # registry: the mapping from a feed signal to an Atlas column is registry_oracle,
  # written out by hand above. The six terrestrial feeds are annual_long; the two
  # aquatic feeds are aquatic_long, at the aquatic sites, every year they hold.
  feed_repo <- c(mammal = "App-NEON-Small-Mammal-Tracker", plant = "NEON-Plant-Diversity",
                 bird = "NEON-Breeding-Birds", mosq = "NEON-Mosquito-Pulse",
                 beetle = "NEON-Ground-Beetle-Tracker",
                 veg = "NEON-Veg-Structure", water = "NEON-WaterChemistry-Analyte-Viewer-App",
                 inv = "NEON-My-Little-Inverts")
  feed_path <- function(p) file.path(source_root, feed_repo[[p]], "data", "annual_signals.rds")
  check(all(file.exists(vapply(names(feed_repo), feed_path, character(1)))),
        "every feed file is in the source snapshot", paste(names(feed_repo), collapse = ", "))
  feed_raw <- stats::setNames(lapply(names(feed_repo), function(p) readRDS(feed_path(p))), names(feed_repo))
  check(all(vapply(names(feed_raw), function(p)
          !length(cascade_feed_problems(cascade_feed_mark_utf8(feed_raw[[p]]), p)), logical(1))),
        "each product's committed feed passes the contract validator")
  feed_rows <- function(products) do.call(rbind, lapply(products, function(p) {
    x <- feed_raw[[p]]
    reg <- registry_oracle[registry_oracle$product == p, , drop = FALSE]
    x <- x[x$signal %in% reg$feed_signal, , drop = FALSE]
    data.frame(site = x$site, year = x$year, product = p,
               key = reg$key[match(x$signal, reg$feed_signal)], value = x$value, unit = x$unit,
               effort = x$effort, effort_unit = x$effort_unit, thin = x$thin, note = x$note,
               stringsAsFactors = FALSE)
  }))
  feed_expected <- build_window(feed_rows(land_feed_products))
  feed_k <- function(x) paste(x$site, x$year, x$key, sep = "|")
  long_parity <- function(expected, long) {
    hit <- match(feed_k(expected), feed_k(long))
    got <- long[hit, , drop = FALSE]
    nrow(expected) > 0L && !anyDuplicated(feed_k(expected)) && !anyNA(hit) &&
      nrow(expected) == nrow(long) &&
      identical(got$product, expected$product) &&
      same_num(got$value, expected$value, tolerance = 0) &&
      same_num(got$effort, expected$effort, tolerance = 0) &&
      identical(got$thin, expected$thin) &&
      utf8_same(got$unit, expected$unit) &&
      utf8_same(got$effort_unit, expected$effort_unit) &&
      utf8_same(got$note, expected$note)
  }
  check(long_parity(feed_expected, cascade$annual_long),
        "annual_long is the six terrestrial feeds' rows for the sites and years in scope, value for value",
        sprintf("%d rows, %d thin", nrow(feed_expected), sum(feed_expected$thin)))
  aq_expected <- feed_rows(CASCADE_AQUATIC_PRODUCTS)
  aq_expected <- aq_expected[aq_expected$site %in% aq_set$site, , drop = FALSE]
  check(long_parity(aq_expected, cascade$aquatic_long),
        "aquatic_long is the two aquatic feeds' rows at the aquatic sites, every year they hold, value for value",
        sprintf("%d rows, %d thin", nrow(aq_expected), sum(aq_expected$thin)))
  sm_expected <- rbind(
    data.frame(product = "plant", site = names(attr(feed_raw$plant, "survey_month")),
               survey_month = as.integer(attr(feed_raw$plant, "survey_month")), stringsAsFactors = FALSE),
    data.frame(product = "inv", site = names(attr(feed_raw$inv, "survey_month")),
               survey_month = as.integer(attr(feed_raw$inv, "survey_month")), stringsAsFactors = FALSE))
  sm_expected <- sm_expected[(sm_expected$product == "plant" & sm_expected$site %in% annual_sites) |
                               (sm_expected$product == "inv" & sm_expected$site %in% aq_set$site), , drop = FALSE]
  sm_hit <- match(paste(sm_expected$product, sm_expected$site), paste(sm_tab$product, sm_tab$site))
  check(!anyNA(sm_hit) && nrow(sm_expected) == nrow(sm_tab) &&
          identical(sm_tab$survey_month[sm_hit], sm_expected$survey_month),
        "the survey months the bundle keeps are the plant and invertebrate feeds' own")
  feed_wide_ok <- vapply(feed_wide_keys, function(k) {
    o <- feed_expected[feed_expected$key == k, , drop = FALSE]
    want <- ifelse(!o$thin & is.finite(o$value), o$value, NA_real_)
    row <- match(paste(o$site, o$year), paste(annual$site, annual$year))
    !anyNA(row) && same_num(annual[[k]][row], want, tolerance = 0) &&
      same_num(annual[[paste0(k, "_effort")]][row], ifelse(is.finite(want), o$effort, NA_real_), tolerance = 0) &&
      sum(is.finite(annual[[k]])) == sum(is.finite(want))
  }, logical(1))
  check(all(feed_wide_ok),
        "the analysis table's feed columns are the feeds' numbers with thin years left out, each with the feed's effort",
        paste(names(feed_wide_ok)[!feed_wide_ok], collapse = ", "))
  feed_md5 <- vapply(names(feed_repo), function(p) unname(tools::md5sum(feed_path(p))), character(1))
  feed_recorded <- cascade$meta$source_inputs[match(paste(names(feed_repo), "data/annual_signals.rds"),
                                                    paste(cascade$meta$source_inputs$product,
                                                          cascade$meta$source_inputs$relative_path)), ]
  feed_meta <- cascade$meta$feeds[match(names(feed_repo), cascade$meta$feeds$product), ]
  check(identical(unname(feed_md5), as.character(feed_recorded$md5)) &&
          all(vapply(names(feed_raw), function(p) {
            m <- feed_meta[feed_meta$product == p, ]
            identical(as.character(attr(feed_raw[[p]], "release")), m$release) &&
              identical(as.character(attr(feed_raw[[p]], "data_through")), m$data_through) &&
              identical(as.character(attr(feed_raw[[p]], "thin_rule")), m$thin_rule) &&
              identical(as.character(attr(feed_raw[[p]], "product")), m$dpid)
          }, logical(1))),
        "the recorded fingerprints, release, data-through date and thin rule are the feed files' own")
  # The release the pages print. For each product whose release comes from its feed,
  # source_products holds the feed's release tag (the text before any comma), the date
  # after "PROVISIONAL from" when the feed states one, and the feed's data-through
  # date. Split here with base string functions, not with the producer's parser.
  sp_rel <- cascade$meta$source_products
  rel_parity <- vapply(c("mammal", "plant", "bird", "mosq", "beetle", "water", "inv"), function(p) {
    raw <- as.character(attr(feed_raw[[p]], "release"))
    want_prov <- if (grepl("PROVISIONAL from ", raw, fixed = TRUE))
      sub("^.*PROVISIONAL from ", "", raw) else NA_character_
    r <- sp_rel[sp_rel$product == p, , drop = FALSE]
    nrow(r) == 1L && identical(as.character(r$release), sub(",.*$", "", raw)) &&
      identical(as.character(r$provisional_from), want_prov) &&
      identical(as.character(r$data_through), as.character(attr(feed_raw[[p]], "data_through")))
  }, logical(1))
  check(all(rel_parity),
        "each feed product's release, provisional date and data-through date are its feed's own, split in two",
        paste(names(rel_parity)[!rel_parity], collapse = ", "))

  phe_dir <- file.path(source_root, "NEON-Plant-Phenology", "data", "sites")
  phe_files <- list.files(phe_dir, pattern = "\\.rds$", full.names = TRUE)

  # Independent graph traversal for the connected species-year panel. This is
  # intentionally separate from the builder's fixed-point implementation.
  test_largest_incidence_component <- function(x) {
    if (is.null(x) || !nrow(x)) return(x)
    unseen <- sort(unique(as.character(x$scientificName)), method = "radix")
    components <- list()
    while (length(unseen)) {
      queue <- unseen[1]; members <- character()
      while (length(queue)) {
        current <- queue[1]; queue <- queue[-1]
        if (current %in% members) next
        members <- c(members, current)
        connected_years <- unique(x$year[x$scientificName == current])
        neighbours <- sort(unique(as.character(
          x$scientificName[x$year %in% connected_years])), method = "radix")
        queue <- unique(c(queue, setdiff(neighbours, members)))
      }
      members <- sort(members, method = "radix")
      rows <- x[x$scientificName %in% members, , drop = FALSE]
      components[[length(components) + 1L]] <- list(
        rows = rows, n_species = length(members), n_records = nrow(rows),
        first_species = members[1])
      unseen <- setdiff(unseen, members)
    }
    rank <- data.frame(
      component = seq_along(components),
      n_species = vapply(components, function(z) z$n_species, integer(1)),
      n_records = vapply(components, function(z) z$n_records, integer(1)),
      first_species = vapply(components, function(z) z$first_species, character(1)),
      stringsAsFactors = FALSE)
    winner <- rank$component[order(-rank$n_species, -rank$n_records,
                                   rank$first_species, method = "radix")][1]
    components[[winner]]$rows
  }

  # Reconstruct both green-up estimators and every support bucket directly from
  # one raw phenology bundle. Onset reconstruction uses the reviewed local
  # adapter shared with the builder; selection, connectivity, and aggregation
  # are independently recomputed here as an artifact oracle.
  test_greenup_bundle <- function(b, site, min_year = cascade$meta$min_year,
                                  max_year = cascade$meta$last_complete_year) {
    o <- cascade_onset(b$obs, GREENUP)
    if (is.null(o) || !nrow(o)) return(NULL)
    o <- o[is.finite(o$year) & is.finite(o$onset_doy) &
             o$year >= min_year & o$year <= max_year, , drop = FALSE]
    if (!nrow(o)) return(NULL)

    individual_year <- o %>%
      group_by(.data$individualID, .data$year) %>%
      summarise(
        .min_onset_doy = min(.data$onset_doy),
        left_censored = {
          tied <- .data$onset_doy == min(.data$onset_doy)
          any(.data$left_censored[tied] %in% TRUE)
        },
        scientificName = {
          tied <- .data$onset_doy == min(.data$onset_doy)
          sort(unique(as.character(.data$scientificName[tied])),
               method = "radix")[1]
        },
        onset_interval_days = {
          tied <- .data$onset_doy == min(.data$onset_doy)
          widths <- 2 * (.data$first_yes[tied] - .data$onset_doy[tied])
          widths <- widths[is.finite(widths)]
          if (length(widths)) max(widths) else NA_real_
        },
        .groups = "drop") %>%
      rename(onset_doy = .min_onset_doy)
    taxon_map <- b$obs %>%
      group_by(.data$individualID, .data$scientificName) %>%
      summarise(is_species = any(.data$is_species %in% TRUE), .groups = "drop")
    individual_year <- individual_year %>%
      left_join(taxon_map, by = c("individualID", "scientificName"),
                relationship = "many-to-one")

    audit <- individual_year %>%
      group_by(.data$year) %>%
      summarise(greenup_n_onsets = dplyr::n(),
                greenup_n_left_censored = sum(.data$left_censored %in% TRUE),
                .groups = "drop")
    uncensored_species <- individual_year %>%
      filter(!(.data$left_censored %in% TRUE), .data$is_species %in% TRUE,
             !is.na(.data$scientificName), nzchar(.data$scientificName))
    species_year <- uncensored_species %>%
      group_by(.data$scientificName, .data$year) %>%
      summarise(species_onset = stats::median(.data$onset_doy),
                n_individuals = dplyr::n_distinct(.data$individualID),
                .groups = "drop") %>%
      filter(.data$n_individuals >= 3L)
    recurrent <- species_year %>%
      count(.data$scientificName, name = "n_eligible_years") %>%
      filter(.data$n_eligible_years >= 3L)
    eligible <- species_year %>%
      semi_join(recurrent, by = "scientificName")
    eligible <- test_largest_incidence_component(eligible)
    contributors <- uncensored_species %>%
      semi_join(eligible, by = c("scientificName", "year"))
    if (nrow(contributors) &&
        any(!is.finite(contributors$onset_interval_days) |
              contributors$onset_interval_days < 0))
      stop(sprintf("%s source-oracle contributors have invalid onset intervals", site),
           call. = FALSE)
    support <- if (!nrow(contributors)) {
      tibble::tibble(
        year = integer(), greenup_n_individuals = integer(),
        greenup_n_species = integer(),
        greenup_onset_interval_median_days = numeric(),
        greenup_onset_interval_p90_days = numeric(),
        greenup_onset_interval_max_days = numeric())
    } else {
      contributors %>%
        group_by(.data$year) %>%
        summarise(greenup_n_individuals = dplyr::n_distinct(.data$individualID),
                  greenup_n_species = dplyr::n_distinct(.data$scientificName),
                  greenup_onset_interval_median_days = stats::median(
                    .data$onset_interval_days),
                  greenup_onset_interval_p90_days = as.numeric(stats::quantile(
                    .data$onset_interval_days, 0.9, names = FALSE, type = 7)),
                  greenup_onset_interval_max_days = max(.data$onset_interval_days),
                  .groups = "drop")
    }

    indexed <- tibble::tibble(year = integer(), primary = numeric())
    additive <- tibble::tibble(year = integer(), additive = numeric())
    reference <- NA_real_
    if (nrow(eligible)) {
      centered <- eligible %>%
        group_by(.data$scientificName) %>%
        mutate(species_reference = stats::median(.data$species_onset)) %>%
        ungroup()
      reference <- centered %>%
        distinct(.data$scientificName, .data$species_reference) %>%
        summarise(value = stats::median(.data$species_reference)) %>%
        pull("value")
      indexed <- centered %>%
        group_by(.data$year) %>%
        summarise(primary = reference + stats::median(
          .data$species_onset - .data$species_reference), .groups = "drop")

      species <- sort(unique(as.character(eligible$scientificName)), method = "radix")
      years <- sort(unique(eligible$year))
      if (length(species) >= 2L) {
        model_data <- eligible
        model_data$scientificName <- factor(as.character(model_data$scientificName),
                                            levels = species)
        fit <- stats::lm(species_onset ~ scientificName + factor(year),
                         data = model_data)
        check(fit$rank == length(species) + length(years) - 1L,
              sprintf("synthetic/source %s phenology additive design is full rank", site))
        grid <- expand.grid(scientificName = species, year = years,
                            KEEP.OUT.ATTRS = FALSE, stringsAsFactors = FALSE)
        grid$prediction <- as.numeric(stats::predict(fit, newdata = grid))
        additive <- grid %>%
          group_by(.data$year) %>%
          summarise(additive = stats::median(.data$prediction), .groups = "drop")
      }
    }

    out <- audit %>%
      left_join(support, by = "year", relationship = "one-to-one") %>%
      left_join(indexed, by = "year", relationship = "one-to-one") %>%
      left_join(additive, by = "year", relationship = "one-to-one") %>%
      mutate(
        greenup_n_individuals = dplyr::coalesce(.data$greenup_n_individuals, 0L),
        greenup_n_species = dplyr::coalesce(.data$greenup_n_species, 0L),
        greenup_n_taxon_excluded = .data$greenup_n_onsets -
          .data$greenup_n_left_censored - .data$greenup_n_individuals,
        greenup_reference_doy = reference,
        greenup_doy = ifelse(.data$greenup_n_individuals >= 6L &
                               .data$greenup_n_species >= 2L & is.finite(.data$primary),
                             .data$primary, NA_real_),
        greenup_doy_additive = ifelse(.data$greenup_n_individuals >= 6L &
                                        .data$greenup_n_species >= 2L &
                                        is.finite(.data$additive),
                                      .data$additive, NA_real_),
        site = site, .before = 1) %>%
      select("site", "year", "greenup_doy", "greenup_doy_additive",
             "greenup_n_onsets", "greenup_n_left_censored",
             "greenup_n_taxon_excluded", "greenup_n_individuals",
             "greenup_n_species", "greenup_reference_doy",
             "greenup_onset_interval_median_days",
             "greenup_onset_interval_p90_days",
             "greenup_onset_interval_max_days")
    stopifnot(identical(is.finite(out$greenup_doy),
                        is.finite(out$greenup_doy_additive)))
    out
  }

  phe_expected <- dplyr::bind_rows(lapply(phe_files, function(path)
    test_greenup_bundle(readRDS(path), sub("\\.rds$", "", basename(path)))))
  phe_expected <- build_window(phe_expected)
  phe_cols <- c("greenup_doy", "greenup_doy_additive", "greenup_n_onsets",
                "greenup_n_left_censored", "greenup_n_taxon_excluded",
                "greenup_n_individuals", "greenup_n_species",
                "greenup_reference_doy", "greenup_onset_interval_median_days",
                "greenup_onset_interval_p90_days",
                "greenup_onset_interval_max_days")
  phe_derived <- annual[is.finite(annual$greenup_n_onsets),
                        c("site", "year", phe_cols), drop = FALSE]
  check_calendar(phe_derived, phe_expected,
                 "phenology source/derived support-calendar parity")
  names(phe_expected)[match(phe_cols, names(phe_expected))] <- paste0(phe_cols, "_expected")
  observed <- merge(phe_derived, phe_expected, by = c("site", "year"), all = FALSE)
  phe_strict_cols <- setdiff(phe_cols, "greenup_doy_additive")
  phe_strict <- vapply(phe_strict_cols, function(key)
    same_num(observed[[key]], observed[[paste0(key, "_expected")]],
             tolerance = 1e-15), logical(1))
  additive_expected <- observed$greenup_doy_additive_expected
  additive_pair <- is.finite(observed$greenup_doy_additive) &
    is.finite(additive_expected)
  additive_max_delta <- if (any(additive_pair))
    max(abs(observed$greenup_doy_additive[additive_pair] -
            additive_expected[additive_pair])) else 0
  additive_match <- same_num(observed$greenup_doy_additive,
                             additive_expected, tolerance = 1e-12)
  check(nrow(observed) > 0 && all(phe_strict) && additive_match,
        "green-up primary/additive estimators and audit fields match raw-source recomputation",
        sprintf(paste0("%d source site-years; %d strict fields at 1e-15; ",
                       "additive max |delta| %.3e <= 1e-12"),
                nrow(observed), length(phe_strict_cols), additive_max_delta))

  # Synthetic raw observations expose failure modes that can be rare in a
  # particular source snapshot: tied censoring, abundance-composition shifts,
  # and disconnected species-year panels.
  synthetic_cells_to_obs <- function(cells) {
    dplyr::bind_rows(lapply(seq_len(nrow(cells)), function(i) {
      ids <- paste0(gsub("[^A-Za-z0-9]", "_", cells$scientificName[i]), "_",
                    seq_len(cells$n[i]))
      dplyr::bind_rows(lapply(ids, function(id) data.frame(
        individualID = id, scientificName = cells$scientificName[i],
        growthForm = "Deciduous broadleaf", phenophaseName = "Breaking leaf buds",
        year = cells$year[i], dayOfYear = c(cells$onset[i] - 2, cells$onset[i] + 2),
        status = c("no", "yes"), is_species = TRUE, stringsAsFactors = FALSE)))
    }))
  }
  fixture_years <- seq.int(cascade$meta$last_complete_year - 5L,
                           cascade$meta$last_complete_year)
  check(min(fixture_years) >= cascade$meta$min_year,
        "phenology synthetic fixture lies within the recorded build window")

  censor_obs <- data.frame(
    individualID = "censored_1", scientificName = "Alpha species",
    growthForm = "Deciduous broadleaf",
    # The alphabetically first phase is later (DOY 120). Two subsequent phases
    # tie at DOY 100; the last is left-censored and must censor the whole year.
    phenophaseName = rep(c("Breaking leaf buds", "Emerging needles",
                           "Initial growth"), each = 2),
    year = fixture_years[1],
    dayOfYear = c(110, 130, 90, 110, 100, 120),
    status = c("no", "yes", "no", "yes", "yes", "no"),
    is_species = TRUE, stringsAsFactors = FALSE)
  censor_warnings <- character()
  censor_result <- withCallingHandlers(
    test_greenup_bundle(list(obs = censor_obs), "CENSOR"),
    warning = function(w) {
      censor_warnings <<- c(censor_warnings, conditionMessage(w))
      invokeRestart("muffleWarning")
    })
  check(!length(censor_warnings) && nrow(censor_result) == 1L &&
          censor_result$greenup_n_onsets == 1L &&
          censor_result$greenup_n_left_censored == 1L &&
          censor_result$greenup_n_taxon_excluded == 0L &&
          censor_result$greenup_n_individuals == 0L &&
          is.na(censor_result$greenup_doy) &&
          all(is.na(censor_result[greenup_width_cols])),
        paste("tied earliest phases propagate left censoring and zero final",
              "contributors emit three NA interval summaries without warnings"))

  composition_cells <- expand.grid(
    scientificName = c("Alpha species", "Beta species"),
    year = fixture_years[1:3], stringsAsFactors = FALSE)
  composition_cells$onset <- c(100, 200, 110, 210, 90, 190)
  composition_cells$n <- c(3L, 9L, 9L, 3L, 3L, 9L)
  composition_obs <- synthetic_cells_to_obs(composition_cells)
  tie_rows <- composition_obs$individualID == "Alpha_species_1" &
    composition_obs$year == fixture_years[1]
  composition_obs$dayOfYear[tie_rows & composition_obs$status == "no"] <- 95
  composition_obs$dayOfYear[tie_rows & composition_obs$status == "yes"] <- 105
  tied_phase <- composition_obs[tie_rows, , drop = FALSE]
  tied_phase$phenophaseName <- "Initial growth"
  # The later tied phase is wider; selecting only the first tied row returns 10
  # instead of the required conservative 20-day interval audit.
  tied_phase$dayOfYear[tied_phase$status == "no"] <- 90
  tied_phase$dayOfYear[tied_phase$status == "yes"] <- 110
  composition_obs <- rbind(composition_obs, tied_phase)
  composition_result <- test_greenup_bundle(
    list(obs = composition_obs), "COMPOSITION") %>%
    arrange(.data$year)
  check(same_num(composition_result$greenup_doy, c(150, 160, 140), tolerance = 1e-12) &&
          same_num(composition_result$greenup_doy_additive, c(150, 160, 140),
                   tolerance = 1e-12) &&
          identical(as.integer(composition_result$greenup_n_individuals),
                    c(12L, 12L, 12L)) &&
          same_num(composition_result$greenup_onset_interval_median_days,
                   c(4, 4, 4), tolerance = 1e-15) &&
          same_num(composition_result$greenup_onset_interval_p90_days,
                   c(4, 4, 4), tolerance = 1e-15) &&
          same_num(composition_result$greenup_onset_interval_max_days,
                   c(20, 4, 4), tolerance = 1e-15),
        "green-up estimators resist abundance shifts and tied phases retain the widest interval")

  connectivity_cells <- rbind(
    expand.grid(scientificName = c("Alpha species", "Beta species"),
                year = fixture_years[1:3], stringsAsFactors = FALSE),
    expand.grid(scientificName = c("Gamma species", "Delta species"),
                year = fixture_years[4:6], stringsAsFactors = FALSE))
  connectivity_cells$onset <- rep(c(100, 200), 6L)
  connectivity_cells$n <- 3L
  connectivity_result <- test_greenup_bundle(
    list(obs = synthetic_cells_to_obs(connectivity_cells)), "CONNECTIVITY") %>%
    arrange(.data$year)
  check(identical(which(is.finite(connectivity_result$greenup_doy)), 1:3) &&
          all(connectivity_result$greenup_n_individuals[1:3] == 6L) &&
          all(connectivity_result$greenup_n_individuals[4:6] == 0L) &&
          all(connectivity_result$greenup_n_taxon_excluded[4:6] == 6L) &&
          all(connectivity_result$greenup_onset_interval_max_days[1:3] == 4) &&
          all(is.na(connectivity_result$greenup_onset_interval_max_days[4:6])),
        "lexical tie-break selects one coherent connected species-year panel")

  veg_dir <- file.path(source_root, "NEON-Veg-Structure", "data", "sites")
  veg_files <- list.files(veg_dir, pattern = "\\.rds$", full.names = TRUE)
  veg_expected <- dplyr::bind_rows(lapply(veg_files, function(path) {
    site <- sub("\\.rds$", "", basename(path))
    if (!site %in% annual_sites) return(NULL)
    oracle_veg_bundle(readRDS(path), site)
  }))
  unsupported_veg <- veg_expected[
    veg_expected$expected_unmatched_record_plots > 0L, , drop = FALSE]
  expected_wood_unmatched_ids <- paste(c(
    "WOOD_008", "WOOD_009", "WOOD_012", "WOOD_014", "WOOD_015",
    "WOOD_016", "WOOD_018", "WOOD_019", "WOOD_045", "WOOD_056",
    "WOOD_057", "WOOD_061", "WOOD_070", "WOOD_071"), collapse = ",")
  check(nrow(unsupported_veg) == 1L && unsupported_veg$site == "WOOD" &&
          is.na(unsupported_veg$expected_ba) &&
          is.na(unsupported_veg$expected_type) &&
          unsupported_veg$expected_n_plots == 0L &&
          unsupported_veg$expected_record_plots == 14L &&
          unsupported_veg$expected_matched_record_plots == 0L &&
          unsupported_veg$expected_area_eligible_plots == 0L &&
          unsupported_veg$expected_unmatched_record_plots == 14L &&
          unsupported_veg$expected_unmatched_record_rows == 452L &&
          unsupported_veg$source_unmatched_qualifying_rows == 411L &&
          unsupported_veg$source_unmatched_plot_ids ==
            expected_wood_unmatched_ids &&
          unsupported_veg$expected_design_status ==
            "unsupported-unmatched-plots",
        "pinned vegetation source has exactly one reviewed unsupported design",
        "WOOD: 452 rows/14 plots unmatched; 411 qualifying rows unscalable")
  veg_derived <- site_meta[is.finite(site_meta$veg_record_plots),
                           c("site", "veg_ba_ha", "veg_ba_se", "veg_type",
                             "veg_n_plots", "veg_record_plots",
                             "veg_matched_record_plots",
                             "veg_area_eligible_plots",
                             "veg_unmatched_record_plots",
                             "veg_unmatched_record_rows",
                             "veg_class_tree_ba_ha",
                             "veg_class_shrub_ba_ha",
                             "veg_class_tree_plots",
                             "veg_class_shrub_plots",
                             "veg_stand_basis", "veg_class_basis",
                             "veg_design_status", "veg_design_basis",
                             "veg_source_contract", "veg_event_basis",
                             "veg_admitted_states", "veg_plot_events",
                             "veg_admitted_events", "veg_absence_events",
                             "veg_excluded_events", "veg_selected_absence_plots",
                             "veg_selected_vintage_plots", "veg_later_held_plots",
                             "veg_no_admissible_event_plots", "veg_event_year_min",
                             "veg_event_year_median", "veg_event_year_max",
                             "veg_later_nonlogistical_hold_plots"),
                           drop = FALSE]
  check(!anyDuplicated(veg_expected$site) && !anyDuplicated(veg_derived$site) &&
          setequal(veg_expected$site, veg_derived$site),
        "vegetation source/derived site coverage parity",
        sprintf("%d sites", nrow(veg_expected)))
  observed <- merge(veg_derived, veg_expected, by = "site", all = FALSE)
  check(nrow(observed) > 0 &&
          same_num(observed$veg_ba_ha, observed$expected_ba) &&
          same_num(observed$veg_ba_se, observed$expected_se) &&
          same_num(observed$veg_n_plots, observed$expected_n_plots) &&
          same_num(observed$veg_record_plots, observed$expected_record_plots) &&
          same_num(observed$veg_matched_record_plots,
                   observed$expected_matched_record_plots) &&
          same_num(observed$veg_area_eligible_plots,
                   observed$expected_area_eligible_plots) &&
          same_num(observed$veg_unmatched_record_plots,
                   observed$expected_unmatched_record_plots) &&
          same_num(observed$veg_unmatched_record_rows,
                   observed$expected_unmatched_record_rows) &&
          same_num(observed$veg_class_tree_ba_ha,
                   observed$expected_tree_class_ba_ha) &&
          same_num(observed$veg_class_shrub_ba_ha,
                   observed$expected_shrub_class_ba_ha) &&
          same_num(observed$veg_class_tree_plots,
                   observed$expected_tree_class_plots) &&
          same_num(observed$veg_class_shrub_plots,
                   observed$expected_shrub_class_plots) &&
          identical(as.character(observed$veg_type),
                    as.character(observed$expected_type)) &&
          identical(as.character(observed$veg_stand_basis),
                    as.character(observed$expected_stand_basis)) &&
          identical(as.character(observed$veg_class_basis),
                    as.character(observed$expected_class_basis)) &&
          identical(as.character(observed$veg_design_status),
                    as.character(observed$expected_design_status)) &&
          identical(as.character(observed$veg_design_basis),
                    as.character(observed$expected_design_basis)),
        "vegetation context/design audits match independent source recomputation",
        sprintf("%d source sites", nrow(observed)))
  event_num <- c("veg_plot_events", "veg_admitted_events", "veg_absence_events",
                 "veg_selected_absence_plots", "veg_selected_vintage_plots",
                 "veg_later_held_plots", "veg_no_admissible_event_plots",
                 "veg_event_year_min", "veg_event_year_median", "veg_event_year_max",
                 "veg_later_nonlogistical_hold_plots")
  event_chr <- c("veg_source_contract", "veg_event_basis", "veg_admitted_states",
                 "veg_excluded_events")
  check(all(vapply(event_num, function(k)
          same_num(as.numeric(observed[[k]]),
                   as.numeric(observed[[sub("^veg_", "expected_", k)]])), logical(1))) &&
          all(vapply(event_chr, function(k)
            identical(as.character(observed[[k]]),
                      as.character(observed[[sub("^veg_", "expected_", k)]])), logical(1))),
        "vegetation event audit columns match independent source recomputation",
        sprintf("%d source sites", nrow(observed)))

  # Real-bundle spot checks for the Vegetation plot-event contract at the
  # reviewed sibling commit dc7684c (cass sensitivity, 2026-10-21). They run only
  # when the built family read the v2 contract and these exact files are present.
  veg_pinned_md5 <- c(
    STEI = "cf7cf3f9f65271b9ca64467daeaba7b2", BART = "4e0f4d00eeddba839f21bc947ad99c61",
    SRER = "97299d81380d8093b24aec047312c272", SOAP = "5418ca4d4752ddf240c437f9912f2d4b",
    JERC = "b0263e53dbd61db0ce8422f2eb9303e8", WOOD = "4047428919bc085160efd43e9b7c4a62")
  veg_pinned_files <- file.path(veg_dir, paste0(names(veg_pinned_md5), ".rds"))
  veg_pinned_now <- ifelse(file.exists(veg_pinned_files),
                           unname(tools::md5sum(veg_pinned_files)), NA_character_)
  veg_family_v2 <- identical(unique(stats::na.omit(as.character(site_meta$veg_source_contract))),
                             CASCADE_VEG_V2_CONTRACT_ID)
  if (veg_family_v2 && identical(unname(veg_pinned_now), unname(veg_pinned_md5))) {
    spot <- data.frame(
      site = c("STEI", "BART", "SRER", "SOAP", "JERC"),
      ba = c(18.0120118308244, 43.7973550388298, 4.77344619530373, 19.0087887486186,
             11.786617991135),
      n = c(37L, 41L, 38L, 31L, 20L),
      type = c("forest", "forest", "shrubland", "forest", "forest"),
      stringsAsFactors = FALSE)
    got <- site_meta[match(spot$site, site_meta$site), , drop = FALSE]
    wood <- site_meta[site_meta$site == "WOOD", , drop = FALSE]
    stei <- site_meta[site_meta$site == "STEI", , drop = FALSE]
    check(all(abs(got$veg_ba_ha / spot$ba - 1) <= 1e-9) &&
            identical(as.integer(got$veg_n_plots), spot$n) &&
            identical(as.character(got$veg_type), spot$type) &&
            nrow(wood) == 1L && is.na(wood$veg_ba_ha) &&
            nrow(stei) == 1L && !(abs(stei$veg_ba_ha - 8.18) < 0.01 && stei$veg_n_plots == 5L),
          "vegetation v2 real-bundle spot checks match the reviewed sensitivity values",
          "STEI 18.01/37, BART 43.80/41, SRER 4.77/38 shrubland, SOAP 19.01/31, JERC 11.79/20, WOOD NA")
  } else {
    cat(sprintf("[SKIP] vegetation v2 real-bundle spot checks (%s)\n",
                if (!veg_family_v2) "the built family did not read the v2 Vegetation contract"
                else sprintf("Vegetation bundle files differ from dc7684c: %s",
                             paste(names(veg_pinned_md5)[is.na(veg_pinned_now) |
                                                          veg_pinned_now != veg_pinned_md5],
                                   collapse = ", "))))
  }} else {
  cat("[SKIP] source-level product recomputations (CASCADE_ROOT not set)\n")
}

cat(sprintf("\nALL CASCADE CONTRACT TESTS PASSED (%s)\n", ROOT))
