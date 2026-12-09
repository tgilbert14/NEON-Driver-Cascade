# ===========================================================================
# NEON Cross-Product Response Atlas, global.R
# Each site's yearly numbers from nine sibling apps (small mammals, plants, birds,
# mosquitoes, ground beetles and tree growth as each app's own committed feed;
# phenology and the vegetation stand from their bundles; water chemistry and aquatic
# invertebrates as context at the aquatic sites) beside the weather its climate
# setting says should matter. The drivers are stated in the suite table before any
# test; this app holds no driver list of its own and chooses nothing by its
# correlation. Short annual series, so nothing is read under six year-pairs.
# ===========================================================================
suppressPackageStartupMessages({
  library(shiny)
  library(bslib)
  library(bsicons)
  library(dplyr)
  library(plotly)
  library(htmltools)
  library(shinyjs)
  library(shinycssloaders)
  library(DT)
})
# The generated manifest is promoted last. Verifying its complete file map
# before sourcing local code or deserializing any RDS makes an interrupted
# multi-file promotion fail closed instead of serving a mixed generation.
.cascade_deploy_files <- c(
  "global.R",
  "ui.R",
  "server.R",
  "R/cascade_helpers.R",
  "R/site_metadata.R",
  "www/cascade.css",
  "www/cascade.js",
  "www/dialog-focus.js",
  "www/styles.css",
  "data/cascade.rds",
  "data/search_index.rds",
  "data/cascade_meta.rds",
  "data/neon-cascade-codebook.csv"
)
.cascade_integrity_fail <- function(fmt, ...) {
  stop(sprintf(
    "Runtime deploy integrity check failed: %s",
    sprintf(fmt, ...)
  ), call. = FALSE)
}
.cascade_verify_runtime_integrity <- function(
    manifest_path = "manifest.json",
    deploy_files = .cascade_deploy_files) {
  if (!requireNamespace("jsonlite", quietly = TRUE))
    .cascade_integrity_fail("jsonlite is unavailable.")

  manifest_info <- suppressWarnings(file.info(manifest_path, extra_cols = FALSE))
  manifest_link <- Sys.readlink(manifest_path)
  if (!file.exists(manifest_path) || nrow(manifest_info) != 1L ||
      is.na(manifest_info$isdir[[1L]]) || manifest_info$isdir[[1L]] ||
      (!is.na(manifest_link) && nzchar(manifest_link)))
    .cascade_integrity_fail("manifest.json is missing, linked, or not a regular file.")

  manifest <- tryCatch(
    jsonlite::fromJSON(manifest_path, simplifyVector = FALSE),
    error = function(e) {
      .cascade_integrity_fail("manifest.json is malformed: %s", conditionMessage(e))
    }
  )
  expected_root <- c(
    "version", "locale", "platform", "metadata", "packages", "files", "users"
  )
  root_names <- names(manifest)
  if (!is.list(manifest) || is.null(root_names) || anyNA(root_names) ||
      any(!nzchar(root_names)) || anyDuplicated(root_names) ||
      !setequal(root_names, expected_root))
    .cascade_integrity_fail("manifest root is malformed or differs from the approved schema.")

  records <- manifest$files
  record_names <- names(records)
  if (!is.list(records) || is.null(record_names) || !length(record_names) ||
      anyNA(record_names) || any(!nzchar(record_names)) || anyDuplicated(record_names))
    .cascade_integrity_fail("manifest file records are malformed.")

  missing <- setdiff(deploy_files, record_names)
  unexpected <- setdiff(record_names, deploy_files)
  if (length(missing) || length(unexpected))
    .cascade_integrity_fail(
      "manifest file surface differs (missing: %s; unexpected: %s).",
      if (length(missing)) paste(sort(missing, method = "radix"), collapse = ", ") else "none",
      if (length(unexpected)) paste(sort(unexpected, method = "radix"), collapse = ", ") else "none"
    )

  expected_md5 <- vapply(deploy_files, function(path) {
    record <- records[[path]]
    checksum <- if (is.list(record)) record$checksum else NULL
    if (!is.list(record) || !identical(names(record), "checksum") ||
        !is.character(checksum) || length(checksum) != 1L || is.na(checksum) ||
        !grepl("^[0-9a-f]{32}$", checksum))
      .cascade_integrity_fail("manifest checksum record is malformed for %s.", path)
    checksum
  }, character(1))

  info <- suppressWarnings(file.info(deploy_files, extra_cols = FALSE))
  links <- Sys.readlink(deploy_files)
  invalid <- !file.exists(deploy_files) | is.na(info$isdir) | info$isdir |
    (!is.na(links) & nzchar(links))
  if (any(invalid))
    .cascade_integrity_fail(
      "deploy path is missing, linked, or not a regular file: %s.",
      paste(deploy_files[invalid], collapse = ", ")
    )

  actual_md5 <- unname(tools::md5sum(deploy_files))
  mismatch <- is.na(actual_md5) | actual_md5 != unname(expected_md5)
  if (any(mismatch))
    .cascade_integrity_fail(
      "checksum mismatch for %s.",
      paste(deploy_files[mismatch], collapse = ", ")
    )
  invisible(TRUE)
}
.cascade_verify_runtime_integrity()
rm(.cascade_verify_runtime_integrity, .cascade_integrity_fail, .cascade_deploy_files)

eval(parse(file = "R/site_metadata.R", encoding = "UTF-8", keep.source = FALSE), envir = .GlobalEnv)
eval(parse(file = "R/cascade_helpers.R", encoding = "UTF-8", keep.source = FALSE), envir = .GlobalEnv)
.cascade_runtime_ctype <- cascade_activate_utf8_ctype()
cascade_assert_artifact_text(neon_sites, "runtime site metadata")

CASCADE_PATH <- "data/cascade.rds"
if (!file.exists(CASCADE_PATH)) {
  stop("Required data bundle data/cascade.rds is missing; run scripts/rebuild_all.R.", call. = FALSE)
}
CASCADE <- tryCatch(readRDS(CASCADE_PATH), error = function(e) {
  stop(sprintf("Cannot read data/cascade.rds: %s", conditionMessage(e)), call. = FALSE)
})
cascade_assert_artifact_text(CASCADE, "data/cascade.rds")
required_bundle_parts <- c("annual", "annual_long", "signals", "priors", "settings", "suite_links", "pooled",
                           "response_summary", "cards", "link_pairs", "link_thin_pairs", "aquatic_cards",
                           "aquatic_links", "aquatic_long", "site_meta", "codebook", "meta")
missing_bundle_parts <- setdiff(required_bundle_parts, names(CASCADE))
if (length(missing_bundle_parts)) {
  stop(sprintf("cascade.rds is incomplete (missing: %s); run scripts/rebuild_all.R.",
               paste(missing_bundle_parts, collapse = ", ")), call. = FALSE)
}
if (!identical(CASCADE$meta$schema_version %||% "<unstamped>", CASCADE_BUNDLE_SCHEMA_VERSION)) {
  stop(sprintf("cascade.rds schema '%s' != code '%s'; run scripts/rebuild_all.R.",
               CASCADE$meta$schema_version %||% "<unstamped>", CASCADE_BUNDLE_SCHEMA_VERSION), call. = FALSE)
}
# The stated drivers come from the suite table inside data/climate.rds. The bundle
# must say which table version and which climate bundle it was built from, and
# carry the disclosure that the table was not written blind.
if (!identical(CASCADE$meta$priors_status %||% "<unstamped>", PRIOR_TABLE_STATUS) ||
    length(CASCADE$meta$priors_version) != 1L || !nzchar(CASCADE$meta$priors_version %||% "") ||
    !grepl("^[0-9a-f]{32}$", CASCADE$meta$priors_md5 %||% "") ||
    !grepl("^[0-9a-f]{32}$", CASCADE$meta$climate_md5 %||% "") ||
    !identical(CASCADE$meta$climate_schema %||% "<unstamped>", CASCADE_CLIMATE_SCHEMA) ||
    length(CASCADE$meta$climate_doi) != 1L || !nzchar(CASCADE$meta$climate_doi %||% "") ||
    length(CASCADE$meta$climate_years) != 2L || anyNA(CASCADE$meta$climate_years)) {
  stop("cascade.rds has an unstamped or mismatched driver-table or climate-bundle lineage; run scripts/rebuild_all.R.",
       call. = FALSE)
}
if (!identical(CASCADE$meta$greenup_index_version %||% "<unstamped>", GREENUP_INDEX_VERSION) ||
    !identical(CASCADE$meta$greenup_index_note %||% "<unstamped>", GREENUP_INDEX_NOTE)) {
  stop("cascade.rds has missing or mismatched retrospective green-up lineage; run scripts/rebuild_all.R.",
       call. = FALSE)
}
.expected_source_snapshot_method <- "git-archive-recorded-commit-v1"
if (!identical(CASCADE$meta$source_snapshot_method %||% "<unstamped>",
               .expected_source_snapshot_method))
  stop("cascade.rds has missing or mismatched immutable-source lineage; run scripts/rebuild_all.R.",
       call. = FALSE)
.source_products <- CASCADE$meta$source_products
.source_inputs <- CASCADE$meta$source_inputs
.local_build_inputs <- CASCADE$meta$local_build_inputs
.build_toolchain <- CASCADE$meta$build_toolchain
.expected_source_products <- c("mammal", "plant", "veg", "bird", "phe", "mosq", "beetle", "water", "inv")
.expected_source_origins <- c(
  mammal = "github.com/tgilbert14/neon-small-mammal-tracker-app",
  plant = "github.com/tgilbert14/neon-plant-diversity",
  veg = "github.com/tgilbert14/neon-vegetation-structure-explorer",
  bird = "github.com/tgilbert14/neon-breeding-birds",
  phe = "github.com/tgilbert14/neon-plant-phenology-explorer",
  mosq = "github.com/tgilbert14/neon-mosquito-pulse",
  beetle = "github.com/tgilbert14/neon-ground-beetle-tracker",
  water = "github.com/tgilbert14/neon-waterchemistry-analyte-viewer-app",
  inv = "github.com/tgilbert14/neon-my-little-inverts")
# What each product reads: its feed, its site bundles, or both (vegetation).
.expected_input_kind <- c(mammal = "feed", plant = "feed", veg = "feed+sites", bird = "feed",
                          phe = "sites", mosq = "feed", beetle = "feed", water = "feed", inv = "feed")
# The last four are the suite climate method, its two weather bundles and the
# driver table: build inputs only, never deployed. Where a path exists beside the
# app (the repository, CI) its bytes must equal the bytes the bundle was built from.
.expected_local_build_paths <- c(
  "scripts/build_cascade.R", "scripts/generation_guard.R",
  "scripts/source_snapshot.R", "R/cascade_helpers.R",
  "R/site_metadata.R", "R/source_adapters.R",
  "R/climate.R", "data/climate.rds", "data/climate_aquatic.rds", "data/driver_priors.csv")
