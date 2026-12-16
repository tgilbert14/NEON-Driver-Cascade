# ===========================================================================
# NEON Cross-Product Response Atlas: cascade_helpers.R
# Shared constants, the stated-link join and count, the ladder helpers and the
# QC panel. The per-site test itself is climate_driver_test() in R/climate.R,
# the suite's one method; this file never chooses a driver by its correlation.
#   * Under six year-pairs no correlation is shown anywhere.
#   * Never the words "drives", "causes" or "explains"; r is never compared
#     between sites. The count across sites is one vote per site.
# ===========================================================================
`%||%` <- function(a, b) if (is.null(a) || length(a) == 0) b else a

# Tier-rule version. The per-site tier is climate_evidence_tier() in R/climate.R
# (too_few under 6 pairs; supported needs a lead, 10 pairs, p under 0.01, an
# interval clear of zero and, with the trend removed, an r that still clears
# zero; a lead stated with low confidence is capped at suggestive; a response the
# table marks not testable is "not_tested"). The build stamps this into the
# bundle and the app refuses a bundle built under another rule. Bump it whenever
# the tier rule or the shared method changes (v2: layer 2026-12-3, decision D
# and the low-confidence cap).
TIER_RULE_VERSION <- "2026-12-suite-climate-evidence-tier-v2"

# Search and the companion are derived views of cascade.rds. Their schema
# versions and the source-bundle checksum are checked at app boot.
CASCADE_BUNDLE_SCHEMA_VERSION <- "2026-12-daymet-stated-links-feeds-v10"
SEARCH_INDEX_SCHEMA_VERSION <- "2026-12-stated-links-search-v6"
CASCADE_META_SCHEMA_VERSION <- "2026-12-stated-link-companion-v6"
# The schema of the suite climate bundle (data/climate.rds) the build reads. The
# build stops on another schema, and the app checks the stamp it left.
CASCADE_CLIMATE_SCHEMA <- "neon-suite-climate-v1"

# R on Windows can start in the C locale even when UTF-8 was requested. In that
# state, valid UTF-8 bytes produced by source literals can be serialized with an
# "unknown" encoding mark; a later enc2utf8()/htmltools pass then treats those
# bytes as native text and can turn arrows/dashes into C0 controls. Normalize at
# the artifact boundary and make the mark itself part of the persisted contract.
cascade_normalize_artifact_text <- function(x) {
  normalize_character <- function(value) {
    present <- which(!is.na(value))
    if (!length(present)) return(value)
    valid <- vapply(value[present], validUTF8, logical(1))
    if (any(!valid))
      stop("artifact text contains invalid UTF-8 bytes", call. = FALSE)
    for (i in present) {
      points <- utf8ToInt(value[[i]])
      if (any(points == 0xFFFD))
        stop("artifact text contains a Unicode replacement character", call. = FALSE)
      if (any(points > 127L)) Encoding(value[[i]]) <- "UTF-8"
    }
    value
  }
  if (is.factor(x)) {
    normalized <- normalize_character(levels(x))
    if (!identical(normalized, levels(x))) levels(x) <- normalized
  } else if (is.character(x)) {
    x <- normalize_character(x)
  } else if (is.list(x)) {
    for (i in seq_along(x)) x[[i]] <- cascade_normalize_artifact_text(x[[i]])
  }
  nms <- names(x)
  if (!is.null(nms)) {
    normalized <- normalize_character(nms)
    if (!identical(normalized, nms)) names(x) <- normalized
  }
  dims <- dimnames(x)
  if (!is.null(dims)) {
    normalized <- lapply(dims, normalize_character)
    if (!identical(normalized, dims)) dimnames(x) <- normalized
  }
  custom <- setdiff(names(attributes(x)),
                    c("names", "dimnames", "levels", "class", "row.names", "dim"))
  for (name in custom) {
    current <- attr(x, name)
    normalized <- cascade_normalize_artifact_text(current)
    if (!identical(normalized, current)) attr(x, name) <- normalized
  }
  x
}

cascade_artifact_text_issues <- function(x, path = "artifact") {
  issues <- character(0)
  inspect_character <- function(value, value_path) {
    for (i in seq_along(value)) {
      if (is.na(value[[i]])) next
      item_path <- sprintf("%s[%d]", value_path, i)
      if (!validUTF8(value[[i]])) {
        issues <<- c(issues, sprintf("%s has invalid UTF-8 bytes", item_path))
        next
      }
      points <- utf8ToInt(value[[i]])
      controls <- points[points %in% c(0:31, 127:159)]
      if (length(controls))
        issues <<- c(issues, sprintf("%s contains control code point(s): %s",
                                     item_path, paste(unique(controls), collapse = ",")))
      if (any(points == 0xFFFD))
        issues <<- c(issues, sprintf("%s contains a Unicode replacement character", item_path))
      if (any(points > 127L) && !identical(Encoding(value[[i]]), "UTF-8"))
        issues <<- c(issues, sprintf("%s has unmarked non-ASCII UTF-8", item_path))
      if (any(points > 127L) &&
          !identical(charToRaw(enc2utf8(value[[i]])), charToRaw(value[[i]])))
        issues <<- c(issues, sprintf("%s changes during UTF-8 serialization", item_path))
    }
  }
  walk <- function(value, value_path) {
    nms <- names(value)
    if (!is.null(nms)) inspect_character(nms, paste0(value_path, "$names"))
    dims <- dimnames(value)
    if (!is.null(dims))
      for (i in seq_along(dims))
        inspect_character(dims[[i]], sprintf("%s$dimnames[[%d]]", value_path, i))
    if (is.factor(value)) {
      inspect_character(levels(value), paste0(value_path, "$levels"))
    } else if (is.character(value)) {
      inspect_character(value, value_path)
    } else if (is.list(value)) {
      for (i in seq_along(value)) {
        child <- if (!is.null(nms) && nzchar(nms[[i]])) nms[[i]] else as.character(i)
        walk(value[[i]], paste0(value_path, "[[", child, "]]"))
      }
    }
    custom <- setdiff(names(attributes(value)),
                      c("names", "dimnames", "levels", "class", "row.names", "dim"))
    for (name in custom) walk(attr(value, name), paste0(value_path, "$attr[[", name, "]]"))
  }
  walk(x, path)
  unique(issues)
}
cascade_assert_artifact_text <- function(x, label = "artifact") {
  issues <- cascade_artifact_text_issues(x, label)
  if (length(issues))
    stop(sprintf("%s failed its UTF-8 text contract: %s",
                 label, paste(utils::head(issues, 8L), collapse = "; ")), call. = FALSE)
  invisible(TRUE)
}

cascade_activate_utf8_ctype <- function() {
  current <- Sys.getlocale("LC_CTYPE")
  if (!is.na(current) && grepl("UTF-?8", current, ignore.case = TRUE)) return(current)
  for (candidate in c(".UTF-8", "C.UTF-8", "en_US.UTF-8")) {
    selected <- suppressWarnings(Sys.setlocale("LC_CTYPE", candidate))
    if (!is.na(selected) && nzchar(selected) &&
        grepl("UTF-?8", selected, ignore.case = TRUE)) return(selected)
  }
  stop("a UTF-8 LC_CTYPE locale is required for lossless text serialization", call. = FALSE)
}

cascade_with_utf8_ctype <- function(fun) {
  stopifnot(is.function(fun))
  original <- Sys.getlocale("LC_CTYPE")
  on.exit(suppressWarnings(Sys.setlocale("LC_CTYPE", original)), add = TRUE)
  cascade_activate_utf8_ctype()
  fun()
}

# Both green-up estimators are retrospective full-snapshot standardizations.
# Recurrence, graph connectivity, species references, and additive year effects
# are re-estimated when the source snapshot changes, so a refresh may legitimately
# revise an earlier year's value. Source commits + bundle hash identify the exact fit.
GREENUP_INDEX_VERSION <- "2026-07-retrospective-connected-panel-v1"
GREENUP_INDEX_NOTE <- paste(
  "retrospective full-snapshot standardization: species recurrence, incidence",
  "connectivity, primary species references, and additive species/year effects",
  "are refit over the current source snapshot; future refreshes can revise historical",
  "index values; source commits and the bundle fingerprint preserve exact lineage")

# Trend sensitivity is a count beside the pooled verdict, never a second route to
# a p value: each voting site votes again with the linear trend removed from both
# series (r_detrended from climate_driver_test()).
TREND_SENSITIVITY_VERSION <- "2026-12-detrended-vote-count-v2"
TREND_SENSITIVITY_NOTE <- paste(
  "count beside the verdict: the same voting sites vote again on r with a linear",
  "year trend removed from both series; a site whose detrended r is 0 abstains; no p value")

# Spatial-dependence sensitivity collapses the same site votes to one majority
# vote per NEON domain. A tied domain abstains. Daymet makes neighbouring sites
# see nearly the same weather, so this count guards against pseudoreplication.
SPATIAL_SENSITIVITY_VERSION <- "2026-12-neon-domain-majority-v2"
SPATIAL_SENSITIVITY_NOTE <- paste(
  "count beside the verdict: each NEON domain casts one majority vote from its",
  "voting sites; a tied domain abstains; no p value")

zscore <- function(x) { x <- as.numeric(x); m <- mean(x, na.rm=TRUE); s <- stats::sd(x, na.rm=TRUE)
  if (!is.finite(s) || s == 0) return(rep(NA_real_, length(x))); (x - m) / s }

# Collapse site-level logical direction votes to one majority vote per NEON
# domain. `domains` counts non-tied domain votes; `domain_ties` preserves how
# many represented domains abstained, so domains + domain_ties is auditable.
domain_majority_counts <- function(d, domain_col = "domain", vote_col = "sign_match") {
  empty <- list(domains = 0L, k_domain = 0L, domain_ties = 0L)
  if (is.null(d) || !nrow(d) ||
      !all(c(domain_col, vote_col) %in% names(d))) return(empty)
  domain <- as.character(d[[domain_col]]); vote <- d[[vote_col]]
  keep <- !is.na(vote) & !is.na(domain) & nzchar(domain)
  if (!any(keep)) return(empty)
  by_domain <- split(as.logical(vote[keep]), domain[keep], drop = TRUE)
  margin <- vapply(by_domain, function(v) sum(v) - sum(!v), integer(1))
  list(domains = as.integer(sum(margin != 0L)),
       k_domain = as.integer(sum(margin > 0L)),
       domain_ties = as.integer(sum(margin == 0L)))
}


# ---------------------------------------------------------------------------
# Stated links (December 2026 rework).
# The Atlas holds no driver list of its own and runs no test of its own. Each
# site's climate setting and the drivers stated for it before any test come from
# data/climate.rds (the suite table, data/driver_priors.csv), and every per-site
# test is climate_driver_test() from R/climate.R, the method every product app
# shares. The Atlas adds the join, the count across sites and the page.
# ---------------------------------------------------------------------------
PRIOR_TABLE_STATUS <- paste(
  "The table of stated drivers was written by people who had already seen earlier",
  "results from these sites, so a count across sites is not a fresh test.")

