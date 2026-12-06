# ===========================================================================
# NEON Cross-Product Response Atlas: cascade_meta.R
# The companion to the count across sites. For every stated link that is tested
# (five or more voting sites), it counts the same sites again with the years NEON
# sampled less left out: 2020, and 2020 with 2021 (COVID-19 reduced field visits
# from March 2020 through 2021). A site whose remaining pairs fall under six does
# not vote. These are counts beside the verdict; they carry no p value.
#
# It holds no pooled correlation. r is a within-site number and is never
# compared or averaged between sites, so the random-effects pooled r this file
# held until December 2026 is gone.
#
# Reads the staged data/cascade.rds (suite_links, link_pairs, pooled) and writes
# data/cascade_meta.rds. Private child of scripts/rebuild_all.R.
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
setwd_repo_root()
source("scripts/generation_guard.R", local = TRUE)


CASCADE_META_INFERENCE_SCHEMA <- "cascade-companion-leave-years-out-count-v1"
# Response years left out, and why. Each set is one count beside a tested verdict.
CASCADE_META_LEAVE_OUT <- list(`2020` = 2020L, `2020_2021` = c(2020L, 2021L))
CASCADE_META_LEAVE_OUT_REASON <- paste(
  "NEON sampled less from March 2020 through 2021 (COVID-19), so the count is",
  "repeated with those response years left out; a site left with under six pairs does not vote")
LOCAL_META_INPUT_PATHS <- c(
  "scripts/cascade_meta.R", "scripts/generation_guard.R",
  "R/cascade_helpers.R")
cascade_meta_local_input_inventory <- function(paths) {
  if (any(!file.exists(paths)))
    stop(sprintf("local meta input(s) missing: %s",
                 paste(paths[!file.exists(paths)], collapse = ", ")),
         call. = FALSE)
  data.frame(relative_path = paths, md5 = unname(tools::md5sum(paths)),
             stringsAsFactors = FALSE)
}
LOCAL_META_INPUTS <- cascade_meta_local_input_inventory(LOCAL_META_INPUT_PATHS)
assert_local_meta_inputs_unchanged <- function() {
  current <- cascade_meta_local_input_inventory(LOCAL_META_INPUT_PATHS)
  if (!identical(LOCAL_META_INPUTS, current))
    stop("local executable meta inputs changed during generation; discard and rerun scripts/rebuild_all.R",
         call. = FALSE)
  invisible(TRUE)
}
META_SCRIPT_MD5 <- LOCAL_META_INPUTS$md5[
  match("scripts/cascade_meta.R", LOCAL_META_INPUTS$relative_path)]

eval(parse(file = "R/cascade_helpers.R", encoding = "UTF-8", keep.source = FALSE), envir = .GlobalEnv) # schema/tier constants and %||%
assert_local_meta_inputs_unchanged()

source_bundle_md5 <- unname(tools::md5sum("data/cascade.rds"))
cascade <- readRDS("data/cascade.rds")
SOURCE_LOCAL_BUILD_INPUT_PATHS <- c(
  "scripts/build_cascade.R", "scripts/generation_guard.R",
  "scripts/source_snapshot.R", "R/cascade_helpers.R",
  "R/site_metadata.R", "R/source_adapters.R",
  "R/climate.R", "data/climate.rds", "data/climate_aquatic.rds",
  "data/driver_priors.csv")
source_local_build_inputs <- cascade$meta$local_build_inputs
if (!is.data.frame(source_local_build_inputs) ||
    !identical(names(source_local_build_inputs), c("relative_path", "md5")) ||
    !identical(as.character(source_local_build_inputs$relative_path),
               SOURCE_LOCAL_BUILD_INPUT_PATHS) ||
    anyNA(source_local_build_inputs$md5) ||
    !all(grepl("^[0-9a-f]{32}$", as.character(source_local_build_inputs$md5))))
  stop("cascade.rds has malformed local executable-input lineage; rebuild cascade.rds first",
       call. = FALSE)
if (!identical(source_local_build_inputs,
               cascade_meta_local_input_inventory(SOURCE_LOCAL_BUILD_INPUT_PATHS)))
  stop("cascade.rds was built by different local executable inputs; use scripts/rebuild_all.R",
       call. = FALSE)
bundle_toolchain <- cascade$meta$build_toolchain
if (!is.data.frame(bundle_toolchain) ||
    length(setdiff(c("component", "version"), names(bundle_toolchain))) ||
    !"R" %in% as.character(bundle_toolchain$component) ||
    anyNA(bundle_toolchain$version))
  stop("cascade.rds has an incomplete build toolchain; rebuild cascade.rds first",
       call. = FALSE)
bundle_r <- as.character(bundle_toolchain$version[bundle_toolchain$component == "R"])
if (!identical(bundle_r, as.character(getRversion())))
  stop("the companion must run with the same R version as cascade.rds; use scripts/rebuild_all.R",
       call. = FALSE)
if (!identical(cascade$meta$build_script_md5 %||% NA_character_,
               unname(tools::md5sum("scripts/build_cascade.R"))) ||
    !identical(cascade$meta$source_adapters_md5 %||% NA_character_,
               unname(tools::md5sum("R/source_adapters.R"))))
  stop("cascade.rds was built by different local adapter/build logic; use scripts/rebuild_all.R",
       call. = FALSE)
