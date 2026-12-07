# Coverage-regression gate: compare a rebuilt candidate data/cascade.rds with
# the committed baseline BEFORE the candidate is staged for publication.
#
# Usage:
#   Rscript --vanilla scripts/check_coverage_regression.R <baseline.rds> <candidate.rds>
#     [--overrides <tsv>] [--summary <markdown path to append>]
#
# Exit status: 0 PASS, 1 REFUSE, 2 usage error or malformed input.
#
# This script deserializes RDS, so it belongs in the read-only build job only,
# never in the write-enabled publisher. It never edits, stages, or publishes.
#
# What is compared (base R only; no package dependencies):
#   Product rules, per product signal (mammal_cpue, plant_richness, bird_index,
#   greenup_doy, mosq_activity, beetle_activity), per climate signal (temp,
#   precip, temp_spring, precip_winter, precip_monsoon; product "climate"), and
#   for the vegetation context value site_meta$veg_ba_ha (product "veg"):
#     site_years      finite site-years (veg: finite sites) fell by MORE than 10%
#     n_sites         distinct sites with a finite value fell by MORE than 10%
#     max_year        the latest year with a finite value moved backward
#     product_absent  a signal that had any finite value now has none (this rule
#                     replaces the three above for that signal, so one loss is
#                     reported once)
#   Boundary rule: a drop is refused only when (baseline - candidate) * 10 >
#   baseline, in exact integer arithmetic. An exact 10% drop passes; 10.1%
#   refuses. Any rise, and any unchanged count, passes.
#   Small mammals, plants, birds and mosquitoes are each product app's own
#   yearly number, read from its feed (data/annual_signals.rds). A year the
#   app marks thin is NA in the analysis table, so it is not a finite site-year
#   here; it stays in annual_long, which this gate does not count. A switch
#   from the Atlas's own series to a feed can therefore lower a count, and a
#   lowered count past 10% is refused like any other.
#
#   Vegetation parity rules, per site in site_meta (both sides finite unless said):
#     veg_ba_ha    |candidate - baseline| > 15% of |baseline| (either direction)
#     veg_n_plots  candidate < 80% of baseline (5 * candidate < 4 * baseline)
#     veg_type     a non-missing class changes, or goes missing
#     veg_absent   veg_ba_ha goes finite to NA (or the site leaves site_meta);
#                  replaces the other three rules for that site
#   A site going NA to finite is a rise and passes.
#
# Overrides (data/coverage-overrides.tsv, tab separated, header row required,
# columns in this order):
#   product        mammal, plant, bird, phe, mosq, beetle, climate, veg
#   signal         the refused signal, as the "Rule hits" table prints it: one
#                  of the product's signals above for the four product rules
#                  (climate has five, so two climate signals can refuse the
#                  same rule with the same values); the rule's own name for the
#                  four veg_* parity rules
#   rule           one of the eight rule names above
#   scope          "*" for the four product rules; a 4-letter site code for the
#                  four veg_* parity rules (those require product "veg")
#   baseline_value, candidate_value
#                  the exact transition being approved, copied from the gate's
#                  "Rule hits" table or override template. An absent value is
#                  written NA (product_absent and veg_absent have candidate NA).
#                  Value types by rule: site_years, n_sites, max_year,
#                  veg_n_plots, product_absent are integers and match exactly;
#                  veg_ba_ha and veg_absent are numbers and match within a
#                  relative tolerance of 1e-6 of the gate's value (rows are
#                  pasted from a printed report with up to 10 significant
#                  digits); veg_type is a string and matches exactly.
#   data_identity  32 lowercase hex: the identity of the sibling data the
#                  CANDIDATE was built from. It is the md5 of the lines
#                  "relative_path<TAB>md5<TAB>bytes", one per input the build
#                  recorded for that sibling in meta$source_inputs, sorted in
#                  C-locale byte order, each line ending in a newline. Those
#                  inputs are every file the build reads from a sibling: for
#                  small mammals, plants, birds and mosquitoes its feed file
#                  data/annual_signals.rds (plus data/env/*.rds for Small
#                  Mammal), for the others its data/sites/*.rds (the build's
#                  git-archive snapshot holds nothing else). veg keys
#                  to the vegetation sibling; climate keys to the Small Mammal
#                  sibling, because the climate overlays ride in its data/env,
#                  so climate and mammal rows share one identity and a change
#                  to any of that sibling's inputs stales both.
#   source_commit  40-hex sibling commit the row was written at. Informational
#                  only: shown beside the candidate's commit, never matched.
#   approved_by, approved_on
#                  the approver's name and a real YYYY-MM-DD date. A row with
#                  either one empty awaits approval and bypasses nothing.
#   reason         non-empty and not the template's <reason> placeholder (last,
#                  so the empty approval columns sit inside the row)
# A refusal is bypassed only by an approved row whose product, signal, rule,
# scope and data_identity equal the refusal and the candidate exactly AND whose
# baseline_value and candidate_value equal the refused transition. A sibling
# merge that leaves every recorded input byte-identical (docs, code, index
# files) keeps the identity, so the row still applies. A row whose
# data_identity differs from the candidate's, or whose key matches but whose
# values differ (for example after a reader change on the same sibling
# data), is STALE and bypasses nothing, so an approval covers only the
# transition a reviewer saw, on the data it saw. Any malformed row (including
# an empty or unparsable value for a numeric rule), a missing or unknown
# column, the retired source_commit-keyed header, or a duplicate row is exit 2.
#
# Result changes (report only; never changes the exit status): after the rule
# hits, the report counts, per pairing, the site-pairings in suite_links whose
# n, tier or verdict changed, and lists every pooled row whose sites, k, p,
# p_holm or poolable changed. The Atlas's own tables are read under those names:
# a stated link's pairing is its driver -> response at its lag (keyed on site,
# response, driver and lag) and its verdict is its vote (+1 went the stated
# way, -1 the other way, 0 flat); a pooled row is keyed on its unit and class,
# with sites = sites_voting, k = went (sites that went the stated way), p =
# p_sign, p_holm, and poolable = holds (the count across sites holds).

