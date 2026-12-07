# Focused fixtures for scripts/check_coverage_regression.R. Every bundle here is
# synthetic and built in memory, except the result-change cases on the Atlas's
# own tables, which read the committed data/cascade.rds and change it in memory.
#
# Boundary rule under test: a product drop refuses only when
# (baseline - candidate) * 10 > baseline. On a 1000 site-year baseline, 900
# (an exact 10% drop) passes and 899 (10.1%) refuses. Rises always pass.
#
# Override rows key to the identity of the sibling data the candidate read (the
# md5 of its sorted recorded inputs), so a sibling commit that moves no recorded
# input keeps an approval valid and any input change stales it. A row with an
# empty approved_by or approved_on awaits approval and bypasses nothing.
#
# Each case runs the gate as a child `Rscript --vanilla` process so the exit
# status (0 pass, 1 refuse, 2 usage or malformed input) is tested exactly.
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

ok <- function(label, detail = "OK") cat(sprintf("[PASS] %-55s %s\n", label, detail))
fail <- function(label, detail = "")
  stop(sprintf("[FAIL] %s%s", label, if (nzchar(detail)) paste0(": ", detail) else ""), call. = FALSE)
check <- function(value, label, detail = "") {
  if (!isTRUE(value)) fail(label, detail)
  ok(label, detail)
  invisible(TRUE)
}

GATE <- file.path(ROOT, "scripts", "check_coverage_regression.R")
RSCRIPT <- file.path(R.home("bin"), "Rscript")
WORK <- tempfile("coverage-gate-test-")
dir.create(WORK)

SITES <- vapply(0:49, function(i) paste0("S", LETTERS[i %/% 26 + 1L],
                                         LETTERS[(i %/% 2) %% 26 + 1L],
                                         LETTERS[i %% 26 + 1L]), character(1))
stopifnot(!anyDuplicated(SITES), all(grepl("^[A-Z]{4}$", SITES)))
YEARS <- 2006:2025
COMMITS <- c(mammal = strrep("1", 40), plant = strrep("2", 40), veg = strrep("3", 40),
             bird = strrep("4", 40), phe = strrep("5", 40), mosq = strrep("6", 40),
             beetle = strrep("7", 40))
# Which sibling an override row for each product keys to (climate rides in Small Mammal).
SIB <- c(mammal = "mammal", plant = "plant", bird = "bird", phe = "phe", mosq = "mosq",
         beetle = "beetle", climate = "mammal", veg = "veg")
SIGNALS <- c("mammal_cpue", "plant_richness", "bird_index", "greenup_doy",
             "mosq_activity", "beetle_activity", "temp", "precip", "temp_spring",
             "precip_winter", "precip_monsoon")

# Recorded sibling inputs as the build writes meta$source_inputs: the feed file
# for small mammals, plants, birds and mosquitoes (plus two climate overlays for
# Small Mammal), and two site bundles for each of the other siblings.
FEED_PRODUCTS <- c("mammal", "plant", "bird", "mosq")
make_inputs <- function() {
  do.call(rbind, lapply(names(COMMITS), function(p) {
    paths <- if (p %in% FEED_PRODUCTS) c("data/annual_signals.rds",
                                         if (p == "mammal") sprintf("data/env/%s.rds", SITES[1:2]))
             else sprintf("data/sites/%s.rds", SITES[1:2])
    data.frame(product = p, relative_path = paths,
               md5 = paste0(strrep(substr(COMMITS[[p]], 1, 1), 31), seq_along(paths)),
               bytes = 1000 + seq_along(paths), stringsAsFactors = FALSE)
  }))
}
make_bundle <- function() {
  annual <- expand.grid(year = YEARS, site = SITES, stringsAsFactors = FALSE)[, c("site", "year")]
  n <- nrow(annual)
  for (s in SIGNALS) annual[[s]] <- seq_len(n) / 7
  # Mosquito starts at 800 site-years (2006-2009 missing) so a rise is possible.
  annual$mosq_activity[annual$year <= 2009] <- NA_real_
  site_meta <- data.frame(
    site = SITES, veg_ba_ha = 20 + seq_along(SITES), veg_n_plots = 30L,
    veg_type = ifelse(seq_along(SITES) %% 2 == 1, "forest", "shrubland"),
    stringsAsFactors = FALSE)
  site_meta$veg_ba_ha[2] <- NA_real_
  site_meta$veg_n_plots[2] <- NA_integer_
  site_meta$veg_type[2] <- NA_character_
  list(annual = annual, signals = data.frame(), priors = data.frame(),
       codebook = data.frame(), suite_links = data.frame(), pooled = data.frame(),
       site_meta = site_meta,
       meta = list(source_products = data.frame(
         product = names(COMMITS), commit = unname(COMMITS), stringsAsFactors = FALSE),
         source_inputs = make_inputs()))
}
# Independent oracle for the documented identity rule: md5 of the sorted
# "relative_path<TAB>md5<TAB>bytes" lines, each ending in a newline.
oracle_identity <- function(bundle, sibling) {
  si <- bundle$meta$source_inputs
  si <- si[si$product == sibling, , drop = FALSE]
  f <- tempfile("oracle-", tmpdir = WORK)
  con <- file(f, open = "wb")
  writeLines(sort(sprintf("%s\t%s\t%.0f", si$relative_path, si$md5, si$bytes), method = "radix"),
             con, sep = "\n")
  close(con)
  unname(tools::md5sum(f))
}
IDS <- vapply(names(COMMITS), function(s) oracle_identity(make_bundle(), s), character(1))
stopifnot(!anyDuplicated(IDS), all(grepl("^[0-9a-f]{32}$", IDS)))
set_commit <- function(b, sibling, commit) {
  b$meta$source_products$commit[b$meta$source_products$product == sibling] <- commit
  b
}
touch_input <- function(b, sibling, root = if (sibling %in% FEED_PRODUCTS) "data/annual_signals.rds" else "data/sites") {
  si <- b$meta$source_inputs
  i <- which(si$product == sibling & startsWith(si$relative_path, root))[1]
  si$md5[i] <- strrep("f", 32)
  b$meta$source_inputs <- si
  b
}
# Blank the first k finite values of a signal in year order, leaving the max year.
blank_rows <- function(b, signal, k) {
  idx <- which(is.finite(b$annual[[signal]]))
  idx <- idx[order(b$annual$year[idx], b$annual$site[idx])]
  b$annual[[signal]][idx[seq_len(k)]] <- NA_real_
  b
}

