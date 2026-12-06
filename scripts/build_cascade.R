# ===========================================================================
# NEON Cross-Product Response Atlas, build_cascade.R
# Assembles the per-site yearly table from the nine sibling products, takes the
# weather windows from the suite climate bundles (data/climate.rds and, for the
# aquatic sites, data/climate_aquatic.rds; Daymet), and tests the driver stated
# for each site's climate setting with the suite method (R/climate.R). Reads
# existing .rds only; no neonUtilities and no download.
# Output: data/cascade.rds plus the generated codebook.
# Run through scripts/rebuild_all.R only.
# ===========================================================================
source("scripts/generation_guard.R", local = TRUE)
suppressPackageStartupMessages({ library(dplyr) })
# Canonical content inventory for every local file executed by this builder.
# generation_guard.R is included now because transactional generation sources it
# before any writer runs; the table is the artifact's executable-code lineage.
LOCAL_BUILD_INPUT_PATHS <- c(
  "scripts/build_cascade.R", "scripts/generation_guard.R",
  "scripts/source_snapshot.R", "R/cascade_helpers.R",
  "R/site_metadata.R", "R/source_adapters.R", "R/climate.R",
  "data/climate.rds", "data/climate_aquatic.rds", "data/driver_priors.csv")
cascade_local_input_inventory <- function(paths) {
  if (any(!file.exists(paths)))
    stop(sprintf("local build input(s) missing: %s",
                 paste(paths[!file.exists(paths)], collapse = ", ")),
         call. = FALSE)
  data.frame(relative_path = paths, md5 = unname(tools::md5sum(paths)),
             stringsAsFactors = FALSE)
}
LOCAL_BUILD_INPUTS <- cascade_local_input_inventory(LOCAL_BUILD_INPUT_PATHS)
assert_local_build_inputs_unchanged <- function() {
  current <- cascade_local_input_inventory(LOCAL_BUILD_INPUT_PATHS)
  if (!identical(LOCAL_BUILD_INPUTS, current))
    stop("local executable build inputs changed during generation; discard and rerun scripts/rebuild_all.R",
         call. = FALSE)
  invisible(TRUE)
}
BUILD_SCRIPT_MD5 <- LOCAL_BUILD_INPUTS$md5[
  match("scripts/build_cascade.R", LOCAL_BUILD_INPUTS$relative_path)]
SOURCE_ADAPTERS_MD5 <- LOCAL_BUILD_INPUTS$md5[
  match("R/source_adapters.R", LOCAL_BUILD_INPUTS$relative_path)]

# helpers for the stated-link join and the count across sites (one vote per site, the
# eligibility rules) and the bundle/search schema constants; the builder must not carry a
# second version source.
eval(parse(file = "R/cascade_helpers.R", encoding = "UTF-8", keep.source = FALSE), envir = .GlobalEnv)   # %||%, the stated-link join and the count across sites
eval(parse(file = "R/site_metadata.R", encoding = "UTF-8", keep.source = FALSE), envir = .GlobalEnv)     # neon_sites, site_bio()
eval(parse(file = "R/source_adapters.R", encoding = "UTF-8", keep.source = FALSE), envir = .GlobalEnv)   # reviewed local adapters; never execute sibling code
source("scripts/source_snapshot.R") # archive and verify exact recorded Git objects
# The suite's shared weather and stated-driver method (copied byte for byte from
# the suite climate package; never edited here). Build time only: the app reads
# the precomputed links, cards and pairs from cascade.rds.
eval(parse(file = "R/climate.R", encoding = "UTF-8", keep.source = FALSE), envir = .GlobalEnv)
CLIM <- climate_load("data/climate.rds")
if (is.null(CLIM) || !identical(CLIM$meta$schema, CASCADE_CLIMATE_SCHEMA))
  stop("data/climate.rds is missing or not the suite climate schema", call. = FALSE)
CLIM_PRIORS_FILE <- climate_read_priors("data/driver_priors.csv")
CLIM_PRIORS_MD5 <- unname(tools::md5sum("data/driver_priors.csv"))
if (!identical(CLIM_PRIORS_MD5, CLIM$meta$priors_md5) ||
    !identical(unique(CLIM_PRIORS_FILE$version), CLIM$meta$priors_version) ||
    !identical(unique(CLIM$priors$version), CLIM$meta$priors_version))
  stop("data/driver_priors.csv does not match the table inside data/climate.rds", call. = FALSE)
# The aquatic sites' weather and settings (the same suite release and table). Used
# only for the aquatic context cards; never joined to a terrestrial site.
CLIM_AQ <- climate_load("data/climate_aquatic.rds")
if (is.null(CLIM_AQ) || !identical(CLIM_AQ$meta$schema, CASCADE_CLIMATE_SCHEMA) ||
    !identical(CLIM_AQ$meta$priors_md5, CLIM_PRIORS_MD5) ||
    !identical(CLIM_AQ$meta$priors_version, CLIM$meta$priors_version) ||
    !identical(unique(CLIM_AQ$priors$version), CLIM$meta$priors_version))
  stop("data/climate_aquatic.rds is missing, not the suite climate schema, or not built from data/driver_priors.csv",
       call. = FALSE)
if (length(intersect(CLIM_AQ$settings$site, CLIM$settings$site)))
  stop("an aquatic site code is also a terrestrial site code; the two layers must not share a site", call. = FALSE)
assert_local_build_inputs_unchanged()
# Where the sibling repos live. Locally that's the VGS-R folder; in CI the refresh
# workflow clones each sibling into a workspace and sets CASCADE_ROOT to it. The
# dir names below must match the clone target dirs the workflow uses.
ROOT <- Sys.getenv("CASCADE_ROOT", unset = "")
if (!nzchar(ROOT))
  stop("CASCADE_ROOT is required. Set it to the directory containing all nine sibling repositories before rebuilding.",
       call. = FALSE)

# The retrospective analysis begins in 2013. Its upper bound is resolved only
# after immutable source provenance is known, so the same sibling commits cannot
# emit different artifacts merely because a calendar year rolled over.
MIN_YEAR <- 2013L
# Fail LOUD if the sibling-repo root is wrong: a silent bad ROOT makes every rd() return
# NULL and ships an EMPTY bundle with no error (the CI-killer). Better to stop here.
if (!dir.exists(ROOT))
  stop(sprintf("CASCADE_ROOT does not exist: '%s'. Set the CASCADE_ROOT env var to the folder that holds the sibling app repos.", ROOT), call. = FALSE)
APP  <- list(
  mammal = file.path(ROOT, "App-NEON-Small-Mammal-Tracker"),
  plant  = file.path(ROOT, "NEON-Plant-Diversity"),
  veg    = file.path(ROOT, "NEON-Veg-Structure"),
  bird   = file.path(ROOT, "NEON-Breeding-Birds"),
  phe    = file.path(ROOT, "NEON-Plant-Phenology"),
  mosq   = file.path(ROOT, "NEON-Mosquito-Pulse"),
  beetle = file.path(ROOT, "NEON-Ground-Beetle-Tracker"),
  water  = file.path(ROOT, "NEON-WaterChemistry-Analyte-Viewer-App"),
  inv    = file.path(ROOT, "NEON-My-Little-Inverts"))
EXPECTED_ORIGINS <- c(
  mammal = "github.com/tgilbert14/neon-small-mammal-tracker-app",
  plant = "github.com/tgilbert14/neon-plant-diversity",
  veg = "github.com/tgilbert14/neon-vegetation-structure-explorer",
  bird = "github.com/tgilbert14/neon-breeding-birds",
  phe = "github.com/tgilbert14/neon-plant-phenology-explorer",
  mosq = "github.com/tgilbert14/neon-mosquito-pulse",
  beetle = "github.com/tgilbert14/neon-ground-beetle-tracker",
  water = "github.com/tgilbert14/neon-waterchemistry-analyte-viewer-app",
  inv = "github.com/tgilbert14/neon-my-little-inverts")

# Every product is required.  A missing sibling used to turn into an all-NA rung
# because rd() returned NULL; that is too dangerous for an auto-deployed synthesis.
missing_repos <- names(APP)[!vapply(APP, dir.exists, logical(1))]
if (length(missing_repos))
  stop(sprintf("required sibling repo(s) missing under CASCADE_ROOT: %s",
               paste(sprintf("%s='%s'", missing_repos, unlist(APP[missing_repos])), collapse = ", ")),
       call. = FALSE)

# What each product reads from its sibling: the feed the app publishes
# (data/annual_signals.rds, contract neon-annual-signals-v1), its per-site bundles
# (data/sites) until a product has a feed, or both: vegetation reads its feed (tree
# growth) and its site bundles (the stand context). Small mammals also read the
# weather overlays in data/env for the retired fruiting peak. A feed-only product's
# data/sites files are not inputs: they are neither archived nor listed.
input_kind <- function(product)
  if (product %in% CASCADE_FEED_AND_SITES) "feed+sites" else
    if (product %in% names(CASCADE_FEED_PRODUCTS)) "feed" else "sites"
input_roots <- function(product) {
  kind <- input_kind(product)
  c(if (kind %in% c("feed", "feed+sites")) CASCADE_FEED_FILE,
    if (kind %in% c("sites", "feed+sites")) "data/sites",
    if (identical(product, "mammal")) "data/env")
}
# n_site_files counts the product's primary input files: its site bundles, plus 1
# for a feed. A product missing any input it needs counts 0, which stops the build.
site_file_count <- function(path, product) {
  kind <- input_kind(product)
  feed <- as.integer(file.exists(file.path(path, CASCADE_FEED_FILE)))
  if (identical(kind, "feed")) return(feed)
  d <- file.path(path, "data", "sites")
  n <- if (dir.exists(d)) length(list.files(d, pattern = "\\.rds$", full.names = FALSE)) else 0L
  if (identical(kind, "sites")) return(as.integer(n))
  if (!feed || !n) 0L else as.integer(n + 1L)
}
git_system2 <- function(git, args, ...) {
  # R for Windows may rewrite HOME to Documents, while Git for Windows normally
  # resolves its global config/ignore file from USERPROFILE. Pass the real profile
  # explicitly so a source repository has the same clean/dirty status in the
  # shell, an interactive R session, and the transactional rebuild.
  profile <- if (.Platform$OS.type == "windows") Sys.getenv("USERPROFILE", unset = "") else ""
  old_home <- Sys.getenv("HOME", unset = NA_character_)
  on.exit({
    if (is.na(old_home)) Sys.unsetenv("HOME") else Sys.setenv(HOME = old_home)
  }, add = TRUE)
  if (nzchar(profile)) Sys.setenv(HOME = normalizePath(profile, winslash = "/"))
  system2(git, args, ...)
}
canonical_origin <- function(x) {
  x <- trimws(as.character(x)[1])
  x <- sub("^git@([^:]+):", "\\1/", x)
  x <- sub("^ssh://git@", "", x)
  x <- sub("^https?://", "", x)
  x <- sub("[.]git/?$", "", x)
  tolower(sub("/+$", "", x))
}
repo_origin <- function(path) {
  git <- Sys.which("git")
  if (!nzchar(git)) stop("git is required to record sibling-source origin", call. = FALSE)
  out <- tryCatch(
    suppressWarnings(git_system2(
      git, c("-C", shQuote(normalizePath(path, winslash = "/")),
             "config", "--get", "remote.origin.url"),
      stdout = TRUE, stderr = TRUE)),
    error = function(e) character(0))
  status <- attr(out, "status") %||% 0L
  if (!length(out) || status != 0L || !nzchar(trimws(out[1])))
    stop(sprintf("could not read git origin for required sibling repo '%s'", path),
         call. = FALSE)
  canonical_origin(out[1])
}