if (!is.data.frame(.local_build_inputs) ||
    !identical(names(.local_build_inputs), c("relative_path", "md5")) ||
    !identical(as.character(.local_build_inputs$relative_path),
               .expected_local_build_paths) ||
    anyNA(.local_build_inputs$md5) ||
    !all(grepl("^[0-9a-f]{32}$", as.character(.local_build_inputs$md5))))
  stop("cascade.rds has malformed local executable-input lineage; run scripts/rebuild_all.R.",
       call. = FALSE)
.local_build_hashes <- stats::setNames(
  as.character(.local_build_inputs$md5),
  as.character(.local_build_inputs$relative_path))
if (!identical(CASCADE$meta$climate_md5, unname(.local_build_hashes[["data/climate.rds"]])) ||
    !identical(CASCADE$meta$climate_aquatic_md5, unname(.local_build_hashes[["data/climate_aquatic.rds"]])) ||
    !identical(CASCADE$meta$priors_md5, unname(.local_build_hashes[["data/driver_priors.csv"]])))
  stop("cascade.rds climate-bundle or driver-table checksum disagrees with its build-input lineage; run scripts/rebuild_all.R.",
       call. = FALSE)
if (!is.data.frame(.source_products) ||
    length(setdiff(c("product", "repo", "origin", "commit", "commit_epoch", "clean", "input_kind", "n_site_files"), names(.source_products))) ||
    !is.data.frame(.source_inputs) ||
    length(setdiff(c("product", "relative_path", "md5", "bytes"), names(.source_inputs))) ||
    !is.data.frame(.build_toolchain) ||
    length(setdiff(c("component", "version"), names(.build_toolchain))))
  stop("cascade.rds has incomplete source provenance; run scripts/rebuild_all.R.",
       call. = FALSE)
if (nrow(.source_products) != length(.expected_source_products) ||
    !setequal(as.character(.source_products$product), .expected_source_products) ||
    anyDuplicated(as.character(.source_products$product)) ||
    anyNA(.source_products$repo) || any(!nzchar(as.character(.source_products$repo))) ||
    anyNA(.source_products$origin) || any(!nzchar(as.character(.source_products$origin))) ||
    !setequal(paste(.source_products$product, .source_products$origin, sep = "|"),
              paste(names(.expected_source_origins), .expected_source_origins, sep = "|")) ||
    !is.logical(.source_products$clean) || anyNA(.source_products$clean) ||
    !all(.source_products$clean) ||
    anyNA(.source_products$commit) ||
    !all(grepl("^[0-9a-f]{40}$", as.character(.source_products$commit))) ||
    !is.numeric(.source_products$commit_epoch) || anyNA(.source_products$commit_epoch) ||
    !all(is.finite(.source_products$commit_epoch) & .source_products$commit_epoch >= 0) ||
    anyNA(.source_products$input_kind) ||
    !identical(unname(as.character(.source_products$input_kind)),
               unname(.expected_input_kind[as.character(.source_products$product)])) ||
    !is.numeric(.source_products$n_site_files) || anyNA(.source_products$n_site_files) ||
    !all(is.finite(.source_products$n_site_files) &
         .source_products$n_site_files == floor(.source_products$n_site_files) &
         .source_products$n_site_files > 0) ||
    !nrow(.source_inputs) ||
    anyNA(.source_inputs$product) || any(!nzchar(as.character(.source_inputs$product))) ||
    !setequal(as.character(.source_inputs$product), .expected_source_products) ||
    anyNA(.source_inputs$relative_path) || any(!nzchar(as.character(.source_inputs$relative_path))) ||
    anyDuplicated(paste(.source_inputs$product, .source_inputs$relative_path, sep = "|")) ||
    anyNA(.source_inputs$md5) ||
    !all(grepl("^[0-9a-f]{32}$", as.character(.source_inputs$md5))) ||
    !is.numeric(.source_inputs$bytes) || anyNA(.source_inputs$bytes) ||
    !all(is.finite(.source_inputs$bytes) & .source_inputs$bytes >= 0 &
         .source_inputs$bytes == floor(.source_inputs$bytes)) ||
    nrow(.build_toolchain) != 3L ||
    anyNA(.build_toolchain$component) || any(!nzchar(as.character(.build_toolchain$component))) ||
    anyDuplicated(as.character(.build_toolchain$component)) ||
    !setequal(as.character(.build_toolchain$component), c("R", "dplyr", "tibble")) ||
    anyNA(.build_toolchain$version) || any(!nzchar(as.character(.build_toolchain$version))))
  stop("cascade.rds source provenance or toolchain audit is malformed; run scripts/rebuild_all.R.",
       call. = FALSE)
.toolchain_versions <- stats::setNames(as.character(.build_toolchain$version),
                                      as.character(.build_toolchain$component))
.local_build_logic_mismatch <- any(vapply(
  .expected_local_build_paths, function(path)
    file.exists(path) &&
      !identical(unname(tools::md5sum(path)),
                 unname(.local_build_hashes[[path]])), logical(1)))
if (length(CASCADE$meta$build_script_md5) != 1L ||
    !grepl("^[0-9a-f]{32}$", CASCADE$meta$build_script_md5 %||% "") ||
    length(CASCADE$meta$source_adapters_md5) != 1L ||
    !grepl("^[0-9a-f]{32}$", CASCADE$meta$source_adapters_md5 %||% "") ||
    !identical(CASCADE$meta$build_script_md5,
               unname(.local_build_hashes[["scripts/build_cascade.R"]])) ||
    !identical(CASCADE$meta$source_adapters_md5,
               unname(.local_build_hashes[["R/source_adapters.R"]])) ||
    .local_build_logic_mismatch)
  stop("cascade.rds build-logic lineage differs from the running source; run scripts/rebuild_all.R.",
       call. = FALSE)
.expected_built_when <- format(
  as.POSIXct(max(.source_products$commit_epoch), origin = "1970-01-01", tz = "UTC"),
  "%Y-%m-%d %H:%M:%S UTC", tz = "UTC")
if (!identical(CASCADE$meta$built_when, .expected_built_when))
  stop("cascade.rds build timestamp does not match its source commits; run scripts/rebuild_all.R.",
       call. = FALSE)
if (!identical(CASCADE$meta$trend_sensitivity_version %||% "<unstamped>", TREND_SENSITIVITY_VERSION) ||
    !identical(CASCADE$meta$trend_sensitivity_note %||% "<unstamped>", TREND_SENSITIVITY_NOTE)) {
  stop("cascade.rds has missing or mismatched trend-sensitivity lineage; run scripts/rebuild_all.R.",
       call. = FALSE)
}
if (!identical(CASCADE$meta$spatial_sensitivity_version %||% "<unstamped>", SPATIAL_SENSITIVITY_VERSION) ||
    !identical(CASCADE$meta$spatial_sensitivity_note %||% "<unstamped>", SPATIAL_SENSITIVITY_NOTE)) {
  stop("cascade.rds has missing or mismatched spatial-sensitivity lineage; run scripts/rebuild_all.R.",
       call. = FALSE)
}
# Stale-tier guard: refuse to boot on a bundle whose tier rule does not match the
# running code, so a change to the evidence tiers can never ride on a stale
# precompute. Rebuild with: Rscript scripts/rebuild_all.R
if (!is.null(CASCADE) && exists("TIER_RULE_VERSION")) {
  .bundle_rule <- CASCADE$meta$tier_rule %||% "<unstamped>"
  if (!identical(.bundle_rule, TIER_RULE_VERSION))
    stop(sprintf("cascade.rds tier rule '%s' != code '%s'; run scripts/rebuild_all.R.",
                 .bundle_rule, TIER_RULE_VERSION), call. = FALSE)
}
ANNUAL <- CASCADE$annual
ANNUAL_LONG <- CASCADE$annual_long   # every feed row, thin years included (drawn hollow, left out of every test)
SIGNALS <- CASCADE$signals
# The suite's table of stated drivers (data/driver_priors.csv) and each site's
# climate setting, as carried inside data/climate.rds at build time.
PRIORS <- CASCADE$priors
SETTINGS <- CASCADE$settings
# One row per site, response, role, driver and lag: the stated links and what the
# record shows. Then the count across sites, the per-response tallies, the three
# card lines per site and response, and the year-pairs behind every link.
SUITE_LINKS <- CASCADE$suite_links
POOLED <- CASCADE$pooled
RESPONSE_SUMMARY <- CASCADE$response_summary
CARDS <- CASCADE$cards
LINK_PAIRS <- CASCADE$link_pairs
SITE_META <- CASCADE$site_meta
# Year-pairs whose response year the product app marks thin: drawn hollow on the
# scatter, never tested.
LINK_THIN_PAIRS <- CASCADE$link_thin_pairs
# The aquatic context: one card per aquatic site and response (water chemistry and
# invertebrates), never paired with a terrestrial site and never counted across sites.
AQUATIC_CARDS <- CASCADE$aquatic_cards
AQUATIC_LINKS <- CASCADE$aquatic_links
AQUATIC_LONG <- CASCADE$aquatic_long
# machine-readable codebook (emitted by build_cascade.R from the SIGNALS keep-vector).
# It is part of the required artifact contract; silently deriving a partial
# fallback would hide a mixed or incomplete rebuild.
CODEBOOK <- CASCADE$codebook

# Boot-time structural guard. The offline suite is deeper, but the deployed app
# should fail with one actionable message instead of discovering a malformed
# bundle only after a user opens a tab or requests a download.
.bundle_problem <- NULL
.need <- function(x, cols) if (is.data.frame(x)) setdiff(cols, names(x)) else cols
.signal_need <- c("key", "label", "layer", "unit", "higher_is", "ladder")
.annual_need <- unique(c("site", "year", as.character(SIGNALS$key), as.character(CODEBOOK$key)))
.prior_need <- c("version", "setting", "site", "response", "tier", "driver", "sign", "lag_years",
                 "confidence", "reason", "waiting_for", "basis", "source_label", "source_url")
.settings_need <- c("site", "setting", "setting_label", "rule", "fact", "preseason_label")
.summary_need <- c("response", "measure", "n_sites", "sites_measured", "sites_lead", "sites_six",
                   "sites_went", "sites_against", "sites_waiting", "sites_unmeasured",
                   "sites_not_ready", "sites_not_tested", "sites_no_lead", "sites_none_row")
.cards_need <- c("site", "response", "tier", "setting_line", "driver_line", "caveat_line", "confidence_line",
                 "note_line")