BASE <- file.path(WORK, "baseline.rds")
saveRDS(make_bundle(), BASE)
counter <- 0L
save_candidate <- function(b) {
  counter <<- counter + 1L
  path <- file.path(WORK, sprintf("candidate-%02d.rds", counter))
  saveRDS(b, path)
  path
}
OV_HEADER <- c("product", "signal", "rule", "scope", "baseline_value", "candidate_value",
               "data_identity", "source_commit", "approved_by", "approved_on", "reason")
OLD_HEADER <- c("product", "rule", "scope", "baseline_value", "candidate_value",
                "source_commit", "reason", "approved_by", "approved_on")
write_overrides <- function(rows, header = OV_HEADER) {
  counter <<- counter + 1L
  path <- file.path(WORK, sprintf("overrides-%02d.tsv", counter))
  writeLines(c(paste(header, collapse = "\t"),
               vapply(rows, paste, character(1), collapse = "\t")), path)
  path
}
run_gate <- function(...) {
  out <- suppressWarnings(system2(RSCRIPT, c("--vanilla", shQuote(GATE),
                                             vapply(c(...), shQuote, character(1))),
                                  stdout = TRUE, stderr = TRUE))
  status <- attr(out, "status")
  list(status = if (is.null(status)) 0L else as.integer(status), out = out)
}
has <- function(res, pattern) any(grepl(pattern, res$out, fixed = TRUE))
final_line <- function(res) {
  hits <- grep("^COVERAGE GATE: ", res$out, value = TRUE)
  if (length(hits)) hits[[length(hits)]] else ""
}

# ---- identical and rises -------------------------------------------------------
r <- run_gate(BASE, BASE)
check(r$status == 0L && final_line(r) == "COVERAGE GATE: PASS",
      "identical candidate passes", final_line(r))

b <- make_bundle(); b$annual$mosq_activity <- b$annual$temp
r <- run_gate(BASE, save_candidate(b))
check(r$status == 0L && has(r, "| mosq | mosq_activity | 800 -> 1000 |") && has(r, "| rise |"),
      "a 25% mosquito rise passes", final_line(r))

for (s in c("precip_winter", "precip_monsoon")) {
  r <- run_gate(save_candidate(blank_rows(make_bundle(), s, 200L)), BASE)
  check(r$status == 0L && has(r, sprintf("| climate | %s | 800 -> 1000 |", s)) &&
          has(r, "| rise |"), sprintf("a %s rise passes", s), final_line(r))
}

# ---- drops and the 10% boundary -------------------------------------------------
r <- run_gate(BASE, save_candidate(blank_rows(make_bundle(), "mosq_activity", 96L)))
check(r$status == 1L && has(r, "800 -> 704") && has(r, "REFUSE: site_years") &&
        final_line(r) == "COVERAGE GATE: REFUSE (1 rule(s))",
      "a 12% mosquito drop refuses", final_line(r))

r <- run_gate(BASE, save_candidate(blank_rows(make_bundle(), "bird_index", 100L)))
check(r$status == 0L && has(r, "1000 -> 900") && has(r, "drop within tolerance"),
      "an exact 10% drop passes", final_line(r))

r <- run_gate(BASE, save_candidate(blank_rows(make_bundle(), "bird_index", 101L)))
check(r$status == 1L && has(r, "1000 -> 899") && has(r, "REFUSE: site_years"),
      "a 10.1% drop refuses", final_line(r))