repo_sha <- function(path) {
  git <- Sys.which("git")
  if (!nzchar(git)) stop("git is required to record sibling-source provenance", call. = FALSE)
  out <- tryCatch(
    suppressWarnings(git_system2(git, c("-C", shQuote(normalizePath(path, winslash = "/")),
                                        "rev-parse", "HEAD"), stdout = TRUE, stderr = TRUE)),
    error = function(e) character(0))
  status <- attr(out, "status") %||% 0L
  if (!length(out) || status != 0L || !grepl("^[0-9a-fA-F]{40}$", trimws(out[1])))
    stop(sprintf("could not read git commit for required sibling repo '%s'", path), call. = FALSE)
  tolower(trimws(out[1]))
}
repo_commit_epoch <- function(path) {
  git <- Sys.which("git")
  if (!nzchar(git)) stop("git is required to record sibling-source commit time", call. = FALSE)
  out <- tryCatch(
    suppressWarnings(git_system2(git, c("-C", shQuote(normalizePath(path, winslash = "/")),
                                        "show", "-s", "--format=%ct", "HEAD"),
                                 stdout = TRUE, stderr = TRUE)),
    error = function(e) character(0))
  status <- attr(out, "status") %||% 0L
  value <- suppressWarnings(as.numeric(trimws(out[1] %||% NA_character_)))
  if (!length(out) || status != 0L || !is.finite(value) || value < 0)
    stop(sprintf("could not read git commit time for required sibling repo '%s'", path),
         call. = FALSE)
  value
}
repo_clean <- function(path, product) {
  git <- Sys.which("git")
  if (!nzchar(git)) stop("git is required to verify sibling-source cleanliness", call. = FALSE)
  # Only committed bytes below the product's input roots can enter the build. Keep
  # that source scope pristine, while unrelated editor metadata elsewhere in a
  # sibling worktree cannot create a false provenance failure.
  err <- tempfile("cascade-git-status-", tmpdir = Sys.getenv(
    "CASCADE_GENERATION_ROOT", unset = tempdir()))
  on.exit(unlink(err, force = TRUE), add = TRUE)
  out <- tryCatch(
    suppressWarnings(git_system2(git, c("-C", shQuote(normalizePath(path, winslash = "/")),
                                        "status", "--porcelain=v1", "--untracked-files=normal",
                                        "--", input_roots(product)),
                                 stdout = TRUE, stderr = err)),
    error = function(e) structure(character(0), status = 1L))
  status <- attr(out, "status") %||% 0L
  if (status != 0L)
    stop(sprintf("could not inspect git source-data status for required sibling repo '%s'", path), call. = FALSE)
  !any(nzchar(trimws(out)))
}

source_products <- data.frame(
  product = names(APP),
  repo = basename(normalizePath(unlist(APP), winslash = "/")),
  origin = vapply(APP, repo_origin, character(1)),
  commit = vapply(APP, repo_sha, character(1)),
  commit_epoch = vapply(APP, repo_commit_epoch, numeric(1)),
  clean = vapply(names(APP), function(p) repo_clean(APP[[p]], p), logical(1)),
  input_kind = vapply(names(APP), input_kind, character(1)),
  n_site_files = vapply(names(APP), function(p) site_file_count(APP[[p]], p), integer(1)),
  stringsAsFactors = FALSE)
bad_origin <- source_products$origin != unname(EXPECTED_ORIGINS[source_products$product])
if (any(bad_origin))
  stop(sprintf("required sibling repo origin mismatch: %s",
               paste(sprintf("%s=%s", source_products$product[bad_origin],
                             source_products$origin[bad_origin]), collapse = ", ")),
       call. = FALSE)
if (any(!source_products$clean))
  stop(sprintf("required sibling repo(s) have dirty or untracked archived data inputs: %s; commit/stash them before rebuilding so HEAD provenance is reproducible",
               paste(source_products$product[!source_products$clean], collapse = ", ")), call. = FALSE)
if (any(source_products$n_site_files < 1L))
  stop(sprintf("required product(s) have no input files (a feed or data/sites/*.rds bundles): %s",
               paste(source_products$product[source_products$n_site_files < 1L], collapse = ", ")),
       call. = FALSE)

.cutoff_env <- Sys.getenv("CASCADE_LAST_COMPLETE_YEAR", unset = "")
.source_cutoff_epoch <- max(source_products$commit_epoch)
.cutoff_contract <- cascade_resolve_last_complete_year(
  .cutoff_env, .source_cutoff_epoch, min_year = MIN_YEAR)
.source_cutoff_year <- .cutoff_contract$source_year
LAST_COMPLETE_YEAR <- .cutoff_contract$year
LAST_COMPLETE_YEAR_BASIS <- .cutoff_contract$basis

env_dir <- file.path(APP$mammal, "data", "env")
if (!dir.exists(env_dir) || !length(list.files(env_dir, pattern = "\\.rds$")))
  stop("mammal sibling has no data/env/*.rds climate overlays", call. = FALSE)

source_input_inventory <- function(product, path) {
  git <- Sys.which("git")
  kind <- input_kind(product)
  files <- c(
    if (kind %in% c("feed", "feed+sites"))
      file.path(path, CASCADE_FEED_FILE)[file.exists(file.path(path, CASCADE_FEED_FILE))],
    if (kind %in% c("sites", "feed+sites"))
      list.files(file.path(path, "data", "sites"), pattern = "\\.rds$", full.names = TRUE))
  if (identical(product, "mammal"))
    files <- c(files, list.files(file.path(path, "data", "env"), pattern = "\\.rds$", full.names = TRUE))
  files <- sort(unique(normalizePath(files, winslash = "/", mustWork = TRUE)))
  root <- normalizePath(path, winslash = "/", mustWork = TRUE)
  relative <- substring(files, nchar(root) + 2L)
  tracked <- tryCatch(
    suppressWarnings(git_system2(git, c("-C", shQuote(root), "ls-files"),
                                 stdout = TRUE, stderr = TRUE)),
    error = function(e) structure(character(0), status = 1L))
  status <- attr(tracked, "status") %||% 0L
  if (status != 0L)
    stop(sprintf("could not enumerate tracked inputs for '%s'", path), call. = FALSE)
  missing <- setdiff(relative, gsub("\\\\", "/", tracked))
  if (length(missing))
    stop(sprintf("required %s source input(s) are ignored or untracked: %s",
                 product, paste(missing, collapse = ", ")), call. = FALSE)
  data.frame(product = product, relative_path = relative,
             md5 = unname(tools::md5sum(files)),
             bytes = as.numeric(file.info(files)$size),
             stringsAsFactors = FALSE)
}
source_inputs <- do.call(rbind, Map(function(product, path)
  source_input_inventory(product, path), names(APP), APP))
if (!nrow(source_inputs) || anyDuplicated(paste(source_inputs$product, source_inputs$relative_path)))
  stop("source input fingerprint inventory is empty or duplicated", call. = FALSE)

# Freeze the recorded Git objects before any product bytes are deserialized. The
# final TOCTOU check below still audits the live repositories, while every reader
# and the later source-backed contract stage consume this same verified snapshot.
LIVE_APP <- APP
source_snapshot <- cascade_materialize_source_snapshot(
  live_app = LIVE_APP, source_products = source_products,
  source_inputs = source_inputs, git_system2 = git_system2)
APP <- as.list(source_snapshot$app)

assert_sources_unchanged <- function() {
  current_products <- data.frame(
    product = names(LIVE_APP),
    repo = basename(normalizePath(unlist(LIVE_APP), winslash = "/")),
    origin = vapply(LIVE_APP, repo_origin, character(1)),
    commit = vapply(LIVE_APP, repo_sha, character(1)),
    commit_epoch = vapply(LIVE_APP, repo_commit_epoch, numeric(1)),
    clean = vapply(names(LIVE_APP), function(p) repo_clean(LIVE_APP[[p]], p), logical(1)),
    input_kind = vapply(names(LIVE_APP), input_kind, character(1)),
    n_site_files = vapply(names(LIVE_APP), function(p) site_file_count(LIVE_APP[[p]], p), integer(1)),
    stringsAsFactors = FALSE)
  current_inputs <- do.call(rbind, Map(function(product, path)
    source_input_inventory(product, path), names(LIVE_APP), LIVE_APP))
  ordered <- function(x, keys) {
    x <- x[do.call(order, x[keys]), , drop = FALSE]
    rownames(x) <- NULL
    x
  }
  products_before <- ordered(source_products, "product")
  products_after <- ordered(current_products, "product")
  inputs_before <- ordered(source_inputs, c("product", "relative_path"))
  inputs_after <- ordered(current_inputs, c("product", "relative_path"))
  if (!identical(products_before, products_after) || !identical(inputs_before, inputs_after))
    stop("sibling source HEAD, cleanliness, inventory, or bytes changed during the build; discard this generation and rebuild from an immutable snapshot",
         call. = FALSE)
  invisible(TRUE)
}

rd <- function(p) {
  if (!file.exists(p)) return(NULL) # a product may legitimately lack one particular site
  tryCatch(readRDS(p), error = function(e)
    stop(sprintf("failed to read required sibling bundle '%s': %s", p, conditionMessage(e)), call. = FALSE))
}
# The seven feeds are read once, from the immutable snapshot and before any value
# is used; a missing or malformed feed stops the build here. The terrestrial feeds
# join the analysis table; the two aquatic feeds (water chemistry, invertebrates)
# are read at NEON's aquatic sites and only ever reach the aquatic context.
FEEDS <- stats::setNames(lapply(names(CASCADE_FEED_PRODUCTS), function(p)
  cascade_feed_read(file.path(APP[[p]], CASCADE_FEED_FILE), p, label = p)),
  names(CASCADE_FEED_PRODUCTS))
TERRESTRIAL_FEEDS <- FEEDS[setdiff(names(FEEDS), CASCADE_AQUATIC_PRODUCTS)]
AQUATIC_FEEDS <- FEEDS[CASCADE_AQUATIC_PRODUCTS]
sites_in <- function(app) {
  from_feed <- if (app %in% names(FEEDS)) unique(FEEDS[[app]]$site) else character(0)
  if (app %in% names(FEEDS) && !app %in% CASCADE_FEED_AND_SITES) return(sort(from_feed))
  d <- file.path(APP[[app]], "data/sites")
  sort(unique(c(from_feed, if (dir.exists(d)) sub("\\.rds$","",list.files(d, "\\.rds$")))))
}
yr_of <- function(x) suppressWarnings(as.integer(format(as.Date(x), "%Y")))
assert_unique_year <- function(df, label) {
  if (is.null(df) || !nrow(df)) return(invisible(df))
  dup <- dplyr::count(df, .data$year, name = "n")
  dup <- dup[dup$n > 1, , drop = FALSE]
  if (nrow(dup)) {
    stop(sprintf("%s has duplicate year rows; fix upstream aggregation before joining.", label), call. = FALSE)
  }
  invisible(df)
}

# ---- per-product annual extractors (return data.frame site,year,<signals>) ----
ann_env <- function(site) {                       # coarse NEON phenology % from the mammal overlay
  # Weather no longer comes from this overlay (see ann_daymet()). Only the
  # opportunistic fruiting peak is read here; it is retired in a later phase.
  e <- rd(file.path(APP$mammal, "data/env", paste0(site, ".rds"))); if (is.null(e)) return(NULL)
  required <- c("fruiting_pct", "fruiting_pct_n")
  missing <- setdiff(required, names(e))
  if (length(missing) || !any(c("date", "ym") %in% names(e)))
    stop(sprintf("%s phenology overlay lacks required field(s): %s", site,
                 paste(c(missing,
                         if (!any(c("date", "ym") %in% names(e))) "date/ym"),
                       collapse = ", ")), call. = FALSE)
  e$.date <- as.Date(e$date %||% paste0(e$ym, "-01"))
  e$year <- yr_of(e$.date)
  e$month <- suppressWarnings(as.integer(format(e$.date, "%m")))
  e <- e[is.finite(e$year) & is.finite(e$month) &
           e$year >= MIN_YEAR & e$year <= LAST_COMPLETE_YEAR, , drop = FALSE]
  if (!nrow(e)) return(NULL)
  ym <- paste(e$year, e$month, sep = "-")
  if (anyDuplicated(ym))
    stop(sprintf("%s overlay has duplicate year-month rows; aggregate upstream before building", site), call. = FALSE)
  e %>% filter(!is.na(.data$year)) %>% group_by(year) %>% summarise(
    # An opportunistic observed-month peak, not a fixed-season annual fruiting
    # estimate. Months enter only with >=5 observed individuals.
    fruiting_n_eligible_months = sum(is.finite(.data$fruiting_pct) &
      is.finite(.data$fruiting_pct_n) & .data$fruiting_pct_n >= 5),
    fruiting_peak_n_individuals = {
      ok <- is.finite(.data$fruiting_pct) & is.finite(.data$fruiting_pct_n) &
        .data$fruiting_pct_n >= 5
      if (!any(ok)) NA_real_ else {
        peak <- max(.data$fruiting_pct[ok])
        min(.data$fruiting_pct_n[ok & .data$fruiting_pct == peak])
      }
    },
    # Compute support before naming the summary fruiting_pct: dplyr summaries
    # are sequential, so creating fruiting_pct first would mask the monthly
    # source vector used by the support calculation above.
    fruiting_pct = { ok <- is.finite(.data$fruiting_pct) &
                       is.finite(.data$fruiting_pct_n) & .data$fruiting_pct_n >= 5
                     if (any(ok)) max(.data$fruiting_pct[ok]) else NA_real_ },
    .groups = "drop") %>% mutate(site = site, .before = 1)
}
# Weather for every site from Daymet v4 R1 (data/climate.rds, seasonal table):
# every month is present, so no completeness gate or outlier screen is needed.
# NEON's own tower and gauge stay in the product apps' monthly overlays.
# temp_preseason here is the setting's default window; the stated-link block
# replaces it at sites with green-up years by the window ending in the month
# green-up usually falls, the series green-up is tested against.
DAYMET_COLS <- c(precip = "precip_cal", temp = "temp_cal", precip_winter = "precip_winter",
                 precip_monsoon = "precip_monsoon", temp_spring = "temp_spring",
                 temp_preseason = "temp_preseason", precip_cool = "precip_cool",
                 precip_gs = "precip_gs", temp_summer = "temp_summer",
                 precip_wet_trop = "precip_wet_trop", swe_max_mm = "swe_max_mm",
                 melt_doy = "melt_doy")
