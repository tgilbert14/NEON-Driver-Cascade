# Reviewed, build-only readers for the nine sibling products. Small mammals, plants,
# birds, mosquitoes, tree growth, water chemistry and aquatic invertebrates arrive as each
# app's own feed (below); phenology and ground beetles keep adapters until the Atlas
# switches to their feeds, and the vegetation stand context still reads the per-site
# bundles. The cascade treats sibling repositories as data inputs only: it never sources
# or executes code from them.

GREENUP <- c("Breaking leaf buds", "Initial growth", "Emerging needles",
             "Breaking needle buds")

# ---------------------------------------------------------------------------
# Feeds (contract neon-annual-signals-v1)
#
# Small mammals, plants, birds and mosquitoes reach the Atlas as the yearly
# numbers each product app publishes in its own data/annual_signals.rds, read
# at a recorded commit. The Atlas does not recompute a product's number. A feed
# that is missing or fails this contract stops the build; there is no run-time
# fallback to an older reader. Vegetation's feed (tree growth) joins as context:
# its response is not tested in this release. Water chemistry and aquatic
# invertebrates are read at NEON's aquatic sites, whose codes differ from the
# terrestrial ones; they are shown as context and are never paired with a
# terrestrial site. Phenology and ground beetles keep their adapters below.
# ---------------------------------------------------------------------------
CASCADE_FEED_CONTRACT <- "neon-annual-signals-v1"
CASCADE_FEED_FILE <- "data/annual_signals.rds"
CASCADE_FEED_COLUMNS <- c(
  site = "character", year = "integer", signal = "character", value = "numeric",
  unit = "character", effort = "numeric", effort_unit = "character",
  thin = "logical", note = "character")
# Attributes the contract names. Plant Diversity and My Little Inverts add
# survey_month (the usual month of the survey bout the feed uses, named by site).
CASCADE_FEED_ATTRS <- c("contract", "product", "release", "data_through",
                        "thin_rule", "signals")
CASCADE_FEED_ATTRS_EXTRA <- list(plant = "survey_month", inv = "survey_month")
CASCADE_FEED_PRODUCTS <- c(mammal = "DP1.10072.001", plant = "DP1.10058.001",
                           bird = "DP1.10003.001", mosq = "DP1.10043.001",
                           beetle = "DP1.10022.001", veg = "DP1.10098.001",
                           water = "DP1.20093.001", inv = "DP1.20120.001")
# Vegetation reads its feed and, for the per-site stand context, its site bundles.
CASCADE_FEED_AND_SITES <- "veg"
# Products measured at NEON's aquatic sites. Their feeds never join the terrestrial
# analysis table; the Atlas shows them as context at their own sites.
CASCADE_AQUATIC_PRODUCTS <- c("water", "inv")
# One row per feed signal the Atlas reads. key is the Atlas's own column name;
# response is the row of CASCADE_RESPONSES it is tested as (blank when it is not
# a response; an aquatic response is a row of CASCADE_AQUATIC_RESPONSES); wide is
# TRUE for a column of the analysis table (thin years are NA there), FALSE for a
# signal kept only in annual_long or, for an aquatic product, in the aquatic part;
# required stops the build when the feed lacks it; unit_by_site is TRUE only where
# the unit itself names a number fixed per site. label, layer, unit and higher_is
# are the Atlas's short display text; the feed's own unit string is kept beside it.
CASCADE_FEED_REGISTRY <- data.frame(
  product = c("mammal", "mammal", "plant", "plant", "bird", "bird",
              "mosq", "mosq", "mosq", "mosq", "beetle", "beetle", "veg",
              "water", "water", "inv", "inv"),
  feed_signal = c("mammal_cpue", "mammal_cpue_pooled", "plant_richness_m2",
                  "plant_intro_pct", "bird_index", "bird_richness_rare",
                  "mosq_activity_night", "mosq_activity_pooled",
                  "mosq_richness_rare", "mosq_culex_share",
                  "beetle_activity", "beetle_richness_rare", "veg_dbh_increment",
                  "swc_spc", "swc_doc", "inv_density", "inv_ept_share"),
  key = c("mammal_cpue", "mammal_cpue_pooled", "plant_richness",
          "plant_intro_pct", "bird_index", "bird_richness",
          "mosq_activity", "mosq_activity_pooled", "mosq_richness", "mosq_culex",
          "beetle_activity", "beetle_richness",
          "veg_dbh_increment", "swc_spc", "swc_doc", "inv_density", "inv_ept_share"),
  response = c("mammal_cpue", "", "plant_richness_m2", "plant_intro_pct",
               "bird_index", "", "mosq_activity", "", "", "",
               "beetle_activity", "", "veg_dbh_increment",
               "swc_spc", "swc_doc", "inv_density", "inv_ept_share"),
  wide = c(TRUE, FALSE, TRUE, TRUE, TRUE, TRUE, TRUE, FALSE, TRUE, TRUE,
           TRUE, TRUE, TRUE, FALSE, FALSE, FALSE, FALSE),
  ladder = c(TRUE, FALSE, TRUE, TRUE, TRUE, TRUE, TRUE, FALSE, FALSE, FALSE,
             TRUE, FALSE, TRUE, FALSE, FALSE, FALSE, FALSE),
  required = c(TRUE, FALSE, TRUE, TRUE, TRUE, TRUE, TRUE, FALSE, TRUE, TRUE,
               TRUE, TRUE, TRUE, TRUE, TRUE, TRUE, TRUE),
  unit_by_site = c(FALSE, FALSE, FALSE, FALSE, FALSE, TRUE,
                   FALSE, FALSE, TRUE, FALSE, FALSE, FALSE, FALSE,
                   FALSE, FALSE, FALSE, FALSE),
  label = c("Small-mammal catch index", "Small-mammal catch rate, pooled",
            "Plant species per 1 m² quadrat", "Introduced plant cover",
            "Bird detection index", "Bird richness (rarefied)",
            "Mosquito activity", "Mosquito activity, day and night",
            "Mosquito richness (rarefied)", "Culex share (WNV group)",
            "Ground-beetle activity", "Ground-beetle richness (rarefied)",
            "Tree diameter growth", "Specific conductance (water year)",
            "Dissolved organic carbon (water year)", "Invertebrate collection density",
            "EPT share"),
  layer = c("consumer", "consumer", "producer", "producer", "consumer",
            "consumer", "consumer", "consumer", "consumer", "consumer",
            "consumer", "consumer", "producer",
            "aquatic", "aquatic", "aquatic", "aquatic"),
  unit = c("CPUE anomaly", "per 100 TN", "species per m²", "% cover",
           "birds/count", "species (rarefied)", "per 24 trap-hr",
           "per 24 trap-hr", "species (rarefied)", "% of catch",
           "beetles caught per 100 trap-nights",
           "expected species in 50 beetles named to species", "cm per year",
           "µS/cm", "mg/L", "log10 per m², from usual", "points, from usual"),
  higher_is = c("more rodents than usual for the sampled months", "more rodents",
                "more diverse", "more invaded", "more birds", "more species",
                "more mosquitoes", "more mosquitoes", "more species", "more Culex",
                "more beetles caught per trap-night", "more species among 50 beetles",
                "faster growth", "more dissolved ions", "more organic carbon",
                "denser than usual", "more mayflies, stoneflies and caddisflies"),
  stringsAsFactors = FALSE)
if (anyDuplicated(CASCADE_FEED_REGISTRY$key) ||
    anyDuplicated(CASCADE_FEED_REGISTRY[c("product", "feed_signal")]) ||
    !all(CASCADE_FEED_REGISTRY$product %in% names(CASCADE_FEED_PRODUCTS)) ||
    !all(CASCADE_FEED_AND_SITES %in% names(CASCADE_FEED_PRODUCTS)) ||
    !all(CASCADE_AQUATIC_PRODUCTS %in% names(CASCADE_FEED_PRODUCTS)) ||
    any(CASCADE_FEED_REGISTRY$wide[CASCADE_FEED_REGISTRY$product %in% CASCADE_AQUATIC_PRODUCTS]))
  stop("the feed registry repeats a key, names an unknown product, or widens an aquatic signal", call. = FALSE)

# A feed's text is UTF-8 on disk. A reader running under another locale sees it
# without an encoding mark, which breaks sorting; mark it, and let the validator
# refuse bytes that are not valid UTF-8.
.cascade_feed_mark_utf8 <- function(x) {
  if (is.character(x)) {
    unmarked <- !is.na(x) & Encoding(x) == "unknown"
    Encoding(x)[unmarked] <- "UTF-8"
  }
  x
}
cascade_feed_mark_utf8 <- function(x) {
  x[] <- lapply(x, .cascade_feed_mark_utf8)
  for (a in setdiff(names(attributes(x)), c("names", "class", "row.names")))
    attr(x, a) <- .cascade_feed_mark_utf8(attr(x, a))
  x
}

.cascade_feed_text <- function(x)
  is.character(x) && length(x) == 1L && !is.na(x) && nzchar(trimws(x))