for (s in c("precip_winter", "precip_monsoon")) {
  r <- run_gate(BASE, save_candidate(blank_rows(make_bundle(), s, 101L)))
  check(r$status == 1L && has(r, sprintf("| climate | %s | 1000 -> 899 |", s)) &&
          has(r, "REFUSE: site_years") && final_line(r) == "COVERAGE GATE: REFUSE (1 rule(s))",
        sprintf("a 10.1%% %s drop refuses", s), final_line(r))
}
PRECIP_WINTER_DROP <- save_candidate(blank_rows(make_bundle(), "precip_winter", 101L))

b <- make_bundle(); b$annual$plant_richness[b$annual$site %in% SITES[1:6]] <- NA_real_
r <- run_gate(BASE, save_candidate(b))
check(r$status == 1L && has(r, "50 -> 44") && has(r, "REFUSE: site_years, n_sites"),
      "a 12% site drop refuses on n_sites", final_line(r))

b <- make_bundle(); b$annual$bird_index[b$annual$year == 2025] <- NA_real_
BIRD_BACK_BUNDLE <- b
BIRD_BACK <- save_candidate(b)
r <- run_gate(BASE, BIRD_BACK)
check(r$status == 1L && has(r, "2025 -> 2024") && has(r, "REFUSE: max_year") &&
        final_line(r) == "COVERAGE GATE: REFUSE (1 rule(s))",
      "bird max year 2025 -> 2024 refuses", final_line(r))

b <- make_bundle(); b$annual$beetle_activity <- NA_real_
r <- run_gate(BASE, save_candidate(b))
check(r$status == 1L && has(r, "REFUSE: product_absent") && has(r, "1000 -> 0"),
      "product present -> absent refuses", final_line(r))

b <- make_bundle(); b$annual$temp_spring <- NULL
r <- run_gate(BASE, save_candidate(b))
check(r$status == 1L && has(r, "| climate | temp_spring | 1000 -> 0 |"),
      "a dropped climate column refuses as absent", final_line(r))

# ---- vegetation parity ------------------------------------------------------------
b <- make_bundle(); b$site_meta$veg_ba_ha[1] <- 21 * 0.84
r <- run_gate(BASE, save_candidate(b))
check(r$status == 1L && has(r, sprintf("| %s |", SITES[1])) && has(r, "REFUSE: veg_ba_ha"),
      "veg_ba_ha drop over 15% refuses", final_line(r))

b <- make_bundle(); b$site_meta$veg_ba_ha[1] <- 21 * 0.86
r <- run_gate(BASE, save_candidate(b))
check(r$status == 0L && has(r, "within tolerance"),
      "veg_ba_ha move under 15% passes and is listed", final_line(r))

b <- make_bundle(); b$site_meta$veg_type[3] <- "shrubland"
r <- run_gate(BASE, save_candidate(b))
check(r$status == 1L && has(r, "forest -> shrubland") && has(r, "REFUSE: veg_type"),
      "veg_type flip refuses", final_line(r))

b <- make_bundle(); b$site_meta$veg_n_plots[4] <- 23L
r <- run_gate(BASE, save_candidate(b))
check(r$status == 1L && has(r, "REFUSE: veg_n_plots"),
      "veg_n_plots below 80% refuses", final_line(r))

b <- make_bundle(); b$site_meta$veg_n_plots[4] <- 24L
r <- run_gate(BASE, save_candidate(b))
check(r$status == 0L, "veg_n_plots at exactly 80% passes", final_line(r))

b <- make_bundle(); b$site_meta$veg_ba_ha[5] <- NA_real_
r <- run_gate(BASE, save_candidate(b))
check(r$status == 1L && has(r, "REFUSE: veg_absent") &&
        final_line(r) == "COVERAGE GATE: REFUSE (1 rule(s))",
      "veg site finite -> NA refuses once (veg_absent)", final_line(r))

b <- make_bundle()
b$site_meta$veg_ba_ha[2] <- 30; b$site_meta$veg_n_plots[2] <- 12L
b$site_meta$veg_type[2] <- "forest"
r <- run_gate(BASE, save_candidate(b))
check(r$status == 0L && has(r, "rise (NA -> finite)") && has(r, "| veg | veg_ba_ha | 49 -> 50 |"),
      "veg site NA -> finite passes as a rise", final_line(r))

# ---- overrides ------------------------------------------------------------------------
FIRST_SIGNAL <- c(mammal = "mammal_cpue", plant = "plant_richness", bird = "bird_index",
                  phe = "greenup_doy", mosq = "mosq_activity", beetle = "beetle_activity",
                  climate = "precip_winter", veg = "veg_ba_ha")
VEG_PARITY <- c("veg_ba_ha", "veg_n_plots", "veg_type", "veg_absent")
row <- function(product = "bird", rule = "max_year", scope = "*",
                signal = if (rule %in% VEG_PARITY) rule else FIRST_SIGNAL[[product]],
                id = IDS[[SIB[[product]]]], commit = COMMITS[[SIB[[product]]]],
                by = "test-reviewer", date = "2026-10-21", base = "2025", cand = "2024",
                reason = "provisional 2025 bird year withdrawn upstream")
  c(product, signal, rule, scope, base, cand, id, commit, by, date, reason)