# One row per terrestrial response in CLIMATE_RESPONSES. `signal` is the Atlas
# annual column that holds the yearly number today. `ready` says whether that
# number may vote (rule c). Every number here is ready today; one held back for
# its arithmetic would be FALSE, with the reason in `ready_reason`.
# `usual_month` is the month a same-year (lag 0) window must end by (rule d); NA
# means it cannot be checked, so a lag-0 row fails rule d. Where a feed states
# each site's survey month (plants), that month replaces it at the site. Tree
# growth is in the table but marked not testable: its rows carry the stated
# driver and the years on file, never an r, a tier of evidence or a vote.
CASCADE_RESPONSES <- data.frame(
  response = c("mammal_cpue", "greenup_doy", "plant_richness_m2", "plant_intro_pct",
               "beetle_activity", "mosq_activity", "bird_index", "veg_dbh_increment"),
  signal = c("mammal_cpue", "greenup_doy", "plant_richness", "plant_intro_pct",
             "beetle_activity", "mosq_activity", "bird_index", "veg_dbh_increment"),
  measure = c("Small mammals", "Green-up date", "Plant species per m²",
              "Introduced plant cover", "Ground beetles", "Mosquitoes", "Birds", "Tree growth"),
  noun = c("Catch rate", "Green-up", "Species count", "Introduced cover",
           "Beetle catch", "Mosquito catch", "Bird count", "Tree growth"),
  plural = c("small mammals", "green-up", "plant species", "introduced plant cover",
             "ground beetles", "mosquitoes", "birds", "trees"),
  up = c("was higher", "came later", "was higher", "was higher", "was higher",
         "was higher", "was higher", "was higher"),
  down = c("was lower", "came earlier", "was lower", "was lower", "was lower",
           "was lower", "was lower", "was lower"),
  ready = c(TRUE, TRUE, TRUE, TRUE, TRUE, TRUE, TRUE, TRUE),
  # What the Atlas holds for each response. Small mammals, plants, ground
  # beetles, birds, mosquitoes and tree growth are each product app's own yearly
  # number, read from its feed; green-up is still computed in the Atlas from the
  # product bundle. A "Not ready" reason is the card's third line.
  ready_reason = c(
    "Catch index per 100 trap-nights, as the Small Mammal app publishes it.",
    "Green-up timing index, computed in the Atlas from the Plant Phenology bundle.",
    "Species per 1 m² quadrat, as the Plant Diversity app publishes it.",
    "Share of plant cover that is introduced, as the Plant Diversity app publishes it.",
    "Ground beetles caught per 100 trap-nights, counting every sampled plot-bout including those that caught none, as the Ground Beetle app publishes it. Traps left open more than 21 days are left out. Catch reflects how active beetles are as well as how many there are.",
    "Mosquitoes per 24 trap-hours on field-season nights, as the Mosquito Pulse app publishes it.",
    "Birds per valid six-minute count, as the Breeding Birds app publishes it.",
    "Yearly trunk diameter growth of live trees, as the Vegetation Structure app publishes it. Not tested in this release."),
  usual_month = c(NA, NA, NA, 6L, 9L, 9L, 6L, NA),
  # Whether the lower-case name takes a plural verb in a sentence.
  is_plural = c(TRUE, FALSE, TRUE, FALSE, TRUE, TRUE, TRUE, TRUE),
  stringsAsFactors = FALSE)

# The four aquatic responses. They are measured at NEON's aquatic sites, whose
# codes differ from the terrestrial ones, so they are never paired with a site
# above and never vote. The Atlas shows each one's card as context: the setting,
# the stated driver and what the app's own test reads. Water chemistry is a
# water-year number (October to September, named by the year it ends in).
# noun and plural are the words each app passes to climate_card_lines().
CASCADE_AQUATIC_RESPONSES <- data.frame(
  response = c("swc_spc", "swc_doc", "inv_density", "inv_ept_share"),
  product = c("water", "water", "inv", "inv"),
  measure = c("Specific conductance", "Dissolved organic carbon",
              "Invertebrate collection density", "EPT share"),
  short = c("SpC", "DOC", "Inv", "EPT"),
  noun = c("Specific conductance", "Dissolved organic carbon", "Collection density", "EPT share"),
  plural = c("specific conductance", "dissolved organic carbon", "collection density", "EPT share"),
  year_word = c("water year", "water year", "year", "year"),
  app = c("Water Chemistry", "Water Chemistry", "My Little Inverts", "My Little Inverts"),
  stringsAsFactors = FALSE)

# The feed rows the bundle keeps (annual_long): every registered signal of the
# terrestrial feed products for the sites in scope, thin years included with
# their values. The analysis table (annual) holds the same numbers with thin
# years left out.
CASCADE_ANNUAL_LONG_COLS <- c("site", "year", "product", "key", "feed_signal", "value",
                              "unit", "effort", "effort_unit", "thin", "note")
# NULL when annual_long is sound and the analysis table is exactly annual_long with
# thin years set to NA; otherwise one sentence saying what is wrong.
cascade_annual_long_problem <- function(long, annual) {
  if (!is.data.frame(long) || !identical(names(long), CASCADE_ANNUAL_LONG_COLS) || !nrow(long))
    return("annual_long is missing, empty, or does not have the contract's columns")
  if (anyNA(long[c("site", "year", "product", "key", "feed_signal", "unit", "effort_unit", "thin", "note")]) ||
      !is.logical(long$thin) || any(!is.finite(long$effort) | long$effort < 0))
    return("annual_long has a missing key, unit, note or thin flag, or effort that is not finite and at least zero")
  if (anyDuplicated(long[c("site", "year", "key")]))
    return("annual_long repeats a site, year and signal")
  if (any(is.na(long$value) & !long$thin) || any(is.infinite(long$value)))
    return("annual_long has a missing or infinite value on a year that is not thin")
  if (!all(long$site %in% annual$site))
    return("annual_long names a site the analysis table does not hold")
  slot <- paste(annual$site, annual$year, sep = "\r")
  for (k in intersect(unique(long$key), names(annual))) {
    r <- long[long$key == k, , drop = FALSE]
    hit <- match(paste(r$site, r$year, sep = "\r"), slot)
    if (anyNA(hit))
      return(sprintf("annual_long holds a %s year that the analysis table does not", k))
    want <- ifelse(!r$thin & is.finite(r$value), r$value, NA_real_)
    got <- annual[[k]][hit]
    if (!identical(is.na(want), is.na(got)) || any(want[!is.na(want)] != got[!is.na(got)]) ||
        sum(is.finite(annual[[k]])) != sum(!is.na(want)))
      return(sprintf("the analysis table's %s is not annual_long with thin years left out", k))
  }
  NULL
}

# Kind of driver for the pooled unit: one response, one kind, one sign, one lag.
cascade_driver_kind <- function(driver) {
  driver <- as.character(driver)
  out <- rep("other", length(driver))
  out[grepl("^(precip_|wb_)", driver)] <- "water"
  out[grepl("^temp_", driver)] <- "temperature"
  out[driver %in% c("swe_max_mm", "melt_doy")] <- "snow"
  out[driver %in% "monsoon_onset_doy"] <- "monsoon timing"
  out
}

# Rule (d): the driver comes first. A lag of a year or more always does; the
# pre-season window ends in the month green-up usually falls by construction
# (climate_with_onset()); a same-year window must end by the response's usual
# month, or by the site's survey month where the feed states one (`usual`).
cascade_rule_d <- function(response, driver, lag, usual = NULL) {
  if (!is.finite(lag)) return(FALSE)
  if (lag >= 1L) return(TRUE)
  if (identical(driver, "temp_preseason") && identical(response, "greenup_doy")) return(TRUE)
  months <- if (exists("CLIMATE_WINDOW_MONTHS")) CLIMATE_WINDOW_MONTHS[[driver]] else NULL
  if (is.null(usual) || length(usual) != 1L || !is.finite(usual))
    usual <- CASCADE_RESPONSES$usual_month[CASCADE_RESPONSES$response == response]
  if (is.null(months) || !length(usual) || !is.finite(usual)) return(FALSE)
  utils::tail(months, 1L) <= usual
}

# The weather record at the Puerto Rico sites does not hold Hurricane Maria
# (landfall 20 September 2017): Daymet reads September 2017 as a drier than
# usual month at all four (climate layer notes, section 0.7). The 2017 pairs are
# kept, never dropped quietly, and any link shown there with a 2017 weather year
# carries this line.
CASCADE_MARIA_SITES <- c("GUAN", "LAJA", "CUPE", "GUIL")
CASCADE_MARIA_YEAR <- 2017L
CASCADE_MARIA_LINE <- paste(
  "The weather record here does not hold Hurricane Maria in September 2017,",
  "so a year-pair with 2017 weather is kept but misses the storm.")
cascade_maria_line <- function(site, weather_years) {
  if (site %in% CASCADE_MARIA_SITES && any(weather_years %in% CASCADE_MARIA_YEAR)) CASCADE_MARIA_LINE else ""
}

CASCADE_LINK_COLS <- c(
  "site", "setting", "domain", "response", "signal", "role", "driver", "label", "more", "lag",
  "expected", "n", "r", "p", "p_adj", "lo", "hi", "r_detrended", "tier", "first_year",
  "last_year", "years", "confidence", "basis", "reason", "waiting_for", "source_label",
  "source_url", "site_row", "ready", "rule_d", "vote_eligible", "vote", "vote_detrended",
  "ineligible_reason", "p_adj_also_counts", "priors_version")
# Year-pairs the product app marks thin: drawn hollow on the scatter, never tested.
CASCADE_THIN_PAIR_COLS <- c("site", "response", "role", "driver", "lag", "year", "response_year",
                            "x", "y", "effort", "effort_unit", "note", "words")