# Every way a feed can fail the contract, as plain sentences (none = valid).
cascade_feed_problems <- function(x, product,
                                  registry = CASCADE_FEED_REGISTRY) {
  if (!is.character(product) || length(product) != 1L ||
      !product %in% names(CASCADE_FEED_PRODUCTS))
    return(sprintf("'%s' is not a product that reads a feed", paste(product, collapse = ",")))
  if (!is.data.frame(x) || !identical(class(x), "data.frame"))
    return("the feed is not a plain data frame")
  if (!identical(names(x), names(CASCADE_FEED_COLUMNS)))
    return(sprintf("columns are (%s), the contract needs (%s) in that order",
                   paste(names(x), collapse = ", "),
                   paste(names(CASCADE_FEED_COLUMNS), collapse = ", ")))
  problems <- character()
  add <- function(...) problems <<- c(problems, sprintf(...))
  is_type <- c(character = is.character, integer = is.integer,
               numeric = is.numeric, logical = is.logical)
  wrong <- names(CASCADE_FEED_COLUMNS)[!mapply(function(col, type) is_type[[type]](x[[col]]),
                                                names(CASCADE_FEED_COLUMNS), CASCADE_FEED_COLUMNS)]
  if (length(wrong))
    return(sprintf("column(s) with the wrong type: %s",
                   paste(sprintf("%s (needs %s)", wrong, CASCADE_FEED_COLUMNS[wrong]),
                         collapse = ", ")))
  for (col in c("site", "year", "signal", "unit", "effort_unit", "thin", "note"))
    if (anyNA(x[[col]])) add("%s has missing values (note is an empty string, never NA)", col)
  for (col in names(CASCADE_FEED_COLUMNS)[CASCADE_FEED_COLUMNS == "character"])
    if (!all(validUTF8(x[[col]]))) add("%s holds text that is not valid UTF-8", col)
  if (nrow(x) < 1L) add("the feed has no rows")
  if (length(problems)) return(problems)
  if (any(!grepl("^[A-Z]{4}$", x$site))) add("site is not a four-letter NEON site code on every row")
  if (any(x$year < 1990L | x$year > 2100L)) add("year is outside 1990 to 2100")
  if (any(!nzchar(trimws(x$signal)) | !nzchar(trimws(x$unit)) | !nzchar(trimws(x$effort_unit))))
    add("signal, unit or effort_unit is empty on a row")
  if (anyDuplicated(x[c("site", "year", "signal")]))
    add("a site, year and signal appears more than once")
  if (any(is.nan(x$value) | is.infinite(x$value))) add("value holds NaN or an infinite number")
  if (any(is.na(x$value) & !x$thin)) add("value is missing on a row that is not thin")
  if (any(is.na(x$value) & !nzchar(trimws(x$note)))) add("a missing value carries no note saying why")
  if (any(!is.finite(x$effort) | x$effort < 0)) add("effort is not finite and at least zero on every row")
  one_unit <- function(col, by_site) {
    key <- if (by_site) x[c("signal", "site")] else x["signal"]
    n <- tapply(x[[col]], do.call(paste, c(key, sep = "\r")), function(v) length(unique(v)))
    any(n > 1L)
  }
  if (one_unit("unit", TRUE)) add("a signal has more than one unit string at one site")
  if (one_unit("effort_unit", TRUE)) add("a signal has more than one effort unit at one site")
  fixed <- registry$feed_signal[registry$product == product & !registry$unit_by_site]
  if (length(fixed) && any(vapply(fixed, function(s) {
        v <- x$unit[x$signal == s]; length(unique(v)) > 1L }, logical(1))))
    add("a signal that must have one unit has different units at different sites")
  if (any(tapply(x$effort_unit, x$signal, function(v) length(unique(v))) > 1L))
    add("a signal has more than one effort unit")
  # attributes
  allowed <- c(CASCADE_FEED_ATTRS, CASCADE_FEED_ATTRS_EXTRA[[product]])
  present <- setdiff(names(attributes(x)), c("names", "class", "row.names"))
  if (length(setdiff(present, allowed)) || length(setdiff(allowed, present)))
    add("attributes are (%s), the contract needs exactly (%s)",
        paste(sort(present), collapse = ", "), paste(sort(allowed), collapse = ", "))
  if (!identical(attr(x, "contract"), CASCADE_FEED_CONTRACT))
    add("contract is '%s', not %s", paste(attr(x, "contract"), collapse = ""), CASCADE_FEED_CONTRACT)
  if (!identical(attr(x, "product"), unname(CASCADE_FEED_PRODUCTS[[product]])))
    add("product is '%s', not %s", paste(attr(x, "product"), collapse = ""),
        CASCADE_FEED_PRODUCTS[[product]])
  for (a in c("release", "data_through", "thin_rule"))
    if (!.cascade_feed_text(attr(x, a))) add("attribute %s is not one non-empty string", a)
  sig <- attr(x, "signals")
  if (is.list(sig) && !is.null(names(sig))) sig <- vapply(sig, function(s)
    if (.cascade_feed_text(s)) s else NA_character_, character(1))
  if (!is.character(sig) || is.null(names(sig)) || anyNA(names(sig)) ||
      anyDuplicated(names(sig)) || anyNA(sig) || any(!nzchar(trimws(sig))))
    add("attribute signals is not a named set of one sentence per signal")
  else if (!setequal(names(sig), unique(x$signal)))
    add("attribute signals names (%s) differ from the signals in the data (%s)",
        paste(sort(names(sig)), collapse = ", "), paste(sort(unique(x$signal)), collapse = ", "))
  if ("survey_month" %in% allowed) {
    sm <- attr(x, "survey_month")
    if (!is.numeric(sm) || is.null(names(sm)) || anyNA(names(sm)) ||
        anyDuplicated(names(sm)) || any(!is.na(sm) & !(sm %in% 1:12)) ||
        !all(unique(x$site) %in% names(sm)))
      add("attribute survey_month is not a month (1 to 12 or NA) named for every site")
  }
  # registry
  reg <- registry[registry$product == product, , drop = FALSE]
  have <- unique(x$signal)
  if (length(setdiff(reg$feed_signal[reg$required], have)))
    add("required signal(s) missing: %s",
        paste(setdiff(reg$feed_signal[reg$required], have), collapse = ", "))
  if (length(setdiff(have, reg$feed_signal)))
    add("signal(s) not in the registry (add them by commit): %s",
        paste(setdiff(have, reg$feed_signal), collapse = ", "))
  problems
}

cascade_feed_validate <- function(x, product, label = product) {
  problems <- cascade_feed_problems(x, product)
  if (length(problems))
    stop(sprintf("%s feed %s fails the %s contract: %s", label, CASCADE_FEED_FILE,
                 CASCADE_FEED_CONTRACT, paste(problems, collapse = "; ")), call. = FALSE)
  invisible(x)
}

cascade_feed_read <- function(path, product, label = product) {
  if (!file.exists(path))
    stop(sprintf("%s feed %s is missing", label, CASCADE_FEED_FILE), call. = FALSE)
  x <- tryCatch(readRDS(path), error = function(e)
    stop(sprintf("failed to read %s feed '%s': %s", label, path, conditionMessage(e)), call. = FALSE))
  if (is.data.frame(x)) x <- cascade_feed_mark_utf8(x)
  cascade_feed_validate(x, product, label)
}

# Bind the validated feeds into the two tables the bundle holds. annual_long
# keeps every registered row (thin years included, values filled) for the sites
# and years in scope. The analysis columns read it with thin years set to NA, so
# a thin year forms no pair, enters no mean or spread, and a line never crosses it.
cascade_feed_assemble <- function(feeds, scope, min_year, last_year,
                                  registry = CASCADE_FEED_REGISTRY) {
  long <- do.call(rbind, lapply(names(feeds), function(p) {
    x <- feeds[[p]]
    reg <- registry[registry$product == p, , drop = FALSE]
    x <- x[x$signal %in% reg$feed_signal & x$site %in% scope &
             x$year >= min_year & x$year <= last_year, , drop = FALSE]
    data.frame(site = x$site, year = x$year, product = p,
               key = reg$key[match(x$signal, reg$feed_signal)],
               feed_signal = x$signal, value = x$value, unit = x$unit,
               effort = x$effort, effort_unit = x$effort_unit, thin = x$thin,
               note = x$note, stringsAsFactors = FALSE)
  }))
  long <- long[order(long$site, long$year, long$key, method = "radix"), , drop = FALSE]
  rownames(long) <- NULL
  wide_keys <- registry$key[registry$wide]
  at <- unique(long[long$key %in% wide_keys, c("site", "year")])
  at <- at[order(at$site, at$year, method = "radix"), , drop = FALSE]
  rownames(at) <- NULL
  slot <- paste(at$site, at$year, sep = "\r")
  wide <- at
  for (k in wide_keys) {
    r <- long[long$key == k & !long$thin & is.finite(long$value), , drop = FALSE]
    hit <- match(slot, paste(r$site, r$year, sep = "\r"))
    wide[[k]] <- r$value[hit]
  }
  for (k in wide_keys) {
    r <- long[long$key == k & !long$thin & is.finite(long$value), , drop = FALSE]
    hit <- match(slot, paste(r$site, r$year, sep = "\r"))
    wide[[paste0(k, "_effort")]] <- r$effort[hit]
  }
  list(long = long, wide = wide)
}

# A feed states its release as one string: a NEON release tag ("RELEASE-2026"), or,
# when its data run past that release, the tag and the date its provisional data
# begin ("RELEASE-2026, and PROVISIONAL from 2025-01-06", the Water Chemistry feed).
# The Atlas keeps the two parts in two fields, so no line it prints repeats the
# compound string. Exact form only; anything else returns NULL.
CASCADE_FEED_RELEASE_FORM <- paste0(
  "^(RELEASE-[0-9]{4})(, and PROVISIONAL from ",
  "([0-9]{4}-(0[1-9]|1[0-2])(-(0[1-9]|[12][0-9]|3[01]))?))?$")
cascade_release_parts <- function(x) {
  if (!.cascade_feed_text(x) || !grepl(CASCADE_FEED_RELEASE_FORM, x)) return(NULL)
  m <- regmatches(x, regexec(CASCADE_FEED_RELEASE_FORM, x))[[1]]
  list(release = m[2], provisional_from = if (nzchar(m[4])) m[4] else NA_character_)
}