.pairs_need <- c("site", "response", "role", "driver", "lag", "year", "response_year", "x", "y", "words")
.miss <- c(.need(SIGNALS, .signal_need), .need(ANNUAL, .annual_need), .need(PRIORS, .prior_need),
           .need(SETTINGS, .settings_need), .need(SUITE_LINKS, CASCADE_LINK_COLS),
           .need(POOLED, CASCADE_POOLED_COLS), .need(RESPONSE_SUMMARY, .summary_need),
           .need(CARDS, .cards_need), .need(LINK_PAIRS, .pairs_need),
           .need(LINK_THIN_PAIRS, CASCADE_THIN_PAIR_COLS),
           .need(AQUATIC_CARDS, CASCADE_AQUATIC_CARD_COLS), .need(AQUATIC_LINKS, CASCADE_AQUATIC_LINK_COLS),
           .need(AQUATIC_LONG, CASCADE_ANNUAL_LONG_COLS),
           .need(SITE_META, c("site", "domain", "setting", "setting_label", "setting_fact",
                              "setting_rule", "preseason_label")),
           .need(CODEBOOK, c("key", "label", "unit", "na_meaning", "n_gate")))
if (length(.miss)) .bundle_problem <- sprintf("missing required field(s): %s", paste(unique(.miss), collapse = ", "))
if (is.null(.bundle_problem)) {
  .annual_fields <- setdiff(names(ANNUAL), c("site", "year"))
  .sites <- sort(unique(as.character(ANNUAL$site)))
  .result_tiers <- c("supported", "suggestive", "no_clear_link", "opposite")
  .stated <- SUITE_LINKS$role != "none"
  .numbers <- c("r", "p", "p_adj", "lo", "hi", "r_detrended")
  .has_number <- rowSums(!is.na(SUITE_LINKS[, .numbers, drop = FALSE])) > 0
  .sign <- ifelse(SUITE_LINKS$expected == "+", 1L, ifelse(SUITE_LINKS$expected == "-", -1L, NA_integer_))
  .lead_or_none <- table(paste(SUITE_LINKS$site, SUITE_LINKS$response)[SUITE_LINKS$role %in% c("lead", "none")])
  .setting_labels <- stats::setNames(as.character(SETTINGS$setting_label), as.character(SETTINGS$setting))
  .setting_labels <- .setting_labels[!duplicated(names(.setting_labels))]
  .pair_n <- table(paste(LINK_PAIRS$site, LINK_PAIRS$response, LINK_PAIRS$role, LINK_PAIRS$driver, LINK_PAIRS$lag))
  .link_key <- paste(SUITE_LINKS$site, SUITE_LINKS$response, SUITE_LINKS$role, SUITE_LINKS$driver, SUITE_LINKS$lag)
  .pairs_held <- as.integer(.pair_n[.link_key]); .pairs_held[is.na(.pairs_held)] <- 0L
  if (!nrow(SIGNALS) || !nrow(ANNUAL) || !nrow(PRIORS) || !nrow(SETTINGS) || !nrow(SUITE_LINKS) ||
      !nrow(POOLED) || !nrow(RESPONSE_SUMMARY) || !nrow(CARDS) || !nrow(LINK_PAIRS) ||
      !nrow(SITE_META) || !nrow(CODEBOOK)) {
    .bundle_problem <- "one or more required bundle tables are empty"
  } else if (anyDuplicated(as.character(SIGNALS$key)) ||
             anyDuplicated(as.character(CODEBOOK$key)) ||
             anyDuplicated(as.character(SITE_META$site)) ||
             anyDuplicated(as.character(SETTINGS$site)) ||
             anyDuplicated(paste(ANNUAL$site, ANNUAL$year, sep = "|")) ||
             anyDuplicated(.link_key) ||
             anyDuplicated(paste(POOLED$unit, POOLED$class)) ||
             anyDuplicated(paste(CARDS$site, CARDS$response)) ||
             anyDuplicated(LINK_PAIRS[, c("site", "response", "role", "driver", "lag", "year")])) {
    .bundle_problem <- "duplicate signal, codebook, site, site-year, link, pooled, card, or year-pair keys"
  } else if (!setequal(as.character(CODEBOOK$key), .annual_fields) ||
             !all(as.character(SIGNALS$key) %in% as.character(CODEBOOK$key))) {
    .bundle_problem <- "codebook and signal keys do not exactly cover annual fields"
  } else if (!setequal(.sites, as.character(SITE_META$site)) ||
             !setequal(.sites, as.character(SETTINGS$site)) ||
             !setequal(.sites, unique(as.character(SUITE_LINKS$site)))) {
    .bundle_problem <- "annual, site metadata, climate settings and stated links do not cover the same sites"
  } else if (!identical(as.character(SITE_META$setting),
                        as.character(SETTINGS$setting[match(SITE_META$site, SETTINGS$site)])) ||
             !identical(as.character(SUITE_LINKS$setting),
                        as.character(SITE_META$setting[match(SUITE_LINKS$site, SITE_META$site)])) ||
             !identical(as.character(SUITE_LINKS$domain),
                        as.character(SITE_META$domain[match(SUITE_LINKS$site, SITE_META$site)])) ||
             anyNA(SUITE_LINKS$domain) || any(!nzchar(as.character(SUITE_LINKS$domain)))) {
    .bundle_problem <- "climate setting or NEON-domain membership does not match bundled site metadata"
  } else if (!identical(unique(as.character(PRIORS$version)), CASCADE$meta$priors_version) ||
             !identical(unique(as.character(SUITE_LINKS$priors_version)), CASCADE$meta$priors_version) ||
             !identical(unique(as.character(POOLED$priors_version)), CASCADE$meta$priors_version)) {
    .bundle_problem <- "stated links or the count across sites were built from another driver-table version"
  } else if (!all(SUITE_LINKS$role %in% c("lead", "second", "none")) ||
             !all(as.character(SUITE_LINKS$tier) %in% names(TIER_META)) ||
             !all(SUITE_LINKS$response %in% CASCADE_RESPONSES$response) ||
             anyNA(.sign[.stated]) || any(SUITE_LINKS$tier[!.stated] != "none") ||
             any(SUITE_LINKS$tier[.stated] == "none")) {
    .bundle_problem <- "stated links carry an unknown role, tier, response or sign"
  } else if (length(.lead_or_none) != length(.sites) * nrow(CASCADE_RESPONSES) || any(.lead_or_none != 1L)) {
    .bundle_problem <- "stated links are not exactly one lead or none row per site and response"
  } else if (any(.has_number & !SUITE_LINKS$tier %in% .result_tiers) ||
             any(.has_number & (is.na(SUITE_LINKS$n) | SUITE_LINKS$n < 6L)) ||
             any(SUITE_LINKS$tier %in% .result_tiers &
                   (is.na(SUITE_LINKS$n) | SUITE_LINKS$n < 6L | !is.finite(SUITE_LINKS$r) | !is.finite(SUITE_LINKS$p))) ||
             any(SUITE_LINKS$tier == "supported" & (SUITE_LINKS$role != "lead" | SUITE_LINKS$n < 10L))) {
    # No correlation is carried under six year-pairs, anywhere.
    .bundle_problem <- "a stated link carries a correlation under six year-pairs or a tier its record cannot support"
  } else if (any(!is.na(SUITE_LINKS$vote) &
                   (SUITE_LINKS$role != "lead" | SUITE_LINKS$site_row | !SUITE_LINKS$tier %in% .result_tiers)) ||
             any(!is.na(SUITE_LINKS$vote) & SUITE_LINKS$vote != as.integer(sign(SUITE_LINKS$r) * .sign)) ||
             any(SUITE_LINKS$vote_eligible &
                   (SUITE_LINKS$role != "lead" | SUITE_LINKS$site_row | !SUITE_LINKS$ready | !SUITE_LINKS$rule_d |
                      !SUITE_LINKS$confidence %in% c("moderate", "strong")))) {
    .bundle_problem <- "site votes or vote eligibility do not follow the stated rules"
  } else if (any(.pairs_held[.stated & !SUITE_LINKS$tier %in% c("not_ready", "not_tested")] !=
                   SUITE_LINKS$n[.stated & !SUITE_LINKS$tier %in% c("not_ready", "not_tested")]) ||
             any(.pairs_held[SUITE_LINKS$tier %in% c("not_ready", "not_tested") | !.stated] != 0L)) {
    # A response the table marks not testable (tree growth) keeps its year count
    # and stores no year-pairs, like a response that is not ready.
    .bundle_problem <- "the year-pairs table does not hold the pairs each stated link counts"
  } else if (nrow(LINK_THIN_PAIRS) &&
             (anyNA(.thin_link <- match(paste(LINK_THIN_PAIRS$site, LINK_THIN_PAIRS$response, LINK_THIN_PAIRS$role,
                                              LINK_THIN_PAIRS$driver, LINK_THIN_PAIRS$lag), .link_key)) ||
              any(SUITE_LINKS$tier[.thin_link] %in% c("not_ready", "not_tested", "not_measured")) ||
              anyDuplicated(LINK_THIN_PAIRS[, c("site", "response", "role", "driver", "lag", "year")]) ||
              anyNA(match(paste(LINK_THIN_PAIRS$site, LINK_THIN_PAIRS$response_year,
                                SUITE_LINKS$signal[.thin_link]),
                          paste(ANNUAL_LONG$site, ANNUAL_LONG$year, ANNUAL_LONG$key)[ANNUAL_LONG$thin])))) {
    .bundle_problem <- "a thin year-pair is not a thin year of a stated link the app reads"
  } else if (any(is.finite(POOLED$p_sign) & POOLED$display != "tested") ||
             any(is.finite(POOLED$p_holm) & POOLED$display != "tested") ||
             any(is.finite(POOLED$p_exploratory) & POOLED$class != "low_confidence") ||
             any(POOLED$holds & POOLED$display != "tested") ||
             !isTRUE(all.equal(cascade_pooled_stated(SUITE_LINKS, .setting_labels), POOLED,
                               check.attributes = FALSE))) {
    # Only an eligible link with five or more voting sites is tested. A
    # low-confidence row holds an exploratory p for the export and no tested p.
    .bundle_problem <- "the count across sites does not reproduce from the stated links"
  } else if (!isTRUE(all.equal(cascade_response_summary(SUITE_LINKS, ANNUAL), RESPONSE_SUMMARY,
                               check.attributes = FALSE))) {
    .bundle_problem <- "the per-response tallies do not reproduce from the stated links"
  } else if (!is.null(.long_problem <- cascade_annual_long_problem(CASCADE$annual_long, ANNUAL))) {
    .bundle_problem <- .long_problem
  } else if (!nrow(AQUATIC_CARDS) || anyDuplicated(paste(AQUATIC_CARDS$site, AQUATIC_CARDS$response)) ||
             !all(AQUATIC_CARDS$response %in% CASCADE_AQUATIC_RESPONSES$response) ||
             length(intersect(AQUATIC_CARDS$site, .sites)) ||
             !all(as.character(AQUATIC_CARDS$tier) %in% names(TIER_META)) ||
             any(grepl("r = ", paste(AQUATIC_CARDS$driver_line, AQUATIC_CARDS$caveat_line), fixed = TRUE) &
                   !AQUATIC_CARDS$tier %in% .result_tiers) ||
             any(!is.na(AQUATIC_LINKS$r) & (is.na(AQUATIC_LINKS$n) | AQUATIC_LINKS$n < 6L)) ||
             !all(AQUATIC_LINKS$site %in% AQUATIC_CARDS$site) ||
             (nrow(AQUATIC_LINKS) && !identical(unique(as.character(AQUATIC_LINKS$priors_version)),
                                                CASCADE$meta$priors_version))) {
    # Aquatic codes are not terrestrial codes; nothing aquatic joins a site above.
    .bundle_problem <- "the aquatic context shares a terrestrial site, repeats a card, or carries r under six year-pairs"
  } else {
    .grid <- cascade_site_grid(SUITE_LINKS)
    .card_state <- as.character(CARDS$tier[match(paste(.grid$site, .grid$response),
                                                 paste(CARDS$site, CARDS$response))])
    if (nrow(CARDS) != nrow(.grid) || anyNA(.card_state) || !identical(.card_state, as.character(.grid$state)) ||
        anyNA(CARDS$setting_line) || any(!nzchar(as.character(CARDS$setting_line))) ||
        anyNA(CARDS$driver_line) || any(!nzchar(as.character(CARDS$driver_line))) ||
        any(grepl("r = ", paste(CARDS$driver_line, CARDS$caveat_line), fixed = TRUE) &
              !CARDS$tier %in% .result_tiers))
      .bundle_problem <- "the per-site cards do not match the stated links, or a card under six pairs shows a correlation"
  }
}
if (!is.null(.bundle_problem))
  stop(sprintf("cascade.rds failed its runtime contract (%s); run scripts/rebuild_all.R.", .bundle_problem), call. = FALSE)