r <- run_gate(BASE, BIRD_BACK, "--overrides", write_overrides(list(row())))
check(r$status == 0L && has(r, "max_year (overridden)") && has(r, "| applied |") &&
        final_line(r) == "COVERAGE GATE: PASS",
      "matching override bypasses exactly its rule", final_line(r))

b <- BIRD_BACK_BUNDLE; b <- blank_rows(b, "mosq_activity", 96L)
r <- run_gate(BASE, save_candidate(b), "--overrides", write_overrides(list(row())))
check(r$status == 1L && has(r, "max_year (overridden)") && has(r, "| mosq |") &&
        final_line(r) == "COVERAGE GATE: REFUSE (1 rule(s))",
      "override leaves other products' refusals standing", final_line(r))

r <- run_gate(BASE, BIRD_BACK, "--overrides", write_overrides(list(row(id = strrep("a", 32)))))
check(r$status == 1L &&
        has(r, sprintf("STALE (data identity differs: row %s, candidate %s; bypasses nothing)",
                       strrep("a", 32), IDS[["bird"]])) &&
        final_line(r) == "COVERAGE GATE: REFUSE (1 rule(s))",
      "override for another data identity is stale", final_line(r))

r <- run_gate(BASE, BIRD_BACK, "--overrides", write_overrides(list(row(id = IDS[["mosq"]]))))
check(r$status == 1L && has(r, "STALE (data identity differs"),
      "override keyed to another sibling's identity is stale", final_line(r))

b <- set_commit(BIRD_BACK_BUNDLE, "bird", strrep("b", 40))
r <- run_gate(BASE, save_candidate(b), "--overrides", write_overrides(list(row())))
check(r$status == 0L && has(r, "| applied |") && has(r, "max_year (overridden)") &&
        has(r, "1 applied row(s) were written at another sibling commit") &&
        has(r, sprintf("| bird | bird | %s -> %s | %s -> %s | unchanged |",
                       substr(COMMITS[["bird"]], 1, 12), strrep("b", 12),
                       substr(IDS[["bird"]], 1, 12), substr(IDS[["bird"]], 1, 12))),
      "applies across a sibling commit change with the same data", final_line(r))

b <- touch_input(BIRD_BACK_BUNDLE, "bird")
new_id <- oracle_identity(b, "bird")
r <- run_gate(BASE, save_candidate(b), "--overrides", write_overrides(list(row())))
check(r$status == 1L && new_id != IDS[["bird"]] &&
        has(r, sprintf("STALE (data identity differs: row %s, candidate %s; bypasses nothing)",
                       IDS[["bird"]], new_id)) &&
        has(r, "| bird | bird |") && has(r, "| changed |") &&
        final_line(r) == "COVERAGE GATE: REFUSE (1 rule(s))",
      "stale when the sibling data change at the same commit", final_line(r))

b <- BIRD_BACK_BUNDLE; b$meta$source_inputs <- b$meta$source_inputs[rev(seq_len(nrow(b$meta$source_inputs))), ]
r <- run_gate(BASE, save_candidate(b), "--overrides", write_overrides(list(row())))
check(r$status == 0L && has(r, "| applied |"),
      "identity ignores the order of the recorded inputs", final_line(r))

b <- BIRD_BACK_BUNDLE; b$meta$source_inputs <- NULL
r <- run_gate(BASE, save_candidate(b), "--overrides", write_overrides(list(row())))
check(r$status == 1L && has(r, "candidate none recorded; bypasses nothing") &&
        has(r, "<none recorded>"),
      "a candidate with no recorded inputs bypasses nothing", final_line(r))

climate_row <- function(...) row("climate", "site_years", "*", base = "1000", cand = "899",
                                 reason = "seasonal rain rebuilt upstream", ...)
r <- run_gate(BASE, PRECIP_WINTER_DROP, "--overrides", write_overrides(list(climate_row())))
check(r$status == 0L && has(r, "| applied |") && has(r, "PASS by override: site_years (overridden)"),
      "a climate row keys to the Small Mammal identity", final_line(r))
r <- run_gate(BASE, PRECIP_WINTER_DROP, "--overrides",
              write_overrides(list(climate_row(id = IDS[["plant"]]))))
check(r$status == 1L && has(r, "STALE (data identity differs"),
      "a climate row keyed to another sibling is stale", final_line(r))
b <- touch_input(blank_rows(make_bundle(), "precip_winter", 101L), "mammal")
r <- run_gate(BASE, save_candidate(b), "--overrides", write_overrides(list(climate_row())))
check(r$status == 1L && has(r, "STALE (data identity differs"),
      "a Small Mammal feed change stales a climate row", final_line(r))
b <- touch_input(blank_rows(make_bundle(), "precip_winter", 101L), "mammal", "data/env")
r <- run_gate(BASE, save_candidate(b), "--overrides", write_overrides(list(climate_row())))
check(r$status == 1L && has(r, "STALE (data identity differs"),
      "a Small Mammal climate-overlay change stales a climate row", final_line(r))