GATE_SIGNALS <- data.frame(
  product = c("mammal", "plant", "bird", "phe", "mosq", "beetle",
              "climate", "climate", "climate", "climate", "climate", "veg"),
  signal = c("mammal_cpue", "plant_richness", "bird_index", "greenup_doy",
             "mosq_activity", "beetle_activity", "temp", "precip",
             "temp_spring", "precip_winter", "precip_monsoon", "veg_ba_ha"),
  stringsAsFactors = FALSE)
# The sibling whose recorded inputs (meta$source_inputs) and commit
# (meta$source_products) an override row for each product keys to.
SOURCE_SIBLING <- c(mammal = "mammal", plant = "plant", bird = "bird",
                    phe = "phe", mosq = "mosq", beetle = "beetle",
                    climate = "mammal", veg = "veg")
SIBLINGS <- unique(unname(SOURCE_SIBLING))
PRODUCT_RULES <- c("site_years", "n_sites", "max_year", "product_absent")
VEG_RULES <- c("veg_ba_ha", "veg_n_plots", "veg_type", "veg_absent")
OVERRIDE_COLUMNS <- c("product", "signal", "rule", "scope", "baseline_value",
                      "candidate_value", "data_identity", "source_commit",
                      "approved_by", "approved_on", "reason")
# The schema before 2026-12-04, keyed to the sibling commit. Named only so the
# error can say what to do.
RETIRED_OVERRIDE_COLUMNS <- c("product", "rule", "scope", "baseline_value",
                              "candidate_value", "source_commit", "reason",
                              "approved_by", "approved_on")
INPUT_COLUMNS <- c("product", "relative_path", "md5", "bytes")
INTEGER_VALUE_RULES <- c("site_years", "n_sites", "max_year", "veg_n_plots",
                         "product_absent")
NUMERIC_VALUE_RULES <- c("veg_ba_ha", "veg_absent")
STRING_VALUE_RULES <- "veg_type"
VALUE_REL_TOLERANCE <- 1e-6
RESULT_REL_TOLERANCE <- 1e-9

# Paste-ready rendering: NA, integers in full, other numbers to 10 significant
# digits without scientific notation, strings as is.
fmt_value <- function(x) {
  if (length(x) != 1L || is.na(x)) return("NA")
  if (is.character(x)) return(x)
  if (x == round(x) && abs(x) < 1e15) return(format(x, scientific = FALSE, trim = TRUE))
  format(signif(x, 10), digits = 10, scientific = FALSE, trim = TRUE)
}
# Parse one override value field for a rule; returns list(ok, value).
parse_value <- function(rule, text) {
  if (identical(text, "NA"))
    return(list(ok = TRUE, value = if (rule %in% STRING_VALUE_RULES) NA_character_ else NA_real_))
  if (!nzchar(text)) return(list(ok = FALSE))
  if (rule %in% INTEGER_VALUE_RULES) {
    if (!grepl("^-?[0-9]+$", text)) return(list(ok = FALSE))
    return(list(ok = TRUE, value = as.numeric(text)))
  }
  if (rule %in% NUMERIC_VALUE_RULES) {
    v <- suppressWarnings(as.numeric(text))
    if (!grepl("^-?([0-9]+[.]?[0-9]*|[.][0-9]+)([eE][-+]?[0-9]+)?$", text) || !is.finite(v))
      return(list(ok = FALSE))
    return(list(ok = TRUE, value = v))
  }
  list(ok = TRUE, value = text)
}
value_matches <- function(rule, row_value, gate_value) {
  if (is.na(row_value) || is.na(gate_value)) return(is.na(row_value) && is.na(gate_value))
  if (rule %in% STRING_VALUE_RULES) return(identical(row_value, as.character(gate_value)))
  if (rule %in% NUMERIC_VALUE_RULES)
    return(abs(row_value - gate_value) <= VALUE_REL_TOLERANCE * abs(gate_value))
  row_value == gate_value
}
DROP_TOLERANCE_TENTHS <- 1L  # 10%: refuse when (base - cand) * 10 > base
VEG_BA_TOLERANCE <- 0.15
VEG_PLOTS_FLOOR <- c(num = 4L, den = 5L)  # refuse when cand * 5 < base * 4

gate_input_error <- function(fmt, ...)
  stop(structure(class = c("gate_input_error", "error", "condition"),
                 list(message = sprintf(fmt, ...), call = NULL)))

parse_gate_args <- function(args) {
  usage <- paste("usage: check_coverage_regression.R <baseline.rds> <candidate.rds>",
                 "[--overrides <tsv>] [--summary <markdown path>]")
  positional <- character()
  overrides <- NA_character_
  summary <- NA_character_
  i <- 1L
  while (i <= length(args)) {
    a <- args[[i]]
    if (a %in% c("--overrides", "--summary")) {
      if (i == length(args) || !nzchar(args[[i + 1L]]))
        gate_input_error("%s needs a path. %s", a, usage)
      if (a == "--overrides") overrides <- args[[i + 1L]] else summary <- args[[i + 1L]]
      i <- i + 2L
    } else if (startsWith(a, "--")) {
      gate_input_error("unknown option %s. %s", a, usage)
    } else {
      positional <- c(positional, a)
      i <- i + 1L
    }
  }
  if (length(positional) != 2L) gate_input_error("%s", usage)
  list(baseline = positional[[1]], candidate = positional[[2]],
       overrides = overrides, summary = summary)
}