ann_daymet <- function(site) {
  x <- CLIM$seasonal[CLIM$seasonal$site == site, , drop = FALSE]
  if (!nrow(x)) stop(sprintf("data/climate.rds has no Daymet rows for %s", site), call. = FALSE)
  x <- x[x$year >= MIN_YEAR & x$year <= LAST_COMPLETE_YEAR, , drop = FALSE]
  if (!nrow(x)) return(NULL)
  out <- data.frame(site = site, year = as.integer(x$year), stringsAsFactors = FALSE)
  for (k in names(DAYMET_COLS)) out[[k]] <- as.numeric(x[[DAYMET_COLS[[k]]]])
  assert_unique_year(out, paste0(site, " Daymet weather"))
  out
}
ann_phe <- function(site) {                       # composition-adjusted green-up timing
  b <- rd(file.path(APP$phe, "data/sites", paste0(site, ".rds"))); if (is.null(b)) return(NULL)
  required_obs <- c("individualID", "year", "scientificName", "is_species",
                    "growthForm", "phenophaseName", "status", "dayOfYear")
  if (is.null(b$obs) || !all(required_obs %in% names(b$obs)))
    stop(sprintf("%s phenology bundle lacks required columns: %s", site,
                 paste(setdiff(required_obs, names(b$obs %||% data.frame())), collapse = ", ")),
         call. = FALSE)
  o <- cascade_onset(b$obs, GREENUP); if (is.null(o) || !nrow(o)) return(NULL)
  required_onset <- c("individualID", "scientificName", "year", "onset_doy",
                      "left_censored", "first_yes")
  if (!all(required_onset %in% names(o)))
    stop(sprintf("%s onset() output lacks required columns: %s", site,
                 paste(setdiff(required_onset, names(o)), collapse = ", ")), call. = FALSE)

  # onset() returns one row per individual x phenophase x year. The estimand is
  # the EARLIEST green-up phase for an individual-year. If any tied earliest
  # phase is left-censored (the first visit was already 'yes'), the entire
  # individual-year is censored: substituting a later, bounded phase would turn
  # a known upper bound into a falsely exact and systematically late onset.
  individual_year <- o %>%
    filter(is.finite(.data$year), is.finite(.data$onset_doy),
           .data$year >= MIN_YEAR, .data$year <= LAST_COMPLETE_YEAR) %>%
    cascade_individual_year_onset()
  if (!nrow(individual_year)) return(NULL)

  taxon_map <- b$obs %>%
    group_by(.data$individualID, .data$scientificName) %>%
    summarise(is_species = any(.data$is_species %in% TRUE), .groups = "drop")
  individual_year <- individual_year %>%
    left_join(taxon_map, by = c("individualID", "scientificName"),
              relationship = "many-to-one")

  # The raw support calendar travels even when no index can be emitted. Every
  # earliest individual-year is assigned to exactly one of three audit buckets:
  # left-censored, composition/support-excluded, or a final contributor.
  audit <- individual_year %>%
    group_by(.data$year) %>%
    summarise(greenup_n_onsets = dplyr::n(),
              greenup_n_left_censored = sum(.data$left_censored %in% TRUE),
              .groups = "drop")

  uncensored_species <- individual_year %>%
    filter(!(.data$left_censored %in% TRUE), .data$is_species %in% TRUE,
           !is.na(.data$scientificName), nzchar(.data$scientificName))

  # First remove within-species pseudo-replication, then insist that each
  # species-year rests on >=3 uncensored individuals and that a species recurs
  # in >=3 eligible years. This supplies repeated within-species contrasts and
  # prevents one-year taxa from moving a site series through turnover.
  species_year <- uncensored_species %>%
    group_by(.data$scientificName, .data$year) %>%
    summarise(species_onset = stats::median(.data$onset_doy),
              n_individuals = dplyr::n_distinct(.data$individualID),
              .groups = "drop") %>%
    filter(.data$n_individuals >= 3L)
  recurrent_species <- species_year %>%
    group_by(.data$scientificName) %>%
    summarise(n_eligible_years = dplyr::n_distinct(.data$year), .groups = "drop") %>%
    filter(.data$n_eligible_years >= 3L) %>%
    select("scientificName")
  eligible_species_year <- species_year %>%
    semi_join(recurrent_species, by = "scientificName")

  # Recurrence alone can leave two disjoint species-by-year panels (for example,
  # an early-period species set and a wholly different late-period set). Those
  # components have no within-species bridge and cannot identify one coherent
  # site time series. Keep the connected component with the most species; ties
  # go to the most species-year records, then the lexically earliest species.
  # This dependency-light breadth-first expansion avoids adding igraph to builds.
  largest_incidence_component <- function(x) {
    if (is.null(x) || !nrow(x)) return(x)
    remaining <- sort(unique(as.character(x$scientificName)), method = "radix")
    components <- list()
    while (length(remaining)) {
      members <- remaining[1]
      repeat {
        years <- unique(x$year[x$scientificName %in% members])
        expanded <- sort(unique(as.character(
          x$scientificName[x$year %in% years])), method = "radix")
        if (identical(expanded, members)) break
        members <- expanded
      }
      rows <- x[x$scientificName %in% members, , drop = FALSE]
      components[[length(components) + 1L]] <- list(
        rows = rows,
        n_species = length(members),
        n_records = nrow(rows),
        first_species = members[1])
      remaining <- setdiff(remaining, members)
    }
    rank <- data.frame(
      component = seq_along(components),
      n_species = vapply(components, `[[`, integer(1), "n_species"),
      n_records = vapply(components, `[[`, integer(1), "n_records"),
      first_species = vapply(components, `[[`, character(1), "first_species"),
      stringsAsFactors = FALSE)
    winner <- rank$component[order(-rank$n_species, -rank$n_records,
                                   rank$first_species, method = "radix")][1]
    components[[winner]]$rows
  }
  eligible_species_year <- largest_incidence_component(eligible_species_year)
  if (nrow(eligible_species_year) &&
      nrow(largest_incidence_component(eligible_species_year)) !=
        nrow(eligible_species_year))
    stop(sprintf("%s selected phenology species-year panel is disconnected", site),
         call. = FALSE)
  contributors <- uncensored_species %>%
    semi_join(eligible_species_year,
              by = c("scientificName", "year"))
  if (nrow(contributors) &&
      any(!is.finite(contributors$onset_interval_days) |
            contributors$onset_interval_days < 0))
    stop(sprintf("%s final phenology contributors have invalid onset intervals", site),
         call. = FALSE)

  # An empty contributor table is a real, audited state, not a zero-width
  # sample. Avoid asking summary functions to reduce numeric(0): max() would
  # warn and return -Inf, whereas the published contract is NA for all three
  # widths whenever no final contributor survives.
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

  # Center every species on its own across-year median, then give each species
  # one equal vote in the annual median anomaly. The fixed site reference puts
  # the anomaly back on a familiar DOY-like scale for display; it is an anchor,
  # not an observed pooled onset. Changing counts of inherently early/late
  # species therefore cannot by itself move the index.
  indexed <- tibble::tibble(year = integer(), .greenup_anomaly = numeric())
  additive_indexed <- tibble::tibble(year = integer(), .greenup_additive = numeric())
  greenup_reference_doy <- NA_real_
  if (nrow(eligible_species_year)) {
    centered <- eligible_species_year %>%
      group_by(.data$scientificName) %>%
      mutate(species_reference = stats::median(.data$species_onset)) %>%
      ungroup()
    greenup_reference_doy <- centered %>%
      distinct(.data$scientificName, .data$species_reference) %>%
      summarise(reference = stats::median(.data$species_reference)) %>%
      pull("reference")
    indexed <- centered %>%
      group_by(.data$year) %>%
      summarise(.greenup_anomaly = stats::median(
                  .data$species_onset - .data$species_reference),
                .groups = "drop")

    # Estimator-choice sensitivity on the exact same connected species-year
    # cells: an unweighted additive species + year model, standardized by
    # evaluating every retained species in every retained year and taking the
    # equal-species annual median. Values for unobserved species-years are
    # model extrapolations, so this remains a documented alternate rather than
    # silently replacing the transparent median-centered primary index.
    retained_species <- sort(unique(as.character(
      eligible_species_year$scientificName)), method = "radix")
    retained_years <- sort(unique(eligible_species_year$year))
    if (length(retained_species) >= 2L) {
      additive_data <- eligible_species_year
      additive_data$scientificName <- factor(
        as.character(additive_data$scientificName), levels = retained_species)
      additive_fit <- stats::lm(
        species_onset ~ scientificName + factor(year), data = additive_data)
      expected_rank <- length(retained_species) + length(retained_years) - 1L
      if (additive_fit$rank != expected_rank)
        stop(sprintf("%s connected phenology panel produced a rank-deficient additive model",
                     site), call. = FALSE)
      prediction_grid <- expand.grid(
        scientificName = retained_species, year = retained_years,
        KEEP.OUT.ATTRS = FALSE, stringsAsFactors = FALSE)
      prediction_grid$.prediction <- as.numeric(stats::predict(
        additive_fit, newdata = prediction_grid))
      if (any(!is.finite(prediction_grid$.prediction)))
        stop(sprintf("%s additive phenology standardization produced non-finite predictions",
                     site), call. = FALSE)
      additive_indexed <- prediction_grid %>%
        group_by(.data$year) %>%
        summarise(.greenup_additive = stats::median(.data$.prediction),
                  .groups = "drop")
    }
  }

  out <- audit %>%
    left_join(support, by = "year", relationship = "one-to-one") %>%
    left_join(indexed, by = "year", relationship = "one-to-one") %>%
    left_join(additive_indexed, by = "year", relationship = "one-to-one") %>%
    mutate(
      greenup_n_individuals = dplyr::coalesce(.data$greenup_n_individuals, 0L),
      greenup_n_species = dplyr::coalesce(.data$greenup_n_species, 0L),
      greenup_n_taxon_excluded = .data$greenup_n_onsets -
        .data$greenup_n_left_censored - .data$greenup_n_individuals,
      greenup_reference_doy = greenup_reference_doy,
      greenup_doy = ifelse(
        .data$greenup_n_individuals >= 6L & .data$greenup_n_species >= 2L &
          is.finite(.data$.greenup_anomaly) & is.finite(.data$greenup_reference_doy),
        .data$greenup_reference_doy + .data$.greenup_anomaly, NA_real_),
      greenup_doy_additive = ifelse(
        .data$greenup_n_individuals >= 6L & .data$greenup_n_species >= 2L &
          is.finite(.data$.greenup_additive),
        .data$.greenup_additive, NA_real_),
      site = site, .before = 1) %>%
    select(all_of(c("site", "year", "greenup_doy", "greenup_doy_additive",
                    "greenup_n_onsets", "greenup_n_left_censored",
                    "greenup_n_taxon_excluded", "greenup_n_individuals",
                    "greenup_n_species", "greenup_reference_doy",
                    "greenup_onset_interval_median_days",
                    "greenup_onset_interval_p90_days",
                    "greenup_onset_interval_max_days")))

  if (any(out$greenup_n_taxon_excluded < 0L) ||
      any(out$greenup_n_onsets != out$greenup_n_left_censored +
            out$greenup_n_taxon_excluded + out$greenup_n_individuals))
    stop(sprintf("%s phenology audit buckets do not reconcile", site), call. = FALSE)
  if (!identical(is.finite(out$greenup_doy),
                 is.finite(out$greenup_doy_additive)))
    stop(sprintf("%s primary/additive phenology index year keys differ", site),
         call. = FALSE)
  has_contributors <- out$greenup_n_individuals > 0L
  width_keys <- c("greenup_onset_interval_median_days",
                  "greenup_onset_interval_p90_days",
                  "greenup_onset_interval_max_days")
  if (!all(vapply(out[width_keys], function(x)
        identical(is.finite(x), has_contributors), logical(1))) ||
      any(has_contributors & !(
        out$greenup_onset_interval_median_days <= out$greenup_onset_interval_p90_days &
        out$greenup_onset_interval_p90_days <= out$greenup_onset_interval_max_days)))
    stop(sprintf("%s phenology onset-interval audit fields are inconsistent", site),
         call. = FALSE)
  out
}
ann_beetle <- function(site) {                    # consumer: pitfall ACTIVITY-DENSITY (per 100 trap-nights) + richness
  # Ground beetles (Carabidae), NEON DP1.10022.001 (Hoekman et al. 2017, Ecosphere e01744).
  # The sibling bundle is already carabid-only (assemble_beetles filters sampleType=="carabid"
  # and applies the expert ID), so no bycatch guard is needed. Flat tibble: siteID, plotID,
  # collectDate (Date), taxonID, scientificName, taxonRank, individualCount, trapnights.
  # HONESTY (carried on the label "more active beetles"): pitfall catch is ACTIVITY-density,
  # NOT density — it confounds true abundance with locomotor activity (Thiele 1977; Greenslade
  # 1964; Lovei & Sunderland 1996). A within-site relative index, never a cross-site head-count;
  # a 0 is "trapped, none active", NA is "not trapped". EFFORT: trapnights repeats across every
  # species row of the same plot x bout, so it MUST be deduped to one value per (plot, bout)
  # before summing, or a raw sum multiplies effort by the species count and craters the index.
  d <- rd(file.path(APP$beetle, "data/sites", paste0(site, ".rds")))
  if (is.null(d)) return(NULL)
  cascade_data_frame(d, sprintf("%s beetle bundle", site))
  cascade_require_columns(d, CASCADE_BEETLE_REQUIRED,
                          sprintf("%s beetle bundle", site))
  if (!nrow(d)) return(NULL)
  d$year <- yr_of(d$collectDate)
  d$individualCount <- suppressWarnings(as.numeric(d$individualCount))
  d$trapnights      <- suppressWarnings(as.numeric(d$trapnights))
  if (any(!is.finite(d$trapnights) | d$trapnights <= 0))
    stop(sprintf("%s beetle bundle has %d catch rows without positive finite trap effort",
                 site, sum(!is.finite(d$trapnights) | d$trapnights <= 0)), call. = FALSE)
  d <- d[is.finite(d$year) & is.finite(d$individualCount) & d$individualCount > 0 &
           !is.na(d$scientificName) & nzchar(d$scientificName), , drop = FALSE]
  if (!nrow(d)) return(NULL)
  d$is_sp <- !is.na(d$taxonRank) & d$taxonRank %in% c("species", "subspecies", "speciesGroup")
  eff_events <- d %>%
    distinct(.data$year, .data$plotID, .data$collectDate, .data$trapnights)
  conflicts <- eff_events %>%
    count(.data$year, .data$plotID, .data$collectDate, name = "n") %>%
    filter(.data$n > 1L)
  if (nrow(conflicts))
    stop(sprintf("%s beetle bundle has conflicting trap-night effort for %d plot-date events",
                 site, nrow(conflicts)), call. = FALSE)
  eff <- eff_events %>% group_by(.data$year) %>%
    summarise(tn = sum(.data$trapnights, na.rm = TRUE), .groups = "drop")
  catch <- d %>% group_by(.data$year) %>% summarise(
    total = sum(.data$individualCount, na.rm = TRUE),
    beetle_richness = dplyr::n_distinct(.data$scientificName[.data$is_sp]),
    .groups = "drop")
  assert_unique_year(eff, paste0(site, " beetle effort")); assert_unique_year(catch, paste0(site, " beetle catch"));
  out <- left_join(catch, eff, by = "year", relationship = "one-to-one")
  out %>% mutate(   # per 100 trap-nights, same scaling as mammal_cpue (both per-100-TN trap indices)
    beetle_activity = ifelse(!is.na(.data$tn) & .data$tn > 0, 100 * .data$total / .data$tn, NA_real_),
    site = site,
    # Source site bundles contain catch rows, not a complete zero-catch effort
    # table. This denominator is therefore explicitly named as catch-event effort.
    beetle_catch_event_trap_nights = .data$tn,
    beetle_total_catch = .data$total) %>%
    select(site, year, beetle_activity, beetle_richness,
           beetle_catch_event_trap_nights, beetle_total_catch)
}
# Event audit columns persisted for both vegetation bundle shapes (rulings R6, M1).
# The legacy shape has no plot events, so its counts are NA and its contract is
# named explicitly; the v2 shape fills every column from the event selection.
veg_legacy_audit <- function() data.frame(
  veg_source_contract = CASCADE_VEG_LEGACY_CONTRACT,
  veg_event_basis = "none: the legacy source has one row per plot and no plot events",
  veg_admitted_states = NA_character_, veg_plot_events = NA_integer_,
  veg_admitted_events = NA_integer_, veg_absence_events = NA_integer_,
  veg_excluded_events = NA_character_, veg_selected_absence_plots = NA_integer_,
  veg_selected_vintage_plots = NA_integer_, veg_later_held_plots = NA_integer_,
  veg_no_admissible_event_plots = NA_integer_, veg_event_year_min = NA_real_,
  veg_event_year_median = NA_real_, veg_event_year_max = NA_real_,
  veg_later_nonlogistical_hold_plots = NA_integer_, stringsAsFactors = FALSE)