# Two climate signals refuse the same rule with the same values: the signal
# column keeps their template rows and approvals apart.
b <- make_bundle()
b$annual$precip[b$annual$year == 2025] <- NA_real_
b$annual$precip_monsoon[b$annual$year == 2025] <- NA_real_
TWO_RAIN <- save_candidate(b)
r <- run_gate(BASE, TWO_RAIN)
tmpl <- function(signal) paste("climate", signal, "max_year", "*", "2025", "2024",
                               IDS[["mammal"]], COMMITS[["mammal"]], "", "", "<reason>", sep = "\t")
check(r$status == 1L && has(r, tmpl("precip")) && has(r, tmpl("precip_monsoon")) &&
        final_line(r) == "COVERAGE GATE: REFUSE (2 rule(s))",
      "two climate signals print two distinct template rows", final_line(r))
r <- run_gate(BASE, TWO_RAIN, "--overrides", write_overrides(list(
  row("climate", "max_year", signal = "precip", reason = "precipitation rebuilt upstream"))))
check(r$status == 1L && has(r, "| climate | precip | 1000 -> 950 | 50 -> 50 | 2025 -> 2024 | PASS by override: max_year (overridden) |") &&
        has(r, "| climate | precip_monsoon | 1000 -> 950 | 50 -> 50 | 2025 -> 2024 | REFUSE: max_year |") &&
        final_line(r) == "COVERAGE GATE: REFUSE (1 rule(s))",
      "a row for one climate signal leaves the other refused", final_line(r))

r <- run_gate(BASE, BIRD_BACK, "--overrides", write_overrides(list(row(by = ""))))
check(r$status == 1L && has(r, "awaiting approval (matches an open refusal") &&
        has(r, "REFUSE (row awaiting approval)") && has(r, "| (empty) |") &&
        has(r, "1 open refusal(s) already have a matching row awaiting approval") &&
        !has(r, "(overridden)") && final_line(r) == "COVERAGE GATE: REFUSE (1 rule(s))",
      "an empty approved_by awaits approval and bypasses nothing", final_line(r))
r <- run_gate(BASE, BIRD_BACK, "--overrides", write_overrides(list(row(date = ""))))
check(r$status == 1L && has(r, "awaiting approval (matches an open refusal") &&
        final_line(r) == "COVERAGE GATE: REFUSE (1 rule(s))",
      "an empty approved_on awaits approval and bypasses nothing", final_line(r))
r <- run_gate(BASE, BIRD_BACK, "--overrides", write_overrides(list(row(by = "", date = ""))))
check(r$status == 1L && has(r, "awaiting approval") && !has(r, "(overridden)"),
      "a row with both approval columns empty bypasses nothing", final_line(r))
r <- run_gate(BASE, BIRD_BACK, "--overrides",
              write_overrides(list(row(by = "", date = "", id = strrep("a", 32)))))
check(r$status == 1L && has(r, "awaiting approval; STALE (data identity differs"),
      "an unapproved stale row reports both", final_line(r))

r <- run_gate(BASE, BASE, "--overrides", write_overrides(list(row())))
check(r$status == 0L && has(r, "unused (no matching refusal)"),
      "an unmatched current override is reported unused", final_line(r))

b <- make_bundle(); b$site_meta$veg_type[3] <- "shrubland"
r <- run_gate(BASE, save_candidate(b), "--overrides", write_overrides(list(
  row("veg", "veg_type", SITES[3], base = "forest", cand = "shrubland"))))
check(r$status == 0L && has(r, "veg_type (overridden)"),
      "veg override keyed to its site bypasses the flip", final_line(r))

r <- run_gate(BASE, BIRD_BACK, "--overrides", write_overrides(list(row(cand = "2023"))))
check(r$status == 1L && has(r, "STALE (values differ: row 2025 -> 2023, gate 2025 -> 2024") &&
        final_line(r) == "COVERAGE GATE: REFUSE (1 rule(s))",
      "matching key with a different candidate value is stale", final_line(r))

r <- run_gate(BASE, BIRD_BACK, "--overrides", write_overrides(list(row(base = "2025", cand = "2024"))))
check(r$status == 0L && has(r, "| applied |"),
      "max_year override with the exact years passes", final_line(r))

r <- run_gate(BASE, BIRD_BACK)
check(has(r, "| bird | * | bird_index | max_year | 2025 | 2024 | REFUSE |") &&
        has(r, paste(OV_HEADER, collapse = "\t")) &&
        has(r, paste("bird", "bird_index", "max_year", "*", "2025", "2024", IDS[["bird"]],
                     COMMITS[["bird"]], "", "", "<reason>", sep = "\t")),
      "refusal prints paste-ready values and the template schema", final_line(r))

# The identity rule pinned against digests computed outside R (printf | md5).
b <- BIRD_BACK_BUNDLE
b$meta$source_inputs <- rbind(
  data.frame(product = "bird", relative_path = "data/sites/SRER.rds",
             md5 = "0123456789abcdef0123456789abcdef", bytes = 42, stringsAsFactors = FALSE),
  data.frame(product = "mammal",
             relative_path = c("data/sites/SRER.rds", "data/env/SRER.rds"),
             md5 = c("0123456789abcdef0123456789abcdef", "fedcba9876543210fedcba9876543210"),
             bytes = c(42, 7), stringsAsFactors = FALSE))
