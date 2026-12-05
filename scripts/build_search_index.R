# ===========================================================================
# build_search_index.R: the small index behind the all-sites grid.
#
# Reads the staged cascade bundle (data/cascade.rds), never a live fetch, and
# writes data/search_index.rds, which the app loads once at boot. It adds no
# number of its own: it is a projection of the bundle's stated links.
#   grid          one row per site and response: the cell of the all-sites grid
#   link_catalog  one row per stated link (response, kind, sign, lag) and class
#   site_strength one row per site: how many measures sit in each state
# The index stamps the bundle's checksum and row counts; the app refuses an
# index that does not match the bundle it sits beside.
#
# Private child of scripts/rebuild_all.R (scripts/generation_guard.R).
# ===========================================================================
source("scripts/generation_guard.R", local = TRUE)

# run from the app root whether invoked from repo root or scripts/
if (!file.exists("global.R") && file.exists("../global.R")) setwd("..")
if (!file.exists("global.R")) stop("run from the NEON-Driver-Cascade app root (global.R not found)")
eval(parse(file = "R/cascade_helpers.R", encoding = "UTF-8", keep.source = FALSE), envir = .GlobalEnv)

cascade <- readRDS("data/cascade.rds")
links <- cascade$suite_links
pooled <- cascade$pooled

lineage <- c("trend_sensitivity_version", "trend_sensitivity_note",
             "spatial_sensitivity_version", "spatial_sensitivity_note",
             "greenup_index_version", "greenup_index_note")
expected_lineage <- list(TREND_SENSITIVITY_VERSION, TREND_SENSITIVITY_NOTE,
                         SPATIAL_SENSITIVITY_VERSION, SPATIAL_SENSITIVITY_NOTE,
                         GREENUP_INDEX_VERSION, GREENUP_INDEX_NOTE)
for (i in seq_along(lineage))
  if (!identical(cascade$meta[[lineage[i]]] %||% NA_character_, expected_lineage[[i]]))
    stop(sprintf("data/cascade.rds has missing or mismatched %s; rerun scripts/rebuild_all.R",
                 lineage[i]), call. = FALSE)
if (!identical(cascade$meta$schema_version %||% NA_character_, CASCADE_BUNDLE_SCHEMA_VERSION) ||
    !identical(cascade$meta$tier_rule %||% NA_character_, TIER_RULE_VERSION))
  stop("data/cascade.rds was built under another schema or tier rule; rerun scripts/rebuild_all.R",
       call. = FALSE)
if (!is.data.frame(links) || !nrow(links) || length(setdiff(CASCADE_LINK_COLS, names(links))))
  stop("data/cascade.rds has no stated-link table in the current shape", call. = FALSE)
if (!is.data.frame(pooled) || !nrow(pooled) || length(setdiff(CASCADE_POOLED_COLS, names(pooled))))
  stop("data/cascade.rds has no pooled table in the current shape", call. = FALSE)

grid <- cascade_site_grid(links)
n_sites <- length(unique(cascade$annual$site))
if (nrow(grid) != n_sites * nrow(CASCADE_RESPONSES) ||
    anyDuplicated(grid[, c("site", "response")]))
  stop("the all-sites grid is not one row per site and response", call. = FALSE)

link_catalog <- pooled[, c("unit", "class", "display", "response", "kind", "expected", "lag",
                           "phrase", "labels", "settings", "confidence", "sites_stated",
                           "sites_voting", "went")]
link_catalog$link_id <- paste(link_catalog$unit, link_catalog$class, sep = "|")
link_catalog$measure <- CASCADE_RESPONSES$measure[match(link_catalog$response, CASCADE_RESPONSES$response)]

states <- names(TIER_META)
site_strength <- do.call(rbind, lapply(split(grid, grid$site), function(g) {
  counts <- stats::setNames(as.list(vapply(states, function(s) sum(g$state == s), integer(1))),
                            paste0("n_", states))
  cbind(data.frame(site = g$site[1], setting = g$setting[1],
                   n_stated = sum(g$state != "none"),
                   n_as_stated = sum(g$direction == "as stated"),
                   n_other_way = sum(g$direction == "other way"),
                   stringsAsFactors = FALSE),
        as.data.frame(counts, stringsAsFactors = FALSE))
}))
rownames(site_strength) <- NULL

index <- list(
  grid          = grid,
  link_catalog  = link_catalog,
  site_strength = site_strength,
  schema_version = SEARCH_INDEX_SCHEMA_VERSION,
  source_bundle_md5 = unname(tools::md5sum("data/cascade.rds")),
  source_bundle_rows = nrow(links),
  source_bundle_priors = nrow(cascade$priors),
  priors_version = cascade$meta$priors_version,
  tier_rule = cascade$meta$tier_rule,
  trend_sensitivity_version = cascade$meta$trend_sensitivity_version,
  trend_sensitivity_note = cascade$meta$trend_sensitivity_note,
  spatial_sensitivity_version = cascade$meta$spatial_sensitivity_version,
  spatial_sensitivity_note = cascade$meta$spatial_sensitivity_note,
  greenup_index_version = cascade$meta$greenup_index_version,
  greenup_index_note = cascade$meta$greenup_index_note,
  built         = cascade$meta$built_when,
  n_sites       = n_sites,
  n_links       = nrow(link_catalog))

index <- cascade_normalize_artifact_text(index)
cascade_assert_artifact_text(index, "data/search_index.rds")
saveRDS(index, "data/search_index.rds")
sz <- file.info("data/search_index.rds")$size
cat(sprintf("search_index.rds written: %d sites, %d grid cells, %d stated links, %s KB.\n",
            index$n_sites, nrow(index$grid), index$n_links, format(round(sz / 1024, 1))))