read_bundle <- function(path, label) {
  if (!file.exists(path) || dir.exists(path))
    gate_input_error("%s bundle not found: %s", label, path)
  x <- tryCatch(readRDS(path), error = function(e)
    gate_input_error("%s bundle is not a readable RDS (%s): %s", label,
                     conditionMessage(e), path))
  if (!is.list(x) || is.data.frame(x))
    gate_input_error("%s bundle is not a cascade bundle list: %s", label, path)
  if (!is.data.frame(x$annual) || !all(c("site", "year") %in% names(x$annual)))
    gate_input_error("%s bundle has no annual table with site and year", label)
  if (!is.data.frame(x$site_meta) || !("site" %in% names(x$site_meta)))
    gate_input_error("%s bundle has no site_meta table with site", label)
  if (anyNA(x$site_meta$site) || anyDuplicated(x$site_meta$site))
    gate_input_error("%s site_meta has missing or duplicated site codes", label)
  sp <- x$meta$source_products
  if (!is.data.frame(sp) || !all(c("product", "commit") %in% names(sp)) ||
      anyDuplicated(sp$product))
    gate_input_error("%s bundle has no usable meta$source_products", label)
  x
}

# The identity of the sibling data a bundle was built from: the md5 of the
# sorted "relative_path<TAB>md5<TAB>bytes" lines the build recorded for that
# sibling in meta$source_inputs, each line ending in a newline. NA when the
# bundle records no usable inputs for the sibling, so no row can match it.
data_identity <- function(bundle, sibling) {
  si <- bundle$meta$source_inputs
  if (!is.data.frame(si) || !all(INPUT_COLUMNS %in% names(si))) return(NA_character_)
  rows <- si[!is.na(si$product) & as.character(si$product) == sibling, , drop = FALSE]
  if (!nrow(rows)) return(NA_character_)
  path <- as.character(rows$relative_path)
  md5 <- tolower(as.character(rows$md5))
  bytes <- suppressWarnings(as.numeric(rows$bytes))
  if (anyNA(path) || anyNA(md5) || !all(is.finite(bytes)) || anyDuplicated(path))
    return(NA_character_)
  lines <- sort(paste(path, md5, sprintf("%.0f", bytes), sep = "\t"), method = "radix")
  f <- tempfile("coverage-gate-identity-")
  on.exit(unlink(f), add = TRUE)
  writeBin(charToRaw(paste0(lines, "\n", collapse = "")), f)
  unname(tools::md5sum(f))
}
sibling_commit <- function(bundle, sibling) {
  sp <- bundle$meta$source_products
  hit <- sp$commit[sp$product == sibling]
  if (length(hit) != 1L || is.na(hit)) NA_character_ else as.character(hit)
}

signal_coverage <- function(bundle, product, signal) {
  if (product == "veg") {
    sm <- bundle$site_meta
    v <- if (signal %in% names(sm)) suppressWarnings(as.numeric(sm[[signal]])) else
      rep(NA_real_, nrow(sm))
    ok <- is.finite(v)
    n <- sum(ok)
    return(list(site_years = n, n_sites = length(unique(sm$site[ok])),
                max_year = NA_integer_))
  }
  an <- bundle$annual
  v <- if (signal %in% names(an)) suppressWarnings(as.numeric(an[[signal]])) else
    rep(NA_real_, nrow(an))
  ok <- is.finite(v)
  yrs <- suppressWarnings(as.integer(an$year[ok]))
  list(site_years = sum(ok), n_sites = length(unique(an$site[ok])),
       max_year = if (any(ok)) max(yrs, na.rm = TRUE) else NA_integer_)
}

# TRUE when the drop from base to cand exceeds the tolerance (exact integers).
drop_exceeds <- function(base, cand)
  (base - cand) * 10 > base * DROP_TOLERANCE_TENTHS

compare_products <- function(base, cand) {
  rows <- list()
  refusals <- list()
  for (k in seq_len(nrow(GATE_SIGNALS))) {
    p <- GATE_SIGNALS$product[[k]]
    s <- GATE_SIGNALS$signal[[k]]
    b <- signal_coverage(base, p, s)
    c <- signal_coverage(cand, p, s)
    hit <- character()
    if (b$site_years > 0 && c$site_years == 0) {
      hit <- "product_absent"
      refusals[[length(refusals) + 1L]] <- list(
        product = p, rule = "product_absent", scope = "*", signal = s,
        base_val = b$site_years, cand_val = NA_real_)
    } else {
      if (drop_exceeds(b$site_years, c$site_years)) {
        hit <- c(hit, "site_years")
        refusals[[length(refusals) + 1L]] <- list(
          product = p, rule = "site_years", scope = "*", signal = s,
          base_val = b$site_years, cand_val = c$site_years)
      }
      if (drop_exceeds(b$n_sites, c$n_sites)) {
        hit <- c(hit, "n_sites")
        refusals[[length(refusals) + 1L]] <- list(
          product = p, rule = "n_sites", scope = "*", signal = s,
          base_val = b$n_sites, cand_val = c$n_sites)
      }
      if (!is.na(b$max_year) && !is.na(c$max_year) && c$max_year < b$max_year) {
        hit <- c(hit, "max_year")
        refusals[[length(refusals) + 1L]] <- list(
          product = p, rule = "max_year", scope = "*", signal = s,
          base_val = b$max_year, cand_val = c$max_year)
      }
    }
    trend <- if (length(hit)) "refuse" else if (
      c$site_years > b$site_years || c$n_sites > b$n_sites ||
      (!is.na(c$max_year) && (is.na(b$max_year) || c$max_year > b$max_year))) "rise" else if (
      c$site_years == b$site_years && c$n_sites == b$n_sites) "unchanged" else
      "drop within tolerance"
    rows[[k]] <- data.frame(
      product = p, signal = s, base_site_years = b$site_years,
      cand_site_years = c$site_years, base_sites = b$n_sites, cand_sites = c$n_sites,
      base_max_year = b$max_year, cand_max_year = c$max_year,
      rules = paste(hit, collapse = ","), trend = trend, stringsAsFactors = FALSE)
  }
  list(table = do.call(rbind, rows), refusals = refusals)
}