r <- run_gate(BASE, save_candidate(b))
check(has(r, "\t49cbf16981e02f873a779d8322222495\t") &&
        has(r, "| mammal | mammal, climate |") && has(r, "-> f243a7330291 |"),
      "data identity equals the documented digest", final_line(r))

VEG_TARGET <- 21 * 0.8 + 1 / 3   # an 18.4% drop with a non-terminating value: 17.13333333...
b <- make_bundle(); b$site_meta$veg_ba_ha[1] <- VEG_TARGET
VEG_DROP <- save_candidate(b)
r <- run_gate(BASE, VEG_DROP)
check(r$status == 1L && has(r, "| 21 | 17.13333333 | REFUSE |"),
      "veg_ba_ha refusal prints 10 significant digits", final_line(r))
veg_row <- function(cand) row("veg", "veg_ba_ha", SITES[1], base = "21", cand = cand)
r <- run_gate(BASE, VEG_DROP, "--overrides", write_overrides(list(veg_row("17.13333333"))))
check(r$status == 0L && has(r, "veg_ba_ha (overridden)"),
      "veg_ba_ha override at printed precision passes", final_line(r))
r <- run_gate(BASE, VEG_DROP, "--overrides",
              write_overrides(list(veg_row(format(VEG_TARGET * (1 + 0.9e-6), digits = 15)))))
check(r$status == 0L, "veg_ba_ha override within 1e-6 relative passes", final_line(r))
r <- run_gate(BASE, VEG_DROP, "--overrides",
              write_overrides(list(veg_row(format(VEG_TARGET * (1 + 1e-4), digits = 15)))))
check(r$status == 1L && has(r, "STALE (values differ"),
      "veg_ba_ha override off by 1e-4 relative is stale", final_line(r))

b <- make_bundle(); b$site_meta$veg_ba_ha[5] <- NA_real_
r <- run_gate(BASE, save_candidate(b), "--overrides", write_overrides(list(
  row("veg", "veg_absent", SITES[5], base = "25", cand = "NA"))))
check(r$status == 0L && has(r, "veg_absent (overridden)"),
      "veg_absent override with candidate NA passes", final_line(r))

b <- make_bundle(); b$annual$beetle_activity <- NA_real_
BEETLE_GONE <- save_candidate(b)
r <- run_gate(BASE, BEETLE_GONE, "--overrides", write_overrides(list(
  row("beetle", "product_absent", "*", base = "1000", cand = "NA"))))
check(r$status == 0L, "product_absent override with candidate NA passes", final_line(r))
r <- run_gate(BASE, BEETLE_GONE, "--overrides", write_overrides(list(
  row("beetle", "product_absent", "*", base = "1000", cand = "0"))))
check(r$status == 1L && has(r, "STALE (values differ"),
      "product_absent override with candidate 0 instead of NA is stale", final_line(r))

r <- run_gate(BASE, BASE, "--overrides", file.path(ROOT, "data", "coverage-overrides.tsv"))
# The committed file is the header alone, or rows the gate can read. Rows that match nothing in
# this synthetic comparison are reported and bypass nothing; a malformed file would exit 2.
check(r$status == 0L,
      "committed overrides file is valid", final_line(r))

# ---- malformed input -> exit 2 ---------------------------------------------------------
malformed <- list(
  "missing column" = write_overrides(list(row()[-9]), header = OV_HEADER[-9]),
  "missing value columns" = write_overrides(list(row()[-(5:6)]), header = OV_HEADER[-(5:6)]),
  "missing signal column" = write_overrides(list(row()[-2]), header = OV_HEADER[-2]),
  "empty candidate value" = write_overrides(list(row(cand = ""))),
  "non-integer year" = write_overrides(list(row(cand = "2024.5"))),
  "text in an integer value" = write_overrides(list(row(base = "twenty"))),
  "unparsable veg_ba_ha value" = write_overrides(list(row("veg", "veg_ba_ha", SITES[1],
                                                          base = "21", cand = "17,64"))),
  "short data identity" = write_overrides(list(row(id = "abc123"))),
  "uppercase data identity" = write_overrides(list(row(id = toupper(IDS[["bird"]])))),
  "short commit" = write_overrides(list(row(commit = "abc123"))),
  "uppercase commit" = write_overrides(list(row(commit = toupper(strrep("ab", 20))))),
  "impossible date" = write_overrides(list(row(date = "2026-02-30"))),
  "unformatted date" = write_overrides(list(row(date = "10/21/2026"))),
  "empty reason" = write_overrides(list(row(reason = ""))),
  "placeholder reason" = write_overrides(list(row(reason = "<reason>"))),
  "placeholder approver" = write_overrides(list(row(by = "<approved_by>", date = ""))),
  "unknown rule" = write_overrides(list(row(rule = "everything"))),
  "unknown product" = write_overrides(list(row(product = "fish", signal = "bird_index",
                                               id = IDS[["bird"]], commit = COMMITS[["bird"]]))),
  "unknown signal" = write_overrides(list(row(signal = "rainfall"))),
  "another product's signal" = write_overrides(list(row(signal = "mosq_activity"))),
  "parity rule with a product signal" = write_overrides(list(row("veg", "veg_type", SITES[3],
                                                                 signal = "veg_ba_ha",
                                                                 base = "forest",
                                                                 cand = "shrubland"))),
  "veg rule with wildcard" = write_overrides(list(row("veg", "veg_type", "*",
                                                      base = "forest", cand = "shrubland"))),
  "product rule with site scope" = write_overrides(list(row(scope = SITES[1]))),
  "duplicate key" = write_overrides(list(row(), row())),
  "duplicate key at another commit" = write_overrides(list(row(), row(commit = strrep("b", 40)))),
  "retired source_commit schema" = write_overrides(
    list(c("bird", "max_year", "*", "2025", "2024", COMMITS[["bird"]], "reason", "x", "2026-10-21")),
    header = OLD_HEADER))