# One site: every response, every stated row. Returns list(links, cards, pairs,
# thin_pairs, preseason). `clim` is the loaded data/climate.rds bundle; `ann_site`
# the site's annual rows; `survey_months` a named list of the site's survey month
# per response, where a feed states one; `long_site` the site's annual_long rows
# (the thin years). Needs R/climate.R in scope (build time only).
cascade_site_stated_links <- function(clim, site, ann_site, domain = NA_character_, nperm = 2000L,
                                      survey_months = NULL, long_site = NULL) {
  st <- climate_setting(clim, site)
  if (is.null(st)) stop(sprintf("no climate setting for %s", site), call. = FALSE)
  version <- unique(clim$priors$version)
  num <- function(x) suppressWarnings(as.numeric(x))
  links <- list(); cards <- list(); pairs <- list(); thin_pairs <- list(); preseason <- NULL
  for (i in seq_len(nrow(CASCADE_RESPONSES))) {
    R <- CASCADE_RESPONSES[i, ]
    vals <- if (R$signal %in% names(ann_site)) num(ann_site[[R$signal]]) else rep(NA_real_, nrow(ann_site))
    y <- data.frame(year = as.integer(ann_site$year), value = vals)
    y <- y[is.finite(y$year) & is.finite(y$value), , drop = FALSE]
    b <- clim
    if (identical(R$response, "greenup_doy") && nrow(y)) {
      b <- climate_with_onset(clim, site, stats::median(y$value))
      s <- b$seasonal[b$seasonal$site == site, c("year", "temp_preseason"), drop = FALSE]
      preseason <- list(series = s, label = b$settings$preseason_label[b$settings$site == site])
    }
    sm <- if (!is.null(survey_months) && R$response %in% names(survey_months))
      suppressWarnings(as.integer(survey_months[[R$response]])) else NA_integer_
    if (length(sm) != 1L) sm <- NA_integer_
    t <- climate_driver_test(b, site, R$response, y, nperm = nperm, survey_month = sm)
    if (is.null(t)) next
    ready_here <- isTRUE(R$ready)
    pri <- t$priors
    measured <- nrow(y) > 0L
    # At a late survey the season that ended before it stays in the table as a
    # second row (layer decision H): counted in the lead's corrected p, and never
    # listed as a result of its own or given a tier here (lead, 2026-12-05).
    kept <- if (isTRUE(t$survey$kept)) as.character(t$survey$other) else character(0)
    lk <- t$links
    if (!is.null(lk) && nrow(lk) && length(kept))
      lk <- lk[!(lk$role == "second" & lk$driver %in% kept & lk$lag %in% 0L), , drop = FALSE]
    rows <- list()
    has_lead <- !is.null(lk) && any(lk$role == "lead")
    if (!is.null(t$none) && !has_lead) {
      nn <- t$none
      rows[[length(rows) + 1L]] <- data.frame(
        role = "none", driver = "", label = "", more = "", lag = NA_integer_, expected = "",
        n = NA_integer_, r = NA_real_, p = NA_real_, p_adj = NA_real_, lo = NA_real_,
        hi = NA_real_, r_detrended = NA_real_, tier = "none", first_year = NA_integer_,
        last_year = NA_integer_, years = "", confidence = "", basis = nn$basis %||% "",
        reason = nn$reason %||% "", waiting_for = nn$waiting_for %||% "",
        source_label = nn$source_label %||% "", source_url = nn$source_url %||% "",
        site_row = nzchar(nn$site %||% ""), p_adj_also_counts = "", stringsAsFactors = FALSE)
    }
    weather_years <- integer(0)
    thin_y <- if (!is.null(long_site) && nrow(long_site)) {
      th <- long_site[long_site$key == R$signal & long_site$thin & is.finite(long_site$value), , drop = FALSE]
      th[order(th$year), , drop = FALSE]
    } else NULL
    if (!is.null(lk) && nrow(lk)) for (j in seq_len(nrow(lk))) {
      L <- lk[j, ]
      pr <- pri[pri$tier == L$role & pri$driver == L$driver, , drop = FALSE][1, ]
      tier <- L$tier
      blank <- FALSE
      if (identical(tier, "not_tested")) { if (!measured) tier <- "not_measured"; blank <- TRUE }
      else if (!ready_here) { tier <- "not_ready"; blank <- TRUE }
      else if (!measured) { tier <- "not_measured"; blank <- TRUE }
      else if (!is.finite(L$n) || L$n < 6L) { tier <- "too_few"; blank <- TRUE }
      rows[[length(rows) + 1L]] <- data.frame(
        role = L$role, driver = L$driver, label = L$label, more = L$more, lag = as.integer(L$lag),
        expected = L$expected, n = as.integer(L$n),
        r = if (blank) NA_real_ else L$r, p = if (blank) NA_real_ else L$p,
        p_adj = if (blank) NA_real_ else L$p_adj, lo = if (blank) NA_real_ else L$lo,
        hi = if (blank) NA_real_ else L$hi,
        r_detrended = if (blank) NA_real_ else L$r_detrended, tier = tier,
        first_year = as.integer(L$first_year), last_year = as.integer(L$last_year),
        years = L$years, confidence = pr$confidence %||% "", basis = pr$basis %||% "",
        reason = pr$reason %||% "", waiting_for = pr$waiting_for %||% "",
        source_label = pr$source_label %||% "", source_url = pr$source_url %||% "",
        site_row = nzchar(pr$site %||% ""),
        p_adj_also_counts = if (identical(L$role, "lead") && !blank && length(kept)) paste(kept, collapse = ",") else "",
        stringsAsFactors = FALSE)
      if (!tier %in% c("not_ready", "not_tested", "not_measured") && measured) {
        series <- climate_driver_series(b, site, L$driver)
        m <- climate_pairs(series, y, as.integer(L$lag))
        words_for <- function(yy) vapply(yy, function(v) climate_rank_words(b, site, L$driver, v) %||% "", character(1))
        if (nrow(m)) {
          pairs[[length(pairs) + 1L]] <- data.frame(
            site = site, response = R$response, role = L$role, driver = L$driver,
            lag = as.integer(L$lag), year = as.integer(m$year),
            response_year = as.integer(m$response_year), x = m$x, y = m$y,
            words = words_for(m$year), stringsAsFactors = FALSE)
          weather_years <- c(weather_years, as.integer(m$year))
        }
        if (!is.null(thin_y) && nrow(thin_y)) {
          mt <- climate_pairs(series, data.frame(year = thin_y$year, value = thin_y$value), as.integer(L$lag))
          if (nrow(mt)) {
            hit <- match(mt$response_year, thin_y$year)
            thin_pairs[[length(thin_pairs) + 1L]] <- data.frame(
              site = site, response = R$response, role = L$role, driver = L$driver,
              lag = as.integer(L$lag), year = as.integer(mt$year),
              response_year = as.integer(mt$response_year), x = mt$x, y = mt$y,
              effort = thin_y$effort[hit], effort_unit = thin_y$effort_unit[hit],
              note = thin_y$note[hit], words = words_for(mt$year), stringsAsFactors = FALSE)
            weather_years <- c(weather_years, as.integer(mt$year))
          }
        }
      }
    }
    if (!length(rows)) next
    d <- do.call(rbind, rows)
    d$site <- site; d$setting <- st$setting; d$domain <- domain
    d$response <- R$response; d$signal <- R$signal
    d$ready <- ready_here
    usual <- if (is.finite(sm)) sm else NULL
    d$rule_d <- vapply(seq_len(nrow(d)), function(k)
      d$role[k] != "none" && cascade_rule_d(R$response, d$driver[k], d$lag[k], usual), logical(1))
    # Rules (a) to (d). Rule (e), five voting sites, is a property of the pooled unit.
    # A response the table marks not testable never votes, measured here or not.
    testable_here <- !identical(t$testable, FALSE)
    why <- ifelse(d$role != "lead", "only a lead votes",
           ifelse(d$site_row, "a row written for one site does not vote",
           ifelse(!testable_here | d$tier == "not_tested", "not tested in this release",
           ifelse(!d$confidence %in% c("moderate", "strong"), "stated with low confidence",
           ifelse(!d$ready, "response not ready",
           ifelse(!d$rule_d, "the driver window does not end before the measurement", ""))))))
    d$vote_eligible <- !nzchar(why)
    d$ineligible_reason <- why
    sgn <- ifelse(d$expected == "+", 1, ifelse(d$expected == "-", -1, NA_real_))
    voteable <- d$role == "lead" & !d$site_row & d$tier %in% c("supported", "suggestive", "no_clear_link", "opposite")
    d$vote <- ifelse(voteable & is.finite(d$r), sign(d$r) * sgn, NA_real_)
    d$vote_detrended <- ifelse(voteable & is.finite(d$r_detrended), sign(d$r_detrended) * sgn, NA_real_)
    d$vote <- as.integer(d$vote); d$vote_detrended <- as.integer(d$vote_detrended)
    d$priors_version <- version
    links[[length(links) + 1L]] <- d[, CASCADE_LINK_COLS]
    # The card: the suite's lines from climate_card_lines(), the suite wording.
    cl <- climate_card_lines(t, R$noun, R$plural, R$up, R$down)
    lead_row <- d[d$role == "lead", , drop = FALSE]
    tier <- if (nrow(lead_row)) lead_row$tier[1] else "none"
    driver_line <- cl$driver %||% ""
    caveat_line <- cl$caveat %||% ""
    if (identical(tier, "not_ready")) {
      driver_line <- sprintf("Expected main driver: %s%s.", lead_row$label[1],
                             if (lead_row$lag[1] == 1L) ", the year before" else "")
      caveat_line <- R$ready_reason
    } else if (identical(tier, "not_measured")) {
      caveat_line <- sprintf("The Atlas holds no yearly value for %s at this site.", R$plural)
    }
    conf <- if (nrow(lead_row)) lead_row$confidence[1] else ""
    notes <- c(cl$note %||% "", cascade_maria_line(site, weather_years))
    cards[[length(cards) + 1L]] <- data.frame(
      site = site, response = R$response, tier = tier,
      setting_line = cl$setting %||% st$fact, driver_line = driver_line,
      caveat_line = caveat_line,
      confidence_line = if (identical(conf, "low") && !tier %in% c("none", "not_tested") && testable_here)
        cascade_low_confidence_line(tier) else "",
      note_line = paste(notes[nzchar(notes)], collapse = " "),
      stringsAsFactors = FALSE)
  }
  list(links = do.call(rbind, links), cards = do.call(rbind, cards),
       pairs = if (length(pairs)) do.call(rbind, pairs) else NULL,
       thin_pairs = if (length(thin_pairs)) do.call(rbind, thin_pairs)[, CASCADE_THIN_PAIR_COLS] else NULL,
       preseason = preseason)
}

# The aquatic context: one card per aquatic site and response, built with the
# same layer call each app makes (thin years left out; My Little Inverts passes
# each site's survey month), never paired with a terrestrial site and never
# counted across sites. `aq` is the loaded data/climate_aquatic.rds bundle and
# `long` the aquatic feed rows (cascade_feed_assemble(...)$long). Returns
# list(cards, links, years).
CASCADE_AQUATIC_CARD_COLS <- c("site", "waterbody", "setting", "setting_label", "response", "tier",
                               "setting_line", "driver_line", "caveat_line", "note_line",
                               "pixel_caveat", "n_years", "n_thin", "first_year", "last_year")
CASCADE_AQUATIC_LINK_COLS <- c("site", "setting", "response", "role", "driver", "label", "lag",
                               "expected", "n", "r", "p", "p_adj", "tier", "confidence",
                               "first_year", "last_year", "p_adj_also_counts", "priors_version")
