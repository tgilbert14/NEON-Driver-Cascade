# Report-only: compare the freshly rebuilt annual table against the committed
# one and print every mosquito site-year whose effort or activity moved (and, for a
# committed table from before the feeds, its catch). It reads two artifacts and
# writes a Markdown summary; it never edits, stages, or publishes anything, and it
# never changes the exit status of a build.
#
# Mosquito activity is the Mosquito Pulse app's own yearly number, read from its feed:
# mosq_activity with its effort in mosq_activity_effort (24 trap-hours of field-season
# night effort). A table built before the feeds held mosq_trap_nights and
# mosq_total_catch (trap-nights over every interval) instead; either shape is read
# here, and the report names which each side holds, because a change of basis moves
# every number it prints.
#
# Usage: Rscript --vanilla scripts/report_mosq_effort_delta.R <baseline.rds> <rebuilt.rds> [out.md]

args <- commandArgs(trailingOnly = TRUE)
if (length(args) < 2L)
  stop("usage: report_mosq_effort_delta.R <baseline.rds> <rebuilt.rds> [out.md]", call. = FALSE)

read_annual <- function(path, label) {
  if (!file.exists(path)) stop(sprintf("%s artifact not found: %s", label, path), call. = FALSE)
  x <- readRDS(path)
  d <- if (is.data.frame(x)) x else x$annual
  if (!is.data.frame(d)) stop(sprintf("%s artifact has no annual table", label), call. = FALSE)
  d
}

FIELDS <- c("mosq_trap_nights", "mosq_total_catch", "mosq_activity")
base <- read_annual(args[1], "baseline")
new <- read_annual(args[2], "rebuilt")
out_path <- if (length(args) >= 3L) args[3] else ""

# Which effort a table holds: the feed's (mosq_activity_effort) or the older
# trap-nights over every interval (mosq_trap_nights). The catch exists only in the older one.
basis_of <- function(d) {
  if ("mosq_activity_effort" %in% names(d)) return("the feed's field-season night effort, in 24 trap-hours")
  if ("mosq_trap_nights" %in% names(d)) return("trap-nights over every interval")
  stop("annual table has neither mosq_activity_effort nor mosq_trap_nights", call. = FALSE)
}
keep <- function(d) {
  missing <- setdiff(c("site", "year", "mosq_activity"), names(d))
  if (length(missing))
    stop(sprintf("annual table lacks field(s): %s", paste(missing, collapse = ", ")), call. = FALSE)
  basis_of(d)
  d$mosq_trap_nights <- if ("mosq_activity_effort" %in% names(d)) d$mosq_activity_effort else d$mosq_trap_nights
  if (!"mosq_total_catch" %in% names(d)) d$mosq_total_catch <- NA_real_
  d[, c("site", "year", FIELDS), drop = FALSE]
}
base_basis <- basis_of(base); new_basis <- basis_of(new)

m <- merge(keep(base), keep(new), by = c("site", "year"),
           all = TRUE, suffixes = c("_before", "_after"))

moved <- function(a, b) {
  both_na <- is.na(a) & is.na(b)
  changed <- !both_na & (is.na(a) != is.na(b) |
                           (!is.na(a) & !is.na(b) & abs(a - b) > 1e-12))
  changed
}

any_moved <- Reduce(`|`, lapply(FIELDS, function(f)
  moved(m[[paste0(f, "_before")]], m[[paste0(f, "_after")]])))
delta <- m[any_moved, , drop = FALSE]
delta <- delta[order(delta$site, delta$year), , drop = FALSE]

pct <- function(a, b) ifelse(is.na(a) | is.na(b) | a == 0, NA_real_, 100 * (b - a) / a)

lines <- c("## Mosquito effort-basis delta", "",
           sprintf("Baseline `%s` vs rebuilt `%s`.", args[1], args[2]), "",
           sprintf("- effort in the baseline: %s", base_basis),
           sprintf("- effort in the rebuilt table: %s", new_basis),
           sprintf("- site-years compared: **%d**", nrow(m)),
           sprintf("- site-years with any mosquito field moved: **%d**", nrow(delta)))

if (nrow(delta)) {
  tn_pct <- pct(delta$mosq_trap_nights_before, delta$mosq_trap_nights_after)
  ac_pct <- pct(delta$mosq_activity_before, delta$mosq_activity_after)
  finite_or_na <- function(x) { x <- x[is.finite(x)]; if (!length(x)) NA_real_ else x }
  fmt <- function(x) if (all(is.na(x))) "n/a" else sprintf("%+.2f%%", x)
  tnf <- finite_or_na(tn_pct); acf <- finite_or_na(ac_pct)
  lines <- c(lines,
    sprintf("- effort change: median %s, min %s, max %s",
            fmt(stats::median(tnf)), fmt(min(tnf)), fmt(max(tnf))),
    sprintf("- activity change: median %s, min %s, max %s",
            fmt(stats::median(acf)), fmt(min(acf)), fmt(max(acf))),
    sprintf("- site-years where effort fell: **%d**; rose: **%d**",
            sum(!is.na(tn_pct) & tn_pct < 0), sum(!is.na(tn_pct) & tn_pct > 0)),
    "", "| site | year | effort before | after | activity before | after |",
    "|---|---:|---:|---:|---:|---:|")
  show <- utils::head(delta, 40L)
  num <- function(x) ifelse(is.na(x), "NA", formatC(x, format = "fg", digits = 6))
  lines <- c(lines, sprintf("| %s | %d | %s | %s | %s | %s |",
    show$site, show$year,
    num(show$mosq_trap_nights_before), num(show$mosq_trap_nights_after),
    num(show$mosq_activity_before), num(show$mosq_activity_after)))
  if (nrow(delta) > 40L)
    lines <- c(lines, "", sprintf("_(showing the first 40 of %d moved site-years)_", nrow(delta)))
} else {
  lines <- c(lines, "", "No mosquito site-year changed.")
}

text <- paste(lines, collapse = "\n")
cat(text, "\n", sep = "")
if (nzchar(out_path)) cat(text, "\n", sep = "", file = out_path, append = TRUE)