veg_event_audit <- function(a, text) data.frame(
  veg_source_contract = text$contract,
  veg_event_basis = text$rule,
  veg_admitted_states = text$admitted,
  veg_plot_events = as.integer(a$plot_events),
  veg_admitted_events = as.integer(a$admitted_events),
  veg_absence_events = as.integer(a$absence_events),
  veg_excluded_events = as.character(a$excluded_events),
  veg_selected_absence_plots = as.integer(a$selected_absence_plots),
  veg_selected_vintage_plots = as.integer(a$selected_vintage_plots),
  veg_later_held_plots = as.integer(a$later_held_plots),
  veg_no_admissible_event_plots = as.integer(a$no_admissible_event_plots),
  veg_event_year_min = as.numeric(a$event_year_min),
  veg_event_year_median = as.numeric(a$event_year_median),
  veg_event_year_max = as.numeric(a$event_year_max),
  veg_later_nonlogistical_hold_plots = as.integer(a$later_nonlogistical_hold_plots),
  stringsAsFactors = FALSE)
VEG_AUDIT_NUMERIC_COLS <- c(
  "veg_plot_events", "veg_admitted_events", "veg_absence_events",
  "veg_selected_absence_plots", "veg_selected_vintage_plots",
  "veg_later_held_plots", "veg_no_admissible_event_plots",
  "veg_event_year_min", "veg_event_year_median", "veg_event_year_max",
  "veg_later_nonlogistical_hold_plots")
VEG_AUDIT_CHARACTER_COLS <- c(
  "veg_source_contract", "veg_event_basis", "veg_admitted_states",
  "veg_excluded_events")
# Plot-event (contract v2 or v3) path: one selected event per plot and channel,
# each stem over its own event's channel area (rulings R1 to R4, R6, V3-1 to V3-6).
ann_veg_events <- function(site, b, shape = "v2") {
  text <- cascade_veg_event_text(shape)
  trees <- cascade_bundle_table(b, "trees", "vegetation", site)
  plots <- cascade_bundle_table(b, "plots", "vegetation", site)
  cascade_require_columns(trees, CASCADE_VEG_V2_TREES_REQUIRED,
                          sprintf("%s vegetation tree table", site))
  cascade_require_columns(plots, if (identical(shape, "v3")) CASCADE_VEG_V3_PLOTS_REQUIRED else
                            CASCADE_VEG_V2_PLOTS_REQUIRED,
                          sprintf("%s vegetation plot table", site))
  if (!nrow(trees)) return(NULL)
  r <- cascade_veg_event_site(trees, plots, site, shape)
  if (!isTRUE(r$supported)) {
    # Ruling R3: a record-bearing plot whose every event lacks its opportunity
    # source leaves the site unsupported, exactly as the legacy unmatched rule.
    return(cbind(data.frame(
      site = site, veg_ba_ha = NA_real_, veg_ba_se = NA_real_,
      veg_type = NA_character_, veg_n_plots = 0L,
      veg_record_plots = as.integer(r$record_plots),
      veg_matched_record_plots = as.integer(r$matched_record_plots),
      veg_area_eligible_plots = 0L,
      veg_unmatched_record_plots = as.integer(r$unmatched_record_plots),
      veg_unmatched_record_rows = as.integer(r$unmatched_record_rows),
      veg_class_tree_ba_ha = NA_real_, veg_class_shrub_ba_ha = NA_real_,
      veg_class_tree_plots = NA_integer_, veg_class_shrub_plots = NA_integer_,
      veg_stand_basis = text$stand,
      veg_class_basis = text$class,
      veg_design_status = "unsupported-unmatched-plots",
      veg_design_basis = text$design,
      stringsAsFactors = FALSE), veg_event_audit(r$audit, text)))
  }
  ss <- r$stand
  if (is.null(ss)) return(NULL)
  cbind(data.frame(
    site = site, veg_ba_ha = ss$ba_ha, veg_ba_se = ss$ba_se,
    veg_type = r$type, veg_n_plots = ss$n_plots,
    veg_record_plots = as.integer(r$record_plots),
    veg_matched_record_plots = as.integer(r$matched_record_plots),
    veg_area_eligible_plots = as.integer(r$audit$area_eligible_plots),
    veg_unmatched_record_plots = as.integer(r$unmatched_record_plots),
    veg_unmatched_record_rows = as.integer(r$unmatched_record_rows),
    veg_class_tree_ba_ha = r$structure$tree_ba_ha,
    veg_class_shrub_ba_ha = r$structure$shrub_ba_ha,
    veg_class_tree_plots = r$structure$tree_n_plots,
    veg_class_shrub_plots = r$structure$shrub_n_plots,
    veg_stand_basis = text$stand,
    veg_class_basis = text$class,
    veg_design_status = "supported",
    veg_design_basis = text$design,
    stringsAsFactors = FALSE), veg_event_audit(r$audit, text))
}
ann_veg <- function(site, b, shape) {             # producer standing stock -- a slow ~5-year state,
  # NOT an annual link (its remeasurement cadence would manufacture pseudo-resolution). Live basal
  # area m2/ha from the Veg-Structure sibling: directly measured, allometry-free, and computable at
  # arid systems via basal stem diameter. It is useful structural context, not a substitute for
  # productivity: a stock, not a flux, so it enters as per-site context, not a ladder line.
  if (is.null(b)) return(NULL)
  if (identical(shape, "v2") || identical(shape, "v3")) return(ann_veg_events(site, b, shape))
  if (!identical(shape, "legacy"))
    stop(sprintf("%s vegetation bundle has unresolved shape '%s'", site, format(shape)),
         call. = FALSE)
  trees <- cascade_bundle_table(b, "trees", "vegetation", site)
  plots <- cascade_bundle_table(b, "plots", "vegetation", site)
  cascade_require_columns(trees, CASCADE_VEG_TREES_REQUIRED,
                          sprintf("%s vegetation tree table", site))
  cascade_require_columns(plots, CASCADE_VEG_PLOTS_REQUIRED,
                          sprintf("%s vegetation plot table", site))
  if (!nrow(trees)) return(NULL)
  snap <- cascade_tree_snapshot(trees)
  if (is.null(snap) || !nrow(snap)) return(NULL)
  support <- cascade_vegetation_design_support(snap, plots)
  if (!support$supported) {
    # A source can contain tagged plants but no matching sampled-area design
    # rows. That is an unavailable per-hectare estimand, not zero vegetation and
    # not permission to borrow area from other plots. Keep the site-level NA and
    # the complete support audit so the reason remains machine-readable.
    return(cbind(data.frame(
      site = site, veg_ba_ha = NA_real_, veg_ba_se = NA_real_,
      veg_type = NA_character_, veg_n_plots = 0L,
      veg_record_plots = support$n_record_plots,
      veg_matched_record_plots = support$n_matched_record_plots,
      veg_area_eligible_plots = 0L,
      veg_unmatched_record_plots = support$n_unmatched_record_plots,
      veg_unmatched_record_rows = support$n_unmatched_record_rows,
      veg_class_tree_ba_ha = NA_real_, veg_class_shrub_ba_ha = NA_real_,
      veg_class_tree_plots = NA_integer_, veg_class_shrub_plots = NA_integer_,
      veg_stand_basis = CASCADE_VEG_STAND_BASIS,
      veg_class_basis = CASCADE_VEG_CLASSIFICATION_BASIS,
      veg_design_status = "unsupported-unmatched-plots",
      veg_design_basis = support$basis,
      stringsAsFactors = FALSE), veg_legacy_audit()))
  }
  snap <- support$snapshot
  plots <- support$plots
  structure <- cascade_structure_evidence(snap, plots)
  spec <- cascade_size_spec(structure$type)
  ss <- cascade_stand_site(snap, plots, spec)
  if (is.null(ss)) return(NULL)
  if (!identical(as.integer(ss$n_record_plots), support$n_record_plots))
    stop(sprintf("%s vegetation support audit disagrees with stand records", site),
         call. = FALSE)
  cbind(data.frame(
    site = site, veg_ba_ha = ss$ba_ha, veg_ba_se = ss$ba_se,
    veg_type = spec$type, veg_n_plots = ss$n_plots,
    veg_record_plots = ss$n_record_plots,
    veg_matched_record_plots = support$n_matched_record_plots,
    veg_area_eligible_plots = ss$n_area_eligible_plots,
    veg_unmatched_record_plots = support$n_unmatched_record_plots,
    veg_unmatched_record_rows = support$n_unmatched_record_rows,
    veg_class_tree_ba_ha = structure$tree_ba_ha,
    veg_class_shrub_ba_ha = structure$shrub_ba_ha,
    veg_class_tree_plots = structure$tree_n_plots,
    veg_class_shrub_plots = structure$shrub_n_plots,
    veg_stand_basis = ss$basis, veg_class_basis = structure$basis,
    veg_design_status = "supported", veg_design_basis = support$basis,
    stringsAsFactors = FALSE), veg_legacy_audit())
}
# ---- Driver site scope: the reviewed 46-site universe, fixed by decision ----
# Siblings may add sites upstream (Mosquito added PUUM, Hawaii, in 2026-08). A new
# site changes the atlas universe, the published site count, climate-setting groups and
# pooled-vote eligibility, so it is a coverage decision, not a lookup repair.
# Owner disposition 2026-09-24: HOLD at 46. Sites outside this list are excluded
# and reported, never silently absorbed. Expanding it needs a coverage review and
# a matching R/site_metadata.R row; appending a code here alone is not enough.
DRIVER_SITE_SCOPE <- c(
  "HARV", "BART", "BLAN", "SCBI", "SERC", "DSNY", "JERC", "OSBS",
  "GUAN", "LAJA", "STEI", "TREE", "UNDE", "KONA", "KONZ", "UKFS",
  "GRSM", "MLBS", "ORNL", "DELA", "LENO", "TALL", "DCFS", "NOGP",
  "WOOD", "CPER", "RMNP", "STER", "CLBJ", "OAES", "YELL", "MOAB",
  "NIWO", "JORN", "SRER", "ONAQ", "ABBY", "WREF", "SJER", "SOAP",
  "TEAK", "BARR", "TOOL", "BONA", "DEJU", "HEAL")