cascade_aquatic_context <- function(aq, long, survey_month = NULL, nperm = 2000L) {
  sites <- sort(as.character(aq$settings$site), method = "radix")
  version <- unique(aq$priors$version)
  cards <- list(); links <- list()
  for (s in sites) {
    st <- climate_setting(aq, s)
    srow <- aq$settings[aq$settings$site == s, , drop = FALSE]
    for (i in seq_len(nrow(CASCADE_AQUATIC_RESPONSES))) {
      A <- CASCADE_AQUATIC_RESPONSES[i, ]
      f <- long[long$site == s & long$key == A$response, , drop = FALSE]
      f <- f[order(f$year), , drop = FALSE]
      y <- f[!f$thin & is.finite(f$value), c("year", "value"), drop = FALSE]
      sm <- if (identical(A$product, "inv") && !is.null(survey_month) && s %in% names(survey_month))
        suppressWarnings(as.integer(survey_month[[s]])) else NA_integer_
      if (length(sm) != 1L) sm <- NA_integer_
      t <- climate_driver_test(aq, s, A$response, y, nperm = nperm, survey_month = sm)
      if (is.null(t)) next
      kept <- if (isTRUE(t$survey$kept)) as.character(t$survey$other) else character(0)
      lk <- t$links
      if (!is.null(lk) && nrow(lk) && length(kept))
        lk <- lk[!(lk$role == "second" & lk$driver %in% kept & lk$lag %in% 0L), , drop = FALSE]
      cl <- climate_card_lines(t, A$noun, A$plural)
      tier <- cl$tier %||% "none"
      caveat <- cl$caveat %||% ""
      if (!nrow(f) && !identical(tier, "none")) {
        tier <- "not_measured"
        caveat <- sprintf("The %s app publishes no yearly value for %s here.", A$app, A$plural)
      }
      wy <- integer(0)
      if (!is.null(lk) && nrow(lk)) {
        for (j in seq_len(nrow(lk))) {
          L <- lk[j, ]
          series <- climate_driver_series(aq, s, L$driver)
          yy <- f[is.finite(f$value), c("year", "value"), drop = FALSE]
          m <- climate_pairs(series, yy, as.integer(L$lag))
          if (nrow(m)) wy <- c(wy, as.integer(m$year))
        }
        keep <- lk[lk$role %in% c("lead", "second"), , drop = FALSE]
        if (nrow(keep)) links[[length(links) + 1L]] <- data.frame(
          site = s, setting = st$setting, response = A$response, role = keep$role,
          driver = keep$driver, label = keep$label, lag = as.integer(keep$lag),
          expected = keep$expected, n = as.integer(keep$n),
          r = ifelse(keep$n >= 6L, keep$r, NA_real_), p = ifelse(keep$n >= 6L, keep$p, NA_real_),
          p_adj = ifelse(keep$n >= 6L, keep$p_adj, NA_real_), tier = keep$tier,
          confidence = keep$confidence, first_year = as.integer(keep$first_year),
          last_year = as.integer(keep$last_year),
          p_adj_also_counts = ifelse(keep$role == "lead" & length(kept) > 0L, paste(kept, collapse = ","), ""),
          priors_version = version, stringsAsFactors = FALSE)
      }
      notes <- c(cl$note %||% "", cascade_maria_line(s, wy))
      used <- f[!f$thin & is.finite(f$value), , drop = FALSE]
      cards[[length(cards) + 1L]] <- data.frame(
        site = s, waterbody = as.character(srow$waterbody[1] %||% ""), setting = st$setting,
        setting_label = as.character(srow$setting_label[1]), response = A$response, tier = tier,
        setting_line = cl$setting %||% st$fact, driver_line = cl$driver %||% "",
        caveat_line = caveat, note_line = paste(notes[nzchar(notes)], collapse = " "),
        pixel_caveat = cl$pixel_caveat %||% "",
        n_years = nrow(used), n_thin = sum(f$thin),
        first_year = if (nrow(f)) as.integer(min(f$year)) else NA_integer_,
        last_year = if (nrow(f)) as.integer(max(f$year)) else NA_integer_,
        stringsAsFactors = FALSE)
    }
  }
  list(cards = do.call(rbind, cards)[, CASCADE_AQUATIC_CARD_COLS],
       links = if (length(links)) do.call(rbind, links)[, CASCADE_AQUATIC_LINK_COLS] else NULL)
}

# Words for one pooled unit: "Green-up came earlier after a warmer pre-season".
# Built from the stored driver labels, so the app needs no climate code. A unit
# whose sites use different windows is named by its kind.
cascade_unit_phrase <- function(response, kind, expected, lag, labels) {
  R <- CASCADE_RESPONSES[CASCADE_RESPONSES$response == response, , drop = FALSE]
  if (!nrow(R)) return("")
  # The window is the months: "October to May rain" and "October to May rain and
  # snow" (a site where snow lies) are one window, so they share one phrase.
  labels <- labels[!is.na(labels) & nzchar(labels)]
  labels <- unique(sub(" (rain( and snow)?|temperature)$", "", labels))
  more <- if (identical(kind, "water")) {
    if (length(labels) == 1L) paste("a wetter", labels)
    else "more rain in each site's stated season"
  } else if (identical(kind, "temperature")) {
    if (length(labels) == 1L) paste("a warmer", labels)
    else if (identical(response, "greenup_doy")) "a warmer pre-season"
    else "a warmer stated season"
  } else if (identical(kind, "snow")) "a later or deeper snow season"
  else "a later monsoon onset"
  when <- if (isTRUE(lag >= 1L)) "the year after" else if (identical(kind, "temperature") &&
    identical(response, "greenup_doy")) "after" else "in years with"
  sprintf("%s %s %s %s", R$noun, if (identical(expected, "-")) R$down else R$up, when, more)
}

# The count across sites (design section 4, lead decisions D1, D2 and D8).
# One row per stated link and class. A stated link is one response, one kind of
# driver, one sign and one lag; the same link stated in several settings pools.
# Classes: "eligible" (rows passing rules a to d), "low_confidence" (rule b) and
# "not_ready" (rule c or d). Only eligible rows with five or more voting sites get
# a p, and Holm runs across those. Low-confidence rows get an exploratory p for
# the export only; the page never prints it.
CASCADE_POOLED_MIN_SITES <- 5L
CASCADE_POOLED_COLS <- c(
  "unit", "class", "display", "response", "kind", "expected", "lag", "phrase", "drivers",
  "labels", "settings", "confidence", "sites_stated", "sites_measured", "sites_waiting",
  "sites_voting", "went", "against", "abstain", "voting_detrended", "went_detrended",
  "domains", "domains_went", "domain_ties", "p_sign", "p_holm", "family_size", "holds",
  "p_exploratory", "voting_sites", "against_sites", "setting_counts", "why", "priors_version")
cascade_pooled_stated <- function(links, setting_labels = NULL) {
  # A response the table marks not testable (tree growth) is context only: it
  # enters no count, not even as "not ready", and not where it is unmeasured.
  lead <- links[links$role == "lead" & !links$site_row & !links$tier %in% "not_tested" &
                  !links$ineligible_reason %in% "not tested in this release", , drop = FALSE]
  if (!nrow(lead)) return(data.frame())
  lead$kind <- cascade_driver_kind(lead$driver)
  lead$class <- ifelse(lead$vote_eligible, "eligible",
                ifelse(lead$confidence == "low", "low_confidence", "not_ready"))
  lead$unit <- paste(lead$response, lead$kind, lead$expected, lead$lag, sep = "|")
  set_word <- function(id) {
    w <- if (is.null(setting_labels)) NA_character_ else unname(setting_labels[id])
    if (is.na(w)) id else w
  }
  key <- unique(lead[, c("unit", "class")])
  key <- key[order(key$unit, match(key$class, c("eligible", "low_confidence", "not_ready"))), , drop = FALSE]
  rows <- lapply(seq_len(nrow(key)), function(i) {
    d <- lead[lead$unit == key$unit[i] & lead$class == key$class[i], , drop = FALSE]
    d <- d[order(d$site), , drop = FALSE]
    v <- d[!is.na(d$vote) & d$vote != 0L, , drop = FALSE]
    went <- sum(v$vote == 1L); voting <- nrow(v)
    vd <- v[!is.na(v$vote_detrended) & v$vote_detrended != 0L, , drop = FALSE]
    dom <- domain_majority_counts(transform(v, sign_match = v$vote == 1L))
    p_one <- if (voting >= CASCADE_POOLED_MIN_SITES)
      stats::binom.test(went, voting, 0.5, alternative = "greater")$p.value else NA_real_
    # Under each count, the count per setting. A setting with no vote says why:
    # the response is not ready, it is not measured there, or no site has six years.
    by_setting <- vapply(split(d, d$setting), function(s) {
      sv <- s[!is.na(s$vote) & s$vote != 0L, , drop = FALSE]
      word <- set_word(s$setting[1])
      if (nrow(sv)) sprintf("%s %d of %d", word, sum(sv$vote == 1L), nrow(sv))
      else if (all(s$tier == "not_ready")) sprintf("%s not ready", word)
      else if (all(s$tier == "not_measured")) sprintf("%s not measured", word)
      else sprintf("%s none with six years yet", word)
    }, character(1))
    data.frame(
      unit = key$unit[i], class = key$class[i], display = NA_character_,
      response = d$response[1], kind = d$kind[1], expected = d$expected[1], lag = d$lag[1],
      phrase = cascade_unit_phrase(d$response[1], d$kind[1], d$expected[1], d$lag[1], d$label),
      drivers = paste(sort(unique(d$driver)), collapse = ","),
      labels = paste(unique(d$label), collapse = "; "),
      settings = paste(sort(unique(d$setting)), collapse = ","),
      confidence = paste(sort(unique(d$confidence)), collapse = ","),
      sites_stated = nrow(d),
      sites_measured = sum(d$tier != "not_measured"),
      sites_waiting = sum(d$tier == "too_few"),
      sites_voting = voting, went = went, against = voting - went,
      abstain = sum(!is.na(d$vote) & d$vote == 0L),
      voting_detrended = nrow(vd), went_detrended = sum(vd$vote_detrended == 1L),
      domains = dom$domains, domains_went = dom$k_domain, domain_ties = dom$domain_ties,
      p_sign = if (key$class[i] == "eligible") p_one else NA_real_,
      p_holm = NA_real_, family_size = NA_integer_, holds = FALSE,
      p_exploratory = if (key$class[i] == "low_confidence") p_one else NA_real_,
      voting_sites = paste(sprintf("%s (%s)", v$site, v$tier), collapse = ", "),
      against_sites = paste(v$site[v$vote == -1L], collapse = ", "),
      setting_counts = paste(by_setting, collapse = "; "),
      why = if (key$class[i] == "eligible") "" else
        paste(sort(unique(d$ineligible_reason[nzchar(d$ineligible_reason)])), collapse = "; "),
      stringsAsFactors = FALSE)
  })
  out <- do.call(rbind, rows)
  fam <- out$class == "eligible" & out$sites_voting >= CASCADE_POOLED_MIN_SITES
  out$family_size <- as.integer(sum(fam))
  if (any(fam)) out$p_holm[fam] <- stats::p.adjust(out$p_sign[fam], "holm")
  out$display <- ifelse(out$class != "eligible", out$class,
                 ifelse(out$sites_voting >= CASCADE_POOLED_MIN_SITES, "tested",
                 ifelse(out$sites_voting >= 3L, "counted",
                 ifelse(out$sites_voting >= 1L, "named", "waiting"))))
  # "Holds across sites" needs all four: five voting sites, a corrected p under
  # 0.05, a majority with the trend removed and a majority of NEON domains.
  out$holds <- out$display == "tested" & is.finite(out$p_holm) & out$p_holm < 0.05 &
    2L * out$went_detrended > out$voting_detrended & 2L * out$domains_went > out$domains
  out$priors_version <- unique(links$priors_version)[1]
  out <- out[order(match(out$display, c("tested", "counted", "named", "waiting", "low_confidence", "not_ready")),
                   match(out$response, CASCADE_RESPONSES$response), out$kind), CASCADE_POOLED_COLS, drop = FALSE]
  rownames(out) <- NULL
  out
}

# The same count with some response years left out, for the sites that vote in a
# tested unit. A site whose remaining pairs fall under six does not vote. r is
# rounded to two places before its sign is read, as in the main count. No p: this
# is a count beside the verdict (NEON sampled less in 2020 and 2021).
cascade_leave_out_counts <- function(links, pairs, unit, drop_years) {
  lead <- links[links$role == "lead" & !links$site_row & links$vote_eligible, , drop = FALSE]
  lead$unit <- paste(lead$response, cascade_driver_kind(lead$driver), lead$expected, lead$lag, sep = "|")
  lead <- lead[lead$unit == unit & !is.na(lead$vote) & lead$vote != 0L, , drop = FALSE]
  votes <- vapply(seq_len(nrow(lead)), function(i) {
    L <- lead[i, ]
    m <- pairs[pairs$site == L$site & pairs$response == L$response & pairs$role == "lead" &
                 pairs$driver == L$driver & pairs$lag == L$lag &
                 !pairs$response_year %in% drop_years, , drop = FALSE]
    if (nrow(m) < 6L) return(NA_integer_)
    r <- round(suppressWarnings(stats::cor(m$x, m$y)), 2)
    if (!is.finite(r)) return(NA_integer_)
    as.integer(sign(r) * if (identical(L$expected, "-")) -1 else 1)
  }, integer(1))
  list(years = as.integer(drop_years), sites = nrow(lead),
       under_six = sum(is.na(votes)), abstain = sum(votes %in% 0L),
       voting = sum(votes %in% c(-1L, 1L)), went = sum(votes %in% 1L),
       against_sites = paste(lead$site[votes %in% -1L], collapse = ","))
}