# signals shown on the main ladder (context-only weather totals are ladder=FALSE)
LADDER_KEYS <- if ("ladder" %in% names(SIGNALS)) SIGNALS$key[SIGNALS$ladder %in% TRUE] else SIGNALS$key

# ---- The all-sites index (small, bundled, precomputed) ---------------------------
# One small .rds loaded once at boot. Built by scripts/build_search_index.R from
# the cascade bundle: the site by response grid, the catalogue of stated links and
# a per-site tally. A stale index is worse than none, so the app refuses to boot
# unless the index declares the current schema, fingerprints this exact
# cascade.rds and reproduces from its stated links.
SEARCH_INDEX_PATH <- "data/search_index.rds"
if (!file.exists(SEARCH_INDEX_PATH)) {
  stop("Required derived index data/search_index.rds is missing; run scripts/rebuild_all.R.", call. = FALSE)
}
SEARCH_IDX <- tryCatch(readRDS(SEARCH_INDEX_PATH), error = function(e) {
  stop(sprintf("Cannot read data/search_index.rds: %s", conditionMessage(e)), call. = FALSE)
})
cascade_assert_artifact_text(SEARCH_IDX, "data/search_index.rds")
.cascade_md5 <- unname(tools::md5sum(CASCADE_PATH))
.search_parts <- c("grid", "link_catalog", "site_strength", "schema_version",
                   "source_bundle_md5", "source_bundle_rows", "source_bundle_priors",
                   "priors_version", "tier_rule",
                   "trend_sensitivity_version", "trend_sensitivity_note",
                   "spatial_sensitivity_version", "spatial_sensitivity_note",
                   "greenup_index_version", "greenup_index_note")
if (length(setdiff(.search_parts, names(SEARCH_IDX))) ||
    !is.data.frame(SEARCH_IDX$grid) || !is.data.frame(SEARCH_IDX$link_catalog) ||
    !is.data.frame(SEARCH_IDX$site_strength) ||
    !identical(SEARCH_IDX$schema_version, SEARCH_INDEX_SCHEMA_VERSION) ||
    !identical(SEARCH_IDX$source_bundle_md5, .cascade_md5) ||
    !identical(as.integer(SEARCH_IDX$source_bundle_rows), as.integer(nrow(SUITE_LINKS))) ||
    !identical(as.integer(SEARCH_IDX$source_bundle_priors), as.integer(nrow(PRIORS))) ||
    !identical(SEARCH_IDX$priors_version, CASCADE$meta$priors_version) ||
    !identical(SEARCH_IDX$tier_rule, TIER_RULE_VERSION) ||
    !identical(SEARCH_IDX$trend_sensitivity_version, TREND_SENSITIVITY_VERSION) ||
    !identical(SEARCH_IDX$trend_sensitivity_note, TREND_SENSITIVITY_NOTE) ||
    !identical(SEARCH_IDX$spatial_sensitivity_version, SPATIAL_SENSITIVITY_VERSION) ||
    !identical(SEARCH_IDX$spatial_sensitivity_note, SPATIAL_SENSITIVITY_NOTE) ||
    !identical(SEARCH_IDX$greenup_index_version, GREENUP_INDEX_VERSION) ||
    !identical(SEARCH_IDX$greenup_index_note, GREENUP_INDEX_NOTE) ||
    !isTRUE(all.equal(SEARCH_IDX$grid, cascade_site_grid(SUITE_LINKS), check.attributes = FALSE)) ||
    nrow(SEARCH_IDX$link_catalog) != nrow(POOLED) ||
    !identical(as.character(SEARCH_IDX$link_catalog$link_id), paste(POOLED$unit, POOLED$class, sep = "|")) ||
    !setequal(as.character(SEARCH_IDX$site_strength$site), as.character(SITE_META$site))) {
  stop("data/search_index.rds is stale relative to data/cascade.rds; run scripts/rebuild_all.R.",
       call. = FALSE)
}
SITE_GRID <- SEARCH_IDX$grid
SRCH_CATALOG <- SEARCH_IDX$link_catalog
SRCH_STR <- SEARCH_IDX$site_strength

# The companion is another derivative of cascade.rds: for each tested link, the
# same count with the years NEON sampled less left out. Treat it as a required,
# lineage-checked artifact rather than showing a stale count beside a fresh one.
CASCADE_META_PATH <- "data/cascade_meta.rds"
if (!file.exists(CASCADE_META_PATH)) {
  stop("Required derived artifact data/cascade_meta.rds is missing; run scripts/rebuild_all.R.", call. = FALSE)
}
CASCADE_META <- tryCatch(readRDS(CASCADE_META_PATH), error = function(e) {
  stop(sprintf("Cannot read data/cascade_meta.rds: %s", conditionMessage(e)), call. = FALSE)
})
.expected_meta_inference_schema <- "cascade-companion-leave-years-out-count-v1"
.meta_toolchain <- attr(CASCADE_META, "build_toolchain")
.meta_local_inputs <- attr(CASCADE_META, "local_meta_inputs")
.meta_source_local_build_inputs <- attr(CASCADE_META, "source_local_build_inputs")
.meta_leave_out <- attr(CASCADE_META, "leave_out")
.expected_local_meta_paths <- c(
  "scripts/cascade_meta.R", "scripts/generation_guard.R",
  "R/cascade_helpers.R")
.meta_local_inputs_ok <- is.data.frame(.meta_local_inputs) &&
  identical(names(.meta_local_inputs), c("relative_path", "md5")) &&
  identical(as.character(.meta_local_inputs$relative_path),
            .expected_local_meta_paths) &&
  !anyNA(.meta_local_inputs$md5) &&
  all(grepl("^[0-9a-f]{32}$", as.character(.meta_local_inputs$md5)))
.meta_local_hashes <- if (.meta_local_inputs_ok) stats::setNames(
  as.character(.meta_local_inputs$md5),
  as.character(.meta_local_inputs$relative_path)) else character()
.meta_local_logic_mismatch <- .meta_local_inputs_ok && any(vapply(
  .expected_local_meta_paths, function(path)
    file.exists(path) &&
      !identical(unname(tools::md5sum(path)),
                 unname(.meta_local_hashes[[path]])), logical(1)))
.meta_toolchain_ok <- is.data.frame(.meta_toolchain) &&
  identical(names(.meta_toolchain), c("component", "version")) &&
  identical(as.character(.meta_toolchain$component), "R") &&
  identical(as.character(.meta_toolchain$version), unname(.toolchain_versions[["R"]]))
.meta_leave_out_ok <- is.list(.meta_leave_out) &&
  identical(names(.meta_leave_out), c("2020", "2020_2021")) &&
  identical(as.integer(.meta_leave_out[["2020"]]), 2020L) &&
  identical(as.integer(.meta_leave_out[["2020_2021"]]), c(2020L, 2021L))
# Every tested link has one companion row, and each of its counts reproduces from
# the bundle's own year-pairs.
.tested_units <- as.character(POOLED$unit[POOLED$display == "tested"])
.meta_rows_ok <- is.list(CASCADE_META) && .meta_leave_out_ok &&
  identical(as.character(names(CASCADE_META) %||% character()), .tested_units) &&
  all(vapply(seq_along(CASCADE_META), function(i) {
    x <- CASCADE_META[[i]]
    u <- POOLED[POOLED$display == "tested" & POOLED$unit == .tested_units[i], , drop = FALSE]
    is.list(x) && nrow(u) == 1L && identical(x$unit, u$unit) && identical(x$phrase, u$phrase) &&
      identical(as.integer(x$sites_voting), as.integer(u$sites_voting)) &&
      identical(as.integer(x$went), as.integer(u$went)) &&
      is.list(x$leave_out) && identical(names(x$leave_out), names(.meta_leave_out)) &&
      all(vapply(names(.meta_leave_out), function(set)
        identical(x$leave_out[[set]],
                  cascade_leave_out_counts(SUITE_LINKS, LINK_PAIRS, u$unit, .meta_leave_out[[set]])),
        logical(1)))
  }, logical(1)))