for (label in names(malformed)) {
  r <- run_gate(BASE, BIRD_BACK, "--overrides", malformed[[label]])
  check(r$status == 2L && has(r, "INPUT ERROR"), sprintf("malformed overrides (%s) exit 2", label))
}
r <- run_gate(BASE, BIRD_BACK, "--overrides", malformed[["retired source_commit schema"]])
check(has(r, "retired schema keyed to source_commit"), "the retired header says how to re-key")
r <- run_gate(BASE)
check(r$status == 2L, "missing candidate argument exits 2")
r <- run_gate(BASE, file.path(WORK, "absent.rds"))
check(r$status == 2L, "unreadable candidate exits 2")
r <- run_gate(BASE, BASE, "--bogus", "x")
check(r$status == 2L, "unknown option exits 2")
notbundle <- file.path(WORK, "notbundle.rds"); saveRDS(data.frame(x = 1), notbundle)
r <- run_gate(BASE, notbundle)
check(r$status == 2L, "a non-bundle RDS exits 2")

# ---- result changes (report only) -------------------------------------------------------
# Two pairings at three sites each, and their two pooled rows.
make_links <- function() {
  pairs <- data.frame(from = c("temp", "precip_monsoon"), to = c("greenup_doy", "mammal_cpue"),
                      lag = c(0L, 1L), stringsAsFactors = FALSE)
  sl <- merge(pairs, data.frame(site = SITES[1:3], stringsAsFactors = FALSE), by = NULL)
  sl$n <- 10L
  sl$tier <- "apparent"
  sl$verdict <- "matches the stated direction"
  sl
}
make_pooled <- function()
  data.frame(from = c("temp", "precip_monsoon"), to = c("greenup_doy", "mammal_cpue"),
             lag = c(0L, 1L), expected_class = c("all", "none"), sites = c(3L, 0L),
             k = c(2L, 0L), p = c(0.5, NA), poolable = c(TRUE, FALSE), p_holm = c(0.5, NA),
             stringsAsFactors = FALSE)
with_results <- function(b) { b$suite_links <- make_links(); b$pooled <- make_pooled(); b }
RES_BASE <- file.path(WORK, "results-baseline.rds")
saveRDS(with_results(make_bundle()), RES_BASE)

r <- run_gate(RES_BASE, RES_BASE)
check(r$status == 0L && has(r, "### Result changes (report only)") &&
        has(r, "No site-pairing changed n, tier or verdict.") &&
        has(r, "No pooled result changed sites, k, p, p_holm or poolable."),
      "unchanged results report no change", final_line(r))

b <- with_results(make_bundle())
t1 <- b$suite_links$from == "temp"
b$suite_links$n[t1 & b$suite_links$site == SITES[1]] <- 11L
b$suite_links$tier[t1 & b$suite_links$site == SITES[2]] <- "consistent"
b$suite_links$verdict[t1 & b$suite_links$site == SITES[2]] <- "points the stated direction"
b$suite_links <- b$suite_links[!(b$suite_links$from == "precip_monsoon" &
                                   b$suite_links$site == SITES[3]), ]
b$pooled$k[1] <- 3L; b$pooled$p[1] <- 0.125; b$pooled$p_holm[1] <- 0.125
RES_MOVED <- b
r <- run_gate(RES_BASE, save_candidate(b))
check(r$status == 0L && final_line(r) == "COVERAGE GATE: PASS" &&
        has(r, "5 site-pairings in both: n changed at 1, tier at 1, verdict at 1; 0 added, 1 removed.") &&
        has(r, "| temp -> greenup_doy (lag 0) | 3 -> 3 | 1 | 1 | 1 | 0 | 0 | apparent -> consistent 1 |") &&
        has(r, "| precip_monsoon -> mammal_cpue (lag 1) | 3 -> 2 | 0 | 0 | 0 | 0 | 1 | none |") &&
        has(r, "| temp -> greenup_doy (lag 0) | all | 3 -> 3 | 2 -> 3 | 0.5 -> 0.125 | 0.5 -> 0.125 | TRUE -> TRUE |") &&
        !has(r, "| precip_monsoon -> mammal_cpue (lag 1) | none |"),
      "result changes count n, tier and verdict moves and list pooled moves", final_line(r))