if (anyDuplicated(DRIVER_SITE_SCOPE) || !all(DRIVER_SITE_SCOPE %in% neon_sites$site))
  stop("DRIVER_SITE_SCOPE must be unique and every code must have a neon_sites row", call. = FALSE)
# ---- assemble over the union of the seven terrestrial product site sets ----
# The aquatic products' sites are a different set of codes and never enter here.
upstream_sites <- sort(unique(unlist(lapply(setdiff(names(APP), CASCADE_AQUATIC_PRODUCTS), sites_in),
                                     use.names = FALSE)))
out_of_scope <- setdiff(upstream_sites, DRIVER_SITE_SCOPE)
if (length(out_of_scope))
  message(sprintf("site scope: excluding %d upstream site(s) outside the reviewed Driver scope: %s",
                  length(out_of_scope), paste(out_of_scope, collapse = ", ")))
all_sites <- intersect(upstream_sites, DRIVER_SITE_SCOPE)
cat("assembling", length(all_sites), "sites...\n")
# The feeds' analysis table and long table, for the sites in scope. A thin site-year
# is NA in the analysis table and kept, value filled, in annual_long.
FEED_TABLES <- cascade_feed_assemble(TERRESTRIAL_FEEDS, all_sites, MIN_YEAR, LAST_COMPLETE_YEAR)
# The aquatic feeds, at the aquatic sites the climate layer holds, every year the
# feed holds. Each card passes the layer the same years its app passes, so it
# prints the app's own numbers: a year with no weather yet (water year 2026) forms
# no pair, but the shuffles that give p run over the series as passed, so clipping
# it here would move p in the third decimal.
AQUATIC_SITES <- sort(as.character(CLIM_AQ$settings$site), method = "radix")
AQUATIC_TABLES <- cascade_feed_assemble(AQUATIC_FEEDS, AQUATIC_SITES, 1990L, 2100L)
ann_feeds <- function(site) {
  w <- FEED_TABLES$wide[FEED_TABLES$wide$site == site, , drop = FALSE]
  if (!nrow(w)) NULL else w
}
join_all <- function(site) {
  parts <- Filter(Negate(is.null), list(ann_daymet(site), ann_env(site), ann_phe(site), ann_feeds(site), ann_beetle(site)))
  if (!length(parts)) return(NULL)
  invisible(lapply(seq_along(parts), function(i) assert_unique_year(parts[[i]], paste0(site, " part ", i))));
  Reduce(function(a,b) full_join(a,b,by=c("site","year"), relationship = "one-to-one"), parts)
}
annual <- bind_rows(lapply(all_sites, join_all))
annual <- annual[!is.na(annual$year) & annual$year >= MIN_YEAR &
                   annual$year <= LAST_COMPLETE_YEAR, , drop=FALSE]
annual <- annual %>% arrange(.data$site, .data$year)

# ensure every signal column exists even if no site had it
SIGCOLS <- c(names(DAYMET_COLS),"fruiting_pct","greenup_doy","plant_richness","plant_intro_pct","mammal_cpue","bird_index","bird_richness","mosq_activity","mosq_richness","mosq_culex","beetle_activity","beetle_richness","veg_dbh_increment")
FEED_WIDE_KEYS <- CASCADE_FEED_REGISTRY$key[CASCADE_FEED_REGISTRY$wide]
FEED_EFFORT_COLS <- paste0(FEED_WIDE_KEYS, "_effort")
stopifnot(all(FEED_WIDE_KEYS %in% SIGCOLS))
for (col in SIGCOLS) if (!col %in% names(annual)) annual[[col]] <- NA_real_
SUPPORT_COLS <- c(
  "fruiting_n_eligible_months", "fruiting_peak_n_individuals",
  "greenup_n_onsets", "greenup_n_left_censored", "greenup_n_taxon_excluded",
  "greenup_n_individuals", "greenup_n_species", "greenup_reference_doy",
  "greenup_doy_additive",
  "greenup_onset_interval_median_days", "greenup_onset_interval_p90_days",
  "greenup_onset_interval_max_days",
  FEED_EFFORT_COLS,
  "beetle_catch_event_trap_nights", "beetle_total_catch")
for (col in SUPPORT_COLS) if (!col %in% names(annual)) annual[[col]] <- NA_real_

# ---- signal metadata: trophic layer + display + direction-of-"more" ----
# `ladder` = may be drawn on the timeline. The weather strip of the timeline shows
# only the windows stated for the site's climate setting (see the app's ladder);
# the calendar-year totals and the modelled snow values stay off it.
signals <- tibble::tribble(
  ~key,            ~label,                         ~layer,       ~unit,        ~higher_is,     ~ladder,
  "precip",        "Rain and snow, January to December", "climate", "mm",   "wetter",        FALSE,
  "temp",          "Temperature, January to December",   "climate", "°C", "warmer",        FALSE,
  "precip_winter", "October to March rain",        "climate",    "mm",         "wetter",        TRUE,
  "precip_monsoon","July to September rain",       "climate",    "mm",         "wetter",        TRUE,
  "temp_spring",   "March to May temperature",     "climate",    "°C",    "warmer",        FALSE,
  "temp_preseason","Pre-season temperature",       "climate",    "°C",    "warmer",        TRUE,
  "precip_cool",   "October to May rain",          "climate",    "mm",         "wetter",        TRUE,
  "precip_gs",     "April to September rain",      "climate",    "mm",         "wetter",        TRUE,
  "temp_summer",   "June to August temperature",   "climate",    "°C",    "warmer",        TRUE,
  "precip_wet_trop","August to November rain",     "climate",    "mm",         "wetter",        TRUE,
  "swe_max_mm",    "Peak snow water (modelled)",   "climate",    "mm",         "deeper snow",   FALSE,
  "melt_doy",      "Snow-free date (modelled)",    "climate",    "day of year","later",         FALSE,
  "greenup_doy",   "Green-up onset index",         "phenology",  "DOY-anchored index","later", TRUE,
  "fruiting_pct",  "Opportunistic observed-month fruiting peak",                "producer",   "% plants",   "more fruit",    TRUE,
  "plant_richness","Plant richness",               "producer",   "species",    "more diverse",  TRUE,
  "plant_intro_pct","Introduced plant cover",      "producer",   "% cover",    "more invaded",  TRUE,
  "mammal_cpue",   "Small-mammal catch rate",      "consumer",   "per 100 TN", "more rodents",  TRUE,
  "bird_index",    "Bird detection index",         "consumer",   "birds/point","more birds",    TRUE,
  "bird_richness", "Bird richness",                "consumer",   "species",    "more species",  TRUE,
  "mosq_activity", "Mosquito activity",            "consumer",   "per trap-nt","more mosquitoes",TRUE,
  "mosq_richness", "Mosquito richness",            "consumer",   "species",    "more species",  FALSE,
  "mosq_culex",    "Culex share (WNV group)",      "consumer",   "% of catch", "more Culex",    FALSE,
  "beetle_activity","Ground-beetle activity",       "consumer",   "per 100 TN", "more active beetles", TRUE,
  "beetle_richness","Ground-beetle richness",       "consumer",   "species",    "more species",  FALSE,
  "veg_dbh_increment","Tree diameter growth",       "producer",   "cm per year","faster growth", TRUE)
# Where each number comes from. Weather is Daymet; the five terrestrial feed products carry the
# label, short unit and wording the registry holds beside the unit string their feed
# states and the effort unit; green-up, fruiting and beetles are still computed in the
# Atlas from the product bundles until those apps publish a feed.
signals$source <- ifelse(signals$layer == "climate", "Daymet", "computed in the Atlas")
signals$feed_unit <- NA_character_
signals$effort_unit <- NA_character_
for (i in which(CASCADE_FEED_REGISTRY$wide)) {
  reg <- CASCADE_FEED_REGISTRY[i, ]
  row <- match(reg$key, signals$key)
  if (is.na(row)) stop(sprintf("feed key %s has no row in the signal table", reg$key), call. = FALSE)
  x <- FEEDS[[reg$product]]
  x <- x[x$signal == reg$feed_signal, , drop = FALSE]
  units <- sort(unique(x$unit), method = "radix")
  signals$label[row] <- reg$label
  signals$layer[row] <- reg$layer
  signals$unit[row] <- reg$unit
  signals$higher_is[row] <- reg$higher_is
  signals$ladder[row] <- reg$ladder
  signals$source[row] <- "feed"
  # One string, or, where the unit names a number fixed per site, a template.
  signals$feed_unit[row] <- if (length(units) == 1L) units else
    sub("[0-9]+", "N", units[1])
  signals$effort_unit[row] <- unique(x$effort_unit)
}
stopifnot(!anyNA(signals$source),
          all(signals$source[signals$key %in% FEED_WIDE_KEYS] == "feed"))

# ---- No driver list lives here. The drivers stated for each site come from the
# suite table (data/driver_priors.csv, inside data/climate.rds) through the site's
# climate setting; see the stated-link block below. The Atlas's old twelve-row
# prior family and its circular-shift null were removed in December 2026.

# ---- per-site climate setting and NEON domain ----
ALL_SITES <- sort(unique(annual$site))
if (anyDuplicated(neon_sites$site))
  stop("neon_sites has duplicate site codes; domain mapping is not one-to-one", call. = FALSE)
domain_row <- match(ALL_SITES, neon_sites$site)
if (anyNA(domain_row) || anyNA(neon_sites$domain[domain_row]) ||
    any(!nzchar(as.character(neon_sites$domain[domain_row]))))
  stop(sprintf("missing strict NEON-domain mapping for: %s",
               paste(ALL_SITES[is.na(domain_row) |
                 is.na(neon_sites$domain[domain_row]) |
                 !nzchar(as.character(neon_sites$domain[domain_row]))], collapse = ", ")),
       call. = FALSE)
set_row <- match(ALL_SITES, CLIM$settings$site)
if (anyNA(set_row))
  stop(sprintf("data/climate.rds has no climate setting for: %s",
               paste(ALL_SITES[is.na(set_row)], collapse = ", ")), call. = FALSE)