if (!is.list(CASCADE_META) ||
    !identical(attr(CASCADE_META, "schema_version"), CASCADE_META_SCHEMA_VERSION) ||
    !identical(attr(CASCADE_META, "inference_schema"),
               .expected_meta_inference_schema) ||
    !.meta_toolchain_ok || !.meta_rows_ok ||
    !.meta_local_inputs_ok || .meta_local_logic_mismatch ||
    !identical(.meta_source_local_build_inputs, .local_build_inputs) ||
    !identical(attr(CASCADE_META, "source_snapshot_method"),
               CASCADE$meta$source_snapshot_method) ||
    !identical(attr(CASCADE_META, "source_bundle_md5"), .cascade_md5) ||
    !identical(attr(CASCADE_META, "source_bundle_schema"), CASCADE_BUNDLE_SCHEMA_VERSION) ||
    !identical(attr(CASCADE_META, "tier_rule"), TIER_RULE_VERSION) ||
    !identical(attr(CASCADE_META, "priors_version"), CASCADE$meta$priors_version) ||
    !identical(attr(CASCADE_META, "trend_sensitivity_version"), TREND_SENSITIVITY_VERSION) ||
    !identical(attr(CASCADE_META, "trend_sensitivity_note"), TREND_SENSITIVITY_NOTE) ||
    !identical(attr(CASCADE_META, "spatial_sensitivity_version"), SPATIAL_SENSITIVITY_VERSION) ||
    !identical(attr(CASCADE_META, "spatial_sensitivity_note"), SPATIAL_SENSITIVITY_NOTE) ||
    !identical(attr(CASCADE_META, "greenup_index_version"), GREENUP_INDEX_VERSION) ||
    !identical(attr(CASCADE_META, "greenup_index_note"), GREENUP_INDEX_NOTE) ||
    !identical(attr(CASCADE_META, "source_build_script_md5"),
               CASCADE$meta$build_script_md5) ||
    !identical(attr(CASCADE_META, "source_adapters_md5"),
               CASCADE$meta$source_adapters_md5) ||
    length(attr(CASCADE_META, "meta_script_md5")) != 1L ||
    !grepl("^[0-9a-f]{32}$", attr(CASCADE_META, "meta_script_md5") %||% "") ||
    !identical(attr(CASCADE_META, "meta_script_md5"),
               unname(.meta_local_hashes[["scripts/cascade_meta.R"]])) ||
    (file.exists("scripts/cascade_meta.R") &&
      !identical(attr(CASCADE_META, "meta_script_md5"),
                 unname(tools::md5sum("scripts/cascade_meta.R")))) ||
    !identical(attr(CASCADE_META, "r_version"), unname(.toolchain_versions[["R"]]))) {
  stop("data/cascade_meta.rds is stale relative to data/cascade.rds; run scripts/rebuild_all.R.", call. = FALSE)
}
# The network's first screen, computed once from the bundle tables.
NETWORK_LINES <- cascade_network_lines(POOLED, RESPONSE_SUMMARY, CASCADE_META)
# The per-site results counted across sites, with what chance alone would give.
TIER_TALLY <- cascade_tier_tally(SUITE_LINKS)
# The aquatic sites the context cards cover, with the water body each is named for.
AQUATIC_SITE_TABLE <- local({
  aq <- unique(AQUATIC_CARDS[, c("site", "waterbody", "setting_label"), drop = FALSE])
  aq <- aq[order(aq$site, method = "radix"), , drop = FALSE]
  rownames(aq) <- NULL
  aq
})
# Sycamore Creek, the Arizona desert stream, opens the aquatic context (house default: the desert).
AQUATIC_DEFAULT_SITE <- if ("SYCA" %in% AQUATIC_SITE_TABLE$site) "SYCA" else AQUATIC_SITE_TABLE$site[1]
# The aquatic picker: code, water body type and climate setting. The shipped
# files carry no aquatic site names, so the code leads.
aquatic_site_choices <- function() stats::setNames(
  AQUATIC_SITE_TABLE$site,
  sprintf("%s · %s · %s", AQUATIC_SITE_TABLE$site, AQUATIC_SITE_TABLE$waterbody, AQUATIC_SITE_TABLE$setting_label))

site_annual <- function(site) ANNUAL[ANNUAL$site == site, , drop = FALSE]
# The site's climate setting, set by rule from its 30-year normals (data/climate.rds).
site_setting <- function(site) {
  r <- SITE_META[SITE_META$site == site, , drop = FALSE]
  if (nrow(r) == 1L && !is.na(r$setting) && nzchar(r$setting))
    list(setting = as.character(r$setting), label = as.character(r$setting_label),
         fact = as.character(r$setting_fact), rule = as.character(r$setting_rule),
         preseason = as.character(r$preseason_label))
  else stop(sprintf("Bundled climate setting is missing for site '%s'; run scripts/rebuild_all.R.", site), call. = FALSE)
}
site_slabel <- function(site) site_setting(site)$label
# conditional woody structure (live basal area m2/ha) — intermittent per-site context
site_ba <- function(site) {
  r <- SITE_META[SITE_META$site == site, , drop = FALSE]
  if (nrow(r) && "veg_ba_ha" %in% names(r) && is.finite(r$veg_ba_ha[1])) r$veg_ba_ha[1] else NA_real_
}
site_ba_se <- function(site) {
  r <- SITE_META[SITE_META$site == site, , drop = FALSE]
  if (nrow(r) && "veg_ba_se" %in% names(r) && is.finite(r$veg_ba_se[1])) r$veg_ba_se[1] else NA_real_
}
# The Vegetation sibling's plot-event contract. A bundle built from it carries
# per-survey audit columns; a legacy bundle keeps the original wording.
VEG_EVENT_CONTRACT_ID <- "NEON-VST-DP1.10098.001-v2"
veg_rows_event_contract <- function(rows) {
  is.data.frame(rows) && nrow(rows) > 0L && "veg_source_contract" %in% names(rows) &&
    any(as.character(rows$veg_source_contract) %in% VEG_EVENT_CONTRACT_ID)
}
VEG_EVENT_SHAPED <- veg_rows_event_contract(SITE_META)
# the precomputed stated-link rows for a site (the test runs at build time only)
site_links_cached <- function(site) {
  if (nrow(SUITE_LINKS) && "site" %in% names(SUITE_LINKS)) {
    r <- SUITE_LINKS[SUITE_LINKS$site == site, , drop = FALSE]
    if (nrow(r)) {
      return(r)
    }
  }
  stop(sprintf("Precomputed link rows are missing for site '%s'; run scripts/rebuild_all.R.", site),
       call. = FALSE)
}

# layer count per site (for picker richness) + default to the richest
site_layer_count <- function(site) sum(layers_present(site_annual(site), SIGNALS))
ALL_SITES <- sort(unique(ANNUAL$site))
SITE_LAYERS <- vapply(ALL_SITES, site_layer_count, integer(1))
# sites worth exploring = >=3 measurement layers; default to a richly covered site
# (one that actually has the phenology hinge — that's the point of the app)
RICH_SITES <- ALL_SITES[SITE_LAYERS >= 3]
.has_phen <- function(s) unname(layers_present(site_annual(s), SIGNALS)["phenology"])
DEFAULT_SITE <- {
  # SRER (Santa Rita Experimental Range, AZ) is the owner's settled default site for
  # the whole NEON suite. The choice is thematic, not picked for a statistic. The
  # phenology card renders its honest empty state at SRER by design.
  # Fallback, only when SRER is absent from the bundle: the first of JORN, ONAQ,
  # SJER, MOAB that is in the candidate set, else the candidate with the most
  # finite annual values. Any fallback is announced with message(), never silent.
  full <- ALL_SITES[vapply(ALL_SITES, .has_phen, logical(1)) & SITE_LAYERS >= 4]
  cand <- if (length(full)) full else if (length(RICH_SITES)) RICH_SITES else ALL_SITES
  if ("SRER" %in% ALL_SITES) {
    "SRER"
  } else {
    alt <- intersect(c("JORN", "ONAQ", "SJER", "MOAB"), cand)
    sel <- if (length(alt)) {
      alt[[1]]
    } else {
      sc <- vapply(cand, function(s) sum(vapply(SIGNALS$key, function(k) sum(is.finite(site_annual(s)[[k]])), integer(1))), integer(1))
      cand[which.max(sc)]
    }
    message(sprintf("DEFAULT_SITE: SRER unavailable; falling back to %s", sel))
    sel
  }
}

# ---- Desert-night creative system (matches the DDL suite cover) -----------------
# Dark sky + teal/coral/gold. Key NAMES are kept (server.R references DDL$sky etc.),
# only the VALUES are remapped to the desert palette so the charts re-theme with one edit.
DDL <- list(
  navy = "#0e1d40", navy2 = "#16345e", teal = "#2dd4bf", bright = "#5eead4",
  cardinal = "#fb8a7e", coral = "#fb8a7e", gold = "#ffd24a", gold2 = "#e0b43a",
  sky = "#43b8e8", green = "#5fb56a", green2 = "#9bd24a",
  ink = "#eaf2ff", muted = "#9fb0cf", bg = "#070d1f", paper = "#0e1d40", line = "rgba(255,255,255,0.12)"
)
# Light "desert-day" base is the DEFAULT (input_dark_mode mode="light"); the user can
# toggle to the dark desert-night showcase. The navy hero command band stays navy in both.
# Avoid adding a startup font-fetching helper here: it can make cold starts depend on network availability.
# This system-only stack deliberately has no runtime network font dependency.
APP_FONT_STACK <- "system-ui, -apple-system, BlinkMacSystemFont, 'Segoe UI', sans-serif"
APP_FONT_COLLECTION <- font_collection(
  "system-ui", "-apple-system", "BlinkMacSystemFont", "Segoe UI", "sans-serif")
app_theme <- bs_theme(
  version = 5, bg = "#eef3fb", fg = "#16243a",
  primary = "#0b6f68", secondary = "#b74338", success = "#287a3b", info = "#176b98",
  warning = "#9a7200", danger = "#b74338",
  base_font = APP_FONT_COLLECTION, heading_font = APP_FONT_COLLECTION,
  "border-radius" = "12px"
)

asset_url <- function(path) {
  f <- file.path("www", path)
  v <- if (file.exists(f)) as.integer(as.numeric(file.mtime(f))) else 0L
  sprintf("%s?v=%s", path, v)
}
spin <- function(x, ...) shinycssloaders::withSpinner(x, color = DDL$sky, type = 6)
info_pop <- function(title, ..., placement = "auto") {
  bslib::popover(
    tags$span(class = "info-dot", `aria-label` = paste("More information:", title),
              title = title, bsicons::bs_icon("info-circle")),
    ..., title = title, placement = placement
  )
}

# ---- NEON Explorer Suite registry: the ten apps ---------------------------------
# Display names follow the Small Mammal Tracker's in-app suite card (its default
# branch) so the suite reads the same everywhere; this app's own entry uses the
# suite name "Response Atlas". Each URL is the app's GitHub Pages cover.
SUITE_APPS <- data.frame(
  key = c("mammal", "plant", "phe", "veg", "beetle", "water", "mosq", "inverts", "bird", "atlas"),
  name = c("Small Mammals", "Plant Diversity", "Plant Phenology", "Vegetation Structure",
           "Ground Beetles", "Water Chemistry", "Mosquito Pulse", "My Little Inverts",
           "Breeding Birds", "Response Atlas"),
  slug = c("NEON-Small-Mammal-Tracker-App", "NEON-Plant-Diversity", "NEON-Plant-Phenology-Explorer",
           "NEON-Vegetation-Structure-Explorer", "NEON-Ground-Beetle-Tracker",
           "NEON-WaterChemistry-Analyte-Viewer-App", "NEON-Mosquito-Pulse", "NEON-My-Little-Inverts",
           "NEON-Breeding-Birds", "NEON-Driver-Cascade"),
  stringsAsFactors = FALSE)
SUITE_APPS$url <- sprintf("https://tgilbert14.github.io/%s/", SUITE_APPS$slug)
SUITE_APPS$self <- SUITE_APPS$key == "atlas"