# Per response: how many sites have a stated driver, how many have six or more
# pairs, how many went the stated way, and how many state no weather driver.
cascade_response_summary <- function(links, annual) {
  all_sites <- sort(unique(annual$site))
  do.call(rbind, lapply(seq_len(nrow(CASCADE_RESPONSES)), function(i) {
    R <- CASCADE_RESPONSES[i, ]
    d <- links[links$response == R$response, , drop = FALSE]
    lead <- d[d$role == "lead", , drop = FALSE]
    v <- suppressWarnings(as.numeric(annual[[R$signal]]))
    data.frame(response = R$response, measure = R$measure, n_sites = length(all_sites),
               sites_measured = length(unique(annual$site[is.finite(v)])),
               sites_lead = length(unique(lead$site)),
               sites_six = sum(lead$tier %in% c("supported", "suggestive", "no_clear_link", "opposite")),
               sites_went = sum(lead$vote %in% 1L),
               sites_against = sum(lead$vote %in% -1L),
               sites_waiting = sum(lead$tier %in% "too_few"),
               sites_unmeasured = sum(lead$tier %in% "not_measured"),
               sites_not_ready = sum(lead$tier %in% "not_ready"),
               sites_not_tested = sum(lead$tier %in% "not_tested"),
               sites_no_lead = length(setdiff(all_sites, unique(lead$site))),
               sites_none_row = length(unique(d$site[d$role == "none"])),
               stringsAsFactors = FALSE)
  }))
}

# ---- the page's sentences, computed from the bundle tables ----------------------
cascade_fmt_r <- function(r) ifelse(is.finite(r), sprintf("r = %s%.2f", ifelse(r >= 0, "+", "−"), abs(r)), "")
# "p under 0.001", never "p = 0": the smallest p a count or a shuffle can give is not zero.
cascade_fmt_p <- function(p) {
  vapply(p, function(v) if (!is.finite(v)) "p not available"
    else if (v < 0.001) "p under 0.001"
    else paste("p =", formatC(v, format = "f", digits = if (v < 0.1) 3 else 2)), character(1))
}
# From R/climate.R, the suite's climate layer version 2026-12-4 (file of 2026-12-15, md5
# 846fe21e1f6d1747f0d8a24e6c3075b3): climate_nbsp() and its three constants, copied
# byte for byte. The layer is a build input and is never deployed, so the page
# needs its own copy; scripts/test_helpers.R requires it to give the layer's bytes
# on every line stored in data/cascade.rds. It puts a no-break space (U+00A0) on
# each side of the sign (=, <, >, ≤, ≥ or their HTML names) in "r = +0.65" and
# "p < 0.05" and between a number and "°C", so a narrow screen never breaks a statistic from its value. Call it only
# where server.R draws a line on the page: never where lines are stored, and never
# in a download, the report PDF or a table export, which keep plain spaces.
.CLIM_NBSP <- intToUtf8(160L)
.CLIM_STAT_SIGN <- paste0("(=|<|>|", intToUtf8(8804L), "|", intToUtf8(8805L), "|&lt;|&gt;|&le;|&ge;)")
.CLIM_DEG_C <- paste0(intToUtf8(176L), "C")
climate_nbsp <- function(x) {
  if (!is.character(x) || !length(x)) return(x)
  ok <- !is.na(x) & validUTF8(x)
  if (!any(ok)) return(x)
  y <- x[ok]
  Encoding(y)[Encoding(y) == "unknown"] <- "UTF-8"     # source() under LANG=C leaves UTF-8 unmarked
  sp <- paste0("[ ", .CLIM_NBSP, "]")
  y <- gsub(paste0("(?<![[:alnum:]_.])([rp])", sp, .CLIM_STAT_SIGN, sp),
            paste0("\\1", .CLIM_NBSP, "\\2", .CLIM_NBSP), y, perl = TRUE)
  x[ok] <- gsub(paste0("([0-9])", sp, .CLIM_DEG_C), paste0("\\1", .CLIM_NBSP, .CLIM_DEG_C), y, perl = TRUE)
  x
}
cascade_num_word <- function(n) {
  w <- c("no", "one", "two", "three", "four", "five", "six", "seven", "eight", "nine", "ten", "eleven", "twelve")
  if (is.finite(n) && n >= 0 && n <= 12) w[n + 1L] else as.character(n)
}
cascade_join_words <- function(x, last = "and") {
  if (length(x) <= 1L) return(paste(x, collapse = ""))
  paste0(paste(x[-length(x)], collapse = ", "), " ", last, " ", x[length(x)])
}
cascade_cap <- function(x) paste0(toupper(substr(x, 1, 1)), substr(x, 2, nchar(x)))

# One row per site and response: the state of the all-sites grid cell. A site
# and response has exactly one lead row or one "none" row; the state is the lead
# row's tier, or "none". `direction` says which way a lead with six or more
# pairs went against the stated sign. The grid is never sorted or coloured by r.
cascade_site_grid <- function(links) {
  key <- unique(links[, c("site", "response")])
  rows <- lapply(seq_len(nrow(key)), function(i) {
    d <- links[links$site == key$site[i] & links$response == key$response[i], , drop = FALSE]
    lead <- d[d$role == "lead", , drop = FALSE]
    R <- CASCADE_RESPONSES[CASCADE_RESPONSES$response == key$response[i], , drop = FALSE]
    base <- data.frame(site = key$site[i], setting = d$setting[1], response = key$response[i],
                       measure = R$measure, stringsAsFactors = FALSE)
    if (!nrow(lead)) return(cbind(base, data.frame(
      state = "none", direction = "", driver = "", label = "", lag = NA_integer_, n = NA_integer_,
      r = NA_real_, p = NA_real_, confidence = "", vote_eligible = FALSE,
      has_second = any(d$role == "second"), stringsAsFactors = FALSE)))
    L <- lead[1, ]
    cbind(base, data.frame(
      state = L$tier,
      direction = if (is.na(L$vote)) "" else c("other way", "flat", "as stated")[L$vote + 2L],
      driver = L$driver, label = L$label, lag = L$lag, n = L$n, r = L$r, p = L$p,
      confidence = L$confidence, vote_eligible = L$vote_eligible,
      has_second = any(d$role == "second"), stringsAsFactors = FALSE))
  })
  out <- do.call(rbind, rows)
  out <- out[order(out$site, match(out$response, CASCADE_RESPONSES$response)), , drop = FALSE]
  rownames(out) <- NULL
  out
}

# The site's first screen under its climate line: how many of the yearly measures
# have a weather driver stated in advance, then what each group shows. "None
# stated" is a result and gets its own sentence, never a footnote.
cascade_site_summary <- function(grid_site) {
  if (is.null(grid_site) || !nrow(grid_site)) return(character())
  g <- grid_site[order(match(grid_site$response, CASCADE_RESPONSES$response)), , drop = FALSE]
  reg <- CASCADE_RESPONSES[match(g$response, CASCADE_RESPONSES$response), , drop = FALSE]
  total <- nrow(g); stated <- sum(g$state != "none")
  first <- if (!stated) sprintf("No weather driver is stated in advance for any of the %s yearly measures here.",
                                cascade_num_word(total))
    else sprintf("%s of the %s yearly measures here %s a weather driver stated in advance.",
                 cascade_cap(cascade_num_word(stated)), cascade_num_word(total),
                 if (stated == 1L) "has" else "have")
  say <- function(state, one, many) {
    hit <- which(g$state == state)
    if (!length(hit)) return(NULL)
    plural <- length(hit) > 1L || reg$is_plural[hit[1]]
    sprintf(if (plural) many else one, cascade_cap(cascade_join_words(reg$plural[hit])))
  }
  results <- c(
    say("supported", "%s is supported at this site.", "%s are supported at this site."),
    say("suggestive", "%s went the expected way: suggestive, not settled.",
        "%s went the expected way: suggestive, not settled."),
    say("no_clear_link", "%s shows no clear link yet.", "%s show no clear link yet."),
    say("opposite", "%s ran opposite to what was expected.", "%s ran opposite to what was expected."),
    say("too_few", "%s has under six years so far.", "%s have under six years so far."),
    say("not_measured", "%s has no yearly value here.", "%s have no yearly value here."),
    say("not_ready", "%s is not ready to read yet.", "%s are not ready to read yet."),
    if (any(g$state == "not_tested"))
      sprintf("%s %s shown as context and not tested in this release.",
              cascade_join_words(reg$measure[g$state == "not_tested"]),
              if (sum(g$state == "not_tested") > 1L) "are" else "is"))
  none <- which(g$state == "none")
  none_line <- if (length(none) && stated)
    sprintf("No weather driver is stated for %s.", cascade_join_words(reg$plural[none], "or")) else NULL
  c(first, results, none_line)
}