veg_frame <- function(bundle) {
  sm <- bundle$site_meta
  col <- function(name, fn) if (name %in% names(sm)) fn(sm[[name]]) else
    fn(rep(NA, nrow(sm)))
  data.frame(site = as.character(sm$site),
             ba = col("veg_ba_ha", function(x) suppressWarnings(as.numeric(x))),
             plots = col("veg_n_plots", function(x) suppressWarnings(as.numeric(x))),
             type = col("veg_type", function(x) {
               x <- as.character(x)
               x[!is.na(x) & !nzchar(x)] <- NA_character_
               x
             }), stringsAsFactors = FALSE)
}

compare_veg <- function(base, cand) {
  b <- veg_frame(base)
  c <- veg_frame(cand)
  m <- merge(b, c, by = "site", all = TRUE, suffixes = c("_b", "_c"), sort = TRUE)
  refusals <- list()
  m$rules <- ""
  add <- function(i, rule, field_b, field_c) {
    refusals[[length(refusals) + 1L]] <<- list(
      product = "veg", rule = rule, scope = m$site[[i]], signal = rule,
      base_val = field_b, cand_val = field_c)
    m$rules[[i]] <<- paste(c(if (nzchar(m$rules[[i]])) m$rules[[i]], rule), collapse = ",")
  }
  for (i in seq_len(nrow(m))) {
    if (is.finite(m$ba_b[[i]]) && !is.finite(m$ba_c[[i]])) {
      add(i, "veg_absent", m$ba_b[[i]], m$ba_c[[i]])
      next
    }
    if (is.finite(m$ba_b[[i]]) && is.finite(m$ba_c[[i]]) &&
        abs(m$ba_c[[i]] - m$ba_b[[i]]) > VEG_BA_TOLERANCE * abs(m$ba_b[[i]]))
      add(i, "veg_ba_ha", m$ba_b[[i]], m$ba_c[[i]])
    if (is.finite(m$plots_b[[i]]) &&
        (!is.finite(m$plots_c[[i]]) ||
         m$plots_c[[i]] * VEG_PLOTS_FLOOR[["den"]] < m$plots_b[[i]] * VEG_PLOTS_FLOOR[["num"]]))
      add(i, "veg_n_plots", m$plots_b[[i]], m$plots_c[[i]])
    if (!is.na(m$type_b[[i]]) && !identical(m$type_b[[i]], m$type_c[[i]]))
      add(i, "veg_type", m$type_b[[i]], m$type_c[[i]])
  }
  same_num <- function(x, y) (is.na(x) & is.na(y)) |
    (!is.na(x) & !is.na(y) & abs(x - y) <= 1e-9 * pmax(1, abs(x)))
  same_chr <- function(x, y) (is.na(x) & is.na(y)) | (!is.na(x) & !is.na(y) & x == y)
  moved <- !(same_num(m$ba_b, m$ba_c) & same_num(m$plots_b, m$plots_c) &
               same_chr(m$type_b, m$type_c))
  list(table = m[moved, , drop = FALSE], refusals = refusals)
}

# strsplit drops trailing empty fields; the sentinel keeps them, so a row whose
# last field is empty fails the width check instead of shifting columns.
split_fields <- function(line) {
  f <- strsplit(paste0(line, "\t."), "\t", fixed = TRUE)[[1]]
  f[-length(f)]
}
is_placeholder <- function(x) grepl("^<[^>]*>$", x)

read_overrides <- function(path) {
  empty <- as.data.frame(stats::setNames(
    replicate(length(OVERRIDE_COLUMNS), character(), simplify = FALSE),
    OVERRIDE_COLUMNS), stringsAsFactors = FALSE)
  empty$approved <- logical()
  if (is.na(path)) return(empty)
  if (!file.exists(path) || dir.exists(path))
    gate_input_error("overrides file not found: %s", path)
  lines <- readLines(path, warn = FALSE, encoding = "UTF-8")
  lines <- sub("\r$", "", lines)
  lines <- lines[nzchar(trimws(lines))]
  if (!length(lines)) gate_input_error("overrides file has no header row: %s", path)
  split <- lapply(lines, split_fields)
  header <- split[[1]]
  if (identical(header, RETIRED_OVERRIDE_COLUMNS))
    gate_input_error(paste(
      "overrides file uses the retired schema keyed to source_commit. Rows now key to",
      "data_identity; the header must be exactly: %s. Re-key each row from the override",
      "template of a current gate summary."), paste(OVERRIDE_COLUMNS, collapse = " "))
  if (!identical(header, OVERRIDE_COLUMNS))
    gate_input_error("overrides header must be exactly: %s (got: %s)",
                     paste(OVERRIDE_COLUMNS, collapse = " "), paste(header, collapse = " "))
  body <- split[-1]
  if (!length(body)) return(empty)
  widths <- lengths(body)
  if (any(widths != length(OVERRIDE_COLUMNS)))
    gate_input_error("overrides row(s) %s do not have %d tab-separated fields",
                     paste(which(widths != length(OVERRIDE_COLUMNS)) + 1L, collapse = ", "),
                     length(OVERRIDE_COLUMNS))
  ov <- as.data.frame(do.call(rbind, body), stringsAsFactors = FALSE)
  names(ov) <- OVERRIDE_COLUMNS
  ov[] <- lapply(ov, trimws)
  for (i in seq_len(nrow(ov))) {
    r <- ov[i, ]
    where <- sprintf("overrides row %d", i + 1L)
    if (!(r$product %in% names(SOURCE_SIBLING)))
      gate_input_error("%s: unknown product '%s'", where, r$product)
    if (!(r$rule %in% c(PRODUCT_RULES, VEG_RULES)))
      gate_input_error("%s: unknown rule '%s'", where, r$rule)
    if (r$rule %in% VEG_RULES) {
      if (r$product != "veg")
        gate_input_error("%s: rule %s needs product veg", where, r$rule)
      if (r$signal != r$rule)
        gate_input_error("%s: parity rule %s needs signal %s, got '%s'",
                         where, r$rule, r$rule, r$signal)
      if (!grepl("^[A-Z]{4}$", r$scope))
        gate_input_error("%s: rule %s needs a 4-letter site scope, got '%s'",
                         where, r$rule, r$scope)
    } else {
      if (!any(GATE_SIGNALS$product == r$product & GATE_SIGNALS$signal == r$signal))
        gate_input_error("%s: '%s' is not a gated signal of product %s (one of: %s)",
                         where, r$signal, r$product,
                         paste(GATE_SIGNALS$signal[GATE_SIGNALS$product == r$product], collapse = ", "))
      if (r$scope != "*")
        gate_input_error("%s: product rule %s needs scope '*', got '%s'",
                         where, r$rule, r$scope)
    }
    if (!grepl("^[0-9a-f]{32}$", r$data_identity))
      gate_input_error("%s: data_identity must be 32 lowercase hex, got '%s'",
                       where, r$data_identity)
    if (!grepl("^[0-9a-f]{40}$", r$source_commit))
      gate_input_error("%s: source_commit must be 40 lowercase hex, got '%s'",
                       where, r$source_commit)
    if (!nzchar(r$reason) || is_placeholder(r$reason))
      gate_input_error("%s: reason must be filled in (got '%s')", where, r$reason)
    if (nzchar(r$approved_by) && is_placeholder(r$approved_by))
      gate_input_error("%s: approved_by is a template placeholder ('%s'); leave it empty until the approver fills it",
                       where, r$approved_by)
    if (nzchar(r$approved_on)) {
      d <- if (grepl("^[0-9]{4}-[0-9]{2}-[0-9]{2}$", r$approved_on))
        as.Date(r$approved_on, format = "%Y-%m-%d") else as.Date(NA)
      if (is.na(d) || format(d, "%Y-%m-%d") != r$approved_on)
        gate_input_error("%s: approved_on must be empty or a real YYYY-MM-DD date, got '%s'",
                         where, r$approved_on)
    }
    for (field in c("baseline_value", "candidate_value"))
      if (!parse_value(r$rule, r[[field]])$ok)
        gate_input_error("%s: %s '%s' is not a valid %s value for rule %s (write NA for absent)",
                         where, field, r[[field]],
                         if (r$rule %in% INTEGER_VALUE_RULES) "integer" else
                           if (r$rule %in% NUMERIC_VALUE_RULES) "numeric" else "string",
                         r$rule)
  }
  key <- paste(ov$product, ov$signal, ov$rule, ov$scope, ov$baseline_value,
               ov$candidate_value, ov$data_identity, sep = "|")
  if (anyDuplicated(key))
    gate_input_error("overrides file repeats a row (same product, signal, rule, scope, values and data_identity)")
  ov$approved <- nzchar(ov$approved_by) & nzchar(ov$approved_on)
  ov
}

