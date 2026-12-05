#!/usr/bin/env Rscript

ledger_path <- "docs/driver-v2-compatibility.csv"
if (!file.exists(ledger_path))
  stop(sprintf("missing Driver v2 compatibility ledger: %s", ledger_path),
       call. = FALSE)

expected_columns <- c(
  "product", "system", "data_authority", "knowledge_authority",
  "audited_default_head", "current_driver_pin", "pin_state", "support_basis",
  "app_supported_sites", "app_supported_site_years",
  "app_supported_sites_n_ge_6_years", "direct_driver_calendar_sites",
  "direct_driver_calendar_site_years", "direct_driver_calendar_rate",
  "domain_proxy_site_years", "contract_disposition", "ecological_disposition",
  "vote_eligible", "next_action")

ledger <- read.csv(
  ledger_path, stringsAsFactors = FALSE, check.names = FALSE,
  colClasses = "character", na.strings = "UNMEASURED")
stopifnot(identical(names(ledger), expected_columns))

expected_products <- c(
  "mammal", "phenology", "plant_diversity", "vegetation", "ground_beetle",
  "mosquito", "birds", "water_chemistry", "inverts")
stopifnot(nrow(ledger) == length(expected_products),
          !anyDuplicated(ledger$product),
          setequal(ledger$product, expected_products))

is_sha <- function(x) !is.na(x) & grepl("^[0-9a-f]{40}$", x)
stopifnot(all(is_sha(ledger$data_authority)),
          all(is_sha(ledger$knowledge_authority)),
          all(is_sha(ledger$audited_default_head)))
ingested <- !ledger$current_driver_pin %in% "NOT_INGESTED"
stopifnot(all(is_sha(ledger$current_driver_pin[ingested])),
          all(ledger$current_driver_pin[!ingested] == "NOT_INGESTED"))

# The audited data authorities date from the October audit. Since the December
# rebuild the Atlas reads each app's own yearly feed at that app's current
# watched branch, so all seven pins have moved past the audited commits and
# every ingested row reads byte_stale until the audit is run again.
expected_pin_states <- c(byte_current = 0L, byte_stale = 7L, not_ingested = 2L)
observed_pin_states <- table(factor(ledger$pin_state,
                                   levels = names(expected_pin_states)))
stopifnot(identical(as.integer(observed_pin_states),
                    unname(expected_pin_states)),
          all(ledger$vote_eligible == "FALSE"))

driver <- readRDS("data/cascade.rds")
# Row counts of the family this ledger ships with. Weather is Daymet for every
# site and year (46 sites x 2013 to 2025), and the stated links come from the
# suite's table of drivers (84 rows, version 2026-12-1).
stopifnot(is.list(driver), is.data.frame(driver$annual),
          is.data.frame(driver$site_meta), is.data.frame(driver$suite_links),
          is.data.frame(driver$priors), is.data.frame(driver$pooled),
          is.data.frame(driver$cards),
          nrow(driver$annual) == 598L, nrow(driver$site_meta) == 46L,
          nrow(driver$suite_links) == 337L, nrow(driver$priors) == 84L,
          identical(driver$meta$priors_version, "2026-12-1"))

driver_name <- c(
  mammal = "mammal", phenology = "phe", plant_diversity = "plant",
  vegetation = "veg", ground_beetle = "beetle", mosquito = "mosq",
  birds = "bird")
source_products <- driver$meta$source_products
stopifnot(is.data.frame(source_products),
          all(c("product", "commit") %in% names(source_products)))
for (product in names(driver_name)) {
  row <- ledger[ledger$product == product, , drop = FALSE]
  pin <- source_products$commit[source_products$product == driver_name[[product]]]
  stopifnot(nrow(row) == 1L, length(pin) == 1L,
            identical(row$current_driver_pin[[1L]], pin[[1L]]))
}
stopifnot(all(ledger$current_driver_pin[
  ledger$product %in% c("water_chemistry", "inverts")] == "NOT_INGESTED"))

numeric_value <- function(product, column) {
  value <- ledger[ledger$product == product, column, drop = TRUE]
  if (length(value) != 1L || is.na(value)) return(NA_real_)
  suppressWarnings(as.numeric(value))
}
expect_number <- function(product, column, expected, tolerance = 0) {
  actual <- numeric_value(product, column)
  stopifnot(is.finite(actual), abs(actual - expected) <= tolerance)
}

expect_number("mammal", "app_supported_site_years", 410)
expect_number("mammal", "direct_driver_calendar_site_years", 410)
stopifnot(ledger$pin_state[ledger$product == "mammal"] == "byte_stale")

expect_number("phenology", "app_supported_site_years", 346)
expect_number("phenology", "direct_driver_calendar_site_years", 346)
expect_number("phenology", "app_supported_sites_n_ge_6_years", 39)

plant <- ledger[ledger$product == "plant_diversity", , drop = FALSE]
plant_measure_columns <- c(
  "app_supported_sites", "app_supported_site_years",
  "app_supported_sites_n_ge_6_years", "direct_driver_calendar_sites",
  "direct_driver_calendar_site_years", "direct_driver_calendar_rate",
  "domain_proxy_site_years")
stopifnot(all(is.na(plant[1L, plant_measure_columns])))