# The network's first screen. Returns a list of sentences by block; the page and
# the tests read the same strings. A low-confidence row never carries a p here.
# A link is written as a finding ("catch rate was higher ... at 10 of 13 sites")
# only where sites are counted. Where nothing can be counted yet it is written as
# the stated expectation ("catch rate higher ..."), never as a result.
cascade_network_lines <- function(pooled, summary, companion = NULL) {
  tier_word <- c(supported = "supported", suggestive = "suggestive", no_clear_link = "no clear link",
                 opposite = "opposite", too_few = "too few years")
  low1 <- function(x) paste0(tolower(substr(x, 1, 1)), substr(x, 2, nchar(x)))
  stated <- function(x) sub(" (was|came) (higher|lower|earlier|later) ", " \\2 ", low1(x))
  site_s <- function(n) ifelse(n == 1L, "site", "sites")
  rows <- function(display) pooled[pooled$display == display, , drop = FALSE]
  tested <- rows("tested")
  tested_lines <- lapply(seq_len(nrow(tested)), function(i) {
    u <- tested[i, ]
    left <- NULL
    cm <- if (!is.null(companion)) Filter(function(x) identical(x$unit, u$unit), companion) else list()
    if (length(cm)) left <- vapply(cm[[1]]$leave_out, function(lo)
      sprintf("%d of %d with %s left out", lo$went, lo$voting,
              cascade_join_words(as.character(lo$years))), character(1))
    family <- sprintf("corrected for %d pooled test%s", u$family_size, if (u$family_size == 1L) "" else "s")
    p_txt <- if (u$family_size == 1L) sprintf("one-sided sign test %s, %s", cascade_fmt_p(u$p_sign), family)
      else sprintf("one-sided sign test %s, and %s %s", cascade_fmt_p(u$p_sign), cascade_fmt_p(u$p_holm), family)
    against <- trimws(strsplit(u$against_sites, ",", fixed = TRUE)[[1]])
    list(unit = u$unit, response = u$response,
      headline = sprintf("%s at %d of %d sites", u$phrase, u$went, u$sites_voting),
      detail = sprintf("with six or more years, in the settings where that link was stated with moderate or strong confidence (%s).",
        paste(c(p_txt, sprintf("%d of %d NEON domains", u$domains_went, u$domains),
                sprintf("%d of %d with the trend removed", u$went_detrended, u$voting_detrended),
                left), collapse = "; ")),
      verdict = if (isTRUE(u$holds)) "Holds across sites: the corrected p is under 0.05, and most sites with the trend removed and most NEON domains go the same way."
        else sprintf("%d of %d sites, not enough to say.", u$went, u$sites_voting),
      against = if (length(against)) sprintf("Went the other way: %s.", cascade_join_words(against)) else NULL,
      waiting = c(
        if (u$sites_waiting > 0L) sprintf("%s more %s under six years.", cascade_cap(cascade_num_word(u$sites_waiting)),
                                          if (u$sites_waiting == 1L) "site has" else "sites have"),
        if (u$sites_stated > u$sites_measured) sprintf("At %s more the Atlas holds no yearly value.",
                                                        cascade_num_word(u$sites_stated - u$sites_measured))),
      by_setting = u$setting_counts)
  })
  counted <- rows("counted")
  named <- rows("named")
  waiting <- rows("waiting")
  low <- rows("low_confidence")
  not_ready <- rows("not_ready")
  # "JORN (suggestive), SRER (no clear link, stated way)": each site with its own result.
  name_sites <- function(x, against) {
    parts <- regmatches(x, gregexpr("[A-Z0-9]{4} \\([a-z_]+\\)", x))[[1]]
    against <- trimws(strsplit(against, ",", fixed = TRUE)[[1]])
    paste(vapply(parts, function(p) {
      site <- substr(p, 1, 4)
      tier <- sub("^.*\\(([a-z_]+)\\)$", "\\1", p)
      word <- if (tier %in% names(tier_word)) tier_word[[tier]] else tier
      if (identical(tier, "no_clear_link"))
        word <- paste0(word, if (site %in% against) ", other way" else ", stated way")
      sprintf("%s (%s)", site, word)
    }, character(1)), collapse = ", ")
  }
  none_parts <- sprintf("%s for %s", ifelse(seq_len(nrow(summary)) == 1L,
                          sprintf("%d of %d sites", summary$sites_no_lead, summary$n_sites),
                          as.character(summary$sites_no_lead)),
                        CASCADE_RESPONSES$plural[match(summary$response, CASCADE_RESPONSES$response)])
  list(
    tested = tested_lines,
    only = if (nrow(tested) == 1L) "It is the only stated link with enough sites to test."
      else if (!nrow(tested)) "No stated link has five voting sites yet, so none is tested." else NULL,
    counted = if (nrow(counted)) sprintf("%s at %d of %d sites", low1(counted$phrase), counted$went, counted$sites_voting) else character(),
    named = if (nrow(named)) vapply(seq_len(nrow(named)), function(i)
      sprintf("%s: %s", stated(named$phrase[i]), name_sites(named$voting_sites[i], named$against_sites[i])),
      character(1)) else character(),
    waiting = if (nrow(waiting)) sprintf("%s: stated at %d %s, none with six years yet", stated(waiting$phrase),
                                          waiting$sites_stated, site_s(waiting$sites_stated)) else character(),
    low = if (nrow(low)) vapply(seq_len(nrow(low)), function(i) {
      u <- low[i, ]
      if (u$sites_voting > 0L) sprintf("%s at %d of %d %s", low1(u$phrase), u$went, u$sites_voting, site_s(u$sites_voting))
      else sprintf("%s: stated at %d %s, none readable yet", stated(u$phrase), u$sites_stated, site_s(u$sites_stated))
    }, character(1)) else character(),
    not_ready = if (nrow(not_ready)) sprintf("%s: stated at %d %s", stated(not_ready$phrase), not_ready$sites_stated,
                                              site_s(not_ready$sites_stated)) else character(),
    # A response the table marks not testable: its stated driver is context only.
    context = {
      ctx <- summary[summary$sites_not_tested > 0L, , drop = FALSE]
      if (nrow(ctx)) sprintf("%s: an expected main driver is stated at %d %s; it is shown as context and not tested in this release",
                             ctx$measure, ctx$sites_lead, site_s(ctx$sites_lead)) else character()
    },
    # "None stated" is a result with its own line, outside every count above.
    none_line = sprintf("No weather driver leads at %s.", cascade_join_words(none_parts)),
    none = sprintf("No weather driver leads for %s at %d of %d sites.",
                   CASCADE_RESPONSES$plural[match(summary$response, CASCADE_RESPONSES$response)],
                   summary$sites_no_lead, summary$n_sites))
}

# The per-site results counted across sites, and beside them how many would come
# out that way by chance alone. One expected main driver per site and measure,
# with six or more year-pairs. A lead's p comes from shuffling the yearly numbers
# and comparing |r|, so it is two-sided: with no link at any site, about 2.5% of
# leads land at p under 0.05 in the stated direction (suggestive or better) and
# as many in the other direction (opposite), and about 0.5% of those with ten or
# more year-pairs land at p under 0.01 in the stated direction (the p supported
# needs; supported also asks for an interval clear of zero and the direction
# with the trend removed, so this is the most chance could give). A lead stated
# with low confidence keeps the tier the layer gave it, capped at suggestive.
CASCADE_CHANCE_SUGGESTIVE <- 0.025
CASCADE_CHANCE_SUPPORTED <- 0.005
# The results the tally counts: a lead with one of these tiers was tested at its site.
CASCADE_TALLY_TIERS <- c("supported", "suggestive", "no_clear_link", "opposite")

# The card's one line for a lead stated with low confidence. Tested (six or more
# year-pairs on a ready, measured response), it is counted in the All sites tally
# like any other lead; tested or not, the layer never lets it read supported
# (climate_evidence_tier()).
cascade_low_confidence_line <- function(tier) {
  if (tier %in% CASCADE_TALLY_TIERS)
    "Stated with low confidence: it is tested at this site and counted in the All sites tally, but it can never read supported."
  else "Stated with low confidence, so it can never read supported."
}

cascade_tier_tally <- function(links) {
  lead <- links[links$role == "lead" & links$tier %in% CASCADE_TALLY_TIERS, , drop = FALSE]
  k <- nrow(lead)
  # Only a lead with ten or more year-pairs that was not stated with low
  # confidence can be supported (climate_evidence_tier()), so the chance count
  # for supported reads those, and where none qualifies the second sentence says
  # why: no record that long yet, or every record that long stated with low
  # confidence. Both are counted here from the links, never written in.
  long <- !is.na(lead$n) & lead$n >= 10L
  n10 <- sum(long)
  k10 <- sum(long & !lead$confidence %in% "low")
  n_of <- function(tier) sum(lead$tier == tier)
  about <- function(x) if (x < 1) "fewer than one" else sprintf("about %d", as.integer(round(x)))
  e05 <- CASCADE_CHANCE_SUGGESTIVE * k; e01 <- CASCADE_CHANCE_SUPPORTED * k10
  hit_word <- if (k10 > 0L) "suggestive or supported" else "suggestive"
  # The same results split by the confidence the expectation was stated with,
  # each group beside what chance alone would give it (2.5% of the group, the
  # same rounding). A group with no lead drops its half of the sentence.
  firm <- !lead$confidence %in% "low"
  hit <- lead$tier %in% c("suggestive", "supported")
  n_firm <- sum(firm); n_low <- sum(!firm)
  hit_firm <- sum(firm & hit); hit_low <- sum(!firm & hit)
  e_firm <- CASCADE_CHANCE_SUGGESTIVE * n_firm; e_low <- CASCADE_CHANCE_SUGGESTIVE * n_low
  reads <- function(x) if (x == 1L) "reads" else "read"
  half_firm <- if (n_firm > 0L)
    sprintf("of the %d stated with moderate or strong confidence, %d %s %s, where %s would by chance",
            n_firm, hit_firm, reads(hit_firm), hit_word, about(e_firm))
  half_low <- if (n_low > 0L) {
    if (n_firm > 0L) sprintf("of the %d stated with low confidence, %d %s, where %s would",
                             n_low, hit_low, if (hit_low == 1L) "does" else "do", about(e_low))
    else sprintf("of the %d stated with low confidence, %d %s suggestive, where %s would by chance",
                 n_low, hit_low, reads(hit_low), about(e_low))
  }
  list(
    leads = k, leads_ten = k10, leads_ten_any = n10,
    supported = n_of("supported"), suggestive = n_of("suggestive"),
    no_clear_link = n_of("no_clear_link"), opposite = n_of("opposite"),
    expected_suggestive = e05, expected_opposite = e05, expected_supported = e01,
    leads_firm = n_firm, leads_low = n_low, suggestive_firm = hit_firm, suggestive_low = hit_low,
    expected_firm = e_firm, expected_low = e_low,
    tally = sprintf("Of the %d expected main %s with six or more year-pairs at %s site, %d %s supported, %d suggestive, %d %s no clear link and %d %s opposite to what was expected.",
                    k, if (k == 1L) "driver" else "drivers", if (k == 1L) "its" else "their",
                    n_of("supported"), if (n_of("supported") == 1L) "is" else "are",
                    n_of("suggestive"), n_of("no_clear_link"),
                    if (n_of("no_clear_link") == 1L) "shows" else "show",
                    n_of("opposite"), if (n_of("opposite") == 1L) "runs" else "run"),
    # Three sentences beside the tally: what chance alone would give, the same
    # split by stated confidence, then what supported needs and how many could
    # reach it, or why none can.
    chance = if (k == 0L) "" else
      sprintf("By chance alone, with no link at any site, %s of these %d would read %s and %s opposite.",
              about(e05), k, hit_word, about(e05)),
    split_line = if (k == 0L) "" else paste0(cascade_cap(paste(c(half_firm, half_low), collapse = "; ")), "."),
    supported_line = if (k == 0L) "" else if (k10 > 0L)
      sprintf("Supported needs ten or more year-pairs and an expectation stated with moderate or strong confidence; %d of these %d %s, and by chance alone %s would read supported.",
              k10, k, if (k10 == 1L) "qualifies" else "qualify", about(e01))
    else if (n10 > 0L)
      sprintf("None can read supported: that needs ten or more year-pairs and an expectation stated with moderate or strong confidence, and %s with ten or more year-pairs %s stated with low confidence.",
              if (n10 == 1L) "the one of these" else sprintf("all %d of these", n10), if (n10 == 1L) "was" else "were")
    else "None can read supported yet: that needs ten or more year-pairs, and none of these has that many.")
}

# The sentences beside the tally as one paragraph, in order, for the page and the
# download header.
cascade_tally_chance_text <- function(tt) {
  s <- c(tt$chance, tt$split_line, tt$supported_line)
  paste(s[nzchar(s)], collapse = " ")
}

# which measurement layers have any data at a site
layers_present <- function(ann_site, signals) {
  vapply(c("climate","phenology","producer","consumer"), function(L) {
    ks <- signals$key[signals$layer == L]; any(vapply(ks, function(k) any(is.finite(ann_site[[k]])), logical(1)))
  }, logical(1))
}