site_meta <- data.frame(
  site            = ALL_SITES,
  domain          = as.character(neon_sites$domain[domain_row]),
  setting         = as.character(CLIM$settings$setting[set_row]),
  setting_label   = as.character(CLIM$settings$setting_label[set_row]),
  setting_fact    = as.character(CLIM$settings$fact[set_row]),
  setting_rule    = as.character(CLIM$settings$rule[set_row]),
  preseason_label = as.character(CLIM$settings$preseason_label[set_row]),
  stringsAsFactors = FALSE)
# producer standing stock (live basal area m2/ha) — per-site context, not an annual signal
# One bundle set resolves to one shape (legacy one-row-per-plot, contract v2 or v3);
# an unknown shape or a mixed set stops before any value is computed.
veg_bundles <- setNames(lapply(ALL_SITES, function(site)
  rd(file.path(APP$veg, "data/sites", paste0(site, ".rds")))), ALL_SITES)
VEG_SHAPE <- cascade_veg_resolve_shape(setNames(lapply(ALL_SITES, function(site)
  if (is.null(veg_bundles[[site]])) NULL else
    cascade_veg_bundle_shape(veg_bundles[[site]], site)), ALL_SITES))
cat("\nvegetation bundle shape:", VEG_SHAPE, "\n")
veg <- do.call(rbind, lapply(ALL_SITES, function(site)
  ann_veg(site, veg_bundles[[site]], VEG_SHAPE)))
rm(veg_bundles)
if (!is.null(veg) && nrow(veg)) site_meta <- dplyr::left_join(site_meta, veg, by = "site")
for (col in c("veg_ba_ha", "veg_ba_se", "veg_n_plots", "veg_record_plots",
              "veg_matched_record_plots", "veg_area_eligible_plots",
              "veg_unmatched_record_plots", "veg_unmatched_record_rows",
              "veg_class_tree_ba_ha", "veg_class_shrub_ba_ha",
              "veg_class_tree_plots", "veg_class_shrub_plots",
              VEG_AUDIT_NUMERIC_COLS))
  if (!col %in% names(site_meta)) site_meta[[col]] <- NA_real_
for (col in c("veg_type", "veg_stand_basis", "veg_class_basis",
              "veg_design_status", "veg_design_basis", VEG_AUDIT_CHARACTER_COLS))
  if (!col %in% names(site_meta)) site_meta[[col]] <- NA_character_
cat("\nveg standing stock computed for", sum(is.finite(site_meta$veg_ba_ha)), "of", nrow(site_meta), "sites\n")

# ---- Stated links: every site, every response in the suite table ----
# climate_driver_test() (R/climate.R) on the yearly series the Atlas holds today.
# Green-up uses the pre-season window ending in the month green-up usually falls
# at the site (climate_with_onset(), median of the site's green-up index). The
# plant responses pass the survey month the Plant Diversity feed states for the
# site, as that app does, so the layer reads each rain season by when it ends
# against the survey. The thin years each feed marks are drawn, never tested.
cat("\ntesting the stated drivers at every site...\n")
PLANT_SURVEY_MONTH <- attr(FEEDS$plant, "survey_month")
built <- lapply(ALL_SITES, function(s) {
  a <- annual[annual$site == s, , drop = FALSE]
  sm <- if (s %in% names(PLANT_SURVEY_MONTH)) PLANT_SURVEY_MONTH[[s]] else NA_integer_
  cascade_site_stated_links(CLIM, s, a, domain = site_meta$domain[site_meta$site == s],
                            nperm = 2000L,
                            survey_months = list(plant_richness_m2 = sm, plant_intro_pct = sm),
                            long_site = FEED_TABLES$long[FEED_TABLES$long$site == s, , drop = FALSE])
})
names(built) <- ALL_SITES
suite_links <- do.call(rbind, lapply(built, `[[`, "links"))
rownames(suite_links) <- NULL
cards <- do.call(rbind, lapply(built, `[[`, "cards"))
rownames(cards) <- NULL
link_pairs <- do.call(rbind, lapply(built, `[[`, "pairs"))
rownames(link_pairs) <- NULL
link_thin_pairs <- do.call(rbind, lapply(built, `[[`, "thin_pairs"))
if (is.null(link_thin_pairs))
  link_thin_pairs <- stats::setNames(data.frame(matrix(nrow = 0L, ncol = length(CASCADE_THIN_PAIR_COLS))),
                                     CASCADE_THIN_PAIR_COLS)
rownames(link_thin_pairs) <- NULL
# The pre-season window green-up was tested against, kept in the annual table so
# the chart and the export show the same numbers as the test.
for (s in ALL_SITES) {
  pre <- built[[s]]$preseason
  if (is.null(pre)) next
  rows <- which(annual$site == s)
  annual$temp_preseason[rows] <- pre$series$temp_preseason[match(annual$year[rows], pre$series$year)]
  site_meta$preseason_label[site_meta$site == s] <- pre$label
}
rm(built)
.settings_here <- CLIM$settings[CLIM$settings$site %in% ALL_SITES, , drop = FALSE]
.setting_labels <- stats::setNames(as.character(.settings_here$setting_label), as.character(.settings_here$setting))
pooled <- cascade_pooled_stated(suite_links, setting_labels = .setting_labels[!duplicated(names(.setting_labels))])
response_summary <- cascade_response_summary(suite_links, annual)
stopifnot("suite_links is missing sites that appear in annual" =
  setequal(unique(suite_links$site), unique(annual$site)))
# Every site and response has exactly one lead row or one "none" row, and the
# link key (site, response, role, driver, lag) is unique.
.lead_or_none <- table(paste(suite_links$site, suite_links$response)[suite_links$role %in% c("lead", "none")])
if (length(.lead_or_none) != length(ALL_SITES) * nrow(CASCADE_RESPONSES) || any(.lead_or_none != 1L))
  stop("suite_links must hold exactly one lead or none row for every site and response", call. = FALSE)
if (anyDuplicated(suite_links[, c("site", "response", "role", "driver", "lag")]))
  stop("suite_links has a duplicated site, response, role, driver and lag key", call. = FALSE)
# A response the table marks not testable carries no r, p, tier of evidence or vote,
# and no year-pairs are stored for it.
.untested <- suite_links$response %in% CASCADE_RESPONSES$response[
  CASCADE_RESPONSES$response %in% CLIM$priors$response[CLIM$priors$testable %in% "no"]]
if (any(.untested & (suite_links$tier %in% c("supported", "suggestive", "no_clear_link", "opposite", "too_few") |
                     is.finite(suite_links$r) | is.finite(suite_links$p) | !is.na(suite_links$vote))) ||
    any(link_pairs$response %in% unique(suite_links$response[.untested])))
  stop("a response the suite table marks not testable was given a result", call. = FALSE)
rm(.lead_or_none, .settings_here, .setting_labels, .untested)

# ---- The aquatic context: the aquatic sites' own cards, never paired ----
# Each card is the layer call its app makes on its own feed (water chemistry by
# water year; invertebrates with each site's survey month), at the aquatic sites.
# No aquatic number is joined to a terrestrial site or counted across sites.
cat("\nreading the aquatic context at", length(AQUATIC_SITES), "aquatic sites...\n")
aquatic <- cascade_aquatic_context(CLIM_AQ, AQUATIC_TABLES$long,
                                   survey_month = attr(FEEDS$inv, "survey_month"), nperm = 2000L)
aquatic_cards <- aquatic$cards
rownames(aquatic_cards) <- NULL
aquatic_links <- aquatic$links
if (is.null(aquatic_links))
  aquatic_links <- stats::setNames(data.frame(matrix(nrow = 0L, ncol = length(CASCADE_AQUATIC_LINK_COLS))),
                                   CASCADE_AQUATIC_LINK_COLS)
rownames(aquatic_links) <- NULL
if (nrow(aquatic_cards) != length(AQUATIC_SITES) * nrow(CASCADE_AQUATIC_RESPONSES) ||
    anyDuplicated(aquatic_cards[c("site", "response")]) ||
    !all(aquatic_cards$site %in% AQUATIC_SITES) ||
    length(intersect(aquatic_cards$site, ALL_SITES)))
  stop("the aquatic context must hold one card per aquatic site and response, at aquatic sites only", call. = FALSE)
if (any(!is.na(aquatic_links$r) & (is.na(aquatic_links$n) | aquatic_links$n < 6L)))
  stop("an aquatic link carries r under six year-pairs", call. = FALSE)
aquatic_long <- AQUATIC_TABLES$long
rm(aquatic)
# The survey month each feed states for a site, as passed to the layer: plants at
# the terrestrial sites, aquatic invertebrates at the aquatic sites (NA where the
# feed states none). Kept so the page and the tests read the month the cards used.
.survey_month_table <- function(product, sm, sites) {
  sm <- sm[names(sm) %in% sites]
  data.frame(product = rep(product, length(sm)), site = names(sm),
             survey_month = as.integer(unname(sm)), stringsAsFactors = FALSE)
}
survey_months <- rbind(.survey_month_table("plant", PLANT_SURVEY_MONTH, ALL_SITES),
                       .survey_month_table("inv", attr(FEEDS$inv, "survey_month"), AQUATIC_SITES))
survey_months <- survey_months[order(survey_months$product, survey_months$site, method = "radix"), , drop = FALSE]
rownames(survey_months) <- NULL
if (anyDuplicated(survey_months[c("product", "site")]) ||
    any(!is.na(survey_months$survey_month) & !survey_months$survey_month %in% 1:12))
  stop("a feed's survey months repeat a site or hold a value that is not a month", call. = FALSE)

# Close the provenance time-of-check/time-of-use window before emitting outputs.
assert_sources_unchanged()
assert_local_build_inputs_unchanged()
# ---- machine-readable codebook (emitted ONCE here for every annual signal and
# support/audit column, so numerators, denominators, and coverage gates are not
# undocumented implementation details).
# Columns: key,label,layer,unit,higher_is,na_meaning,n_gate. na_meaning documents WHY
# a cell is NA (the QC gate that produced it); n_gate is the per-signal coverage gate.
# The wording each feed product's cells share: what the number is, and that a thin
# site-year is NA in the analysis table (its value stays in annual_long).
feed_na <- function(product, what)
  paste(what, "NA when the", product_name(product), "feed marks the site-year thin or has no row for it.",
        attr(FEEDS[[product]], "thin_rule"))
product_name <- function(product) switch(product, mammal = "Small Mammal", plant = "Plant Diversity",
                                          bird = "Breeding Birds", mosq = "Mosquito Pulse",
                                          veg = "Vegetation Structure", water = "Water Chemistry",
                                          inv = "My Little Inverts")
na_meaning <- c(
  precip          = "Daymet v4 R1 total for January to December at the site's 1 km grid cell. Context only; never a stated driver. NA only after the last Daymet year.",
  temp            = "Daymet v4 R1 mean daily temperature for January to December. Context only; never a stated driver. NA only after the last Daymet year.",
  precip_winter   = "Daymet total for October to March, credited to the year the window ends. NA only outside the Daymet years.",
  precip_monsoon  = "Daymet total for July to September. NA only after the last Daymet year.",
  temp_spring     = "Daymet mean for March to May. Kept as another timing only: it falls after green-up at most sites.",
  temp_preseason  = "Daymet mean for the month green-up usually falls in at this site and the two months before (from the median of the site's green-up index); at sites without green-up years, the window from the climate setting. NA only outside the Daymet years.",
  precip_cool     = "Daymet total for October to May, credited to the year the window ends.",
  precip_gs       = "Daymet total for April to September.",
  temp_summer     = "Daymet mean for June to August.",
  precip_wet_trop = "Daymet total for August to November.",
  swe_max_mm      = "Largest modelled snow water equivalent of the winter (Daymet). Zero where no snow is modelled.",
  melt_doy        = "First day of year with no modelled snow left (Daymet). NA where snow does not lie.",
  greenup_doy     = paste("DOY-anchored composition-adjusted onset index; NA unless >=2 recurrent species contribute, each with >=3 left-censor-screened individuals (therefore >=6 contributors). Exclusion of left-censored records is not interval-censored modeling and can select contributors by visit timing/cadence. It is not an observed pooled-median onset date. NEON phenology sampling changed during the record (DP1.10055.001 change log): 2020-11-19, COVID-19 reduced sampling from 2020-03-23 to 2021-12-31; 2024-08-09, gradient sites reduced to one observation a week; 2026-01-28, phenology observations now at core sites only. Fewer visits widen onset intervals and can leave a year NA.", GREENUP_INDEX_NOTE),
  fruiting_pct    = "Opportunistic maximum among observed months with >=5 individuals, not a fixed-season annual estimate. NA when no month qualifies; opportunity varies and is exposed in fruiting_n_eligible_months.",
  plant_richness  = feed_na("plant", "Mean species per 1 m\u00b2 quadrat in the site's fixed survey bout."),
  plant_intro_pct = feed_na("plant", "Mean over plots of the introduced share of relative cover (only nativeStatusCode 'I' counts as introduced)."),
  mammal_cpue     = feed_na("mammal", "Month-adjusted catch index: captures per 100 trap-nights minus the site's mean for each trapped calendar month, averaged over the year. Zero is a usual year for the months sampled."),
  bird_index      = feed_na("bird", "Eligible non-flyover birds per valid six-minute count, counts with no detection included."),
  bird_richness   = feed_na("bird", "Species expected in the site's fixed number of valid counts (incidence rarefaction); the number is fixed per site, so compare years within a site only."),
  mosq_activity   = feed_na("mosq", "Mosquitoes per 24 trap-hours over field-season night intervals with a resolved catch."),
  mosq_richness   = feed_na("mosq", "Species per the site's fixed number of trap intervals (incidence rarefaction); compare years within a site only."),
  mosq_culex      = feed_na("mosq", "Culex share of the year's whole-trap catch; NA in a year with no catch."),
  beetle_activity = "NA when no catch-bearing pitfall event effort is available that year; source bundles omit zero-catch events, so the denominator is incomplete. Activity-density (per 100 recorded trap-nights), not abundance.",
  beetle_richness = "Species-level carabids only (taxonRank species/subspecies/speciesGroup); genus/family IDs excluded. NA when no identified carabid catch that year.",
  veg_dbh_increment = feed_na("veg", "Yearly trunk diameter growth of live trees of 10 cm or more measured twice about a year apart, as the Vegetation Structure app publishes it. Context only: the suite table marks it not testable in this release, so it carries no r and no vote."))