if (!identical(cascade$meta$schema_version %||% NA_character_, CASCADE_BUNDLE_SCHEMA_VERSION) ||
    !identical(cascade$meta$tier_rule %||% NA_character_, TIER_RULE_VERSION))
  stop("cascade.rds was built under another schema or tier rule; use scripts/rebuild_all.R",
       call. = FALSE)

links <- cascade$suite_links
pairs <- cascade$link_pairs
pooled <- cascade$pooled
if (!is.data.frame(links) || length(setdiff(CASCADE_LINK_COLS, names(links))) ||
    !is.data.frame(pairs) ||
    length(setdiff(c("site", "response", "role", "driver", "lag", "response_year", "x", "y"), names(pairs))) ||
    !is.data.frame(pooled) || length(setdiff(CASCADE_POOLED_COLS, names(pooled))))
  stop("cascade.rds does not hold the stated-link tables the companion reads", call. = FALSE)

tested <- pooled[pooled$display == "tested", , drop = FALSE]
res <- lapply(seq_len(nrow(tested)), function(i) {
  u <- tested[i, ]
  # Parity first: with no year left out the pairs must reproduce the bundle's own
  # count, or the year-level table and the link table have drifted apart.
  same <- cascade_leave_out_counts(links, pairs, u$unit, integer())
  if (same$under_six != 0L || same$voting != u$sites_voting || same$went != u$went)
    stop(sprintf("link_pairs do not reproduce the count for %s (%d of %d against %d of %d)",
                 u$unit, same$went, same$voting, u$went, u$sites_voting), call. = FALSE)
  list(unit = u$unit, response = u$response, kind = u$kind, expected = u$expected,
       lag = as.integer(u$lag), phrase = u$phrase,
       sites_voting = as.integer(u$sites_voting), went = as.integer(u$went),
       leave_out = lapply(CASCADE_META_LEAVE_OUT, function(years)
         cascade_leave_out_counts(links, pairs, u$unit, years)))
})
names(res) <- tested$unit

attr(res, "schema_version") <- CASCADE_META_SCHEMA_VERSION
attr(res, "inference_schema") <- CASCADE_META_INFERENCE_SCHEMA
attr(res, "leave_out") <- CASCADE_META_LEAVE_OUT
attr(res, "leave_out_reason") <- CASCADE_META_LEAVE_OUT_REASON
attr(res, "source_bundle_md5") <- source_bundle_md5
attr(res, "source_bundle_schema") <- cascade$meta$schema_version %||% NA_character_
attr(res, "tier_rule") <- cascade$meta$tier_rule %||% NA_character_
attr(res, "priors_version") <- cascade$meta$priors_version %||% NA_character_
attr(res, "greenup_index_version") <- GREENUP_INDEX_VERSION
attr(res, "greenup_index_note") <- GREENUP_INDEX_NOTE
attr(res, "trend_sensitivity_version") <- TREND_SENSITIVITY_VERSION
attr(res, "trend_sensitivity_note") <- TREND_SENSITIVITY_NOTE
attr(res, "spatial_sensitivity_version") <- SPATIAL_SENSITIVITY_VERSION
attr(res, "spatial_sensitivity_note") <- SPATIAL_SENSITIVITY_NOTE
attr(res, "built") <- cascade$meta$built_when
attr(res, "source_snapshot_method") <- cascade$meta$source_snapshot_method
attr(res, "source_build_script_md5") <- cascade$meta$build_script_md5
attr(res, "source_adapters_md5") <- cascade$meta$source_adapters_md5
attr(res, "source_local_build_inputs") <- source_local_build_inputs
attr(res, "local_meta_inputs") <- LOCAL_META_INPUTS
attr(res, "meta_script_md5") <- META_SCRIPT_MD5
attr(res, "build_toolchain") <- data.frame(component = "R", version = as.character(getRversion()),
                                           stringsAsFactors = FALSE)
attr(res, "r_version") <- as.character(getRversion())

cat("\n==== Companion: the tested count with thin-sampling years left out ====\n")
if (!length(res)) cat("No stated link has five voting sites, so there is nothing to recount.\n")
for (r in res) {
  cat(sprintf("\n%s: %d of %d sites\n", r$phrase, r$went, r$sites_voting))
  for (lo in r$leave_out)
    cat(sprintf("  %s left out: %d of %d (%d site%s under six pairs%s)\n",
                paste(lo$years, collapse = " and "), lo$went, lo$voting, lo$under_six,
                if (lo$under_six == 1L) "" else "s",
                if (nzchar(lo$against_sites)) paste0("; against: ", lo$against_sites) else ""))
}

assert_local_meta_inputs_unchanged()
res <- cascade_normalize_artifact_text(res)
cascade_assert_artifact_text(res, "data/cascade_meta.rds")
saveRDS(res, "data/cascade_meta.rds")
cat("\nwrote data/cascade_meta.rds (companion counts; the All sites tab and the About tab read it)\n")