# The release basis a feed states, in the columns of cascade_product_release(). A
# release in a form the reader does not split stops the build rather than reach a page.
cascade_feed_release <- function(x, label = attr(x, "product")) {
  parts <- cascade_release_parts(attr(x, "release"))
  if (is.null(parts))
    stop(sprintf(paste0("the %s feed states its release as '%s', a form the Atlas does not read ",
                        "(RELEASE-YYYY, or RELEASE-YYYY, and PROVISIONAL from YYYY-MM-DD)"),
                 paste(label, collapse = " "), paste(attr(x, "release"), collapse = " ")),
         call. = FALSE)
  data.frame(release = parts$release, doi = NA_character_,
             schema = attr(x, "contract"), data_through = attr(x, "data_through"),
             provisional_from = parts$provisional_from, stringsAsFactors = FALSE)
}


CASCADE_VEG_TREES_REQUIRED <- c(
  "individualID", "plotID", "date", "scientificName", "live", "growthForm",
  "stemDiameter", "basalStemDiameter")
CASCADE_VEG_PLOTS_REQUIRED <- c("plotID", "area_trees", "area_shrub")
cascade_resolve_last_complete_year <- function(override, source_epoch,
                                                min_year = 2013L) {
  if (length(source_epoch) != 1L || !is.finite(source_epoch) || source_epoch < 0)
    stop("source cutoff epoch must be one finite nonnegative value", call. = FALSE)
  source_year <- as.integer(format(
    as.POSIXct(source_epoch, origin = "1970-01-01", tz = "UTC"),
    "%Y", tz = "UTC")) - 1L
  override <- as.character(override)
  if (length(override) != 1L || is.na(override))
    stop("CASCADE_LAST_COMPLETE_YEAR must be one nonmissing value", call. = FALSE)
  if (nzchar(override)) {
    if (!grepl("^[0-9]{4}$", override))
      stop("CASCADE_LAST_COMPLETE_YEAR must be exactly four decimal digits",
           call. = FALSE)
    year <- as.integer(override)
    if (year > source_year)
      stop(sprintf(
        "CASCADE_LAST_COMPLETE_YEAR=%d exceeds the source-derived complete-year ceiling %d",
        year, source_year), call. = FALSE)
    basis <- "explicit CASCADE_LAST_COMPLETE_YEAR"
  } else {
    year <- source_year
    basis <- "UTC year(max source commit epoch) - 1"
  }
  if (!is.finite(year) || year < min_year)
    stop(sprintf("last complete year must be >= %d", as.integer(min_year)),
         call. = FALSE)
  list(year = as.integer(year), basis = basis,
       source_epoch = as.numeric(source_epoch),
       source_year = as.integer(source_year))
}

cascade_data_frame <- function(x, label) {
  if (!is.data.frame(x))
    stop(sprintf("%s must be a data frame", label), call. = FALSE)
  x
}

cascade_bundle_table <- function(bundle, table, product, site) {
  label <- sprintf("%s %s bundle", site, product)
  if (!is.list(bundle) || is.data.frame(bundle))
    stop(sprintf("%s must be a named list", label), call. = FALSE)
  if (is.null(names(bundle)) || !table %in% names(bundle) || is.null(bundle[[table]]))
    stop(sprintf("%s lacks required table '%s'", label, table), call. = FALSE)
  cascade_data_frame(bundle[[table]], sprintf("%s table '%s'", label, table))
}

cascade_require_columns <- function(x, required, label) {
  cascade_data_frame(x, label)
  missing <- setdiff(required, names(x))
  if (length(missing))
    stop(sprintf("%s lacks required field(s): %s", label,
                 paste(missing, collapse = ", ")), call. = FALSE)
  invisible(x)
}

cascade_onset <- function(obs, phenophases = NULL) {
  required <- c("individualID", "scientificName", "growthForm",
                "phenophaseName", "year", "status", "dayOfYear")
  missing <- setdiff(required, names(obs))
  if (length(missing))
    stop(sprintf("phenology observations lack adapter field(s): %s",
                 paste(missing, collapse = ", ")), call. = FALSE)
  d <- obs[obs$status %in% c("yes", "no") & is.finite(obs$dayOfYear), , drop = FALSE]
  if (!is.null(phenophases))
    d <- d[d$phenophaseName %in% phenophases, , drop = FALSE]
  if (!nrow(d)) return(NULL)
  d %>%
    dplyr::group_by(.data$individualID, .data$scientificName, .data$growthForm,
                    .data$phenophaseName, .data$year) %>%
    dplyr::summarise(
      onset_doy = {
        yes <- .data$dayOfYear[.data$status == "yes"]
        no <- .data$dayOfYear[.data$status == "no"]
        if (!length(yes)) NA_real_ else {
          first <- min(yes)
          preceding <- no[no < first]
          if (length(preceding)) (max(preceding) + first) / 2 else first
        }
      },
      left_censored = {
        yes <- .data$dayOfYear[.data$status == "yes"]
        no <- .data$dayOfYear[.data$status == "no"]
        if (!length(yes)) NA else !length(no[no < min(yes)])
      },
      first_yes = if (any(.data$status == "yes"))
        min(.data$dayOfYear[.data$status == "yes"]) else NA_real_,
      .groups = "drop") %>%
    dplyr::filter(is.finite(.data$onset_doy))
}