n_gate <- c(
  precip = "Daymet: every month present", temp = "Daymet: every month present",
  precip_winter = "Daymet: every month present", precip_monsoon = "Daymet: every month present",
  temp_spring = "Daymet: every month present", temp_preseason = "Daymet: every month present",
  precip_cool = "Daymet: every month present", precip_gs = "Daymet: every month present",
  temp_summer = "Daymet: every month present", precip_wet_trop = "Daymet: every month present",
  swe_max_mm = "Daymet: every day present", melt_doy = "Daymet: every day present",
  greenup_doy = ">=2 recurrent species/yr and >=3 individuals/species-year (therefore >=6 contributors); species eligible in >=3 years",
  fruiting_pct = "context only; >=5 individuals in each eligible observed month; no fixed annual coverage gate",
  plant_richness = "feed: a thin site-year is left out", plant_intro_pct = "feed: a thin site-year is left out",
  mammal_cpue = "feed: a thin site-year is left out", bird_index = "feed: a thin site-year is left out",
  bird_richness = "feed: a thin site-year is left out", mosq_activity = "feed: a thin site-year is left out",
  mosq_richness = "feed: a thin site-year is left out", mosq_culex = "feed: a thin site-year is left out",
  beetle_activity = "effort>0", beetle_richness = "1+ species/yr",
  veg_dbh_increment = "feed: a thin site-year is left out; not tested in this release")
signal_codebook <- data.frame(
  key       = signals$key,
  label     = signals$label,
  layer     = signals$layer,
  unit      = signals$unit,
  higher_is = signals$higher_is,
  na_meaning = unname(na_meaning[signals$key]),
  n_gate     = unname(n_gate[signals$key]),
  stringsAsFactors = FALSE)
support_codebook <- tibble::tribble(
  ~key, ~label, ~layer, ~unit, ~higher_is, ~na_meaning, ~n_gate,
  "fruiting_n_eligible_months", "Eligible observed fruiting months", "producer", "months", "more opportunity", "Zero when monthly rows exist but none has finite fruiting status supported by >=5 individuals; counts observed opportunities, not fixed seasonal coverage.", "0-12 audit; fruiting remains context-only",
  "fruiting_peak_n_individuals", "Individuals behind observed-month fruiting peak", "producer", "individuals", "more support", "NA when no fruiting month qualifies; otherwise the minimum observed-individual count among months tied at the annual observed maximum.", ">=5 by construction; audit only",
  "greenup_n_onsets", "Candidate green-up individual-years", "phenology", "individuals", "more source support", "NA when no finite earliest green-up record exists that year. Includes left-censored first-visit-already-yes records before exclusions.", "audit total; must equal censored + taxon-excluded + contributors",
  "greenup_n_left_censored", "Left-censored green-up records", "phenology", "individuals", "more censoring", "NA when no candidate green-up record exists that year; otherwise counts earliest individual-year records whose first visit was already yes and therefore supplies only an upper bound. Exclusion is a screen, not interval-censored modeling, and may select contributors by visit timing/cadence.", "excluded from greenup_doy; audit censor burden",
  "greenup_n_taxon_excluded", "Composition/support-excluded green-up records", "phenology", "individuals", "more exclusions", "NA when no candidate record exists; otherwise counts uncensored individual-years excluded because taxon identity is unresolved, species-year n<3, species recurs in <3 eligible years, or the species belongs to a disconnected incidence component not selected for the site index.", "excluded from greenup_doy",
  "greenup_n_individuals", "Individuals supporting green-up index", "phenology", "individuals", "more support", "NA when no candidate record exists; zero when candidates exist but none survives censoring/composition gates; otherwise final non-left-censored contributors in the selected connected recurrent-species panel.", ">=2 species x >=3 individuals makes the emitted minimum 6",
  "greenup_n_species", "Species supporting green-up index", "phenology", "species", "more support", "NA when no candidate record exists; zero when none is eligible; otherwise recurrent resolved species contributing to the selected connected panel that year.", ">=2 required for greenup_doy",
  "greenup_reference_doy", "Green-up site reference anchor", "phenology", "day-of-year", "later anchor", "NA when the site has no eligible connected recurrent-species panel; otherwise the fixed equal-species median baseline repeated across site-years. It anchors anomalies for display and is not an observed annual onset.", "audit anchor; no annual gate",
  "greenup_doy_additive", "Green-up additive-model sensitivity", "phenology", "DOY-anchored index", "later", paste("NA on exactly the same site-years as greenup_doy. Alternate unweighted species + year OLS standardization on the same eligible connected cells, evaluated over every retained species x year and summarized by the fixed-species median. Values for missing species-years are additive-model extrapolations; neither this nor the median-centered primary estimator is uniquely true.", GREENUP_INDEX_NOTE), "same >=2-species/current-support gate as greenup_doy; sensitivity only, not a ladder signal",
  "greenup_onset_interval_median_days", "Median contributor onset interval width", "phenology", "days", "wider timing uncertainty", "NA when no final uncensored contributor survives the resolved/recurrent-species and connected-panel screens that year. Otherwise the median last-no to first-yes interval width across final contributors; tied earliest phases use the widest tied interval.", "audit only; values >14 days trigger a QC review flag; finite exactly when greenup_n_individuals > 0",
  "greenup_onset_interval_p90_days", "90th-percentile contributor onset interval width", "phenology", "days", "wider timing uncertainty", "NA when no final contributor survives. Otherwise the type-7 90th percentile of last-no to first-yes interval widths across final contributors; it is a cadence audit, not an annual-index confidence interval.", "audit only; finite exactly when greenup_n_individuals > 0",
  "greenup_onset_interval_max_days", "Maximum contributor onset interval width", "phenology", "days", "wider timing uncertainty", "NA when no final contributor survives. Otherwise the widest last-no to first-yes interval among final contributors; values >30 days trigger a QC review flag.", "audit only; finite exactly when greenup_n_individuals > 0",
  "beetle_catch_event_trap_nights", "Ground-beetle catch-event effort", "consumer", "trap-nights", "more recorded effort", "NA when no catch-bearing event with effort exists; source bundles omit zero-catch events.", ">0 required for beetle_activity; incomplete denominator",
  "beetle_total_catch", "Ground-beetle catch", "consumer", "individuals", "more catch", "NA when the catch-only beetle bundle has no positive catch that year.", "numerator of beetle_activity")
# One effort column per feed signal in the analysis table: the feed's own effort,
# in the feed's own unit, NA where the signal is NA.
effort_codebook <- do.call(rbind, lapply(FEED_WIDE_KEYS, function(k) {
  i <- match(k, signals$key)
  data.frame(key = paste0(k, "_effort"), label = paste(signals$label[i], "effort"),
             layer = signals$layer[i], unit = signals$effort_unit[i], higher_is = "more effort",
             na_meaning = paste("The feed's effort behind", k, "for the year. NA where", k, "is NA: a thin site-year (its effort stays in annual_long) or no row in the feed."),
             n_gate = "audit denominator from the feed; no inference gate", stringsAsFactors = FALSE)
}))
support_codebook <- dplyr::bind_rows(support_codebook, tibble::as_tibble(effort_codebook))
codebook <- dplyr::bind_rows(signal_codebook, support_codebook)
dir.create("data", showWarnings = FALSE)
codebook <- cascade_normalize_artifact_text(codebook)
cascade_assert_artifact_text(codebook, "codebook CSV source")
cascade_with_utf8_ctype(function()
  utils::write.csv(codebook, "data/neon-cascade-codebook.csv", row.names = FALSE,
                   fileEncoding = "UTF-8"))
cat("\ncodebook written: data/neon-cascade-codebook.csv (", nrow(codebook), "signals/support fields )\n")

coverage_signals <- c(mammal = "mammal_cpue", plant = "plant_richness",
                      bird = "bird_index", phe = "greenup_doy",
                      mosq = "mosq_activity", beetle = "beetle_activity",
                      veg = "veg_dbh_increment")
product_coverage <- do.call(rbind, lapply(names(coverage_signals), function(product) {
  key <- coverage_signals[[product]]
  data.frame(product = product, signal = key,
             n_nonmissing = sum(is.finite(annual[[key]])),
             n_sites = length(unique(annual$site[is.finite(annual[[key]])])),
             stringsAsFactors = FALSE)
}))
climate_signals <- names(DAYMET_COLS)
product_coverage <- rbind(product_coverage, do.call(rbind, lapply(climate_signals, function(key) {
  data.frame(product = "climate", signal = key,
             n_nonmissing = sum(is.finite(annual[[key]])),
             n_sites = length(unique(annual$site[is.finite(annual[[key]])])),
             stringsAsFactors = FALSE)
})))
product_coverage <- rbind(product_coverage, data.frame(
  product = "veg", signal = "veg_ba_ha",
  n_nonmissing = sum(is.finite(site_meta$veg_ba_ha)),
  n_sites = sum(is.finite(site_meta$veg_ba_ha)), stringsAsFactors = FALSE))
# The aquatic signals at the aquatic sites: years that are not thin and have a value.
product_coverage <- rbind(product_coverage, do.call(rbind, lapply(CASCADE_AQUATIC_RESPONSES$response, function(key) {
  r <- aquatic_long[aquatic_long$key == key & !aquatic_long$thin & is.finite(aquatic_long$value), , drop = FALSE]
  data.frame(product = CASCADE_AQUATIC_RESPONSES$product[CASCADE_AQUATIC_RESPONSES$response == key],
             signal = key, n_nonmissing = nrow(r), n_sites = length(unique(r$site)),
             stringsAsFactors = FALSE)
})))

# Per-product release basis (audit F16): what each sibling bundle records about
# its NEON release, DOI and schema, and the contributed collection window. Read
# from the immutable snapshot (APP) over the in-scope sites only. The
# provenance columns above stay first and unchanged for the source lock.
# Vegetation keeps the release basis of its site bundles (the stand context); its
# feed's release and data_through are in meta$feeds beside every other feed's. A
# feed's release is split into its tag (release) and the date its provisional data
# begin (provisional_from); meta$feeds keeps the feed's own string.
release_by_product <- do.call(rbind, lapply(names(APP), function(product)
  cbind(data.frame(product = product, stringsAsFactors = FALSE),
        if (product %in% names(FEEDS) && !product %in% CASCADE_FEED_AND_SITES)
          cascade_feed_release(FEEDS[[product]], product) else
          cascade_product_release(
            lapply(file.path(APP[[product]], "data", "sites", paste0(ALL_SITES, ".rds")), rd),
            MIN_YEAR, LAST_COMPLETE_YEAR))))
source_products_meta <- cbind(
  source_products,
  release_by_product[match(source_products$product, release_by_product$product),
                     c("release", "doi", "schema", "data_through", "provisional_from")])