expect_number("vegetation", "app_supported_site_years", 156)
expect_number("vegetation", "direct_driver_calendar_site_years", 151)
expect_number("vegetation", "app_supported_sites_n_ge_6_years", 0)
expect_number("ground_beetle", "direct_driver_calendar_site_years", 388)
expect_number("mosquito", "direct_driver_calendar_site_years", 200)
expect_number("birds", "direct_driver_calendar_site_years", 381)

expect_number("water_chemistry", "direct_driver_calendar_site_years", 0)
expect_number("water_chemistry", "domain_proxy_site_years", 351)
expect_number("inverts", "direct_driver_calendar_site_years", 0)
expect_number("inverts", "domain_proxy_site_years", 307)

# Stated links, pinned on the family this ledger ships with. A change to any of
# these is a change to a sentence the page prints, so it needs a decision and a
# new pin, not a quiet pass.
links <- driver$suite_links
cards <- driver$cards
pooled <- driver$pooled
link_rows <- function(site, response)
  links[links$site == site & links$response == response, , drop = FALSE]
card_row <- function(site, response)
  cards[cards$site == site & cards$response == response, , drop = FALSE]

# Santa Rita is a monsoon desert. Its small mammals are expected to follow July
# to September rain the year before; no temperature window is stated for them.
srer <- link_rows("SRER", "mammal_cpue")
srer_lead <- srer[srer$role == "lead", , drop = FALSE]
stopifnot(nrow(srer_lead) == 1L,
          identical(srer_lead$setting, "monsoon_desert"),
          identical(srer_lead$driver, "precip_monsoon"),
          identical(srer_lead$label, "July to September rain"),
          identical(srer_lead$lag, 1L), identical(srer_lead$expected, "+"),
          !any(grepl("^temp", srer$driver)),
          identical(srer_lead$n, 8L), identical(srer_lead$tier, "suggestive"),
          isTRUE(all.equal(round(srer_lead$r, 2), 0.73)),
          # The yearly series is the Small Mammal app's own feed, so this sentence
          # is the one that app prints for the same link.
          identical(card_row("SRER", "mammal_cpue")$driver_line,
                    paste("Expected main driver: July to September rain, the year before.",
                          "Catch rate was higher the year after a wetter July to September,",
                          "r = +0.73 over 8 year-pairs, 2016 to 2024.")))

# Harvard Forest is a temperate forest. The table states no weather driver for
# its small mammals, and the card says so and says what it waits for.
harv <- link_rows("HARV", "mammal_cpue")
harv_card <- card_row("HARV", "mammal_cpue")
stopifnot(nrow(harv) == 1L, identical(harv$setting, "temperate_forest"),
          identical(harv$role, "none"), identical(harv$tier, "none"),
          is.na(harv$n), is.na(harv$r), is.na(harv$p), is.na(harv$vote),
          nrow(harv_card) == 1L, identical(harv_card$tier, "none"),
          grepl("^No weather driver is stated for small mammals here\\.",
                harv_card$driver_line),
          grepl("^Waiting for ", harv_card$caveat_line))

# No correlation appears anywhere under six year-pairs.
card_number <- grepl("r = |p = |P = |p under", paste(cards$driver_line, cards$caveat_line))
stopifnot(!any(!is.na(links$r) & (is.na(links$n) | links$n < 6L)),
          !any(!is.na(links$p) & (is.na(links$n) | links$n < 6L)),
          any(links$tier == "too_few"),
          !any(card_number & cards$tier %in% c("too_few", "none", "not_measured", "not_ready")))

# The count across sites. One stated link has five or more voting sites: green-up
# against pre-season temperature, at 22 of 24 sites, in a family of one. The
# number it replaces (15 of 18 with NEON tower annual temperature) is retired.
tested <- pooled[pooled$display == "tested", , drop = FALSE]
stopifnot(!any(c("from", "to", "k", "median_r", "p_fdr") %in% names(pooled)),
          nrow(tested) == 1L,
          identical(tested$unit, "greenup_doy|temperature|-|0"),
          identical(tested$class, "eligible"),
          identical(tested$sites_voting, 24L), identical(tested$went, 22L),
          all(pooled$family_size == 1L),
          isTRUE(all.equal(tested$p_sign, 301 / 2^24, tolerance = 1e-12)),
          isTRUE(all.equal(tested$p_holm, 301 / 2^24, tolerance = 1e-12)),
          identical(tested$voting_detrended, 24L), identical(tested$went_detrended, 22L),
          identical(tested$domains, 11L), identical(tested$domains_went, 10L),
          isTRUE(tested$holds), identical(tested$against_sites, "GRSM, NIWO"))

# Rows stated with low confidence are counted and never tested: no sign-test p
# and no corrected p. Their exploratory p lives in its own export-only column.
low <- pooled[pooled$class == "low_confidence", , drop = FALSE]
stopifnot(nrow(low) == 8L, all(low$display == "low_confidence"),
          all(is.na(low$p_sign)), all(is.na(low$p_holm)), !any(low$holds),
          all(is.na(pooled$p_exploratory[pooled$class != "low_confidence"])))

cat("OK: Driver v2 synthesis ledger, source pins, measured support, stated-link pins and the count across sites passed.\n")