# The nine NEON products this atlas reads, keyed like meta$source_products$product.
SOURCE_PRODUCTS <- data.frame(
  product = c("mammal", "plant", "veg", "bird", "phe", "mosq", "beetle", "water", "inv"),
  label = c("Small mammals", "Plant diversity", "Vegetation structure", "Breeding birds",
            "Plant phenology", "Mosquitoes", "Ground beetles", "Water chemistry",
            "Aquatic invertebrates"),
  dpid = c("DP1.10072.001", "DP1.10058.001", "DP1.10098.001", "DP1.10003.001",
           "DP1.10055.001", "DP1.10043.001", "DP1.10022.001", "DP1.20093.001",
           "DP1.20120.001"),
  stringsAsFactors = FALSE)
# Weather is not a NEON product here. Every weather value is Daymet version 4 R1,
# a 1 km modelled daily grid read at the site's coordinates, carried in the
# suite climate bundle the build reads (data/climate.rds). NEON's own tower and
# gauge stay in the product apps' monthly charts.
WEATHER_SOURCE <- list(
  name = "Daymet version 4 R1",
  doi = as.character(CASCADE$meta$climate_doi),
  years = as.integer(CASCADE$meta$climate_years))
WEATHER_SOURCE$url <- paste0("https://doi.org/", sub("^(https?://(dx\\.)?doi\\.org/|doi:)", "", WEATHER_SOURCE$doi))
weather_source_sentence <- function() sprintf(
  "Weather is %s (doi:%s), a 1 km modelled daily grid read at each site's coordinates for %d to %d. NEON's own tower and rain gauge stay in the product apps' monthly charts.",
  WEATHER_SOURCE$name, sub("^(https?://(dx\\.)?doi\\.org/|doi:)", "", WEATHER_SOURCE$doi),
  WEATHER_SOURCE$years[1], WEATHER_SOURCE$years[2])
neon_product_url <- function(dpid) sprintf("https://data.neonscience.org/data-products/%s", dpid)
suite_link <- function(key, text = NULL, class = NULL) {
  r <- SUITE_APPS[SUITE_APPS$key == key, , drop = FALSE]
  if (!nrow(r)) return(text)
  tags$a(class = class, href = r$url[1], target = "_blank", rel = "noopener", text %||% r$name[1])
}
product_link <- function(dpid, text = dpid) {
  tags$a(href = neon_product_url(dpid), target = "_blank", rel = "noopener", text)
}
# About card: the full ten-app registry.
suite_registry_card <- function() {
  div(class = "about-card about-suite-card",
    h3(bsicons::bs_icon("grid-3x3-gap"), " NEON Explorer Suite"),
    p("Each explorer covers one NEON data product. This atlas reads all nine. Water chemistry and aquatic invertebrates are measured at NEON's aquatic sites, so they are shown as context at those sites and never paired with a land site."),
    div(class = "suite-app-grid", role = "list", lapply(seq_len(nrow(SUITE_APPS)), function(i)
      tags$a(class = paste("suite-app-link", if (SUITE_APPS$self[i]) "suite-app-self" else ""),
             role = "listitem", href = SUITE_APPS$url[i], target = "_blank", rel = "noopener",
             SUITE_APPS$name[i], if (SUITE_APPS$self[i]) tags$span(class = "suite-app-note", " (this app)")))))
}
# Footer: one compact link row.
suite_footer_row <- function() {
  tags$nav(class = "suite-foot-row", `aria-label` = "NEON Explorer Suite",
    tags$span(class = "sfr-lab", "NEON Explorer Suite:"),
    lapply(seq_len(nrow(SUITE_APPS)), function(i)
      tags$a(class = "sfr-link", href = SUITE_APPS$url[i], target = "_blank", rel = "noopener",
             SUITE_APPS$name[i])))
}

# Scope chip on a site-scoped tab head: names the site the tab is showing.
scope_chip <- function(id) {
  div(class = "scope-row", tags$span(class = "scope-chip", bsicons::bs_icon("geo-alt"), " ",
    tags$span(class = "visually-hidden", "Showing site: "), textOutput(id, inline = TRUE)))
}

# Products measured at NEON's aquatic sites (water chemistry, aquatic invertebrates).
# A land site's lines leave them out; the aquatic card carries their line for its site.
AQUATIC_PRODUCTS <- unique(CASCADE_AQUATIC_RESPONSES$product)
LAND_PRODUCTS <- setdiff(SOURCE_PRODUCTS$product, AQUATIC_PRODUCTS)

# ---- per-product release disclosure (shown only when the bundle carries it) ----
# A bundle built with release-aware sources stamps meta$source_products with
# `release`, `data_through` and (optionally) `provisional_from`. Older bundles
# lack these columns, so every display below returns NULL rather than guessing.
# A product read from a feed has one release tag (RELEASE-2026) and, when its feed
# says its data run past that release, the date its provisional data begin. A
# product read from site bundles lists the tags its bundles state, with
# "unrecorded" when one states none.
release_month <- function(x) {
  if (inherits(x, c("Date", "POSIXt"))) return(format(x, "%Y-%m"))
  x <- as.character(x)
  ifelse(!is.na(x) & grepl("^\\d{4}-\\d{2}", x), substr(x, 1L, 7L), x)
}
release_date_text <- function(x) {
  if (inherits(x, c("Date", "POSIXt"))) return(format(x, "%Y-%m-%d"))
  x <- trimws(as.character(x))
  x[!is.na(x) & !nzchar(x)] <- NA_character_
  x
}
# On screen, "2024-11" reads "Nov 2024" and a bare year stays a year. month.abb is
# R's English constant, so the label does not change with the server locale.
through_label <- function(x) {
  x <- as.character(x); out <- x
  ym <- !is.na(x) & grepl("^\\d{4}-\\d{2}$", x)
  out[ym] <- paste(month.abb[as.integer(substr(x[ym], 6L, 7L))], substr(x[ym], 1L, 4L))
  out
}
# Sort key for those labels: a bare year counts as its December.
through_key <- function(x) ifelse(grepl("^\\d{4}-\\d{2}$", x), x, paste0(substr(x, 1L, 4L), "-12"))
source_release_info <- function(sp = CASCADE$meta$source_products) {
  if (!is.data.frame(sp) || !nrow(sp) || !all(c("product", "release", "data_through") %in% names(sp)))
    return(NULL)
  m <- match(as.character(sp$product), SOURCE_PRODUCTS$product)
  out <- data.frame(
    product = as.character(sp$product),
    label = ifelse(is.na(m), as.character(sp$product), SOURCE_PRODUCTS$label[m]),
    dpid = ifelse(is.na(m), NA_character_, SOURCE_PRODUCTS$dpid[m]),
    release = as.character(sp$release),
    data_through = release_month(sp$data_through),
    # kept as the source states it: a feed names the day ("2025-01-06"), a bundle the month
    provisional_from = if ("provisional_from" %in% names(sp)) release_date_text(sp$provisional_from) else NA_character_,
    doi = if ("doi" %in% names(sp)) sub("^(https?://(dx\\.)?doi\\.org/|doi:)", "", trimws(as.character(sp$doi)), ignore.case = TRUE) else NA_character_,
    stringsAsFactors = FALSE)
  out <- out[!is.na(out$release) & nzchar(out$release) & !is.na(out$data_through) & nzchar(out$data_through), , drop = FALSE]
  if (!nrow(out)) return(NULL)
  out[order(match(out$product, SOURCE_PRODUCTS$product)), , drop = FALSE]
}
# The release DOI (when the bundle records one) as a doi.org link.
release_doi_link <- function(r) {
  d <- r$doi %||% NA_character_
  if (is.na(d) || !nzchar(d)) return(NULL)
  tags$a(href = paste0("https://doi.org/", d), target = "_blank", rel = "noopener", paste0("doi:", d))
}
# The release tags one release field names; a bundle that records none reads
# "unrecorded", which is not a tag.
release_tags <- function(x) {
  x <- as.character(x)[1]
  if (is.na(x)) return(character())
  x <- trimws(strsplit(x, ";", fixed = TRUE)[[1]])
  x[nzchar(x) & x != "unrecorded"]
}
release_partly_unrecorded <- function(x) {
  x <- as.character(x)[1]
  length(release_tags(x)) > 0L && "unrecorded" %in% trimws(strsplit(x, ";", fixed = TRUE)[[1]])
}
RELEASE_UNRECORDED_WORDS <- "release not recorded in the site bundles the Atlas reads"
# ", with provisional data from 2025-01-06" when the product records that date.
provisional_words <- function(r) {
  pf <- r$provisional_from %||% NA_character_
  if (is.na(pf) || !nzchar(pf)) "" else sprintf(", with provisional data from %s", through_label(pf))
}
# One product's release in plain words: "NEON RELEASE-2026", then its DOI and the
# date its provisional data begin when the bundle records them.
release_words <- function(r, doi = TRUE, provisional = TRUE) {
  tg <- release_tags(r$release)
  w <- if (!length(tg)) RELEASE_UNRECORDED_WORDS else
    paste0("NEON ", cascade_join_words(tg),
           if (release_partly_unrecorded(r$release)) " where a site bundle records one" else "")
  paste0(w,
         if (doi && !is.na(r$doi) && nzchar(r$doi)) sprintf(", doi:%s", r$doi) else "",
         if (provisional) provisional_words(r) else "")
}
release_text <- function(r)
  sprintf("data through %s (%s)", through_label(r$data_through), release_words(r))
# The data-through sentence for a set of products (rows of source_release_info()).
# A land site's line gives the span of the land products and their releases once;
# the aquatic card (by_product = TRUE) names each product with its own date and release.
data_through_sentence <- function(ri, by_product = FALSE) {
  if (is.null(ri) || !nrow(ri)) return(NULL)
  if (by_product)
    return(sprintf("Data through %s.", cascade_join_words(vapply(seq_len(nrow(ri)), function(i)
      sprintf("%s for %s (%s)", through_label(ri$data_through[i]), tolower(ri$label[i]),
              release_words(ri[i, , drop = FALSE])), character(1)))))
  key <- through_key(ri$data_through)
  # among products that end in the same month, print a month before a bare year
  pick <- function(x) x[order(!grepl("^\\d{4}-\\d{2}$", x))][1]
  lo <- through_label(pick(ri$data_through[key == min(key)]))
  hi <- through_label(pick(ri$data_through[key == max(key)]))
  span <- if (identical(lo, hi)) lo else sprintf("%s to %s, depending on the product", lo, hi)
  tg <- lapply(ri$release, release_tags)
  known <- sort(unique(unlist(tg)), method = "radix")
  none <- !lengths(tg)
  some <- !none & vapply(ri$release, release_partly_unrecorded, logical(1))
  prov <- !is.na(ri$provisional_from) & nzchar(ri$provisional_from)
  bits <- c(
    if (length(known)) paste("NEON", cascade_join_words(known)),
    if (any(none)) sprintf("%s for %s", RELEASE_UNRECORDED_WORDS, cascade_join_words(tolower(ri$label[none]))),
    if (any(some)) sprintf("release not recorded in some site bundles the Atlas reads for %s",
                           cascade_join_words(tolower(ri$label[some]))),
    if (any(prov)) sprintf("provisional data from %s for %s", through_label(ri$provisional_from[prov]),
                           tolower(ri$label[prov])))
  sprintf("Data through %s (%s).", span, paste(bits, collapse = "; "))
}