# What each feed states, and what the Atlas reads from it: one row per product and one
# row per registered signal, so the bundle shows where every yearly number came from.
# An aquatic feed's scope is the aquatic sites, every year it holds.
feed_scope <- function(p) if (p %in% CASCADE_AQUATIC_PRODUCTS)
  list(sites = AQUATIC_SITES, min_year = 1990L, last_year = 2100L) else
  list(sites = ALL_SITES, min_year = MIN_YEAR, last_year = LAST_COMPLETE_YEAR)
feed_products <- do.call(rbind, lapply(names(FEEDS), function(p) {
  x <- FEEDS[[p]]
  data.frame(product = p, dpid = attr(x, "product"), contract = attr(x, "contract"),
             release = attr(x, "release"), data_through = attr(x, "data_through"),
             thin_rule = attr(x, "thin_rule"), n_rows = nrow(x),
             n_sites = length(unique(x$site)),
             n_sites_in_scope = length(intersect(unique(x$site), feed_scope(p)$sites)),
             site_set = if (p %in% CASCADE_AQUATIC_PRODUCTS) "aquatic" else "terrestrial",
             stringsAsFactors = FALSE)
}))
feed_signals <- do.call(rbind, lapply(seq_len(nrow(CASCADE_FEED_REGISTRY)), function(i) {
  reg <- CASCADE_FEED_REGISTRY[i, ]
  x <- FEEDS[[reg$product]]
  sc <- feed_scope(reg$product)
  rows <- x[x$signal == reg$feed_signal & x$site %in% sc$sites &
              x$year >= sc$min_year & x$year <= sc$last_year, , drop = FALSE]
  data.frame(product = reg$product, feed_signal = reg$feed_signal, key = reg$key,
             response = reg$response, wide = reg$wide,
             description = unname(attr(x, "signals")[[reg$feed_signal]]),
             effort_unit = if (nrow(rows)) rows$effort_unit[1] else NA_character_,
             n_site_years = nrow(rows), n_thin = sum(rows$thin),
             stringsAsFactors = FALSE)
}))
annual_long <- FEED_TABLES$long
annual_long <- annual_long[annual_long$site %in% ALL_SITES, , drop = FALSE]
stopifnot("annual_long and the analysis table disagree on a thin or finite year" =
  identical(
    sum(is.finite(unlist(annual[FEED_WIDE_KEYS]))),
    sum(annual_long$key %in% FEED_WIDE_KEYS & !annual_long$thin & is.finite(annual_long$value))))

build_toolchain <- data.frame(
  component = c("R", "dplyr", "tibble"),
  version = c(as.character(getRversion()),
              as.character(utils::packageVersion("dplyr")),
              as.character(utils::packageVersion("tibble"))),
  stringsAsFactors = FALSE)

# The caveat on a feed number is the feed's own thin rule and the app that published it.
feed_caveat <- function(product) {
  rel <- cascade_feed_release(FEEDS[[product]], product)
  sprintf("Read from the %s app's committed feed (%s, release %s%s, data through %s), not computed in the Atlas. %s",
          product_name(product), CASCADE_FEED_FILE, rel$release,
          if (is.na(rel$provisional_from)) "" else
            sprintf(", with provisional data from %s", rel$provisional_from),
          attr(FEEDS[[product]], "data_through"), attr(FEEDS[[product]], "thin_rule"))
}
meta <- list(
  schema_version = CASCADE_BUNDLE_SCHEMA_VERSION,
  built = "Daymet weather windows; yearly numbers from the product apps' feeds and bundles; drivers stated in the suite table, tested with climate_driver_test(); count across sites",
  n_sites = length(ALL_SITES),
  built_when = format(as.POSIXct(max(source_products$commit_epoch),
                                 origin = "1970-01-01", tz = "UTC"),
                      "%Y-%m-%d %H:%M:%S UTC", tz = "UTC"),
  min_year = MIN_YEAR,
  last_complete_year = LAST_COMPLETE_YEAR,
  last_complete_year_basis = LAST_COMPLETE_YEAR_BASIS,
  last_complete_year_source_epoch = .source_cutoff_epoch,
  build_script_md5 = BUILD_SCRIPT_MD5,
  source_adapters_md5 = SOURCE_ADAPTERS_MD5,
  tier_rule = TIER_RULE_VERSION,
  priors_version = CLIM$meta$priors_version,
  priors_md5 = CLIM_PRIORS_MD5,
  priors_status = PRIOR_TABLE_STATUS,
  climate_schema = CLIM$meta$schema,
  climate_doi = CLIM$meta$doi,
  climate_years = as.integer(CLIM$meta$years),
  climate_md5 = unname(tools::md5sum("data/climate.rds")),
  climate_aquatic_md5 = unname(tools::md5sum("data/climate_aquatic.rds")),
  n_aquatic_sites = length(AQUATIC_SITES),
  greenup_index_version = GREENUP_INDEX_VERSION,
  greenup_index_note = GREENUP_INDEX_NOTE,
  trend_sensitivity_version = TREND_SENSITIVITY_VERSION,
  trend_sensitivity_note = TREND_SENSITIVITY_NOTE,
  spatial_sensitivity_version = SPATIAL_SENSITIVITY_VERSION,
  spatial_sensitivity_note = SPATIAL_SENSITIVITY_NOTE,
  source_snapshot_method = source_snapshot$method,
  source_products = source_products_meta,
  source_inputs = source_inputs,
  feeds = feed_products,
  feed_signals = feed_signals,
  feed_contract = CASCADE_FEED_CONTRACT,
  survey_months = survey_months,
  local_build_inputs = LOCAL_BUILD_INPUTS,
  build_toolchain = build_toolchain,
  product_coverage = product_coverage,
  data_caveats = c(
    weather = sprintf(paste(
      "Weather is %s (%s), a modelled grid, for %d to %d. The yearly windows are held",
      "to two decimals in the suite climate bundle. NEON's own tower and gauge stay in",
      "the product apps' monthly overlays. Snow values are modelled."),
      CLIM$meta$source, CLIM$meta$doi, as.integer(CLIM$meta$years[1]), as.integer(CLIM$meta$years[2])),
    spatial_sensitivity = SPATIAL_SENSITIVITY_NOTE,
    fruiting_pct = "Opportunistic maximum across observed months with >=5 individuals, not a fixed-season annual estimate. fruiting_n_eligible_months and fruiting_peak_n_individuals expose unequal opportunity/support; context-only and excluded from pooled inference.",
    veg_ba_ha = if (VEG_SHAPE %in% c("v2", "v3")) cascade_veg_event_text(VEG_SHAPE)$stand else
      CASCADE_VEG_STAND_BASIS,
    veg_type = if (VEG_SHAPE %in% c("v2", "v3")) cascade_veg_event_text(VEG_SHAPE)$class else
      CASCADE_VEG_CLASSIFICATION_BASIS,
    veg_design_support = if (VEG_SHAPE %in% c("v2", "v3")) cascade_veg_event_text(VEG_SHAPE)$design else
      CASCADE_VEG_DESIGN_BASIS,
    veg_later_nonlogistical_hold_plots = CASCADE_VEG_NONLOGISTICAL_HOLD_BASIS,
    mammal_cpue = feed_caveat("mammal"),
    plant_richness = feed_caveat("plant"),
    bird_index = feed_caveat("bird"),
    mosq_activity = feed_caveat("mosq"),
    veg_dbh_increment = paste(feed_caveat("veg"), "Shown as context: the suite table marks tree growth not testable in this release, so it carries no r, no tier of evidence and no vote."),
    swc_spc = paste(feed_caveat("water"), "A water year runs October to September and is named by the year it ends in."),
    swc_doc = paste(feed_caveat("water"), "A water year runs October to September and is named by the year it ends in."),
    inv_density = feed_caveat("inv"),
    inv_ept_share = feed_caveat("inv"),
    aquatic_sites = paste("Water chemistry and aquatic invertebrates are measured at NEON's aquatic sites, whose codes differ from the terrestrial sites.",
                          "They are shown as context at their own sites, read with the same suite test their apps use, and are never paired with a terrestrial site or counted across sites."),
    beetle_activity = "Beetle site bundles contain catch rows only. Trap-night denominator covers unique catch-bearing plot-dates and omits zero-catch events.",
    greenup_doy = paste("Composition-adjusted DOY-anchored onset index: earliest individual-year green-up records that are left-censored are excluded; this screen is not interval-censored modeling and can select contributors by visit timing/cadence. Resolved species need >=3 individuals in >=3 years; the largest connected species-year panel is within-species centered and equal-species weighted; annual output needs >=2 species and therefore >=6 contributors. Annual median/p90/max last-no to first-yes widths expose contributor timing uncertainty. It is not an observed pooled-median onset date.", GREENUP_INDEX_NOTE),
    greenup_doy_additive = paste("Estimator-choice sensitivity using unweighted OLS species_onset ~ scientificName + factor(year) on the same connected eligible species-year cells, standardized over the full retained species x year grid. It shares the primary index's left-censor screen and its visit-timing/cadence selection caveat. Missing species-years are additive extrapolations. Neither the additive nor median-centered standardization is uniquely true; their differences expose sensitivity to the unbalanced observation panel.", GREENUP_INDEX_NOTE),
    release_basis = paste0(
      "Each source_products row records the NEON release its source states. A product read from ",
      "its app's feed takes the release tag the feed states (release), the date the feed says its ",
      "data run to (data_through) and, when the feed says its data run past that release, the date ",
      "its provisional data begin (provisional_from); its schema is the feed contract and it carries ",
      "no DOI. A product read from site bundles (plant phenology, ground beetles and the vegetation ",
      "stand context) records the release its sibling bundles state (release, ",
      "unrecorded when an in-scope bundle states none), the DOI and schema they state (NA when none), ",
      "the latest collection month it contributes (data_through) and the first contributed month after ",
      CASCADE_RELEASE_LATEST, " observational coverage ends in ", CASCADE_RELEASE_OS_THROUGH,
      " (provisional_from). Months after that cannot be in ", CASCADE_RELEASE_LATEST,
      ", so they are provisional and may change in the next release. A period prints as YYYY when the ",
      "bundle carries only a year. Daymet weather is not covered by these rows.")))
assert_local_build_inputs_unchanged()
cascade_bundle <- cascade_normalize_artifact_text(list(
  annual = annual, annual_long = annual_long, signals = signals, priors = CLIM$priors,
  settings = CLIM$settings[CLIM$settings$site %in% ALL_SITES, , drop = FALSE],
  codebook = codebook, suite_links = suite_links, pooled = pooled,
  response_summary = response_summary, cards = cards, link_pairs = link_pairs,
  link_thin_pairs = link_thin_pairs, aquatic_cards = aquatic_cards,
  aquatic_links = aquatic_links, aquatic_long = aquatic_long,
  site_meta = site_meta, meta = meta))
cascade_assert_artifact_text(cascade_bundle, "data/cascade.rds")
saveRDS(cascade_bundle, "data/cascade.rds")

# ---- coverage report ----
cat("\nannual rows:", nrow(annual), "| sites:", length(unique(annual$site)), "\n")
covg <- annual %>% group_by(site) %>% summarise(
  yrs = dplyr::n(), greenup = sum(!is.na(greenup_doy)), plant = sum(!is.na(plant_richness)),
  mammal = sum(!is.na(mammal_cpue)), bird = sum(!is.na(bird_index)), precip_n = sum(!is.na(precip)),
  layers = (any(!is.na(precip)|!is.na(temp))) + (any(!is.na(greenup_doy))) +
           (any(!is.na(plant_richness)|!is.na(fruiting_pct))) + (any(!is.na(mammal_cpue)|!is.na(bird_index))),
  .groups="drop") %>% arrange(desc(layers), desc(greenup+plant))
cat("\nTop atlas sites (by measurement layers present):\n")
print(as.data.frame(head(covg[covg$layers>=3,], 12)))

cat("\n==== Stated links counted across sites ====\n")
print(pooled[, c("display", "response", "kind", "expected", "lag", "sites_stated",
                 "sites_voting", "went", "p_sign", "p_holm", "went_detrended",
                 "voting_detrended", "domains_went", "domains", "holds")], row.names = FALSE)
cat("\nSRER seasonal climate audit columns:\n")
print(as.data.frame(annual[annual$site == "SRER", c("year","precip","precip_winter","precip_monsoon","temp","greenup_doy","plant_richness","mammal_cpue")]), row.names = FALSE)

# Derived artifacts and the deploy manifest are deliberately not built here.
# Run scripts/rebuild_all.R so cascade, search, meta, tests, and manifest advance
# together or are rolled back together on failure.
cat("\nCascade bundle written. Next: Rscript scripts/rebuild_all.R (complete transactional rebuild).\n")