# Where to put each point's text label so labels of close points do not sit on
# top of each other. x and y are the plotted values; a label is about `w` of the
# x range wide and `h` of the y range tall. Each point takes the first of top,
# bottom, right, left whose label box clears every label already placed and
# every other point; with no clear side it keeps the one with the least overlap.
# from NEON-Small-Mammal-Tracker-App@c3c4b6e R/helpers.R
label_positions <- function(x, y, w = 0.13, h = 0.09) {
  n <- length(x); if (!n) return(character(0))
  nx <- (x - min(x)) / max(diff(range(x)), 1e-9); ny <- (y - min(y)) / max(diff(range(y)), 1e-9)
  side <- c("top center", "bottom center", "middle right", "middle left")
  off <- list(c(0, h), c(0, -h), c(w / 2 + 0.03, 0), c(-w / 2 - 0.03, 0))
  # a label's text is a little shorter than the step that lifts it off its point
  th <- 0.8 * h
  hit <- function(cx, cy, bx, by, bw = w, bh = th) abs(cx - bx) < (w + bw) / 2 & abs(cy - by) < (th + bh) / 2
  out <- character(n); lx <- ly <- rep(NA_real_, n)
  for (i in order(-ny, nx)) {
    cost <- vapply(seq_along(side), function(k) {
      cx <- nx[i] + off[[k]][1]; cy <- ny[i] + off[[k]][2]
      placed <- which(!is.na(lx))
      sum(hit(cx, cy, lx[placed], ly[placed])) + sum(hit(cx, cy, nx[-i], ny[-i], 0.03, 0.05)) +
        (cx < -0.02 || cx > 1.02) + 0.01 * (k - 1)
    }, numeric(1))
    k <- which.min(cost); out[i] <- side[k]; lx[i] <- nx[i] + off[[k]][1]; ly[i] <- ny[i] + off[[k]][2]
  }
  out
}

# Tidy z-scored long frame for the ladder (one layer), only signals with three or
# more finite years. `keys` overrides the signal table's ladder flag: the weather
# strip shows the windows stated for the site's climate setting, main driver first.
ladder_layer <- function(ann_site, signals, layer, keys = NULL) {
  lad <- if ("ladder" %in% names(signals)) signals$ladder %in% TRUE else rep(TRUE, nrow(signals))
  ks <- if (is.null(keys)) signals$key[signals$layer == layer & lad]
        else keys[keys %in% signals$key[signals$layer == layer] & keys %in% names(ann_site)]
  out <- lapply(ks, function(k) {
    # need >=3 finite years: a z-score of exactly 2 points is always {-0.71,+0.71}
    # regardless of the values — a meaningless straight line on the ladder.
    v <- ann_site[[k]]; if (sum(is.finite(v)) < 3) return(NULL)
    data.frame(year = ann_site$year, key = k,
               label = signals$label[signals$key == k],
               raw = v, z = zscore(v), stringsAsFactors = FALSE)
  })
  do.call(rbind, Filter(Negate(is.null), out))
}

# Thin years of the signals drawn in one ladder layer: years the product app marks too
# thinly sampled to enter any test. They are drawn on the same scale as the signal's
# other years (the mean and standard deviation of the years that do enter the tests)
# and never tested. `dd` is the ladder_layer() frame for the layer and `long` is
# annual_long; a thin year the app gives no value for has nothing to draw.
ladder_thin <- function(long, site, dd) {
  if (is.null(long) || !nrow(long) || is.null(dd) || !nrow(dd)) return(NULL)
  out <- lapply(unique(dd$key), function(k) {
    t <- long[long$site == site & long$key == k & long$thin & is.finite(long$value), , drop = FALSE]
    if (!nrow(t)) return(NULL)
    v <- dd$raw[dd$key == k]
    m <- mean(v, na.rm = TRUE); s <- stats::sd(v, na.rm = TRUE)
    if (!is.finite(s) || s == 0) return(NULL)
    data.frame(year = t$year, key = k, label = dd$label[dd$key == k][1], raw = t$value,
               z = (t$value - m) / s, effort = t$effort, effort_unit = t$effort_unit,
               note = t$note, stringsAsFactors = FALSE)
  })
  out <- Filter(Negate(is.null), out)
  if (length(out)) do.call(rbind, out) else NULL
}

# Why a site's rarefied beetle richness is blank in every year, read from the Ground
# Beetle feed's own notes in annual_long ("16 species-level individuals, under the 50
# needed to rarefy"). One line for the site's annual CSV when every row at the site
# has no value and each note gives that count; NULL when the site holds a value in
# any year, has no row, or a note gives another reason.
BEETLE_RAREFY_NOTE <- "([0-9][0-9,]*) species-level individuals, under the ([0-9][0-9,]*) needed to rarefy"
beetle_richness_blank_line <- function(long, site) {
  if (is.null(long) || !nrow(long)) return(NULL)
  r <- long[long$site %in% site & long$key %in% "beetle_richness", , drop = FALSE]
  if (!nrow(r) || any(is.finite(r$value))) return(NULL)
  hit <- regmatches(r$note, regexec(BEETLE_RAREFY_NOTE, r$note))
  if (any(lengths(hit) != 3L)) return(NULL)
  named <- as.integer(gsub(",", "", vapply(hit, `[`, "", 2L), fixed = TRUE))
  needs <- unique(as.integer(gsub(",", "", vapply(hit, `[`, "", 3L), fixed = TRUE)))
  if (anyNA(named) || length(needs) != 1L || is.na(needs)) return(NULL)
  sprintf("Too few ground beetles were caught to compare species: at most %s named to species in a year, and the measure needs %s.",
          format(max(named), big.mark = ",", trim = TRUE), format(needs, big.mark = ",", trim = TRUE))
}

# Visual measurement-layer hues: weather sky, phenology lime, plants green,
# animals coral. The order is a co-display, not an inferred pathway.
LAYER_META <- list(
  climate   = list(title = "WEATHER",          icon = "cloud-rain", col = "#43b8e8"),
  phenology = list(title = "GREEN-UP TIMING",  icon = "flower2",    col = "#9bd24a"),
  producer  = list(title = "PLANT OBSERVATIONS", icon = "tree",      col = "#5fb56a"),
  consumer  = list(title = "ANIMAL OBSERVATIONS", icon = "bug",      col = "#fb8a7e"))
# Evidence tiers from climate_evidence_tier() plus the five states that carry no
# number. The empty states never share one colour: "none" is a result (no
# weather driver is stated), "too_few" is waiting, "not_measured" means no
# records here, "not_ready" means the number is not yet the measure the row is
# written for (no response is held this way today; the key stays for a future
# hold), and "not_tested" is a response the table marks not testable in this
# release (tree growth): its stated driver is shown as context, with no r and
# no vote.
TIER_META <- list(
  supported     = list(lab = "Supported at this site",      col = "#2dd4bf", text_col = "#0b6f68", ink = "#063b35", icon = "check-circle-fill"),
  suggestive    = list(lab = "Suggestive, not settled",     col = "#e0b43a", text_col = "#755900", ink = "#2e2406", icon = "dash-circle-fill"),
  no_clear_link = list(lab = "No clear link",               col = "#9aa5b4", text_col = "#4f5d70", ink = "#1d2733", icon = "dash-circle"),
  opposite      = list(lab = "Opposite to expected",        col = "#fb8a7e", text_col = "#a6332b", ink = "#3a0e08", icon = "x-circle-fill"),
  too_few       = list(lab = "Too few years (under 6)",     col = "#4a5d78", text_col = "#4a5d78", ink = "#ffffff", icon = "hourglass-split"),
  none          = list(lab = "No weather driver stated",    col = "#8f7fd6", text_col = "#5a49a8", ink = "#ffffff", icon = "info-circle"),
  not_measured  = list(lab = "Not measured here",           col = "#e6e9ee", text_col = "#5d6b79", ink = "#3b4652", icon = "slash-circle"),
  not_ready     = list(lab = "Not ready",                   col = "#b8875a", text_col = "#7a4f24", ink = "#ffffff", icon = "tools"),
  not_tested    = list(lab = "Not tested in this release",  col = "#6aa48f", text_col = "#2f6655", ink = "#ffffff", icon = "eye"))