# ---- site report PDF: base graphics only, no LaTeX, no extra package ------------
# cairo_pdf keeps UTF-8 glyphs; when cairo is unavailable pdf() is used and the
# text is folded to Latin-1 first so the device never drops a line.
report_pdf_text <- function(x, cairo) {
  x <- as.character(x); x[is.na(x)] <- ""
  if (cairo) return(x)
  # Keys are code points (arrows, dashes, ellipsis, comparison signs, curly quotes, check marks).
  rep <- stats::setNames(c("->", "<-", "up", "down", "~", "-", "-", "-", "...", "<=", ">=",
                           "\"", "\"", "'", "'", "fits", "x"),
    intToUtf8(c(0x2192, 0x2190, 0x2191, 0x2193, 0x2248, 0x2013, 0x2014, 0x2212, 0x2026, 0x2264, 0x2265,
                0x201c, 0x201d, 0x2018, 0x2019, 0x2713, 0x2717), multiple = TRUE))
  for (k in names(rep)) x <- gsub(k, rep[[k]], x, fixed = TRUE)
  iconv(x, "UTF-8", "latin1", sub = "?")
}
atlas_report_pdf <- function(file, blocks, footer) {
  cairo <- isTRUE(capabilities("cairo"))
  opened <- if (cairo) tryCatch({
    grDevices::cairo_pdf(file, width = 8.5, height = 11, family = "sans", onefile = TRUE); TRUE
  }, error = function(e) FALSE) else FALSE
  if (!opened) {
    cairo <- FALSE
    grDevices::pdf(file, width = 8.5, height = 11, family = "Helvetica", encoding = "ISOLatin1", onefile = TRUE)
  }
  on.exit(grDevices::dev.off(), add = TRUE)
  tx <- function(x) report_pdf_text(x, cairo)
  W <- 8.5; H <- 11; mx <- 0.7; top <- 0.7; bottom <- 0.9
  page <- 0L; y <- 0
  new_page <- function() {
    graphics::plot.new()
    graphics::par(mar = c(0, 0, 0, 0), xpd = NA)
    graphics::plot.window(xlim = c(0, W), ylim = c(0, H), xaxs = "i", yaxs = "i")
    page <<- page + 1L
    graphics::text(mx, bottom - 0.45, tx(footer), adj = c(0, 0.5), cex = 0.62, col = "#53606d")
    graphics::text(W - mx, bottom - 0.45, sprintf("Page %d", page), adj = c(1, 0.5), cex = 0.62, col = "#53606d")
    y <<- H - top
  }
  line_h <- function(cex) 0.19 * cex
  wrap <- function(s, width_in, cex, font = 1) {
    words <- strsplit(tx(s), " ", fixed = TRUE)[[1]]
    if (!length(words)) return("")
    out <- character(); cur <- ""
    for (w in words) {
      cand <- if (nzchar(cur)) paste(cur, w) else w
      if (graphics::strwidth(cand, units = "inches", cex = cex, font = font) <= width_in || !nzchar(cur)) cur <- cand
      else { out <- c(out, cur); cur <- w }
    }
    c(out, cur)
  }
  ensure <- function(h) if (y - h < bottom) new_page()
  new_page()
  for (b in blocks) {
    if (identical(b$type, "title")) {
      ensure(0.5)
      for (ln in wrap(b$text, W - 2 * mx, 1.45, 2)) {
        graphics::text(mx, y, ln, adj = c(0, 1), cex = 1.45, font = 2, col = "#0b4f49"); y <- y - line_h(1.45) - 0.04 }
      y <- y - 0.06
    } else if (identical(b$type, "h2")) {
      ensure(0.55)
      y <- y - 0.12
      graphics::text(mx, y, tx(b$text), adj = c(0, 1), cex = 1.1, font = 2, col = "#0b4f49")
      y <- y - line_h(1.1) - 0.05
      graphics::segments(mx, y, W - mx, y, col = "#c9d3dd", lwd = 0.8)
      y <- y - 0.08
    } else if (identical(b$type, "p") || identical(b$type, "note")) {
      cex <- if (identical(b$type, "note")) 0.78 else 0.9
      lines <- wrap(b$text, W - 2 * mx - (if (identical(b$type, "note")) 0.24 else 0), cex, b$font %||% 1)
      h <- length(lines) * line_h(cex) + 0.08
      ensure(h + 0.1)
      if (identical(b$type, "note")) {
        graphics::rect(mx, y - h - 0.04, W - mx, y + 0.04, col = "#fff8e6", border = "#e0b43a", lwd = 0.8)
        for (ln in lines) { graphics::text(mx + 0.12, y - 0.02, ln, adj = c(0, 1), cex = cex, col = "#2e2406"); y <- y - line_h(cex) }
        y <- y - 0.18
      } else {
        for (ln in lines) { graphics::text(mx, y, ln, adj = c(0, 1), cex = cex, font = b$font %||% 1, col = "#16243a"); y <- y - line_h(cex) }
        y <- y - 0.08
      }
    } else if (identical(b$type, "table")) {
      df <- b$df; if (!is.data.frame(df) || !nrow(df)) {
        ensure(0.3); graphics::text(mx, y, tx(b$empty %||% "No rows."), adj = c(0, 1), cex = 0.85, col = "#53606d")
        y <- y - 0.3; next }
      cex <- 0.74; lh <- line_h(cex); pad <- 0.05
      tw <- W - 2 * mx; wf <- b$widths %||% rep(1 / ncol(df), ncol(df)); wf <- wf / sum(wf)
      cw <- tw * wf; cx <- mx + c(0, cumsum(cw))[seq_len(ncol(df))]
      draw_row <- function(vals, font, fill) {
        cells <- lapply(seq_along(vals), function(j) wrap(vals[j], cw[j] - 2 * pad, cex, font))
        h <- max(vapply(cells, length, integer(1))) * lh + 2 * pad
        if (y - h < bottom) { new_page(); if (!identical(font, 2)) draw_header() }
        if (!is.null(fill)) graphics::rect(mx, y - h, W - mx, y, col = fill, border = NA)
        for (j in seq_along(cells)) for (k in seq_along(cells[[j]]))
          graphics::text(cx[j] + pad, y - pad - (k - 1) * lh, cells[[j]][k], adj = c(0, 1), cex = cex,
                         font = font, col = if (identical(font, 2)) "#ffffff" else "#16243a")
        y <<- y - h
        graphics::segments(mx, y, W - mx, y, col = "#d8e0ea", lwd = 0.5)
      }
      draw_header <- function() draw_row(names(df), 2, "#0f6a5b")
      ensure(0.6)
      draw_header()
      for (i in seq_len(nrow(df))) draw_row(vapply(df[i, , drop = FALSE], function(v) as.character(v[[1]]), character(1)),
                                            1, if (i %% 2 == 0) "#f3f6fa" else NULL)
      y <- y - 0.12
    }
  }
  invisible(file)
}
# Plotly export: the modebar shows on hover with a single PNG button.
plotly_export_config <- function(p, filename) {
  plotly::config(p, displayModeBar = "hover", displaylogo = FALSE, responsive = TRUE,
                 modeBarButtons = list(list("toImage")),
                 toImageButtonOptions = list(format = "png", filename = filename, scale = 2))
}

# ---- Sources panel (About tab): read from the suite table, never retyped here ----
# Every stated driver carries its own source in data/driver_priors.csv. Folded by
# default so it informs without crowding the page.
cascade_sources <- function() {
  src <- unique(PRIORS[nzchar(as.character(PRIORS$source_label)), c("source_label", "source_url"), drop = FALSE])
  src <- src[order(src$source_label), , drop = FALSE]
  ref <- function(...) tags$li(htmltools::HTML(paste0(...)))
  cited <- lapply(seq_len(nrow(src)), function(i) tags$li(
    if (nzchar(as.character(src$source_url[i])))
      tags$a(href = src$source_url[i], target = "_blank", rel = "noopener", src$source_label[i])
    else src$source_label[i]))
  div(
    class = "about-card", h3(bsicons::bs_icon("journal-text"), " Sources"),
    tags$p(
      class = "src-lead",
      sprintf("The stated drivers come from the suite table (version %s). Each row there gives its reason, its basis and, where one exists, the study behind it. A citation says where the expectation comes from. It does not say the study found the same thing at these sites.",
              CASCADE$meta$priors_version)
    ),
    tags$details(
      class = "src-panel",
      tags$summary(bsicons::bs_icon("book"), " Show the reference list"),
      div(
        class = "src-body",
        tags$h4("Studies named in the table of stated drivers"), tags$ol(cited),
        tags$h4("Weather"),
        tags$ol(tags$li("Thornton and others (2022). Daymet: Daily Surface Weather Data on a 1-km Grid for North America, Version 4 R1. ORNL DAAC. ",
                        tags$a(href = WEATHER_SOURCE$url, target = "_blank", rel = "noopener", WEATHER_SOURCE$url))),
        tags$h4("Method"),
        tags$ol(
          ref("Edgington &amp; Onghena (2007). <i>Randomization Tests</i> (4th ed.). The shuffle test behind each site's p."),
          ref("Sokal &amp; Rohlf (1995). <i>Biometry</i> (3rd ed.). The sign test for the count across sites."),
          ref("Holm (1979). A simple sequentially rejective multiple test procedure. <i>Scand. J. Stat.</i> The correction across tested links.")
        ),
        tags$h4("NEON's continental design"),
        tags$ol(
          ref("Keller, Schimel, Hargrove &amp; Hoffman (2008). A continental strategy for NEON. <i>Front. Ecol. Environ.</i>"),
          ref("Heffernan et al. (2014). Macrosystems ecology. <i>Front. Ecol. Environ.</i>")
        )
      )
    )
  )
}