b <- RES_MOVED; b$pooled <- rbind(b$pooled, b$pooled[1, ])
r <- run_gate(RES_BASE, save_candidate(b))
check(r$status == 0L && final_line(r) == "COVERAGE GATE: PASS" &&
        has(r, "Pooled comparison unavailable: pooled repeats a (from, to, lag) row") &&
        has(r, "| temp -> greenup_doy (lag 0) | 3 -> 3 | 1 | 1 | 1 | 0 | 0 |"),
      "a broken pooled table leaves a pass a pass", final_line(r))
b <- blank_rows(b, "bird_index", 101L)
r <- run_gate(RES_BASE, save_candidate(b))
check(r$status == 1L && final_line(r) == "COVERAGE GATE: REFUSE (1 rule(s))" &&
        has(r, "Pooled comparison unavailable"),
      "a broken pooled table leaves a refusal a refusal", final_line(r))
b <- RES_MOVED; b$suite_links <- NULL
r <- run_gate(RES_BASE, save_candidate(b))
check(r$status == 0L && has(r, "No site-pairing comparison: no suite_links rows") &&
        has(r, "| temp -> greenup_doy (lag 0) | all |"),
      "a missing suite_links table is reported, not fatal", final_line(r))

# The Atlas's own tables (the committed family): a stated link names its driver,
# response and vote, and a pooled row is keyed on unit and class. The section must
# read them, and must still leave the gate's pass or refusal as it is.
FAMILY <- file.path(ROOT, "data", "cascade.rds")
fam <- readRDS(FAMILY)
r <- run_gate(FAMILY, FAMILY)
check(r$status == 0L && final_line(r) == "COVERAGE GATE: PASS" &&
        has(r, sprintf("%d site-pairings in both: n changed at 0, tier at 0, verdict at 0; 0 added, 0 removed.",
                       nrow(fam$suite_links))) &&
        has(r, "No site-pairing changed n, tier or verdict.") &&
        has(r, "No pooled result changed sites, k, p, p_holm or poolable."),
      "the committed family against itself passes and reports no change", final_line(r))
b <- fam
i <- which(b$suite_links$role == "lead" & b$suite_links$tier == "suggestive")[1]
j <- which(b$pooled$went > 0L)[1]
stopifnot(!is.na(i), !is.na(j))
moved_link <- sprintf("| %s -> %s (lag %s) |", b$suite_links$driver[i], b$suite_links$response[i],
                      b$suite_links$lag[i])
moved_pool <- sprintf("| %s (%s) -> %s (lag %s) | %s | %d -> %d | %d -> %d |", b$pooled$kind[j],
                      b$pooled$expected[j], b$pooled$response[j], b$pooled$lag[j], b$pooled$class[j],
                      b$pooled$sites_voting[j], b$pooled$sites_voting[j], b$pooled$went[j],
                      b$pooled$went[j] - 1L)
b$suite_links$tier[i] <- "no_clear_link"
b$pooled$went[j] <- b$pooled$went[j] - 1L
ATLAS_MOVED <- save_candidate(b)
r <- run_gate(FAMILY, ATLAS_MOVED)
check(r$status == 0L && final_line(r) == "COVERAGE GATE: PASS" &&
        has(r, sprintf("%d site-pairings in both: n changed at 0, tier at 1, verdict at 0; 0 added, 0 removed.",
                       nrow(fam$suite_links))) &&
        has(r, moved_link) && has(r, "suggestive -> no_clear_link 1") && has(r, moved_pool),
      "an Atlas lead's tier and a pooled row's went both reach the report", final_line(r))
b$annual$bird_index[which(is.finite(b$annual$bird_index))[seq_len(ceiling(0.2 * sum(is.finite(b$annual$bird_index))))]] <- NA_real_
r <- run_gate(FAMILY, save_candidate(b))
check(r$status == 1L && grepl("^COVERAGE GATE: REFUSE", final_line(r)) &&
        has(r, "suggestive -> no_clear_link 1") && has(r, moved_pool),
      "the same moves leave a coverage refusal a refusal", final_line(r))

# ---- summary is appended, never truncated --------------------------------------------------
summary_path <- file.path(WORK, "summary.md")
writeLines("prior step output", summary_path)
r1 <- run_gate(BASE, BASE, "--summary", summary_path)
r2 <- run_gate(BASE, BIRD_BACK, "--summary", summary_path)
s <- readLines(summary_path)
s_final <- grep("^COVERAGE GATE: ", s, value = TRUE)
check(r1$status == 0L && r2$status == 1L && s[[1]] == "prior step output" &&
        identical(s_final, c("COVERAGE GATE: PASS", "COVERAGE GATE: REFUSE (1 rule(s))")),
      "summary file is appended with PASS then REFUSE")

unlink(WORK, recursive = TRUE)
cat("\nAll coverage-regression gate tests passed.\n")