# ===========================================================================
# QC-flag panel (the suite gold standard, §7) — ranked "VERIFY, not wrong"
# data-quality flags for ONE site's cascade slice. Returns list(flags, sets):
#   flags = ranked list (high > warn > info) each with key/level/title/n/detail,
#   sets  = the EXACT offending rows behind each flag (key -> data.frame), so the
#           UI can expand a chip to the records that earned it.
# Every flag is a thing to LOOK AT, never a thing that's "broken": the choices
# behind them (the connected recurrent-species green-up gate, the six-pair rule
# for a stated link, the "not ready" hold on a number that is not yet per unit of
# effort) are deliberate; this panel shows where they bit.
# Computed entirely from the bundle (annual rows + cached links), no recompute.
cascade_qc <- function(ann_site, links_site, signals = NULL, site = NULL) {
  flags <- list(); sets <- list()
  add <- function(key, level, title, detail, set = NULL) {
    n <- if (is.null(set)) 0L else nrow(set)
    flags[[length(flags) + 1L]] <<- list(key = key, level = level, title = title,
                                         detail = detail, n = n)
    if (!is.null(set) && nrow(set)) sets[[key]] <<- set
  }
  a <- if (is.null(ann_site)) data.frame() else ann_site
  lk <- if (is.null(links_site)) data.frame() else links_site

  # (1) Weather comes from Daymet (data/climate.rds), which has every month for
  # every site from 1991 to 2025, so there is no weather-gap flag. A year with a
  # biological signal after the last Daymet year cannot enter a link.
  if (nrow(a) && "temp" %in% names(a)) {
    bio_keys <- intersect(c("greenup_doy", "plant_richness", "mammal_cpue", "bird_index",
                            "mosq_activity", "beetle_activity"), names(a))
    has_bio  <- if (length(bio_keys)) rowSums(!is.na(a[, bio_keys, drop = FALSE])) > 0 else rep(FALSE, nrow(a))
    gap <- a[has_bio & is.na(a$temp), intersect(c("year", bio_keys), names(a)), drop = FALSE]
    if (nrow(gap))
      add("weather_after_record", "info", "Years after the weather record ends",
          paste0(nrow(gap), " year", if (nrow(gap) == 1) "" else "s",
                 " with a biological signal fall after the last Daymet year, so they cannot enter a link yet."),
          gap)
  }

  # (2) Phenology audit — the annual index needs >=2 resolved recurrent species,
  # each species-year needs >=3 uncensored individuals, each species must recur in
  # >=3 eligible years, and the retained incidence panel must be connected. The
  # annual contributor gate is therefore >=6. Left-censored records are screened
  # out, not interval-censored-modelled.
  if (nrow(a) && "greenup_doy" %in% names(a)) {
    gu <- a[is.finite(a$greenup_doy), , drop = FALSE]
    if (!nrow(gu)) {
      add("greenup_absent", "info", "No usable green-up years",
          "No annual green-up index passes the current left-censor screen, resolved/recurrent-species support, and connected-panel rules at this site. That is missing usable evidence, not a clean phenology record.")
    } else if (nrow(gu) < 6) {
      show <- intersect(c("year","greenup_doy","greenup_n_individuals",
                          "greenup_n_species"), names(gu))
      add("greenup_thin", "info", "Green-up rests on a short phenology record",
          paste0("Only ", nrow(gu), " year", if (nrow(gu) == 1) "" else "s",
                 " of green-up here. Every emitted year has >=2 recurrent resolved species and >=3 non-left-censored individuals per species-year (minimum 6 contributors) in the selected connected panel. With few years, a species-year shift can still move the index; read it as an index, not a precise observed onset day. Tap to see the years."),
          gu[, show, drop = FALSE])
    }

    if (all(c("greenup_n_onsets", "greenup_n_left_censored") %in% names(a))) {
      candidate <- a[is.finite(a$greenup_n_onsets) & a$greenup_n_onsets > 0, , drop = FALSE]
      if (nrow(candidate)) {
        candidate$censor_share <- candidate$greenup_n_left_censored /
          candidate$greenup_n_onsets
        censored <- candidate[is.finite(candidate$greenup_n_left_censored) &
                                candidate$greenup_n_left_censored > 0, , drop = FALSE]
        if (nrow(censored)) {
          level <- if (any(censored$censor_share >= 0.5, na.rm = TRUE)) "warn" else "info"
          show <- intersect(c("year", "greenup_n_onsets", "greenup_n_left_censored",
                              "censor_share"), names(censored))
          add("greenup_censor_burden", level,
              "Left-censored green-up candidates were excluded",
              paste0(sum(censored$greenup_n_left_censored), " candidate individual-year",
                     if (sum(censored$greenup_n_left_censored) == 1) " was" else "s were",
                     " already active at the first visit across ", nrow(censored), " year",
                     if (nrow(censored) == 1) "" else "s",
                     ". Exclusion is not an interval-censored model and can select which plants/years contribute based on visit timing and cadence. Inspect the annual shares before treating the retained index as cadence-neutral."),
              censored[, show, drop = FALSE])
        }
      }
    }

    if (all(c("greenup_n_onsets", "greenup_n_taxon_excluded") %in% names(a))) {
      candidate <- a[is.finite(a$greenup_n_onsets) & a$greenup_n_onsets > 0, , drop = FALSE]
      if (nrow(candidate)) {
        candidate$composition_exclusion_share <- candidate$greenup_n_taxon_excluded /
          candidate$greenup_n_onsets
        excluded <- candidate[is.finite(candidate$greenup_n_taxon_excluded) &
                                candidate$greenup_n_taxon_excluded > 0, , drop = FALSE]
        if (nrow(excluded)) {
          level <- if (any(excluded$composition_exclusion_share >= 0.5, na.rm = TRUE)) "warn" else "info"
          show <- intersect(c("year", "greenup_n_onsets", "greenup_n_taxon_excluded",
                              "greenup_n_individuals", "greenup_n_species",
                              "composition_exclusion_share"), names(excluded))
          add("greenup_composition_exclusions", level,
              "Green-up candidates were removed by composition/support rules",
              paste0(sum(excluded$greenup_n_taxon_excluded), " uncensored candidate individual-year",
                     if (sum(excluded$greenup_n_taxon_excluded) == 1) " was" else "s were",
                     " excluded across ", nrow(excluded), " year",
                     if (nrow(excluded) == 1) "" else "s",
                     " because identity, species-year n, recurrence, or connected-panel requirements were not met. This stabilizes composition but changes the contributing population; inspect the exclusions rather than reading them as random missingness."),
              excluded[, show, drop = FALSE])
        }
      }
    }

    width_cols <- c("greenup_onset_interval_median_days",
                    "greenup_onset_interval_p90_days",
                    "greenup_onset_interval_max_days")
    if (all(width_cols %in% names(a))) {
      typical_wide <- a[is.finite(a$greenup_onset_interval_median_days) &
                          a$greenup_onset_interval_median_days > 14, , drop = FALSE]
      if (nrow(typical_wide)) {
        show <- intersect(c("year", "greenup_doy", "greenup_n_individuals", width_cols),
                          names(typical_wide))
        add("greenup_wide_typical_intervals", "warn",
            "Typical contributor onset intervals exceed 14 days",
            paste0(nrow(typical_wide), " year", if (nrow(typical_wide) == 1) " has" else "s have",
                   " a median last-no to first-yes interval wider than 14 days among final contributors. The annual timing index uses interval midpoints, so a broad typical interval indicates visit-cadence uncertainty even when no single contributor is exceptionally wide."),
            typical_wide[, show, drop = FALSE])
      }
      wide <- a[is.finite(a$greenup_onset_interval_max_days) &
                  a$greenup_onset_interval_max_days > 30, , drop = FALSE]
      if (nrow(wide)) {
        show <- intersect(c("year", "greenup_doy", "greenup_n_individuals", width_cols),
                          names(wide))
        add("greenup_wide_intervals", "warn",
            "Some contributing onset intervals exceed 30 days",
            paste0(nrow(wide), " year", if (nrow(wide) == 1) " has" else "s have",
                   " at least one final contributor whose last-no to first-yes interval exceeds 30 days. The index uses interval midpoints; these annual median/p90/max widths expose cadence uncertainty and are not confidence intervals for the annual index."),
            wide[, show, drop = FALSE])
      }
      # NEON changed phenology sampling during the record (DP1.10055.001 change
      # log: COVID-reduced sampling 2020-03-23 to 2021-12-31, gradient sites cut
      # to one observation a week from 2024-08-09, observations at core sites
      # only from 2026-01-28). A step of 3 days or more in the median onset-interval
      # width between consecutive calendar years marks a likely cadence change.
      wy <- suppressWarnings(as.integer(a$year))
      ww <- suppressWarnings(as.numeric(a$greenup_onset_interval_median_days))
      wo <- which(is.finite(wy) & is.finite(ww))
      wo <- wo[order(wy[wo])]
      wy <- wy[wo]
      ww <- ww[wo]
      step <- if (length(wy) >= 2L) which(diff(wy) == 1L & abs(diff(ww)) >= 3) else integer()
      if (length(step)) {
        jump <- data.frame(year = wy[step + 1L], previous_year = wy[step],
                           median_width_days = ww[step + 1L],
                           previous_median_width_days = ww[step],
                           change_days = ww[step + 1L] - ww[step])
        add("greenup_interval_width_jump", "warn",
            "Typical onset-interval width jumps between years",
            paste0(length(step), " year", if (length(step) == 1L) " differs" else "s differ",
                   " from the year before by 3 days or more in the median last-no to first-yes interval width. NEON changed phenology sampling during the record (fewer visits in 2020 and 2021, one observation a week at gradient sites from August 2024, core sites only from 2026), so a step like this usually marks a change in visit cadence, which can move the timing index by itself."),
            jump)
      }
    }
  }

  # (3) Stated links that cannot be read yet. A lead under six year-pairs shows
  # no correlation anywhere; list them so the gap reads as waiting, not as no link.
  if (nrow(lk) && all(c("role", "tier", "n") %in% names(lk))) {
    few <- lk[lk$role == "lead" & lk$tier %in% "too_few", , drop = FALSE]
    if (nrow(few)) {
      show <- intersect(c("response", "label", "lag", "n", "confidence"), names(few))
      add("lead_too_few", "info", "Stated drivers with under six year-pairs",
          paste0(nrow(few), " stated main driver", if (nrow(few) == 1) " has" else "s have",
                 " fewer than six year-pairs here, so no correlation is shown for ",
                 if (nrow(few) == 1) "it" else "them", ". Six are needed."),
          few[, show, drop = FALSE])
    }
    nr <- lk[lk$role == "lead" & lk$tier %in% "not_ready", , drop = FALSE]
    if (nrow(nr)) {
      show <- intersect(c("response", "label", "lag", "n"), names(nr))
      add("lead_not_ready", "info", "Stated drivers whose yearly number is not ready",
          paste0(nrow(nr), " stated main driver", if (nrow(nr) == 1) " pairs" else "s pair",
                 " with a yearly number that is not yet the measure the row is written for, so no result is shown."),
          nr[, show, drop = FALSE])
    }
  }

  # (4) WARN: an unusually high or low year for this site. Within-site robust z
  # on log1p(index) for the mosquito and beetle activity indices (the mammal catch
  # index, a difference that goes negative, and green-up DOY on their own scale):
  # z = (x - median) / s with s = max(MAD, IQR/1.349, resolution/2), where the
  # resolution is the smallest gap between distinct site values, so ties and
  # coarse values cannot shrink s to zero. |z| > 3.5 flags the year for a check
  # against its effort (and its total, where the Atlas holds one). A site needs >=5 finite years for the screen.
  outlier_specs <- list(
    mosq_activity = list(total = NA_character_, effort = "mosq_activity_effort", log = TRUE),
    beetle_activity = list(total = NA_character_, effort = "beetle_activity_effort", log = TRUE),
    # The catch index is a difference from the site's usual and goes negative, so it is
    # screened on its own scale, not on log1p.
    mammal_cpue = list(total = NA_character_, effort = "mammal_cpue_effort", log = FALSE),
    greenup_doy = list(total = "greenup_n_individuals", effort = "greenup_n_onsets", log = FALSE))
  enters_link <- function(key, yr) {
    if (!nrow(lk) || !all(c("signal", "years", "n") %in% names(lk))) return(FALSE)
    rows <- lk[lk$signal == key & is.finite(lk$n) & lk$n >= 6 &
                 !lk$tier %in% c("not_ready", "not_measured", "too_few", "not_tested"), , drop = FALSE]
    any(vapply(strsplit(rows$years, ",", fixed = TRUE), function(v) yr %in% as.integer(v), logical(1)))
  }
  outlier_rows <- do.call(rbind, lapply(names(outlier_specs), function(key) {
    spec <- outlier_specs[[key]]
    if (!key %in% names(a)) return(NULL)
    x <- suppressWarnings(as.numeric(a[[key]]))
    v <- if (isTRUE(spec$log)) log1p(x) else x
    fin <- is.finite(v)
    if (sum(fin) < 5L) return(NULL)
    gaps <- diff(sort(unique(v[fin])))
    resolution <- if (length(gaps)) min(gaps) else 0
    spread <- max(stats::mad(v[fin]), stats::IQR(v[fin]) / 1.349, resolution / 2)
    if (!is.finite(spread) || spread <= 0) return(NULL)
    z <- (v - stats::median(v[fin])) / spread
    hit <- which(fin & abs(z) > 3.5)
    if (!length(hit)) return(NULL)
    num <- function(col) if (col %in% names(a)) suppressWarnings(as.numeric(a[[col]][hit])) else rep(NA_real_, length(hit))
    site_id <- if ("site" %in% names(a)) as.character(a$site[hit]) else rep(site %||% NA_character_, length(hit))
    data.frame(site = site_id, year = a$year[hit], index = key, value = x[hit],
               robust_z = z[hit], total = num(spec$total), effort = num(spec$effort),
               enters_link = vapply(a$year[hit], function(y) enters_link(key, y), logical(1)),
               stringsAsFactors = FALSE)
  }))
  if (!is.null(outlier_rows) && nrow(outlier_rows))
    add("unusual_year", "warn", "Unusually high or low year for this site",
        paste0(nrow(outlier_rows), " site-year value", if (nrow(outlier_rows) == 1L) " sits" else "s sit",
               " more than 3.5 robust spreads from this site's typical value (mosquito and beetle activity on a log scale, the small-mammal catch index and green-up timing on their own scale). A real boom or bust and a sampling or entry problem look the same here, so check the effort column (and the total, where there is one). The enters_link column shows whether the year is used in any link."),
        outlier_rows)

  # rank high > warn > info (the gold-standard order); clean path = a green reassurance
  if (!length(flags)) {
    return(list(flags = list(list(key = "clean", level = "clean",
      title = "No data-quality flags at this site",
      detail = "No implemented QC rule fired for the available records. This does not guarantee that every product or link has usable support; inspect the coverage and codebook alongside this panel.", n = 0L)),
      sets = list()))
  }
  ord <- order(match(vapply(flags, `[[`, character(1), "level"), c("high","warn","info","clean")))
  list(flags = flags[ord], sets = sets)
}

# flat one-row-per-flag QC report for CSV export (the <entity>_qc_report() analog)
cascade_qc_report <- function(ann_site, links_site, signals = NULL, site = NULL) {
  q <- cascade_qc(ann_site, links_site, signals, site)
  do.call(rbind, lapply(q$flags, function(f) data.frame(
    site = site %||% NA_character_, level = f$level, flag = f$title,
    n_rows = f$n, detail = f$detail, stringsAsFactors = FALSE)))
}