# ---- the suite huddle: a tiny cluster of sibling mascots (the cascade has no single
# creature, so it gets a "tiny suite" — a consumer, a flier, and a producer — used once
# as a first-visit onboarding nudge in the corner). Flat, no-gradient, reused-safe SVGs. ----
MASCOT_HUDDLE <- htmltools::HTML('<span class="cg-mascots" aria-hidden="true"><svg class="mascot mascot-bird" viewBox="0 0 120 120"><g fill="#f0b94a"><path d="M54,30 L57,16 L62,30 Z"/><path d="M62,30 L65,14 L70,30 Z"/></g><ellipse cx="60" cy="66" rx="32" ry="33" fill="#ffce5a"/><ellipse cx="60" cy="76" rx="19" ry="21" fill="#fff3d6"/><g class="mascot-ear-l"><path d="M30,58 Q14,66 22,86 Q34,80 40,64 Z" fill="#e0714a"/></g><g class="mascot-ear-r"><path d="M90,58 Q106,66 98,86 Q86,80 80,64 Z" fill="#e0714a"/></g><path d="M54,68 L66,68 L60,80 Z" fill="#f0993a"/><g class="mascot-eyes"><circle cx="50" cy="60" r="6.5" fill="#2a160a"/><circle cx="70" cy="60" r="6.5" fill="#2a160a"/><circle cx="48" cy="57.5" r="2.4" fill="#fff"/><circle cx="68" cy="57.5" r="2.4" fill="#fff"/></g></svg><svg class="mascot mascot-mouse" viewBox="0 0 120 120"><g class="mascot-ear-l"><circle cx="42" cy="34" r="14" fill="#5aa0d8"/><circle cx="43" cy="36" r="8" fill="#ffd24a"/></g><g class="mascot-ear-r"><circle cx="78" cy="34" r="14" fill="#5aa0d8"/><circle cx="77" cy="36" r="8" fill="#ffd24a"/></g><path d="M88,82 Q110,94 113,72" fill="none" stroke="#5a93c8" stroke-width="4" stroke-linecap="round"/><ellipse cx="60" cy="66" rx="32" ry="33" fill="#5aa0d8"/><ellipse cx="60" cy="76" rx="20" ry="22" fill="#eaf2ff"/><path d="M55,70 Q60,68 65,70 Q62,77 60,77 Q58,77 55,70 Z" fill="#fb8a7e"/><g class="mascot-eyes"><circle cx="50" cy="60" r="6.5" fill="#0a1a2e"/><circle cx="70" cy="60" r="6.5" fill="#0a1a2e"/><circle cx="48" cy="57.5" r="2.4" fill="#fff"/><circle cx="68" cy="57.5" r="2.4" fill="#fff"/></g></svg><svg class="mascot mascot-sprout" viewBox="0 0 120 120"><path d="M60,60 L60,30" stroke="#4aa050" stroke-width="4" stroke-linecap="round"/><g class="mascot-ear-l"><path d="M60,36 C40,24 24,30 22,46 C40,52 56,46 60,36 Z" fill="#5fd16a"/></g><g class="mascot-ear-r"><path d="M60,36 C80,24 96,30 98,46 C80,52 64,46 60,36 Z" fill="#5fd16a"/></g><ellipse cx="60" cy="76" rx="28" ry="26" fill="#d8cf9e"/><g class="mascot-eyes"><circle cx="51" cy="72" r="6" fill="#3a2a12"/><circle cx="69" cy="72" r="6" fill="#3a2a12"/><circle cx="49" cy="69.5" r="2.2" fill="#fff"/><circle cx="67" cy="69.5" r="2.2" fill="#fff"/></g></svg></span>')

# ---- concept glossary: a tappable ⓘ that explains a term in plain English ----
# cpop("trophic") drops a small info dot that pops the definition. Sprinkled on the
# concepts a newcomer hits first (the measurement layers, lag, the climate setting…).
CONCEPT <- list(
  trophic   = list(t = "Measurement layer", b = "A visual group for related yearly signals: weather, green-up timing, plant observations, or animal observations. Stacking these layers does not test a food-web path."),
  climate   = list(t = "Weather windows", b = "Seasonal totals and means from Daymet, a 1 km modelled daily grid read at the site's coordinates. The windows on this chart are the ones stated for this site's climate setting. Snow values are modelled."),
  phenology = list(t = "Green-up timing index", b = "A day-of-year index computed in the Atlas from NEON phenology visits. Repeated species are centred on their own usual timing and weighted equally; smaller means earlier, but the value is not a pooled observed date. Records already active at the first visit are left out, which is not the same as modelling them and can select plants by visit timing."),
  producer  = list(t = "Plant observations", b = "Plant richness per 1 m\u00b2 quadrat and introduced cover, each the Plant Diversity app's own yearly number, and a fruiting summary. In the monsoon desert the plant rows are held as not ready until the app states which month its survey falls in."),
  consumer  = list(t = "Animal detection and catch summaries", b = "Small-mammal, bird, mosquito and ground-beetle numbers are each product app's own yearly index per unit of effort (trap-nights for small mammals and ground beetles, valid six-minute counts for birds, trap-hours for mosquitoes). A year the app marks thin is drawn and left out of every test. These are within-site indices, not headcounts."),
  lag       = list(t = "The year before", b = "Some drivers are stated a year ahead: this year's rain is paired with next year's count. The point on the chart is labelled with the year of the count."),
  zscore    = list(t = "Scaled within the site", b = "Each signal is rescaled so 0 is its own average year and +1 is one standard deviation above. Signals in different units can then share one axis, so you compare when lines rise and fall, not how high they sit."),
  setting   = list(t = "Climate setting", b = "One of eleven settings, set by rule from the site's 30-year Daymet normals (aridity, how much of the year's rain falls in July to September, snow). The setting decides which weather driver is stated for each measure before any test. It is never chosen from the site's results."),
  tier      = list(t = "How far a result goes", b = "Under six year-pairs nothing is read. With six or more, a stated main driver is 'suggestive' when a shuffle test gives p under 0.05 in the stated direction, and 'supported' only with ten or more pairs, p under 0.01, an interval clear of zero and the same direction with the trend removed. Otherwise it reads 'no clear link', or 'opposite' when p is under 0.05 the other way."),
  vote      = list(t = "One vote per site", b = "Across sites each site casts one vote: did its correlation go the stated way. The size of r plays no part and r is never compared between sites. A link is tested only when five or more sites vote, with an exact one-sided sign test."),
  standing  = list(t = "Conditional woody structure", b = "Live basal area (m²/ha) is averaged only among plots containing qualifying stem records. The source cannot distinguish sampled-zero from unsampled plots, so zero-stem and unobserved plots are not imputed; plot-support denominators remain visible. This intermittent structural context is neither site-wide standing stock, annual productivity, nor a causal rung."),
  standing_events = list(t = "Conditional woody structure", b = "Live basal area (m²/ha) is averaged over plots whose selected survey has at least one qualifying live stem. Each plot contributes one survey, its latest usable NEON survey, and its stems are divided by that survey's own sampled area. The Atlas keeps the conditional estimand: plots whose selected survey has no qualifying live stem, including NEON-recorded absences, are left out rather than counted as zero. Plot-support counts remain visible. This intermittent structural context is neither site-wide standing stock, annual productivity, nor a causal rung.")
)
cpop <- function(key, placement = "auto") {
  c <- CONCEPT[[key]]
  if (is.null(c)) {
    return(NULL)
  }
  bslib::popover(
    tags$span(class = "concept-i", `aria-label` = paste("More information:", c$t),
              title = c$t, bsicons::bs_icon("info-circle")),
    tags$p(c$b), title = c$t, placement = placement
  )
}
insight_banner <- function(icon, ..., tone = "navy") {
  div(class = paste("chart-insight", paste0("ci-", tone)), bsicons::bs_icon(icon), div(class = "ci-text", ...))
}
# section-to-section handoff chip (turns parallel tabs into a guided sequence)
handoff <- function(label, tab) {
  div(
    class = "tab-handoff",
    tags$a(
      href = "#", class = "handoff-chip",
      `data-shiny-input` = "gotoTab", `data-shiny-value` = tab,
      label, " ", bsicons::bs_icon("arrow-right-circle-fill")
    )
  )
}
card_head <- function(icon, title, ...) {
  bslib::card_header(class = "with-info",
    tags$h3(class = "ch-title", bsicons::bs_icon(icon), " ", title), ...)
}
fmt_int <- function(x) format(round(as.numeric(x)), big.mark = ",", trim = TRUE)
sig_label <- function(k) {
  r <- SIGNALS[SIGNALS$key == k, ]
  if (nrow(r)) r$label[1] else k
}
sig_unit <- function(k) {
  r <- SIGNALS[SIGNALS$key == k, ]
  if (nrow(r)) r$unit[1] else ""
}
# Where a yearly number comes from ("feed", "Daymet" or "computed in the Atlas") and the
# effort unit a feed states for it.
sig_source <- function(k) {
  r <- SIGNALS[SIGNALS$key == k, ]
  if (nrow(r) && "source" %in% names(r)) as.character(r$source[1]) else "computed in the Atlas"
}
sig_effort_unit <- function(k) {
  r <- SIGNALS[SIGNALS$key == k, ]
  if (nrow(r) && "effort_unit" %in% names(r) && !is.na(r$effort_unit[1])) as.character(r$effort_unit[1]) else ""
}
# The small-mammal number is the Small Mammal app's own yearly catch index, read from
# its feed. A thin year (under 3 trapped months or 300 trap-nights) is drawn and left
# out of every test.
MAMMAL_UI <- list(
  plain_name = "month-adjusted small-mammal catch",
  gloss_title = "Catch index (month-adjusted)",
  gloss_body = "Small mammals caught per 100 trap-nights in each plot and month, minus what the site usually catches in that calendar month, averaged over the year. Zero means a usual year for the months that were trapped. It is a <b>relative index within one site</b>, not a headcount.",
  about_label = "Small-mammal catch index",
  about_text = " is the Small Mammal app's own month-adjusted annual index (captures per 100 deployed trap-nights in each plot and month, minus the site's own mean for that calendar month, averaged over the year). That app marks a year thin when it has under 3 trapped months or 300 trap-nights. The index is not effort-standardised across sites, so read within-site trends only. ",
  export_header = "# Annual + seasonal signals. mammal_cpue is a within-site month-adjusted index (CPUE anomaly: per 100 trap-nights, minus the site's mean for that calendar month), NOT cross-site standardized.",
  codebook_note = "<b>mammal_cpue</b> = the Small Mammal app's catch index, read from its feed: the mean over the year's plot-months of (100 &times; captures / deployed trap-nights &minus; the site's mean for that calendar month) (sprung/disturbed traps = &frac12; a trap-night, Nelson &amp; Clark 1973; captures counted by tagID). NA for a thin year (under 3 sampled calendar months or 300 trap-nights; the value stays in the bundle's <code>annual_long</code> table). A within-site relative index, NOT cross-site standardized. <code>mammal_cpue_effort</code> is the trap-nights behind it.")
# site dropdown choices, most measurement layers first ("SRER · Santa Rita … · 4 layers")
cascade_site_choices <- function() {
  ord <- order(-SITE_LAYERS, ALL_SITES)
  s <- ALL_SITES[ord]
  lay <- SITE_LAYERS[ord]
  nm <- vapply(seq_along(s), function(i) {
    row <- neon_sites[neon_sites$site == s[i], ]
    sprintf("%s · %s · %d layer%s", s[i], if (nrow(row)) row$name[1] else s[i], lay[i], if (lay[i] == 1) "" else "s")
  }, character(1))
  stats::setNames(s, nm)
}