# Collapse phase-level onset rows to the earliest individual-year record. dplyr
# summaries are sequential: naming the first result onset_doy would mask the raw
# phase vector in every later expression. Keep a noncolliding name until all tied
# censoring, taxonomy, and interval-width calculations have consumed raw rows.
cascade_individual_year_onset <- function(o) {
  required <- c("individualID", "scientificName", "year", "onset_doy",
                "left_censored", "first_yes")
  cascade_require_columns(o, required, "phase-level phenology onsets")
  if (any(!is.finite(o$year) | !is.finite(o$onset_doy)))
    stop("phase-level phenology onsets require finite year and onset_doy",
         call. = FALSE)
  if (!nrow(o))
    return(tibble::tibble(
      individualID = character(), year = integer(), onset_doy = numeric(),
      left_censored = logical(), scientificName = character(),
      onset_interval_days = numeric()))

  o %>%
    dplyr::group_by(.data$individualID, .data$year) %>%
    dplyr::summarise(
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
    dplyr::rename(onset_doy = .min_onset_doy)
}

CASCADE_TREE_FORMS <- c("single bole tree", "multi-bole tree", "small tree")
CASCADE_SHRUB_FORMS <- c("single shrub", "small shrub", "sapling", "small tree")
CASCADE_TREE_DBH_MIN <- 10
CASCADE_SIZE_FOREST <- list(type = "forest", col = "stemDiameter",
  min = CASCADE_TREE_DBH_MIN, area = "area_trees", forms = CASCADE_TREE_FORMS)
CASCADE_SIZE_SHRUB <- list(type = "shrubland", col = "basalStemDiameter",
  min = 0, area = "area_shrub", forms = CASCADE_SHRUB_FORMS)
CASCADE_VEG_CLASSIFICATION_BASIS <- paste(
  "latest plotID+individualID-date rows are treated as stems because stemID is",
  "unavailable (including exact duplicates that cannot be adjudicated); eligible",
  "live/form tree stemDiameter >=10 cm and shrub basalStemDiameter >0 are summed",
  "as stem d^2, then each component is divided by its own qualifying design area")
CASCADE_VEG_STAND_BASIS <- paste(
  "mean basal area per hectare conditional on record-bearing plots with at",
  "least one qualifying live stem and valid selected-design area; latest-date",
  "rows are stems (stemID unavailable; exact duplicates retained), stem d^2 is",
  "summed, and plots with no qualifying record are not imputed as sampled zero")
CASCADE_VEG_DESIGN_BASIS <- paste(
  "per-hectare vegetation structure requires every record-bearing plotID to",
  "map to the bundle's unique plot-area design table; any unmatched record plot",
  "makes the entire site's structure unsupported, so no area is imputed and no",
  "matched subset is estimated")

cascade_size_spec <- function(type) {
  if (identical(type, "shrubland")) CASCADE_SIZE_SHRUB else CASCADE_SIZE_FOREST
}

cascade_live_only <- function(d) {
  if (is.null(d)) return(d)
  cascade_require_columns(d, "live", "vegetation stem table")
  if (!nrow(d)) return(d)
  d[d$live %in% TRUE, , drop = FALSE]
}

cascade_classify_structure <- function(snap, plots) {
  cascade_structure_evidence(snap, plots)$type
}

cascade_tree_snapshot <- function(trees) {
  if (is.null(trees)) return(trees)
  cascade_require_columns(
    trees, c("plotID", "individualID", "date", "scientificName"),
    "vegetation tree table")
  if (!nrow(trees)) return(trees)
  bad_key <- is.na(trees$plotID) | !nzchar(trimws(as.character(trees$plotID))) |
    is.na(trees$individualID) | !nzchar(trimws(as.character(trees$individualID)))
  if (any(bad_key))
    stop(sprintf("vegetation tree table has %d row(s) without a complete plotID + individualID key",
                 sum(bad_key)), call. = FALSE)
  measurement_date <- tryCatch(as.Date(trees$date), error = function(e)
    rep(as.Date(NA), nrow(trees)))
  if (anyNA(measurement_date))
    stop(sprintf("vegetation tree table has %d row(s) without a valid measurement date",
                 sum(is.na(measurement_date))), call. = FALSE)
  trees$.cascade_measurement_date <- measurement_date
  out <- trees %>%
    dplyr::group_by(.data$plotID, .data$individualID) %>%
    dplyr::filter(.data$.cascade_measurement_date ==
                    max(.data$.cascade_measurement_date)) %>%
    dplyr::ungroup()
  # The source omits stemID: tied rows at an individual's latest date are
  # interpreted as stem rows and retained, including exact-row duplicates that
  # cannot be adjudicated. Stem-level live state, growth form, and diameter may
  # legitimately differ; plot, individual, and date are fixed by the grouping.
  # Scientific identity is the one whole-plant attribute that must remain stable.
  latest_key <- paste(out$plotID, out$individualID, sep = "\r")
  species <- ifelse(is.na(out$scientificName), "<NA>",
                    trimws(as.character(out$scientificName)))
  species_n <- tapply(species, latest_key, function(x) length(unique(x)))
  if (any(species_n != 1L))
    stop(sprintf(
      "vegetation tree table has %d latest plotID + individualID group(s) with conflicting scientificName",
      sum(species_n != 1L)), call. = FALSE)
  out$.cascade_measurement_date <- NULL
  out
}

cascade_woody_only <- function(d, spec = CASCADE_SIZE_FOREST) {
  if (is.null(d)) return(d)
  required_spec <- c("type", "col", "min", "area", "forms")
  if (!is.list(spec) || length(setdiff(required_spec, names(spec))) ||
      length(spec$col) != 1L || length(spec$min) != 1L ||
      !is.finite(spec$min) || !length(spec$forms))
    stop("vegetation size specification is malformed", call. = FALSE)
  cascade_require_columns(d, c("growthForm", spec$col),
                          sprintf("%s vegetation stem table", spec$type))
  if (!nrow(d)) return(d)
  x <- suppressWarnings(as.numeric(d[[spec$col]]))
  d[d$growthForm %in% spec$forms & is.finite(x) & x > 0 & x >= spec$min,
    , drop = FALSE]
}

cascade_plot_design <- function(plots, areas = character(), label = "vegetation plot table") {
  cascade_require_columns(plots, c("plotID", areas), label)
  bad_key <- is.na(plots$plotID) | !nzchar(trimws(as.character(plots$plotID)))
  if (any(bad_key))
    stop(sprintf("%s has %d row(s) without plotID", label, sum(bad_key)),
         call. = FALSE)
  duplicate <- duplicated(as.character(plots$plotID)) |
    duplicated(as.character(plots$plotID), fromLast = TRUE)
  if (any(duplicate))
    stop(sprintf("%s has duplicate/conflicting plotID/area records: %s", label,
                 paste(sort(unique(as.character(plots$plotID[duplicate]))),
                       collapse = ", ")), call. = FALSE)
  plots
}

cascade_vegetation_design_support <- function(snap, plots) {
  cascade_require_columns(snap, "plotID", "vegetation structure snapshot")
  plots <- cascade_plot_design(
    plots, c("area_trees", "area_shrub"), "vegetation structure plot table")
  if (!nrow(snap))
    return(list(snapshot = snap, plots = plots, supported = TRUE,
                n_record_plots = 0L, n_matched_record_plots = 0L,
                n_unmatched_record_plots = 0L, n_unmatched_record_rows = 0L,
                basis = CASCADE_VEG_DESIGN_BASIS))

  record_plot <- as.character(snap$plotID)
  bad_key <- is.na(snap$plotID) | !nzchar(trimws(record_plot))
  if (any(bad_key))
    stop(sprintf("vegetation structure snapshot has %d row(s) without plotID",
                 sum(bad_key)), call. = FALSE)
  matched_row <- !is.na(match(record_plot, as.character(plots$plotID)))
  record_ids <- unique(record_plot)
  matched_id <- !is.na(match(record_ids, as.character(plots$plotID)))
  supported <- all(matched_id)
  list(
    # A partially supported subset is not a defensible site estimand. Preserve
    # counts for audit, but expose zero rows so no downstream helper can silently
    # standardize only the convenient portion of the site.
    snapshot = if (supported) snap else snap[0, , drop = FALSE],
    plots = plots,
    supported = supported,
    n_record_plots = as.integer(length(record_ids)),
    n_matched_record_plots = as.integer(sum(matched_id)),
    n_unmatched_record_plots = as.integer(sum(!matched_id)),
    n_unmatched_record_rows = as.integer(sum(!matched_row)),
    basis = CASCADE_VEG_DESIGN_BASIS)
}

cascade_structure_evidence <- function(snap, plots) {
  cascade_require_columns(
    snap, c("plotID", "individualID", "live", "growthForm",
            "stemDiameter", "basalStemDiameter"),
    "vegetation structure snapshot")
  plots <- cascade_plot_design(
    plots, c("area_trees", "area_shrub"), "vegetation structure plot table")
  if (!nrow(snap))
    return(list(type = "forest", tree_ba_ha = 0, shrub_ba_ha = 0,
                tree_n_plots = 0L, shrub_n_plots = 0L,
                basis = CASCADE_VEG_CLASSIFICATION_BASIS))

  record_ids <- unique(as.character(snap$plotID))
  if (anyNA(match(record_ids, as.character(plots$plotID))))
    stop("vegetation structure snapshot contains plotID absent from plot table",
         call. = FALSE)
  component <- function(spec) {
    stems <- cascade_woody_only(cascade_live_only(snap), spec)
    if (is.null(stems) || !nrow(stems))
      return(list(ba_ha = 0, n_plots = 0L))
    stems$.d <- suppressWarnings(as.numeric(stems[[spec$col]]))
    used <- unique(as.character(stems$plotID))
    area <- suppressWarnings(as.numeric(
      plots[[spec$area]][match(used, as.character(plots$plotID))]))
    if (any(!is.finite(area) | area <= 0))
      stop(sprintf("%s structure classification has qualifying plot(s) without positive finite %s",
                   spec$type, spec$area), call. = FALSE)
    eligible <- area > 50
    if (!any(eligible))
      return(list(ba_ha = 0, n_plots = 0L))
    stems <- stems[as.character(stems$plotID) %in% used[eligible], , drop = FALSE]
    ba <- sum(pi * (stems$.d / 200)^2)
    list(ba_ha = ba / (sum(area[eligible]) / 10000),
         n_plots = as.integer(sum(eligible)))
  }
  tree <- component(CASCADE_SIZE_FOREST)
  shrub <- component(CASCADE_SIZE_SHRUB)
  type <- if (tree$ba_ha == 0 && shrub$ba_ha == 0) "forest" else
    if (tree$ba_ha >= shrub$ba_ha) "forest" else "shrubland"
  list(type = type, tree_ba_ha = as.numeric(tree$ba_ha),
       shrub_ba_ha = as.numeric(shrub$ba_ha),
       tree_n_plots = tree$n_plots, shrub_n_plots = shrub$n_plots,
       basis = CASCADE_VEG_CLASSIFICATION_BASIS)
}

cascade_stand_by_plot <- function(snap, plots, spec = CASCADE_SIZE_FOREST) {
  if (is.null(snap)) return(NULL)
  cascade_require_columns(
    snap, c("plotID", "individualID", "live", "growthForm", spec$col),
    sprintf("%s vegetation snapshot", spec$type))
  plots <- cascade_plot_design(
    plots, spec$area, sprintf("%s vegetation plot table", spec$type))
  if (!nrow(snap)) return(NULL)

  record_ids <- unique(as.character(snap$plotID))
  record_rows <- match(record_ids, as.character(plots$plotID))
  if (anyNA(record_rows))
    stop(sprintf("%s vegetation snapshot contains plotID absent from plot table",
                 spec$type), call. = FALSE)
  record_area <- suppressWarnings(as.numeric(plots[[spec$area]][record_rows]))
  n_area_eligible <- as.integer(sum(is.finite(record_area) & record_area > 50))

  s <- cascade_woody_only(cascade_live_only(snap), spec)
  if (is.null(s) || !nrow(s)) return(NULL)
  bad_stem_plot <- is.na(s$plotID) | !nzchar(trimws(as.character(s$plotID)))
  if (any(bad_stem_plot))
    stop(sprintf("%s vegetation snapshot has %d eligible stem(s) without plotID",
                 spec$type, sum(bad_stem_plot)), call. = FALSE)
  s$.d <- suppressWarnings(as.numeric(s[[spec$col]]))
  s$ba_m2 <- pi * (s$.d / 200)^2
  per <- s %>%
    dplyr::group_by(.data$plotID) %>%
    dplyr::summarise(stems = dplyr::n_distinct(.data$individualID),
                     ba_m2 = sum(.data$ba_m2), sumD2 = sum(.data$.d^2),
                     .groups = "drop")
  pa <- plots[, c("plotID", spec$area), drop = FALSE]
  names(pa)[2] <- "area_use"
  pa$area_use <- suppressWarnings(as.numeric(pa$area_use))
  per <- dplyr::left_join(per, pa, by = "plotID", relationship = "many-to-one")
  bad_area <- !is.finite(per$area_use) | per$area_use <= 0
  if (any(bad_area))
    stop(sprintf("%s vegetation stand has %d qualifying plot(s) without positive finite %s",
                 spec$type, sum(bad_area), spec$area), call. = FALSE)
  per$area_ha <- per$area_use / 10000
  per <- per[per$area_ha > 0.005, , drop = FALSE]
  if (!nrow(per)) return(NULL)
  per$ba_ha <- per$ba_m2 / per$area_ha
  per$density_ha <- per$stems / per$area_ha
  attr(per, "n_record_plots") <- as.integer(length(record_ids))
  attr(per, "n_area_eligible_plots") <- n_area_eligible
  attr(per, "stand_basis") <- CASCADE_VEG_STAND_BASIS
  per
}

cascade_stand_site <- function(snap, plots, spec = CASCADE_SIZE_FOREST) {
  per <- cascade_stand_by_plot(snap, plots, spec)
  if (is.null(per)) return(NULL)
  n <- nrow(per)
  se <- function(x) if (n > 1) stats::sd(x, na.rm = TRUE) / sqrt(n) else NA_real_
  list(ba_ha = mean(per$ba_ha, na.rm = TRUE),
       ba_se = se(per$ba_ha), n_plots = n,
       n_record_plots = attr(per, "n_record_plots"),
       n_area_eligible_plots = attr(per, "n_area_eligible_plots"),
       basis = attr(per, "stand_basis"))
}

# ---------------------------------------------------------------------------
# Vegetation plot-event contract (NEON-VST-DP1.10098.001-v2).
# The Vegetation sibling's v2 bundle keys `plots` by (plotID, eventID) and
# carries eventID on every tree row, with per-event areas and per-channel
# support states. The legacy helpers above stay the exact rule for the legacy
# one-row-per-plot shape. The functions below are the event-aware path ruled
# 2026-10-21 (adapter rulings R1 to R7): per channel, admit plot events by
# their support state, pick the latest admissible event per plot, reduce that
# event's rows to latest-date stems, and divide each stem by that event's own
# channel area. Stems are never carried across events and areas are never
# summed across events. Classification and the stand reuse the unchanged
# cascade_structure_evidence() and cascade_stand_site().
# ---------------------------------------------------------------------------
CASCADE_VEG_V2_CONTRACT_ID <- "NEON-VST-DP1.10098.001-v2"
CASCADE_VEG_V2_CONTRACT_VERSION <- 2L
CASCADE_VEG_LEGACY_CONTRACT <- "legacy-one-row-per-plot"
CASCADE_VEG_SUPPORT_STATES <- c(
  "sampled_with_records", "sampled_absence", "held_sampling_impractical",
  "held_dendrometer_only", "held_missing_area", "held_opportunity_unknown",
  "held_metric_invalid", "held_identity_conflict",
  "held_presence_record_conflict", "held_opportunity_source_missing")
CASCADE_VEG_EVENT_ADMIT_STATES <- c("sampled_with_records", "held_metric_invalid")
CASCADE_VEG_EVENT_ABSENCE_STATE <- "sampled_absence"
CASCADE_VEG_SOURCE_MISSING_STATE <- "held_opportunity_source_missing"
CASCADE_VEG_VINTAGE_REASONS <- c("samplingImpractical is missing",
                                 "dataCollected is missing")
CASCADE_VEG_NO_RECORDS_REASON <-
  "no records and presence does not establish sampled absence"
CASCADE_VEG_PARTIAL_REASON_PATTERN <- "^dataCollected="
CASCADE_VEG_NONLOGISTICAL_HOLD_CODES <- c("extreme weather", "location flooded", "other")
CASCADE_VEG_NONLOGISTICAL_HOLD_BASIS <- paste(
  "count of plots entering veg_ba_ha whose selected survey is older than a later",
  "survey of the same channel that NEON held as sampling impractical for a",
  "non-logistical code (extreme weather, location flooded or other); a screen for",
  "surveys a disturbance may have overtaken, not a count of disturbances: access",
  "holds such as deep snow count too, and NEON codes some fires as other")
CASCADE_VEG_EVENT_MIN_AREA_M2 <- 50
CASCADE_VEG_V2_TREES_REQUIRED <- c(CASCADE_VEG_TREES_REQUIRED, "eventID")
CASCADE_VEG_V2_PLOTS_REQUIRED <- c(
  "plotID", "eventID", "date", "dataCollected", "samplingImpractical",
  "treesPresent", "shrubsPresent", "area_trees", "area_shrub",
  "tree_support", "tree_support_reason", "shrub_support",
  "shrub_support_reason", "tree_records", "shrub_records",
  "tree_identity_conflict_keys", "shrub_identity_conflict_keys")
CASCADE_VEG_EVENT_CHANNELS <- list(
  tree = list(spec = CASCADE_SIZE_FOREST, support = "tree_support",
              reason = "tree_support_reason", area = "area_trees",
              conflict = "tree_identity_conflict_keys",
              records = "tree_records", presence = "treesPresent"),
  shrub = list(spec = CASCADE_SIZE_SHRUB, support = "shrub_support",
               reason = "shrub_support_reason", area = "area_shrub",
               conflict = "shrub_identity_conflict_keys",
               records = "shrub_records", presence = "shrubsPresent"))
CASCADE_VEG_EVENT_RULE <- paste(
  "one selected event per plot and channel: the latest admissible event by",
  "its latest measurement date (the plot table's event date when it has no",
  "rows, then eventID); dataCollected=partial events held; the area gate",
  "(>50 m2) applies before selection; no stems carried across events")
CASCADE_VEG_EVENT_ADMITTED_STATES <- paste(
  "sampled_with_records; held_metric_invalid (invalid rows dropped);",
  "sampled_absence (zero stems, blocks fallback); held_opportunity_unknown",
  "only for a pre-2020 field gap or a no-records reason, and only when the",
  "event has rows for the channel or, for a pre-2020 gap, recorded absence")
CASCADE_VEG_EVENT_STAND_BASIS <- paste(
  "mean live basal area per hectare over plots whose selected event has at",
  "least one qualifying live stem; per plot and channel the selected event is",
  "the latest admissible NEON plot event (contract v2), its latest-date rows",
  "per individual are stems, exact duplicate rows retained, each divided by",
  "that event's own channel area (>50 m2); stems are never carried across",
  "events, and plots without a qualifying stem are not imputed as zero")
CASCADE_VEG_EVENT_CLASSIFICATION_BASIS <- paste(
  "forest versus shrubland compares area-normalized live basal area from two",
  "separate event selections: tree stemDiameter >=10 cm from each plot's latest",
  "admissible tree-channel event over that event's area_trees, and shrub",
  "basalStemDiameter >0 from each plot's latest admissible shrub-channel event",
  "over that event's area_shrub; latest-date rows per individual within the",
  "event are stems (exact duplicate rows retained; the protocol stem locator",
  "is not used yet), and events with area <=50 m2 are not admissible")
CASCADE_VEG_EVENT_DESIGN_BASIS <- paste(
  "per channel a plot event is admissible only under the contract v2 support",
  "rules (sampled with records, metric-invalid rows dropped, recorded absence",
  "as zero stems, gated pre-2020 events with channel rows) and only with its",
  "own channel area above 50 m2; partial, sampling-impractical and conflicting events are",
  "held; a plot with no admissible event is a counted exclusion, never imputed",
  "or borrowed, and if every event of a record-bearing plot lacks its",
  "opportunity source the whole site is unsupported")

# Contract v3 (NEON-VST-DP1.10098.001-v3, adapter rulings V3-1 to V3-6). The
# plot-event keys and every column above are unchanged. Two states are new:
# supported_legacy_schema relabels the pre-2020 field-gap events the v2 rules
# read as held_opportunity_unknown, and takes exactly the v2 vintage outcome so
# the estimand stays continuous; held_snapshot_event_mismatch is excluded. The
# sibling's channel-complete reading of dataCollected=partial events and its
# superseded or duplicate row flags are counted, never applied (R2, R7 stand).
CASCADE_VEG_V3_CONTRACT_ID <- "NEON-VST-DP1.10098.001-v3"
CASCADE_VEG_V3_CONTRACT_VERSION <- 3L
CASCADE_VEG_EVENT_CONTRACTS <- list(
  v2 = list(id = CASCADE_VEG_V2_CONTRACT_ID, version = CASCADE_VEG_V2_CONTRACT_VERSION),
  v3 = list(id = CASCADE_VEG_V3_CONTRACT_ID, version = CASCADE_VEG_V3_CONTRACT_VERSION))
CASCADE_VEG_LEGACY_SCHEMA_STATE <- "supported_legacy_schema"
CASCADE_VEG_V3_SUPPORT_STATES <- c(CASCADE_VEG_SUPPORT_STATES,
                                   CASCADE_VEG_LEGACY_SCHEMA_STATE,
                                   "held_snapshot_event_mismatch")
CASCADE_VEG_V3_PLOTS_REQUIRED <- c(CASCADE_VEG_V2_PLOTS_REQUIRED,
                                   "tree_channel_complete", "shrub_channel_complete")
# v3 joins a missing-samplingImpractical note to the partial review in one reason.
CASCADE_VEG_V3_PARTIAL_REASON_PATTERN <- "dataCollected=partial reviewed as"
CASCADE_VEG_PARTIAL_HOLD <- "excl_partial_hold"
CASCADE_VEG_PARTIAL_HOLD_SIBLING_COMPLETE <- "excl_partial_hold_sibling_complete"

# The v3 texts are the v2 texts with each contract-specific phrase replaced; a
# phrase that no longer matches stops at load rather than mislabelling a family.
cascade_veg_v3_text <- function(text, from, to) {
  if (length(from) != length(to)) stop("v3 text edit needs paired phrases", call. = FALSE)
  for (i in seq_along(from)) {
    if (!grepl(from[i], text, fixed = TRUE))
      stop(sprintf("v3 vegetation text edit no longer matches: %s", from[i]), call. = FALSE)
    text <- sub(from[i], to[i], text, fixed = TRUE)
  }
  text
}
CASCADE_VEG_V3_EVENT_RULE <- cascade_veg_v3_text(
  CASCADE_VEG_EVENT_RULE, "dataCollected=partial events held;",
  "dataCollected=partial events held, also when the sibling reads the channel complete;")
CASCADE_VEG_V3_EVENT_ADMITTED_STATES <- cascade_veg_v3_text(
  CASCADE_VEG_EVENT_ADMITTED_STATES, "held_opportunity_unknown only",
  "supported_legacy_schema (contract v3) and held_opportunity_unknown only")
CASCADE_VEG_V3_EVENT_STAND_BASIS <- cascade_veg_v3_text(
  CASCADE_VEG_EVENT_STAND_BASIS, "(contract v2)", "(contract v3)")
CASCADE_VEG_V3_EVENT_DESIGN_BASIS <- cascade_veg_v3_text(
  CASCADE_VEG_EVENT_DESIGN_BASIS,
  c("contract v2 support", "gated pre-2020 events with channel rows)"),
  c("contract v3 support",
    "gated pre-2020 events with channel rows, labelled supported_legacy_schema or held_opportunity_unknown)"))

# Shape-keyed labels for the site_meta basis and audit columns. Under v2 these
# are the v2 constants above byte for byte.
cascade_veg_event_text <- function(shape) {
  switch(shape,
    v2 = list(contract = CASCADE_VEG_V2_CONTRACT_ID, rule = CASCADE_VEG_EVENT_RULE,
              admitted = CASCADE_VEG_EVENT_ADMITTED_STATES,
              stand = CASCADE_VEG_EVENT_STAND_BASIS,
              class = CASCADE_VEG_EVENT_CLASSIFICATION_BASIS,
              design = CASCADE_VEG_EVENT_DESIGN_BASIS),
    v3 = list(contract = CASCADE_VEG_V3_CONTRACT_ID, rule = CASCADE_VEG_V3_EVENT_RULE,
              admitted = CASCADE_VEG_V3_EVENT_ADMITTED_STATES,
              stand = CASCADE_VEG_V3_EVENT_STAND_BASIS,
              class = CASCADE_VEG_EVENT_CLASSIFICATION_BASIS,
              design = CASCADE_VEG_V3_EVENT_DESIGN_BASIS),
    stop(sprintf("no plot-event vegetation text for shape '%s'", format(shape)), call. = FALSE))
}
cascade_veg_event_shape_check <- function(shape) {
  if (!is.character(shape) || length(shape) != 1L || !shape %in% names(CASCADE_VEG_EVENT_CONTRACTS))
    stop(sprintf("plot-event vegetation path reads shapes %s, not '%s'",
                 paste(names(CASCADE_VEG_EVENT_CONTRACTS), collapse = "/"),
                 paste(format(shape), collapse = ",")), call. = FALSE)
  invisible(shape)
}

cascade_veg_blank <- function(x) is.na(x) | !nzchar(trimws(as.character(x)))
cascade_veg_event_key <- function(plot_id, event_id)
  paste(as.character(plot_id), as.character(event_id), sep = "\r")
cascade_veg_token <- function(x)
  gsub("[^a-z]", "", tolower(trimws(ifelse(is.na(x), "", as.character(x)))))
cascade_veg_token_absent <- function(token)
  token %in% c("n", "no", "absent") | grepl("notpresent|absent", token)
cascade_veg_show_keys <- function(key)
  paste(utils::head(sort(unique(sub("\r", " ", key, fixed = TRUE)), method = "radix"), 5L),
        collapse = ", ")

# Resolve the bundle's shape. Anything that is neither the legacy one-row-per-
# plot table nor a well-keyed v2 or v3 plot-event table stops with what was seen.
cascade_veg_bundle_shape <- function(bundle, site) {
  label <- sprintf("%s vegetation bundle", site)
  plots <- cascade_bundle_table(bundle, "plots", "vegetation", site)
  trees <- cascade_bundle_table(bundle, "trees", "vegetation", site)
  cascade_require_columns(plots, "plotID", sprintf("%s plot table", label))
  cascade_require_columns(trees, "plotID", sprintf("%s tree table", label))
  contract <- bundle[["contract"]]
  if (is.null(contract)) {
    if ("eventID" %in% names(plots))
      stop(sprintf("%s has no contract element but its plot table carries eventID; the shape is neither legacy nor v2",
                   label), call. = FALSE)
    dup <- duplicated(as.character(plots$plotID))
    if (any(dup))
      stop(sprintf("%s has no contract element and repeats plotID (%s); the shape is neither legacy nor v2",
                   label, cascade_veg_show_keys(plots$plotID[dup])), call. = FALSE)
    return("legacy")
  }
  if (!is.list(contract) || is.data.frame(contract))
    stop(sprintf("%s has a contract element that is not a list", label), call. = FALSE)
  id <- contract[["id"]]
  known_ids <- vapply(CASCADE_VEG_EVENT_CONTRACTS, `[[`, character(1), "id")
  if (!is.character(id) || length(id) != 1L || is.na(id) || !id %in% known_ids)
    stop(sprintf("%s carries unknown vegetation contract id '%s' (this adapter reads '%s')",
                 label, paste(format(id), collapse = ","),
                 paste(known_ids, collapse = "' or '")), call. = FALSE)
  shape <- names(known_ids)[known_ids == id]
  expected_version <- CASCADE_VEG_EVENT_CONTRACTS[[shape]]$version
  version <- contract[["version"]]
  if (!identical(version, expected_version))
    stop(sprintf("%s contract %s has version '%s' (this adapter reads version %d)",
                 label, id, paste(format(version), collapse = ","),
                 expected_version), call. = FALSE)
  cascade_require_columns(plots, c("plotID", "eventID"), sprintf("%s plot table", label))
  cascade_require_columns(trees, c("plotID", "eventID"), sprintf("%s tree table", label))
  blank_plot <- cascade_veg_blank(plots$plotID) | cascade_veg_blank(plots$eventID)
  if (any(blank_plot))
    stop(sprintf("%s plot table has %d row(s) with a blank plotID or eventID",
                 label, sum(blank_plot)), call. = FALSE)
  blank_tree <- cascade_veg_blank(trees$plotID) | cascade_veg_blank(trees$eventID)
  if (any(blank_tree))
    stop(sprintf("%s tree table has %d row(s) with a blank plotID or eventID",
                 label, sum(blank_tree)), call. = FALSE)
  plot_key <- cascade_veg_event_key(plots$plotID, plots$eventID)
  dup <- duplicated(plot_key)
  if (any(dup))
    stop(sprintf("%s plot table repeats (plotID, eventID): %s", label,
                 cascade_veg_show_keys(plot_key[dup])), call. = FALSE)
  tree_key <- cascade_veg_event_key(trees$plotID, trees$eventID)
  orphan <- !tree_key %in% plot_key
  if (any(orphan))
    stop(sprintf("%s has %d tree row(s) whose (plotID, eventID) is absent from the plot table: %s",
                 label, sum(orphan), cascade_veg_show_keys(tree_key[orphan])), call. = FALSE)
  shape
}

# One shape per bundle set: a mixed set would mix two estimands in one family.
# `shapes` is a named list (site -> shape, NULL when the site has no bundle).
cascade_veg_resolve_shape <- function(shapes) {
  shapes <- shapes[!vapply(shapes, is.null, logical(1))]
  if (!length(shapes)) return(NA_character_)
  flat <- unlist(shapes)
  kinds <- sort(unique(flat), method = "radix")
  if (length(kinds) != 1L)
    stop(sprintf("vegetation bundle set mixes shapes across sites: %s",
                 paste(vapply(kinds, function(k)
                   sprintf("%s=%s", k, paste(names(flat)[flat == k], collapse = ",")),
                   character(1)), collapse = "; ")), call. = FALSE)
  kinds
}

# Event date: the latest measurement date of the event's rows, falling back to
# the plot table's event date when the event has no rows.
cascade_veg_event_dates <- function(plots, trees, label) {
  tree_date <- tryCatch(as.Date(trees$date), error = function(e)
    rep(as.Date(NA), nrow(trees)))
  if (anyNA(tree_date))
    stop(sprintf("%s tree table has %d row(s) without a valid measurement date",
                 label, sum(is.na(tree_date))), call. = FALSE)
  plot_date <- tryCatch(as.Date(plots$date), error = function(e)
    rep(as.Date(NA), nrow(plots)))
  out <- rep(NA_real_, nrow(plots))
  if (nrow(trees)) {
    latest <- tapply(as.numeric(tree_date),
                     cascade_veg_event_key(trees$plotID, trees$eventID), max)
    out <- as.numeric(unname(latest[cascade_veg_event_key(plots$plotID, plots$eventID)]))
  }
  fallback <- is.na(out)
  out[fallback] <- as.numeric(plot_date[fallback])
  as.Date(out, origin = "1970-01-01")
}

# Rows of each plot event attributable to a channel: a row whose growth form is
# in the channel's forms, or (when status_only is TRUE) a status-only row
# (growthForm NA) whose individual appears in that channel's forms anywhere at
# the same plot.
cascade_veg_channel_row_counts <- function(plots, trees, spec, status_only = TRUE) {
  plot_key <- cascade_veg_event_key(plots$plotID, plots$eventID)
  if (!nrow(trees)) return(integer(length(plot_key)))
  plant <- paste(as.character(trees$plotID), as.character(trees$individualID), sep = "\r")
  in_forms <- trees$growthForm %in% spec$forms
  known <- unique(plant[in_forms])
  attributable <- in_forms
  if (isTRUE(status_only))
    attributable <- attributable | (is.na(trees$growthForm) & plant %in% known)
  counts <- table(cascade_veg_event_key(trees$plotID, trees$eventID)[attributable])
  out <- as.integer(counts[plot_key])
  out[is.na(out)] <- 0L
  out
}

# Per-channel disposition of every plot event (ruling R1): "admit", "absence"
# (selectable, zero stems, blocks fallback) or an "excl_" reason. `shape` picks
# the contract's state list; v3 only adds states and reasons, never removes one.
cascade_veg_event_disposition <- function(plots, trees, channel, site, shape = "v2") {
  ch <- CASCADE_VEG_EVENT_CHANNELS[[channel]]
  if (is.null(ch)) stop(sprintf("unknown vegetation channel '%s'", channel), call. = FALSE)
  cascade_veg_event_shape_check(shape)
  v3 <- identical(shape, "v3")
  label <- sprintf("%s vegetation %s channel", site, channel)
  state <- as.character(plots[[ch$support]])
  states <- if (v3) CASCADE_VEG_V3_SUPPORT_STATES else CASCADE_VEG_SUPPORT_STATES
  unknown_state <- is.na(state) | !state %in% states
  if (any(unknown_state))
    stop(sprintf("%s has support state(s) outside the contract: %s", label,
                 paste(sort(unique(ifelse(is.na(state[unknown_state]), "<NA>",
                                          state[unknown_state]))), collapse = ", ")),
         call. = FALSE)
  reason <- as.character(plots[[ch$reason]])
  records <- suppressWarnings(as.integer(plots[[ch$records]]))
  conflict <- suppressWarnings(as.integer(plots[[ch$conflict]]))
  if (anyNA(records) || anyNA(conflict))
    stop(sprintf("%s has plot events without %s or %s counts", label, ch$records,
                 ch$conflict), call. = FALSE)
  collected <- cascade_veg_token(plots$dataCollected)
  trees_absent <- cascade_veg_token_absent(cascade_veg_token(plots$treesPresent))
  # Saplings and small trees are tree juveniles whose presence treesPresent
  # records, so the shrub channel reads absence only when shrubsPresent and
  # treesPresent both say absent (referee D1); the presence-conflict gate below
  # uses the same joint rule.
  presence_absent <- if (identical(channel, "tree")) trees_absent else
    cascade_veg_token_absent(cascade_veg_token(plots$shrubsPresent)) & trees_absent
  channel_rows <- cascade_veg_channel_row_counts(plots, trees, ch$spec)
  # A no-records event is admitted only on rows of the channel's own growth
  # forms; status-only rows (growthForm NA) alone do not show the channel was
  # surveyed (referee D2). The vintage branch keeps the status-only attribution.
  form_rows <- cascade_veg_channel_row_counts(plots, trees, ch$spec, status_only = FALSE)
  area <- suppressWarnings(as.numeric(plots[[ch$area]]))
  # Ruling V3-3: the sibling's channel-complete reading of a partial event is
  # recorded in the hold token, never admitted. v2 carries no such column.
  complete_col <- paste0(channel, "_channel_complete")
  if (v3 && !complete_col %in% names(plots))
    stop(sprintf("%s has no %s column", label, complete_col), call. = FALSE)
  partial_hold <- if (v3) ifelse(plots[[complete_col]] %in% TRUE,
    CASCADE_VEG_PARTIAL_HOLD_SIBLING_COMPLETE, CASCADE_VEG_PARTIAL_HOLD) else
    rep(CASCADE_VEG_PARTIAL_HOLD, nrow(plots))

  out <- paste0("excl_", state)
  out[state %in% CASCADE_VEG_EVENT_ADMIT_STATES] <- "admit"
  out[state == CASCADE_VEG_EVENT_ABSENCE_STATE] <- "absence"
  held_unknown <- state == "held_opportunity_unknown"
  vintage <- held_unknown & reason %in% CASCADE_VEG_VINTAGE_REASONS
  partial <- held_unknown & !is.na(reason) &
    (grepl(CASCADE_VEG_PARTIAL_REASON_PATTERN, reason) |
       (v3 & grepl(CASCADE_VEG_V3_PARTIAL_REASON_PATTERN, reason, fixed = TRUE)))
  partial <- partial & !vintage
  no_records <- held_unknown & reason %in% CASCADE_VEG_NO_RECORDS_REASON
  unrecognised <- held_unknown & !(vintage | partial | no_records)
  if (any(unrecognised))
    stop(sprintf("%s has held_opportunity_unknown with unrecognised reason(s): %s",
                 label, paste(sort(unique(ifelse(is.na(reason[unrecognised]), "<NA>",
                                                 reason[unrecognised]))), collapse = ", ")),
         call. = FALSE)
  vintage_outcome <- ifelse(!collected %in% c("", "allgrowthforms"), "excl_vintage_partial",
    ifelse(conflict > 0L, "excl_vintage_identity_conflict",
    ifelse(records > 0L & presence_absent, "excl_vintage_presence_conflict",
    ifelse(channel_rows > 0L, "admit",
    ifelse(presence_absent, "absence", "excl_vintage_no_channel_rows")))))
  out[vintage] <- vintage_outcome[vintage]
  # Ruling V3-2: supported_legacy_schema is the v3 label for the same events.
  legacy_schema <- state == CASCADE_VEG_LEGACY_SCHEMA_STATE
  out[legacy_schema] <- vintage_outcome[legacy_schema]
  out[no_records] <- ifelse(form_rows[no_records] > 0L, "admit",
                            "excl_no_records_unknown_presence")
  out[partial] <- partial_hold[partial]
  # Ruling R7 / V3-3: a dataCollected token other than blank or allGrowthForms
  # never reaches selection, whatever the support state says. Events already
  # held for a more specific reason keep it.
  partial_token <- !collected %in% c("", "allgrowthforms")
  token_hold <- partial_token & out %in% c("admit", "absence")
  out[token_hold] <- partial_hold[token_hold]
  selectable <- out %in% c("admit", "absence")
  out[selectable & !(is.finite(area) & area > CASCADE_VEG_EVENT_MIN_AREA_M2)] <-
    "excl_area_missing_or_le50"
  out
}

# Per-channel selection (rulings R2, R3): the latest admissible event per plot,
# its within-event stem snapshot, and a one-row-per-plotID design table built
# from the selected events' own areas.
cascade_veg_event_selection <- function(plots, trees, channel, site,
                                        event_date = NULL, shape = "v2") {
  label <- sprintf("%s vegetation %s channel", site, channel)
  disposition <- cascade_veg_event_disposition(plots, trees, channel, site, shape)
  if (is.null(event_date)) event_date <- cascade_veg_event_dates(plots, trees, label)
  candidate <- which(disposition %in% c("admit", "absence"))
  if (anyNA(event_date[candidate]))
    stop(sprintf("%s has %d admissible plot event(s) without any date", label,
                 sum(is.na(event_date[candidate]))), call. = FALSE)
  plot_id <- as.character(plots$plotID)
  event_id <- as.character(plots$eventID)
  ordered <- candidate[order(plot_id[candidate], as.numeric(event_date[candidate]),
                             event_id[candidate], method = "radix")]
  chosen <- ordered[!duplicated(plot_id[ordered], fromLast = TRUE)]
  chosen <- chosen[order(plot_id[chosen], method = "radix")]
  last_any <- tapply(as.numeric(event_date), plot_id, function(x)
    if (all(is.na(x))) NA_real_ else max(x, na.rm = TRUE))
  selected <- data.frame(
    plotID = plot_id[chosen], eventID = event_id[chosen],
    event_date = event_date[chosen], disposition = disposition[chosen],
    support = as.character(plots[[CASCADE_VEG_EVENT_CHANNELS[[channel]]$support]][chosen]),
    stringsAsFactors = FALSE)
  selected$later_held <- as.numeric(selected$event_date) <
    unname(last_any[selected$plotID])
  selected_key <- cascade_veg_event_key(selected$plotID, selected$eventID)
  rows <- trees[cascade_veg_event_key(trees$plotID, trees$eventID) %in% selected_key, ,
                drop = FALSE]
  design <- data.frame(
    plotID = selected$plotID,
    area_trees = suppressWarnings(as.numeric(plots$area_trees[chosen])),
    area_shrub = suppressWarnings(as.numeric(plots$area_shrub[chosen])),
    stringsAsFactors = FALSE)
  list(channel = channel, disposition = disposition, selected = selected,
       snapshot = cascade_tree_snapshot(rows), design = design)
}

cascade_veg_count_string <- function(x) {
  if (!length(x)) return("")
  counts <- table(x)
  keys <- sort(names(counts), method = "radix")
  paste(sprintf("%s=%d", keys, as.integer(counts[keys])), collapse = ";")
}

# Site-level event-aware result (rulings R1 to R4) for one v2 or v3 bundle: the
# stand, the classification evidence, and the audit counts ann_veg persists.
cascade_veg_event_site <- function(trees, plots, site, shape = "v2") {
  label <- sprintf("%s vegetation bundle", site)
  cascade_veg_event_shape_check(shape)
  cascade_require_columns(trees, CASCADE_VEG_V2_TREES_REQUIRED,
                          sprintf("%s tree table", label))
  cascade_require_columns(plots, if (identical(shape, "v3")) CASCADE_VEG_V3_PLOTS_REQUIRED else
                            CASCADE_VEG_V2_PLOTS_REQUIRED, sprintf("%s plot table", label))
  plots <- as.data.frame(plots, stringsAsFactors = FALSE)
  trees <- as.data.frame(trees, stringsAsFactors = FALSE)
  plot_id <- as.character(plots$plotID)
  record_ids <- sort(unique(as.character(trees$plotID)), method = "radix")
  # Ruling R3: a record-bearing plot whose every event lacks its opportunity
  # source has no design support, so the whole site is unsupported (no subset).
  source_missing <- plots$tree_support %in% CASCADE_VEG_SOURCE_MISSING_STATE |
    plots$shrub_support %in% CASCADE_VEG_SOURCE_MISSING_STATE
  all_missing <- tapply(source_missing, plot_id, all)
  unmatched_ids <- record_ids[unname(all_missing[record_ids]) %in% TRUE]
  event_date <- cascade_veg_event_dates(plots, trees, label)
  impractical <- tolower(trimws(as.character(plots$samplingImpractical)))
  audit_for <- function(sel, contributing = character()) {
    s <- sel$selected
    at <- s$event_date[match(contributing, s$plotID)]
    years <- as.integer(format(at, "%Y"))
    stand_support <- as.character(plots[[CASCADE_VEG_EVENT_CHANNELS[[sel$channel]]$support]])
    nonlogistical_hold <- stand_support == "held_sampling_impractical" &
      impractical %in% CASCADE_VEG_NONLOGISTICAL_HOLD_CODES & !is.na(event_date)
    later_nonlogistical <- vapply(seq_along(contributing), function(i)
      any(plot_id == contributing[i] & nonlogistical_hold &
            as.numeric(event_date) > as.numeric(at[i])), logical(1))
    list(
      plot_events = length(sel$disposition),
      admitted_events = sum(sel$disposition == "admit"),
      absence_events = sum(sel$disposition == "absence"),
      excluded_events = cascade_veg_count_string(
        sel$disposition[!sel$disposition %in% c("admit", "absence")]),
      selected_plots = nrow(s),
      selected_absence_plots = sum(s$disposition == "absence"),
      selected_vintage_plots = sum(s$support %in% c("held_opportunity_unknown",
                                                    CASCADE_VEG_LEGACY_SCHEMA_STATE)),
      later_held_plots = sum(s$later_held %in% TRUE),
      no_admissible_event_plots = length(setdiff(record_ids, s$plotID)),
      area_eligible_plots = sum(record_ids %in% s$plotID),
      event_year_min = if (length(years)) as.numeric(min(years)) else NA_real_,
      event_year_median = if (length(years)) as.numeric(stats::median(years)) else NA_real_,
      event_year_max = if (length(years)) as.numeric(max(years)) else NA_real_,
      later_nonlogistical_hold_plots = sum(later_nonlogistical),
      # Ruling V3-4: sibling row flags inside the stand snapshot, counted for
      # review and not applied; NA when the contract carries no such column.
      superseded_rows = flag_count(sel$snapshot, "superseded_in_event",
                                   function(x) x %in% TRUE),
      duplicate_rows = flag_count(sel$snapshot, "duplicate_of_uid",
                                  function(x) !cascade_veg_blank(x)))
  }
  flag_count <- function(snap, column, flagged) {
    if (!column %in% names(trees)) return(NA_integer_)
    if (is.null(snap) || !nrow(snap)) return(0L)
    sum(flagged(snap[[column]]))
  }
  base <- list(record_plots = length(record_ids),
               matched_record_plots = length(record_ids) - length(unmatched_ids),
               unmatched_record_plots = length(unmatched_ids),
               unmatched_record_rows = sum(as.character(trees$plotID) %in% unmatched_ids))
  if (length(unmatched_ids)) {
    # No type is resolved for an unsupported site; the event audit is reported
    # on the tree channel, the classification default when no evidence exists,
    # and nothing is selected because no estimate is formed.
    empty <- data.frame(plotID = character(), eventID = character(),
                        event_date = as.Date(character()), disposition = character(),
                        support = character(), later_held = logical(),
                        stringsAsFactors = FALSE)
    audit <- audit_for(list(
      channel = "tree", selected = empty,
      disposition = cascade_veg_event_disposition(plots, trees, "tree", site, shape)))
    return(c(list(supported = FALSE, type = NA_character_, channel = NA_character_,
                  stand = NULL, structure = NULL), base, list(audit = audit)))
  }
  selection <- list(
    tree = cascade_veg_event_selection(plots, trees, "tree", site, event_date, shape),
    shrub = cascade_veg_event_selection(plots, trees, "shrub", site, event_date, shape))
  # Ruling R4: each component comes from its own channel's selection through
  # the unchanged classifier; the legacy comparison then decides the type.
  tree_evidence <- cascade_structure_evidence(selection$tree$snapshot,
                                              selection$tree$design)
  shrub_evidence <- cascade_structure_evidence(selection$shrub$snapshot,
                                               selection$shrub$design)
  tree_ba <- as.numeric(tree_evidence$tree_ba_ha)
  shrub_ba <- as.numeric(shrub_evidence$shrub_ba_ha)
  type <- if (tree_ba == 0 && shrub_ba == 0) "forest" else
    if (tree_ba >= shrub_ba) "forest" else "shrubland"
  channel <- if (identical(type, "forest")) "tree" else "shrub"
  spec <- cascade_size_spec(type)
  chosen <- selection[[channel]]
  per_plot <- cascade_stand_by_plot(chosen$snapshot, chosen$design, spec)
  stand <- cascade_stand_site(chosen$snapshot, chosen$design, spec)
  contributing <- if (is.null(per_plot)) character() else as.character(per_plot$plotID)
  c(list(supported = TRUE, type = type, channel = channel, stand = stand,
         structure = list(tree_ba_ha = tree_ba, shrub_ba_ha = shrub_ba,
                          tree_n_plots = as.integer(tree_evidence$tree_n_plots),
                          shrub_n_plots = as.integer(shrub_evidence$shrub_n_plots))),
    base, list(audit = audit_for(chosen, contributing)))
}

# ---------------------------------------------------------------------------
# Per-product release basis (audit F16). NEON RELEASE-2026 holds observational
# (OS) data collected through 2024-12 and instrumented (IS) data through 2025-06
# (https://www.neonscience.org/release-2026). Every Driver product is an OS
# product, so a contributed month after 2024-12 cannot come from RELEASE-2026
# and is provisional whatever the bundle records. Update these two constants
# when NEON publishes the next release. The release, DOI and schema fields are
# read only from what each sibling bundle itself records; nothing is inferred.
# ---------------------------------------------------------------------------
CASCADE_RELEASE_LATEST <- "RELEASE-2026"
CASCADE_RELEASE_OS_THROUGH <- "2024-12"
CASCADE_RELEASE_DATE_FIELDS <- c("collectDate", "date", "startDate", "endDate", "setDate")
CASCADE_RELEASE_UNRECORDED <- "unrecorded"

cascade_release_values <- function(x) {
  x <- unique(trimws(as.character(unlist(x, use.names = FALSE))))
  sort(x[!is.na(x) & nzchar(x)], method = "radix")
}
cascade_release_pick <- function(obj, field)
  if (is.list(obj) && !is.data.frame(obj)) obj[[field]] else NULL

# Release, DOI and schema/contract identifiers one bundle records about itself.
cascade_bundle_release_fields <- function(b) {
  meta <- cascade_release_pick(b, "meta")
  contract <- cascade_release_pick(b, "contract")
  receipt <- cascade_release_pick(meta, "source_receipt")
  doi <- cascade_release_values(list(cascade_release_pick(meta, "doi"),
                                     cascade_release_pick(receipt, "release_doi"),
                                     cascade_release_pick(contract, "doi")))
  doi <- unique(sub("^https?://(dx[.])?doi[.]org/", "", doi))
  list(
    release = cascade_release_values(list(cascade_release_pick(meta, "release"),
                                          cascade_release_pick(meta, "neon_release"),
                                          cascade_release_pick(receipt, "neon_release"),
                                          cascade_release_pick(contract, "release"))),
    doi = doi[grepl("^10[.][0-9]{4,}/", doi)],
    schema = cascade_release_values(list(cascade_release_pick(contract, "id"),
                                         cascade_release_pick(meta, "contract_id"),
                                         cascade_release_pick(meta, "schema_version"))))
}

# Contributed collection periods of one bundle inside the build window, as
# month indices (year * 12 + month). A table without a date field contributes
# its year column at year precision (lo = January, hi = December of that year).
cascade_bundle_periods <- function(b, min_year, last_year) {
  tables <- if (is.data.frame(b)) list(b) else if (is.list(b)) Filter(is.data.frame, b) else list()
  as_date <- function(x) tryCatch(suppressWarnings(as.Date(x)), error = function(e) as.Date(rep(NA, length(x))))
  one <- function(t) {
    field <- intersect(CASCADE_RELEASE_DATE_FIELDS, names(t))
    if (length(field)) {
      d <- as_date(t[[field[1]]])
      d <- d[!is.na(d)]
      y <- as.integer(format(d, "%Y"))
      m <- y * 12L + as.integer(format(d, "%m"))
      return(data.frame(lo = m, hi = m, precision = rep("month", length(m)))[y >= min_year & y <= last_year, , drop = FALSE])
    }
    if (!"year" %in% names(t)) return(NULL)
    y <- suppressWarnings(as.integer(t[["year"]]))
    y <- unique(y[is.finite(y) & y >= min_year & y <= last_year])
    data.frame(lo = y * 12L + 1L, hi = y * 12L + 12L, precision = rep("year", length(y)))
  }
  do.call(rbind, c(list(data.frame(lo = integer(), hi = integer(), precision = character())),
                   lapply(tables, one)))
}

# One product row: release (sorted distinct values the bundles record, plus
# "unrecorded" when any in-scope bundle records none), doi and schema (NA when
# no bundle records one), data_through (latest contributed period) and
# provisional_from (first contributed period after os_through, NA when none).
# Periods print as YYYY-MM, or YYYY when the bundle carries only a year.
cascade_product_release <- function(bundles, min_year, last_year,
                                    os_through = CASCADE_RELEASE_OS_THROUGH) {
  bundles <- Filter(Negate(is.null), bundles)
  fields <- lapply(bundles, cascade_bundle_release_fields)
  field_values <- function(name) cascade_release_values(lapply(fields, `[[`, name))
  unrecorded <- !length(bundles) || any(vapply(fields, function(f) !length(f$release), logical(1)))
  release <- paste(c(field_values("release"), if (unrecorded) CASCADE_RELEASE_UNRECORDED), collapse = "; ")
  join_or_na <- function(x) if (length(x)) paste(x, collapse = "; ") else NA_character_
  periods <- do.call(rbind, c(list(data.frame(lo = integer(), hi = integer(), precision = character())),
                              lapply(bundles, cascade_bundle_periods, min_year = min_year, last_year = last_year)))
  label <- function(i) {
    if (!length(i)) return(NA_character_)
    year <- (periods$lo[i] - 1L) %/% 12L
    if (periods$precision[i] == "year") return(sprintf("%04d", year))
    sprintf("%04d-%02d", year, periods$lo[i] - year * 12L)
  }
  cut_parts <- as.integer(strsplit(os_through, "-", fixed = TRUE)[[1]])
  cutoff <- cut_parts[1] * 12L + cut_parts[2]
  # Prefer month precision on ties so a dated table outranks a year-only one.
  by_hi <- order(-periods$hi, periods$precision != "month")
  later <- which(periods$hi > cutoff)
  by_lo <- later[order(periods$lo[later], periods$precision[later] != "month")]
  data.frame(release = release, doi = join_or_na(field_values("doi")),
             schema = join_or_na(field_values("schema")),
             data_through = label(utils::head(by_hi, 1L)),
             provisional_from = label(utils::head(by_lo, 1L)),
             stringsAsFactors = FALSE)
}