md_escape <- function(x) gsub("|", "\\|", as.character(x), fixed = TRUE)
md_table <- function(header, rows) {
  if (!length(rows)) return(character())
  c(paste0("| ", paste(header, collapse = " | "), " |"),
    paste0("|", paste(rep("---", length(header)), collapse = "|"), "|"),
    vapply(rows, function(r) paste0("| ", paste(md_escape(r), collapse = " | "), " |"),
           character(1)))
}

# ---- Result changes (report only) ----------------------------------------------
same_num_values <- function(a, b) {
  a <- suppressWarnings(as.numeric(a))
  b <- suppressWarnings(as.numeric(b))
  eq <- !is.na(a) & !is.na(b) &
    (a == b | abs(a - b) <= RESULT_REL_TOLERANCE * pmax(1, abs(a)))
  eq[is.na(eq)] <- FALSE
  (is.na(a) & is.na(b)) | eq
}
same_chr_values <- function(a, b) {
  a <- as.character(a)
  b <- as.character(b)
  (is.na(a) & is.na(b)) | (!is.na(a) & !is.na(b) & a == b)
}
same_cell <- function(a, b) {
  if (is.numeric(a) && is.numeric(b)) same_num_values(a, b) else same_chr_values(a, b)
}
fmt_result <- function(x) {
  if (length(x) != 1L || is.na(x)) return("NA")
  if (is.logical(x)) return(if (x) "TRUE" else "FALSE")
  if (is.numeric(x)) {
    if (x == round(x) && abs(x) < 1e15) return(format(x, scientific = FALSE, trim = TRUE))
    return(sprintf("%.6g", x))
  }
  as.character(x)
}
pairing_label <- function(from, to, lag) sprintf("%s -> %s (lag %s)", from, to, lag)

# The Atlas's own column names, read under the names this section compares. A
# table that already has the generic columns, or lacks the Atlas's, is returned
# as it is, so the need checks below still decide what can be compared.
links_view <- function(x) {
  atlas <- c("site", "response", "driver", "lag", "n", "tier", "vote")
  if (!is.data.frame(x) || all(c("from", "to", "verdict") %in% names(x)) ||
      !all(atlas %in% names(x))) return(x)
  x$from <- as.character(x$driver)
  x$to <- as.character(x$response)
  x$verdict <- as.character(x$vote)
  x
}
pooled_view <- function(x) {
  atlas <- c("unit", "class", "kind", "expected", "response", "lag",
             "sites_voting", "went", "p_sign", "p_holm", "holds")
  if (!is.data.frame(x) || all(c("from", "to", "lag", "sites", "k", "p") %in% names(x)) ||
      !all(atlas %in% names(x))) return(x)
  x$from <- sprintf("%s (%s)", x$kind, x$expected)
  x$to <- as.character(x$response)
  x$sites <- x$sites_voting
  x$k <- x$went
  x$p <- x$p_sign
  x$poolable <- x$holds
  x$pool_class <- as.character(x$class)
  x$pool_key <- paste(x$unit, x$class, sep = "\r")
  x
}

link_changes <- function(base, cand) {
  need <- c("site", "from", "to", "lag", "n", "tier", "verdict")
  usable <- function(x) is.data.frame(x) && nrow(x) > 0 && all(need %in% names(x))
  lb <- links_view(base$suite_links)
  lc <- links_view(cand$suite_links)
  if (!usable(lb) || !usable(lc))
    return(sprintf("No site-pairing comparison: no suite_links rows with %s in the %s.",
                   paste(need, collapse = ", "),
                   paste(c(if (!usable(lb)) "baseline", if (!usable(lc)) "candidate"),
                         collapse = " or the ")))
  key <- function(x) paste(x$from, x$to, x$lag, x$site, sep = "\r")
  if (anyDuplicated(key(lb)) || anyDuplicated(key(lc)))
    stop("suite_links repeats a (site, from, to, lag) row")
  lb <- lb[, need]
  lc <- lc[, need]
  lb$in_b <- TRUE
  lc$in_c <- TRUE
  m <- merge(lb, lc, by = c("site", "from", "to", "lag"), all = TRUE,
             suffixes = c("_b", "_c"), sort = FALSE)
  m$in_b <- m$in_b %in% TRUE
  m$in_c <- m$in_c %in% TRUE
  both <- m$in_b & m$in_c
  n_chg <- both & !same_num_values(m$n_b, m$n_c)
  tier_chg <- both & !same_chr_values(m$tier_b, m$tier_c)
  verdict_chg <- both & !same_chr_values(m$verdict_b, m$verdict_c)
  added <- !m$in_b & m$in_c
  removed <- m$in_b & !m$in_c
  pair <- pairing_label(m$from, m$to, m$lag)
  order_seen <- unique(c(pairing_label(lc$from, lc$to, lc$lag),
                         pairing_label(lb$from, lb$to, lb$lag)))
  rows <- list()
  for (p in order_seen) {
    idx <- pair == p
    if (!any(idx & (n_chg | tier_chg | verdict_chg | added | removed))) next
    moves <- idx & tier_chg
    move_text <- if (!any(moves)) "none" else {
      t <- table(paste(m$tier_b[moves], "->", m$tier_c[moves]))
      paste(sprintf("%s %d", names(t), as.integer(t)), collapse = "; ")
    }
    rows[[length(rows) + 1L]] <- c(
      p, sprintf("%d -> %d", sum(idx & m$in_b), sum(idx & m$in_c)),
      sum(idx & n_chg), sum(idx & tier_chg), sum(idx & verdict_chg),
      sum(idx & added), sum(idx & removed), move_text)
  }
  c(sprintf("%d site-pairings in both: n changed at %d, tier at %d, verdict at %d; %d added, %d removed.",
            sum(both), sum(n_chg), sum(tier_chg), sum(verdict_chg), sum(added), sum(removed)),
    "",
    if (length(rows)) md_table(c("pairing", "site-pairings (base -> cand)", "n changed",
                                 "tier changed", "verdict changed", "added", "removed",
                                 "tier moves"), rows)
    else "No site-pairing changed n, tier or verdict.")
}

pooled_changes <- function(base, cand) {
  need <- c("from", "to", "lag", "sites", "k", "p")
  usable <- function(x) is.data.frame(x) && nrow(x) > 0 && all(need %in% names(x))
  pb <- pooled_view(base$pooled)
  pc <- pooled_view(cand$pooled)
  if (!usable(pb) || !usable(pc))
    return(sprintf("No pooled comparison: no pooled rows with %s in the %s.",
                   paste(need, collapse = ", "),
                   paste(c(if (!usable(pb)) "baseline", if (!usable(pc)) "candidate"),
                         collapse = " or the ")))
  # The Atlas keys a pooled row on its unit and class; a generic table on from, to and lag.
  atlas <- "pool_key" %in% names(pb) && "pool_key" %in% names(pc)
  key <- function(x) if (atlas) x$pool_key else paste(x$from, x$to, x$lag, sep = "\r")
  kb <- key(pb)
  kc <- key(pc)
  if (anyDuplicated(kb) || anyDuplicated(kc))
    stop(if (atlas) "pooled repeats a (unit, class) row" else "pooled repeats a (from, to, lag) row")
  shown <- c("sites", "k", "p", "p_holm", "poolable")
  compared <- c("sites", "k", "p",
                intersect(c("p_holm", "poolable"), intersect(names(pb), names(pc))))
  cell <- function(df, col) if (!nrow(df) || !(col %in% names(df))) "absent" else fmt_result(df[[col]])
  rows <- list()
  for (k in unique(c(kc, kb))) {
    rb <- pb[kb == k, , drop = FALSE]
    rc <- pc[kc == k, , drop = FALSE]
    changed <- nrow(rb) != 1L || nrow(rc) != 1L ||
      any(!vapply(compared, function(col) isTRUE(same_cell(rb[[col]], rc[[col]])), logical(1)))
    if (!changed) next
    src <- if (nrow(rc)) rc else rb
    rows[[length(rows) + 1L]] <- c(
      pairing_label(src$from, src$to, src$lag),
      if ("pool_class" %in% names(src)) src$pool_class
      else if ("expected_class" %in% names(src)) as.character(src$expected_class) else "n/a",
      vapply(shown, function(col) sprintf("%s -> %s", cell(rb, col), cell(rc, col)), character(1)))
  }
  if (!length(rows)) return("No pooled result changed sites, k, p, p_holm or poolable.")
  md_table(c("pairing", "class", "sites", "k", "p", "p_holm", "poolable"), rows)
}

result_changes_section <- function(base, cand) {
  part <- function(f, label) tryCatch(f(base, cand), error = function(e)
    sprintf("%s comparison unavailable: %s", label, conditionMessage(e)))
  c("### Result changes (report only)", "",
    "What the candidate moves in the published results, baseline -> candidate. This section never changes the gate's exit status.", "",
    "#### Site-pairings (suite_links), per pairing", "",
    "A pairing is a driver -> measure at a lag; verdict is the vote (1 went the stated way, -1 the other way, 0 flat).", "",
    part(link_changes, "Site-pairing"), "",
    "#### Pooled results (pooled)", "",
    "sites = sites voting, k = sites that went the stated way, p = the sign test's p, poolable = the count across sites holds.", "",
    part(pooled_changes, "Pooled"), "")
}

run_gate <- function(args) {
  opt <- parse_gate_args(args)
  base <- read_bundle(opt$baseline, "baseline")
  cand <- read_bundle(opt$candidate, "candidate")
  ov <- read_overrides(opt$overrides)

  prod <- compare_products(base, cand)
  veg <- compare_veg(base, cand)
  refusals <- c(prod$refusals, veg$refusals)

  id_base <- vapply(SIBLINGS, function(s) data_identity(base, s), character(1))
  id_cand <- vapply(SIBLINGS, function(s) data_identity(cand, s), character(1))
  commit_base <- vapply(SIBLINGS, function(s) sibling_commit(base, s), character(1))
  commit_cand <- vapply(SIBLINGS, function(s) sibling_commit(cand, s), character(1))

  ov$cand_identity <- unname(id_cand[SOURCE_SIBLING[ov$product]])
  ov$cand_commit <- unname(commit_cand[SOURCE_SIBLING[ov$product]])
  ov$match <- rep("", nrow(ov))
  ov$detail <- rep("", nrow(ov))
  bypassed <- logical(length(refusals))
  awaiting <- logical(length(refusals))
  for (i in seq_len(nrow(ov))) {
    if (is.na(ov$cand_identity[i]) || ov$data_identity[i] != ov$cand_identity[i]) {
      ov$match[i] <- "stale"
      ov$detail[i] <- sprintf("data identity differs: row %s, candidate %s",
                              ov$data_identity[i],
                              if (is.na(ov$cand_identity[i])) "none recorded" else ov$cand_identity[i])
      next
    }
    same_key <- which(vapply(refusals, function(r)
      r$product == ov$product[i] && r$signal == ov$signal[i] && r$rule == ov$rule[i] &&
        r$scope == ov$scope[i], logical(1)))
    if (!length(same_key)) {
      ov$match[i] <- "unused"
      next
    }
    bv <- parse_value(ov$rule[i], ov$baseline_value[i])$value
    cv <- parse_value(ov$rule[i], ov$candidate_value[i])$value
    hit <- same_key[vapply(refusals[same_key], function(r)
      value_matches(ov$rule[i], bv, r$base_val) && value_matches(ov$rule[i], cv, r$cand_val),
      logical(1))]
    if (length(hit)) {
      ov$match[i] <- "match"
      if (ov$approved[i]) bypassed[hit] <- TRUE else awaiting[hit] <- TRUE
    } else {
      ov$match[i] <- "stale_values"
      ov$detail[i] <- paste(vapply(refusals[same_key], function(r)
        sprintf("row %s -> %s, gate %s -> %s", ov$baseline_value[i], ov$candidate_value[i],
                fmt_value(r$base_val), fmt_value(r$cand_val)), character(1)),
        collapse = "; ")
    }
  }
  awaiting <- awaiting & !bypassed
  open <- refusals[!bypassed]

  # ---- Markdown report ----
  out <- c("## Coverage-regression gate", "",
           sprintf("Baseline `%s` against candidate `%s`.",
                   basename(opt$baseline), basename(opt$candidate)),
           "Drops of more than 10% in finite site-years or sites, a backward max year, or a lost product refuse; rises pass.", "")
  fmt_year <- function(y) if (is.na(y)) "n/a" else as.character(y)
  verdict_for <- function(product, signal, rules, trend) {
    if (!nzchar(rules)) return(trend)
    parts <- strsplit(rules, ",", fixed = TRUE)[[1]]
    labs <- vapply(parts, function(rule) {
      done <- any(vapply(seq_along(refusals), function(j)
        bypassed[[j]] && refusals[[j]]$product == product &&
          refusals[[j]]$signal == signal && refusals[[j]]$rule == rule,
        logical(1)))
      if (done) paste0(rule, " (overridden)") else rule
    }, character(1))
    if (all(grepl("overridden", labs))) paste("PASS by override:", paste(labs, collapse = ", "))
    else paste("REFUSE:", paste(labs, collapse = ", "))
  }
  t <- prod$table
  out <- c(out, "### Product coverage", "",
           md_table(c("product", "signal", "site-years (base -> cand)",
                      "sites (base -> cand)", "max year (base -> cand)", "verdict"),
                    lapply(seq_len(nrow(t)), function(i) c(
                      t$product[i], t$signal[i],
                      sprintf("%d -> %d", t$base_site_years[i], t$cand_site_years[i]),
                      sprintf("%d -> %d", t$base_sites[i], t$cand_sites[i]),
                      sprintf("%s -> %s", fmt_year(t$base_max_year[i]), fmt_year(t$cand_max_year[i])),
                      verdict_for(t$product[i], t$signal[i], t$rules[i], t$trend[i])))), "")
  out <- c(out, "### Vegetation parity (sites that moved)", "")
  vt <- veg$table
  if (!nrow(vt)) {
    out <- c(out, "No site's veg_ba_ha, veg_n_plots, or veg_type moved.", "")
  } else {
    f <- function(x) if (is.na(x)) "NA" else if (is.numeric(x)) format(round(x, 3)) else x
    out <- c(out, md_table(
      c("site", "veg_ba_ha (base -> cand)", "veg_n_plots", "veg_type", "verdict"),
      lapply(seq_len(nrow(vt)), function(i) {
        rules <- vt$rules[i]
        v <- if (!nzchar(rules)) {
          if (!is.finite(vt$ba_b[i]) && is.finite(vt$ba_c[i])) "rise (NA -> finite)" else "within tolerance"
        } else {
          parts <- strsplit(rules, ",", fixed = TRUE)[[1]]
          labs <- vapply(parts, function(rule) {
            done <- any(vapply(seq_along(refusals), function(j)
              bypassed[[j]] && refusals[[j]]$rule == rule && refusals[[j]]$scope == vt$site[i],
              logical(1)))
            if (done) paste0(rule, " (overridden)") else rule
          }, character(1))
          if (all(grepl("overridden", labs))) paste("PASS by override:", paste(labs, collapse = ", "))
          else paste("REFUSE:", paste(labs, collapse = ", "))
        }
        c(vt$site[i], sprintf("%s -> %s", f(vt$ba_b[i]), f(vt$ba_c[i])),
          sprintf("%s -> %s", f(vt$plots_b[i]), f(vt$plots_c[i])),
          sprintf("%s -> %s", f(vt$type_b[i]), f(vt$type_c[i])), v)
      })), "")
  }
  if (length(refusals)) {
    out <- c(out, "### Rule hits", "", md_table(
      c("product", "scope", "signal", "rule", "baseline", "candidate", "status"),
      lapply(seq_along(refusals), function(j) {
        r <- refusals[[j]]
        c(r$product, r$scope, r$signal, r$rule, fmt_value(r$base_val), fmt_value(r$cand_val),
          if (bypassed[[j]]) "overridden" else if (awaiting[[j]]) "REFUSE (row awaiting approval)" else "REFUSE")
      })), "")
  }
  out <- c(out, tryCatch(result_changes_section(base, cand), error = function(e)
    c("### Result changes (report only)", "",
      sprintf("Result comparison unavailable: %s", conditionMessage(e)), "")))
  if (length(open)) {
    or_missing <- function(x) if (is.na(x)) "<none recorded>" else x
    todo <- which(!bypassed & !awaiting)
    out <- c(out, "### Override template (only if a reviewer approves this exact transition)", "")
    if (length(todo)) {
      out <- c(out, "```", paste(OVERRIDE_COLUMNS, collapse = "\t"),
               vapply(refusals[todo], function(r) {
                 s <- SOURCE_SIBLING[[r$product]]
                 paste(r$product, r$signal, r$rule, r$scope, fmt_value(r$base_val),
                       fmt_value(r$cand_val), or_missing(id_cand[[s]]),
                       or_missing(commit_cand[[s]]), "", "", "<reason>", sep = "\t")
               }, character(1)), "```", "",
               "Replace <reason>. approved_by and approved_on stay empty until the approver fills them; a row with either one empty bypasses nothing.", "")
    }
    if (any(awaiting))
      out <- c(out, sprintf("%d open refusal(s) already have a matching row awaiting approval and are not repeated here.",
                            sum(awaiting)), "")
  }
  out <- c(out, "### Overrides", "")
  if (!nrow(ov)) {
    out <- c(out, "No override rows.", "")
  } else {
    short <- function(x) if (is.na(x)) "none" else substr(x, 1, 12)
    filled <- function(x) if (nzchar(x)) x else "(empty)"
    status_text <- function(i) {
      core <- switch(ov$match[i],
        match = "applied",
        stale = sprintf("STALE (%s; bypasses nothing)", ov$detail[i]),
        stale_values = sprintf("STALE (values differ: %s; bypasses nothing)", ov$detail[i]),
        unused = "unused (no matching refusal)")
      if (ov$approved[i]) return(core)
      if (ov$match[i] == "match")
        return("awaiting approval (matches an open refusal; bypasses nothing until approved_by and approved_on are filled)")
      paste0("awaiting approval; ", core)
    }
    out <- c(out, md_table(
      c("product", "signal", "rule", "scope", "baseline -> candidate", "data identity (row)",
        "data identity (candidate)", "commit (row)", "commit (candidate)", "status",
        "approved_by", "approved_on", "reason"),
      lapply(seq_len(nrow(ov)), function(i) c(
        ov$product[i], ov$signal[i], ov$rule[i], ov$scope[i],
        sprintf("%s -> %s", ov$baseline_value[i], ov$candidate_value[i]),
        short(ov$data_identity[i]), short(ov$cand_identity[i]),
        short(ov$source_commit[i]), short(ov$cand_commit[i]),
        status_text(i), filled(ov$approved_by[i]), filled(ov$approved_on[i]),
        ov$reason[i]))), "")
    moved <- ov$approved & ov$match == "match" &
      (is.na(ov$cand_commit) | ov$source_commit != ov$cand_commit)
    if (any(moved))
      out <- c(out, sprintf(
        "%d applied row(s) were written at another sibling commit; the data identity is unchanged.",
        sum(moved)), "")
  }
  short12 <- function(x) if (is.na(x)) "none" else substr(x, 1, 12)
  out <- c(out, "### Source data (identity = the sibling inputs the build recorded)", "", md_table(
    c("sibling", "override rows for", "commit (base -> cand)", "data identity (base -> cand)", "data"),
    lapply(SIBLINGS, function(s) c(
      s, paste(names(SOURCE_SIBLING)[SOURCE_SIBLING == s], collapse = ", "),
      sprintf("%s -> %s", short12(commit_base[[s]]), short12(commit_cand[[s]])),
      sprintf("%s -> %s", short12(id_base[[s]]), short12(id_cand[[s]])),
      if (is.na(id_base[[s]]) || is.na(id_cand[[s]])) "unknown" else
        if (id_base[[s]] == id_cand[[s]]) "unchanged" else "changed"))), "")
  final <- if (length(open)) sprintf("COVERAGE GATE: REFUSE (%d rule(s))", length(open)) else
    "COVERAGE GATE: PASS"
  out <- c(out, final, "")
  writeLines(out)
  if (!is.na(opt$summary)) {
    con <- file(opt$summary, open = "a", encoding = "UTF-8")
    on.exit(close(con), add = TRUE)
    writeLines(out, con)
  }
  if (length(open)) 1L else 0L
}

status <- tryCatch(
  run_gate(commandArgs(trailingOnly = TRUE)),
  gate_input_error = function(e) {
    message("COVERAGE GATE: INPUT ERROR: ", conditionMessage(e))
    2L
  },
  error = function(e) {
    message("COVERAGE GATE: INPUT ERROR (unexpected): ", conditionMessage(e))
    2L
  })
quit(save = "no", status = status)
