# Build, test, and handoff record

Last updated: 2026-12-15

This is the durable operating record for the NEON Driver Cascade repository. Read
the whole document before doing work. Keep it factual and current so a new session
can continue safely without relying on chat history.

## 2026-12-15 [Claude]: the family of the nine apps' 15 December merges (branch `feat/family-2026-12-15`)

- **Build.** Run 49720762764, siblings current, after the Ground Beetle data refresh (its pull request 49)
  and Small Mammal 120 merged. Neither moves a result here.
- **Layer.** `R/climate.R` and `scripts/test_climate.R` are the suite copies of 2026-12-15, and the page's
  own `climate_nbsp()` in `R/cascade_helpers.R` follows. No number changes for it.
- **Jornada plants.** The Plant Diversity feed moved both monsoon-desert sites to the late-summer survey
  (its pull request 42). JORN species per quadrat goes from October to March rain, n 9, r +0.74, p 0.028,
  suggestive, to July to September rain, n 8, r +0.37, p 0.355, no clear link. JORN introduced cover now
  states no driver. SRER species gains 2024: n 9, r +0.78, p 0.013 (0.023 with both drivers).
- **Small mammals.** The month rule of 9 December reaches the Atlas: CPER 11 to 10 pairs, TEAK 3 to 2,
  small moves in r and p elsewhere, no tier changes.
- **Beetles and mosquitoes.** Six partial beetle years leave the tests (351 to 345). No stated result moves.
- **Tiers over the 368 cells:** suggestive 22 to 21, none stated 226 to 227, the rest as they were. Aquatic
  cards are unchanged. Coverage gate: pass, no override used.
- **Pins changed with a reason:** the JORN and SRER plant checks in `test_helpers.R`, `smoke_app.R` and
  `test_suite_synthesis.R`, and the low-confidence pooled rows there (8 to 7: JORN introduced cover).

## 2026-12-15 [Claude]: a refresh no longer fails when an app has merged (branch `fix/refresh-source-pins`)

The scheduled refresh 48979266913 (2026-12-12) failed in `validate-artifacts`, and issue 94 opened.
The build and the coverage gate had passed. `scripts/test_suite_synthesis.R` compared each product's
commit in the new bundle with `current_driver_pin` in `docs/driver-v2-compatibility.csv`, a hand-kept
second copy that no refresh step updates, so any merge in an app repo broke the next refresh.

- **The copy is gone.** The ledger has no `current_driver_pin` column. The bundle's own
  `meta$source_products` is the one record of the commits read. The test still requires all nine
  products, one 40-character commit each, and a `pin_state` that agrees with the bundle.
- **Nothing else is looser.** The coverage gate, the source lock, the stated-link pins, the row counts
  and the review branch are as they were. A refresh that changes a pinned sentence still stops, on
  purpose: that needs a decision and a new pin.
- **The preview runs the same test.** `regenerate-artifacts.yml` did not, which is why the preview of
  9 December (run 48407389054) passed and the refresh failed. It runs after the upload.
- **Proof.** On that preview's family the old test stops at the pin comparison, the error of the failed
  run, and the new test passes. It passes on the committed family too. No deploy file changed.

## 2026-12-09 [Claude]: the timeline by keyboard, each year's feed note in the exports, the shared dialog block (branch `a11y/timeline-keyboard`)

2026-12-09, a bounded worker for the lead, on `a11y/timeline-keyboard` from `master` `cae92f4`. Draft
pull request; nothing merged; this session dispatched no workflow. The pins and
`data/coverage-overrides.tsv` (md5 `daf76717b3f4ab911e33fd1ddb41f7b6`) are untouched. No build input
changed and the bundle and the codebook do not change, so the `pinned` run should change
`manifest.json` only.
The `pinned` run 48399172560 on `5993b3f` (2026-12-09) did exactly that: `cascade.rds`,
`search_index.rds`, `cascade_meta.rds` and the codebook came back byte for byte, and its
`manifest.json` (sha256 `61e10fab…206f`) adds `www/dialog-focus.js` and new checksums for
`global.R`, `server.R`, `ui.R`, `www/cascade.css` and `www/cascade.js`. That manifest is promoted here.

- **The timeline by keyboard.** A native select above the timeline (`output$ladderPicker`,
  `#ladderPick`, "Keyboard alternative: open the card for a series and year") lists every card the
  chart holds after the prompt "Choose a series and year…" (value ""): one `<optgroup>` per series in
  the chart's order, years in order, a thin year as "<year>, thin year". One reactive, `ladder_model()`,
  builds the series and the cards for the chart and the picker. A choice opens the card a tap opens and
  focus stays on the picker (an arrow key on a closed select changes its value on some systems); the
  card's text goes to a polite live region below the picker (`#ladderPickLive`, `role="status"`, in
  `ui.R`, outside the picker's output: Shiny 1.14 makes every output container a polite live region,
  and one should not sit inside another), and the card is the next Tab stop after the picker, then its
  close button (nothing focusable sits between). Escape on the card or on the picker closes the card
  and returns the picker to its prompt. A tapped card works as before: closing it puts focus on the
  picker. The 4,566 cards at 46 sites (4,284 plotted, 282 thin) are byte-identical to `cae92f4`.
- **The One link year picker** (`#scatterYearPick`) moved focus to the year detail on every change on
  `cae92f4`; now focus stays on it. The server draws the picker again when the year changes, so
  `www/cascade.js` puts focus on the new picker when the old one had it. The detail is read out from
  its output, which Shiny makes a polite live region (as on `cae92f4`). Like the timeline's picker it
  now holds one card: a new year closes the card it opened before, and the prompt closes it (on
  `cae92f4` cards piled up, and the prompt left the last one open). Escape on the picker clears the
  year, its detail and its card. A click on a scatter point still moves focus to the detail. From the
  picker, Tab reaches the detail's "Close year detail" link, then "Expand card" and the year-pairs
  download; the card sits in the scatter above, one Shift+Tab back (its close button, then the card).
- **Each year's feed note in the exports** (the lead's D1). `feed_note` on the year-pairs CSV and on
  the unusual-year rows of the per-flag QC CSV; `feed_notes` as the last column of the site's annual
  CSV and of the report CSV's annual signals: `<column>: <note>` in codebook order, joined with " | ",
  a thin year's reason included (its value is blank there), empty when no app wrote one. Each file's
  header says what the column is. The QC report's own `note`, the PDF, the bundle and the codebook are
  unchanged. Measured: SRER year-pairs 14 of 47 rows noted, BARR 2 of 15; ABBY unusual-year rows 1 of
  2; JERC 2016 tree growth (148 characters) comes back whole; SJER 2023 splits into 8 notes, not the
  10 the brief named: the other two are on `mammal_cpue_pooled` and `mosq_activity_pooled`, the same
  words as the `mammal_cpue` and `mosq_activity` notes carried, and a pooled series has no column in
  these exports (157 pooled notes in all, 25 worded differently, 24 of them thin). None of the 2,164
  notes holds " | ".
- **The shared dialog block** `www/dialog-focus.js`, version 4 (md5 `8f62d373fa194fc91c31a124a2ef33ed`,
  3,865 bytes), loads from `ui.R` after `cascade.js`, deferred; the smoke pins its md5. The help dialog
  returns focus to "How to read this" after Escape and after "Got it", and the next Tab reaches the
  report download (on `cae92f4`, `<body>` and then the skip link). Check 5b: none (the Atlas has one
  dialog, so no chain). Check 5c, once: focus on `#help`, a bare jQuery show and shown, blur, hide and
  hidden: `<body>` keeps focus 120 ms later. Check 5d: none (the one `showModal()` answers
  `input$help`, the "How to read this" button; a chart mark opens a pinned card or the year detail,
  never a dialog). `ci/phone.mjs` is the suite template version 2 (md5
  `e36cabf38645d40ddc859727a9320336`).
- **How to run the browser checks** (Playwright and Chromium on your own machine; no workflow installs a
  browser): `NODE_PATH="$(npm root -g)" node ci/phone.mjs` (the suite template; `DIALOG_OPENERS="#help"`
  in `ci/app.conf`) and `NODE_PATH="$(npm root -g)" node ci/browser.mjs` (the Atlas's own: the
  timeline picker, the One link picker and the exports, 27 checks). Each starts a fresh copy of the app
  from the checkout, which boots only when `manifest.json` matches the files: after the `pinned` run's
  manifest is in, or in a scratch copy with its manifest rewritten. On such a copy of this branch,
  `ci/phone.mjs` printed "phone ok: ?site=HARV, then KONZ through the picker, at 390 px; the band named
  KONZ 349 ms after Explore; focus went back to #help after Escape and Close at 1440 px and to #help at
  390 px; no update refused" and `ci/browser.mjs` "browser ok: 27 checks".
- **Checks that fail on the old code.** The smoke against `cae92f4`'s app stops at the dialog block
  guard; against `20640e2` (version 3 of the block) and `d2d7ff7` (version 1) at the same guard, and
  against `d2d7ff7` with the guard set to
  version 1, at "the timeline has no polite live region of its own to read out the card its picker
  opens". The four export note checks, run one by one against `cae92f4`, all fail; the " | " guard
  fails on a planted note. `ci/browser.mjs` fails 12 of 13 against `cae92f4` (only "no console
  errors" passes; the 375 px part stops at the missing picker) and 17 of 24 against `d2d7ff7` (focus
  moved into the card, no live region, the One link picker moved focus and piled up cards, no
  `feed_note` or `feed_notes`).
- **Open items:** SJER 2023 has 8 notes in `feed_notes`, not 10 (above; the lead decides); ArrowDown
  and Enter cannot open a native select in headless Chromium on macOS, so choices were made by
  type-ahead and `selectOption()`; no screen reader was run.

## 2026-12-06 [Claude]: ground beetles from the Ground Beetle app's feed, and the gate's result section (branch `feed/ground-beetle`)

2026-12-06 15:00 MST, a bounded worker for the lead, on `feed/ground-beetle` from `master` `c28928f`
(PR #91 merged at 21:02 UTC). Draft pull request #92; nothing merged; this session dispatched no
workflow. Option C of the 2026-12-06 dry run: ground beetles only. Green-up, `ann_phe` and the
phenology seal jobs are untouched. The overrides file (md5 `daf76717b3f4ab911e33fd1ddb41f7b6`) and its
approval columns were not touched, and no artifact byte is committed: the family is regenerated on
the runner once the Ground Beetle fix for DSNY 2013 and OSBS 2013 is on that app's `main`. Updated
15:30 MST: that fix merged as Ground Beetle `5a85175` (PR #41), and the lead holds the regeneration
for a second Ground Beetle PR (a note for NEON's 2023 plot cut). Updated about 16:50 MST: that PR
merged as Ground Beetle `dbd07ce` (PR #42), the lead dispatched `current` (run 47714264505 on
`4e34364`), and the runner's family is promoted as `2b9dabc` (the promotion block below). Updated
17:18 MST: three additions the lead asked for before the `pinned` run (the block after the
promotion), and findings left for the lead.

- **Commits.**
  - `cb40afe`: `scripts/check_coverage_regression.R`'s result section reads the Atlas's own tables. A
    stated link is driver -> response at its lag, keyed on site, response, driver and lag, with the
    vote as its verdict; a pooled row is keyed on unit and class, with sites voting, went, `p_sign`,
    `p_holm` and `holds`. Before, it keyed on columns the Atlas never had, so every real run printed
    "No site-pairing comparison". The section still never changes the exit status.
  - `fa7aa8b`: `beetle` (`DP1.10022.001`) joins `CASCADE_FEED_PRODUCTS`. The two registry rows carry
    the specialist's signed mapping (`BEETLE-FEED-SIGNOFF-2026-12-06.md`): `beetle_activity` on the
    ladder and tested, unit "beetles caught per 100 trap-nights", higher is "more beetles caught per
    trap-night"; `beetle_richness_rare` read as `beetle_richness`, off the ladder and untested, unit
    "expected species in 50 beetles named to species", higher is "more species among 50 beetles". The
    activity reason line is the signed one. `ann_beetle`, `CASCADE_BEETLE_REQUIRED` and the two
    catch-event support columns are gone; every measure is ready; the unusual-year screen reads
    `beetle_activity_effort`; the input kind is `feed`. `beetle_richness_blank_line()` in
    `R/cascade_helpers.R` reads the feed's own notes, and the This site annual CSV prints its line in
    the header at a site whose rarefied richness is blank in every year (GUAN).
  - `3c64fed`: About, codebook notes, comments, README, METHODS (a dated section "The ground beetle
    feed 2026-12-06"; the history rows stay as they were) and DEPLOY. The tally numbers wait for the
    runner's family.
  - `4c5c06e`: the ledger's `ground_beetle` next action says the Atlas reads the feed since PR #92.
  - `1c40f54` (after the lead's review): two About sentences named holds the family does not contain.
    The QC popover's ", and some yearly numbers are held as not ready" is gone, and the codebook's
    plant line (`server.R`, was "held as not ready until the app states the month its survey falls
    in") now says the expected main driver for the plant rows follows the month of each site's
    survey, which the feed states. `global.R`'s unused texts are left alone (lead).
  - `a48e49f`: the playbook's "Derived apps (the Atlas)" describes the yearly feed and states the rule
    the lead asked for: a zero in a feed rests on a recorded outcome, never on absent rows; otherwise
    the year has no value, is thin and carries a note. The playbook described no feed contract before
    this. L16 home checks pass (line 1 version line, the seven stale strings absent; run with the
    lint's own constants from TG-Data-Apps `origin/main` `9f5614f`). LESSONS: the beetle zero line now
    says the gate covers ground beetles only, and two lines are added.
  - `00e18ed` (the lead's second message): the One link year detail prints a tested year's feed note
    (below).
  - `2b9dabc`: the runner's five files from run 47714264505 and the ledger's two moved pins (parent
    `4e34364`). `7dc8aac`: the six README screenshots the family moved and two alt texts. `f35e6bb`:
    METHODS from the promoted family. Then this record and the learning loop.
  - `7872a24`, `8175a36`, `55fa348` (the lead's message after the promotion): the note check's cases,
    README line 110 and the timeline pin card's note (below). Then this record, the learning loop and
    LESSONS.
- **Lead's decisions (2026-12-06, on the PR):** the ledger counts stay and only `next_action` moves;
  DEPLOY is fine; the promotion list stands; the About sentence is fixed here (above); no zero test
  beyond beetles. NEON's 2023 cut is resolved at promotion: rerun JORN and SRER with 2023 left out,
  record n, r, p and tier beside the with-2023 result with each site's kept-plot ratio (Ground Beetle
  `data/precomputed.rds`) here, in METHODS where the beetle measure is described, and as a dated
  addition to the wave 2 Ground Beetle row in the learning loop (the original hold text stays); if
  either site changes tier, stop and report before promoting. The lead dispatches `current` only
  after a second Ground Beetle PR (a note naming the cut on every 2023 row of both signals; value,
  effort and thin unchanged) merges.
- **Checks added, each shown to fail first.**
  - `scripts/test_coverage_regression.R`: the committed family against itself passes and the section
    reports no change; one lead's tier and one pooled row's `went`, changed in a copy, both reach the
    report; the same moves leave a coverage refusal a refusal. With master's gate script all three
    fail: its section finds none of the columns it keys on and reports no comparison, whether the
    gate passes or refuses.
  - `scripts/test_helpers.R` "no tested ground-beetle activity value is zero" fails on a family built
    from the unfixed `88c1f97` feed ("353 tested site-years at 46 sites, the lowest 0 per 100
    trap-nights"), so `rebuild_all.R` stops at stage 4 on that feed. The synthetic hold test (a hold the
    test makes at SRER) fails when the `not_ready` branch of `cascade_site_stated_links()` is switched
    off. On master's tree the new file fails 8 checks, then stops at the missing GUAN helper.
  - `scripts/smoke_app.R` "About names no hold the family does not contain": every clause on the About
    tab (the QC card with its popover, the About panel, the codebook) that says something is "held as
    not ready" must name only measures whose cards are `not_ready`, and a clause naming no measure
    needs at least one such card. On the unfixed text with this branch's family it fails on both
    sentences ("cards held as not ready: none"); on master's tree and family it fails on the plant
    sentence ("cards held as not ready: beetle_activity"); after `1c40f54` it passes ("0 clause(s)
    name a hold") and the smoke ends "APP BOOT SMOKE PASSED".
- **The fixed form of DSNY 2013 and OSBS 2013** (the lead's question), simulated in a scratch Ground
  Beetle commit on `88c1f97` (`c838758`, never pushed): value NA, thin TRUE, effort kept (3654 and 2506
  trap-nights), note "No sampled plot-bout holds a carabid record, so a zero is not confirmed; no
  rate". `cascade_feed_problems()` accepts it; it refuses only NA with thin FALSE, NA with an empty
  note, or a negative or non-finite effort. No site holds drawn years without a tested one, so none
  reads "The Atlas holds no yearly value". The merged fix (Ground Beetle `5a85175`, PR #41) matches the
  simulation on all 786 rows in value, effort, thin and both units, and in every attribute but the
  `thin_rule` text; the note differs on 4 rows (DSNY 2013 now reads "No ground beetle record in any
  trap this year, and the data cannot tell traps that caught none from samples never sorted, so this
  year has no rate; 1 plot-bout with traps open more than 21 days left out"). It holds no tested zero.
- **Measured on scratch builds** (macOS arm64, R 4.5.2; siblings at master's family commits with the
  simulated fix; not canonical bytes):
  - Beetle activity: 385 tested site-years on master (the Atlas's own catch-event rate), 351 at 46
    sites from the feed; 37 thin, 33 drawn hollow and 4 without a value (DSNY 2013, OSBS 2013, TALL
    2020, YELL 2022); no tested zero (lowest 0.0366).
  - JORN: July to September rain, same year, 8 year-pairs 2015 to 2023, r = -0.19, p = 0.648, no clear
    link. SRER: the same driver, 7 year-pairs 2016 to 2023, r = -0.22, p = 0.588, no clear link. The
    Ground Beetle app's own test on the same feed (`clim_test` in its `server.R`, its
    `data/climate.rds` md5 `7996ccc3…` equal to the Atlas's) gives the same driver, lag, n, r, p, tier
    and years at both sites.
  - Rarefied richness: 329 site-years at 45 sites. GUAN's annual CSV carries "# beetle_richness is
    blank in every year at this site. Too few ground beetles were caught to compare species: at most
    16 named to species in a year, and the measure needs 50."; SRER and JORN carry no such line.
  - Grid: beetle activity reads no clear link at 2 sites (not ready on master) and none at 44. Empty
    cells: none 226, too few 14, not measured 5, not ready 0, not tested 14. Green-up 22 of 24.
  - Coverage gate against master's family with the committed overrides: `COVERAGE GATE: PASS`. Beetle
    385 -> 351, a drop within tolerance; every other signal unchanged. Result section: 2 tier moves
    (July to September rain -> beetle activity, not ready -> no clear link) and the pooled
    low-confidence beetle row from 0 to 2 sites voting, 0 went. All six override rows read unused or
    STALE, bypassing nothing.
- **Ledger counts not changed.** `scripts/audit_suite_compatibility.R ground_beetle` reads the site
  bundles at the row's data authority `a615d6c` and still prints 46 sites, 388 site-years, 43 at six or
  more years, 46 and 388 on the Driver calendar, rate 1. The feed file is not in that commit (it first
  appears in December), so these counts cannot be measured from the feed without a new audit
  authority. From the feed (`88c1f97` and the simulated fix agree): 391 site-years with positive
  trap-nights at 47 sites, 43 sites with six or more; at the Atlas's 46 sites 386 (rate 0.987212). PUUM
  (2019 to 2023) is outside the Atlas's roster; TALL 2020 and YELL 2022 have no usable trap-nights.
- **Without 2023, an early read** (the Atlas's own `cascade_site_stated_links()` on the scratch family,
  whose beetle values equal `5a85175`'s; the with-2023 rerun equals the built lead rows exactly). JORN:
  with 2023, 8 year-pairs 2015 to 2023, r = -0.19, p = 0.648, no clear link, vote -1; without, 7
  year-pairs 2015 to 2022, r = 0.15, p = 0.756, no clear link, vote 1. SRER: with, 7 year-pairs 2016 to
  2023, r = -0.22, p = 0.588, no clear link, vote -1; without, 6 year-pairs 2016 to 2022, r = -0.11,
  p = 0.700, no clear link, vote -1. Neither tier moves; JORN's direction flips, so the pooled
  low-confidence beetle row would read 1 of 2 in place of 0 of 2 without 2023. Kept-plot ratio
  (`site_index$kept_ratio` in `5a85175`'s `data/precomputed.rds`: over 2017 to 2022, the rate on the 6
  plots NEON kept for 2023 divided by the rate on every plot sampled): JORN 1.087, SRER 0.971, both
  inside the app's 0.8 to 1.25 band, where the app shows no kept-plot note. To be rerun on the
  runner's family at promotion.
- **Tested zeros in every feed (read-only, for the specialists).** Every row of the family's
  `annual_long` and `aquatic_long` with thin FALSE and value exactly 0, the seven other feeds at the
  commits the source lock records (each equal to its app's current head) and beetles at `5a85175`: 115
  rows, the same 115 as in the eight feed files, so none lies outside the family's scope.
  - Small mammals: `mammal_cpue` LAJA 2016, 0 over 4,266.5 trap-nights. LAJA has one trapped year, so
    the month-adjusted index is 0 by its definition (each month's mean is that year); the pooled rate is
    11.41 per 100 trap-nights. Never tested (one year).
  - Mosquitoes: `mosq_activity_night` BARR 2021 (the tested response), 0 over an effort of 17.23 in
    units of 24 trap-hours, and `mosq_activity_pooled` BARR 2021, 0 over 25.76. Both rest on a recorded
    outcome: the Mosquito bundle (`b146bd9`) holds 52 sampled trap records at BARR in 2021, each with
    `targetTaxaPresent` "N", and no catch row. `mosq_culex_share` 0 in 48 site-years at 13 sites
    (BARR, BART, BONA, DEJU, HARV, HEAL, NIWO, RMNP, STEI, STER, TEAK, TOOL, WREF), effort 16.9 to 150.6
    in the same unit, a share of a positive catch.
  - Plants: `plant_intro_pct` 0 in 61 site-years at 9 sites (BARR, BART, BONA, DEJU, HEAL, JORN, NIWO,
    OSBS, TOOL), 78 to 264 quadrat-visits, each with the feed's plot and bout note; a share of surveyed
    cover.
  - Trees: `veg_dbh_increment` 0 cm per year at HARV 2022 (264 stems), RMNP 2019 (181) and SJER 2023
    (46), the median of plot medians of remeasured stems; context only, not tested.
  - Birds, ground beetles, water chemistry and invertebrates: none. The full list with units and notes
    is a scratch file, not committed.
- **A feed note on a row that is not thin showed nowhere on the page before `00e18ed`.** The timeline
  pin card ("Why thin", `server.R` near 515), the One link scatter pin card ("In this test", near 730)
  and the year detail's `sd-thin` line print a feed note only for a thin year; tested pin cards and
  every export carry none (no download writes `annual_long`, `aquatic_long` or the thin pairs, and the
  year-pairs table has no note column). Still so for the pin cards and the exports.
- **`00e18ed` (the lead's second message): the year detail prints a tested year's feed note.**
  `feed_note_line()` in `server.R` reads the site, measure and year from `ANNUAL_LONG` at render (no
  rebuild) and `output$scatterDetail` prints one `sd-note` line, "Note from the <app> app: <note>",
  with the app's `SUITE_APPS` name, the note as the feed gives it (escaped, through `climate_nbsp()`).
  A thin year keeps its note in the `sd-thin` line only. Every feed product; `www/cascade.css` styles
  `.sd-note` as `.sd-thin`.
  - Count first (the scratch family with beetles from `5a85175`; the second Ground Beetle PR's 2023
    notes are not in it): rows that are not thin and carry a note, of the not-thin rows, per measure
    the year detail can show: `mammal_cpue` 46 of 364, `mosq_activity` (night) 20 of 366,
    `plant_richness_m2` 376 of 376, `plant_intro_pct` 376 of 376, `bird_index` 0 of 380,
    `beetle_activity` 42 of 351. Tree growth (136 of 136) has no scatter: it is not tested.
  - Read as they appear: BART 2015 "Diversity grids 1 night from 2015" and CLBJ 2023 "4 bouts a year
    from 2023" (Small Mammals); BARR 2019 "7 of 20 positive samples have no species identification in
    this release, so species counts for this year are low" (Mosquito Pulse; the longest line, 148
    characters with the lead-in); ABBY 2017 "33 plots; bout 1." and CPER 2013 "58 plots; bout 1 only
    (NEON surveys this site twice in some years)." (Plant Diversity); BONA 2022 "10 plot-bouts with
    traps open more than 21 days left out" and DSNY 2017 "1 plot-bout with traps open more than 21 days
    left out" (Ground Beetles). None judged to read badly. The Mosquito note is the caveat that app
    shows on its own yearly activity chart (an asterisk over the bar, the sentence on hover;
    `server.R` in `b146bd9`), and its activity rate counts only intervals whose catch is resolved, so
    a year with many known positives awaiting identification reads low. The Small Mammal notes are
    terse design marks, and the plant note is on every plant year. The longest word is 14 characters
    ("identification"), so every note wraps.
  - The check: `scripts/smoke_app.R` takes one tested year with a note for each product that has one,
    a thin year with a note and a year without one. On the old detail (`8c9ed4f`'s `server.R`, this
    family) it fails: "CLBJ mammal_cpue 2023: the year detail does not print the feed's note once as
    "Note from the Small Mammals app: 4 bouts a year from 2023"". On `00e18ed` it passes: small mammals
    CLBJ 2023, mosquitoes BARR 2019, plants CLBJ 2016; the thin BART 2020 mosquito year keeps its note
    in the thin line once; JORN 2015 beetles print no note; "APP BOOT SMOKE PASSED". No tested beetle
    year at JORN or SRER (the two sites with a beetle lead) carries a note yet, so beetles join the
    check when the second Ground Beetle PR's 2023 notes arrive.
  - Keyboard and phone (the staged app, Playwright Chromium, no NEON token): at BARR mosquito activity,
    the year picker reached by focus, the type-ahead key "2" moving a year at a time, the page moving
    focus to the year detail after each pick and Shift+Tab returning to the picker. 2018 prints no note
    line; 2019 prints "Note from the Mosquito Pulse app: ..." on one line at 1440 px and four at 375 px,
    inside the panel, which is `aria-live`. Sweep from 320 to 440 px at both years: 363 statistics read
    in the detail and the card each time, none split by a line break; no width with sideways scroll or
    panel overflow; no console error at either width.
  - Aquatic: `output$aquaticPanel` is cards with a `note_line`, with no year detail and no scatter, so
    it is not the same function; listed and left.
- **Promotion, changed by the lead:** METHODS states the without-2023 result exactly as measured on
  the runner's family, plainly, including that JORN's r turns from negative to positive and that the
  pooled low-confidence beetle row would read 1 of 2 instead of 0 of 2. The LAJA small-mammal case is
  a new learning-loop row, an open question for the small-mammal specialist; nothing is changed for it.
- **Promotion (2026-12-06, about 16:50 MST).** The lead dispatched `siblings: current` on `4e34364`
  after Ground Beetle PR #42 merged as `dbd07ce` (the 2023 and 2018 notes; measured here, 178 note
  cells differ from `5a85175`, and value, effort, thin, units and every attribute are identical).
  This session dispatched nothing.
  - **Run 47714264505:** success, all 13 steps, 23:07:25 to 23:11:23 UTC. Its fetch step, the
    bundle's `meta$source_products` and `workflow_guard.R source-lock` (9 lines) name the same
    commits: mammal `2ebff84`, plant `3f1ba0c`, veg `1c1bf8b`, bird `4df35bd`, phe `432716d`, mosq
    `b146bd9`, beetle `dbd07ce`, water `7094030`, inv `f478ee0`. The beetle feed md5 the bundle
    records (`593ff607…`) is `dbd07ce`'s `data/annual_signals.rds`.
  - **Receipt:** artifact 16014254504, `cascade-regenerated-current-4e3436429b1a18e0df9ece053fb7b17887a3d2e2`,
    278,457 bytes, zip SHA-256 `f5ceae8b…6f1f` equal to the API digest; `shasum -a 256 -c` on the
    artifact's receipt reads OK for all five files in the download and in this tree. Promoted by
    explicit path as `2b9dabc` (parent `4e34364`). The ledger's `current_driver_pin` now equals the
    bundle's nine commits; two cells moved (phenology `5e4d0b3` to `432716d`, ground beetle `88c1f97`
    to `dbd07ce`); `pin_state` stays `byte_stale`; no other cell, and no approval column, moved.
  - **Against master's family (`c28928f`), tolerance 0:** 1,716 differences, 1,691 on beetle rows or
    columns and 25 others, all provenance or tallies the beetle leads feed. Beetle: `annual`
    `beetle_activity` (384 cells) and `beetle_richness` (385), the catch-event support columns
    `beetle_total_catch` and `beetle_catch_event_trap_nights` replaced by `beetle_activity_effort`
    and `beetle_richness_effort`, with the two codebook rows (both files); `signals` (11 cells:
    label, units, higher-is, source "feed", feed and effort units); codebook `unit`, `label`,
    `higher_is`, `na_meaning`, `n_gate` for the two signals; `annual_long` gains 776 beetle rows (388
    per signal; the feed's notes). The two leads (JORN and SRER, July to September rain, lag 0):
    `suite_links` r, p, p_adj, lo, hi, r_detrended, tier, vote, vote_detrended, and `ready` TRUE on
    all 46 beetle rows; `link_pairs` gains 15 year-pairs (8 at JORN, 7 at SRER); `cards` tier,
    caveat and confidence lines; grid state, direction, r and p. Tallies: the pooled low-confidence
    beetle row (sites voting 0 to 2, against 0 to 2, went 0, detrended 2 voting and 1 went, 1
    domain, "Monsoon desert 0 of 2"); `response_summary` (sites_six 0 to 2, against 0 to 2,
    not_ready 2 to 0); `link_catalog` sites voting 0 to 2; `site_strength` JORN (other way 1 to 2,
    no clear link 4 to 5, not ready 1 to 0) and SRER (0 to 1, 1 to 2, 1 to 0). Provenance: 11 `meta`
    keys, `search_index` built time and source md5, 6 `cascade_meta` attributes. Nothing else moved:
    no float noise (runner against runner), `cascade_meta` content identical (green-up 22 of 24,
    with 2020 left out 22 of 24, with 2020 and 2021 left out 16 of 19), `priors`, `settings`,
    `link_thin_pairs`, the aquatic tables and `site_meta` identical. Against this session's scratch
    family the beetle values, tests and tallies are identical; the notes differ on 180 cells (the
    2018 and 2023 notes and the merged DSNY and OSBS 2013 wording) and the codebook's `na_meaning`
    on the feed's thin rule.
  - **Coverage gate on the runner:** `COVERAGE GATE: PASS`; beetle 385 -> 351 site-years "drop within
    tolerance", every other signal unchanged; the six override rows read unused (3) or STALE (3),
    bypassing nothing; no row added (md5 `daf76717…`). Result section, as printed: "381 site-pairings
    in both: n changed at 0, tier at 2, verdict at 2; 0 added, 0 removed."; "| precip_monsoon ->
    beetle_activity (lag 0) | 2 -> 2 | 0 | 2 | 2 | 0 | 0 | not_ready -> no_clear_link 2 |"; pooled
    "| water (+) -> beetle_activity (lag 0) | low_confidence | 0 -> 2 | 0 -> 0 | NA -> NA | NA -> NA |
    FALSE -> FALSE |".
  - **JORN and SRER against the Ground Beetle app** (`clim_test` in its `server.R` at `dbd07ce`, its
    `data/climate.rds` md5 `7996ccc3…` equal to the Atlas's): identical in driver, lag, n, r, p,
    tier, first and last year, and the year sets (JORN 2015 to 2023 without 2020, 8; SRER 2016 to
    2023 without 2020, 7). The runner's family holds 351 tested beetle site-years at 46 sites, 37
    thin (33 drawn, 4 without a value), lowest 0.0366, no zero; rarefied richness 329 at 45 sites.
  - **Without 2023, on the runner's family** (the Atlas's own `cascade_site_stated_links()` with the
    2023 value set aside; the rerun with 2023 equals the built lead rows exactly): JORN with 2023, 8
    year-pairs 2015 to 2023, r = -0.19, p = 0.648, no clear link, vote -1; without, 7 year-pairs 2015
    to 2022, r = 0.15, p = 0.756, no clear link, vote 1. SRER with 2023, 7 year-pairs 2016 to 2023,
    r = -0.22, p = 0.588, no clear link, vote -1; without, 6 year-pairs 2016 to 2022, r = -0.11,
    p = 0.700, no clear link, vote -1. Neither tier moves, so the promotion went ahead. JORN's sign
    flips, so the pooled low-confidence beetle row would read 1 of 2 in place of 0 of 2. Kept-plot
    ratio (`site_index$kept_ratio` in `dbd07ce`'s `data/precomputed.rds`, over 2017 to 2022): JORN
    1.087, SRER 0.971, inside the app's 0.8 to 1.25 band (`KEPT_RATIO_BAND`). Recorded in METHODS
    and as a dated addition to the wave 2 Ground Beetle row of the learning loop.
  - **The note line with beetles.** Not-thin beetle activity rows with a note: 112 of 351 (42 before
    the 2018 and 2023 notes). The year detail can show a beetle note only at JORN and SRER, the two
    sites with a beetle lead: 2018 "3 traps per plot from 2018" and 2023 "6 plots per site from
    2023" at both, no joined note. The runner's smoke log reads one beetle case, "beetle JORN
    beetle_activity 2018": the check takes each product's first noted tested year, so no 2023 row is
    in the log (reported to the lead; the check is unchanged). A scratch copy of the check with every
    noted beetle year as a case (not committed) prints "Note from the Ground Beetles app: 6 plots per
    site from 2023" at JORN 2023 and SRER 2023 and the 2018 line at both. In Chromium on the
    promoted stage, reached by the keyboard: at JORN and SRER, 2017 prints no note, 2018 and 2023
    print the note on one line at 1440 px and two at 375 and 320 px, inside the panel; the 320 to
    440 px sweep reads 242 statistics, none split, with no sideways scroll, no panel overflow and no
    console error. The longest note line the year detail can print is Mosquito Pulse BART 2021 (148
    characters, four lines at 320 px); the longest joined one is Small Mammals CPER 2023 ("4 bouts a
    year from 2023; 6 grids from 2023", three lines at 320 px). The kept-plot notes (BARR, MOAB,
    ORNL, PUUM, RMNP; up to 115 characters) never reach the year detail: none of those sites has a
    beetle lead, and PUUM is outside the Atlas.
  - **Screenshots.** The render script reproduces master's nine JPEGs byte for byte from master's
    tree; from the promoted stage six differ and are replaced (`7dc8aac`): the hero and the site
    panel (the data-through line no longer says the release is unrecorded for ground beetles), the
    measures table (ground beetles no clear link, r = −0.22, p = 0.59, in the other direction), the
    timeline (the feed's beetle line), All sites (the beetle row 0 of 2; 109, 87, 82) and About (four
    flags; the not-ready flag gone). One link, the every-site grid and the phone screen are byte
    identical. Alt texts changed for the measures and About shots only. README line 110 still lists
    "stated drivers whose yearly number is not ready" among the flag kinds; body text, left for the
    lead.
  - **METHODS (`f35e6bb`):** the beetle section's result with and without 2023 as above; the count
    across sites from this family (109 leads with six or more year-pairs, 22 suggestive, 87 no clear
    link, 27 moderate or strong with 8 suggestive, 82 low with 14, 16 with ten or more all low, the
    beetle row 0 of 2); the green-up leave-out count with 2020 and 2021 left out corrected from 14 of
    17 (a 2026-12-05 scratch number) to the 16 of 19 the family has held since before this branch.
    `scripts/test_helpers.R` keeps its hand fixtures of the 107, 85 and 80 shape: they test the
    sentence builder, not the family.
  - **Local checks on `f35e6bb`** (a git archive of the head, `CASCADE_ROOT` empty): setter priority
    ("setters ok: 14 observers in 10 R files"), parse and boot, `node --check`, `check_cover.sh`,
    `test_trusted_publish.py`, `workflow_guard.R self-test`, `test_helpers.R` ("ALL CASCADE CONTRACT
    TESTS PASSED", the source recomputation skipped without siblings), `climate_ci_check`,
    `test_suite_synthesis.R`, `test_manifest_compare.R`, `test_coverage_regression.R`,
    `test_boot_integrity.R`, the source lock (9 lines, equal to the run's) and `smoke_app.R` ("APP
    BOOT SMOKE PASSED: 598 annual rows, 381 stated links at 46 sites, 95 driver-table rows.") pass.
    `verify_manifest.R` refuses on this Mac ("runtime package version drift: bslib=0.12.0 (manifest
    0.11.0)", and four more), a property of this Mac's library; CI runs it on the snapshot.
- **Three additions before the `pinned` run (the lead's message after the promotion; commits
  `7872a24`, `8175a36`, `55fa348`, pushed with this record at 17:18 MST).**
  - **`7872a24`: the year detail check takes two noted tested years for each product,** the first in
    site order and the newest, and prints each line it reads, so the runner's log shows the notes:
    Ground Beetles JORN 2018 "3 traps per plot from 2018" and SRER 2023 "6 plots per site from 2023";
    Small Mammals CLBJ 2023 and SJER 2024 ("6 grids from 2024"); Mosquito Pulse BARR 2019 and YELL
    2024; Plant Diversity CLBJ 2016 and TEAK 2024. With the added cases only and `8c9ed4f`'s `server.R`
    (this family, manifest checksums rewritten in a scratch stage) it fails: "SRER beetle_activity
    2023: the year detail does not print the feed's note once as "Note from the Ground Beetles app: 6
    plots per site from 2023"".
  - **`8175a36`: README line 110.** `lead_not_ready` stays in `cascade_qc()` for a future hold and fires
    at no site in this family (every measure ready, no `not_ready` tier); `lead_too_few` fires at 9
    sites. The line now names "stated drivers with under six year-pairs" in place of the not-ready
    kind, true with or without a hold. About's data-check intro and its popover name no not-ready kind,
    and METHODS lists no flag kinds (its "Holds" line keeps the state for a future hold): unchanged.
  - **`55fa348`: the timeline pin card prints the year's feed note.** `output$ladderPlot` passes
    `feed_note_line()`, the year detail's helper, through `climate_nbsp()` as the card's foot for a year
    the feed does not mark thin; `www/cascade.css` styles `.cascade-pin .pin-foot` (12.5 px, `#c4d0e2`
    on the card's navy). A thin year's card is unchanged. The check in `scripts/smoke_app.R` reads every
    timeline card at the 46 sites from the widget's JSON by the key the browser looks up: 1,060 of
    6,587 cards print the note once, in the year detail's words, and none of the 293 cards for a year
    the app marks thin prints a note line. It first prints the longest note of each product: ground
    beetles MOAB 2023 ("4 plot-bouts with traps open more than 21 days left out; 6 plots per site from
    2023; 2023 plots: 1.31x the old rate", 115 characters), small mammals CPER 2023, mosquitoes BART
    2021, introduced plant cover CPER 2013 and tree growth JERC 2016 (148 characters). On `cef1755`'s
    `server.R` it fails: "MOAB beetle_activity 2023: the timeline card does not print the feed's note
    once as "Note from the Ground Beetles app: 4 plot-bouts with traps open more than 21 days left out;
    6 plots per site from 2023; 2023 plots: 1.31x the old rate"". `server.R` and `www/cascade.css` are
    deploy files, so the manifest's checksums move with them; no data file changes.
  - **In Chromium** (Playwright, the staged app, no NEON token, neonscience.org refused), by a click at
    1440 px and a tap at 375 and 320 px on the drawn point: RMNP, ORNL and MOAB 2023 ground beetles and
    JERC 2016 tree growth print the note under the card's rows (RMNP four lines at each width; JERC
    five, five and six); the card stays inside the viewport and its chart box (290 px wide, 248 px at
    320 px), with no card overflow, no sideways scroll, no number split by a line break (9 to 11 read
    per card) and no console error; an RMNP bird year prints none. At 320 px the note wraps between
    words ("app: 2" and "plot-bouts" fall on two lines); every number stays whole. By keyboard: from the
    element before an open card, Tab reaches the card (role group, "Pinned card: 2023 · RMNP. Escape
    closes it.") and Tab again its close button; Escape closes it.
  - **Found after the additions: a thin year's timeline card never reached the page** (the bullet
    above that lists the "Why thin" row as printed assumed it did). The plotted cards were built for
    every year of a series, so a thin year, blank in `annual`, got a card with no value and then its
    thin card under the same key; the widget's JSON renamed the second `<key>.1`, and the browser
    opened the first: "Value: no value; Against its average year: no value; Effort: not recorded; Year
    enters: No stated link uses this year", no "Why thin" row, and a leader line with no anchor (two
    console errors, `<line>` attribute `y1` and `<circle>` attribute `cy` "NaN"; the card sat outside
    its chart box). Seen at ABBY 2016 ground beetles at 1440, 375 and 320 px. The defect was on master,
    since `acdb839` (2026-12-05). The One link scatter is not affected: its tested and thin years
    never share a key.
  - **`6875cc0` (the lead took the fix):** `output$ladderPlot` builds the plotted cards only for years
    with a value (`zs <- zs[is.finite(zs$raw), , drop = FALSE]`), so each key holds one card. The
    smoke check now fails on a renamed key, on a card with no value and on a thin-year card without
    its "Why thin" row, and counts the thin-year cards against the thin years drawn (a value on a
    series with three or more values, not all equal). On the fixed stage: "every timeline card at 46
    sites sits under its own key with a value ... (1060 of 4566 cards); each of the 282 thin years
    drawn has its own card with its Why thin row and no feed note line", 42 PASS lines, "APP BOOT
    SMOKE PASSED". On `cad91a3`'s `server.R` it fails: "MOAB: the timeline holds card keys the browser
    never looks up (plant_richness|2021.1, plant_intro_pct|2021.1, mosq_activity|2020.1): two cards
    shared a key".
    - **The three counts the lead asked for,** from every card at the 46 sites dumped from both
      builds: no key carries a renamed suffix after the fix (282 did before). Thin-year cards with a
      "Why thin" row: 282, equal to the thin years drawn. The 293 reported before counted the thin
      years whose key held a no-value card: those 282, 5 thin years with no value and 6 thin years on
      a series with no spread (introduced cover 0 in every year at BARR, HEAL and TOOL); the last 11
      are not drawn, so no card is built for them now. Plotted cards: 4,284 before and after, the same keys and identical text; the 282
      thin cards are identical in text to the renamed ones before. Totals: 6,587 before (4,284
      plotted, 2,021 with no value, 282 thin under renamed keys), 4,566 after (4,284 plotted, 282
      thin).
    - **In Chromium on the fixed stage** (a click at 1440 px, a tap at 375 and 320 px): ABBY 2016
      ground beetles and BART 2020 mosquitoes open their own thin cards inside the chart box, with the
      value (30.7 beetles caught per 100 trap-nights; 5.7 per 24 trap-hours) and the "Why thin" row
      ("1,050 trap-nights, under half this site's median year (2,590)"; "thin: 3 weeks sampled and
      15.3 units of night effort, ..."); ABBY 2016 plant species does at 1440 px (6.5 species per 1 m²
      quadrat, "5 plots surveyed, below this site's floor of 16.5 plots; bout 1."), and at 375 and
      320 px the tap lands on the tree-growth thin point beside it, whose own thin card opens
      correctly. No console error at any width; RMNP 2023 ground beetles still prints its note.
  - **Local checks on a stage of `55fa348`** (`CASCADE_ROOT` empty, manifest checksums rewritten in
    the stage only): setter priority ("setters ok: 14 observers in 10 R files"), parse and boot, `node
    --check`, `check_cover.sh`, `test_trusted_publish.py`, `workflow_guard.R self-test`,
    `test_helpers.R` ("ALL CASCADE CONTRACT TESTS PASSED"), `climate_ci_check`,
    `test_suite_synthesis.R`, `test_manifest_compare.R`, `test_coverage_regression.R`,
    `test_boot_integrity.R`, the source lock (9 lines, equal to the run's) and `smoke_app.R` (42 PASS
    lines, "APP BOOT SMOKE PASSED: 598 annual rows, 381 stated links at 46 sites, 95 driver-table
    rows.", about three minutes) pass, and `git diff --check` is clean. `verify_manifest.R` refuses on
    this Mac (package version drift, as before); CI runs it.
  - **Local checks on a stage of `6875cc0`** (the same setup): the same commands pass, the source lock
    is 9 lines, `smoke_app.R` prints 42 PASS lines and "APP BOOT SMOKE PASSED", and `verify_manifest.R`
    refuses on this Mac on package version drift, as before.
- **Local checks on `4c5c06e`** (`CASCADE_ROOT` empty), all PASS: `ci/setter-priority.R` ("setters ok:
  14 observers in 10 R files; each one that sets a value outputs read beside its trigger runs before
  them"), `node --check`, `check_cover.sh`, `test_trusted_publish.py`, `workflow_guard.R self-test`,
  `test_suite_synthesis.R`, `test_manifest_compare.R`, `test_coverage_regression.R`, the source lock (9
  lines) and `git diff --check`. The boot step refuses master's family on this head ("Runtime deploy
  integrity check failed: checksum mismatch for global.R, server.R, R/cascade_helpers.R"), as on
  `e474444` before the PR #91 promotion. On the stage built from `4c5c06e` (manifest checksums
  rewritten in the stage only): parse and boot, `test_helpers.R` (281 pass, 1 skip), `climate_ci_check`,
  `test_boot_integrity.R` and `smoke_app.R` ("APP BOOT SMOKE PASSED: 598 annual rows, 381 stated links
  at 46 sites, 95 driver-table rows.") pass, and `test_suite_synthesis.R` passes with the beetle pin set
  to the scratch commit in the stage's copy of the ledger. `verify_manifest.R`: NOT RUN here (this Mac's
  package versions differ from the manifest's). This repository has no `ci/local.sh` or
  `ci/manifest.mjs` (N/A).
- **The staged app in a browser** (Playwright 1.62.1, Chromium, no NEON token, neonscience.org
  refused): `node ci/phone.mjs` reads "phone ok: ?site=HARV, then KONZ through the picker, at 390 px;
  the band named KONZ 213 ms after Explore; no update refused". At 1440 and 375 px, at SRER, JORN and
  GUAN over all four tabs: SRER's measures row reads "No clear link r = −0.22, p = 0.59, in the other
  direction.", JORN's "r = −0.19, p = 0.65" and GUAN's "No weather driver stated"; no console error,
  no 0-width widget, no sideways scroll, and About says nothing about beetles being not ready.
- **CI expected:** red at "Validate committed snapshot" in `rebuild-contracts` (the boot refusal above)
  until the regenerated family is promoted. From `2b9dabc` on, the committed family matches the code,
  so CI is expected green on the promoted head; its result is in the PR and the next record here. CI
  on `cef1755` (run 47717382265): success, all 7 jobs. From `55fa348` on, `server.R` and
  `www/cascade.css` differ from the manifest's checksums, so CI is red again at "Validate committed
  snapshot" until the `pinned` run's `manifest.json` is promoted. CI on `2776a4e` (run 47721489648):
  `rebuild-contracts` red there ("Runtime deploy integrity check failed: checksum mismatch for
  server.R, www/cascade.css."), the five other jobs green and the legacy parity job skipped, as on
  the red runs before the promotion. Run 47721761846 on `cad91a3`: the same. `6875cc0` changes
  `server.R` again, so the head that carries it is red at the same step until the promotion.
- **Driver implication:** the beetle activity series now comes from the Ground Beetle app, and its two
  stated links move from not ready to no clear link. `vote_eligible` stays FALSE in the ledger.
- **Residual risk:** the merged fix matches the simulation in every number, but the zero test, the
  gate and the JORN and SRER comparison still run again on the runner's family. NEON's 2023 cut from
  10 to 6 plots per site is not marked in the feed today, both tested leads include 2023, and the wave
  2 Ground Beetle row in the learning loop holds any annual series that includes 2023; the lead
  resolves that hold for the two tested series at promotion (decisions above), and the cut's note
  shows in the year detail of a 2023 beetle year since `00e18ed` (in no pin card and no export); its
  wording is the Ground Beetle PR's, not yet seen here. `siblings: current` also reads the other
  eight apps' current heads (each equal to its pin at 15:20 MST), so the promotion compare must show
  nothing outside beetles moving. README lines 39 and 71 describe the current screenshots (ground
  beetles not ready at SRER) and change with them. CI stays red at "Validate committed snapshot"
  until the promotion. At promotion (above): the compare showed nothing outside beetles, their tallies
  and provenance moving; no tier moves without 2023; the 2023 note reaches the year detail at JORN and
  SRER. Left open at promotion: the runner's smoke log carries the 2018 beetle note, not a 2023 one
  (the check's case choice); README line 110 still names a not-ready flag kind; the 2023 note shows in
  no pin card and no export; the hold stays on every other annual beetle series that includes 2023.
  After the three additions: the log shows SRER 2023 from the `pinned` run on, README line 110 names
  no not-ready kind, and the note shows in the timeline pin card too; a thin year's timeline card
  reaches the page since `6875cc0`; still open are the exports, the hold on the other annual beetle
  series and the two timeline keyboard items below.
- **Open items (not in this pull request):**
  - Keyboard path into the timeline: no keyboard path opens a timeline card; inside the chart 0
    elements take focus at 1440, 375 and 320 px, cards open only by click or tap, and an open card is
    reached by Tab and closed by Escape.
  - Where Escape sends focus: closing a timeline card with Escape moves focus to the One link year
    picker (`#scatterYearPick`), hidden on This site, so it lands on the page body (measured at 1440,
    375 and 320 px; the close button takes the same path in `removePin()`).
- **Next action (after the promotion):** CI on the promoted head (done: success) and the three
  additions (done, `55fa348`); then the lead dispatches `gh workflow run regenerate-artifacts.yml
  --repo tgilbert14/NEON-Driver-Cascade --ref feed/ground-beetle -f siblings=pinned`. Its four data
  files (`data/cascade.rds`, `data/search_index.rds`, `data/cascade_meta.rds`,
  `data/neon-cascade-codebook.csv`) must equal the committed ones byte for byte, and only
  `manifest.json` may differ (the checksums of `server.R` and `www/cascade.css`). Promote
  `manifest.json` by explicit path, bring CI green and record both results here. A data file that
  differs in any value stops the promotion for the lead. The thin-card fix the lead took landed
  before that run (`6875cc0`), so the run is dispatched on the head that carries it.
- **The `pinned` run (2026-12-06, done).** The lead dispatched run 47724036830 on `80e0738`: success.
  It fetched the nine siblings at the commits the bundle records, printed `COVERAGE GATE: PASS` (every
  product unchanged, no pairing or pooled result moved) and the runner's smoke read the same timeline
  counts as here (1060 of 4566 cards, 282 thin years drawn). Artifact
  `cascade-regenerated-pinned-80e07386…`: zip SHA-256 equal to the API digest, receipt OK for all
  five files. The four data files reproduced byte for byte; `manifest.json` differed only in the
  checksums of `server.R` and `www/cascade.css` and is promoted by explicit path as `e183b0a` (the
  receipt reads OK in this tree, and a clean stage boots with it). CI on the head is in the PR.
- **Next action (before the promotion, done):** wait for the lead's message naming the second Ground
  Beetle PR's merge commit; the lead then runs `gh workflow run regenerate-artifacts.yml --repo
  tgilbert14/NEON-Driver-Cascade --ref feed/ground-beetle -f siblings=current`. Then: receipt check,
  compare against master's family (tolerance 0 outside the beetle signals and the two beetle leads),
  the pins, the tally numbers from that family, the without-2023 rerun and its three records (here,
  METHODS with JORN's flip and the pooled 1 of 2, the wave 2 row), the JORN and SRER comparison with
  the app, screenshots only where a byte compare says they moved, and the `pinned` run. At
  promotion, the smoke test's note cases should include beetles (a 2023 year at JORN or SRER); read
  that line in the runner's log. (Done at promotion, above; the log reads the 2018 case.)

## 2026-12-06 [Claude]: the climate layer 2026-12-4, statistics kept on one line on the page, the priority check in CI (branch `layer/2026-12-4`)

2026-12-06, a bounded worker for the lead, on `layer/2026-12-4` from `master` `b7fc56c`. Draft pull
request #91; nothing merged. The lead dispatched the regeneration; this session dispatched no
workflow. The overrides file and its approval columns, PR #86 and the staging checkout were not
touched.

- **The layer.** `R/climate.R`, `data/driver_priors.csv`, `data/climate_aquatic.rds`,
  `data/aquatic_settings.csv` and `scripts/test_climate.R` are the suite release 2026-12-4, byte for
  byte (md5 `e30e92d5…`, `97cccfda…`, `63df4bb4…`, `83f47d26…`, `14b198e3…`); `data/climate.rds` is
  unchanged (`7996ccc3…`). `scripts/test_suite_synthesis.R:62` pins `priors_version` "2026-12-4". The
  release changes wording only.
- **A statistic stays on one line (the lead's option (a)).** `climate_nbsp()` and its two constants are
  copied from the layer into `R/cascade_helpers.R` under a provenance line, because the layer is a
  build input and is never deployed. `server.R` calls it only where a line is drawn: the setting fact
  in the hero (`:225`) and the This site summary (`:372`), the measures table's result (`:403`), the
  land card's setting, driver and caveat (`:644-646`), the pin card's test sentence (`:717`) and driver
  row (`:722`, `:730`), "The season in context" (`:754`), the year detail under the scatter (`:787`),
  the pooled detail (`:970`) and the aquatic panel (`:1130`, `:1131`, `:1147`). The hero, summary, pin
  driver row and year detail were added at the lead's decision (option (b)) after the first sweep found
  them plain. Never in storage, a download, the PDF or a table export.
- **Checks, each shown to fail first.**
  - `scripts/test_helpers.R`: the copy's code, constants and output equal the layer's, byte for byte
    and in encoding, on all 3,217 lines stored in `cascade.rds`; no stored line holds U+00A0, and 494
    of them change on the page. With no copy it fails ("climate_nbsp() is missing from
    R/cascade_helpers.R"); with the degree rule taken out of the copy it fails ("3217 stored lines, 168
    of them change on the page").
  - `scripts/smoke_app.R` (stage 8): at every site the measures table holds no r, p or degree value
    with a plain space; at every site and measure the land card and the season line hold none and the
    card binds its statistic; the hero and the This site summary hold none (16 setting facts bound);
    no pin card holds one (905 of 1,013 pin cards bound), and the year detail at a year with a degree
    value binds it (43 year details); the pooled details appear in their bound form; the aquatic panel
    holds none; the nine downloads and the SRER report PDF hold no U+00A0 and still carry their plain
    statistics. On master's `server.R` it fails ("ABBY: the measures table draws an r, a p or a degree
    value with a plain space"); on `467350b`'s it fails ("ABBY greenup_doy: a pin card draws a
    statistic with a plain space"); with only the year detail left plain it fails ("ABBY greenup_doy
    2016: the year detail draws a degree value with a plain space"); with only the hero, or only the
    summary, left plain it fails ("DELA: the hero or the This site summary draws a degree value with a
    plain space"); with the measures export wrapped it fails ("a download holds a no-break space or
    lost its plain statistics: dlReport, dlReportPdf").
  - `ci/setter-priority.R`, the hub template's copy byte for byte (hub `990deec`), runs as its own step
    in `rebuild-contracts` once R is set up and prints "setters ok: 14 observers in 10 R files; each
    one that sets a value outputs read beside its trigger runs before them". On `f1a882a` it names
    `server.R:167` and `:168` and exits 1.
- **Release replay (scratch builds, not canonical bytes).** The branch built on the sibling commits of
  master's family, against master built the same way (which equals the committed family exactly): no
  number or tier moved (tolerance 0). Text moved in 14 small-mammal reasons in the stated links, 3
  reasons in the table, SYCA's collection-density card line and the version cells; the meta records the
  new table version and md5s. The suite notes expect "Why this driver" to change at the six conductance
  sites and the About table to change for all nine reworded rows, but the Atlas prints no reason for an
  aquatic link and its About table lists land rows only, so the five aquatic table cells change nothing
  on this page.
- **Width sweep, every px from 320 to 440** (phone context with touch; master's build on port 7531
  against the branch's on 7532): at SRER and OSBS a statistic in the places above broke across two lines
  in 469 of 4,840 checks before and in none after (2 of the 469 at 375 px); on BLDE's aquatic cards 102
  of 726 before and none after. SYCA's cards and the pooled detail hold no r, p or degree value today
  (the pooled detail says "p under 0.001"), so the call there changes nothing yet. The places added at
  the lead's decision, swept at SRER, OSBS and DELA (`467350b`'s `server.R` on port 7532 against the
  next commit's on 7533): before, 968 of their 1,815 checks drew a plain space and 46 broke across two
  lines, all in the year detail ("15.9 °C" at OSBS and "11.1 °C" at DELA, 23 widths each, 375 px
  among them); after, none plain and none broken, and no break anywhere on those pages (8,107
  checks). No console errors.
- **Phone session** (`node ci/phone.mjs` with `ci/app.conf`: HARV, then KONZ through the site select, 390
  px): on the staged branch "phone ok: ?site=HARV, then KONZ through the picker, at 390 px; the band
  named KONZ 213 ms after Explore; no update refused". It also passes on `f1a882a`, 4 runs of 4: as the
  setter-priority entry below found, the refusal needs an output reported hidden in the same message,
  and this session opens no year detail. On the Atlas the priority scan is the gate.
- **Docs.** README and METHODS name version 2026-12-4, and METHODS has a short section on it. METHODS
  line 56, which describes the table in use, still said 2026-12-1 (stale since 2026-12-3, and missed by
  the first sweep); it now says 2026-12-4. Lines 311 and 395 name 2026-12-3 as the release that made a
  change, which stays true, so they stay. The
  playbook (the suite's canonical home) gets "A site load on a phone" in section 4b and version line
  2026-12-06; L16's home checks pass (line 1 format, no stale string), and the stub checks do not read
  the home, so no stub changes. The compatibility table's Birds next action and the learning loop's
  backlog rows now say what is merged (#88 `8fe971c`, #89 `f1a882a`, #90 `b7fc56c`).
- **Not run here.** This repository has no `ci/local.sh` or `ci/manifest.mjs` (not applicable). Before
  the promotion below the branch head did not boot: `R/cascade_helpers.R`, `R/climate.R` and the table
  are recorded build inputs, so `global.R` refused master's family, and `rebuild-contracts` was red at
  "Validate committed snapshot" on `e474444` (run `47694218049`), as expected.
- **The `current` family promoted (run `47694293262`).** The lead dispatched `siblings: current` at
  `e474444`; this session dispatched no workflow. `50a1d84` promotes, by explicit path, the files of
  artifact `cascade-regenerated-current-e474444b60df7a5eb98c96918b017f94afae0951` (artifact
  `16006079745`, R 4.5.2 on the runner; zip digest `sha256:4aec46d4…20007ed9`, equal to the API's).
  `shasum -a 256 -c artifact-receipt.tsv` reads OK for all five, in the download and again in the
  worktree. The codebook is byte-identical to master's, so git records four files.

| File | Bytes | SHA-256 |
| --- | ---: | --- |
| `data/cascade.rds` | 210928 | `88970b676cebb6ce53421161ece43c5ef4240a6bea266fd3f7448d9a46d41fcc` |
| `data/search_index.rds` | 6210 | `cc57de13cf21371ab135a9419deebcf1a749717425727e6bf2c3a39fa8a42e95` |
| `data/cascade_meta.rds` | 1763 | `090b456432a86b88695806d943c193c4652871d78ab31d637088cb3ccfab7c99` |
| `data/neon-cascade-codebook.csv` | 17668 | `d6ce6a40a00a617d7450eff78c0a13b1ca6604f7ee5123185aa27d4b9ab82b78` |
| `manifest.json` | 228559 | `21d33803a2ffc52125dc40a46f65a732b305e476f920a2dcf226c3e2d5e56464` |

- **Compared before promoting, against master's family (`b7fc56c`, tolerance 0).** No number, tier,
  grid state or count moves. Identical parts: annual, annual_long, signals, settings, codebook,
  response_summary, cards (368), link_pairs, link_thin_pairs, aquatic_long, site_meta. Text: 3 reasons
  in the table, 14 small-mammal reasons in the stated links, SYCA's collection-density card line;
  version cells 534 (2026-12-3 to 2026-12-4). In `search_index.rds` the grid, the link catalog and the
  site strengths are identical; `source_bundle_md5`, `priors_version` and `built` move.
  `cascade_meta.rds`, the green-up companion, holds the same content (22 of 24 voting sites); only its
  provenance attributes move. Meta: the nine commits and their epochs (`last_complete_year` stays
  2025), the two table md5s, the local build inputs, `built_when`. The 188 source-input md5s, the 7
  feeds and the 15 feed signals are identical: each sibling head is the merge of that app's own
  `layer/2026-12-4` pull request, and none changed a file the Atlas reads. Against the scratch build on
  master's sibling commits the parts agree to 3.4e-15 relative (this Mac against the runner). The
  run's coverage gate read every signal unchanged and every override row unused or STALE, bypassing
  nothing.
- **Pins.** `50a1d84` also sets the nine `current_driver_pin` values to the bundle's
  `meta$source_products$commit`, which equal the run's fetch step and the source lock
  `workflow_guard.R` extracts (9 lines): mammal `2ebff849d43daa32081f88769b48f3960e493bb6`, plant
  `3f1ba0cb185f7aaabd3d1b4653f7e3ee01a78592`, veg `1c1bf8bde11ab37ba3134ff66e65d3e853ec7b5f`, bird
  `4df35bd5e8a3b4bd6495d2e9b0a1b16612bc0acb`, phe `5e4d0b3645dddbb4f44d75c55b3259d6bc289903`, mosq
  `b146bd93e8346c2ae5edcc2235181700b254b7fb`, beetle `88c1f97fa640545b5e8bc8e3491207fcad9ebfe3`, water
  `7094030bdca5b701f9d1a2c2547e3581b7c5bbfe`, inv `f478ee06286250ec3c78577c15973901480e60c8`.
  `pin_state` stays `byte_stale`; no other cell moves.
- **Screenshots.** `d0f082a` retakes `assets/walkthrough-04-one-link.jpg`. The script (port 7417,
  1440 x 900 at scale 2 and 375 x 812, SRER, light theme, reduced motion) rendered master's tree to all
  nine committed JPEGs byte for byte; on `50a1d84` only the one-link shot differs, because its "Why
  this driver" text is the 2026-12-4 wording. The measures shot is byte-identical: its r and p now
  hold no-break spaces, which draw the same at 1440 px. No console error, 0-width widget or sideways
  scroll.
- **Local checks on `50a1d84`** (`CASCADE_ROOT` empty): `ci/setter-priority.R`, parse and boot, `node
  --check`, `check_cover.sh`, `test_trusted_publish.py`, `workflow_guard.R self-test`,
  `test_helpers.R`, `climate_ci_check`, `test_suite_synthesis.R`, `test_manifest_compare.R`,
  `test_coverage_regression.R`, the source lock (9 lines), `smoke_app.R` ("APP BOOT SMOKE PASSED"; 16
  setting facts, 905 of 1,013 pin cards and 43 year details bind their values) and `git diff --check`
  all pass. `verify_manifest.R` exits 1 here only for local package versions (bslib 0.12.0, curl
  8.0.0, data.table 1.18.6.1, plotly 4.12.1 and stringi 1.8.9 against the manifest's 0.11.0, 7.1.0,
  1.18.4, 4.12.0 and 1.8.7), as on `master`. The manifest keeps 73 packages at the same versions, no
  `neonUtilities`, no `terra`, and all 12 file checksums match the tree.
- **CI after the promotion.** "Validate cascade build" run `47695805390` on `d8d33c0` passed all seven
  jobs; in `rebuild-contracts` the committed artifacts reproduce exactly and the manifest semantically.
  Run `47697830386` on `301e2ee` (the METHODS line) passed all seven. Before each push no run was
  queued, waiting or in progress on the repository.
- **Commands and environment:** macOS 27.2.1 arm64, R 4.5.2 (shiny 1.14.0), Node 24.20.0, Playwright
  1.62.1 (Chromium 151). Scratch stage: `build_cascade.R`, `build_search_index.R` and `cascade_meta.R`
  with `CASCADE_ROOT` at the nine pinned siblings, then the manifest checksums rewritten in the stage
  only. There `test_helpers.R` passed 214 checks (with `test_climate.R`: 115 passed, 5 skipped),
  `test_suite_synthesis.R` passed, and `smoke_app.R` ended "APP BOOT SMOKE PASSED".
- **Driver implication:** NONE (text and version bytes only).
- **Next action:** the lead runs `gh workflow run regenerate-artifacts.yml --repo
  tgilbert14/NEON-Driver-Cascade --ref layer/2026-12-4 -f siblings=pinned`, which reads the source lock
  of the family promoted above. Every data value must equal this family's; promote it the same way if
  its bytes differ, and a person merges.
- **The pinned run.** Run `47699896603` (`siblings: pinned`, code `6234efc`) succeeded. Its receipt
  checks out, and all five files (`data/cascade.rds`, `data/search_index.rds`, `data/cascade_meta.rds`,
  `data/neon-cascade-codebook.csv`, `manifest.json`) have the same SHA-256 as the files committed
  here, so nothing was promoted from it.

## 2026-12-06 [Claude]: the inspected year is cleared before the outputs (branch `fix/setter-priority`)

2026-12-06, a bounded worker for the lead, on `fix/setter-priority` from `master` `f1a882a`. Draft pull
request; nothing merged. No refresh run in progress when pushed.

- **What changed.** The two observers that clear `scatterYear()` on a new site (`input$site`) or a new
  measure (`input$linkPick`) run at `priority = 100` in `server.R`. The One link year picker
  (`scatterYearPicker`) and the year detail (`scatterDetail`) read `scatterYear()` beside the site and
  the measure, so at priority 0 they could run first and be invalidated again in the same flush, which
  Shiny 1.14's browser refuses when such an output was reported hidden in that client message (Water
  Chemistry on a phone, its PR #40). No session fails on `master`.
- **Check.** `scripts/test_helpers.R` (stage 4 of `rebuild_all.R`) finds both observers by their handler
  and requires a priority above 0; it fails on `f1a882a` ("input$site at priority 0; input$linkPick at
  priority 0") and with either one left at 0.
- **Manifest.** Only the `server.R` checksum moves, from `python3 scripts/trusted_publish.py
  update-manifest manifest.json`. No data file, coverage override, ledger, receipt or Driver artifact
  changes.
- **Measured** (the app run with no NEON token and every non-local request refused):
  - Phone probe, six sessions (four at 390 px, two at 1440 px; a site from the site select or a cold
    `?site=HARV`, then a switch to KONZ), on `f1a882a` and on the branch: 6 of 6 sessions pass both
    times, 12 of 12 loads name the site, 0 console errors at 390 and 1440 px, 0 refused flushes, 0
    flushes with an output run twice.
  - One link at SRER, `mammal_cpue` with the year 2016 picked, three runs each at 1440 and 390 px. A new
    site (HARV) at 1440 px runs `scatterDetail` twice in one flush on `f1a882a` (3 of 3 runs) and once
    on the branch (3 of 3); at 390 px it runs once on both. A new measure (`greenup_doy`) runs
    `scatterYearPicker` and `scatterDetail` once each on both. No flush was refused on `f1a882a`: the
    detail was on screen, and the refusal needs an output reported hidden in the same message.
  - `scripts/test_helpers.R` on the branch: 213 checks pass ("ALL CASCADE CONTRACT TESTS PASSED"); the
    source-level product recomputations are skipped (`CASCADE_ROOT` not set).
- **Commands and environment:** macOS 27.2.1 arm64, R 4.5.2 (shiny 1.14.0), Node 24.20.0, Playwright
  1.62.1 (Chromium 151). This repository has no `ci/local.sh` or `ci/manifest.mjs`; `ci.yml` runs
  `scripts/rebuild_all.R` and compares manifests. `scripts/verify_manifest.R` fails on this Mac on
  package versions that differ from the manifest's (the library here, not this change), so CI's run
  is the evidence for that stage.
- **Driver implication:** NONE / NO DRIVER BYTE CHANGE.
- **Next action:** green `Validate cascade build` on the draft pull request, then a person merges when no
  refresh run is in progress.

## 2026-12-06 [Claude]: the pinned regeneration promoted, the two screenshots with the data-through line retaken (branch `drivers/2026-12-3`)

2026-12-06 02:10 MST, a bounded build worker for the lead, on `drivers/2026-12-3` from `3214519`.
Draft pull request #89, still a draft; nothing merged. The lead dispatched the regeneration; this
session dispatched no workflow. The overrides file and its approval columns, PR #86 and the ledger
were not touched.

- **Changed.**
  - `b10b7a3` promotes, by explicit path, the five files of artifact
    `cascade-regenerated-pinned-3214519869b421482debbe25de4137d7665babb2` (run `47630012608`,
    `siblings: pinned`, code `3214519`; zip digest `sha256:c3fe06ec…176329c0`, equal to the API's).
    `shasum -a 256 -c artifact-receipt.tsv` reads OK for all five, in the download and again in the
    worktree. The codebook bytes do not change, so git records four files.
  - `77c7176` retakes `assets/readme-hero.jpg` and `assets/walkthrough-01-pick-a-site.jpg`.

| File | Bytes | SHA-256 |
| --- | ---: | --- |
| `data/cascade.rds` | 210910 | `690d66b2b421b193d488bb1efe02ff66ede24cda4925255e50dd9357211c01d1` |
| `data/search_index.rds` | 6210 | `df379a72e12fbc6d176d703c975872fd518114ab97bca1bd7a3b2dcfff5eaa00` |
| `data/cascade_meta.rds` | 1768 | `84655640447bc9867cfa80c4b1169a1f700c81a712c8b6efa92f4f341a652b92` |
| `data/neon-cascade-codebook.csv` | 17668 | `d6ce6a40a00a617d7450eff78c0a13b1ca6604f7ee5123185aa27d4b9ab82b78` (unchanged) |
| `manifest.json` | 228559 | `f8eb8cb1a10733b65eb1af2c4e2942154cb6674b738f498cc550d42f7e1891ee` |

- **Compared before promoting, against the family at `312c1e3`.** All 16 data parts of the bundle
  are identical, bit for bit. Cells 368 (0/22/85/0/14/2/5/14/226), tally 107 (27/8 moderate or
  strong, 80/14 low, 16 records of ten or more), the tally sentences, green-up 22 of 24 with p_sign x
  2^24 = 301, the aquatic cards (136 at 34 sites, 38 with a number) and `built_when` (2026-12-06
  07:39:34 UTC) are unchanged. In `meta` 32 of 37 keys are identical; the five that moved are the
  expected ones: `source_products` (water's `release`, from "RELEASE-2026, and PROVISIONAL from
  2025-01-06" to "RELEASE-2026", and its `provisional_from`, from NA to "2025-01-06"; no other cell),
  `data_caveats` (the two water caveats and `release_basis`), `build_script_md5`,
  `source_adapters_md5` and `local_build_inputs` (those two files, each equal to the file at
  `3214519`). The search index differs only in `source_bundle_md5`; `cascade_meta.rds` only in its
  lineage attributes. The manifest keeps the same 73 packages (no `neonUtilities`, no `terra`), the
  same 12 files and the same other keys; only the checksums of `global.R`, `server.R` and the three
  data files moved, and all 12 match the tree. Against the Mac scratch build of `3214519`, `meta` is
  identical and every data part is equal to 1e-12 (13 of 16 bit for bit).
- **Pins.** The nine `current_driver_pin` values in `docs/driver-v2-compatibility.csv` equal the
  promoted `meta$source_products$commit` (full SHAs) and the commits the run's fetch step checked out;
  all nine stay `byte_stale`.
- **The regeneration run.** `rebuild_all.R` passed all nine stages, with the new smoke lines for
  SRER, SYCA, the 34 aquatic sites, About and the SRER report. The coverage gate passed with every
  signal unchanged; the mosquito effort report compared 598 site-years and moved 0.
- **What the promoted build reads** (a `git archive` of `b10b7a3` on port 7417, Playwright Chromium at
  1440 and 375 px, no console error, no sideways scroll):
  - SRER, This site: "Data through Dec 2023 to Dec 2024, depending on the product (NEON
    RELEASE-2026; release not recorded in the site bundles the Atlas reads for plant phenology and
    ground beetles)."
  - SYCA, aquatic card: "Data through Nov 2026 for water chemistry (NEON RELEASE-2026, with
    provisional data from 2025-01-06) and Nov 2024 for aquatic invertebrates (NEON RELEASE-2026)."
  - About lists the nine products with the same parts, and the SRER report PDF names the seven land
    products only.
- **Screenshots.** The README script rendered from a `git archive` of `312c1e3` matches all nine
  committed images byte for byte, so rendering here is deterministic. Rendered from `b10b7a3`, seven
  are still byte-identical and two differ, both by the This site line: the hero and the site panel.
  Only those two are committed (313,688 and 183,650 bytes). Their alt text still describes them.
- **Test process.** In the worktree on this Mac with the promoted family (`CASCADE_ROOT` empty):
  `ci.yml`'s parse-and-boot command, `test_helpers.R` (all contracts pass, the sibling recomputations
  skip), `test_suite_synthesis.R` and the source lock (9 lines) pass. CI run `47631111904` on
  `77c7176`, every job PASS: `rebuild-contracts` (every step, including "Require committed
  scientific artifacts to reproduce exactly" and "Require the deploy manifest to reproduce
  semantically"), Discharge F0 synthetic, F0 Inverts authority, F1 offline, Seal-1 synthetic, Seal-2
  acquire legacy and Seal-2 legacy parity. The red run `47629905338` on `3214519` had failed only
  where expected: the boot integrity check (checksum mismatch for `global.R` and `server.R`).
- **Evidence invalidated.** The previous entry's residual risk that CI stays red until promotion.
- **Residual risk.** As in the previous entry: the SRER smoke literal pins the reviewed dates, the
  reader stops the build on a release form it does not know, and a 375 px phone may break the land
  line after "RELEASE-".
- **Next action.** The lead reviews PR #89 and marks it ready; a person merges it, and the merge to
  `master` is the deploy. `post-deploy.yml` then checks the live built time and asset md5s.

## 2026-12-06 [Claude]: the data-through lines name each site's own products, the feed's release split in two (branch `drivers/2026-12-3`)

2026-12-06 01:55 MST, a bounded build worker for the lead, on `drivers/2026-12-3` from `312c1e3`.
Draft pull request #89, still a draft; nothing merged, no workflow dispatched. The overrides file and
its approval columns, PR #86 and the ledger were not touched. No artifact is committed: the four data
files and the manifest stay at the family promoted in `1eea2b3` until the lead's pinned regeneration.

- **Why.** The lead: a wrong sentence in the hero does not ship. At every land site the This site
  line read "Data through Dec 2023 to Nov 2026, depending on the product (NEON RELEASE-2026,
  RELEASE-2026, and PROVISIONAL from 2025-01-06 for the products that state one; release not
  recorded for the others)" (entry below): it spanned the two aquatic products and printed the
  Water Chemistry feed's release string whole.
- **Changed.**
  - `R/source_adapters.R`: `cascade_release_parts()` splits a feed's release into the tag and the
    date its provisional data begin, by exact form only (`RELEASE-YYYY`, or `RELEASE-YYYY, and
    PROVISIONAL from YYYY-MM` with an optional day). `cascade_feed_release(x, label)` writes the two
    parts to `release` and `provisional_from` and stops the build on any other form, naming the feed
    and its string. `meta$feeds` keeps each feed's own string, as before.
  - `scripts/build_cascade.R`: the two water caveats read "release RELEASE-2026, with provisional
    data from 2025-01-06"; `release_basis` now describes the feed rows as well as the site-bundle
    rows.
  - `global.R`: `AQUATIC_PRODUCTS` and `LAND_PRODUCTS` (from `CASCADE_AQUATIC_RESPONSES`);
    `release_words()`, `provisional_words()`, `release_text()` and `data_through_sentence()` (a land
    line gives the span and each release once; the aquatic line names each product with its own
    date and release). `provisional_from` is kept as the source states it (a feed names the day).
    `release_label()` is gone.
  - `server.R`: This site covers the seven land products; the aquatic card has its own line, for the
    products with a year on file at the chosen site, under the site line; the PDF site report's
    Releases and Data lines name the seven land products; About's Source data products entries read
    "data through Nov 2026 (NEON RELEASE-2026, with provisional data from 2025-01-06)".
  - Tests. `test_helpers.R`: the parser on its two forms and twelve refused ones, the stop on an
    unknown form; on the bundle, a feed product's release is one tag and no release names
    provisional data (this fails on the committed family, which is the point); sibling-backed, each
    feed product's release, provisional date and data-through date equal its feed's, split with base
    string functions. `smoke_app.R`: eight hand-written sentences; SRER's line reads "Dec 2023 to
    Dec 2024" with no compound release, no aquatic product and each tag once; SYCA's line names both
    aquatic products with the bundle's parts; every aquatic site has exactly one line; About lists
    nine release lines; the SRER report names the seven land products only.
  - README Release paragraph and METHODS provenance paragraph.
- **What the pages read** (scratch build on this Mac at the nine pinned siblings, served on port
  7417, Playwright Chromium at 1440 and 375 px, no console error, no sideways scroll):
  - SRER, This site: "Data through Dec 2023 to Dec 2024, depending on the product (NEON
    RELEASE-2026; release not recorded in the site bundles the Atlas reads for plant phenology and
    ground beetles)."
  - SYCA (and ARIK), aquatic card: "Data through Nov 2026 for water chemistry (NEON RELEASE-2026,
    with provisional data from 2025-01-06) and Nov 2024 for aquatic invertebrates (NEON
    RELEASE-2026)." All 34 aquatic sites have both products on file.
  - SRER report PDF: "Releases: small mammals data through Nov 2024 (NEON RELEASE-2026); plant
    diversity data through 2024 (NEON RELEASE-2026); vegetation structure data through Dec 2024
    (NEON RELEASE-2026, doi:10.48443/pypa-qf12); breeding birds data through Jul 2024 (NEON
    RELEASE-2026); plant phenology data through Dec 2024 (release not recorded in the site bundles
    the Atlas reads); mosquitoes data through Dec 2024 (NEON RELEASE-2026); ground beetles data
    through Dec 2023 (release not recorded in the site bundles the Atlas reads)." The Data line
    names the same seven DPIDs.
- **Every provenance or release line checked**, on SRER and on SYCA, against the nine sources (the
  seven feeds the Atlas reads, the phenology and beetle site bundles, and for reference the
  phenology and beetle feeds the Atlas does not read yet, which state RELEASE-2026 through
  2024-12-31 and 2023-12-20):
  - This site line: was wrong (above), fixed.
  - Aquatic card: had no line; added.
  - About, Source data products: water printed the compound string; fixed, all nine read as above.
  - About, Snapshot and provenance: commits and checksums only; correct.
  - Site report PDF: Releases listed all nine with the compound string, Data all nine DPIDs, on a
    land site's report; fixed to the seven land products.
  - Site report CSV and the other CSV exports (annual, links, pairs, all sites, count across sites,
    stated drivers, codebook, QC flag and QC report): the provenance header carries the snapshot,
    the build stamp, the weather sentence and the nine source commits, no release text; correct
    (the commits are the bundle's source lock, not a claim about the site).
  - Codebook CSV header and the footer: all nine DPIDs, app-wide; correct.
  - Tooltips and popovers: none carries a release or data-through date.
  - `meta$data_caveats` (not displayed): the two water caveats carried the compound string; fixed.
    `release_basis` described only the bundle rows; fixed.
  - `meta$feeds`: the feeds' own strings, kept on purpose and tested against the files.
  - The search index and the cover page: no release text.
- **Data values unchanged.** The scratch family at the pinned siblings against the promoted family at
  `312c1e3`: 368 cells (0/22/85/0/14/2/5/14/226), tally 107 (27/8 moderate or strong, 80/14 low, 16
  records of ten or more), the tally sentences, green-up 22 of 24 with p_sign x 2^24 = 301, every
  data part equal to 1e-12, largest difference in r, p, p_adj, lo, hi and r_detrended 0, codebook
  bytes equal, `built_when` equal. In `meta`, 32 of 37 keys are equal; the five that differ are
  `source_products` (water's `release` and `provisional_from` only), `data_caveats` (the two water
  caveats and `release_basis`), `build_script_md5`, `source_adapters_md5` and `local_build_inputs`
  (those two files). The search index differs only in `source_bundle_md5`; `cascade_meta.rds` only
  in its lineage attributes.
- **Test process** (this Mac, R 4.5.2, scratch stage at the pinned siblings): every command of
  `ci.yml`'s first step passes in the stage except `verify_manifest.R` (local package versions
  only, as before); sibling-backed `test_helpers.R`, `test_boot_integrity.R` and `smoke_app.R` pass;
  the coverage gate against `master`'s family passes. The new bundle check fails on the committed
  family and passes on the new one; the new code reading the committed family prints "PROVISIONAL"
  on the aquatic line, which the smoke check refuses.
- **Found and fixed in my own test.** The first SYCA check matched nothing: htmltools puts a tag's
  children on new lines, so a regex over the rendered HTML needs `(?s)`, and the per-site check
  that only refused more than one line passed on zero. Both now assert the exact count.
- **Residual risk.**
  - The head's CI is red until the pinned family is promoted: boot integrity (the runtime files
    changed) and the new bundle check in `test_helpers.R` against the committed family.
  - The SRER smoke check pins the reviewed dates. When a refresh moves a land product's
    data-through date, the smoke stage fails until the expectation is updated by commit, as the
    WOOD 452-row check does.
  - `cascade_feed_release()` stops the build on a release form it does not know; a sibling that
    rewords its release attribute stops the refresh until the reader learns the form.
  - On a 375 px phone the land line may break after "RELEASE-" (the browser breaks at the hyphen).
- **Next action.** The lead dispatches `regenerate-artifacts.yml` with `siblings: pinned` on this
  branch's head. Then promote the five files by explicit path after the receipt check, confirm the
  data values against the family at `312c1e3`, and retake only the screenshots that show the
  changed lines. PR #89 stays a draft until the lead says otherwise.

## 2026-12-06 [Claude]: the regenerated family promoted, the nine pins recorded, the README screenshots retaken (branch `drivers/2026-12-3`)

2026-12-06 01:15 MST, a bounded build worker for the lead, on `drivers/2026-12-3` from `ba11221`.
Draft pull request #89, still a draft; nothing merged. The lead dispatched the regeneration; this
session dispatched no workflow. The overrides file and its approval columns and PR #86 were not
touched.

- **Changed.**
  - `1eea2b3` promotes, by explicit path, the five files of artifact
    `cascade-regenerated-current-ba112211cd4a1614f4c41e967be8430b3a91b6c0` (run `47624651134`,
    `siblings: current`, R 4.5.2 on the runner; zip digest `sha256:7e16c7fd…ae274243`, equal to the
    API's). `shasum -a 256 -c artifact-receipt.tsv` reads OK for all five, in the download and again in
    the worktree. The manifest keeps 73 packages at the same versions (no `neonUtilities`, no `terra`);
    only the checksums of the four data files and the five runtime files this branch changed move, and
    all twelve match the tree.
  - `93242b9` sets the nine `current_driver_pin` values in `docs/driver-v2-compatibility.csv` to the
    promoted `meta$source_products$commit`, which equals what the run's fetch step used, and all nine
    `pin_state` to `byte_stale` (water and inverts from `not_ingested`). A column-wise diff shows 9 pin
    cells and 2 state cells changed and nothing else.
  - The README screenshots are retaken from the promoted family and their alt text says what each now
    shows.

| File | Bytes | SHA-256 |
| --- | ---: | --- |
| `data/cascade.rds` | 210742 | `248b895d12d2212e767045ed203db5a6d727aaf44022ba747f10d16961fa3137` |
| `data/search_index.rds` | 6213 | `3f27a03dd16bd533eeaf04224138950fadd8ff2b60a653e57666e9e6a0589a57` |
| `data/cascade_meta.rds` | 1768 | `4902794df978bd2952c6dea61c9a69bd0553a06e0cb16fbf064fa5486a0fc067` |
| `data/neon-cascade-codebook.csv` | 17668 | `d6ce6a40a00a617d7450eff78c0a13b1ca6604f7ee5123185aa27d4b9ab82b78` |
| `manifest.json` | 228559 | `b7eb50eb8ed4741b5d9b00cb3e1efa82f606efb340024afdd26ca6bdf29c0ca9` |

- **Sibling commits the run read** (fetch step, equal to the bundle and now to the ledger): mammal
  `2f0087cb2fc6636c0bc4e60d7a0ad1a4fd9bd308`, plant `b505b804b2612e21ae095e03653f0ace7da9ca6c`, veg
  `ef0c11b71cc598833093f03d7b1efd3016fb52d4`, bird `cf78113cd3d749bd7f3425519769bd4e4227cbc6`, phe
  `75ab1ee3e84c2bc95a28f7e076295229e4061a5b`, mosq `649f209fd5a0cff72d33b8bdd90955e0c2e94de2`, beetle
  `7bacf9de31fa233b8ea44e735a365fec465a4a80`, water `2d470dd7617936bedb27407c9cb773e80588aab3`, inv
  `6a9903202017f89868ea723987fc2e83ea45b4ce`. Seven moved since the scratch build (ready-signal and
  contrast fixes); plant and beetle did not.
- **Compared before promoting** (the scratch build at `ba11221` on this Mac with the earlier sibling
  heads, against the run's bundle): every number the lead named agrees. Cells 368: supported 0,
  suggestive 22, no clear link 85, opposite 0, too few 14, not ready 2, not measured 5, not tested 14,
  none 226. Tally 107 leads; moderate or strong 27 with 8 suggestive; low 80 with 14 suggestive; 16
  records of ten or more year-pairs, none of them moderate or strong. The three sentences beside the
  tally are identical. Green-up 22 of 24, p_sign x 2^24 = 301, family 1, holds. Every data part of the
  bundle is equal to 1e-12 and the largest difference in r, p, p_adj, lo, hi and r_detrended is 0;
  the 188 source-input md5s, the feeds and the feed signals are identical. What differs is provenance
  only: `built_when`, the seven moved commits and their epochs, `last_complete_year_source_epoch`
  (the year stays 2025), and in `search_index.rds` its `source_bundle_md5` and `built`. The run's
  coverage gate passed with every signal unchanged and every override row read unused or STALE,
  bypassing nothing; the mosquito effort-basis delta in "Report what moved" read 598 site-years
  compared and 0 moved (the hash and file lists of that step go to the run summary).
- **Test process.**
  - In the worktree on this Mac (R 4.5.2, Node 24.20.0, `CASCADE_ROOT` empty), every command of
    `ci.yml`'s first step: parse and boot, `node --check`, `check_cover.sh`,
    `test_trusted_publish.py`, `workflow_guard.R self-test`, `test_helpers.R` (all contracts pass, the
    sibling recomputations skip), `climate_ci_check`, `test_suite_synthesis.R` (ledger, pins, stated
    links), `test_manifest_compare.R`, `test_coverage_regression.R` and the source lock (9 lines, equal
    to the pins): all pass. `verify_manifest.R` exits 1 on this Mac only for local package versions
    (bslib 0.12.0, curl 8.0.0, data.table 1.18.6.1, plotly 4.12.1 and stringi 1.8.9 against the
    manifest's 0.11.0, 7.1.0, 1.18.4, 4.12.0 and 1.8.7), as on `master`.
  - CI run `47625994473` on `93242b9`, every job PASS: `rebuild-contracts` (every step, including
    "Require committed scientific artifacts to reproduce exactly" and "Require the deploy manifest to
    reproduce semantically"), Discharge F0 synthetic, F0 Inverts authority, F1 offline, Seal-1
    synthetic, Seal-2 acquire legacy and Seal-2 legacy parity.
  - Screenshots: Playwright 1.62.1 Chromium, 1440 x 900 at device scale 2 and 375 x 812 for the phone,
    light theme, reduced motion, the app served on port 7417 from a `git archive` of `93242b9` whose
    five files pass the receipt. No console or page error, no 0-width widget, no sideways scroll. Nine
    JPEGs, each under 400,000 bytes, same names and framing as before.
- **Found, not fixed (open with the lead).** The This site data-through line spans all nine products
  at every site and prints each stated release beside the others. The Water Chemistry feed states its
  release as one string, "RELEASE-2026, and PROVISIONAL from 2025-01-06", with data through
  2026-11-17, so at SRER it reads "Data through Dec 2023 to Nov 2026, depending on the product (NEON
  RELEASE-2026, RELEASE-2026, and PROVISIONAL from 2025-01-06 for the products that state one; release
  not recorded for the others)." It is in the hero and walkthrough-01 screenshots. Any fix touches
  `R/source_adapters.R` (`cascade_feed_release()`) or `server.R` (`output$dataThrough`), so it needs
  one more regeneration.
- **Learned.**
  - A feed's release attribute is free text. When a new feed is read, check every page line built from
    feed attributes against that feed's own values, not only the numbers it carries.
  - A Playwright shot taken after a click keeps the pointer where the click was. Scrolling moves new
    content under it, so a hover style (a picker row, the plotly modebar, a card's expand button)
    lands in the image. Move the pointer off the page before each shot.
- **Evidence invalidated.** The 2026-12-05 entry's note that `test_suite_synthesis.R` fails at the head
  until the pins are recorded, and that the branch's `ci.yml` stays red until promotion: both now pass.
- **Artifacts.** Promoted with the five hashes above, from the CI run, never from this Mac.
- **Failure and cleanup.** None failed. The scratch app on port 7417 was stopped; the stage and the
  download stay in the session scratch, outside the worktree.
- **Residual risk.** The data-through line above. The tally sentences are below the first screen of
  All sites, so no README screenshot shows them. The "Canonical Driver artifact state" section below
  still describes the July family and was not rewritten here.
- **Next action.** The lead reviews PR #89 and marks it ready; a person merges it, and the merge to
  `master` is the deploy. `post-deploy.yml` then requires the live About tab to show the pushed
  bundle's `built_when` and the served `www/` assets to match the pushed files by md5. The lead decides whether the data-through line is fixed before the merge (one more
  regeneration and promotion) or after.

## 2026-12-05 [Claude]: the climate layer 2026-12-3, all nine product apps, the plant holds lifted (branch `drivers/2026-12-3`)

On `master` `8fe971c` (phases A and B merged as PR #88), written 2026-12-05 23:30 MST by a bounded
build worker for the lead. Classes: scientific-contract, Driver-impacting, suite-platform. Draft pull
request; **not releasable until the family is regenerated on the CI runner and promoted** (Next
action). No artifact was committed from this Mac, no workflow was dispatched, and the overrides file,
its approval columns, PR #86 and the pins and `pin_state` in `docs/driver-v2-compatibility.csv` were
not touched.

- **Why.** Every product app now carries the suite's climate layer 2026-12-3 (eight merged on their
  watched branches on 2026-12-05; Breeding Birds still serves 2026-12-1 and its feed does not
  change). The owner asked for drivers in every app so the Atlas can account for them.
- **Changed: the layer.** `R/climate.R` (md5 `bb8fc3a7c76767fb7a75c3b961291e2b`),
  `data/driver_priors.csv` (`1d82047d27a7f57f1f1b57ea79518138`) and `scripts/test_climate.R`
  (`bd4ad47a67f5c7929a2a35ffaadb25cd`) are the release bytes. `data/climate.rds` is kept
  (`7996ccc3…`). `data/climate_aquatic.rds` (`6b836831…`) and `data/aquatic_settings.csv`
  (`4b65e621…`) are new build inputs, not deployed (`.rscignore`), snapshotted by `rebuild_all.R`
  and recorded in `meta$local_build_inputs`. `ci.yml` runs `climate_ci_check()` over both kinds and
  the twelve responses after `test_helpers.R`, which runs `test_climate.R`.
- **Changed: the feeds.** Registry rows for tree growth (`veg_dbh_increment`, Vegetation Structure),
  `swc_spc` and `swc_doc` (Water Chemistry) and `inv_density` and `inv_ept_share` (My Little
  Inverts); an aquatic signal is never a column of the land analysis table. `CASCADE_FEED_ATTRS_EXTRA`
  reads `survey_month` from the plant and inverts feeds. Vegetation reads its feed and its stand
  bundles (`CASCADE_FEED_AND_SITES`, snapshot kind `feed+sites`). `SOURCE_LOCK` has nine rows and
  the workflows count nine. `regenerate-artifacts.yml` with `current` now takes its sibling list
  from `workflow_guard.R approved-sources`, as `refresh-data.yml` does, because `source-lock` refuses
  a committed family that records seven products; `pinned` is unchanged.
- **Changed: the bundle.** Schema `2026-12-daymet-stated-links-feeds-v10`; priors version 2026-12-3.
  New parts `link_thin_pairs` (78 thin year-pairs), `aquatic_long` (1,249 rows), `aquatic_cards` (136)
  and `aquatic_links`; `suite_links` gains `p_adj_also_counts` and `cards` gains `note_line`;
  `meta$survey_months`, `meta$climate_aquatic_md5` and `meta$n_aquatic_sites`.
- **Changed: the method.** The site's survey month chooses the plant season and settles rule (d);
  `CASCADE_RESPONSE_HOLDS` is removed and the test checks it is gone. At a late survey the season that
  ended before it is counted in the lead's corrected p and dropped from `suite_links` and the pairs
  (never listed, never tiered). The layer caps a low-confidence lead at suggestive. Tree growth is
  `not_tested`: stated driver and years, no r, no vote, outside every count.
- **Changed: pages.** An eighth measure, tree growth, with its own empty state (glyph ○, its colour,
  "Five different kinds of empty cell" in the legend); thin years hollow on the scatter with their own
  pin cards and in the year picker; the Hurricane Maria line on the card, in the measures table and in
  the grid tooltip; "Each site on its own" with the tally and the three sentences beside it in the
  network panel and in the suite-table download header; the aquatic card on All sites (picker, setting line, pixel
  caveat, four cards, "by water year" or "by year"); About rewritten for nine products; footer DPIDs.
  No chart reads `session$clientData$output_<id>_width` raw, so the steadied `chart_width()` pattern
  was not needed.
- **Measured** (scratch build on this Mac: arm64, R 4.5.2, 2026-12-06 06:21 UTC; siblings at their
  watched-branch heads, rechecked with `git ls-remote` just before: mammal `8ae6355`, plant `b505b80`,
  veg `9d025b8`, bird `a80ffff`, phe `c57ad2a`, mosq `d0a9b40`, beetle `7bacf9d`, water `a6429c7`,
  inv `835aa77`). Results over the site-by-measure cells, `master`'s family against this build:

| Result | Before (322) | After (368) | Why |
| --- | --- | --- | --- |
| Supported | 2 | 0 | CPER mosquitoes (+0.75 over 10) and STER small mammals (+0.84 over 10) are low confidence: capped |
| Suggestive | 18 | 22 | the two capped leads; SRER plant species (monsoon lead, +0.78 over 8, p = 0.019, 0.036 corrected) and JORN plant species (winter lead, +0.74 over 9, p = 0.028), no longer held |
| No clear link | 84 | 85 | JORN introduced cover (r = -0.01), no longer held |
| Too few years | 14 | 14 | |
| Not ready | 6 | 2 | four monsoon-desert plant holds lifted; two beetle rows stay |
| Not measured | 5 | 5 | |
| Not tested | 0 | 14 | tree growth where a driver is stated |
| None stated | 193 | 226 | tree growth at 32 sites; SRER introduced cover (waits for a spring survey) |

  - Second rows 15 to 13: the two held monsoon rows on SRER and JORN plant species are gone.
  - Count across sites: green-up 22 of 24 (p = 301/2^24, holds) does not move. Named by site: plant
    species at JORN (new, suggestive) and introduced cover at MOAB and ONAQ (unchanged); the named
    small-mammal and mosquito links at JORN and SRER dissolve because version 2026-12-3 states them
    with low confidence. Low confidence: small mammals 10 of 12 to 12 of 14, plant species 6 of 10 to
    9 of 13, mosquito rain 24 of 32 to 26 of 34, introduced cover at JORN 0 of 1 (held before). The
    pooled `not_ready` plant row (MOAB, ONAQ) is gone. Table edits that moved classes: SRER and JORN
    small mammals and mosquitoes, MOAB and ONAQ plant species, moderate to low.
  - Tally: 107 leads with six or more year-pairs, 0 supported, 22 suggestive, 85 no clear link, 0
    opposite. All 16 leads with ten or more year-pairs are low confidence, so the supported
    expectation has no base (k10 = 0); the two sentences beside the tally are under "Lead's
    decisions" below.
  - Aquatic: 136 cards at 34 sites, 38 with a number; suggestive / no clear / too few / none:
    conductance 3/18/1/12, DOC 1/8/1/24, collection density 1/3/1/29, EPT share 0/4/1/29. A rebuild
    with the layer call each app makes matches every card (0 mismatches).
  - Tree growth: 136 site-years at 26 sites, 68 more thin.
  - Coverage gate dry run (`check_coverage_regression.R`, `master`'s family as baseline): PASS, every
    signal unchanged; data identity changed for plant (the survey month) and veg (the feed).
  - Compatibility audit (`audit_suite_compatibility.R`, each of the nine products against the
    scratch family, repos named by slug): exit 0 for all nine. Every pin is now read from the bundle
    (water and inverts read `UNMEASURED` before `driver_name_map` named them), and none equals the
    October audited data commit, so every row stays `byte_stale` in substance. Inverts' consumed-tree
    check reads TRUE only because the audit still compares `data/sites`, which the Atlas no longer
    reads for inverts (the audit's `consumed_paths` predate the feeds).
  - The kept winter row at SRER plant species: its own read is in the climate layer's notes
    (section 0.10), and by the lead's decision it is counted in the lead's corrected p and never
    listed or tiered. This build matches: no `suite_links` row, no pairs, `p_adj_also_counts` =
    `precip_winter` on the lead, and the card prints only the lead and the corrected p.
- **Pages, measured** (Playwright 1.62.1 Chromium at 1440 and 390 px, the scratch app on port 7417; 28
  screenshots in `shots/drivers-v3/atlas/` of the polish workspace): no console or page error, no
  0-width widget, no sideways page scroll at either width; the every-site grid fits its eight columns
  at 375 px. The lines read at each stop are in the session report.
- **Test process** (`final_check.sh` in the session scratch; every `ci.yml` first-step command in the
  scratch stage with `CASCADE_ROOT` empty, then the sibling-backed contracts): parse and boot,
  `node --check`, `check_cover.sh`, `test_trusted_publish.py`, `workflow_guard.R self-test`,
  `test_helpers.R` (205 pass, 1 skip without siblings), `climate_ci_check`, `test_suite_synthesis.R`
  (with the nine pins written into the stage's ledger copy only), `test_manifest_compare.R`,
  `test_coverage_regression.R`, the source lock (9 lines), `test_climate.R` (110 pass, 4 skip in an
  app copy), the gate dry run; with siblings `test_helpers.R` (270 pass, 1 skip),
  `test_boot_integrity.R` and `smoke_app.R` (598 annual rows, 381 stated links at 46 sites, 95 table
  rows): all rc 0. `verify_manifest.R` rc 1 on this Mac (local package versions, as on `master`).
  `rebuild_all.R` in a copy of the worktree: stages 1 to 4 pass, stage 5 stops at "RemotePkgPlatform
  is invalid or untrusted: R6", as before on this Mac.
- **Learned.**
  - A head that adds an approved sibling cannot be rebuilt `pinned`: the source lock reads the
    committed family's seven products. `current` from the approved origins is the way through, and
    the branch's `ci.yml` stays red at the source-lock count until the family is promoted.
  - A feed attribute added to lift a hold at two sites settles rule (d) at every site: the survey
    month turned the same-year plant-species rule true at JORN, MOAB, ONAQ, SOAP and TEAK and made
    JORN a new link named by site. Diff the eligibility columns over all sites, not only the held ones.
  - Under version 2026-12-3 the supported tier is empty by construction for this snapshot: every lead
    with ten or more year-pairs is low confidence. A tally of "0 supported" reads as "no weather
    signal" unless the page says why, so the second sentence beside the tally says it, counted from
    the bundle, and changes when the bundle stops bearing it out.
  - A card line written for the count across sites ("not counted in any tested verdict") was wrong on
    the per-site card once a per-site tally existed. When a new count is added, reread every sentence
    that says what a row is or is not counted in.
  - A Playwright element screenshot taller than the viewport drew the off-screen skip link over the
    aquatic picker; the live viewport did not. Read the live rect before filing an overlap.
- **Evidence invalidated.** Phase B's tier counts, named links and low-confidence counts (entry
  below) are superseded by the tables above; the README screenshots still show the 2026-12-1 state
  (SRER plant species "not ready") and must be retaken from the promoted family.
- **Artifacts.** None committed. The five-file family on this branch is `master`'s; the manifest
  checksums of `global.R`, `server.R`, `ui.R`, `www/cascade.css` and `R/cascade_helpers.R` are stale
  until CI regenerates them, so the boot integrity check and `ci.yml` fail at this head by design.
  Observed on PR #89 (run 47618004929, head `209a1ed`): `rebuild-contracts` failed at its first step
  on "Runtime deploy integrity check failed: checksum mismatch for global.R, ui.R, server.R,
  R/cascade_helpers.R, www/cascade.css."; `phenology-v2-seal2-legacy-parity` was skipped (it needs
  `rebuild-contracts`); Discharge F0 synthetic, F0 Inverts authority, F1 offline, Seal-1 synthetic
  and Seal-2 acquire legacy passed. The Inverts authority job reads a fixed Inverts commit through
  its own sparse surface, so the nine-row `SOURCE_LOCK` does not reach it.
- **Lead's decisions (2026-12-05, on PR #89).** Accepted as built: rule (d) by each site's survey
  month at every site; `regenerate-artifacts.yml` `current` reading `workflow_guard.R
  approved-sources`; the kept winter row counted only in the lead's corrected p; the Maria line on
  land cards only; aquatic years unclipped; `meta$survey_months` in the bundle; the card line for a
  low-confidence lead without a result (below). Later, not in this
  pull request: the phenology and beetle feed switch with the stale beetle "waits for" text; tree
  growth and the aquatic signals in the coverage gate with its results-changed section (phase C);
  aquatic site names; the README screenshots (after promotion). Changed now, on this branch:
  - The low-confidence card line said "Stated with low confidence, so it is not counted in any
    tested verdict.", which the tally contradicts. A card with a result now reads "Stated with low
    confidence: it is tested at this site and counted in the All sites tally, but it can never read
    supported."; one without a result (too few years, not ready, not measured) reads "Stated with
    low confidence, so it can never read supported." The network block is now "Stated with low
    confidence, not tested across sites" ("A count of sites only, with no sign test across sites.
    Each site's own test still counts in the tally below."); the About gloss for supported names the
    confidence condition; the About bullet, the pooled download header, README and METHODS agree.
  - The chance line is two sentences, both counted by `cascade_tier_tally()`: "By chance alone, with
    no link at any site, about 3 of these 107 would read suggestive and about 3 opposite." and "None
    can read supported: that needs ten or more year-pairs and an expectation stated with moderate or
    strong confidence, and all 16 of these with ten or more year-pairs were stated with low
    confidence." The second becomes a count of the leads that qualify, with the chance count for
    them, once any record of ten or more is stated with moderate or strong confidence, and "None can
    read supported yet" when no record is that long. Hand fixtures test every branch and the
    rounding; a recount from the grid tests the bundle's sentence; the smoke test reads both on the
    page and in the suite-table download header, and fails on "tested verdict" anywhere on the page.
  - Between those two, the lead asked for the tally split by stated confidence, each group beside
    what chance alone gives it with the same 2.5% and rounding: "Of the 27 stated with moderate or
    strong confidence, 8 read suggestive, where fewer than one would by chance; of the 80 stated with
    low confidence, 14 do, where about 2 would." The lead's example read "about 1" for the first
    group; 0.025 x 27 = 0.675, which the first sentence's rule prints as "fewer than one", and the
    rule was kept. A group with no lead drops its half (a low group alone reads "Of the 40 stated
    with low confidence, 3 read suggestive, where about 1 would by chance."). Hand fixtures cover the
    snapshot's shape, each group alone, singular verbs and the empty tally; a recount from the grid
    tests the bundle's sentence; the smoke test reads the three sentences in order on the page.
- **Failure and cleanup.** The scratch app on port 7417 was stopped. Scratch builds ran outside the
  worktree; nothing was promoted.
- **Residual risk.**
  - Rule (d) now uses each site's survey month for both plant measures at every site; at SRER the
    monsoon window ends after the August survey, so SRER plant species counts at low confidence even
    though its window does not end first (low-confidence counts never applied rule (d)).
  - The coverage gate does not watch tree growth or the aquatic signals, and its "results changed"
    section still prints nothing (phase C).
  - Ground beetles and phenology still read their site bundles though both apps now publish feeds;
    the beetle card still says it waits for the Ground Beetle explorer's yearly number.
  - The bundle holds no aquatic site names, so the aquatic picker labels by code and water body.
  - Breeding Birds serves layer 2026-12-1; its feed is unchanged, so no Atlas number depends on it.
  - `scripts/test_suite_synthesis.R` expects nine `byte_stale` rows and the nine new pins, so it fails
    at this head until the lead records them, and it encodes that judgement: if another `pin_state`
    is recorded, its expected counts change with it.
- **Next action.** Once the seven app pull requests now in flight (ready-signal fixes, no feed
  change) have merged, so the pins are taken once, the lead dispatches `regenerate-artifacts.yml` on
  `drivers/2026-12-3` with `siblings: current`; then the receipt is checked, the five files of
  `cascade-regenerated-current-<sha>` are promoted by a reviewed commit on the branch (explicit
  paths), the nine pins are recorded in `docs/driver-v2-compatibility.csv` (`current_driver_pin` as
  full SHAs from the promoted `meta$source_products`; all nine `pin_state` `byte_stale`, water and
  inverts from `not_ingested`), CI runs, the README screenshots are retaken, and a person merges;
  the merge to `master` is the deploy. The regenerated family will carry the sibling heads current
  at dispatch, not the commits measured above, and its own report says what moved.

## 2026-12-05 [Claude]: Atlas rework, phase B: the yearly numbers of four products come from the apps' own feeds (branch `effort/2026-12`)

On phase A's tip `99f55b2` (draft PR #88), written 2026-12-05 14:15 MST. Classes: scientific-contract,
Driver-impacting, suite-platform. **Still not releasable and must not merge.** The committed five-file
family is phase A's, the manifest checksums of the changed deployed files are stale, and
`rebuild-contracts` stays red until `regenerate-artifacts.yml` is dispatched and its family promoted.
No artifact was committed from this Mac. Phases C and D and the owner's single approval come first in
any case.

- **Why.** At Santa Rita the Atlas read small mammals after July to September rain as r = +0.66 over 9
  year-pairs ("no clear link"); the Small Mammal app reads +0.73 over 8 ("suggestive"). A control build,
  phase A's code on the app's current commit, already read +0.73 over 8, so the gap came from the older
  copy of the app's bundle the committed family was built from, not from the adapters. The Atlas now
  reads the number each app publishes, and computes no yearly number of those four products.
- **Changed: the feed.** `R/source_adapters.R` holds the contract `neon-annual-signals-v1`
  (`CASCADE_FEED_*`), a validator that fails closed (`cascade_feed_problems()`,
  `cascade_feed_validate()`, `cascade_feed_read()`), the registry of which feed signal is which yearly
  measure (`CASCADE_FEED_REGISTRY`: 10 signals of 4 products) and the assembler that builds the analysis
  table and `annual_long`. `ann_plant`, `ann_mammal`, `ann_bird`, `ann_mosq` and the mammal code are gone
  (the file went from 1,400 to 1,248 lines); the green-up, beetle, vegetation and phenology adapters
  stay. The source lock admits `data/annual_signals.rds`: a feed product archives that one file (mammal
  also `data/env`), `meta$source_products` carries `input_kind`, and `meta$feeds`, `meta$feed_signals`
  and `meta$feed_contract` record each feed's contract, release, data-through date and thin rule. A
  feed's `data_through` may be a year, a month or a day; the release check accepts all three.
- **Changed: the bundle.** Schema `2026-12-daymet-stated-links-feeds-v9`. New part `annual_long` (4,110
  rows: every registered feed row for the 46 sites, thin years included). The analysis table holds a
  thin year as NA with the feed's effort in `<measure>_effort`; sixteen of the Atlas's own support
  columns (captures, trap-nights, tag and trap-event audit counts, point visits, bird counts, plant plot and
  sampling-unit counts, the Hill q1 and q2 numbers, mosquito catch) are gone. `cascade_annual_long_problem()` checks at boot
  that `annual_long` and the analysis table agree. The codebook quotes each feed's own sentences.
- **Changed: what is ready.** `CASCADE_RESPONSES$ready` now holds only ground beetles.
  `CASCADE_RESPONSE_HOLDS` holds plant species and introduced cover in the monsoon desert (SRER, JORN):
  the Plant Diversity feed's `survey_month` is NA at every site on `master`, and the stated drivers
  depend on which survey bout is kept. Plant species has no usual survey month in the Atlas, so a
  same-year driver cannot pass eligibility rule (d) and those rows stay out of the count.
- **Changed: pages.** A thin year is a hollow point on the timeline with its own pin card (the app's
  value, effort and reason), and the line under the chart says what a hollow point is. The signal table
  says where each number comes from and how many years are thin; About, the codebook and the "Years" row
  say the same. "Not ready (not per effort)" is now "Not ready", because two reasons exist; the card
  gives the reason, and the network note names both. The "Data through" line says which products state a
  NEON release (the four feeds, `RELEASE-2026`) and which record none.
- **Changed: one data check.** The unusual-year flag screened the Atlas's own pooled catch rate on a log
  scale. The app's catch index is a difference from the site's usual and goes negative, so it is screened
  on its own scale, and the flag text says which index is on which scale. (The "not ready" flag's title now
  reads "yearly number", as the table does.) Base rate over eligible
  site-years: small mammals 3.4% (12 site-years at 8 of 41 sites) against 3.7% (15 at 11 of 44) before;
  mosquito activity 3.1% (11 at 10 of 44) against 2.2% (9 at 9 of 46); beetles and green-up unchanged
  (4.0%, 4.5%). At SRER it now lists 2017 and 2022 (21.1 and 23.8 captures per 100 trap-nights above the
  site's usual for the trapped months; 3,869.5 and 1,248.5 trap-nights; both enter the link): real booms, not
  entry problems, and the flag exists so a person looks.
- **Changed: gate and tests.** `scripts/check_coverage_regression.R` logic is untouched (comments
  only). `scripts/test_coverage_regression.R` is re-keyed to the feed paths and gained a `data/env`
  staleness case. `scripts/test_helpers.R` was rewritten around the feeds: validator mutations, the
  registry oracle, thin handling, six named real site-years, the holds, and a source oracle that reads
  the feeds with `readRDS` and compares. `scripts/smoke_app.R` gained the SRER plant hold and a KONZ
  plant case. `DEPLOY.md` is re-keyed. `scripts/dryrun_mammal_index.R` is removed (its October numbers
  stay in the doc, with a note); `scripts/report_mosq_effort_delta.R` reads the old and the new bundle
  shape.
- **Docs.** README (signal table, how it is built, release, refresh bullets, the SRER screenshot text),
  `docs/METHODS.md` (a section on the feeds), the learning-loop register and one `LESSONS.md` line.

**Measured (scratch build on this Mac: arm64, R 4.5.2; sibling commits as `meta$source_products` records
them: mammal `85effcc`, plant `9fa6709`, bird `a9928fb`, mosquito `0eead2c`, the other three unchanged).**

| Yearly measure | Site-years before (Atlas's own) | In the feed | Thin | Used in tests | Sites | Last year |
| --- | --- | --- | --- | --- | --- | --- |
| Small mammals | 410 | 410 | 46 (26 sites) | 364 | 46 | 2024 |
| Plant species per m² | 430 | 438 | 62 (30 sites) | 376 | 46 | 2024 |
| Introduced plant cover | 430 | 438 | 62 (30 sites) | 376 | 46 | 2024 |
| Birds | 416 | 381 | 1 (STER) | 380 | 46 | 2025 before, 2024 now |
| Mosquitoes | 413 | 413 | 47 (28 sites) | 366 | 46 | 2024 |

Green-up (269 site-years at 40 sites), ground beetles (385 at 46) and weather (598 at 46) did not move.
Mosquito species richness reaches 44 sites (46 before). The 43 provisional 2025 bird site-years are gone
because the Breeding Birds feed ends on 2024-07-16.

- **Within-site r, the old series against the new** (years both hold, sites with five or more): small
  mammals median 0.96 (lowest 0.82, TALL; 41 sites), introduced cover 0.94 (lowest -0.35, JORN; 41),
  birds 0.99 (lowest 0.55, WREF; 46), mosquito activity 0.99 (lowest 0.80, STEI; 44). Plant species
  median 0.08 (46 sites), as it should be: a species total over the plots is not a species count per
  1 m² quadrat.
- **Six real site-years where old and new differ** (each is a test): SRER 2020 small mammals, old 26.0
  per 100 trap-nights (178 captures over 684), new -7.26 on the app's month-adjusted scale and thin (one
  trapped month, the app needs three); CLBJ 2022 plants, old 146 species over 4 plots, new 14.83 per m²
  and thin (4 plots, the site's floor is 10); STER 2013 birds, 12 birds a count over 5 valid counts, thin
  (the site's median is 18); JORN 2020 mosquitoes, thin (3 weeks sampled against a median of 10); WREF
  2024 birds, old 9.31 (838 over 90 counts), new 6.66; CPER 2022 mosquitoes, old 3.15 per trap-night, new
  6.38 per 24 trap-hours of field-season night effort (the pooled day-and-night rate beside it is a
  different number and stays in `annual_long`).
- **Santa Rita small mammals against the app.** Atlas: July to September rain the year before
  (`precip_monsoon`, lag 1), 8 year-pairs, r = +0.73, p = 0.046, suggestive. The app's own
  `climate_driver_test()` call on its feed, from a read-only checkout of the pinned commit: the same driver,
  lag, pairs, r and tier. Across all 46 sites the two agree on driver, lag and pairs, and on r to two
  places and tier at 44; SOAP (5 pairs) and TEAK (3) have under six pairs, where the Atlas shows no r
  and the app prints -0.18 and -0.26.
- **Pooled table.** Green-up 22 of 24 voting sites, exact one-sided p = 301/2^24, family of one: did not
  move. The named links keep their sites (small mammals JORN, SRER; introduced cover MOAB, ONAQ;
  mosquitoes JORN, SRER). The two sites swapped places for small mammals: SRER read no clear link (+0.66
  over 9, p = 0.068) and reads suggestive now (+0.73 over 8, p = 0.046); JORN read suggestive (+0.74 over
  9, p = 0.021) and reads no clear link now (+0.50 over 9, p = 0.184). Mosquitoes at SRER move from no
  clear link (+0.54 over 9) to suggestive (+0.83 over 8, p = 0.029); JORN stays no clear link. Counted at
  low confidence: small mammals 10 of 13 to 10
  of 12, mosquito rain in the stated season 26 of 35 to 24 of 32, plant species 6 of 10 (new), introduced
  cover in the monsoon desert 1 of 2 to held.
- **Tiers over the 322 site-by-measure cells** (the main driver's row or the none row), before to after:
  supported 2 to 2, suggestive 17 to 16, no clear link 79 to 86, too few years 8 to 14, none stated 193 to
  193, not measured 5 to 5, not ready 18 to 6 (two beetle rows, two plant-species and two introduced-cover
  rows at SRER and JORN).
- **Gate dry run** (phase A's tip bundle against this build, `scripts/check_coverage_regression.R`
  unchanged): REFUSE, four rows, no override rows added.

| Product | Signal | Rule | Before | After | Why |
| --- | --- | --- | --- | --- | --- |
| mammal | mammal_cpue | site_years | 410 | 364 | 46 thin site-years left out of every test (11.2% drop) |
| plant | plant_richness | site_years | 430 | 376 | 62 thin left out, 8 more years in the feed (12.6% drop) |
| bird | bird_index | max_year | 2025 | 2024 | the feed ends 2024-07-16; the provisional 2025 is gone (site-years 416 to 380 is under the 10% rule) |
| mosq | mosq_activity | site_years | 413 | 366 | 47 thin left out (11.4% drop) |

- **Learned.**
  - Check the old code on the new input before blaming the code. The control build is what showed the
    +0.66 came from an older pin; the feed switch is still right (one number, one owner), but it did not
    produce that gap.
  - A thin-year rule the app applies moves 10 to 13% of the site-years of three products, so a feed
    switch trips the gate's 10% rule honestly. The gate is not loosened; the approval is phase D's.
  - The build-logic lineage hash covers `R/cascade_helpers.R`, so even a label edit there means
    rebuilding the scratch family (the boot refuses a bundle built from other helper bytes).
  - The suite method stores p to three places, so a link can store p = 0 and print "p under 0.001"
    (CPER mosquitoes, 10 pairs, r = +0.75). The recompute test now allows that.
  - `usual_month` is NA for plant species, which keeps lag-0 plant-species rows out of the count until
    the feed's survey month is read. The two moderate-confidence rows (MOAB, ONAQ) show a result on their
    site pages and sit in the network's "Not ready" block, which now says so.
  - A feed's `survey_month` attribute exists but is NA at every site on `master`; the December review
    branch of Plant Diversity is meant to fill it.
- **Test process (scratch build, this Mac, after the last code edit).** Stages 1 to 3 build the family
  from the siblings' committed feeds; stage 4 `test_helpers.R` with siblings: 260 passed, 0 failed, 1
  skipped (the Vegetation v2 real-bundle spot checks: the build did not read that contract); stage 8
  `smoke_app.R` passed (598 annual rows, 337 stated links at 46 sites). `ci.yml`'s `rebuild-contracts`
  commands against the scratch build, as `ci_local_b.sh` ran them: parse and boot, `node --check www/cascade.js`, `check_cover.sh`, `test_trusted_publish.py`,
  `workflow_guard.R self-test`, `test_helpers.R` (without siblings, so its source recomputation skips),
  `test_manifest_compare.R` and `test_coverage_regression.R` pass, and `workflow_guard.R source-lock` lists the
  seven new pins. `test_suite_synthesis.R` and `verify_manifest.R` fail, as expected until the family is
  promoted: the compatibility table's `current_driver_pin` rows hold the old commits, and the committed
  manifest holds the old checksums of `global.R`, `server.R` and `R/cascade_helpers.R`.
- **Evidence invalidated.** Phase A's measured numbers for these four products (the coverage table, SRER
  +0.66 over 9, the tier counts 17, 79, 8 and 18, and its "Differences from the design" paragraph on
  SRER) are superseded by the tables above. `shots/drivers/atlas/` shows phase A; `shots/drivers/atlas-b/`
  shows this build. The README screenshots were retaken from this scratch build and must be retaken again
  from the promoted family.
- **Artifacts.** None committed. `data/cascade.rds`, `search_index.rds`, `cascade_meta.rds`, the codebook
  and `manifest.json` are still phase A's. The deploy checksums of `global.R`, `server.R` and
  `R/cascade_helpers.R` are stale in the committed manifest until CI regenerates it.
- **Failure and cleanup.** `rebuild_all.R` still stops on this Mac at the manifest policy (stage 5), so
  every build above ran in a scratch copy with the repo's own stage scripts. The app ran on port 7420 and
  was stopped; nothing else was started. No workflow was dispatched, PR #86, the overrides file and the
  approval columns were not touched.
- **Residual risk.**
  - The first `regenerate-artifacts.yml` dispatch must use `siblings: current`: `pinned` reads the commits
    recorded in the committed family, which predate the feeds. If a sibling moves before the dispatch, the
    counts above move with it, and the override template the gate prints carries identities that go stale.
  - `scripts/test_suite_synthesis.R` fails until `docs/driver-v2-compatibility.csv` carries the new
    family's commits (`current_driver_pin` and the `pin_state` counts). Left alone on purpose: the pins
    are known only after the CI build, and a pin_state is an audit judgement.
  - The gate's "results changed" section still looks for the pre-rework columns and prints nothing
    (phase C).
  - `metafor` is still installed by four rebuild jobs and the phenology seal jobs, and nothing in the Atlas
    code calls it (the tests assert it is not loaded). Left in place: the sealed inventory and the
    package-resolution cache key depend on it. Removing it is the lead's call.
  - Plant species keeps its old key `plant_richness`; the rename to `plant_richness_m2` is a phase C map.
  - Thin years are hollow only on the timeline. The scatter and its pin cards do not show them yet.
- **Next action.** The lead dispatches `regenerate-artifacts.yml` with `siblings: current`, promotes the
  family, regenerates the manifest on CI, then updates `docs/driver-v2-compatibility.csv`, retakes the
  README screenshots and puts the four refused rows to the owner (phase D).

## 2026-12-05 [Claude]: Atlas rework, phase A, finish, check and draft pull request (branch `effort/2026-12`)

A third session took over the uncommitted work described in the entry below, checked it, and made the
commits, the push and the draft pull request. No method, number or page wording changed. The branch is
still not releasable and must not merge (see the entry below).

- **Checked, not changed.**
  - The four climate files are byte-identical to the suite release (md5 as listed below); nothing here
    edits them.
  - Headline numbers recounted from the scratch bundle's year-pairs and `data/climate.rds` without the
    builder's helpers: SRER small mammals r = +0.6606 over 9 year-pairs (stored +0.66, p = 0.068);
    green-up 22 of 24 voting sites, exact one-sided p = 1.794e-05 = 301/2^24, against GRSM and NIWO; no
    r on any row under six year-pairs (105 of 337 rows carry one); weather site-years as listed below;
    the 42 non-weather annual columns equal the committed bundle's (largest difference 1.5e-8). Nothing
    was adjusted toward the design's numbers.
  - `scripts/rebuild_all.R` in a scratch copy of this worktree: stages 1 to 4 pass (262 checks, 0
    failed, 1 skipped) and stage 5 stops at `validate_manifest_policy()`, as below.
  - The commands of `ci.yml`'s first step, in the scratch stage after the last edit: parse and boot,
    `node --check`, `check_cover.sh`, `test_trusted_publish.py`, `workflow_guard.R self-test`,
    `test_helpers.R` (194 pass, 1 skip without siblings), `test_suite_synthesis.R`,
    `test_manifest_compare.R`, `test_coverage_regression.R` and the source lock (7 lines) all rc 0;
    `verify_manifest.R` rc 1 (local package versions, as on `master`). In a copy of the branch head,
    which holds the old committed family, the parse and boot step stops at the deploy checksums and the
    two test scripts at the old bundle's missing keys: by design until the family is regenerated. The
    other `ci.yml` jobs (Discharge, Inverts authority, Seal-1, Seal-2) were not run here. A search of
    `ci.yml` and of the scripts they run found no read of this branch's changed files: the seals hash
    the five blobs at `SEAL_FAMILY_SHA` and only need the working-tree copies to exist.
  - Screenshots in `shots/drivers/atlas/` (SRER, HARV, KONZ, TEAK, the network view, About; 1440 and
    390 px) were read one by one: nothing clipped, year labels apart, no sideways scroll, no console
    errors.
- **Changed.** A comment in `scripts/build_cascade.R` still named `site_links()`, which is gone; it now
  describes the stated-link join and the count across sites. `www/cascade.css` lost the `.biome-tag`
  rules and the comment that named them (no markup used the class). Both files are build or deploy
  inputs, so the scratch stage was rebuilt after the edit. The line below that said unmodified `master`
  stops at stage 5 was corrected: it stops at stage 4 on this Mac.
- **Still for the lead:** the decisions listed under "Not done", "Learned" and "Differences from the
  design" below, and the cover page text.

## 2026-12-05 [Claude]: Atlas rework, phase A: stated links from the suite's climate method on Daymet weather (branch `effort/2026-12`)

On `master` `77068b8`, written 2026-12-05 11:30 MST. Classes: scientific-contract, Driver-impacting,
suite-platform. **This branch is not releasable and must not merge.** It changes every build input and
the bundle schema, and the committed five-file family is still the old one, so the app refuses to boot
from this branch head and `ci.yml` fails at its first step until the family is regenerated on the CI
runner (see "Not done"). Phases B to D and the owner's single approval come first in any case.

- **Changed: the Atlas holds no driver list and scans no correlation.** Gone: the `priors` tribble, the
  twelve fixed pairings, the circular-shift null, the block bootstrap, the Holm and FDR family over
  pairings, `biome_class` and its keyword test, `pulse_paths()` and the REML companion.
  `scripts/build_cascade.R` calls `climate_driver_test()` from the suite's `R/climate.R` once per site
  and yearly measure with the series the adapters produce today, and stores what it returns. The app
  never runs `R/climate.R`; it prints the stored rows and the stored `climate_card_lines()` wording.
- **Changed: weather is Daymet.** Every weather signal comes from `data/climate.rds` (Daymet v4 R1,
  1991 to 2025, the pixel at the site coordinates). The Small Mammal `data/env` overlays are read only
  for the fruiting peak. Site-years with a value (sites), before to after: annual rain 108 (18) to 598
  (46); annual temperature 326 (44) to 598 (46); March to May temperature 351 (45) to 598 (46); October
  to March rain 119 (18) to 598 (46); July to September rain 148 (19) to 598 (46). New and complete at
  46 sites: `temp_preseason`, `precip_cool`, `precip_gs`, `temp_summer`, `precip_wet_trop`,
  `swe_max_mm`; `melt_doy` has 239 site-years at 19 sites. The five `*_n_months` columns are gone.
- **Changed: bundle shape.** Schema `2026-12-daymet-stated-links-v8`, search index
  `2026-12-stated-links-search-v5`, companion `2026-12-stated-link-companion-v5`, tier rule
  `2026-12-suite-climate-evidence-tier-v1`. `data/cascade.rds` is `list(annual, signals, priors,
  settings, codebook, suite_links, pooled, response_summary, cards, link_pairs, site_meta, meta)`.
  `suite_links` is keyed by site, response, role, driver and lag and carries tier, pairs (`n`), `r`,
  `p`, `p_adj`, `lo`, `hi`, `r_detrended` and the years. `pooled` is the count across sites.
  `data/cascade_meta.rds` holds the leave-years-out counts for tested links and no pooled r; the build
  loads no meta-analysis package (`ci.yml` still installs `metafor`; no workflow was edited).
- **Changed: four files copied byte for byte from the suite's climate release**: `R/climate.R` (md5
  `969b6ac65549e6843dacb51fe1747588`), `data/climate.rds` (`7996ccc3a5c60d351502d88b960cac1c`),
  `data/driver_priors.csv` (`fbe7a486cdfa6de7ff5a74a4c9256d55`), `scripts/test_climate.R`
  (`e1dcc14c1e58862348b3366a9162d6ff`). They are build inputs, not deployed: `scripts/rebuild_all.R`
  snapshots them, the bundle records them in `meta$local_build_inputs`, the boot check compares them
  when they sit beside the app, `.rscignore` lists them, and the deploy surface stays twelve files.
  `scripts/test_helpers.R` runs `scripts/test_climate.R` as a child process (28 checks). Do not edit
  the four files here; a change belongs in the suite release.
- **Changed: pages.** **This site** opens with the climate setting and one row per yearly measure
  (expected main driver, record, result, or "No weather driver stated" with its reason). **One link**
  shows the stored card lines and the year-pairs. **All sites** shows the count across sites, then
  every site against seven measures, ordered by climate setting and never by r. **About** carries the
  retired-number sentence and the pre-season window sentence. Checks in `global.R`, `cascade_qc()`, the
  search index, the PDF report and every export read the new keys only.
- **Measured (a build of this branch on this Mac: arm64, R 4.5.2, pinned siblings of 2026-07-03; not
  canonical bytes).** 598 annual rows (46 sites by 2013 to 2025, each now with weather; 510 rows
  before); 84 driver-table rows (30 lead, 7 second, 47 none); 337 `suite_links` rows (129
  lead, 15 second, 193 none; 552 pairing rows before); 13 `pooled` rows; 943 year-pair rows. All 42
  non-weather annual columns equal the committed bundle's within 1e-9 relative (largest absolute
  difference 1.5e-8): the yearly product numbers did not move.
  - **Tested across sites, one link:** green-up came earlier after a warmer pre-season at 22 of 24
    voting sites (33 stated, 28 measured, 4 under six year-pairs); exact one-sided sign test p =
    301/2^24 = 1.79e-05, Holm the same in a family of one; 22 of 24 with the trend removed; 10 of 11
    NEON domains; the other way at GRSM (r = +0.01) and NIWO. With 2020 left out 22 of 24; with 2020
    and 2021 left out 14 of 17. Before: annual temperature to green-up 15 of 18 (p 0.0038, Holm
    0.0075), March to May temperature 8 of 18 (p 0.76).
  - **Named by site (two voting sites each):** small mammals after a wetter July to September (JORN
    suggestive, SRER no clear link); introduced cover with a wetter October to May (MOAB, ONAQ);
    mosquitoes with a wetter July to September (JORN, SRER).
  - **Stated with low confidence, counted, no p on the page:** small mammals 10 of 13; green-up 5 of
    7; mosquitoes with a warmer June to August 5 of 6; mosquitoes with rain in the stated season 26 of
    35; birds 2 of 5; introduced cover in the monsoon desert 1 of 2; plant species (12 sites) and
    ground beetles (2 sites) not readable.
  - **Lead or none, by measure (46 sites each):** small mammals: none stated 30, no clear link 11,
    suggestive 3, supported 1, too few 1. Green-up: no clear link 25, suggestive 6, too few 6, not
    measured 5, none 4. Plant species: none 30, not ready 16. Introduced cover: none 42, no clear link
    4. Ground beetles: none 44, not ready 2. Mosquitoes: no clear link 34, suggestive 8, none 2,
    supported 1, too few 1. Birds: none 41, no clear link 5.
  - **SRER small mammals:** expected main driver July to September rain the year before; 9 year-pairs
    (response years 2016 to 2024), r = +0.66, p = 0.068, "No clear link". The retired pairing read r =
    +0.72 over 7 years on the NEON gauge. The design's r = +0.73 over 8 pairs is the Small Mammal
    explorer's month-adjusted series with thin 2020 left out, which this phase does not read; it is
    not reproduced here and nothing was tuned toward it. With response year 2020 left out the Atlas's
    series gives +0.65 over 8.
  - **QC flags across 46 sites (sites where each fires):** `greenup_composition_exclusions` 46,
    `greenup_censor_burden` 44, `greenup_interval_width_jump` 37, `unusual_year` 29,
    `greenup_wide_intervals` 16, `lead_not_ready` 16, `greenup_thin` 9,
    `greenup_wide_typical_intervals` 7, `greenup_absent` 6, `lead_too_few` 6, `weather_after_record`
    0 (a fixture proves it can fire). No flag is high. The two green-up flags that fire at 44 and 46
    sites do not separate sites; they are unchanged from `master`.
- **Learned.**
  - `scripts/rebuild_all.R` cannot finish on macOS: stage 5 stops at `validate_manifest_policy()`
    ("RemotePkgPlatform is invalid or untrusted: R6"), because `scripts/manifest_policy.R` admits only
    the Ubuntu 24.04 Posit Package Manager builds. This branch does not change that policy, so `master`
    would stop there too; on this Mac it stops one stage earlier, at the tie fixture in
    `scripts/test_helpers.R` noted below. That check is fail-closed and was left alone.
  - The retired NEON tower and gauge series and Daymet are not the same record. Over shared
    site-years the within-site correlation between them has a median of 0.74 for July to September
    rain (19 sites; lowest -0.15 at SJER) and 0.82 for October to March rain (18 sites; lowest -0.07
    at TOOL). At SRER the gauge read 164 mm for July to September 2020 and Daymet reads 24 mm. A
    before and after r is therefore not one test with more years.
  - Under the suite tier rule a lead stated with low confidence can reach "Supported at this site".
    Two rows do: CPER mosquitoes with April to September rain (r = +0.63, 11 pairs, p = 0.002) and
    STER small mammals after April to September rain the year before (r = +0.77, 11 pairs, p = 0.004).
    The page tags both "(low confidence)".
  - The suite method stores r to two decimals and p to three, and a vote reads the sign of the stored
    r, so |r| under 0.005 abstains. GRSM's green-up vote against rests on r = +0.0126.
  - `climate_card_lines()` writes "P = 0.014." with a capital P where a card has one driver (KONZ small
    mammals). Shown as stored; the fix belongs in the suite release.
  - Unmodified `master`'s `scripts/test_helpers.R` fails on arm64 at the tie fixture noted in the
    polish entry. That fixture went with the retired null, and the new suite passes on arm64.
- **Tests (new contract, in the repo's own scripts).** `scripts/test_suite_synthesis.R` pins: SRER
  small mammals name July to September rain the year before, and no temperature window; HARV small
  mammals state no weather driver; no r or p under six year-pairs; the pooled green-up count 22 of 24,
  its family size 1 and its exact p; eight low-confidence rows with no tested p.
  `scripts/test_helpers.R` pins the readiness switches and the rule (d) months and adds invariants and
  independent oracles: every row the driver table states for a site's setting and no other; the
  year-pairs recomputed from the annual table and the climate bundle; r, the interval and the detrended
  r recomputed from the year-pairs; every tier against the suite rule; votes, the exact sign test and
  Holm recounted without the builder's helpers; eligibility rules (a) to (d) per row and rule (e), five
  voting sites, per link; the fixed weather windows recomputed from Daymet's monthly table; and the
  suite method re-run at 14 sites to confirm the stored numbers are its own. `scripts/smoke_app.R` reads
  the rendered pages through `shiny::testServer`: 322 rows and cards, a number on 98, points only under
  six year-pairs, one tested link with a p and its family size, eight low-confidence rows with no p,
  the retired 15 of 18 named once, nine CSV exports read back, and no "drives", "causes" or "explains".
  Bundle mutations (21 runs) and page mutations (6 runs) on scratch copies were each stopped by a
  content check.
- **Evidence (scratch build, this Mac, 2026-12-05; commands as `ci.yml` runs them).**
  - In a scratch stage holding this branch's code, the artifacts its own writers built there and a
    scratch checksum refresh of a copy of the committed manifest: parse and `source()` of `global.R`,
    `ui.R`, `server.R` rc 0; `node --check www/cascade.js` rc 0; `scripts/check_cover.sh` rc 0;
    `scripts/test_trusted_publish.py` rc 0; `scripts/workflow_guard.R self-test` rc 0;
    `scripts/test_helpers.R` rc 0 (194 pass, 1 skip without siblings; 262 pass, 1 skip with them);
    `scripts/test_suite_synthesis.R` rc 0; `scripts/test_manifest_compare.R` rc 0;
    `scripts/test_coverage_regression.R` rc 0 (88 checks); source-lock rc 0 with 7 lines;
    `scripts/test_boot_integrity.R` rc 0; `scripts/smoke_app.R` rc 0 (16 checks);
    `scripts/check_coverage_regression.R` against the committed bundle rc 0 (products unchanged, five
    weather signals rise). `scripts/verify_manifest.R` rc 1 on this Mac and on unmodified `master`
    alike: local package versions differ from the manifest's (bslib, curl, data.table, plotly,
    stringi).
  - In this worktree at the branch head: the parse and boot step, `scripts/test_helpers.R`,
    `scripts/test_suite_synthesis.R`, the boot-integrity and smoke checks fail by design against the
    committed old-schema family, and `scripts/rebuild_all.R` stops at stage 5 as above.
  - Browser (Playwright, Chromium, port 7420, the scratch stage app): SRER, HARV, KONZ and TEAK at
    1440 and 390 px, the first screen, one link and the network view. No sideways scroll, no console
    or network errors, no zero-width widgets, no overlapping year labels on any scatter (9 at SRER, 10
    at KONZ, 5 at TEAK, where no line is drawn and the note reads six are needed).
- **Not done.**
  - **The canonical family.** No artifact was written in this worktree. Dispatch
    `regenerate-artifacts.yml` on `effort/2026-12` with `siblings: pinned`, then promote the five files
    from its `cascade-regenerated-pinned-<sha>` artifact onto the branch. Re-read every count above
    from that family: a p in its third decimal can differ between platforms.
  - **README screenshots** were retaken from the scratch build. Retake them after the canonical family
    lands, and again when phase B changes the small-mammal series.
  - **The cover page still describes the retired method**: `docs/index.html:9` (the description meta),
    `:429` to `:431` and the "How the numbers are checked" fold at `:461` to `:474` (twelve pairings, a
    shift test, a block bootstrap, two pooled pairings). It must change before this branch merges.
    Proposed, not applied: "A few years of data can look patterned by chance. Each site has a climate
    setting, set by rule from its 1991 to 2020 weather, and a table written in advance names the
    weather expected to matter for each yearly measure in that setting, or says that none is expected.
    The atlas tests only those stated links. It needs six year-pairs before it reads a direction, and
    each link gets a shuffle test. Across sites each site has one vote: did its record go the stated
    way. A count is tested only where five or more sites vote, and it is shown again with long-term
    trends removed, by NEON region and with the thinly sampled years left out. The table was written by
    people who had already seen earlier results from these sites, so this is exploratory work, not a
    fresh test."
  - **The coverage gate** passes on this transition, but `scripts/check_coverage_regression.R` still
    lists five weather signals, keys them to the Small Mammal sibling identity, and its report-only
    "Result changes" section cannot read the new `suite_links` and `pooled` shapes ("No site-pairing
    comparison"). `DEPLOY.md:43` describes that section. Phase C.
  - **Out of this phase and untouched:** sibling feeds and the registry (B); vegetation from the site
    index, the gate and the ladder (C); the approval request (D); resource signals (E);
    `data/coverage-overrides.tsv`; pull request 86; `docs/driver-v2-compatibility.csv`;
    `docs/project-status.md`; `prototypes/site-explorer/export_data.py`, which reads the old bundle
    shape and sits outside every gate.
  - **Not built:** "Explore other timings" on the link view. Thin years are not marked or left out at
    one site; every year with a value enters the test, and the page says so.
- **Differences from the design, reported and not tuned.** SRER small mammals: +0.66 over 9 pairs here
  against the design's +0.73 over 8 (feed series, phase B). Low-confidence counts: small mammals 10 of
  13 against 10 of 12; mosquitoes with rain 26 of 35 plus 5 of 6 for summer temperature against 25 of
  34. Years left out, 2020 and 2021: 14 of 17 under the six-pair rule against 20 of 24. All 16
  plant-species rows and both beetle rows are held "not ready", not only the monsoon-desert plant row.
  Design section 1 mocks a count sentence for links with two voting sites; section 4 names them by
  site with no count, and section 4 was built.
- **Next action:** the lead dispatches `regenerate-artifacts.yml` (`siblings: pinned`) on
  `effort/2026-12`, promotes the family, re-reads the counts from it, and starts phase B (sibling feeds
  and the registry) on top of this branch.

## 2026-12-04 [Claude]: coverage gate keys overrides to sibling data, watches seasonal rain, lists result changes (branch `gate/override-keys-and-seasonal-rain`)

On `master` `a7775da`. No data artifact, statistic, QC rule, adapter, threshold or manifest entry
changed: `scripts/` and `data/coverage-overrides.tsv` are outside the manifest, and `.rscignore` keeps
the override file out of the bundle.

- **Seasonal rain is watched.** `GATE_SIGNALS` adds `precip_winter` and `precip_monsoon` as product
  `climate`, under the same site-years, sites, max-year and absent rules.
- **Override rows key to the sibling data, not the sibling commit.** The header is now `product signal
  rule scope baseline_value candidate_value data_identity source_commit approved_by approved_on reason`.
  - `data_identity` is the md5 of the lines `relative_path<TAB>md5<TAB>bytes`, one per input the build
    recorded for the row's sibling in `meta$source_inputs`, sorted in C-locale byte order, each ending
    in a newline. The build's git-archive snapshot holds only `data/sites/*.rds` (plus `data/env/*.rds`
    for Small Mammal), so these are every file the build reads from a sibling, and one rule fits every
    product. Climate rows key to the Small Mammal sibling, whose `data/env` carries the overlays, so
    climate and mammal rows share one identity and a change to any Small Mammal input stales both
    (coarser than climate needs; it fails closed).
  - `source_commit` is informational: shown beside the candidate's commit, never matched. The exact
    baseline and candidate values are still required, so a value shift (an adapter change, or
    `LAST_COMPLETE_YEAR`, which follows the newest sibling commit date) still stales a row.
  - `signal` is new. Climate has five gated signals, and against today's heads `precip` and
    `precip_monsoon` both refuse `max_year` 2025 to 2024: a product-level key printed two identical
    template rows (pasting both is a duplicate, exit 2; pasting one approves both). The product table's
    "(overridden)" label now matches on the signal as well.
  - A row with an empty `approved_by` or `approved_on` reads "awaiting approval": it bypasses nothing,
    its refusal reads "REFUSE (row awaiting approval)", and the template does not repeat it. `reason`
    must be filled in and not the `<reason>` placeholder. The template leaves both approval columns
    empty; `reason` is the last column, which keeps the empty fields inside the row.
  - The retired commit-keyed header is an input error (exit 2) that says how to re-key. PR #81's file
    has that header and cannot merge as it stands once this lands.
- **Result changes (report only).** After the rule hits, the summary counts per pairing the
  site-pairings in `suite_links` whose n, tier or verdict changed (with added, removed and the tier
  moves) and lists every pooled row whose sites, k, p, p_holm or poolable changed. The pooled table has
  no verdict column; `poolable` (sites >= 3, the app's ranked versus not-poolable split) stands in. Each
  part has its own error handler and never changes the exit status. The verdict text embeds n for the
  exploratory and insufficient tiers; the verdict count includes wording that moves with n alone.
- **Tests:** `scripts/test_coverage_regression.R` runs 88 checks (53 before): the seasonal rises and
  drops, stale on changed data at the same commit, applies across a commit change with the same data,
  input order ignored, a candidate with no recorded inputs, climate keyed to the Small Mammal identity,
  two climate signals with one transition, the three awaiting-approval cases, the identity pinned to
  digests computed outside R, the result-change counts, and a broken pooled table that leaves a pass a
  pass and a refusal a refusal.
- **Dry run against the sibling heads of 2026-12-04 20:30 MST** (Small Mammal `bc328ce`, Plant Diversity
  `c8752eb`, Vegetation `cd92c4d`, Breeding Birds `37c01ee`, Phenology `4be65b8`, Mosquito `623a4f6`,
  Ground Beetle `5cfcb1f`), built with `master`'s build code in a scratch tree (plus a candidate export
  hook and the arm64 exact-zero tolerance noted in the polish entry): ten refusals. The three new ones are
  `precip_winter` site-years 119 to 74 (all 45 lost to Small Mammal's 90%-of-days rule; ORNL loses every
  year) and `precip_monsoon` site-years 148 to 92 (38 to the 90% rule, the 18 of 2025 to the release
  cutoff; NIWO loses every year) and last year 2025 to 2024. No kept value changed. Result changes: of
  552 site-pairings, n changed at 123, tier at 84 and verdict at 107; one pooled row moved, March to May
  temperature to green-up, k 8 to 9 of 18 sites, p 0.760 to 0.593; temperature to green-up holds at 15 of
  18.
- **Rows survive docs-only sibling merges.** Ten rows written from the template of a candidate built 35
  minutes earlier (siblings `435a6cf`, `d6a6d74`, `3d1da35`, `37c01ee`, `e88be35`, `c49417c`, `11eee98`),
  approval columns empty, all read "awaiting approval (matches an open refusal)" against the later
  candidate: six siblings had moved (playbook and CI-template merges) with byte-identical `data/sites`
  and `data/env` trees, and every data identity was unchanged. Keyed to commits, nine of the ten would
  have been STALE.
- **Workflows:** comments only, in `refresh-data.yml` and `regenerate-artifacts.yml`; the gate call is
  unchanged and the result section prints inside the gate's own summary. Nothing else reads the
  override file (`scripts/trusted_publish.py`, the publisher and the `ci.yml` rebuild jobs do not).
- **Merge order (replaces step 4 of the polish entry below):** (1) the lead merges this PR. (2) Dispatch
  `refresh-data.yml` with `publish` false; its summary prints the ten-row template. (3) PR #81's file is
  replaced by those rows with `reason` filled and the approval columns empty; cass and hk review the
  transitions and the result changes; the owner fills `approved_by` and `approved_on`. (4) Merge #81 and
  dispatch with `publish` true. Sibling merges need holding only if they change `data/sites` or
  `data/env`.

## 2026-12-04 [Claude]: December polish, the refresh diagnosis and a quick-start README (branch `polish/2026-12-cleanup`, stacked on PR #80)

Stacked on PR #80's head `67a78a3`: merge #80 first. No statistic, estimator, QC rule, schema, data
file or lineage input changed; `manifest.json` moves only the checksums of the edited deploy files
(refreshed with `scripts/trusted_publish.py update-manifest`).

- **Refresh failures (2026-09-13, 2026-10-11, 2026-11-14).** Reproduced locally: `master` stops at
  rebuild stage 1 on the Vegetation sibling's duplicate plot IDs, which PR #80's event-aware adapter
  handles. On this branch stages 1 to 4 pass against the sibling heads of 2026-12-04 evening (Small
  Mammal `435a6cf`, Plant Diversity `d6a6d74`, Vegetation `3d1da35`, Breeding Birds `37c01ee` after its
  PR 11, Phenology `e88be35`, Mosquito `c49417c`, Ground Beetle `11eee98`; Apple silicon needs a
  scratch-only tolerance on the exact-zero fixture). The coverage gate with #81's rows refuses seven
  rules, and none of #81's three rows applies: each is keyed to a sibling commit that is no longer the
  head (Breeding Birds `67b3b39`, Vegetation `ac3a2b1`), though all three transitions are unchanged.
  The four new rules all key to Small Mammal:
  - `mammal_cpue` site-years 410 to 364 is the switch to the month-adjusted index (bundle schema 2, PR
    #101), not the release pin. All 46 lost site-years (26 sites, 2015 to 2024, 17 of them in 2020)
    were trapped in 1 or 2 calendar months (BARR 2024 also had 260 trap-nights). Trap-nights and
    captures are identical for all 427 site-years, and the baseline already ended in 2024.
    `docs/MAMMAL-INDEX-DRYRUN-2026-10-26.md` lists the same 46 site-years.
  - climate `precip` site-years 108 to 48, sites 18 to 16 (ORNL and TOOL lose every year) and last year
    2025 to 2024 come from Small Mammal's one-time precipitation rebuild (run 40346798927, merged in PR
    #101), which blanks 442 site-months in 19 env files. 254 are released months with 1 to 89% of their
    days (its new 90%-of-days rule, audit finding SM-21). 188 are 2025-07 to 2026-05, which NEON still
    lists as PROVISIONAL and the rebuild did not pull (neonUtilities' default `include.provisional =
    FALSE`). Of the 60 lost site-years, 46 (2018 to 2024) fall to the 90% rule and 14 (every 2025 value)
    to the release cutoff. No kept month changed value and temperature is unchanged, so these env files
    now hold released-only precipitation beside provisional temperature for 2025-07 to 2026-05.

  Small Mammal's `data/` tree is identical at `08dc782`, `1dea916`, `28cbeb6` and `435a6cf`, and
  Breeding Birds PR 11 moves no Atlas annual value. The merge order is the last bullet of this entry.
- **CI and the refresh install from the dated snapshot only (commit `f4ad34b`, the suite ruling of
  2026-12-04).** shiny 1.15.0 reached CRAN on 2026-11-20. `setup-r` adds a moving CRAN mirror beside
  the dated RSPM, so pak took it for the bare `shiny` ref and `scripts/verify_manifest.R` stopped on
  "runtime package version drift: shiny=1.15.0 (manifest 1.14.0)" (run 47453414380). Every `setup-r`
  step (five in `ci.yml`, two in `refresh-data.yml`, one each in `regenerate-artifacts.yml` and
  `post-deploy.yml`) now sets `cran:` to the noble 2026-07-15 snapshot; no manifest package carries a
  version pin (metafor@5.0-1 stays, build only); the caches moved to `cascade-ppm-2026-07-15-v4` and
  `phenology-v2-seal1-ppm-2026-07-15-v2`. The earlier pins (`1ef9ab4`, `dc7c21c`) are gone: a pin on a
  version the repos serve as current leaves `DT@0.34.0` in `RemotePkgRef`, and rebuild stage 5
  (`scripts/write_manifest.R`, then `validate_manifest_policy()`, which needs `RemotePkgRef` to equal
  the package name) rejected it (run 47455002229). Run 47468646558 is green: shiny 1.14.0, bslib 0.11.0,
  plotly 4.12.0, DT 0.34.0 and rsconnect 1.10.1 all come from the snapshot, stage 5 reports 73 packages
  and 12 files, the artifacts reproduce byte for byte and the manifest semantically, so no CI file
  needed promoting. Not yet run with the new input: `refresh-data.yml` and `regenerate-artifacts.yml`
  (master or dispatch only). `post-deploy.yml` has no RSPM and installs nothing, so its `cran:` line is
  inert. No lane runs an older R or an older snapshot.
- **`scripts/build_cascade.R` summarise reassigning `precip`:** real, but it only changed a log line
  (BARR printed with 4 layers instead of 3; TOOL on the candidate). Nothing displayed or saved moves.
  PR #80 already fixes it (`precip_n`, commit `d0708cfb`).
- **App fixes (phone and copy, display only):** the pairings, twelve-pairings and codebook tables
  restack on phones; the About grid uses `minmax(0, 1fr)` (cards were 627 px wide on a 375 px phone);
  each pairing's note moves to its own row (the desktop table went from about 3,800 px to 1,000 px
  tall); missing numbers read as an en dash; the rendered em dashes in the pairing notes read as commas;
  the phone top bar, page padding, tab icon spacing and hero separator; long picker labels clear the
  dropdown arrow; 44 px tap targets for the phone CSV buttons, sort menu and checkbox; "Data through"
  dates read as months per product (`through_label()` in `global.R`).
- **Repo:** a quick-start README with a seven-step walkthrough and screenshots in `assets/` (outside the
  manifest, listed in `.rscignore`); the long-form methods moved verbatim to `docs/METHODS.md`;
  `DEPLOY.md` activation notes and `docs/project-status.md` brought up to date; `.gitignore` covers
  `rsconnect/` and `/scratch/`.
- **Tests:** a headless walk of all four tabs at 1440 and 375 px for SRER, HARV, STER (sparse: 3 of 12
  pairings have three or more shared years) and WOOD found no console errors, no page overflow and no
  zero-width widgets; the CSV and PDF downloads produce files. Local gates pass except two
  environment-only failures: `scripts/verify_manifest.R` (this Mac's package versions differ from the
  manifest; the policy and checksum checks pass) and `scripts/test_helpers.R` (the arm64 exact-zero
  fixture; all 237 checks pass with the scratch tolerance).
- **Not done (lead's call):** the plural agreement in two QC flag sentences ("1 year that have", in
  `R/cascade_helpers.R`, a lineage input); removing `prototypes/site-explorer` (5 MB, now its own repo);
  PR #82, which replaces master's 637-line `docs/neonize-playbook.md` with the merged canonical
  playbook (the hub roster has named this repo's copy the playbook home, and the Atlas review branch
  `automation/atlas-data-refresh`, since TG-Data-Apps #144 on 2026-10-27). Two gate and provenance
  questions: overrides key to sibling commits, so a docs-only sibling merge stales them although the
  data did not move (keying to the `meta$source_inputs` hashes would not); and 2025 annual temperature
  at 36 sites rests partly on PROVISIONAL months (NEON's RELEASE-2026 IS data end 2025-06), while
  `source_products` labels no climate release and reads Small Mammal's release as "unrecorded" although
  it now writes `data/bundle_meta.json`.
- **Merge order (recommended, 2026-12-04):** (1) #80, then this PR at once (#80 alone fails CI and the
  refresh install on shiny 1.15.0). (2) Dispatch `refresh-data.yml` with `publish` false: a read-only
  run of every gate against that hour's sibling heads, whose summary prints the override template. (3)
  The owner approves the seven rows; #81 is rebased on `master` (it and #80 both add
  `data/coverage-overrides.tsv`) and its rows replaced by that template. (4) Merge #81, then dispatch
  `refresh-data.yml` with `publish` true straight away; a sibling merge in between stales the keys, so
  hold sibling merges for that hour. (5) A person opens and merges the `automation/atlas-data-refresh`
  PR, and `post-deploy.yml` checks the live `built_when`. The 2026-12-12 run then starts from the
  approved baseline, and any merge to `master` before 2026-12-21 keeps the schedule alive. PR #82 stays
  held.

## 2026-10-26 [Claude]: Vegetation contract v3 and Small Mammal schema 2 support (on PR #80)

Lead on Claude Fable 5.1 at max; both coding workers on Opus 5.5 at medium. Both adapters
key on what the sibling bundles carry, so the Atlas works before and after the sibling PRs
merge, and the family built from today's siblings keeps every value and string: only the
build-input lineage moves, re-registered from `regenerate-artifacts.yml` run 40426856407
(pinned siblings, code head `17f9e57`) and promoted in the data commit that follows: every
table of `cascade.rds` identical, `cascade_meta.rds` identical except its lineage attributes,
`search_index.rds` identical except the bundle md5 it records, the codebook byte-identical,
and the manifest's packages identical (only the checksums of the changed files move).

- **Vegetation contract `NEON-VST-DP1.10098.001-v3`** (sibling PR #19, head `9340869`) is read
  on the plot-event path beside v2 (rulings V3-1 to V3-6, `R/source_adapters.R`):
  `supported_legacy_schema` takes the v2 vintage outcome, `held_snapshot_event_mismatch` is
  excluded, a `dataCollected=partial` event stays held under R7 whatever its support state (the
  sibling's channel-complete reading is counted in the hold token
  `excl_partial_hold_sibling_complete`), and the sibling's `superseded_in_event` and
  `duplicate_of_uid` row flags are counted, not applied (R2 stands). Dry run:
  `scripts/dryrun_vegetation_v3_adapter.R`, report `docs/VEGETATION-V3-DRYRUN-2026-10-26.md`.
  On PR #19's 42 bundles no site moves against v2 (3892 admitted, 493 absence and 1729
  excluded events, identical). Evidence for cass and hk: 53 sibling-complete partial holds
  (JERC 25, OSBS 25, YELL 3) and 342 duplicate-flagged rows inside the stand (BONA 315, TEAK
  26, UKFS 1). The committed family's Vegetation pin `5e73e0d` is the legacy shape, so the first
  refresh adopts the plot-event estimand and v3 at once (the deltas are the ones sized for v2).
- **Small Mammal bundle schema 2** (sibling PR #101, head `08dc782`: `gridCompletion`,
  `samplingImpractical`, `eventID` on every row) switches `mammal_cpue` to the sibling's
  month-adjusted index on the Atlas's own captures and effort: per plot-month, captures per 100
  trap-nights minus the site's calendar-month mean, averaged within the year; NA under 3 sampled
  months or 300 trap-nights. Every other mammal column stays pooled. The label, unit, coverage
  rule, caveat and codebook follow the shape, and the UI reads the basis from the committed
  signal unit (`per 100 TN` or `CPUE anomaly`). Dry run: `scripts/dryrun_mammal_index.R`, report
  `docs/MAMMAL-INDEX-DRYRUN-2026-10-26.md`: the pinned bundles reproduce all seven committed
  mammal columns; SRER matches the sibling's values within 0.05; finite mammal site-years go
  410 to 364 under schema 2 (26 sites, mostly 2020 and 2021 years trapped in 1 or 2 months), a
  drop the coverage gate will refuse at the first schema-2 refresh until an override approves it.
- Tests: `scripts/test_helpers.R` adds 5 vegetation and 5 mammal checks (the v3 ABBY fixture
  against an independently extended oracle; hand-computed plot-month anomalies). CI finding: the
  `discharge-feasibility-f0-synthetic` job takes 34 to 52 s; its one 15-minute cancellation
  (run 40403033258, attempt 1) was `setup-r` hanging on the R download, so the timeout stays.
- Next action: Tim merges #80, then the sibling PRs (Vegetation #19 after this lands), then the
  first refresh with #81's rows re-keyed and the mammal coverage override added.

## 2026-10-21 [Claude]: audit item 9 (review-branch refresh, coverage gate, one name, Vegetation plot-event adapter)

Update 2026-10-22: #75 merged to master. #76, #77 and #79 merged into each other's
stacked branches, not master, so PR #80 (`claude/atlas-veg-event-adapter` -> master)
lands all three; the three gate overrides are in their own PR, so Tim's merge is the
approval. Original plan: four stacked PRs, merged in the order #75, #76, #77, #79.
Model note: Fable hit its usage limit mid-session, so the plan was reviewed and the
work accepted on Opus 5.5 at max, as Tim approved. Every coding worker ran on Opus
5.5 at medium.

- **#75 `claude/atlas-refresh-review-branch`.**
  - `refresh-data.yml` now pushes the validated family to the fixed review branch
    `automation/atlas-data-refresh`, never `HEAD:master`. It force-pushes with a lease,
    preserves human review edits, requires a direct child of `BUILD_SHA`, and
    comments on an existing PR.
  - The `publish` input defaults to false.
  - Every artifact-hash seal now reads `SEAL_FAMILY_SHA` (`543fee44`) through
    `git cat-file`, so a refresh or a deploy-file edit no longer needs
    re-registration. The registries are `ci.yml` Seal-2,
    `test_phenology_adapter_v2.R` static-lock, the Discharge F1 scripts and
    `discharge-f1-inventory.yml`.
  - The Seal-2 legacy parity baseline is the frozen `cascade.rds` blob, checked
    against its registered digest. The CI F1 job materializes the frozen family
    read-only, and its mutation fixture now copies content only.
  - New `post-deploy.yml` requires the live About tab to show the committed
    `meta$built_when`.
- **#76 `claude/atlas-coverage-gate`.**
  - `scripts/check_coverage_regression.R` runs before staging in the refresh and
    regenerate workflows.
  - It refuses per-product drops of more than 10% in finite site-years or sites, a
    backward max year, and a lost product. Per vegetation site it refuses a basal
    area move over 15%, fewer than 80% of plots, a type flip, or finite to NA.
  - The only bypass is a row in `data/coverage-overrides.tsv` that names the exact
    baseline and candidate values and the candidate's sibling commit. Rows are
    single-use. (Since 2026-12-04 rows key to the sibling data identity instead of
    the commit; see the coverage-gate entry of that date.)
  - Measured on local current-sibling candidates: the bird max year (2025 to 2024)
    refuses, and Mosquito at the pre-fix `550f0bc` refuses (413 to 200 site-years).
    Current Mosquito holds at 413 site-years in the Atlas.
- **#77 `claude/atlas-naming-default-site`.** "NEON Cross-Product Response Atlas"
  everywhere it is displayed. The three lineage-locked headers keep the old name
  until a sanctioned rebuild. DEFAULT_SITE is SRER, with an announced
  JORN/ONAQ/SJER/MOAB fallback tested in `smoke_app.R`. The cover footer reads
  "seven of the nine explorer apps".
- **#79 `claude/atlas-veg-event-adapter`.** The event-aware Vegetation adapter
  (contract `NEON-VST-DP1.10098.001-v2`). Rules are in the PR body: per-channel
  admission by support state and reason, one latest admissible survey per plot,
  each stem over its own survey's area, partial surveys held. The legacy path is
  unchanged. The CI-regenerated pinned family is committed (run 39693565580), with
  every value identical to the frozen family plus 15 audit columns, schema v7.
  - Independent referee cedar (Opus 5.5 at max) gave ACCEPT WITH NOTES. Every
    headline value rests on the survey a VST specialist would pick, checked by hand
    on SOAP_059, KONZ_059, ABBY_007, BONA_088, JERC_001 and others.
  - Fixed from the referee: the later-hold count is now
    `veg_later_nonlogistical_hold_plots`, with a caveat saying it is a screen, not a
    disturbance count (2 of its 10 plots are established fires).
  - Follow-ups from the referee: D1 (the shrub-channel presence-conflict test
    should use joint shrub and tree presence) and D2 (the no-records branch should
    count spec-form rows only). Both move only `veg_class_shrub_ba_ha` (HARV -6.3%,
    GRSM -4.5%), with no headline value and no type flip.
- **First refresh with current Vegetation data.** The gate will refuse SOAP's basal
  area (23.41 to 19.01, the 2023 post-fire survey), JERC's plot count (29 to 20,
  partial surveys held) and the bird max year (2025 to 2024). Each passes only with
  reviewed override rows.
  - Exercised in CI: `regenerate-artifacts.yml` run 39695521433 (current siblings, head
    7edcf38) passed every contract and the app smoke on the v2 family, then printed
    `COVERAGE GATE: REFUSE (3 rule(s))` with paste-ready override rows.
  - Two earlier runs found and fixed a fourth drift: Breeding Birds now ships PUUM,
    and the test-owned parity read every sibling file without the reviewed 46-site
    scope. They also found a WOOD smoke assertion pinned to the legacy wording.
- **Conflict, for Tim: #78** (`claude/unruffled-rosalind-b13de9`, docs only, opened by
  another session) specifies a published-support gate.
  - Its receipt's v2 values are the supported-only outcome the audit forbids: STEI
    8.18 from 5 plots, and CPER, DCFS, NOGP and LAJA go to NA.
  - #79 keeps STEI at 18.01 from 37 and those four sites at their published values.
  - Recommendation: adopt #79's rule and keep #78's record corrections, for example
    areas differ at 35 of 41 in-scope sites, not 45 of 46.
- **Tim, dashboard and decisions:**
  - Merge the four PRs in order.
  - After #75 merges, apply a master ruleset: require a PR and the seven ci.yml
    checks, and block force-push and deletion.
  - Enable Issues for the post-deploy outage issue.
  - Approve or decline the override rows (bird, SOAP, JERC) when the first refresh
    proposes them.
  - Approve workflow runs on each automation PR update, because bot pushes do not
    start CI.
- **Held, for later:**
  - partial surveys (needs a per-channel completeness field from the Vegetation app);
  - stem matching by `tempStemID`;
  - "small tree" in both size specs;
  - the classifier's occupied-plot denominators;
  - an upper diameter screen (BONA has a 172 cm aspen).
  - Sibling-side items for cedar: the samplingImpractical-first short-circuit,
    `tree_records` ignoring status-only rows, and the snapshot keeping every row of
    an event.

Next action:
1. Tim merges #75, #76, #77 and #79 in order.
2. The next refresh (second Saturday, or a dispatch) stops at the coverage gate.
   Nothing is published, and its step summary prints the refusals and paste-ready
   override rows.
3. A person reviews those rows and commits them to `data/coverage-overrides.tsv`
   by PR.
4. Dispatch `refresh-data.yml` with `publish=true`. The gate passes, the
   `automation/atlas-data-refresh` review branch is proposed, and its merge is the
   deploy.

## 2026-10-21 16:05 MST [Claude] — Vegetation plot × event adapter specified; dry run sized the Driver value change; owner disposition pending (PR to `master`)

- Changed: added `docs/VEGETATION-V2-ADAPTER-SPEC.md` (the `cass` specification
  with the `hk` sign-off; recommended disposition ADOPT, two HOLD items),
  `docs/receipts/vegetation-v2-adapter-dryrun-2026-10-21.csv` (46-row per-site
  receipt with n on every number), `scripts/dryrun_vegetation_v2_adapter.R` (the
  dry-run prototype; not a build step, not in `DEPLOY_APP_FILES`, not in
  `LOCAL_BUILD_INPUT_PATHS`, writes nothing under `data/`), and one
  Driver-implication-backlog row in `docs/NEON-SUITE-LEARNING-LOOP.md`. Nothing
  under `data/`, `R/`, `manifest.json`, `scripts/build_cascade.R` or any workflow
  changed; the five canonical hashes are unchanged (cascade `dababae4…`, search
  `a7aa0d5e…`, meta `6ed4fd96…`, codebook `a79cc754…`, manifest `98bad5c4…`).
  `.claude/agents/LESSONS.md` is deliberately untouched because PRs #75, #76 and
  #77 all append to it; the lesson is recorded in this entry.
- Learned: (1) under a per-event adapter the value movement is a SUPPORT story,
  not an area story. Every 2014–2019 plot-event is `held_opportunity_unknown`
  because NEON published no `samplingImpractical` / `dataCollected` before 2020,
  so a plot's latest supported census is always 2020–2024 and 641 of 1,438
  record plots have none; the per-event area itself differs from the legacy plot
  table at only 11 stand plots across 8 sites. (2) Vegetation `main` moved again
  on 2026-10-20 (`dc7684c`, its PR #17) while the handoff still named `53667a1`;
  the `data/sites` tree is identical at both (`8d6e2377…`), but between the
  pinned `5e73e0d` and that tree the `trees` rows also changed at CPER, DSNY,
  HARV, MOAB and OSBS, so "same rows" held only for 36 sites. (3) The
  2026-09-24 "areas differ at 45 of 46 sites" figure is corrected to 35 of 41
  in-scope sites (42 bundles exist; PUUM is out of scope). (4) A dry-run harness
  that routes the legacy schema through the unchanged production helpers proves
  itself first: it reproduced all 17 committed `veg_*` fields at 46 sites within
  1e-12 before any v2 number was trusted.
- Test process: cwd = this worktree at `543fee4`; Windows 11, R 4.6.1, dplyr
  1.2.1 (NOT the canonical Ubuntu R 4.5.2 runtime); three sibling checkouts
  fetched detached at depth 1 by full SHA into the session scratchpad
  (`5e73e0dde5cc…`, `53667a17a50f…`, `dc7684c138e1…`); command
  `Rscript --vanilla scripts/dryrun_vegetation_v2_adapter.R <out> legacy=pinned_5e73e0d=<path> v2=mid_53667a1=<path> v2=main_dc7684c=<path>`.
  Expected legacy-path parity PASS: actual PASS (17/17 fields, 46 sites).
  Expected 0 `UNEXPLAINED` reason-ledger rows: actual 0. Result on the current
  source: 36 of 36 both-finite sites move (median |Δ| 7.9 %, p90 36.8 %, max
  54.4 % at STEI), 0 forest/shrubland flips, 4 sites to
  `unsupported-no-supported-event` (CPER, DCFS, NOGP, LAJA), WOOD stays `NA`,
  stand plots 1,169 → 624; primary v2 identical on `53667a1` and `dc7684c`.
  Sensitivities: A (relax `held_metric_invalid`) moves 28 sites, B (disjoint
  growth forms) 0, C (sampled-absence zeros in the mean) 12. No artifact
  generated. `git diff --check` clean on the committed files.
- Evidence invalidated: none (documentation, receipt and dry-run script only).
- Artifacts: unchanged.
- Failure/cleanup: none; no lock, no pending stage; the scratchpad clones are
  outside the repository.
- Residual risk: the dry run is not the canonical runtime; the production
  adapter, its independent oracle and fixtures, and the regenerated family are
  unbuilt; the Vegetation default branch keeps moving, so any implementation must
  name an exact commit, never `main`; `server.R` renders nothing for the new
  status tokens until it learns them, and its About sentence about sampled zeros
  becomes false under v2 — both wait for PR #77.
- Lesson for `.claude/agents/LESSONS.md` (append after #75–#77 merge):
  `[2026-10-21] cass · confirmed · When a sibling moves from plot grain to plot × event grain, SIZE the change before choosing a rule: the per-event AREA denominators moved 11 stand plots at 8 sites, but the published SUPPORT states (every pre-2020 event unknown) moved all 36 sites and held 4. A dry-run harness that first reproduces the committed values through the unchanged production helpers is what makes the v2 numbers trustworthy; without that gate the "impact" is an unvalidated reimplementation.`
- Next action: the owner fills §10 of `docs/VEGETATION-V2-ADAPTER-SPEC.md`
  (recommended ADOPT; H1 and H2 HOLD); then, after #75–#77 merge, the
  implementation PR (v2 route + oracle + fixtures + schema bump + `server.R`
  tokens), `regenerate-artifacts.yml` with `siblings=current`, and
  re-registration of the eight registries and the spec chain.

## 2026-10-20 [Claude]: the app simplified to four tabs (PR to `master`)

The visitor surface was rebuilt on branch `claude/simplify-2026-10-20` from the
card-by-card plan in `docs/SIMPLIFY-PLAN-2026-10-20.md` (the MSC plot-catalog
method): four tabs (This site, One pairing, All sites, About), SRER opens first,
one name (NEON Response Atlas), a counts-first line in the hero, the twelve
pairings as one plain table, the two judged pairings as the All sites headline, the
four plain lines (Shows, Example, From, Cannot) under every chart, and the Search
and QC tabs folded into All sites and About. The pulse tracer and the lag-and-season
explorer are archived under `docs/history/archive/`. No scientific artifact, helper,
script or workflow changed; `manifest.json` carries refreshed checksums for the
changed deploy files only, and `scripts/smoke_app.R` names the new output ids.
Gates run locally on 2026-10-20: parse, `trusted_publish.py update-manifest`,
`smoke_app.R` (510 rows, 12 associations), `test_boot_integrity.R` (12 fixtures,
6 cuts), `git diff --check`, and a browser pass at 375 and 1440 px on SRER, SCBI
and WOOD. CI on PR #74 is red on the hash registries by design: `manifest.json`
moved from `f4c29889...` to `98bad5c4...`, and that value is frozen in
`ci.yml`, `discharge-f1-inventory.yml`, `test_phenology_adapter_v2.R`,
`discharge_f1_contract.py`, `verify_discharge_f1_inventory.py` and the three spec
tables (the second-order `SPEC_BLOB`/`SPEC_SHA256` chain follows); the Claude
session was refused that re-registration by its permission classifier, so the
owner runs the recipe in the PR description, as cd3a9d9 did. Next action: after the merge, confirm the Connect app serves the four
tabs and the cover reads "seven living records"; then the Wave 2 pipeline items
(coverage-regression gate, `publish` default, review-branch migration).

## Canonical Driver artifact state

**Release-validation state on `master`: RELEASED AND PUBLICLY VERIFIED as of
2026-07-18.** The owner approved Ubuntu 24.04 with R 4.5.2, the pinned
2026-07-15 Posit snapshot, OpenBLAS `Haswell`, and one BLAS/OpenMP thread as the
canonical release-byte platform. The exact Ubuntu byte gate remains authoritative.
Windows remains a strict schema/class/attribute/key/text/source/support/decision
oracle with only explicitly named bounded full-precision numeric diagnostics. No
scientific value is rounded and no decision, support, checksum, or provenance gate
is weakened.

The promoted Ubuntu candidate family was copied locally as one unit, with
`manifest.json` copied last. Source and destination SHA-256 values match the table
below; the codebook is unchanged. Local R/Python provenance fixtures, manifest
verification (73 packages/12 files), the complete seven-repository raw-source
oracle, boot-integrity faults (12 malformed/mutated fixtures and six promotion
cuts), app smoke (510 annual rows/12 associations), workflow receipt fixtures,
JavaScript syntax, YAML/pin review, and whitespace checks pass.

GitHub Actions run `29632690022` on head `5effe239` passed the complete nine-stage
build, every raw-source/scientific contract, manifest verification, boot-integrity
fixtures, and app smoke. It then failed the unchanged exact-byte gate because all
three RDS files differed while the CSV codebook matched; semantic-manifest and
whitespace gates correctly skipped. The earlier producer run and this run used the
same runner image, R, OpenBLAS/LAPACK versions, package graph, sources, and writer
code. The remaining unpinned dimension was OpenBLAS host-CPU kernel/thread choice.
GitHub Actions run `29644372306` on head `8ca35a2` then loaded
`OpenBLAS core=Haswell threads=1` under DYNAMIC_ARCH, reproduced all four scientific
artifacts exactly, and passed the semantic-manifest and whitespace gates after the
complete build. The fail-only diagnostic correctly skipped and the run retained zero
artifacts; that temporary upload is now removed.

The diagnostic-free code/workflow head `526dd3bb2b9f6ad7170bd0af54bf25753ed6e3dd`
then passed GitHub Actions run `29644970791` twice on independent fresh runner
attempts (jobs `88081588746` and `88083964830`). Both attempts passed the loaded
Haswell/one-thread guard, all nine build stages, every source/scientific contract,
the unchanged exact-byte gate, semantic manifest comparison, and whitespace. The
second receipt was `OpenBLAS core=Haswell threads=1 config=OpenBLAS 0.3.26
NO_LAPACKE DYNAMIC_ARCH NO_AFFINITY Haswell MAX_THREADS=64`; the run retained zero
artifacts. This completes the required two-run deterministic release proof.

The evidence-only PR head `080673257edcc320c8a811d4bd481eb17279ebfe` passed
run `29646272806` (job `88084946603`) before PR #4 merged into `master` as
`430b0b03642fb9aa42e71de5118b460094d5a20a`. Post-merge master run
`29646451583` (job `88085414025`) passed the same loaded-runtime, nine-stage,
exact-byte, semantic-manifest, and whitespace gates. GitHub Pages reported status
`built` for that exact merge commit, the repository description/homepage now point
to the Response Atlas and its Pages URL, and the live cover, social image,
desktop/mobile layout, console, and all 12 unique public HTTP links passed final
verification.

The cross-platform diagnosis remains part of the audit record: one root family
diff from RDS native-encoding headers plus last-bit OLS/QR, correlation, and
REML/t arithmetic propagates through search/meta fingerprints. On the promoted
family the Windows source oracle reports `greenup_doy_additive` maximum absolute
delta `1.8474111129762605e-13` under its sole `1e-12` diagnostic; the primary
estimator and ten strict fields remain at `1e-15`, and all finite patterns, keys,
support, signs, votes, tiers, sensitivities, and decisions remain exact.

### Canonical Ubuntu release family (two clean pinned-runtime passes)

| Artifact | Bytes | MD5 | SHA-256 |
|---|---:|---|---|
| `data/cascade.rds` | 110113 | `6f67ef73a8ec1b478cf72eef5152dacb` | `47b98e48ebf3891c151588c87691fee63760bdf8b66196dc4e7ffa3d0ae1f3fe` |
| `data/search_index.rds` | 18319 | `b11a4be96d406131305de5f1885cdbc5` | `a11a072d331afc72fe04aeedfe200bfab28a3122f59dfd556ee78901c0374f0e` |
| `data/cascade_meta.rds` | 2482 | `84d2ee047fff438e9db3e8d5dce7760f` | `00120c52a156fffe49146d952cfc3b871805ce8911869374e51fa2ac5b8d14de` |
| `data/neon-cascade-codebook.csv` | 15080 | `9f970cd051b1743cc3b45b4bf61e5eb8` | `a79cc754a0d984e8593fdbf84ccde518a6a6416a7bfbbc86d87e9de49a4138c3` |
| `manifest.json` | 228559 | `b3d9fb8526e0e23ee90546745a718985` | `92b46277d4aa9cee08941855a3693296298c14c74c774d7b5452f93a63441e79` |

### Historical validated five-file generation (not current HEAD evidence)

| Artifact | Bytes | MD5 | SHA-256 |
|---|---:|---|---|
| `data/cascade.rds` | 110131 | `8a28bc7e9188dbb4bed639f0fa4ec9ec` | `5453e448cd5f1ea82a0844425a61bbf5ed5d15ddcd57f35f3eaedbed68097845` |
| `data/search_index.rds` | 18318 | `28de029bb7fe9ac6abcd0d0b9396b399` | `1e3449cfee4ebb8d41c40ce0f1544f210c8ae1ea671cb33e0f57777221a0ce1d` |
| `data/cascade_meta.rds` | 2484 | `bb2066295994b9d0e4137221f187b932` | `7e1aef4fc614c0cfbe9a7646b974ecd8bf520c1af8db762f51abccf2c6c5f8f4` |
| `data/neon-cascade-codebook.csv` | 15080 | `9f970cd051b1743cc3b45b4bf61e5eb8` | `a79cc754a0d984e8593fdbf84ccde518a6a6416a7bfbbc86d87e9de49a4138c3` |
| `manifest.json` | 210836 | `7ada31ae9ff396e5e06a9c53c11daeb0` | `b1851e53d1796f4989a2f46b39df02577ae95bc92c9aeca5d67549dbc62c0150` |

The two post-merge authoritative Windows rebuilds at 2026-07-17 13:59 MST
produced these exact bytes for all five files. They are superseded by the
canonical Ubuntu family above and remain audit history only, not current live or
release-byte evidence. The builds used 364 archived RDS inputs from these
immutable source commits:

| Product | Commit |
|---|---|
| small mammals | `d2a53282637e4dbd7e5ebef7f64665fa27028531` |
| plant diversity | `73c92c6c67f7c982eaae76950f718ce932ff7a52` |
| vegetation structure | `5e73e0dde5cc9cb1936dc0c589475ca23b5ee8df` |
| breeding birds | `efda16ec27c745efbb738c9e920c72fd85373664` |
| plant phenology | `81e339e9ed6f34d3d04ca45a7030fea51c4147a5` |
| mosquitoes | `79244c8bc252bed1f6c00ca2a76f049fadfa80ed` |
| ground beetles | `0ac67f842642e552153ddaf728798759744fc15d` |

### Dated evidence established

| Date | Scope | Validated result | Limits/notes |
|---|---|---|---|
| 2026-07-17 13:59 MST | Post-merge authoritative build and determinism | Two consecutive nine-stage Windows rebuilds passed and produced the historical five-file family above. | Superseded for current HEAD by later writer/policy/search-builder changes; retain as historical evidence only. |
| 2026-07-17 12:15 MST | Earlier authoritative build and determinism | Two consecutive full rebuilds passed all nine stages, promoted, post-verified, and produced byte-identical five-file families. | Its earlier manifest hash is preserved in the 12:15 ledger; this family was superseded by the 13:59 row above. |
| 2026-07-17 12:15 MST | Independent live-root and science audit | `test_helpers.R`, `verify_manifest.R`, `test_manifest_compare.R`, `test_boot_integrity.R`, and `smoke_app.R` passed. Contracts covered 510 annual rows, 46 sites, 552 links, 73 trusted packages, 12 deploy files, 12 malformed/mutated boot fixtures, and six ordered promotion cuts. | Windows rejected startup `C.UTF-8`; the runtime selected a real UTF-8 locale and the cross-locale reopen passed. |
| 2026-07-17 12:15 MST | Failure safety | Invalid `CASCADE_ROOT` failed before promotion with unchanged hashes; all four direct writers rejected a missing generation capability; a controlled copy-3 promotion failure restored all five prior files exactly; owned lock/stage/backup/pending state was clean. | Hard process kill and power-loss limits remain as described below. |
| 2026-07-17 12:15 MST | Static/workflow/security | All 22 R files parsed; JavaScript, Python, Python fixtures, both workflow YAML files, 13 SHA-pinned action references, workflow receipt fixtures, manifest fixtures, remote-font scan, deploy regular-file scan, and `git diff --check` passed. | R printed two non-fatal native-encoding warnings during a direct parse probe; use the UTF-8 parse pattern documented below. |
| 2026-07-17 12:15 MST | Final browser and accessibility QA | Desktop 1280×720 and mobile 390×844 passed navigation, search, theme, the four Plotly outputs, QC/About, keyboard alternatives, live regions, responsive overflow, and representative screenshots. Required arrows/dashes/degrees/curly quotes rendered; WOOD was withheld with exact metadata; no unexpected console warning/error was observed; all 36 observed boot assets were local. | Browser coverage is broad but finite; external reference anchors are navigation links, not boot dependencies. |
| 2026-07-17 12:15 MST | Handoff/hygiene | The verified four-file `scripts/__pycache__` residue was removed; no rebuild listener, lock, pending, backup, stage, temp config, or reparse point remained. `AGENTS.md` now requires every session to record learnings and test process here. | Existing broad product changes and the tracked deletion of `scripts/_diag_seasonal.R` were preserved. |

## Session start protocol

1. Read root `AGENTS.md` and this file completely. For suite-relevant work,
   also read the [NEON suite learning loop](NEON-SUITE-LEARNING-LOOP.md).
2. Run `git status --short`. Inspect relevant diffs before editing. Existing changes
   belong to the user or another session unless proved otherwise.
3. Check whether `.cascade-rebuild.lock` exists. Read its `owner.txt`; do not remove
   the lock merely because it exists. Confirm that its recorded process is no longer
   running before explicitly removing a stale lock.
4. Check for another active agent/process working on the same files. Never edit the
   rebuild's captured code surface while a rebuild is running: it intentionally
   detects byte or inventory changes and fails.
5. Read the newest dated evidence, unresolved failures, and residual risks here.
   Select the next unchecked matrix row rather than repeating completed work without
   reason.
6. Establish the Windows/R and source-repository environment below. Do not put
   credentials in commands, logs, this file, or repository files.
7. Hash the five live generated files before any failure-path test so "unchanged" or
   "rolled back" can be proved rather than assumed.

## Current Windows and R environment

The validated local setup is Windows PowerShell with:

```powershell
$repo = 'D:\Git\NEON-Driver-Cascade'
$rscript = 'C:\Program Files\R\R-4.5.2\bin\Rscript.exe'
Set-Location -LiteralPath $repo

$env:R_LIBS = 'C:/tmp/cascade-r-lib'
$env:RENV_PATHS_CACHE = 'C:/tmp/cascade-renv-cache'
New-Item -ItemType Directory -Force -Path $env:RENV_PATHS_CACHE | Out-Null

$gitUsrBin = 'C:\Program Files\Git\usr\bin'
if (-not (Get-Command sha256sum -ErrorAction SilentlyContinue)) {
  if (-not (Test-Path -LiteralPath "$gitUsrBin/sha256sum.exe")) { throw 'sha256sum is required' }
  $env:PATH = "$gitUsrBin;$env:PATH"
}
```

The local library has contained the complete application/build graph, including
`shiny`, `bslib`, `bsicons`, `dplyr`, `plotly`, `htmltools`, `htmlwidgets`,
`shinyjs`, `shinycssloaders`, `DT`, `tidyr`, `stringr`, `tibble`, `metafor`,
`rsconnect`, and `jsonlite`. Verify rather than assume that this remains true.

Windows may emit `LC_*`/`C.UTF-8` startup warnings. **They are causal, not
harmless:** on this host they leave `LC_CTYPE=C`, and R text marked `unknown` can
then be transliterated or corrupted by `enc2utf8`, `htmltools`, `jsonlite`, or CSV
writing. Runtime startup must call the repository UTF-8 activation helper and prove
`l10n_info()[["UTF-8"]]` is true. Standalone loading of repository R code should use:

```r
eval(parse(file = path, encoding = "UTF-8", keep.source = FALSE), envir = .GlobalEnv)
```

Direct `source(..., encoding = "UTF-8")` can still warn or corrupt nested source
text under the startup C locale. CSV generation temporarily activates a real UTF-8
`LC_CTYPE`, writes, verifies RDS/CSV parity, and restores the caller locale. Treat
any inability to activate UTF-8, any C0/C1 control, U+FFFD, unknown-marked non-ASCII
text, or cross-locale reopen failure as a real failing gate.

Endpoint security on this workstation may deny Codex's WindowsApps `pwsh.exe`
launcher with `CreateProcessAsUserW ... Access is denied`. Invoking
`C:\Windows\System32\WindowsPowerShell\v1.0\powershell.exe` explicitly has
worked. Treat this as an orchestration-path issue, not an application or test
failure; ask the owner to intervene only if the explicit system shell is also
blocked.

The reproducible workflow repository is the dated Posit Package Manager snapshot:

```text
https://packagemanager.posit.co/cran/__linux__/noble/2026-07-15
```

This is a dated repository snapshot, not a cryptographic content-hash guarantee.
That distinction remains a residual supply-chain risk.

### Manifest/network interpretation

`rsconnect::writeManifest()` can require reachable CRAN/Posit repository metadata
even when every package is installed locally. The approved dated repository must
be reachable during generation.

Every manifest is independently validated before any semantic normalization:

- the outer package-record `Repository` must be a scalar HTTPS URL on the trusted
  host allowlist;
- `description.Repository` must be scalar `CRAN` or `RSPM`;
- the five core fields `RemoteType`, `RemoteRepos`, `RemotePkgRef`, `RemoteRef`,
  and `RemoteSha` are all absent or all present with exact standard values;
- an `RSPM` description requires all five core fields and exact
  `RemoteRepos=https://packagemanager.posit.co/cran/__linux__/noble/2026-07-15`;
- `RemotePkgPlatform` is optional, but only beside the complete core and only as
  `x86_64-pc-linux-gnu-ubuntu-24.04`; named null, partial, malformed, near-miss,
  wrong-OS, or rogue provenance fields fail closed; and
- package graph, versions, R compatibility, deploy surface, and checksums remain
  exact policy gates.

After both records pass independently, the comparator may normalize the two
trusted standard-CRAN representations. `RemoteSha == Version` remains reference
metadata, not an independent package-content digest.

The sole permitted post-write change is the root manifest locale token. The writer
accepts only the exact rsconnect output tokens `en_US` or `C`, requires one canonical
root line, normalizes it to `en_US`, reparses, and proves every other parsed field
is identical. It never rewrites package provenance. R comparator fixtures and the
independent standard-library Python publisher fixtures enforce the same policy.

An outer `Repository: null` is **not** permission to:

- accept a null or untrusted outer repository value;
- relax `scripts/manifest_policy.R` or the trusted standard-CRAN policy;
- hand-edit `manifest.json`;
- omit manifest verification; or
- claim that installed package files alone prove reproducibility.

Repair repository access/configuration or the writable cache and rerun the complete
authoritative rebuild. Record the failing stage and confirm whether the five live
artifacts remained unchanged.

## Seven source repositories and safe Git access

The canonical sibling root in the current local environment is:

```text
C:/Users/tsgil/OneDrive/Documents/VGS - R
```

It must contain these seven expected named repositories. Additional sibling
directories are not consumed or rejected:

1. `App-NEON-Small-Mammal-Tracker`
2. `NEON-Plant-Diversity`
3. `NEON-Veg-Structure`
4. `NEON-Breeding-Birds`
5. `NEON-Plant-Phenology`
6. `NEON-Mosquito-Pulse`
7. `NEON-Ground-Beetle-Tracker`

Git may reject OneDrive-owned repositories as dubious. Never use
`safe.directory=*` and never weaken the machine-wide Git configuration. Create a
session-owned, narrowly scoped global config and an empty excludes file:

```powershell
$sourceRoot = 'C:/Users/tsgil/OneDrive/Documents/VGS - R'
$sourceRepos = @(
  'App-NEON-Small-Mammal-Tracker',
  'NEON-Plant-Diversity',
  'NEON-Veg-Structure',
  'NEON-Breeding-Birds',
  'NEON-Plant-Phenology',
  'NEON-Mosquito-Pulse',
  'NEON-Ground-Beetle-Tracker'
)
$runTag = [guid]::NewGuid().ToString('N')
$gitConfig = "C:/tmp/cascade-gitconfig-$runTag"
$emptyIgnore = "C:/tmp/cascade-empty-ignore-$runTag"

New-Item -ItemType File -Force -Path $emptyIgnore | Out-Null
git config --file $gitConfig core.excludesFile $emptyIgnore
foreach ($name in $sourceRepos) {
  git config --file $gitConfig --add safe.directory "$sourceRoot/$name"
}
$env:GIT_CONFIG_GLOBAL = $gitConfig
$env:CASCADE_ROOT = $sourceRoot
```

Keep these values alive for the entire rebuild. In a `finally` block, after all
child processes have exited, restore any prior `GIT_CONFIG_GLOBAL` and
`CASCADE_ROOT` values and remove only the exact session-owned `$gitConfig` and
`$emptyIgnore` files. Do not delete another session's config or broad temp paths.

The initial conservative cleanliness gate checks both `data/sites` and `data/env`
across all seven repositories. The immutable Git-object archive includes
`data/sites` for all seven repositories and additionally `data/env` only for the
mammal repository. The build also validates the seven canonical origins, records
exact commit IDs, extracts those exact Git objects with `git archive` into an
isolated source snapshot, and verifies the extracted bytes. Later stages use that
immutable snapshot through `CASCADE_ROOT`, not the mutable sibling worktrees.
Unrelated editor metadata outside both checked data scopes is intentionally inert.

## The only authoritative generation flow

Run from the repository root after the environment and source access are ready:

```powershell
& $rscript --vanilla scripts/rebuild_all.R
if ($LASTEXITCODE -ne 0) { throw "cascade rebuild failed: $LASTEXITCODE" }
```

Do not run `build_cascade.R`, `build_search_index.R`, `cascade_meta.R`, or
`write_manifest.R` separately against the live repository. Their generation guard
exists to prevent an unvalidated mixed artifact family.

`scripts/rebuild_all.R` performs the following nine stages in one isolated
generation:

1. build cascade bundle;
2. activate the exact immutable seven-repository source snapshot and build search
   index;
3. build companion meta-analysis;
4. run artifact/scientific contracts;
5. write the lean deploy manifest;
6. verify the complete deploy manifest;
7. reject malformed and mixed runtime generations;
8. load and smoke-test the exact staged application; and
9. reverify the manifest after application smoke.

The rebuild holds the atomic repository-local `.cascade-rebuild.lock`. It snapshots
the complete code surface as raw bytes before staging:

- all files under `R/`, `scripts/`, and `www/`, excluding Python bytecode caches;
- top-level `global.R`, `ui.R`, `server.R`, `.gitattributes`, `.Rprofile`, and
  `renv.lock` when present.

Any path or byte change in that surface during the run causes a deliberate failure.

Only after every staged check passes are these five files promoted:

1. `data/cascade.rds`
2. `data/search_index.rds`
3. `data/cascade_meta.rds`
4. `data/neon-cascade-codebook.csv`
5. `manifest.json` **last**

Each output first goes to a checksum-verified same-volume pending file. The live
family is backed up, promotion is verified, and `manifest.json` is checked once
more against the live root. An ordinary promotion error rolls all five files back
and verifies the prior hashes.

A power loss or hard process kill cannot make five filesystem entries transactionally
atomic. Manifest-last ordering and the boot checksum guard instead ensure a mixed
family refuses to boot before any generated RDS is deserialized. After such an
interruption, do not hand-repair individual artifacts; inspect/clear only a proven
stale lock and rerun the complete rebuild.

## Locked scientific behavior

These values are deliberate regression pins. Change them only after rechecking the
raw source oracle, updating the focused contracts, successfully rebuilding the
whole artifact family, and recording the evidence here.

### Small-mammal trap effort and duplicate events

The six allowed `trapStatus` tokens are literal after trim/lowercase normalization:

| Literal token | Meaning | Trap-night weight |
|---|---|---:|
| `1 - trap not set` | trap not set | 0 |
| `2 - trap disturbed/door closed but empty` | disturbed or door closed empty | 0.5 |
| `3 - trap door open or closed w/ spoor left` | door open/closed with spoor | 0.5 |
| `4 - more than 1 capture in one trap` | multi-capture row | 1 |
| `5 - capture` | capture | 1 |
| `6 - trap set and empty` | trap set empty | 1 |

Canonical coordinates `A`-`J` by `1`-`10` normally represent one physical trap. A
duplicated canonical event is grouped by
`year|nightuid|plotID|trapCoordinate` and then resolved only by the rules below.

A duplicated canonical group collapses to one trap-night only when:

- every status is 4 or 5;
- at least one row has status 4;
- every tag is present and tag values are unique;
- every reviewed-marker value is zero; and
- every row has the same `collectDate`.

A reviewed double-trap group sums row weights only when:

- it has exactly two rows;
- both rows have the same nonzero reviewed marker;
- neither row has status 4;
- both rows have the same `collectDate`; and
- the subset of tags that are present contains no duplicate value.

Only the first case collapses effort to one while preserving distinct capture rows;
only the second sums row weights. Merely containing a marker is insufficient. The
two reviewed marker substrings are:

- `trap accidentally double set`
- `double trap method (two traps set at each location)`

Placeholder coordinates `AX`-`JX`, `X1`-`X10`, and `XX` remain row-level uncertain
effort because the token cannot identify a physical trap. Any other duplicated
canonical pattern fails closed.

Exact mammal contract pins:

| Measure | Locked value |
|---|---:|
| placeholder rows | 376 |
| multi-capture events | 392 |
| reviewed double-trap events | 2 |
| same-night repeated-tag groups | 79 |
| same-event repeated-tag groups | 0 |
| `mammal_same_night_tag_coordinate_conflicts` (repeated-tag groups containing a duplicate coordinate) | 0 |
| tagged half-effort rows | 10 |
| untagged status-5 rows | 1 |

The coordinate-conflict value of zero means every one of the 79 repeated-tag groups
uses distinct coordinates for its repeated occurrences. It does not mean the tag
appeared only once that night; do not paraphrase it into a different rule.

### WOOD vegetation design

`WOOD` is the one reviewed unsupported vegetation design. It intentionally fails
closed because all qualifying source records use unmatched plots. Exact pins:

| Measure | Locked value |
|---|---:|
| expected basal area | `NA` |
| expected vegetation type | `NA` |
| used/expected plots | 0 |
| source record plots | 14 |
| matched record plots | 0 |
| area-eligible plots | 0 |
| unmatched record plots | 14 |
| unmatched record rows | 452 |
| unmatched qualifying source rows | 411 |
| design status | `unsupported-unmatched-plots` |

The exact unmatched plot IDs are:

```text
WOOD_008, WOOD_009, WOOD_012, WOOD_014, WOOD_015, WOOD_016, WOOD_018,
WOOD_019, WOOD_045, WOOD_056, WOOD_057, WOOD_061, WOOD_070, WOOD_071
```

Do not impute plot area, emit a partial-site estimate, invent basal area/type, or
treat an unmatched or absent plot record as zero. `NA` plus
`unsupported-unmatched-plots` is the valid reviewed outcome, not a failing result
to "fix."

### Breeding Birds Pass 7 sibling contract (production verified; ingestion held)

The official `DP1.10003.001` `RELEASE-2026` package is complete and public. Run
`30454799557` produced, independently validated, and published the exact 47-site
candidate. Recovery PR #3 preserved candidate tree
`61cd60092c87e2e127e0baeef9ae3a1f0447b8f3` and merged the byte-identical release
as scientific/runtime authority
`97c3e4c25b69068c7d8b3d56bc3da3bc019e5097`.

| Measure | Locked value |
|---|---:|
| bird/Search-site/cross-site-export roster | 47 rows on every surface |
| valid physical counts | 26,365 |
| supported-zero physical counts | 117 |
| supported point-years | 24,509 |
| supported-zero point-years | 79 |
| cross-site analysis window | 2017–2024 inclusive |
| common rarefaction target | 90 valid physical counts |
| temperature source support | 47/47 sites |
| complete realized-month temperature support | 45/47 sites |
| incomplete sites | `BARR`, `TOOL` |
| realized-month support at each incomplete site | 1/2; aggregate `NA`; no imputation |

Source availability and estimand completeness are separate fields. `BARR` and
`TOOL` remain in every bird, Search-site, and export roster and are omitted only
from the finite-temperature view. A supported-zero physical count and a
supported-zero point-year are distinct opportunity states; neither may be
manufactured from missing detections or absent visits. The exact 2017–2024 window,
90-count target, eligibility predicate, and support fields remain aligned across
app, Search, visual marks, codebook, and exports.

The fixed disposition is **`CONTEXT / HOLD DRIVER INGESTION / NO DRIVER BYTE
CHANGE`**. Rarefied community context and birds per count remain descriptive; they
do not authorize causal, abundance, population, density, occupancy, breeding-
status, territory, or forecast claims. Future Driver use requires a pinned
independent adapter, measured eligible joins/support, a registered mechanism, and
old/new parity during suite synthesis.

## Completion test matrix

"Done" means every applicable row below has dated evidence for the final unchanged
code/data state. This table now reports current applicability; historical detail
remains in the dated ledger. Run in order after the blockers are corrected. A later
code change invalidates earlier build, determinism, browser, and manifest evidence.

| Order | Gate | Status | Date | Generation / evidence |
|---:|---|---|---|---|
| 1 | Worktree ownership | PASS | 2026-07-18 | Clean synchronized `master`; PR release branch deleted remotely; no rebuild process, conflicting editor, or unrelated worktree change remains. |
| 2 | Static syntax | PASS | 2026-07-17 | 22 R files parsed as UTF-8; `node --check`; both Python files compiled in memory; Python fixtures passed. |
| 3 | Workflow policy | PASS | 2026-07-18 | Both YAML files safe-loaded; all 13 final `uses:` values are full lowercase 40-hex pins; receipt self-test passed; the temporary diagnostic upload is removed. |
| 4 | Text hygiene | PASS | 2026-07-18 | Release and closeout documentation pass `git diff --check` plus strict UTF-8/LF/no-BOM checks; no repository bytecode, lock, stage, backup, pending, temp config, or credential residue. |
| 5 | Authoritative build | PASS | 2026-07-18 | Diagnostic-free head `526dd3b` passed twice in run `29644970791`; final PR head `0806732` passed run `29646272806`; merged master `430b0b0` passed run `29646451583`, including all nine stages, exact scientific bytes, semantic manifest, and whitespace. |
| 6 | Independent live-root checks | PASS | 2026-07-17 | Promoted family passed the complete seven-source oracle, manifest verification/comparison, Python publisher fixtures, boot integrity, app smoke, and workflow receipt fixtures. |
| 7 | Determinism | PASS | 2026-07-18 | Two independent fresh attempts of run `29644970791` on unchanged head `526dd3b` loaded the pinned Haswell/one-thread runtime and reproduced exact artifact bytes plus manifest semantics. |
| 8 | Pre-promotion failure safety | PASS | 2026-07-17 | Historical controller test passed; current Windows stage-5 failure also began no promotion and left all five hashes unchanged. |
| 9 | Promotion rollback safety | PASS | 2026-07-17 | Historical controller test restored exact prior bytes/hashes 5/5; promotion controller code has not changed. |
| 10 | Writer capability guard | PASS | 2026-07-17 | All four direct writers rejected missing generation capability; SHA-256 for all five live release files remained unchanged. |
| 11 | Browser QA | PASS | 2026-07-18 | Historical interactive app QA remains valid; deployed Pages cover passed at desktop 1265x720 and mobile 390x844 with stable zero overflow, correct canonical/OG/Twitter data, 1734x907 social asset, no console warning/error, and 12/12 unique public HTTP links returning 200. |
| 12 | Final state | PASS | 2026-07-18 | PR #4 merged as `430b0b0`; master CI and Pages build passed; repository description/homepage and the public cover/share card are live and verified. |

### Static and focused commands

With `$rscript` and `R_LIBS` already established:

```powershell
$env:RFILES = ((rg --files -g '*.R') -join ';')
& $rscript --vanilla -e 'for (f in strsplit(Sys.getenv("RFILES"), ";", fixed=TRUE)[[1]]) parse(file=f); cat("ALL R FILES PARSED\n")'
if ($LASTEXITCODE -ne 0) { throw 'R parse gate failed' }

node --check www/cascade.js
if ($LASTEXITCODE -ne 0) { throw 'JavaScript syntax gate failed' }

python -B -c "from pathlib import Path; [compile(Path(p).read_text(encoding='utf-8'), p, 'exec') for p in ('scripts/trusted_publish.py','scripts/test_trusted_publish.py')]"
python -B scripts/test_trusted_publish.py

& $rscript --vanilla scripts/workflow_guard.R self-test
& $rscript --vanilla scripts/test_manifest_compare.R
git diff --check
```

Parse workflow YAML with a safe parser and programmatically assert every `uses:`
value matches `^[0-9a-f]{40}$` after `@`. Do not validate this by visual sampling.

### Live-root checks after a successful rebuild

Keep the source/safe-directory environment active:

```powershell
& $rscript --vanilla scripts/test_helpers.R
& $rscript --vanilla scripts/verify_manifest.R
& $rscript --vanilla scripts/test_manifest_compare.R
& $rscript --vanilla scripts/test_boot_integrity.R
& $rscript --vanilla scripts/smoke_app.R
```

Stop immediately on any nonzero exit. The full rebuild already runs most of these
inside staging; the separate run proves the promoted live root is coherent.

### Artifact hash record

Capture all five as one family before and after determinism/failure tests:

```powershell
$artifacts = @(
  'data/cascade.rds',
  'data/search_index.rds',
  'data/cascade_meta.rds',
  'data/neon-cascade-codebook.csv',
  'manifest.json'
)
$hashes = Get-FileHash -Algorithm SHA256 -LiteralPath $artifacts |
  Select-Object Path, Hash
$hashes | Format-Table -AutoSize
```

Compare normalized path-to-hash mappings, not console ordering. Record the five
hashes only for a meaningful validated generation; do not paste temporary staging
paths or capability tokens.

### Failure and rollback sequence

1. Save current SHA-256 mappings for all five files.
2. Run the chosen failure in isolation; do not edit code during the run.
3. Confirm the expected stage and nonzero exit rather than treating any failure as
   equivalent evidence.
4. Recompute all five hashes and require the expected unchanged or restored family.
5. Confirm the original working directory and prior values of `CASCADE_ROOT`,
   `CASCADE_GENERATION_ROOT`, and `CASCADE_GENERATION_TOKEN` were restored.
6. Confirm `.cascade-rebuild.lock`, same-volume `.*-pending-*`, and temporary stage
   and backup directories owned by the run are gone.
7. Run `verify_manifest.R` and the boot-integrity test against the surviving live
   family.
8. Record the exact outcome. If rollback is not exact, stop: do not run or deploy
   the app until a complete authoritative rebuild restores a verified family.

`test_boot_integrity.R` separately exercises malformed/truncated/duplicate
manifests, mutated artifacts, and every cut between the four data artifacts and the
manifest. Only all-old and all-new generations may reach the deserialization
sentinel.

### Browser QA sequence

After every non-browser gate passes, start the final app on loopback only, normally
`127.0.0.1:8194`. Retain the server log and stop the process at the end.

For both a desktop viewport and a narrow mobile viewport:

1. load the landing page and confirm no integrity/startup error;
2. navigate every main section and exercise search/link navigation;
3. switch light/dark theme and verify legibility and persisted state;
4. materialize `ladderPlot`, `linkScatter`, `expCurve`, and `seasonalPlot`;
5. inspect QC and About content;
6. use keyboard-only navigation and verify visible focus, popover dismissal, and
   live-region announcements;
7. inspect browser console and network failures; and
8. capture representative desktop/mobile screenshots tied to the final generation.

Any app/code/data change after this pass invalidates it. A smoke test does not
replace browser QA, and screenshots do not replace interaction/console checks.

## Failure interpretations

| Symptom | Interpretation and required action |
|---|---|
| `.cascade-rebuild.lock` already exists | Another publisher may be active. Read ownership and inspect the process. Remove only if proved stale, then record that action. |
| source repository is unsafe/dubious | Use the narrow session Git config above. Never add wildcard safe-directory trust. |
| consumed source scope is dirty or origin/commit is wrong | Stop. Resolve the source repository deliberately; do not build from unrecorded working-tree bytes. |
| build code inventory/bytes changed | Concurrent edit occurred. Let the editor finish, then restart the entire rebuild from a stable state. |
| WOOD returns unsupported/`NA` with exact pins | Valid fail-closed scientific result; no imputation or partial estimate. |
| outer package-record `Repository: null` or untrusted | Environment/network/repository metadata failure; repair it and rerun, without policy relaxation or manifest rewriting. |
| all five core `description.Remote*` fields absent | Valid only for independently trusted `description.Repository=CRAN`; `RSPM` requires the complete exact core and pinned snapshot. Partial/null-named/rogue fields always fail. |
| staged contract, manifest, boot, or smoke stage fails | No promotion should occur. Prove live hashes unchanged and record the exact stage/message. |
| ordinary promotion fails | Rollback should restore all five prior files. Prove exact hashes and cleanup; stop if any mismatch remains. |
| power loss/hard kill during promotion | Treat live family as suspect even if files exist. Runtime guard should refuse mixed bytes. Rerun the full rebuild before use. |
| direct artifact writer refuses to run | Expected generation-capability protection; use `rebuild_all.R`. |
| post-rebuild generated-file diff | Current release fails exact reproducibility even if staged science/boot checks pass. Do not weaken the gate or promote ad hoc; compare candidate semantics/serialization only through an explicitly approved diagnostic transfer, fix the cause, then rerun. |
| `partial standard CRAN provenance: DT` | A core provenance field is missing or malformed. Keep the five-field all-or-none rule; `RemotePkgPlatform` alone is optional only beside a complete valid core. Repair generation/environment metadata and rerun. |

## Residual risks currently carried

- The retained isolated diagnostic bundle under `C:\tmp` is non-authoritative and
  outside the repository. It is no longer needed for scientific evidence and may be
  removed after release without touching the canonical repository family.
- The dated Posit Package Manager URL and strict provenance validation do not
  archive or independently content-hash every upstream package tarball.
- Five separate filesystem entries cannot be indivisibly atomic across hard power
  loss. Manifest-last promotion and the 12-file boot checksum guard make a mixed
  generation refuse to boot; recovery is still a complete rebuild.
- The process starts with invalid `C.UTF-8` environment settings on this Windows
  host. Runtime activation of `English_United States.utf8` is tested and required,
  but bypassing the supported runtime/helper path can reintroduce corruption.
- Browser coverage is finite. Historical app QA covered the principal desktop/mobile,
  interaction, plot, Unicode, and accessibility paths; the public Pages cover and
  share card now also have deployed desktop/mobile, console, asset, and link evidence.
  Future browser/host changes still require a fresh stable-state check.
- The user Sass cache is not writable in this sandbox; Shiny safely falls back to a
  temporary cache. Some installed R packages report that they were built under R
  4.5.3 while tests run under R 4.5.2. Neither warning changed validated output,
  but both should remain visible in future environment audits.

Remove a risk only when new dated evidence actually eliminates it. Do not delete a
risk merely because it is inconvenient or accepted.

## Handoff update protocol

Every repository session must update this record before its final report, including
read-only inspection, a failed attempt, a blocked task, or a no-change result. The
coordinating owner is the sole editor when agents/sessions overlap; all others return
their evidence to that owner. Immediately before editing, re-read the latest file and
merge concurrent facts rather than replacing them.

Use this timestamped shape:

```text
YYYY-MM-DD HH:mm TZ - scope/owner
- Changed: exact files or behavior, or explicitly none.
- Learned: reusable causal finding or process improvement.
- Test process: cwd, relevant tool versions/environment, exact commands/gates,
  expected result, actual result, and artifact generation/hash scope.
- Evidence invalidated: none, or the exact earlier gates invalidated by a change.
- Artifacts: unchanged, cleanly rolled back, or promoted with the five hashes.
- Failure/cleanup: failed stage/message and lock/pending/stage/backup/scratch state.
- Residual risk: what remains unproved.
- Next action: the first concrete unchecked, blocked, review, or publication step.
```

Rules:

- Promote durable lessons into the canonical environment, generation, failure, or
  test sections above; keep the chronological ledger compact.
- Record only observed facts. Never include credentials, access tokens, cookies,
  environment dumps, temporary capabilities/lock tokens, PIDs, private data rows,
  large logs, guesses, or speculative conclusions.
- A gate entry must name its status (`PASS`, `FAIL`, `BLOCKED`, `NOT RUN`, or `N/A`),
  date, evidence, and generation. A later relevant change explicitly invalidates it.
- A failed build entry states whether promotion began, whether all five live hashes
  were unchanged/restored, and whether owned temporary/lock state was removed.
- A scoped docs/test/tooling task can be complete only at that narrow scope when
  omitted matrix rows are explicit. Never translate it into product completion.
- For suite-relevant work, update
  `docs/NEON-SUITE-LEARNING-LOOP.md` in the same session, including the evidence
  register and Driver implication backlog. The app-local handoff remains the
  detailed evidence source; chat history is not durable evidence.
- Finish with `git status --short`; preserve every unrelated change.

## Session ledger

### 2026-07-17 12:15 MST - final UTF-8/release audit / root, with three read-only auditors

- **Changed:** completed recursive artifact text normalization/validation in
  `R/cascade_helpers.R`; activated a real UTF-8 runtime locale in `global.R`; made
  nested runtime loading use UTF-8 parse/eval; protected UTF-8 codebook writing;
  strengthened `scripts/test_helpers.R` and `scripts/smoke_app.R`; rebuilt the four
  data/codebook outputs and manifest. Updated `AGENTS.md` and this handoff so every
  future session records learnings and its reproducible test process.
- **Learned:** valid UTF-8 bytes serialized with `Encoding="unknown"` are unsafe
  under this Windows startup C locale. The observed arrow, en dash, and degree
  corruption came from that path, not from invalid source bytes. `fileEncoding`
  alone also transliterates marked text under C; activate a real UTF-8 `LC_CTYPE`
  during CSV writes. Recursive normalizers must not assign unchanged data-frame
  metadata, because doing so can materialize compact row names and break exact
  provenance equality. Nested repository source should use
  `eval(parse(..., encoding="UTF-8"))`.
- **Test process:** cwd `D:\Git\NEON-Driver-Cascade`; R 4.5.2;
  `R_LIBS=C:/tmp/cascade-r-lib`; canonical seven-repository `CASCADE_ROOT`; isolated
  narrow Git safe-directory config; visualization scratch renv cache. Ran
  `scripts/rebuild_all.R` twice, then `test_helpers.R`, `verify_manifest.R`,
  `test_manifest_compare.R`, `test_boot_integrity.R`, and `smoke_app.R`; ran the
  R/JS/Python/YAML/workflow/static matrix; independently audited science/provenance;
  and exercised the final app at 1280×720 and 390×844. Expected and actual result:
  two identical passing generations plus unchanged hashes during read-only checks.
- **Scientific result:** schemas are cascade v6, search v4, meta v3; 510 annual rows,
  46 sites, and 552 link rows. Temperature→green-up is 15/18 with stored
  `p=0.003768920898437503`; meta pooled `r=-0.32816863784464995` from 18 effects,
  95% CI/prediction interval `[-0.48428028312776150,-0.15180551808277745]`.
  Mammal and WOOD raw-source pins in the locked sections passed exactly.
- **Failed safely:** an early stage-3 rebuild found that assigning unchanged
  data-frame names changed row-name representation and failed provenance equality.
  Two stage-4 attempts exposed C-locale CSV transliteration/parity failures. None
  reached promotion; live hashes stayed unchanged and owned state cleaned up. The
  fixes were respectively conditional metadata assignment and a temporary verified
  UTF-8 locale around CSV writing. Controlled invalid-root, writer-capability, boot
  cut, and promotion-copy failures also failed/rolled back exactly as designed.
- **Artifacts:** promoted SHA-256 family is the five-file table at the top; the
  second full build and independent checks left it byte-identical. All 908
  non-ASCII artifact values are explicitly UTF-8-marked; recursive text issues are
  zero in all three RDS bundles; cross-locale RDS reopen and CSV parity passed.
- **Browser/accessibility:** all seven sections loaded; search exposed 12 unique
  arrow labels and the aligned-only result reported two clean sites; QC rendered
  `“Apparent” links whose CI spans zero`; About rendered `Oct–Mar`, `Jul–Sep`, and
  `°C`; WOOD announced a polite/atomic withheld estimate with 452 records and 14
  plot IDs; BLAN rendered `oak–hickory`; the four Plotly outputs, theme, responsive
  layout, keyboard alternatives, and zero horizontal overflow passed. Console
  warning/error review was empty and page-asset inventory found only local boot
  resources. A redundant browser reattachment after these checks timed out in the
  harness; the loopback server remained healthy and was stopped with no listener.
- **Cleanup/evidence:** three independent read-only auditors reproduced the live R,
  static/workflow, and science/provenance gates without changing the five hashes.
  The exact four-file ignored `scripts/__pycache__` residue was verified and removed;
  no lock/stage/backup/pending/temp-config residue remains. This documentation edit
  passed strict UTF-8/LF, NUL/control, fence, trailing-whitespace, required-content,
  and `git diff --check` gates; it does not invalidate the built runtime generation.
- **Residual risk:** package bytes are not independently archived, five-file hard
  power-loss atomicity is impossible, browser coverage is finite, and the validated
  tree is not yet committed or deployed.
- **Next action:** review the intentional worktree diff, then commit/publish/deploy
  only if explicitly requested. If code or artifacts change first, mark the affected
  matrix rows invalid and rerun from the earliest invalidated gate.

### 2026-07-17 13:59 MST - merged release, deterministic rebuild, and publication prep / root

- **Changed:** merged `origin/master` into `codex/publish-response-atlas-20260717`
  (`e0ca139`); retained the hardened receipt workflow, generation-guarded manifest
  writer, and system-only app font stack. Added the share-card asset, canonical/social
  metadata, README Explore links, and a desktop-safe two-line cover heading.
- **Learned:** the stage-8 remote-font gate intentionally rejects a forbidden helper
  token even when it appears only in a comment; explain the offline policy without
  copying that token. The final shell wrapper must use `git -C` after app smoke, and
  the workflow pin audit must recurse through every `jobs.*.steps.*.uses` entry.
- **Test process:** cwd `D:\Git\NEON-Driver-Cascade`; R 4.5.2; `R_LIBS=C:/tmp/cascade-r-lib`;
  dated Posit package cache; canonical seven-repository `CASCADE_ROOT`; session-scoped
  Git safe-directory config. Ran `scripts/rebuild_all.R` twice, all nine stages each
  time; both generations passed contract, manifest, malformed-generation, staged-app
  boot, smoke, and post-promotion checks. Then ran R parse, JavaScript, Python, YAML,
  13 pinned-action, workflow-guard, live helpers, manifest verification/comparison,
  boot-integrity, and app-smoke gates. Expected locale/package-build warnings only;
  all required gates passed.
- **Evidence invalidated:** the earlier pre-merge generation hashes were invalidated
  by the upstream merge and font-policy comment change; the final two-pass family is
  the applicable evidence.
- **Artifacts:** final byte-identical SHA-256 family: cascade
  `5453e448cd5f1ea82a0844425a61bbf5ed5d15ddcd57f35f3eaedbed68097845`, search
  `1e3449cfee4ebb8d41c40ce0f1544f210c8ae1ea671cb33e0f57777221a0ce1d`, meta
  `7e1aef4fc614c0cfbe9a7646b974ecd8bf520c1af8db762f51abccf2c6c5f8f4`, codebook
  `a79cc754a0d984e8593fdbf84ccde518a6a6416a7bfbbc86d87e9de49a4138c3`, manifest
  `b1851e53d1796f4989a2f46b39df02577ae95bc92c9aeca5d67549dbc62c0150`.
- **Failure/cleanup:** the first post-merge pass stopped at 8/9 because its explanatory
  comment triggered the remote-font scanner; it did not promote, the five live hashes
  stayed unchanged, and lock/stage/backup/pending state was removed. The corrected
  rerun passed and promoted; the initial inline workflow checker was a harness false
  negative and was replaced by the corrected 13-entry recursive check.
- **Residual risk:** GitHub metadata, branch push/merge, Pages deployment, and final
  public URL verification remain unchecked; the current static cover was browser-tested
  locally at desktop and mobile sizes, but the published Pages response is not yet
  verified.
- **Next action:** stage the final generated manifest and this ledger entry, commit,
  push the release branch, merge it, update the repository description/homepage, wait
  for Pages, and verify the direct public cover plus share asset.

### 2026-07-17 14:06 MST - remote CI repair / root

- **Changed:** after PR #4 started, GitHub Actions failed before project tests because
  the Ubuntu runner lacked `libcurl` headers while `pak-version: repo` compiled pak
  from source. Changed all three dependency-install jobs in the two workflows to
  `pak-version: stable`; no app or generated artifact bytes changed.
- **Learned:** local Windows package availability does not prove the Linux runner has
  native headers. Treat dependency-bootstrap failures separately from product gates,
  and prefer the action's published stable pak distribution when a source build adds
  an unnecessary system-toolchain dependency.
- **Test process:** reran the safe YAML parser, all 13 immutable action-SHA checks,
  trusted-publisher fixtures, and `git diff --check`; expected result PASS, actual
  result PASS. The prior local two-pass rebuild and live-root matrix remain valid
  because this change is workflow-only.
- **Evidence invalidated:** only the remote PR check; the failed job reached no project
  build or contract stage. Local artifact hashes and live-root evidence remain valid.
- **Failure/cleanup:** GitHub job failed in pak installation with `curl/curl.h: No such
  file or directory`; no repository artifacts were written. Local workflow fix is
  staged and statically validated; PR check must rerun.
- **Residual risk:** the replacement `stable` pak distribution still requires GitHub
  Actions to complete; merge and Pages publication remain pending.
- **Next action:** commit/push the CI repair, wait for PR checks to pass, merge, update
  repository metadata, and verify the live Pages cover and share asset.

### 2026-07-17 14:18 MST - cross-platform UTF-8 contract repair / root

- **Changed:** updated `scripts/test_helpers.R` so unmarked UTF-8 rejection is
  locale-invariant and added an explicitly foreign-marked fixture for the byte-change
  guard. No generated artifact or deploy file changed; the test is outside the build
  input inventory.
- **Learned:** Linux `C.UTF-8` can preserve raw UTF-8 bytes through `enc2utf8()` while
  Windows startup C/activated UTF-8 changes the same unmarked fixture. The durable
  contract is the required UTF-8 mark plus a separate deterministic foreign-mark test,
  not a locale-specific byte-change count.
- **Test process:** the second GitHub check reached project tests and failed at the
  old locale-specific assertion. After the fix, the full local `scripts/test_helpers.R`
  source/oracle suite passed under R 4.5.2 with the canonical seven-source root;
  the earlier 13-action YAML/pin and publisher gates remain green.
- **Evidence invalidated:** only the second remote PR check; local two-pass artifact,
  manifest, boot, smoke, and live-root evidence remains valid because generated inputs
  and bytes are unchanged.
- **Failure/cleanup:** GitHub failed with `valid UTF-8 with an unknown/native mark is
  rejected` under `C.UTF-8`; no artifact promotion or repository writes occurred.
  The corrected local helper run completed cleanly and removed its session config.
- **Residual risk:** PR #4 must rerun the cross-platform helper and full rebuild job;
  merge and Pages publication remain pending.
- **Next action:** commit/push this test-only portability fix, wait for the remote check
  to pass, merge, update repository metadata, and verify the public Pages cover.

### 2026-07-17 14:28 MST - CI manifest dependency repair / root

- **Changed:** added `cpp11` to the explicit Linux CI dependency bootstrap because the committed manifest requires it at runtime. No application, workflow input inventory, or generated artifact bytes changed beyond this workflow dependency declaration.
- **Learned:** a hard dependency install can complete while a manifest-governed runtime package remains absent when that package is only exposed through recorded LinkingTo/configuration metadata. CI must install the manifest's required runtime set explicitly before verification.
- **Test process:** the third remote check passed all parser, publisher, UTF-8 helper, manifest, and contract tests, then failed at the runtime-library completeness gate with `cpp11` missing. Local workflow/pin checks and the full deterministic rebuild evidence remain valid because this is a workflow-only repair.
- **Evidence invalidated:** only the third remote PR check; no artifact promotion or repository snapshot mutation occurred in the failed job.
- **Failure/cleanup:** no local generated files were changed. The workflow now requests `cpp11` directly; `git diff --check` and the local workflow guard must pass before push.
- **Residual risk:** GitHub Actions must confirm the added package is available from the pinned Posit repository; merge and Pages publication remain pending.
- **Next action:** commit/push this CI dependency repair, wait for PR checks to pass, merge, update repository metadata, and verify the public Pages cover and share asset.

### 2026-07-17 14:45 MST - sibling checkout line-ending portability repair / root

- **Changed:** kept exact detached-commit and index checks, but replaced the sibling worktree cleanliness assertion with `git diff --quiet --ignore-space-at-eol` plus an explicit cached-index check. Removed temporary fetch tracing after identifying the affected row. No application or generated artifact bytes changed.
- **Learned:** the pinned beetle commit stores its CSV with CRLF in the index while `.gitattributes` declares `eol=lf`; Ubuntu therefore reports a line-ending-only worktree modification after checkout even though the commit is exact. A clean-content check must distinguish normalization-only EOL changes from substantive edits.
- **Test process:** the traced GitHub run fetched and verified all seven exact commits, then failed only on `data-sample/beetle_demo.csv` showing ` M` from EOL normalization. Local reproduction confirmed the same attribute/index behavior; the new guard ignores only end-of-line whitespace and still rejects staged or substantive differences.
- **Evidence invalidated:** only the traced remote PR check; local generated artifacts and deterministic rebuild evidence remain valid because the fix is CI guard logic only.
- **Failure/cleanup:** temporary diagnostics were removed; `git diff --check` passes. The next remote run is the authoritative validation of the portability fix.
- **Residual risk:** merge and Pages publication remain pending until the full rebuild and manifest comparison complete on GitHub.
- **Next action:** push this final CI portability repair, wait for green checks, merge, update repository metadata, and verify the public Pages cover/share asset.

### 2026-07-17 14:55 MST - cross-platform sensitivity precision repair / root

- **Changed:** relaxed only the two recomputed correlation comparisons for detrended and adjacent-change sensitivities from `1e-15` to `1e-12`; counts, signs, NA states, and all other exact contracts remain unchanged. No generated artifact bytes changed.
- **Learned:** the final Ubuntu run passed provenance fetching and all earlier contracts, then exposed a floating-point comparison that is stricter than reproducible correlation arithmetic across R/platform builds. A 1e-12 absolute bound remains far below display precision while avoiding false failures from harmless platform rounding.
- **Test process:** local R 4.5.2 helper suite passes end-to-end; the failed remote run isolated the issue to the single detrended/change sensitivity check. GitHub must rerun the authoritative Linux build after this test-only portability change.
- **Evidence invalidated:** only the latest remote PR check; deterministic artifacts and prior local rebuild evidence remain valid because the test comparator change does not alter production code or bytes.
- **Residual risk:** if the remote mismatch is structural rather than numeric, the remaining exact count/sign checks will still fail and require further diagnosis.
- **Next action:** push this focused test repair, wait for green checks, merge, update repository metadata, and verify the public Pages cover/share asset.

### 2026-07-17 15:05 MST - manifest locale portability repair / root

- **Changed:** normalized rsconnect's informational manifest locale token to `en_US` immediately after write, preserving all other generated bytes and the approved manifest schema. No scientific computations or deploy-file checksums changed.
- **Learned:** the Ubuntu rebuild reached stage 5 and failed because rsconnect serialized the runner's `C.UTF-8` locale while the release contract intentionally requires the stable Connect token `en_US`; package installation and all earlier contracts were healthy.
- **Test process:** the preceding GitHub run passed the sibling provenance guard and contract suite, then failed only at manifest locale policy. The local full rebuild cannot execute without the seven sibling repositories (`CASCADE_ROOT` is intentionally absent in this workspace); prior two-pass rebuild hashes remain the authoritative artifact evidence.
- **Evidence invalidated:** the latest remote rebuild only; the locale normalization is a writer-only portability fix and does not alter source locks or artifact inputs.
- **Residual risk:** GitHub must confirm the patched writer preserves manifest semantic comparison and the final deploy manifest checks.
- **Next action:** push the writer fix, wait for the complete rebuild to pass, merge, update repository metadata, and verify the public Pages cover/share asset.

### 2026-07-17 15:12 MST - Posit RSPM manifest trust repair / root

- **Changed:** allowed the standard CRAN package record label `RSPM` alongside `CRAN` when the recorded `RemoteRepos` host remains the trusted pinned Posit repository; removed temporary DT logging. No package versions, dependency projections, or deploy checksums are relaxed.
- **Learned:** Ubuntu's Posit snapshot records ordinary CRAN packages with `Source=CRAN` but `description$Repository=RSPM`, while the Windows-generated baseline records `CRAN`. The prior policy treated this legitimate platform packaging label as untrusted even though the remote provenance fields were exact.
- **Test process:** the diagnostic run printed the DT record and isolated the mismatch to `description$Repository=RSPM`; package version, standard remote ref/SHA, trusted RemoteRepos, and R 4.5 compatibility all matched policy. The next GitHub run must validate the full manifest projection and rebuild.
- **Evidence invalidated:** only the diagnostic remote check; artifact hashes remain unchanged because this is manifest-policy validation logic.
- **Residual risk:** the candidate manifest may still expose a different dependency projection; `compare_manifests.R` will catch any semantic drift after policy validation.
- **Next action:** push this narrow trust-policy repair, wait for green checks, merge, update repository metadata, and verify the public Pages cover/share asset.

### 2026-07-17 15:18 MST - Posit remote platform provenance repair / root

- **Changed:** allow rsconnect's `RemotePkgPlatform` field as an optional standard Posit provenance field, while preserving exact RemoteType/ref/SHA and trusted RemoteRepos validation. No dependency projection or deploy checksum is relaxed.
- **Learned:** after accepting the legitimate `RSPM` repository label, Ubuntu's rsconnect added a truthful platform field (`x86_64-pc-linux-gnu-ubuntu-24.04`) that the older allowlist rejected as unexpected. Platform-specific provenance metadata must be allowlisted without becoming a trust bypass.
- **Test process:** the latest run passed all source contracts and reached manifest generation; the sole failure was `unexpected package provenance field(s) for DT: RemotePkgPlatform`. The next run must validate manifest semantic reproducibility after this narrow allowlist update.
- **Evidence invalidated:** only the latest remote check; artifact and source-lock evidence remain valid.
- **Residual risk:** additional RSPM metadata fields, if present, should remain rejected unless they are separately understood and validated.
- **Next action:** push this narrow provenance-field repair, wait for green checks, merge, update repository metadata, and verify the public Pages cover/share asset.

### 2026-07-17 15:21 MST - provenance fixture alignment / root

- **Changed:** updated the manifest comparator fixture to populate the newly allowlisted `RemotePkgPlatform` field in explicit provenance records, so its partial/singleton-field tests continue to exercise the complete standard field set. No production manifest or artifact bytes changed.
- **Learned:** expanding a schema allowlist requires updating its adversarial fixtures; otherwise the fixture itself becomes a partial-provenance record and fails for the wrong reason.
- **Test process:** the latest CI run passed all contracts and manifest verification, then failed inside `test_manifest_compare.R` because its synthetic explicit record lacked the newly recognized field. This is a test-fixture-only correction.
- **Evidence invalidated:** only the latest remote check; all generated artifacts remain unaffected.
- **Residual risk:** the next check must still complete sibling rebuild, artifact byte comparison, and semantic manifest comparison.
- **Next action:** push the aligned fixture, wait for green checks, merge, update repository metadata, and verify the public Pages cover/share asset.

### 2026-07-17 15:34 MST - search-index ordering portability repair / root

- **Changed:** made all three search-index `arrange()` calls use explicit `.locale = "en"` ordering. This targets row-order bytes only; link values, calculations, counts, and source bundle hashes are unchanged.
- **Learned:** the Linux rebuild passed every contract and all artifact stages except the byte-exact search-index comparison. The index is the only artifact built from dplyr-sorted human labels/catalogues, so implicit host collation is the leading reproducibility risk; explicit locale ordering removes that dependency.
- **Test process:** the failing run reported only `data/search_index.rds` as binary-different; cascade.rds, metadata, codebook, and manifest checks did not fail before the gate. The exact seven-snapshot local reproduction is available, though a prior local child rebuild is still finishing and owns temporary test processes.
- **Evidence invalidated:** only the latest remote check; committed scientific artifacts remain untouched locally.
- **Residual risk:** if the remaining byte difference is serialization rather than row order, the next run will isolate that with the same one-file diff.
- **Next action:** push this deterministic ordering repair, wait for green checks, merge, update repository metadata, and verify the public Pages cover/share asset.

### 2026-07-17 16:28 MST - suite learning continuity and release-state reconciliation / root, with two read-only audits

- **Changed:** added `docs/NEON-SUITE-LEARNING-LOOP.md` as the central ten-app
  evidence/Driver-feedback register; required suite continuity in `AGENTS.md`; and
  updated `docs/neonize-playbook.md` so each app pass emits durable local and central
  evidence, integrates Driver only after nine pinned app passes, and uses
  network-independent font/boot assets. Corrected this handoff's stale release claim
  and exposed, without resolving, the current manifest-policy contradiction.
- **Learned:** useful suite memory needs both an exact app-local test receipt and a
  compact cross-product decision package. Driver should receive definitions,
  support, effort/zero rules, joins, mechanisms, and claim limits—not UI headlines.
  Driver parity failures must flow back to the owning app. The WindowsApps
  PowerShell launcher can be blocked by endpoint security while the explicit system
  PowerShell path works. Locale rewriting, RSPM/platform provenance, and the older
  canonical manifest contract cannot safely be cloned across the suite until they
  are reconciled together.
- **Test process:** documentation-only scope in
  `D:\Git\NEON-Driver-Cascade`; started from branch `3700c34` with only the new
  suite loop untracked. Read the complete handoff and playbook, reviewed branch
  history/current five-file hashes, and used independent read-only science/process
  and handoff-reconciliation audits. Ran `git diff --check`; strict UTF-8 decode,
  BOM/control/trailing-whitespace/fence checks on all four edited documents;
  missing-heading-spacing and stale-policy scans; required-text/link/lock checks;
  and exact SHA-256 verification of all five live artifacts. Expected result PASS;
  actual result PASS. The changed-file scope is exactly these four documents, no R
  process or rebuild lock remains, and no product/artifact bytes changed.
- **Evidence invalidated:** none by these documentation-only changes. Earlier
  generation evidence was already invalidated by writer/policy/search-builder
  commits through `3700c34`; this edit makes that state explicit.
- **Artifacts:** no generation or promotion ran. The live family remains cascade
  `5453e448…`, search `1e3449cf…`, meta `7e1aef4f…`, codebook
  `a79cc754…`, manifest `b1851e53…`.
- **Failure/cleanup:** the latest Linux exact-byte gate remains failed for
  search/meta; the local exact-snapshot run remains failed closed at stage 5 for DT
  provenance. No current R rebuild process or owned lock/stage/backup/pending
  residue remains. No temporary failed-run artifact upload was added or performed.
- **Residual risk:** PR #4 remains red; manifest semantics and cross-platform
  artifact bytes remain unresolved; merge, metadata,
  Pages publication, and public verification remain not run. Temporary diagnostic
  transfer of failed-run Linux artifacts still requires explicit owner approval.
- **Next action:** validate and commit/push these documentation changes to PR #4,
  then—with explicit owner approval—retrieve the unmodified Linux artifacts for
  semantic/serialization diagnosis without changing the existing gates.

### 2026-07-17 16:44 MST - post-push CI evidence reconciliation / root

- **Changed:** updated only this handoff's current-state and completion-matrix text
  after the documentation push produced newer CI evidence. No application, build,
  workflow, test, manifest-policy, or generated artifact file changed.
- **Learned:** explicit search collation did not solve reproducibility, and the
  differing set is not stable across the last two runs. At head `e906497`, all
  three RDS files differed and only the CSV codebook matched. That makes
  search-ordering alone insufficient and does not prove either serialization or a
  semantic difference. Candidate inspection is required before proposing a fix.
- **Test process:** followed the installed GitHub CI-fix workflow: verified existing
  `gh` authentication, then ran its `inspect_pr_checks.py --repo . --pr 4 --json`
  inspector against GitHub Actions run
  [29621153262](https://github.com/tgilbert14/NEON-Driver-Cascade/actions/runs/29621153262),
  job `rebuild-contracts`, head `e906497924d9dc2d02beb160870f78179dadea0f`.
  Expected result was a precise failed-step/log receipt; actual result confirmed all
  nine build stages and every source/science/manifest/boot/smoke contract passed,
  then exact Git diff failed for `cascade.rds`, `search_index.rds`, and
  `cascade_meta.rds`; the codebook did not differ. The later semantic-manifest
  gate was not reached. After this entry, strict UTF-8/control/final-LF,
  trailing-whitespace, ledger-spacing, required-evidence, exact five-hash,
  rebuild-lock, and `git diff --check` gates all passed.
- **Evidence invalidated:** the prior top-level statement that the latest run differed
  only for search/meta and matched cascade. The dated 16:28 entry remains an accurate
  record of evidence available before run 29621153262 completed.
- **Artifacts:** the CI candidate was promoted only inside its ephemeral workspace,
  then runner cleanup removed it. No candidate was uploaded, retained, downloaded,
  committed, or promoted locally. The five local live hashes remain unchanged.
- **Failure/cleanup:** GitHub failed only at the exact committed-artifact comparison
  after a complete validated build. Runner post-job cleanup completed. Locally,
  there is no rebuild lock or R process and no generated file changed.
- **Residual risk:** without the candidate RDS files, semantic versus serialization
  differences cannot be separated. The distinct manifest-policy conflict also
  remains unresolved, and PR #4 cannot be merged.
- **Next action:** obtain explicit owner approval for a temporary, SHA-pinned
  failed-run artifact upload, inspect the three RDS candidates against the committed
  family, remove the diagnostic step, and propose a focused fix without weakening
  any existing gate.

### 2026-07-17 18:31 MST - approved Linux artifact diagnosis and policy stop / root, with two read-only audits

- **Changed:** temporarily added the owner-approved SHA-pinned failed-run upload in
  `c3863b5`, retrieved exactly three RDS files plus `manifest.json`, then restored
  the original workflow in `4676233`. The final branch workflow is unchanged from
  its pre-diagnostic form. No generated artifact remains changed, staged, committed,
  or live. This handoff and the central suite loop alone record the new evidence.
- **Learned:** the three RDS diffs are one causal chain. Ubuntu changes the RDS
  native-encoding header and last bits from platform-sensitive OLS/QR, correlation,
  and `metafor` arithmetic; search and meta then embed the changed cascade MD5.
  Counting derived fingerprint carriers as independent drift exaggerates the failure.
  A suite app must declare a canonical release-byte platform or prove cross-platform
  bytes, while other-platform tests separately protect schema, keys, text, support,
  signs, decisions, and bounded full-precision deltas. The Linux package graph is
  version/dependency-equivalent but its truthful `RSPM`/platform provenance conflicts
  with the older written `CRAN`-only/untouched-manifest contract.
- **Test process:** GitHub run `29622897425` passed all nine build stages, source
  locks, artifact/science contracts, manifest checks, malformed-generation tests,
  and app smoke before the exact-byte gate failed; its diagnostic upload succeeded.
  Run `29623201989` at cleanup head `4676233` reproduced that sequence without the
  upload. Locally under R 4.5.2, complete SHA-256/MD5/size capture, `infoRDS`,
  decompressed-payload comparison, strict recursive identity, same-process v2/v3
  serialization, known-key sequence audits, character-byte/encoding-mark checks,
  hexadecimal numeric deltas, and MD5-sentinel diagnosis isolated the exact fields
  and counts in the current-state block. The Linux manifest passed current policy,
  all 12 mapped checksums, all 73 exact runtime package versions, and manifest
  fixtures. Candidate boot integrity passed 12 malformed/mutated fixtures and six
  promotion cuts; app smoke passed with 510 annual rows and 12 associations. The
  Windows raw-source suite passed through every preceding oracle, then failed only
  when exact Windows recomputation reached the Ubuntu additive green-up values.
- **Evidence invalidated:** the prior statement that the cause was unknown, that no
  Linux candidate had been retained for inspection, and that owner approval was not
  recorded. No historical scientific conclusion or local Windows hash receipt is
  invalidated; they remain platform-specific evidence.
- **Artifacts:** isolated Ubuntu SHA-256 values are cascade `47b98e48…`, search
  `a11a072d…`, meta `00120c52…`, unchanged codebook `a79cc754…`, and manifest
  `92b46277…`. The worktree was restored to cascade `5453e448…`, search
  `1e3449cf…`, meta `7e1aef4f…`, codebook `a79cc754…`, and manifest `b1851e53…`.
- **Failure/cleanup:** the temporary upload was removed and pushed; the artifact
  expires after one day. The experimental live-root copy was restored from immutable
  `HEAD` and all four restored SHA-256 values were asserted. Session-scoped Git
  configuration was removed. No rebuild lock or R process remains. Bitdefender
  blocked the normal patch helper, so exact assertion-guarded UTF-8/LF replacements
  were used only after the helper failed.
- **Residual risk:** PR #4 remains red and unmerged. Accepting Ubuntu bytes requires
  an explicit release-platform decision and an atomic resolution of the manifest
  contract (`CRAN`/trusted `RSPM`, optional platform metadata, locale normalization,
  comparator fixtures, and cross-platform matrix meaning). Metadata, Pages, and
  public cover verification remain pending.
- **Next action:** obtain the owner's explicit policy choice. Recommended: designate
  Ubuntu 24.04/R 4.5.2 plus the pinned Posit snapshot as the release-byte platform;
  keep the exact Ubuntu byte gate; keep Windows structural/raw-source/decision tests
  with diagnostic numeric deltas; formally validate and semantically normalize the
  two trusted standard-CRAN provenance representations; then promote the already
  validated Linux family, rerun unchanged CI, and merge only when green.

### 2026-07-17 22:24 MST - canonical Ubuntu release implementation / root

- **Changed:** adopted Ubuntu 24.04/R 4.5.2 with the pinned 2026-07-15
  Posit snapshot as the release-byte authority; promoted the validated three-RDS
  family plus its manifest as one hash-checked unit with manifest last; split the
  five core provenance fields from optional exact `RemotePkgPlatform`; required
  pinned explicit RSPM provenance; normalized CRAN/RSPM only after independent
  validation; hardened locale normalization to one allowlisted root field; mirrored
  policy and adversarial fixtures in the independent Python publisher; limited the
  Windows raw-source diagnostic to `greenup_doy_additive <= 1e-12`; and aligned
  monthly refresh dependencies/cleanliness with CI. Updated README, DEPLOY, suite
  learning, and the reusable playbook, including removal of moving-head,
  `continue-on-error`, and implicit manifest-glob guidance.
- **Learned:** the release contract must separate canonical byte reproducibility
  from strict cross-platform scientific portability. Manifest labels are never
  normalized as a shortcut: canonical RSPM requires the exact dated repository and
  optional platform tuple, and the R and Python trust boundaries must move together.
  This is a reusable suite-platform pattern with Driver implication `NONE`.
- **Test process:** under pinned R 4.5.2 and `R_LIBS=C:/tmp/cascade-r-lib`,
  `verify_manifest.R` passed 73 packages/12 files; R comparator and Python publisher
  adversarial fixtures passed; the complete seven-repository `test_helpers.R` oracle
  passed 510 annual rows/46 sites/552 links and all raw-product overlays. The formerly
  failing phenology check passed 345 site-years with ten strict fields at `1e-15`
  and additive maximum delta `1.847e-13 <= 1e-12`. Boot integrity passed 12 malformed/
  mutated fixtures and six promotion cuts; app smoke passed 510 rows/12 associations;
  receipt fixtures, both workflow YAML/pin reviews, JavaScript syntax, R/Python
  parse checks, and `git diff --check` passed. All four direct writers rejected a
  missing generation capability with all five live SHA-256 values unchanged.
  Three independent read-only reviews found no release-blocking implementation,
  workflow, publisher, or Pages defect.
- **Artifacts:** current canonical SHA-256 values are cascade
  `47b98e48ebf3891c151588c87691fee63760bdf8b66196dc4e7ffa3d0ae1f3fe`, search
  `a11a072d331afc72fe04aeedfe200bfab28a3122f59dfd556ee78901c0374f0e`, meta
  `00120c52a156fffe49146d952cfc3b871805ce8911869374e51fa2ac5b8d14de`, unchanged
  codebook `a79cc754a0d984e8593fdbf84ccde518a6a6416a7bfbbc86d87e9de49a4138c3`, and
  manifest `92b46277d4aa9cee08941855a3693296298c14c74c774d7b5452f93a63441e79`.
- **Expected versus actual:** expected the approved Ubuntu family to preserve every
  schema, source, support, key, text, sign, sensitivity, and decision contract while
  passing bounded Windows diagnosis; actual matched. No rounding or scientific gate
  relaxation occurred.
- **Evidence invalidated:** the canonical sections that called the platform/provenance
  choice unresolved, the Linux family unaccepted, and the Windows family current are
  superseded. Historical dated diagnostic and Windows-build records remain factual.
- **Failure/cleanup:** Bitdefender repeatedly blocked the normal patch helper and one
  read-only launcher approval stalled for roughly two hours; exact one-occurrence
  UTF-8/LF/no-BOM replacements were used only after helper failure. Session-owned Git
  config/ignore files were removed; no rebuild lock, R process, stage, backup, pending
  file, bytecode, or credential residue remains.
- **Residual risk:** the remote PR still points to old red head `33653cf`. Fresh
  canonical Ubuntu CI must pass the unchanged exact-byte and semantic-manifest gates
  before merge. Master CI, repository metadata, Pages deployment, and final public
  desktop/mobile console/network/share-card QA remain pending.
- **Next action:** commit and push this complete family, require fresh PR CI green,
  merge PR #4, synchronize `master`, patch repository description/homepage, wait for
  master CI and Pages, then verify the public cover and social asset.

### 2026-07-17 22:39 MST - exact rsconnect locale-token correction / root

- **Changed:** narrowed the manifest source-locale allowlist to exact rsconnect
  output tokens `en_US` and `C`; updated positive/negative/nested locale fixtures
  and canonical handoff wording. Artifact and manifest bytes are unchanged.
- **Learned:** rsconnect 1.10.1 `detectLocale()` splits non-Windows `LC_CTYPE` at
  the dot, so runner environment `C.UTF-8` is serialized as root token `C`. The
  earlier ledger named the environment locale rather than the emitted JSON token.
- **Test process:** GitHub run `29632368165` passed setup, dependency install,
  committed-snapshot validation, source lock, all seven detached fetches, build
  stages 1-4, and the complete raw-source/scientific contract suite; it failed
  closed only at stage 5 with `generated manifest source locale is missing or
  unapproved`. Inspected the installed rsconnect namespace to prove the exact
  derivation, then reran pinned-R parsing, the complete R locale/provenance
  adversarial matrix, and `git diff --check`; all passed.
- **Expected versus actual:** expected strict normalization to expose any unmodeled
  source token; actual did. The correction admits only the exact deterministic
  token that rsconnect derives from the pinned runner locale.
- **Evidence invalidated:** only the three-token source allowlist and the statement
  that rsconnect serialized the full `C.UTF-8` string. All scientific, artifact,
  provenance, package, checksum, boot, and local validation evidence remains valid.
- **Failure/cleanup:** CI failed before manifest completion or promotion. No local
  generation ran; no lock, stage, backup, pending file, or artifact hash changed.
- **Residual risk/next action:** push the exact-token correction and require a fresh
  unchanged Ubuntu run to pass stages 5-9 plus both final byte/manifest gates.

### 2026-07-17 23:07 MST - hosted-runner numeric determinism diagnosis / root, with two read-only audits

- **Changed:** kept the exact artifact gate unchanged; pinned `OPENBLAS_CORETYPE=Haswell`,
  `OPENBLAS_NUM_THREADS=1`, and `OMP_NUM_THREADS=1` in both CI and refresh; added a
  fail-closed standard-library `ctypes` check of the loaded OpenBLAS core and actual
  thread count to CI plus both refresh R jobs; and temporarily restored the SHA-pinned
  one-day fail-only upload of three RDS candidates plus manifest after an exact-byte
  failure. No scientific code, comparator tolerance, generated artifact, or manifest
  policy changed.
- **Learned:** canonical OS, R, snapshot, package versions, source commits, and writer
  code are not a complete byte platform when a DYNAMIC_ARCH BLAS selects kernels
  from the physical hosted-runner CPU. The prior and current runs matched all those
  declared inputs yet emitted different RDS bytes. Generation audit found no
  wall-clock/temp metadata, nonzero gzip MTIME, RNG/order drift, or repeat-save
  instability. Host-specific OpenBLAS kernel/thread selection is therefore the one
  remaining focused causal hypothesis; it is not recorded as proved until fresh
  runner evidence passes.
- **Test process:** inspected failed GitHub run `29632690022` and compared it with
  candidate-producing run `29622897425`; both used runner image
  `ubuntu-24.04/20260714.240.1`, R 4.5.2, OpenBLAS 0.3.26/LAPACK 3.12.0, the same
  package cache and seven source commits, and unchanged RDS-generating code. Upstream
  OpenBLAS documentation confirmed `OPENBLAS_CORETYPE` kernel selection and one-thread
  controls. Locally, both workflow files safe-loaded, all 14 temporary `uses:` entries
  were full 40-hex pins, `git diff --check` passed, and the workflow receipt guard
  passed after adding the documented Git `sha256sum` directory to `PATH`. Expected
  remote result is either exact match or a retained pinned-runtime candidate; actual
  remote result is not yet available.
- **Evidence invalidated:** the claim that one promoted hosted-Ubuntu candidate family
  alone proved reproducibility for the whole canonical platform. Its science,
  provenance, boot, smoke, and Windows-oracle evidence remains valid.
- **Artifacts:** no local generation or promotion ran. The five live SHA-256 values
  remain cascade `47b98e48...`, search `a11a072d...`, meta `00120c52...`, codebook
  `a79cc754...`, and manifest `92b46277...`.
- **Failure/cleanup:** run `29632690022` failed only at exact artifact bytes after
  complete validation and did not retain candidates. Semantic-manifest and whitespace
  steps skipped by fail-fast. Locally no rebuild lock, stage, backup, pending file,
  or artifact changed. Bitdefender blocked the patch helper; exact one-occurrence
  UTF-8/LF/no-BOM replacements were used through the explicit system PowerShell.
- **Residual risk:** `Haswell` is an upstream-documented override and is expected on
  hosted x64 runners, but compatibility and byte stability are unproved here. The
  temporary diagnostic must not survive release.
- **Next action:** commit/push the focused experiment. If bytes differ, download and
  compare the retained candidate family, promote only a fully validated pinned-runtime
  family, remove the upload, and require two independent exact-byte plus semantic-
  manifest passes before merge, metadata, Pages, and public QA.

### 2026-07-18 05:36 MST - first pinned-runtime exact pass and diagnostic removal / root

- **Changed:** removed the temporary fail-only candidate upload and its step ID after
  the first pinned-runtime run passed, returning CI to 13 immutable action uses. Kept
  the loaded OpenBLAS core/thread assertions in CI and both refresh R jobs. No science,
  tolerance, generated artifact, manifest policy, or release hash changed.
- **Learned:** the fixed numeric runtime reproduced the already-promoted family
  exactly, while the immediately preceding unpinned runner did not. This converts
  host-specific OpenBLAS dispatch/threading from the leading hypothesis into the
  supported missing platform dimension. The runtime receipt, not environment text
  alone, is the reusable fail-closed gate.
- **Test process:** GitHub run `29644372306`, job `88080017215`, on exact head
  `8ca35a22d28544fbd5686efd7588695b80465e88` reported
  `OpenBLAS core=Haswell threads=1 config=OpenBLAS 0.3.26 NO_LAPACKE DYNAMIC_ARCH
  NO_AFFINITY Haswell MAX_THREADS=64`. It passed setup, dependencies, source lock,
  seven detached fetches, the complete nine-stage rebuild, all raw-source/scientific
  contracts, exact committed artifact bytes, semantic manifest, and whitespace.
  The diagnostic step skipped; GitHub reported zero run artifacts.
- **Expected versus actual:** expected either an exact match or a retained candidate;
  actual was an exact match, so no candidate transfer or promotion was needed.
- **Evidence invalidated:** the prior statement that Haswell/one-thread had not yet
  passed. Historical evidence about the unpinned failure remains factual.
- **Artifacts:** unchanged at cascade `47b98e48...`, search `a11a072d...`, meta
  `00120c52...`, codebook `a79cc754...`, and manifest `92b46277...`.
- **Failure/cleanup:** no run artifact exists to expire or delete. The diagnostic
  workflow block is removed locally. No rebuild lock, stage, backup, pending file,
  or generated artifact changed.
- **Residual risk:** one successful pinned run is not the final unchanged release
  head and is not enough to prove repeatability across fresh runners.
- **Next action:** commit/push the diagnostic-free workflow and updated durable
  evidence, require that final head to pass all gates, rerun that same final head on
  a second independent runner, then merge only if both are green.

### 2026-07-18 06:25 MST - two clean pinned-runtime passes complete / root

- **Changed/classification:** documentation only. Recorded the completed deterministic
  proof in the handoff and suite register. Classification is `suite-platform`;
  Driver implication is explicitly `NONE`. No product definition, estimator, data
  contract, QC rule, science, workflow, generated artifact, or manifest changed.
- **Learned:** reproducible RDS bytes require the effective numeric runtime to be
  part of the release platform. Pinning the BLAS core and thread count and then
  verifying the loaded library state fail-closed is sufficient here: two fresh
  runners reproduced the same canonical family without rounding or relaxed gates.
- **Test process/environment:** GitHub Actions run `29644970791` on exact PR head
  `526dd3bb2b9f6ad7170bd0af54bf25753ed6e3dd` passed attempt 1/job `88081588746`
  and attempt 2/job `88083964830`. Both used Ubuntu 24.04, R 4.5.2, the pinned
  2026-07-15 Posit snapshot, OpenBLAS 0.3.26 with loaded Haswell core and one
  thread, all seven detached pinned sources, and the supported nine-stage rebuild.
  Both passed source locks, every raw-source/scientific contract, manifest
  verification (73 packages/12 files), runtime integrity (12 malformed/mutated
  fixtures and six promotion cuts), app smoke (510 rows/12 associations), exact
  committed scientific bytes, semantic manifest comparison, and whitespace. The
  second exact runtime receipt was `OpenBLAS core=Haswell threads=1 config=OpenBLAS
  0.3.26 NO_LAPACKE DYNAMIC_ARCH NO_AFFINITY Haswell MAX_THREADS=64`.
- **Expected versus actual:** expected two independent diagnostic-free runs on the
  unchanged code/workflow head to reproduce exact bytes and manifest semantics;
  both did. GitHub reports zero retained artifacts.
- **Evidence invalidated:** the prior `pass 1` and `double-run pending` status is
  superseded. The historical unpinned failure and first pinned experiment remain
  factual diagnostic evidence.
- **Artifacts/non-impact:** unchanged at cascade
  `47b98e48ebf3891c151588c87691fee63760bdf8b66196dc4e7ffa3d0ae1f3fe`, search
  `a11a072d331afc72fe04aeedfe200bfab28a3122f59dfd556ee78901c0374f0e`, meta
  `00120c52a156fffe49146d952cfc3b871805ce8911869374e51fa2ac5b8d14de`, codebook
  `a79cc754a0d984e8593fdbf84ccde518a6a6416a7bfbbc86d87e9de49a4138c3`, and
  manifest `92b46277d4aa9cee08941855a3693296298c14c74c774d7b5452f93a63441e79`.
- **Failure/cleanup:** neither clean attempt failed or retained a diagnostic artifact;
  no rebuild lock, stage, backup, pending file, or generated artifact changed.
- **Residual risk:** the evidence-only final PR head still needs one green CI run;
  merge, repository metadata, Pages deployment, and public desktop/mobile
  cover/share-card plus console/network QA remain pending.
- **Next action:** commit and push this evidence-only update, require its full CI to
  pass, merge PR #4, update repository metadata, then verify the deployed Pages
  root and social image in desktop/mobile browser sessions.

### 2026-07-18 06:43 MST - merged release and public baseline closeout / root

- **Changed/classification:** merged fully green PR #4 into `master` as
  `430b0b03642fb9aa42e71de5118b460094d5a20a`, deleted the remote release branch,
  updated the GitHub description and homepage, and verified the deployed Pages
  cover/share card. This closeout changes only documentation. Classification is
  `suite-platform`; ecological Driver implication is explicitly `NONE`.
- **Learned:** publication has three identities that must agree: the green PR head,
  the merge commit, and the Pages-deployed commit. Record and verify all three.
  Responsive automation must also distinguish the immediate viewport-transition
  frame from steady state: reload or remeasure, require stable geometry, and block
  release on persistent overflow rather than accepting either a transient pass or
  a transient failure. Reuse this deployment/browser receipt for all nine apps.
- **Test process/environment:** final PR head
  `080673257edcc320c8a811d4bd481eb17279ebfe` passed GitHub Actions run
  `29646272806`, job `88084946603`; post-merge master
  `430b0b03642fb9aa42e71de5118b460094d5a20a` passed run `29646451583`, job
  `88085414025`. Each loaded OpenBLAS 0.3.26 Haswell with one thread and passed
  all seven detached source fetches, the nine-stage build, source/scientific
  contracts, 73-package/12-file manifest verification, 12 malformed/mutated boot
  fixtures, six promotion cuts, 510-row/12-association app smoke, exact committed
  scientific bytes, semantic manifest comparison, and whitespace. Pages API
  reported `built` for `430b0b0`; deployment workflow `29646450942` targeted that
  same commit.
- **Public browser/network result:** the live root
  `https://tgilbert14.github.io/NEON-Driver-Cascade/` rendered the expected title,
  accessible hierarchy, launch/GitHub controls, nine-sibling suite registry,
  canonical URL, Open Graph fields, and Twitter large-image fields. Desktop
  1265x720 and mobile 390x844 stable-state layouts had no horizontal overflow and
  no console warning/error. The social image loaded at 1734x907 and matched local
  SHA-256 `8bef6bd8462b9606c7de1c718ca6c1778f7ce84fc57f72c2c9ed741135a6fee1`.
  The hosted app, repository, nine sibling pages, and CC license were 12/12 HTTP
  200 responses.
- **Expected versus actual:** expected the final evidence head, merge commit,
  master build, Pages commit, metadata, public cover, social asset, and all links
  to agree; actual matched.
- **Evidence invalidated:** all prior `merge/metadata/Pages/public QA pending`
  statements are superseded. Historical failed-run diagnostics remain factual.
- **Artifacts/non-impact:** no generation ran in this closeout. The canonical
  SHA-256 family remains cascade
  `47b98e48ebf3891c151588c87691fee63760bdf8b66196dc4e7ffa3d0ae1f3fe`, search
  `a11a072d331afc72fe04aeedfe200bfab28a3122f59dfd556ee78901c0374f0e`, meta
  `00120c52a156fffe49146d952cfc3b871805ce8911869374e51fa2ac5b8d14de`, codebook
  `a79cc754a0d984e8593fdbf84ccde518a6a6416a7bfbbc86d87e9de49a4138c3`, and
  manifest `92b46277d4aa9cee08941855a3693296298c14c74c774d7b5452f93a63441e79`.
- **Failure/cleanup:** Bitdefender continued to deny the sandboxed WindowsApps
  launcher and image helper; the already-approved explicit system PowerShell path
  completed all repository/GitHub work. The browser backend did not support a
  `networkidle` wait, so the supported `load` state was used. The first immediate
  mobile viewport sample reported transitional 608-pixel scroll width; repeated
  root/body geometry plus a full mobile reload produced stable 375/375 width,
  correct screenshots, and zero overflow. No repository artifact, lock, stage,
  backup, pending file, credential, or diagnostic run artifact changed.
- **Residual risk:** upstream package tarballs remain unarchived, five-file hard
  power-loss atomicity is impossible, browser coverage remains finite, and the
  isolated `C:\tmp` diagnostic bundle is optional non-authoritative cleanup.
- **Next action:** publish this documentation-only closeout and require its
  no-product-impact CI/Pages update to pass, then begin suite pass 1 (Small Mammal
  Tracker) using the recorded one-app learning cycle. Do not reintegrate Driver v2
  until all nine pinned knowledge packages and the complementary-product decision
  are complete.

### 2026-07-18 - complementary-app gap audit (planning / documentation-only) / root

- **Changed:** added `docs/COMPLEMENTARY-APP-GAP-AUDIT.md` (the ranked pass-10
  decision-support audit); updated `docs/NEON-SUITE-LEARNING-LOOP.md` pass-10
  register row and appended 11 Driver-implication backlog rows. No code, artifact,
  data bundle, manifest, scientific pin, or workflow changed.
- **Learned:** the "add more apps?" question already has a suite gate (learning-loop
  pass 10) and pre-named candidates (discharge/water-temp/periphyton/fish). A live
  NEON Data Product Catalog sweep confirms the roadmap's four and adds a terrestrial
  producer/ANPP candidate (litterfall `DP1.10033.001` + clip-harvest
  `DP1.10023.001`) as the only non-aquatic complement that repairs the "atlas not
  cascade" construct demotion on a system with data. Adversarial refutation deflated
  several over-claims: discharge's marquee land-vs-water headline is unreachable on
  arrival (SYCA≈1-site under `min_sites=3`); ticks are a conditional double-acquisition,
  not "buildable now/46-46"; a met "climate-driver app", soil-moisture, and AOP
  greenness do not survive as near-term builds (REJECT-framing/HOLD/CONTEXT). DPID
  corrections captured: `DP1.20108.001` is a phantom (fish per-pass lives in
  `DP1.20107.001`); `DP1.00044.001` is now primary precip; no NEON root-ingrowth
  product; NEON does not band birds.
- **Test process:** cwd `/home/user/NEON-Driver-Cascade`; branch
  `claude/neon-suite-expansion-c0wl9k`. Research via a background workflow (29
  subagents, 0 errors) fanning out the live neonscience.org catalog by domain +
  repo-constraint synthesis, then per-candidate 6-question intake and adversarial
  refutation. No build/test gate was run because no product or artifact changed;
  documentation edits target `git diff --check` / UTF-8 / LF cleanliness only.
- **Evidence invalidated:** none. All release/build/determinism/browser/manifest
  gates from the 2026-07-18 closeout remain valid; this is additive documentation.
- **Artifacts:** unchanged. Canonical SHA-256 family (cascade
  `47b98e48…f3fe`, search `a11a072d…4f0e`, meta `00120c52…d14e`, codebook
  `a79cc754…8ca3`, manifest `92b46277…441e`) is untouched; docs are not in the
  runtime manifest allowlist and the app never sources them, so no rebuild is
  required.
- **Failure/cleanup:** none; no lock, stage, backup, pending, or credential residue.
- **Residual risk:** the audit is a decision input, not a decision — the formal
  `COMPLEMENT` build/defer call still requires the nine app passes and Driver v2
  synthesis. Candidate join/overlap counts (gauged-stream×invert, grassland
  clip×mammal, tick 46/46) are asserted from the roadmap and catalog and must be
  measured before any build.
- **Next action:** owner review of the ranked backlog; begin suite pass 1 (Small
  Mammal Tracker). Re-run the 6-question intake with measured match rates when any
  Tier-A candidate is actually scheduled.

### 2026-07-18 07:24 MST - suite deep audit and executable revamp program / root

- **Changed/classification:** added `docs/NEON-SUITE-REVAMP-PLAN.md`, updated the
  suite register with the observed companion baseline and a Phase 0 release-health
  gate, reordered Phenology before Plant Diversity for Driver leverage, and
  modernized the playbook's authority, evidence loop, release permissions, registry,
  and non-memory wording. Classification is `suite-platform`; ecological Driver
  implication is explicitly `NONE`. No Driver app code, scientific definition,
  source lock, workflow, generated artifact, or manifest changed.
- **Starting state:** clean Driver `master` at
  `b62b52998fb2`; all nine companion default branches cloned at their published
  heads. Ground Beetle showed only a known checkout line-ending normalization in
  `data-sample/beetle_demo.csv` (`git diff --ignore-space-at-eol --quiet` passed);
  no companion content was edited.
- **Repository/static audit:** all nine companions have `manifest.json`, a Pages
  cover, and a bundled search index, but none has `AGENTS.md` or
  `docs/BUILD-TEST-HANDOFF.md`. Birds, Plant Diversity, Phenology, and Vegetation
  Structure each have one helper test; Mammals, Beetles, Mosquitoes, Water
  Chemistry, and Inverts have none. Current tracked runtime files disagree with
  manifest MD5 entries in Birds 8, Beetles 8, Mosquitoes 7, Inverts 9, Plant
  Diversity 13, Phenology 8, Mammals 10, Vegetation Structure 8, and Water
  Chemistry 3. Driver remained coherent at 12/12 files.
- **Public browser result:** all ten GitHub Pages covers rendered their cohesive
  constellation/mascot design without persistent desktop horizontal overflow.
  Direct app startup succeeded for Driver, Plant Diversity, Phenology, Vegetation
  Structure, Mosquitoes, Birds, Water Chemistry, and Inverts. Small Mammal Tracker
  and Ground Beetle Tracker each rendered the Posit `Startup Error` page after
  reload. Therefore the earlier 12/12 HTTP result is still factual for URLs but is
  invalid as evidence that every hosted app is semantically healthy.
- **Science/data review:** the new companion process is fundamentally sound: one
  app at a time, pinned knowledge packages, gap audit, optional complementary app,
  then Driver v2. The audit added the missing emergency release gate. It also found
  a source/Driver parity failure: Mammal's current row-level effort shortcut does
  not implement Driver's reviewed physical trap-event resolver. Beetle effort
  remains catch-event-conditioned because zero-carabid opportunities are absent.
  Existing review documents are not current-status records; Water Chemistry code
  already implements several findings its review still describes as open.
- **Cover/social review:** preserve the current visual identity rather than replace
  it. Generate covers/in-app relationship panels from one versioned suite registry;
  use product-specific habitat imagery only as an attributed/provenance-stamped
  enhancement. Mosquitoes and Inverts reference an uncommitted `og-image.png`,
  Water Chemistry lacks a Twitter image declaration, and Beetle's site-health copy
  exceeds the product's supported claim.
- **Test process/environment:** read the complete Driver handoff, suite loop,
  playbook, roadmap, all companion inventories, current review/takeaway evidence,
  workflows, manifest maps, and relevant helper/transform code; inspected public
  covers and live startup state in the in-app browser; compared every tracked
  companion manifest file checksum to current bytes; ran `git diff --check` after
  the documentation edits. No local R runtime is installed (`Rscript` unavailable),
  so no R unit, boot, bundle, or manifest-generation test is claimed.
- **Expected versus actual:** expected a mostly finished visual suite with
  app-specific scientific cleanup; actual visual cohesion is strong, but release
  trust is materially behind Driver and two public apps are down. The one-app
  learning loop remains the right architecture after inserting Phase 0 and moving
  the strongest ecological hinge earlier.
- **Evidence invalidated:** "public link returned HTTP 200" is no longer sufficient
  public-app verification; a scheduled workflow that exits successfully after its
  date gate is not fresh refresh evidence; expert-review prose alone does not state
  current fix status; the Small Mammal app cannot currently be treated as the
  unquestioned suite quality oracle.
- **Artifacts/non-impact:** canonical Driver SHA-256 values remain cascade
  `47b98e48ebf3891c151588c87691fee63760bdf8b66196dc4e7ffa3d0ae1f3fe`, search
  `a11a072d331afc72fe04aeedfe200bfab28a3122f59dfd556ee78901c0374f0e`, meta
  `00120c52a156fffe49146d952cfc3b871805ce8911869374e51fa2ac5b8d14de`, codebook
  `a79cc754a0d984e8593fdbf84ccde518a6a6416a7bfbbc86d87e9de49a4138c3`, and
  manifest `92b46277d4aa9cee08941855a3693296298c14c74c774d7b5452f93a63441e79`.
- **Failure/cleanup:** `jq` is not installed; the checksum audit was rerun read-only
  with the bundled Node runtime. No rebuild, deploy, public write, workflow dispatch,
  manifest rewrite, lock, stage, backup, pending file, or generated data occurred.
- **Residual risk:** the companion audit is static/browser-level until each app runs
  in a pinned R toolchain. The two startup errors have no public diagnostic log, and
  a stale manifest is a release blocker but not proven to be the sole outage cause.
  Companion workflows remain capable of unsafe publication until Phase 0 lands.
- **Next action:** begin Small Mammal pass 1. Install the app-local governance and
  handoff, capture the last-known-good release identity, add content-aware health and
  manifest/boot gates, port/test the reviewed effort resolver, rebuild only in the
  pinned runtime, restore the public app, and then close its knowledge package before
  starting Phenology.

### 2026-07-18 07:50 MST - Small Mammal pass-1 implementation checkpoint / root

- **Changed/classification:** updated only the Driver suite evidence register and
  implication backlog with the detailed Small Mammal working-tree checkpoint.
  Classification is `suite-platform`, `scientific-contract`, and
  `Driver-impacting`; the current Driver artifact implication is **NONE / HOLD
  CURRENT BYTES**. No Driver estimator, app code, source lock, workflow, generated
  artifact, or manifest changed.
- **Sibling starting state:** Small Mammal `main` began clean at
  `39dca56c69ef11188333effefd4b2d5bc28948ee` and remains based on that commit with
  uncommitted current-session changes. Its public Connect URL still showed Posit
  `Startup Error`; the committed manifest retained ten known runtime mismatches.
- **Sibling implementation evidence:** installed app-local governance, handoff,
  and Driver knowledge-package scaffolds; ported the Driver-reviewed exact physical
  trap-event resolver; added adversarial pure-helper fixtures; corrected
  outcome-conditioned species effort; made export/codebook grain and fields
  explicit; added exact 46-site/load/schema/index/checksum/package-provenance gates;
  froze CI/refresh R 4.5.2, jammy snapshot `2026-07-15`, Haswell/one thread, and
  immutable official action commits; changed refresh to stage/validate an immutable
  candidate and publish only a review branch/PR; added an app-specific ready marker
  and semantic main-push health workflow.
- **Static test process/result (PASS):** system Ruby 2.6 `YAML.safe_load` parsed all
  three Small Mammal workflows; `bash -n scripts/post_deploy_smoke.sh` passed;
  `git diff --check` passed. The initial unsupported `YAML.load_file(..., aliases:)`
  invocation failed and was replaced by the compatible parser call. No R test is
  included in this PASS.
- **Runtime/publication result (BLOCKED):** the local environment has no R,
  Docker, or Podman. GitHub CLI 2.96.0 is installed, but `gh auth status` reported
  the saved active `tgilbert14` token invalid. Per the publication contract, no
  branch, commit, push, draft PR, Actions run, manifest candidate, merge, refresh,
  or deployment was created. Required recovery is `gh auth login -h github.com`.
- **Expected versus actual:** expected a safe non-watched draft PR to supply the
  missing pinned R evidence; actual static work completed but authentication
  stopped publication before any external write. The public outage therefore
  remains unresolved and the app pass remains open.
- **Artifacts/non-impact:** no Driver generation ran. Canonical SHA-256 values remain
  cascade `47b98e48ebf3891c151588c87691fee63760bdf8b66196dc4e7ffa3d0ae1f3fe`, search
  `a11a072d331afc72fe04aeedfe200bfab28a3122f59dfd556ee78901c0374f0e`, meta
  `00120c52a156fffe49146d952cfc3b871805ce8911869374e51fa2ac5b8d14de`, codebook
  `a79cc754a0d984e8593fdbf84ccde518a6a6416a7bfbbc86d87e9de49a4138c3`, and
  manifest `92b46277d4aa9cee08941855a3693296298c14c74c774d7b5452f93a63441e79`.
- **Evidence invalidated:** the suite register's Small Mammal `PASS PENDING` and
  `no executable tests` descriptions are superseded by `PASS IN PROGRESS` and
  authored-but-unexecuted fixtures. The baseline outage, committed-manifest drift,
  and lack of green runtime evidence remain factual.
- **Failure/cleanup/ownership:** auth was checked before branch creation or staging;
  nothing needed rollback. Driver documentation changes and Small Mammal code/docs
  changes are owned by this `root` session, uncommitted, and unpublished. No lock,
  stage, backup, pending artifact, production data, or public state changed.
- **Residual risk:** Small Mammal R syntax, fixtures, 46-site raw parity, manifest
  package availability, offline boot, UI funnels/accessibility/mobile behavior,
  Connect build, and semantic health are all unverified. Its current outage cause
  remains unisolated. Suite visual/retheme work intentionally waits behind release
  recovery so design changes do not obscure the diagnostic boundary.
- **Next action:** reauthenticate GitHub CLI, publish only the Small Mammal tranche
  as a draft PR, inspect the pinned CI/manifest evidence, fix failures without
  merging, restore and semantically verify production, complete the UI/cover pass,
  then close its knowledge package before beginning Phenology.

### 2026-07-18 15:36 MST - Small Mammal pass-1 production receipt vendored / root

- **Changed/classification:** superseded the earlier Small Mammal working-tree
  checkpoint with its complete app-local production receipt in the suite register,
  implication backlog, revamp plan, and canonical playbook. Classification is
  `suite-platform`, `scientific-contract`, and `Driver-impacting`; Driver implication
  remains **NONE / HOLD CURRENT BYTES** and learning disposition is **CONTEXT**. This
  documentation tranche does not run generation or change Driver app/data artifacts.
- **Sibling release identity:** Small Mammal documentation closed on `main`
  `957e56cc3af15d62387bfefbd37ee31623ae682b`; the exact Connect runtime remains
  `1615ab4e74fd16a2698de8431acb862d6cc4cebf` because the later merge changed only
  documentation. PR #77 head run `29663525911` passed, then final `main` validation
  `29663599017`, semantic production run `29663599007`, and Pages run `29663598641`
  all completed successfully.
- **Pinned runtime evidence:** exact-head run `29663236510` (job `88129323716`),
  final runtime-main validation `29663335706` (job `88129588478`), semantic run
  `29663335708` (job `88129588525`), and Pages run `29663335341` passed. The
  canonical deployable manifest is R 4.5.2, 91 packages, 117 files, SHA-256
  `f6c4a5ff74053b95e22fac7394f1930d2fe2329663737031b1c32f7a1f70bc54`.
- **Science/data result:** the source app now implements the exact reviewed physical
  trap-event contract: six status tokens, canonical A-J x 1-10 coordinates,
  multi-capture collapse, two exact double-trap markers, explicit placeholder
  uncertainty, and fail-closed ambiguity. Species CPUE uses all reviewed opportunity;
  the dormant `id_uncertain` path is fixed; Compare carries p-hat/mean N-hat and
  suppresses unsupported raw winners; tidy event/capture and monthly
  MNKA/CPUE/N-hat/p-hat exports plus codebook shipped. All 11 scientific fixtures,
  46/46 site bundles, 46/604/604 indexes, and 145-species contract passed. Coverage
  remains material: 49% of 8,200 bouts are single-night/index-only.
- **Product/public result:** Connect Last deployed reported `1615ab4` at 15:23 MST.
  A fresh public session served `ddl-app-ready=small-mammal-tracker-v1`, restored the
  JORN flow (6,093 captures, 2,252 individuals, 21 species, 31,584 reviewed
  trap-nights), exposed no Startup Error and no first-party console warning/error.
  Pages served the reviewed 1200x630 habitat social card, launch/repository controls,
  all nine companion links, and exact 46-site/145-species framing.
- **Reusable learning promoted:** validate installed-package provenance separately
  from Connect's absolute repository/network contract; remove only reviewed
  non-semantic build clocks; treat merge, Connect Last deployed, and public semantic
  health as separate identities; require one-argument Shiny custom-message handlers;
  keep refresh publication behind immutable reviewed candidates; carry effort,
  opportunity, detection, support, units, and NA conventions into UI and exports.
  Small-mammal status weights, trap-coordinate rules, MNKA windows, and closed-capture
  gates remain product-specific and must not be copied as generic suite science.
- **Driver decision/non-impact:** physical-event contract parity is closed, so no
  parity patch is needed in the current Driver. Exact current-source `siteID` x year
  join/support remains **UNKNOWN / HELD**; monsoon precipitation -> next-year CPUE is
  context only, not an inferential vote. No source pin, estimator, source lock,
  generated file, manifest, or Driver artifact byte changed. The separate idea branch
  remained untouched.
- **Artifacts/non-impact:** canonical Driver SHA-256 values remain cascade
  `47b98e48ebf3891c151588c87691fee63760bdf8b66196dc4e7ffa3d0ae1f3fe`, search
  `a11a072d331afc72fe04aeedfe200bfab28a3122f59dfd556ee78901c0374f0e`, meta
  `00120c52a156fffe49146d952cfc3b871805ce8911869374e51fa2ac5b8d14de`, codebook
  `a79cc754a0d984e8593fdbf84ccde518a6a6416a7bfbbc86d87e9de49a4138c3`, and
  manifest `92b46277d4aa9cee08941855a3693296298c14c74c774d7b5452f93a63441e79`.
- **Evidence invalidated:** the earlier auth block, unexecuted fixtures, ten-file
  drift, outage, candidate-manifest, republish-pending, and first-party handler-error
  states are superseded. Historical failures remain factual diagnostics.
- **Failure/residual risk:** the production dependency failure on `wk 0.9.5` proved
  that a locally truthful `Repository: CRAN` value was not a usable Connect URL; the
  corrected top-level absolute CRAN lane passed real production resolution. Five
  upstream bootstrap-datepicker language deprecations remain non-blocking. Mobile
  visual QA is unclaimed, although static responsive, focus, reduced-motion, and
  touch-target gates passed.
- **Next action:** publish this documentation-only Driver tranche through review,
  require final branch and `master` checks to pass with the artifact hashes unchanged,
  and only then begin Plant Phenology pass 2. Do not rebuild Driver v2 before all nine
  pinned packages and the complementary-product decision are complete.

### 2026-07-19 10:06 MST - Phenology pass-2 and Plant Diversity pass-3 continuity closeout / root

- **Changed/classification:** reconciled the central suite ledger with the completed
  Phenology and Plant Diversity passes; promoted their science, source, responsive,
  release, and production lessons into the learning loop, revamp plan, and playbook;
  and replaced the superseded cover prescription with an owner-reviewable artistic
  poster brief. Classification is `suite-platform`, `scientific-contract`, and
  `Driver-impacting`. Both sibling decisions are **HOLD/CONTEXT / NO DRIVER BYTE
  CHANGE**. This tranche changes Driver documentation only; it does not run Driver
  generation or edit Driver app, source, derived-data, manifest, or release bytes.
- **Phenology continuity receipt:** Pass 2 release head `cc0151d` passed workflow
  `29669603912`; merge/Pages/Connect commit `29c0ed1` passed the 46-bundle, 60-file
  runtime, R 4.5.2 / 92-package, Haswell/one-thread, exact-manifest, deterministic-index,
  offline-source, client-handler, science-fixture, and public semantic contracts.
  Manifest SHA-256 is
  `cc5e2a464b2c96772c6e2b441b55a4eabb603f36311c08d4342e4ed0f59a5325`;
  semantic production run `29670192516` and fresh HARV desktop/390/320 flows passed.
  Green-up onset, leaf-active duration, and coverage remain **HOLD / NO DRIVER BYTE
  CHANGE** until an exact eligible site-year join, censoring/support audit, registered
  temperature/onset model, and warm-desert alternative are reviewed. This compact
  receipt closes the chronological gap left by the prior Small Mammal handoff; it
  does not rewrite that historical entry.
- **Plant release identity:** the exact production code merge is
  `d6c48625f8268873bcd42d86285becaadbd57b4c`. Exact PR-head validation
  `29695040575` (job `88214223755`) passed on promoted artifact head
  `d51291bf570963c475595ab1cb9a9d41eba1bd59`; master validation `29695179837`
  (job `88214587699`), Pages `29695179559` (deploy job `88214620774`), and exact
  post-republish semantic attempt 2 in `29695179854` (job `88216101765`) passed.
  Governance-only closeout PR #10 head
  `52b0b6e61025af0e995b731e99bb1bc43f72bc5d` passed `29695932625` (job
  `88216579937`) and merged as `894893029582077c2677eece6351e2e4ffbcadf3`;
  docs-only master validation `29696162868` (job `88217192873`), semantic health
  `29696162847` (job `88217192767`), and Pages `29696162583` (deploy job
  `88217232845`) then passed. That later documentation merge does not replace the
  deployed app identity.
- **Plant exact receipts:** Connect request
  `00bdcf5f-babc-4a33-8307-144a221517f6` reports Last deployed `d6c4862` on Connect
  2026.06.1 with R 4.5.2 / 91 packages. Runtime token is
  `sha256:0765d8951843cf6fea09a295b260bfb53f1eb6708370748905a4a3941c85d2cb`
  and runtime-receipt file SHA-256 is
  `8c60432c053d45f033fe84d15d0a9a20db5c9f88040c35051af72cb816795768`.
  Manifest SHA-256 is
  `12ffe3496ac54a6504a04656236604abc64f4638d1ae92bfe103565c0d15cd51`;
  search-index SHA-256 is
  `889764559d21f4de9b0f71f1f7e9140f63f73015352063cf3b4ff720acdefd1b`.
  Cover token is
  `sha256:de6718b3b4e3557fdc395911cd98ce55be29db4d2a9b9038f1903814ed00413c`
  and cover-receipt file SHA-256 is
  `c52ff4e6198aae3174af2174699caaea95c9f39cddd5d76c16063da34ed2061d`.
  The validated family contains 46 plant bundles, 46 environment bundles, 34
  reference files, and 150 manifest files. Canonical master artifact `8444800158`
  has digest
  `sha256:a23b2f6ce8df2172626d83d683473bc2da53861f0d2f36580bcfeab6869f386a`.
- **Plant science/data result:** registered gates now require sampled opportunity
  before metrics, one deterministic bout per plot-year, recurrent panels for annual
  comparisons, a common 400 m² grain for cross-site richness, explicit support,
  Chao2 as an incidence lower bound rather than a generic effort correction,
  visible Unknown nativity, and spatially scoped references. The source family is
  exact and frozen but remains `legacy-partial`: original `builtAt`, NEON release,
  source cutoff, query receipt, raw digest, and sampled-empty 1 m² opportunity are
  unavailable. Repository dates, mtimes, manifests, and content hashes do not repair
  that missing upstream provenance. Short annual screens remain descriptive context.
- **Plant product/public result:** a fresh SRER flow showed 203 species, 33 plots,
  and 22.2% introduced relative cover; on-screen context, CSV export, and PDF report
  paths passed. Public desktop plus 390/375/361/360/320 px checks showed the full
  `SRER ready` state, a 44 × 44 Help target, no root overflow, disconnect, or output
  error, and the exact cover/social receipt. The production URL is
  `https://019ee109-30ae-006e-cb3b-143afeac57e3.share.connect.posit.cloud/`.
- **Failure caught and closed:** the first post-PR #8 production check found the
  Help control 94 px tall at 360/320 because Shiny `actionButton()` leaves its label
  as a text node inside `.action-label`; the sibling selector used by the first fix
  could not hide it. PR #9 zeroed inherited visual font size while preserving the
  accessible DOM label and restoring the icon. Candidate run `29694888946` (job
  `88213835069`) then failed only the intentional exact-byte gate, uploaded artifact
  `8444715871` with digest
  `sha256:be763c5432e20950bbfa2e72f61ea53da27deb3cae93047f92708693d3cb9855`,
  and was promoted exactly before the green validation and production QA above.
- **Reusable learning promoted:** define the observational opportunity before the
  estimator; preserve unit, denominator, support, censoring, unknown classification,
  spatial scope, and upstream-receipt limits from UI through exports; treat a hash as
  exact-byte evidence rather than source-vintage evidence; and test framework markup
  at both sides of every responsive seam. The Plant prevention matrix is
  390/375/361/360/320 because its status/help/theme grid changes at 360 px.
- **Cover-direction decision:** the prior identical dark-shell/constellation/mascot
  prescription and dense eight-part above-fold formula are superseded pending owner
  approval. The working face is a creative, intentionally art-directed poster for a
  non-scientist: one dominant app-native object or moment, one 3–7 word human hook,
  one 6–12 word plain-language promise, and one CTA. Methods, metrics, CAN/CANNOT,
  provenance, receipts, routes, and suite relationships move below the fold. The
  later owner-approved Suite Living Poster V1 contract supersedes this entry's
  “not cloned hero layouts” clause: all companions now share one structural frame
  while their art, palette, copy, crop, and scientific boundary remain app-native.
  Documentary images require clear provenance; generated art must be visibly
  stylized rather than pseudo-documentary.
  A separate validated 1200 × 630 social composition remains required.
- **Driver decision/non-impact:** Plant common-grain richness,
  native/introduced/unknown cover, cross-scale occurrence, reference completeness,
  and support are **CONTEXT / NO DRIVER BYTE CHANGE**. Composition is not phenology
  or slow standing-structure context, and richness is not productivity. Reconsider
  ingestion only
  after one complete matching future receipt across all 46 bundles plus
  `site_index.rds`, an explicit sampled-opportunity ledger, recurrent/common-grain
  support, and a measured eligible Driver site-year join. Phenology remains held as
  stated above. No Driver v2 inference or build is authorized by either pass.
- **Artifacts/non-impact:** canonical Driver SHA-256 values remain cascade
  `47b98e48ebf3891c151588c87691fee63760bdf8b66196dc4e7ffa3d0ae1f3fe`, search
  `a11a072d331afc72fe04aeedfe200bfab28a3122f59dfd556ee78901c0374f0e`, meta
  `00120c52a156fffe49146d952cfc3b871805ce8911869374e51fa2ac5b8d14de`, codebook
  `a79cc754a0d984e8593fdbf84ccde518a6a6416a7bfbbc86d87e9de49a4138c3`, and
  manifest `92b46277d4aa9cee08941855a3693296298c14c74c774d7b5452f93a63441e79`.
- **Evidence invalidated:** the central ledger's Plant `PASS PENDING`, 13-mismatch,
  single-test, and startup-only state is superseded by the exact release above. The
  earlier conclusion to preserve the suite's constellation/mascot/dense cover shell
  is superseded by owner review and the pending artistic-poster brief. Historical
  release failures remain factual. No Driver build or release evidence is invalidated.
- **Validation/cleanup:** Driver documentation received Markdown/static consistency
  review and exact artifact rehashing; Driver R/build tests are N/A because no app,
  R, source, generated, or manifest input changed. No rebuild process or
  `.cascade-rebuild.lock` exists, and no backup, pending artifact, or temporary data
  was created. The first local UTF-8/fence loop used scalar syntax that zsh treated
  as one filename; it made no change and the array-form rerun passed. Plant
  code/release and governance merges are cleanly separated so the public app remains
  pinned to `d6c4862` while documentation closes on `8948930`. Independent final
  review caught and corrected the stale `1/2` outage count and Phenology baseline
  row; the accurate current state is two of three discovered outages restored, with
  Ground Beetle still open.
- **Residual risk/next action:** Plant's exact bytes still cannot answer the missing
  upstream vintage or sampled-empty opportunity questions; its released generated
  cover is only a baseline subject to the new suite poster review. Merge this
  Driver documentation tranche with all five Driver hashes unchanged. Then pause
  before Vegetation Structure cover implementation until the owner approves the
  artistic direction; once approved, run the full one-app learning loop and do not
  begin another app until Vegetation is production-verified and its lessons are
  vendored back here.

### 2026-07-19 18:16 MST - Small Mammal documentary V4 dual-surface checkpoint (superseded by Cover V5) / root

- **Changed/classification:** updated only this handoff, the suite learning loop,
  revamp plan, and reusable playbook. The central Pass 1 row and priority brief now
  replace stale pre-poster release evidence rather than duplicating it.
  Classification is `suite-platform` and `Driver-impacting`; the exact decision is
  **NONE for the Living Poster pattern / CONTEXT ONLY for the existing mammal
  signal / NO DRIVER BYTE CHANGE**. No Driver app, estimator, source lock, workflow,
  generated artifact, data file, or manifest changed.
- **Sibling release identity:** Small Mammal runtime merge
  `bdf56b0482ac76364e7055107361d58d8728d782` is the exact deployed application;
  documentation-only closeout merge
  `8d650b787075bb548d17f8380060597f5a8ff7f9` is the later repository identity. The
  production manifest records R 4.5.2, 91 packages, 118 files, and SHA-256
  `90c1366fcd51c507cb786a45a60dd59607a6980f97fc2e4d2e21b29af326d28e`.
- **Product/public evidence (corrected by the closeouts below):** Connect deployment
  #122 reported exact `bdf56b0` at 2026-07-19 18:00 MST and opened with the concise
  documentary V4 first-run panel: a large real USGS Sherman-trap photograph, “One trap night.
  A whole population story.”, “Follow tagged small mammals across years of return
  visits.”, and “Pick a place”. Desktop, 390 x 844, and 320 x 800 browser checks
  found no root overflow; the app shell stayed on one row at 320. Pages run
  `29710189059` passed on attempt 3 after attempts 1 and 2 failed only on GitHub
  HTTP 503 responses, but it still served documentary V4 and is not artistic
  dual-surface evidence. Brief documentary Pages parity arrived later in PR #85 /
  merge `eb9e1a3`; neither release shipped the owner-selected screenprint. Cover V5
  / PR #86 below is the first valid artistic dual-surface receipt.
- **Learned:** a public showcase and its launched app are one first-impression
  contract even though their implementations differ. Updating only Pages can leave
  the in-app pre-selection state looking like the retired cover, so each release
  must verify hook, promise, CTA, dominant art, and claim boundary on both surfaces.
  A nominal 320-pixel viewport yielded only 305 usable layout pixels; inspect the
  framework-generated gutters, brand/actions, and top-bar wrap in addition to the
  poster component itself.
- **Test process/result:** started clean from `origin/master`
  `c6d7c74a644375d3bef210b42d7c754d4ca43825` on branch
  `agent/driver-small-mammal-poster-handoff`; confirmed no rebuild lock. Ran
  `git diff --check`; strict Node UTF-8/LF/no-BOM/control/trailing-whitespace/code-
  fence checks on all four changed Markdown files; table-shape checks on the suite
  register; stale-current-receipt scans; changed-file scope review; and SHA-256
  rehashing of the five Driver release files. Independently resolved both sibling
  commit objects and parsed the `bdf56b0` manifest as 91 packages/118 files while
  reproducing its exact SHA-256. Expected and actual result: PASS. Driver
  R/build/browser gates are N/A because the Driver runtime and publication surfaces
  did not change.
- **Evidence invalidated:** only the central current-state references to Small
  Mammal runtime `1615ab4`, 117 files, manifest `f6c4a5ff...`, closeout `b05cecc`,
  and a Pages-only documentary V4 endpoint are superseded. Their dated historical
  receipts remain factual. No Driver release, determinism, science, manifest, boot,
  browser, or publication evidence is invalidated.
- **Artifacts/non-impact:** no generation or promotion ran. Canonical Driver
  SHA-256 values remain cascade
  `47b98e48ebf3891c151588c87691fee63760bdf8b66196dc4e7ffa3d0ae1f3fe`, search
  `a11a072d331afc72fe04aeedfe200bfab28a3122f59dfd556ee78901c0374f0e`, meta
  `00120c52a156fffe49146d952cfc3b871805ce8911869374e51fa2ac5b8d14de`, codebook
  `a79cc754a0d984e8593fdbf84ccde518a6a6416a7bfbbc86d87e9de49a4138c3`, and
  manifest `92b46277d4aa9cee08941855a3693296298c14c74c774d7b5452f93a63441e79`.
- **Failure/cleanup:** the two Pages HTTP 503 failures were external publication
  attempts and recovered without source changes on attempt 3. This Driver docs-only
  handoff had no failed local gate, created no lock/stage/backup/pending/temp data,
  and changed no credential or external state.
- **Residual risk/next action:** browser coverage remains finite, and this local
  documentation tranche still requires coordinating-owner review, commit, remote
  checks, and merge. After that docs-only closeout, continue Vegetation Structure
  through its complete app-local release and vendor its new evidence here before
  starting another app.

### 2026-07-19 21:58 MST - Small Mammal documentary Pages correction and Vegetation Pass-4 core handoff / root

- **Changed/classification:** corrected the Small Mammal artistic-Pages identity;
  vendored the Vegetation official-source, science, promotion, Living Poster, and
  core production evidence into the central register, revamp plan, playbook, Data
  Takeaways, and Expert Review; and recorded the explicit pause before Pass 5.
  Classification is `suite-platform`, `scientific-contract`, and
  `Driver-impacting`. The exact Vegetation disposition is **HOLD / CONTEXT ONLY /
  NO DRIVER DATA BYTE CHANGE**. This tranche changes documentation only: no Driver
  app code, source lock, estimator, generated artifact, manifest, or public surface
  changes.
- **Small Mammal correction (superseded by Cover V5 below):** the prior 2026-07-19
  handoff incorrectly cited Pages run `29710189059` as artistic dual-surface proof.
  That run remains a valid documentary-V4 receipt. PR #85 / merge
  `eb9e1a3e9e91096a1c1a82ebf116bf85d33405e3`, PR CI `29711968094`, main CI
  `29712103176`, Pages build `29712102838`, and production semantic run
  `29712103164` established concise documentary Pages parity with Connect #122 on
  `bdf56b0`: both surfaces carried the same real USGS photograph and old copy. They
  were not the owner-selected artistic poster; PR #86 / `c4c46fce` below replaces
  them as current cover authority.
- **Vegetation source/science receipt:** Pass 4 targets NEON
  `DP1.10098.001`, official `RELEASE-2026`, provisional data excluded, DOI
  `10.48443/pypa-qf12`, across 42 sites. Raw family SHA-256 is
  `e8d78dd776fa4188c3f237548b7d2ab185eb5c03bc7b220991d03753ebca3e29`;
  bundle family SHA-256 is
  `3e62514de12b0d7b11cbe8aa53dde76d9f05f65c0174418a3df64e1261a88ffb`.
  The event-first family preserves source `uid`, exact `mapping_source_uid`, every
  measurement row, every published opportunity row, supported sampled-absence
  zeros, channel-specific area/support, and plot uncertainty. Forty-nine
  measurement-only plot-events / 4,365 rows / 11 sites are retained as
  `held_opportunity_source_missing`; the app invents no opportunity ID, date,
  effort, presence, absence, design, coordinates, area, or denominator and excludes
  those events from scaling and derived summaries.
- **Physical-channel boundary:** `tree_dbh` is bole cross-section at breast height;
  `shrub_sapling_basal` is shrub/sapling stem-base cross-section. Both can use
  m²/ha, but their
  measurement height, threshold, sampled area, and physical meaning remain
  disjoint. The exact 42-site x two-channel index carries the selected channel into
  the app; no cross-channel rank, pooled magnitude, forest/shrub classification, or
  annualization is authorized.
- **Candidate/promotion identity:** exact reviewed candidate head
  `a8ccb56e95f643ba9343ca13d176782ebc050017` passed run `29715249829` and emitted
  candidate artifact
  `vegetation-release-candidate-a8ccb56e95f643ba9343ca13d176782ebc050017-29715249829`
  (artifact ID `8450700945`, 28,378,366 bytes) plus raw artifact ID `8450530222`
  (29,782,052 bytes). Independent inspection verified 55 files / 54 payloads, 42
  sites, 68 runtime files, 91 packages, R 4.5.2, exact source-gap counts, and exact
  geo-package URL pins. Promotion commit
  `800bd5ea64d5aa4f2eab194c1b16dcbee5a0638e` has the candidate head as its direct
  parent, changes exactly the 54 ledger payload paths, and every committed blob
  independently matches its artifact checksum.
- **Core release/publication identity:** final PR #4 head
  `5c7456b16abae2569d037bb3b731a9e5065b0906` passed exact-head CI
  `29716974286`; diagnostic artifact
  `vegetation-structure-derived-5c7456b16abae2569d037bb3b731a9e5065b0906-29716974286`
  is artifact ID `8450993821` (92,307 bytes). PR #4 merged as
  `987c102b84de98f18c11dd98de6c8113ab7f4c8c`; Pages run `29717224521` passed and
  Connect deployment #55 successfully fetched and serves that exact merge under R
  4.5.2 with all 91 packages provided, including `wk 0.9.5`. This closes the earlier
  malformed dependency-URL failure mode for the core release.
- **Product/public result:** Pages and Connect now lead with the responsive
  screenprint Living Poster “Tagged. Measured. Still changing.”, promise “Follow
  real trees and shrubs through years of change.”, and CTA “Pick a place”. The
  source/art disclosure and suite bridge remain below the brief poster face. Public
  Pages desktop geometry, canonical metadata, disclosure, Driver link, and no root
  overflow passed; Connect opened the same entry promise and the 42-place gateway.
- **Open correction / no premature closeout:** Connect deployment #55 logs exposed
  one non-scientific landing-state warning: the hidden `baBar` Plotly source was
  queried before registration. A gated event listener correction is in PR #5. Its
  merge commit, main CI, final Connect deployment, clean post-landing logs, bar-click
  interaction, and full mobile receipt remain intentionally pending. Therefore this
  entry says **core merged / production closeout pending** rather than converting a
  known warning into an inferred PASS.
- **Driver decision/non-impact:** current Driver bytes remain unchanged. The
  released app contributes channel-qualified slow standing-structure context and a
  stricter observation/opportunity contract; it does not contribute annual
  productivity, biomass, carbon, a causal edge, or a vote. The existing strict
  `WOOD` hold remains. Any future field requires a separately reviewed adapter and
  Driver rebuild from the exact promoted source with channel/support fields,
  measured eligible joins, and old/new parity.
- **Reusable learning:** use one brief hook/promise/CTA across independently tested
  entry surfaces; serve checksum- and dimension-declared responsive art; build an
  event ledger before summaries; retain source and mapping UIDs; treat missing
  opportunity source as held rather than zero; keep equal-unit physical channels
  disjoint; independently reconstruct derived outputs; and promote only an artifact
  bound to an exact reviewed head, direct-parent commit, path ledger, and checksum
  proof.
- **Validation/non-impact:** documentation scope, UTF-8/LF/control-character,
  Markdown fence, table-shape, stale-receipt, and `git diff --check` gates passed.
  The first stale-state assertion omitted the app name and therefore matched other
  apps' legitimate `PASS PENDING` rows; it changed no file, and the app-scoped
  Vegetation rerun passed.
  Rehashing confirmed canonical Driver SHA-256 values remain cascade
  `47b98e48ebf3891c151588c87691fee63760bdf8b66196dc4e7ffa3d0ae1f3fe`, search
  `a11a072d331afc72fe04aeedfe200bfab28a3122f59dfd556ee78901c0374f0e`, meta
  `00120c52a156fffe49146d952cfc3b871805ce8911869374e51fa2ac5b8d14de`, codebook
  `a79cc754a0d984e8593fdbf84ccde518a6a6416a7bfbbc86d87e9de49a4138c3`, and
  manifest `92b46277d4aa9cee08941855a3693296298c14c74c774d7b5452f93a63441e79`.
  Driver R/build/browser gates are N/A because no runtime input or output changed.
- **Next action:** after coordinating-owner review, add the exact PR #5/main/final
  Connect receipts, close the Vegetation app-local production record, merge this
  docs-only Driver tranche, and pause. Do not begin Ground Beetle or any other app
  until the owner deliberately resumes the program.

### 2026-07-19 - Vegetation Pass-4 runtime release and reset-picker hold / root

- **Changed/classification:** vendored the exact Vegetation warning fix, runtime
  enhancement, science-boundary checks, export checks, and the newly discovered
  reset-path defect into the central learning record. Classification is
  `suite-platform`, `scientific-contract`, and `Driver-impacting`. The decision
  remains **HOLD / CONTEXT ONLY / NO DRIVER DATA BYTE CHANGE**. This Driver tranche
  changes documentation only; no Driver code, source lock, estimator, generated
  artifact, data file, manifest, or publication surface changed.
- **Plotly warning correction:** the gated server listener fix passed exact-head CI
  `29718292956` at head `5baa6a023a9763d03e15d2341985b8d492e36755`
  after expected manifest-only run `29717387935`. Its diagnostic artifact was ID
  `8451426404` (92,308 bytes). PR #5 merged as
  `91a7814c9e1275c5a890aed4a9c186485f614e60`; main CI `29718542229`
  produced artifact ID `8451506471` (92,308 bytes), Pages run `29718541621`
  passed, and Connect deployment #56 served exact `91a7814` under R 4.5.2 with all
  91 packages. Fresh landing and repeated bar-click checks were clean.
- **Runtime release identity:** PR #6 added an accessible loading focus boundary,
  idempotent start/completion handling, focus restoration, reduced-motion tour,
  byte-shared active-channel plot-summary CSV/ZIP export, a Size Lab-local eligible
  plant selector, and keyboard-operable named pin groups. Implementation commit
  `7c1ced5c68e2ab32bb698f2f1a913f22a46541f9` was followed by exact manifest
  promotion `e5a12add8b1227453a904ff14741b92a5a435759`; the archived candidate
  inspector is pinned by SHA-256
  `819eca6d2f9a9b0663b8ad075796b0c558c5af07f740d3f5aa780826257416c5`.
  Expected manifest-only run `29719846128` uploaded artifact ID `8452015013`; the
  promoted manifest SHA-256 is
  `c9356c29aaa1f6bf869442ceb44eca81c5128c86c9352a1256fbae8c374fac6b`.
  Exact-head run `29720142868` passed with artifact ID `8452100740` (92,307
  bytes; archive SHA-256
  `6eb1b916e029c7c61d8e25b83a2b09c9cbfff3aa2962bcf5e50e2b0dfb4083cc`).
  PR #6 merged as `433bbd25acbe48224a75368c9edd6504e55271bd`.
- **Merged/public identity:** main CI `29720341082` passed and emitted artifact ID
  `8452189687` (92,307 bytes; SHA-256
  `c4c84cf70f069fab6d086738e35b6c95c117244a0b9833fcfb5e78b717aa7d49`).
  Pages run `29720340743` passed with artifact ID `8452121645` and deployment
  `5517445662`. Connect deployment #57 successfully published exact `433bbd25`
  under R 4.5.2 with all 91 packages.
- **Science-boundary QA:** BART loaded both physical channels and preserved their
  separate summaries. The standalone BART shrub/sapling plot-summary CSV was
  byte-identical to `plot_summary_latest.csv` in the eight-file site ZIP (both
  SHA-256
  `fddca062b6e9a69ed72dd7f00b27725adc45d773755878fb39f3ec8614259a7e`);
  PDF, full/flag-specific QC, plant CSV, plant/QC cards, and pinned-chart PNG paths
  also produced valid files. JORN's 50 exported tree contexts split into 25
  supported `sampled_absence` zeros and 25 `held_sampling_impractical` contexts;
  the UI reported 25 supported plots, zero live trees/species/stems/area, and no
  enabled plant or champion action. WOOD remains held-only: all 50 contexts are
  held (14 source-missing plus 36 opportunity-unknown), its 452 shrub/sapling rows
  include 411 live records, and neither physical channel has a supported context.
  These cases prove that supported zero, held, and missing are not interchangeable.
- **Open runtime defect / no premature closeout:** post-release QA found that after
  a loaded site, **Change site** returned to the Living Poster but did not repopulate
  the server-backed Selectize choices. A fresh session worked, so this is a reset
  lifecycle defect rather than missing site data. The reusable fix must refresh the
  picker on both initialization and reset and carry a browser regression gate.
  At this checkpoint the reset-picker PR/head, exact-head CI/artifact, merge, main
  CI, Pages, Connect deployment, and clean-log/mobile matrix remained open; the
  2026-07-20 closeout below supplies those exact identities. PR #6 / deployment #57
  remains exact evidence for the capabilities above, but it is not final Pass-4
  production-closeout proof.
- **Interim learning, superseded below:** loaded application and inferred
  output/source state appeared sufficient to gate `plotly::event_data()`, but the
  later #58 server logs disproved that assumption and the final entry records the
  raw-event contract. Stateful server-backed pickers need explicit initialization
  and reset contracts; making their container visible is not enough. Export QA
  should compare the same promised table byte-for-byte across standalone and archive
  paths.
- **Driver decision/non-impact:** Vegetation remains channel-qualified slow
  standing-structure context: tree-DBH bole cross-section and shrub/sapling
  stem-base cross-section stay disjoint, supported zero remains distinct from held,
  and no annual productivity, biomass, carbon, causal edge, or vote is added. Gate
  1–7 app-local source/science/release requirements are satisfied; gate 8—the
  separately reviewed Driver adapter/rebuild with exact source, support, measured
  joins, and old/new parity—remains closed.
- **Artifacts/non-impact:** canonical Driver SHA-256 values remain cascade
  `47b98e48ebf3891c151588c87691fee63760bdf8b66196dc4e7ffa3d0ae1f3fe`, search
  `a11a072d331afc72fe04aeedfe200bfab28a3122f59dfd556ee78901c0374f0e`, meta
  `00120c52a156fffe49146d952cfc3b871805ce8911869374e51fa2ac5b8d14de`, codebook
  `a79cc754a0d984e8593fdbf84ccde518a6a6416a7bfbbc86d87e9de49a4138c3`, and
  manifest `92b46277d4aa9cee08941855a3693296298c14c74c774d7b5452f93a63441e79`.
  Driver runtime/build/browser gates remain N/A because no runtime input or output
  changed.
- **Checkpoint next action:** land and production-verify the reset-picker fix, add
  exact final-runtime evidence, then finish the separate app-local and central
  documentation closeouts. The 2026-07-20 entry below closes the runtime action,
  records the later app-local docs publication, and separates its append-only
  receipt candidate. Pause before Ground Beetle or any other companion app.

### 2026-07-20 - Vegetation Pass-4 production closeout / root

- **Changed/classification:** superseded the pending runtime state above with the
  exact reset, Plotly-registration, publication, responsive, science-boundary, and
  clean-log receipts for Vegetation Pass 4. Classification is `suite-platform`,
  `scientific-contract`, and `Driver-impacting`. Pass 4 is **COMPLETE / PRODUCTION
  VERIFIED**; its Driver disposition remains **HOLD / CONTEXT ONLY / NO DRIVER DATA
  BYTE CHANGE**. This central tranche changes documentation only. Vegetation's
  app-local documentation is published through PR #9 / merge `3391e70`, and its
  append-only receipt is published through PR #10 / merge `da466ea`. Runtime,
  documentation, and receipt authority remain separate; neither documentation
  identity is inferred from or substituted for the authoritative runtime release.
- **PR #7 reset lifecycle:** implementation
  `3835451f6945b25eca4ef31b4d0882b6406c07ae` moved both initial and reset population
  of the complete 42-site server-backed Selectize family through one helper.
  Promotion `8389c9c2d1a723b03f0e1ab88f64732fe454a134` passed exact-head run
  `29722349642`; artifact `8452911612` was 92,307 bytes with SHA-256
  `dde4ae1bac76051758abdd2f70a8d620c562949a907d6e2ed1b631992457af8d`.
  PR #7 merged as `0709bd021c7c9f142b1f280aa83b2cf3afd49f30`; main run
  `29722614074` emitted artifact `8453019545` (92,307 bytes; SHA-256
  `337816a4e4171b9e629119186979c6bd962d30b5daa33aff8fb601af122300a0`).
  Pages run `29722613509` emitted artifact `8452933484` (3,889,240 bytes;
  SHA-256
  `8de384a248795a09547d248e6353f83f2303f4c04291d5531f38ffe7a2ba92f7`)
  and deployment `5517850060`. Connect deployment #58 served exact `0709bd0` and
  live BART -> Change site -> search JORN returned one exact result and loaded it.
- **Failure caught after PR #7:** Connect #58 was visibly functional and its browser
  console was clean, but fresh worker server logs at 23:48:50, 23:53:51, and
  23:54:27 MST emitted the plotly warning that `plotly_click` for source `baBar` was
  not registered. This failed production closeout and invalidated the inference that
  application/output state checks proved source registration. The source family,
  picker repair, science checks, and artifact bytes remained valid; the clean-log
  claim did not.
- **PR #8 registered-event lifecycle:** plotly R 4.12 registers declared Shiny event
  IDs only after `renderPlotly()` prepares the widget. Implementation
  `4ce0cb7b3a7125780a5c7ca60c28a3eae71a88f5` therefore retained explicit
  `event_register("plotly_click")`, triggered the observer from raw
  `session$rootScope()$input[["plotly_click-baBar"]]`, and only then called
  `event_data(..., priority = "event")`. Site state or zero data cannot trigger the
  read, while event priority preserves repeated identical clicks. Expected
  manifest-only run `29723373295` emitted artifact `8453312072` (92,307 bytes;
  SHA-256
  `986bd3f29a16cd945dedb97f2dc2e26ab750e215a4283c164b066417778d0f72`).
  Manifest promotion `06904fe227119c2b87f80c9dc8334f19f7f79b05` passed exact-head run
  `29723718100`; artifact `8453460662` was 92,307 bytes with SHA-256
  `a37b64aa7bff81a4f963142ee9e19bb2737a5758697d29c222d92e4356229871`.
- **Authoritative runtime merged/public identity:** PR #8 merged as
  `d566b30ec8eb52ae984325da402cadfec3f18bc9`. Main run `29724062900`
  passed and emitted artifact `8453599842` (92,307 bytes; SHA-256
  `cf0fb363314e40004036652bd8968f8849196e51f9f626492c49e6bc08104f5f`).
  Pages run `29724062095` passed and emitted artifact `8453482888` (3,889,230
  bytes; SHA-256
  `24dda716e7d739d288cbacac2e958ffb587b86cc999ddb0b4e0072f0ac23cba1`)
  through deployment `5518123037`. Connect deployment #59 fetched and serves exact
  `d566b30` under R 4.5.2 with all 91 packages; deployment completed in four
  seconds.
- **App-local documentation publication identity:** PR #9 exact head
  `68497de328b2723aa997e7016397bfd266e22337` passed CI `29724891796`; artifact
  `8453930434` was 92,307 bytes with SHA-256
  `f92b5a9fc3d7eb1e9dbb70b894bed6882eff9c94d22a5907d3ec0207225684ce`.
  PR #9 merged as `3391e702e7be80a3f049c905782661f043be8db8`. Main CI
  `29725238531` passed and emitted artifact `8454053110` (92,307 bytes; SHA-256
  `71ec40bdfe63c2e2987a622c0759ad6c31bf3a749ef6c10a008a82afc1b9ef7f`).
  Manifest SHA-256 remained
  `b497f2e9f4228d772745b220da3f2ba6e9da00b8af4fec61af4272103d2e330c`, and
  search-index SHA-256 remained
  `c4d145046d9486d7c7cf2c85339200ba1eaad3cf7e0de22bb2e378c7c944fc4b`.
  Pages run `29725237988` passed with artifact `8453952616` (3,902,344 bytes;
  SHA-256
  `d871b82ae790998f03d8228981bcce3921be5724a97b52eabd27d72ee0948265`)
  and deployment `5518345576`. Connect deployment #60 fetched and serves exact docs
  merge `3391e70` under R 4.5.2 with all 91 packages after four seconds. Its server
  logs contain only benign plotly/shinyjs package-built-under-R-4.5.3 warnings, and
  fresh public Pages and Connect landings are clean. These governance/publication
  changes leave the PR #8 runtime family unchanged.
- **Append-only receipt publication identity:** PR #10 exact head
  `a606f9217f9110a80eff567e34668349b27d3c9f` passed run `29725664115`. Artifact
  `vegetation-structure-derived-a606f9217f9110a80eff567e34668349b27d3c9f-29725664115`
  was ID `8454216674`, 92,307 bytes, with SHA-256
  `8f75c1f43f6e47fd11ae9aa8894861b846e600c1e01821aedca10bcfb8a45946`.
  Its manifest and search index were byte-identical to the documentation release.
  PR #10 merged as `da466ea2495df3b03cb472bc2c6c65930ca5314a`. Main CI
  `29725954423` passed and emitted artifact
  `vegetation-structure-derived-da466ea2495df3b03cb472bc2c6c65930ca5314a-29725954423`
  (ID `8454339056`, 92,307 bytes; SHA-256
  `2c28c917acee6848bd36ecfaad873d42df1d5a42c26264455362d62d305423ec`).
  Independently downloaded manifest and search-index files remained byte-identical.
  Pages run `29725953990` passed with artifact `8454236113` (3,902,883 bytes;
  SHA-256
  `8e27e003767947d389ec1f87db9357c24cfe2894e7c0208b1b3afa163833f67d`)
  and deployment `5518482150`. Connect deployment #61 fetched and serves exact
  receipt merge `da466ea` under R 4.5.2 with all 91 packages after four seconds.
  Server logs contain only two benign plotly/shinyjs package-built-under-R-4.5.3
  warnings and zero `baBar`, `event_data`, not-registered, undefined-event, or
  Shiny runtime errors. Fresh Connect and Pages landing smoke passed the H1, CTA,
  picker, suite bridge, disclosure, zero root overflow, and no visible failure.
  This append-only receipt does not replace authoritative runtime merge `d566b30`
  or app-local documentation merge `3391e70`.
- **Final production/browser result:** a fresh #59 session loaded BART and opened
  the same `baBar` selection twice from two identical clicks. Change site then
  returned the complete picker, one exact JORN match loaded, JORN retained its
  supported-zero boundary, and WOOD remained held rather than zero. Landing widths
  390/375/361/360/320 and loaded widths 320/390 all had zero root horizontal
  overflow, visible/in-bounds primary controls, and no Shiny error or disconnect.
  The exact #59 worker's 33-entry browser slice had zero warning/error, zero suspect
  `baBar`/`event_data`/undefined/Shiny entries, and zero disconnect. After those
  actions, #59 server logs contained only benign plotly/shinyjs
  package-built-under-R-4.5.3 warnings and zero `baBar`, `event_data`,
  not-registered, undefined-event, or Shiny runtime errors.
- **Science boundary/non-impact:** the final interaction release does not change the
  official 42-site RELEASE-2026 event/stem family. BART continues to expose the two
  physical channels separately; JORN preserves supported sampled-absence zeros;
  WOOD remains held-only; and tree-DBH bole cross-section stays disjoint from
  shrub/sapling stem-base cross-section. The app adds no annual productivity,
  biomass, carbon, causal edge, or inferential vote. App-local gates 1–7 and runtime
  production verification are complete; gate 8 remains the separately reviewed
  Driver adapter/rebuild with exact source, channel/support fields, measured joins,
  and old/new parity.
- **Reusable learning:** server-backed picker state has an initialization-and-reset
  lifecycle, not merely a visibility state. For server-side Plotly reads, an
  inferred loaded/output condition is weaker than the raw registered event that can
  exist only after widget preparation. Every public release needs browser-console
  and worker-server-log review after fresh load, repeated identical interaction,
  reset, and re-render; visible success alone cannot close the gate.
- **Artifacts/non-impact:** canonical Driver SHA-256 values remain cascade
  `47b98e48ebf3891c151588c87691fee63760bdf8b66196dc4e7ffa3d0ae1f3fe`, search
  `a11a072d331afc72fe04aeedfe200bfab28a3122f59dfd556ee78901c0374f0e`, meta
  `00120c52a156fffe49146d952cfc3b871805ce8911869374e51fa2ac5b8d14de`, codebook
  `a79cc754a0d984e8593fdbf84ccde518a6a6416a7bfbbc86d87e9de49a4138c3`, and
  manifest `92b46277d4aa9cee08941855a3693296298c14c74c774d7b5452f93a63441e79`.
  Driver runtime/build/browser gates are N/A because no Driver runtime input,
  output, workflow, or public surface changed.
- **Validation/cleanup:** documentation scope, UTF-8/LF/no-BOM/control-character,
  Markdown fence/table shape, stale-current-state, `git diff --check`, historical
  Small Mammal receipt, and five-file Driver hash guards passed. No Driver build,
  generation, manifest rewrite, lock, stage, backup, pending artifact, credential,
  or temporary project data was created.
- **Residual risk/next action:** app-local runtime, documentation, and receipt
  publication are complete; browser coverage remains finite. Merge this Driver
  documentation-only tranche without altering the three authoritative identities
  above. The owner has paused program execution before Ground Beetle Pass 5; do not
  begin another companion app until the owner deliberately resumes it.

### 2026-07-20 09:15 MST - Small Mammal Cover V5 correction and shared-frame handoff / root

- **Changed/classification:** corrected the central handoff, suite register, revamp
  plan, and playbook so PR #85 / `eb9e1a3` and Connect #122 / `bdf56b0` remain
  documentary Cover V4 history rather than false artistic proof. Vendored the real
  Cover V5 release and made Suite Living Poster V1 the canonical shared frame.
  Classification is `suite-platform`; ecological Driver implication is explicitly
  **NONE / CONTEXT ONLY / NO DRIVER BYTE CHANGE**. No Driver runtime surface changed.
- **Sibling identity/evidence:** Small Mammal head `3e66ddca` passed exact-head R
  4.5.2 run `29755133857`. PR #86 merged as `c4c46fce3725126231504d8f9610f52e8f929ef8`;
  main CI `29755368217`, semantic smoke `29755368297`, and Pages `29755366998`
  passed. Its canonical manifest is 91 packages / 120 files, SHA-256
  `3fdf334febde34f93f75430bd5ef7daa61cc36f1d6ef7f540578051bee24d3fc`.
  Connect #125 published exact `c4c46fce`, supplied all packages, and resolved
  `wk 0.9.5` through the complete HTTPS CRAN tarball URL. App-local closeout PR #87
  passed run `29758319410` and merged as `047204e7fcca253ab24ee416654dc59e4ccca266`.
  Its docs-only main CI `29758617689`, semantic health `29758618145`, and Pages
  deployment `29758615636` also passed.
- **Product/public evidence:** Pages and Connect now use “Who moves after dark?”,
  “Meet the tiny lives reshaping the landscape.”, “Meet the mammals”, and the same
  owner-selected editorial screenprint with a dominant metal box trap and
  recognizable mouse. Both expose exactly one Driver route and a visible
  illustration/data boundary. Desktop/390/320 and responsive-seam checks found
  byte-matched art and zero root overflow. The CTA focused the 46-site picker; JORN
  loaded all ten tabs; species-composition and environmental-driver bar clicks worked.
- **Reusable frame contract:** every companion Pages and in-app first-run surface
  shares DDL identity, exactly one Driver route, an app/unofficial eyebrow, a
  3–7-word hook, a 6–12-word promise, one contextual CTA, one dominant responsive
  editorial artwork, a visible art/data boundary, and a compact
  scope/honesty/Source/Feedback footer. Metric bands, methods, receipts, second
  marketing bridges, and the full suite directory stay off the companion face.
  Driver carries the full registry; each app owns its art, palette, crop, words,
  CTA noun, and scientific limitation.
- **Science/Driver non-impact:** Cover V5 changed cover UI, CSS, art, and manifest
  inventory only. The physical-event resolver, opportunity/detection contracts,
  46/604/604 indexes, 145-species inventory, bundles, estimators, exports, source
  pins, Driver adapters, and all five canonical Driver artifacts are unchanged.
  Small Mammal remains `CONTEXT`; no inferential vote is added.
- **Test process/result:** from clean `origin/master` with no rebuild lock, read the
  complete handoff, suite loop, revamp plan, and playbook; audited the app-local V5
  release; and changed only four Markdown authorities. `git diff --check`, strict
  UTF-8/LF/no-BOM/control/fence checks, the 13-row register-shape gate, stale-current-
  receipt scan, exact five-file Driver rehash, and no-lock check all passed. Driver
  R/build/browser gates are N/A because no runtime input or output changed.
- **Evidence invalidated:** only current claims that PR #85 / Connect #122 were the
  artistic proof and that companions should avoid one shared frame. Their documentary
  receipts remain factual history. No Driver release/science evidence is invalidated.
- **Artifacts/failure/cleanup:** no generation, promotion, lock, stage, backup,
  pending artifact, credential, or temporary project data was created. Two benign
  Small Mammal Plotly initialization warnings remain documented; both click paths
  were verified live.
- **Residual risk/next action:** browser coverage is finite and this docs-only branch
  still requires static validation, review, green CI, and merge. Then keep the owner
  pause before Ground Beetle Pass 5; resume from this entry without repeating V5.

### 2026-07-19 23:11 MST - site-explorer provenance receipt and scientific corrections / root

- **Changed/classification:** work is confined to `prototypes/site-explorer/**`. Added
  `assemble_index.py`; modified `export_data.py`, `assemble_plot.py`, `index.html`,
  `walk.html`, `plot.src.html`, `plot.html`, `site-data.json`, `plot-srer048.json`,
  `div-srer.json`, `PROGRESS.md`, `README.md`, `build_plot.md`. Classification is
  `app-local` plus `suite-platform` (the provenance-receipt pattern is reusable).
  Ecological Driver implication is explicitly **NONE**. No Driver app code, estimator,
  scientific pin, source lock, workflow, generated artifact, or manifest changed.
  `prototypes/` is outside `manifest.json`'s allowlist and outside the rebuild's
  captured code surface, so no rebuild was required or run.
- **Artifacts/non-impact:** no generation or promotion ran. All five canonical files
  were rehashed at the end of this session and are UNCHANGED: cascade
  `47b98e48ebf3891c151588c87691fee63760bdf8b66196dc4e7ffa3d0ae1f3fe`, search
  `a11a072d331afc72fe04aeedfe200bfab28a3122f59dfd556ee78901c0374f0e`, meta
  `00120c52a156fffe49146d952cfc3b871805ce8911869374e51fa2ac5b8d14de`, codebook
  `a79cc754a0d984e8593fdbf84ccde518a6a6416a7bfbbc86d87e9de49a4138c3`, manifest
  `92b46277d4aa9cee08941855a3693296298c14c74c774d7b5452f93a63441e79`.
- **Learned (promoted to the prototype's honesty rails):** a derived figure needs its
  *denominator* recorded, not only its formula. The prototype reported plot canopy
  cover over the full 1600 m2 base plot while reporting density over the 790 m2
  actually surveyed - two denominators for one plot in one panel. Vegetation Structure
  mapped only the eastern half of SRER_048, so the whole-plot divisor silently counts
  810 m2 of never-surveyed ground as measured zero cover. Second reusable lesson: a
  build script that omits explicit `encoding=` and `newline=` is not portable. On this
  Windows host Python defaults to cp1252 and translates LF to CRLF, so `export_data.py`
  emitted 4380 CRLF into a file `.gitattributes` pins to `eol=lf`, and `assemble_plot.py`
  would have decoded UTF-8 page text as cp1252. This is the same cross-platform byte-drift
  class the release gate exists to catch, reaching a prototype that CI does not cover.
- **Scientific corrections (recomputed independently from `plot-srer048.json` before any
  edit):** all-live plants 23 -> **19** (5 + 80 + 23 = 108 exceeded the 104 records that
  carry stem data); stem median 10 -> **11**; the retired "28 dead" removed from two
  further places; whole-plant mortality "5 of 179" -> **"5 of 104 assessed"** (75 cacti
  carry no `vst_apparentindividual` record and are live by construction); canopy cover
  26.6% over 1600 m2 -> **53.9% over the 790 m2 surveyed strip**, with the previously
  unstated formula now written out (summed **live-only** elliptical crowns
  `pi*(cr/2)*(cr90/2)`, summed not unioned, so `100 - cover` is not open interspace).
  An honesty-rail break was also closed: NIWO (tundra bucket, `veg_ba_ha` 31.1) rendered
  treeless while its caption claimed the scene was "built from measured standing wood";
  the tundra branch never reads `ba`. The claim is now made only when the bucket used the
  measurement, and the unused figure is disclosed rather than asserted.
- **Provenance added:** `export_data.py` now reads the bundle's existing `source_products`
  table and stamps `site-data.json.meta.provenance` with the bundle SHA-256, schema
  version, build time, tier rule, prior-family status and the exact commit for all seven
  source products; the explorer footer renders it behind a disclosure. `plot-srer048.json`
  and `div-srer.json` gained `provenance` objects, surfaced on The Plot. Fields that
  cannot be recovered are recorded as `UNKNOWN` **with the reason** (the Plot was built
  from a live API query, so no release tag or DOI was captured, and `build_plot.py` is
  uncommitted, so those records are not reproducible from this repository alone). The
  Plot is now labelled a **two-bout composite** (2016 n=88, 2021 n=91), not a census.
- **Test process/environment:** cwd `D:\Git\NEON-Driver-Cascade`; Windows PowerShell/Git
  Bash; Python 3.10 with `rdata` 0.11.2 installed for the read-only bundle reader
  (`pip install rdata`, as README documents); Node 24 for `node --check`; the in-app
  browser for render checks. Gates run and results: independent recomputation of every
  corrected statistic directly from `plot-srer048.json` (expected: confirm or refute the
  claimed values; actual: all six confirmed before editing); `node --check` on the
  authored script block of `index.html` and `walk.html` (PASS); all 14 committed JSON
  files parsed (PASS); CRLF/UTF-8 sweep over every text file in the directory (PASS after
  the `export_data.py` fix); `export_data.py` run twice with identical SHA-256
  (`ada2943c...`) and `assemble_plot.py` run twice with identical SHA-256
  (`241608ef...`), establishing determinism for both; `assemble_index.py` re-run reported
  "already current", establishing idempotency; `site-data.json` diffed field-by-field
  against its pre-change copy (expected: only the two new veg keys added and no science
  value moved; actual: exactly that, plus one latent bug fixed - WOOD's `veg_type` had
  been the literal string `"<NA>"` and is now `null`, with `veg_design_status`
  `unsupported-unmatched-plots` now carried through, matching this document's locked WOOD
  pins); browser render of all three pages with zero console errors, 46 sites, and no
  horizontal overflow at 320 px.
- **Evidence invalidated:** none of the Driver's build, determinism, manifest, boot,
  browser, or release evidence. The completion matrix is untouched because no row's
  subject changed. Superseded are the prototype's own stale claims listed above.
- **Failure/cleanup:** one real defect was found by attempting to verify rather than
  assuming - none of the three prototype pages carried `<meta name="viewport">` or
  `<meta charset>`. Without the viewport tag mobile browsers lay out at ~980 px and scale
  down, so every responsive rule in all three pages was dead on a real phone; this was
  invisible until a 320 px viewport reported `clientWidth` 980. Both tags were added and
  the 320 px re-check passed. No lock, stage, backup, pending file, credential, or
  scratch residue remains; the `.neon_token` present in the sibling checkout was never
  read, used, or recorded.
- **Residual risk:** the Plot's NEON release vintage is unrecoverable and is now labelled
  `UNKNOWN` rather than silently absent - it cannot be resolved without rebuilding from a
  pinned release. The walk's `veg_ba_ha` is computed by the Driver's own adapter from the
  sibling's tables at pinned commit `5e73e0d`; whether the sibling's RELEASE-2026 family
  would move any site is **UNKNOWN and must not be asserted either way**, because
  determining it would require a Driver rebuild that the sibling's own disposition
  (`HOLD / CONTEXT ONLY / NO DRIVER BYTE CHANGE`) forbids. Browser coverage remains
  finite and the in-app preview strips query strings, so the `?site=` deep-link
  normalization was verified by code inspection and by exercising the switcher, not by a
  real deep-link load.
- **Next action:** owner review of this prototype tranche. NOTE (added at merge time):
  the register row-4 correction described here was SUPERSEDED before merge. A
  concurrent `root` session (PR #39, master merge `5370be1`) vendored the full
  Vegetation Pass-4 receipt and rewrote row 4 to `PASS 4 COMPLETE / PRODUCTION
  VERIFIED` with app-local evidence I did not have. On merge I kept their row and
  their backlog entry verbatim and added only my prototype backlog row; my earlier
  observation-only row 4 was correctly discarded. See the merge-resolution entry below.

### 2026-07-20 08:16 MST - site-explorer protocol review; a prior-entry caveat reversed / root

- **Changed/classification:** confined to `prototypes/site-explorer/**` (`plot-srer048.json`,
  `plot.src.html`, `plot.html`, `build_plot.md`, `PROGRESS.md`). Classification `app-local`
  plus `scientific-contract` (it corrects published claims about a NEON product).
  Ecological Driver implication explicitly **NONE**. No Driver app code, estimator,
  scientific pin, source lock, workflow, generated artifact, or manifest changed.
- **Evidence invalidated - THIS ENTRY REVERSES A CLAIM MADE IN THE PRECEDING ENTRY.** The
  2026-07-19 23:11 MST entry recorded that The Plot had been labelled "a two-bout composite,
  not a census", reasoning that pooling the 2016 and 2021 survey campaigns conflicted with
  the sibling's rule against pooling repeated events. **That reasoning was wrong and the
  label has been withdrawn.** The remaining corrections in that entry (cover denominator,
  19 all-live, median 11, 5-of-104, NIWO, viewport/charset, encoding) all stand.
- **Learned - the causal error:** `vst_mappingandtagging` is a ONE-ROW-PER-INDIVIDUAL tagging
  table. Its date is when a plant's tag went on, not when the plot was surveyed. Individuals
  are tagged once and re-measured in later bouts. Therefore grouping the 179 plants by that
  date CANNOT produce a plant appearing twice: the "two disjoint cohorts with zero shared
  individualIDs" that was read as a finding is arithmetically forced by the table's
  structure. The generalisable rule: before drawing an inference from a grouping, establish
  whether the grouping key can even vary within the entity being grouped. A zero-overlap
  result on a one-row-per-entity key is a diagnostic that the wrong table was joined, not a
  result. Verified by two independent specialist reviews against primary sources
  (NEON.DOC.000987 VST protocol, the DP1.10098.001 user guide, and the Cactus SOP
  NEON.DOC.001715), which converged.
- **Scientific corrections made (each re-verified locally against the committed file before
  editing):** (1) the two date groups are FIRST-TAG COHORTS, not re-surveys - the UI control
  "Survey: 2016+2021" is now "First tagged", and narrowing it raises a note stating that no
  plant can appear in both years and that absence from a year is not absence from the plot;
  (2) "75 plants (the cacti) have no VST record" was wrong - it is **70 cacti plus 5 woody**
  (3 mesquite, 2 creosote); (3) the "9 species" headline is a MAPPING count - among measured
  plants the species count is **2 -> 4**, because NEON's standard woody protocol does not map
  cacti at all, Santa Rita (Domain 14) carries a site-specific exception to map large-stature
  cacti that postdates the 2016 bout, and cacti are measured under a separate Cactus SOP into
  a different table; (4) the condition rendered is approximately a **2021 snapshot**, not the
  tag year - 2016-tagged velvet mesquite carry basal diameter, but SRER measured mesquite at
  basal diameter only from 2020 onward (as a tree at DBH before), which indicates the builder
  joined each plant's latest measurement; (5) the 790 m2 cover divisor is the bounding box of
  the mapped plants, not NEON's recorded sampled area, so it is a lower bound and the
  percentage an UPPER bound - now labelled approximate. The page additionally records that
  saplings are never mapped, so this is a map of tagged individuals rather than of every
  plant present.
- **Claims now explicitly forbidden on this surface** (recorded in `plot-srer048.json`
  `provenance.cannot_show` and in the prototype's honesty rails): recruitment or ingrowth;
  mortality between visits; turnover; rising species richness; and any statement that a
  2016-tagged plant is gone. NEON records death as `standing dead` / `lost, presumed dead`,
  never as an absent row.
- **Test process/environment:** cwd `D:\Git\NEON-Driver-Cascade`; Python 3.10; Node 24; the
  in-app browser. Every specialist claim was independently re-derived from the committed
  `plot-srer048.json` before any edit was made (expected: confirm or refute; actual: all four
  load-bearing claims confirmed - the seven-date decomposition, the 70+5 split, the 2->4
  measured-species count, and basal diameter present on 2016-tagged mesquite). Then
  `node --check` on the rebuilt plot app block (PASS); `assemble_plot.py` rebuild (PASS,
  956,933 bytes); browser check that the control cycles all/2016/2021, that the explanatory
  note shows only when narrowed, that the corrected 70+5 text renders, and that the approximate
  cover caveat and revised provenance render (all PASS, zero console errors).
- **Artifacts/non-impact:** no generation or promotion ran. The five canonical files are
  unchanged: cascade `47b98e48ebf3891c151588c87691fee63760bdf8b66196dc4e7ffa3d0ae1f3fe`,
  search `a11a072d331afc72fe04aeedfe200bfab28a3122f59dfd556ee78901c0374f0e`, meta
  `00120c52a156fffe49146d952cfc3b871805ce8911869374e51fa2ac5b8d14de`, codebook
  `a79cc754a0d984e8593fdbf84ccde518a6a6416a7bfbbc86d87e9de49a4138c3`, manifest
  `92b46277d4aa9cee08941855a3693296298c14c74c774d7b5452f93a63441e79`.
- **Failure/cleanup:** the failure was analytical, not operational - a wrong inference reached
  a commit and is corrected here rather than being silently overwritten. No lock, stage,
  backup, pending file, or credential residue; no sibling repository or working tree was
  modified.
- **Residual risk:** growth, survival, true recruitment, and the NEON-recorded sampled area
  remain **UNKNOWN** and are labelled as such on the page. Settling them requires
  `vst_perplotperyear` (recorded sampled area, which growth forms were surveyed per bout) and
  `vst_apparentindividual` keyed on `eventID` (each plant's full measurement career); neither
  is committed here, and the builder that could fetch them is scratchpad-only. The inference
  that the SRER cactus-mapping exception postdates the 2016 bout is well supported by
  convergent evidence (no cactus carries a 2016 tag; NEON's API shows no spring sampling month
  at SRER before 2019) but was not confirmed against the specific superseded protocol revision,
  and is worded as an inference on the page.
- **Next action:** owner review. If this surface is ever rebuilt from raw NEON data, pull
  `vst_perplotperyear` and eventID-keyed `vst_apparentindividual` first and replace the
  inferred cover denominator with the recorded sampled area.

### 2026-07-20 - concurrent-session merge resolution (site-explorer x Vegetation Pass 4) / root

- **Changed/classification:** documentation-only merge resolution. Merged `origin/master`
  `5370be1` (PR #39, "Document Small Mammal and Vegetation Pass 4 handoff", by a
  concurrent `root` session) into branch `claude/site-explorer-provenance`. Classification
  `suite-platform`; ecological Driver implication explicitly **NONE**. No Driver app code,
  estimator, source lock, workflow, generated artifact, or manifest changed by the merge.
- **Conflicts and how they were resolved (AGENTS.md rule 7 - merge, never overwrite):**
  two files conflicted, both because the sessions wrote to the same records concurrently.
  * `docs/NEON-SUITE-LEARNING-LOOP.md` row 4 (Vegetation Structure). **Theirs kept in
    full, mine discarded.** My row said `PASS APPARENTLY COMPLETE IN THE SIBLING - NOT
    YET VENDORED HERE`, written from a read-only observation of the sibling's GitHub
    `main`. Theirs says `PASS 4 COMPLETE / PRODUCTION VERIFIED` and carries the app-local
    receipt (candidate head `a8ccb56`, run `29715249829`, promotion `800bd5e` with an
    exact-parent/54-payload ledger proof, core merge `987c102`). Their evidence class is
    strictly stronger than mine; my row was an outside observation and was correctly
    superseded.
  * `docs/NEON-SUITE-LEARNING-LOOP.md` Driver-implication backlog. **Theirs kept
    verbatim**, including their channel-qualified Vegetation row and their closing
    paragraph recording that Pass 4 is complete and that program execution is
    intentionally paused by the owner before Pass 5. I re-inserted only my one unique
    row (the Site Explorer prototype provenance-receipt pattern, decision `NONE`), which
    has no counterpart in their tranche.
  * `docs/BUILD-TEST-HANDOFF.md` ledger. **All four of their entries kept unmodified**,
    including their revision of the 2026-07-19 18:16 MST Small Mammal entry, which
    supersedes the version I had merged from. My two site-explorer entries were appended
    after theirs rather than interleaved: two of their entries carry a date but no clock
    time, so strict chronological interleaving would have required guessing their
    position. Heading timestamps preserve the true order.
- **Evidence invalidated:** the "Next action" of my 2026-07-19 23:11 MST entry, which
  stated that register row 4 was corrected in that tranche. It was not; theirs
  superseded it. That line is annotated in place rather than deleted.
- **Test process/result:** `git merge origin/master`; both conflicts resolved by script
  so the "keep theirs" halves were byte-preserved rather than retyped; then verified no
  conflict markers remain in `docs/*.md` (PASS), that row 4 is theirs (PASS), that both
  the Vegetation and Site Explorer backlog rows are present exactly once each (PASS),
  that their Pass-4 closing paragraph survived (PASS), that both backlog rows carry the
  table's 7 pipes (PASS), and `git diff --check` (PASS).
- **Artifacts/non-impact:** no generation ran; the five canonical files are untouched by
  the merge and remain cascade `47b98e48...`, search `a11a072d...`, meta `00120c52...`,
  codebook `a79cc754...`, manifest `92b46277...`.
- **Residual risk:** ledger entries from the two sessions are append-ordered rather than
  strictly clock-ordered. If more sessions run concurrently, designate one coordinating
  editor as rule 7 requires, rather than relying on merge resolution after the fact.
- **Next action:** owner review of PR #40.

### 2026-07-20 - site-explorer index pass 1 and second concurrent merge / root

- **Changed/classification:** `prototypes/site-explorer/{index.html,walk.html,plot.html,PROGRESS.md}`
  plus a second merge of `origin/master`. Classification `app-local` and
  `scientific-contract` (it corrects how uncertainty is displayed to the public).
  Ecological Driver implication explicitly **NONE**. No Driver app code, estimator,
  source lock, workflow, generated artifact, or manifest changed. The five canonical
  files are unchanged: cascade `47b98e48...`, search `a11a072d...`, meta
  `00120c52...`, codebook `a79cc754...`, manifest `92b46277...`.
- **Two display defects corrected on the index page.** (1) Driver cards drew a SOLID
  bar of width `|r|` and labelled the p-value "confidence". A solid bar reads as a
  firm result, and a lay reader takes "confidence 0.88" to mean 88% confident, which
  is close to the inverse. The bundle carries a plausible interval for all 162 links
  and 133 of them straddle zero, none of which was visible. Replaced with a
  zero-centred interval whisker whose verdict word is derived from the interval
  itself; `p` moved into the drawer relabelled "how easily chance alone could produce
  a pattern this strong - higher means more easily". (2) The year wheel gave the three
  featured sites "Rhythm sketch for this site." in place of "(schematic, not measured
  monthly data)", and the page boots on SRER, so the default view was the one missing
  its caveat while implying site-specific measurement. The bundle is annual and no
  month on that wheel was measured at any site, so the wheel and its hand-authored
  inputs were removed rather than re-captioned.
- **Learned:** a caveat that is correct in the general branch and dropped in the
  special-cased branch is worse than no caveat, because the special case is usually
  the default view. Also: hand-authored per-biome templates presented beside real
  per-site data are indistinguishable to a reader; 43 of 46 sites were showing the
  same generated sentence twice on one screen without any indication it was generic.
  The replacement rule that generalises: derive the sentence from the site's own
  numbers, and let "nothing here is clean enough to call" be a legitimate result.
- **Test process/result:** JS syntax checked on index.html and walk.html
  (`node --check` on the extracted app block); plot.html rebuilt; grep confirmed zero
  dangling references to `WALK_URL`, `WALKABLE`, `drawWheel`, `player`, `polar` or
  `WHEEL`. The interval whisker was verified headlessly by lifting `pos()`/`whisker()`
  out of the page and running them over all 162 drivers in `site-data.json`: 0
  geometry failures, 133/162 straddling zero, and 0 mismatches between the derived
  verdict word and the interval. `siteAnswer()` was exercised over all 46 sites (22
  with a readable link, 23 reporting nothing clean, 1 with insufficient data) with no
  empty or malformed output. Link resolution was tested for both the repo case and the
  artifact-host case. Expected and actual matched throughout.
- **Also fixed:** the prototype's own navigation did not work when opened from the
  repository. `index.html` had no reference to `plot.html` at all and pinned the walk
  link to a private artifact URL; both now resolve relatively and fall back to the
  artifact URLs only when served from that host. `walk.html`'s back-link had the same
  defect and the same fix. The dead `WALKABLE` list was replaced with the real
  seven-site LiDAR set, verified against the committed `lidar-*.json` grids.
- **Merge resolution (second concurrent collision, AGENTS.md rule 7):** merged
  `origin/master` `646764a` (PR #41, "Record the Small Mammal V5 suite contract"). One
  conflict, in this file's ledger; `NEON-SUITE-LEARNING-LOOP.md` auto-merged and my
  prototype backlog row survived intact. Resolved as before: their entry kept verbatim
  and my entries appended after, never interleaved or overwritten.
- **Residual risk:** this is the third concurrent-session collision on these two
  documents in one day. Rule 7 asks for a designated coordinating editor when sessions
  overlap; resolving after the fact has worked so far only because the tranches touched
  different records. The remaining index work (field card, masthead, solid-versus-null
  pair, the weather/plants/animals chain from the 20 unused `signals`) is recorded in
  `prototypes/site-explorer/PROGRESS.md` rung 22.
- **Next action:** owner review of PR #40.

### 2026-07-26 07:06 MST - Pass-5 closeout and Pass-6 register handoff / Codex

- **Changed/classification:** reconciled the central suite register, revamp plan,
  and playbook with the published Plant Phenology and Plant Diversity Living Poster
  refreshes and the complete Ground Beetle Pass-5 release. Classification is
  `suite-platform`, `scientific-contract`, and `Driver-impacting`; the ecological
  Driver implication is **HOLD DRIVER INGESTION / NO DRIVER BYTE CHANGE**. The
  static-poster default is now durable suite guidance. No Driver app code, source
  lock, estimator, workflow, generated artifact, manifest, or public surface changed.
- **Exact sibling evidence:** Phenology PR #5 head `c1bf55d` passed
  `29963446292` and merged as `50106f20`; main validation `29964265558`, Pages
  `29964264658`, and production health `29964265433` passed. Plant Diversity PR
  #11 head `3b9137e` passed `29963358476` and merged as `dfb44231`; main
  validation `29963570916`, Pages `29963570413`, and production health
  `29963570919` passed. Both live Pages and Connect poster surfaces passed the
  previously completed desktop/390/320 review.
- **Ground Beetle result:** opportunity-complete PR #14 head `c3dec8d` merged as
  `4e628f88`; final static-poster PR #15 head `a7950294` merged as release authority
  `89caa435`. Exact-head CI `30023971987` passed 46 bundles / 100,163 rows /
  33,012 opportunity anchors / 67,151 catch rows, the effort/zero-catch/taxonomy/
  detection/QC contracts, and the 91-package/112-file manifest. Pages
  `30023970965` and content-aware production health `30023973253` passed on the
  same merge. Manifest SHA-256 is
  `b3da3599f7601fabd697d592897f2238af02315c286ef829d1ab0715815a9266`.
- **Learned:** a release register must distinguish historical baseline failure from
  current production authority. Opportunity-complete app metrics can become
  scientifically trusted without automatically becoming Driver votes; ingestion
  still requires a pinned independent adapter, measured eligible joins/support,
  a registered mechanism, and old/new parity at suite synthesis. The main poster
  artwork is static by default from Pass 5 onward.
- **Test process/result:** started from clean synchronized `origin/master`
  `7405bb039f4305ec1c8b51736e729a0f55fb978a`; read the complete repository
  instructions, handoff, learning loop, revamp plan, and playbook; refreshed the
  Driver remote; independently queried the merged sibling PR and workflow receipts;
  inspected the Ground Beetle exact validator and production-smoke logs; and
  reproduced its manifest SHA-256/package/file counts from `origin/main`. Expected
  result was to replace only stale current-state documentation with exact released
  evidence; actual matched. Driver R/build/browser gates are N/A because its runtime
  surface and artifact family did not change.
- **Evidence invalidated:** the central current-state claims that the two plant
  covers were unpublished and that Ground Beetle was release-unsafe,
  catch-conditioned, and still in foundation work. Their dated baseline records
  remain factual history. No Driver release, determinism, science, manifest, boot,
  browser, or publication evidence is invalidated.
- **Artifacts/failure/cleanup:** no generation or promotion ran. Canonical Driver
  SHA-256 values remain cascade `47b98e48ebf3891c151588c87691fee63760bdf8b66196dc4e7ffa3d0ae1f3fe`,
  search `a11a072d331afc72fe04aeedfe200bfab28a3122f59dfd556ee78901c0374f0e`,
  meta `00120c52a156fffe49146d952cfc3b871805ce8911869374e51fa2ac5b8d14de`,
  codebook `a79cc754a0d984e8593fdbf84ccde518a6a6416a7bfbbc86d87e9de49a4138c3`,
  and manifest `92b46277d4aa9cee08941855a3693296298c14c74c774d7b5452f93a63441e79`.
  No rebuild lock, stage, backup, pending artifact, or temporary project data was
  created.
- **Residual risk/next action:** browser coverage is finite and the documentation
  release still requires review, green CI, merge, and master verification. After
  that closeout, begin Mosquito Pulse Pass 6 with the full app-local evidence loop;
  do not alter Driver bytes during the companion pass.

### 2026-07-26 10:54 MST - Mosquito Pass-6 production closeout and Pass-7 handoff / Codex

- **Changed/classification:** reconciled the central suite register, revamp plan,
  playbook, and this handoff with the completed Mosquito Pulse Pass 6. Classification
  is `suite-platform`, `scientific-contract`, and `Driver-impacting`. The ecological
  decision is **CONTEXT / HOLD DRIVER INGESTION / NO DRIVER BYTE CHANGE**. The
  outcome-state reconciliation and real-bundle server lifecycle test are adopted as
  suite engineering/science-contract patterns, not as a Mosquito inferential vote.
  This Driver tranche changes documentation only; no Driver code, source lock,
  estimator, workflow, generated artifact, manifest, or public surface changed.
- **Source/release evidence:** official `DP1.10043.001` `RELEASE-2026` producer and
  validator completed in run `30207972162`. The promoted family contains 47 site
  bundles and 223,048 combined effort/catch rows: 55,114 valid opportunities,
  25,076 supported zeros, 103,887 catch rows, and 82,875 held rows. Data artifact
  SHA-256 is
  `2679408c4af5387811f2b3ac12642ea22b962fd996c855eb9216e0545838f3ed`;
  source-receipt SHA-256 is
  `00bba55dcfa4fdba2f9f9400e53cbff319d3a9281eacd6fb32e7b533aaa4f826`.
  The final exact R 4.5.2 / 91-package / 112-runtime-file manifest SHA-256 is
  `acef14509ce44347d53a99b252cd92814797df1698b5a4365c9e0ac0724cc4ce`.
- **Scientific contract:** effort is keyed by source `uid` or a complete physical
  event composite; `trapHours / 24` is continuous. Supported zero requires a valid
  opportunity and `targetTaxaPresent = N`; positive, zero, unusable, unknown, and
  ineligible states stay distinct. Invalid or conflicting expansion is held.
  Total-versus-species and all-zero states fail closed. The exposed metric is
  whole-trap-scaled target catch per 24 trap-hours: a within-site activity index,
  never population, biting rate, infection prevalence, pathogen presence, disease
  risk, or a causal effect. PUUM is included; its climate overlay remains held.
- **Runtime/public identity:** PR #3 exact head `c1c0783` passed CI `30211462476`
  and merged as `1522048`; main CI `30212048494`, Pages `30212048059`, and
  production smoke `30212048468` passed. PR #4 exact head `c909ef2` passed CI
  `30212805885` and merged as `68aef41`; main CI `30212882395`, Pages
  `30212882153`, and smoke `30212882466` passed. Accessibility PR #5 exact head
  `24e0eb7` passed CI `30213142660` and merged as authoritative runtime
  `935420e1e1aa79dcc3cf54d03ef150f6f0332b8d`; main CI `30213225754`, Pages
  `30213225369`, and smoke `30213225753` passed. App-local documentation PR #6
  head `2179e80` passed `30213386500` and merged as receipt authority
  `91b4c713ebbdc717128de584273b995ec49dd622` without changing runtime.
- **Product/browser evidence:** Pages and Connect use one static violet/cyan
  nocturnal-wetland screenprint with a plausible CO2 trap and mosquito. Static
  Pages passed desktop/768/390/320 without root overflow, cover animation, remote
  font/CDN, missing alt text, or duplicate Driver/CTA routes. The first production
  Connect audit found `heroStats` and `siteInsights` evaluating before a site bundle
  existed despite a healthy shell and semantic marker. Runtime PR #4 made them
  suspend before load and added a permanent fresh-session `shiny::testServer`
  regression that loads real bundled SRER. Fresh production sessions then had zero
  Shiny errors before and after SRER. Final 390 QA measured all 19 audited poster,
  navigation, expansion, and popover controls at least 44×44 px.
- **Refresh failure and resolution:** the restricted producer and validator passed,
  and the review branch published safely, but the initial workflow's final PR-open
  operation was denied by the default GitHub Actions token. That failure did not
  invalidate produced bytes or validator evidence. The publisher now reports the
  review branch as a notice and exits successfully when token policy forbids PR
  creation; it does not gain broader authority or bypass stale-base, exact-diff,
  manifest, or validation gates. Integrated no-download refresh run `30211449455`
  passed all jobs.
- **Driver decision:** do not ingest Mosquito now. At suite synthesis, an independent
  Driver adapter must pin runtime `935420e` and receipt `91b4c71`, preserve outcome
  and effort states, measure the eligible site-season/year join and support,
  pre-register a seasonal/thermal mechanism, keep PUUM climate overlay held, and
  prove old/new parity before any ecological adoption decision.
- **Validation/non-impact:** started from clean synchronized `origin/master`
  `7070f18fae2e3582f9f0dd7a0af8786f79db0803` with no rebuild lock; read the
  complete repository instructions, handoff, suite loop, revamp plan, and playbook;
  and changed only the four Markdown authorities. Documentation UTF-8/LF/no-BOM,
  control-character, fence/table-shape, stale-current-state, and `git diff --check`
  gates passed. Driver R/build/browser gates are N/A because no Driver runtime input
  or output changed. Canonical Driver SHA-256 values remain cascade
  `47b98e48ebf3891c151588c87691fee63760bdf8b66196dc4e7ffa3d0ae1f3fe`, search
  `a11a072d331afc72fe04aeedfe200bfab28a3122f59dfd556ee78901c0374f0e`, meta
  `00120c52a156fffe49146d952cfc3b871805ce8911869374e51fa2ac5b8d14de`, codebook
  `a79cc754a0d984e8593fdbf84ccde518a6a6416a7bfbbc86d87e9de49a4138c3`, and
  manifest `92b46277d4aa9cee08941855a3693296298c14c74c774d7b5452f93a63441e79`.
  No generation, promotion, lock, stage, backup, pending artifact, credential, or
  temporary Driver project data was created.
- **Evidence invalidated:** only the central current-state claims that Mosquito had
  seven manifest mismatches, no executable tests, a missing social image, and
  startup-only evidence. That 2026-07-18 baseline remains factual history. No
  Driver release, determinism, science, manifest, boot, browser, or publication
  evidence is invalidated.
- **Residual risk/next action:** browser coverage is finite; Mosquito's PUUM climate
  overlay and Driver ingestion remain deliberately held. Merge this docs-only
  Driver tranche after green CI, verify master/Pages, then begin Breeding Birds
  Pass 7. Do not rebuild Driver v2 until all nine app packages and the suite
  synthesis gate are complete.

### 2026-07-26 13:38 MST - Mosquito compact-cover correction and Pass-7 continuity / Codex

- **Changed/classification:** reconciled the suite register, revamp plan, reusable
  playbook, and this handoff after user review found that Mosquito's Pages face was
  more verbose than the approved Small Mammal/Vegetation Living Poster flow.
  Classification is `suite-platform`; the explicit ecological decision is
  **NONE / NO DRIVER BYTE CHANGE**. This Driver tranche changes documentation only.
- **Correction:** Mosquito Pages removed the second method lead, three numbered
  science cards, and the two-part CAN/CANNOT panel. The public face now moves from
  one static poster directly to a compact footer with one collapsed honesty
  disclosure. The load-bearing supported-zero versus unavailable boundary and the
  activity/population/pathogen/causal limits remain present there. At ≤700 px the
  artwork leads, while the CTA remains in the first viewport.
- **Exact sibling authority:** compact-cover PR #7 head
  `db732ebaa1173f92e5a36511401060b4224cdde7` passed exact-head run
  `30218822559` and merged as Pages authority
  `ec0f2ba4df71040d1760c23338da39233b92db96`. Merged-master validation
  `30218905672`, Pages `30218905198`, and semantic smoke `30218905626` passed.
  App-local receipt PR #8 head `8998dd4cd6246f3cb1e17f9ebb5a4aa7e1c34be6`
  passed `30219204557` and merged as
  `6450f0197ac3ee535c0059b80a5e041b5dfe0b9a`; receipt-main validation
  `30219314063`, Pages `30219313524`, and smoke `30219314027` passed.
- **Identity boundary:** authoritative Connect/science runtime remains
  `935420e1e1aa79dcc3cf54d03ef150f6f0332b8d`; its science/runtime receipt remains
  `91b4c713ebbdc717128de584273b995ec49dd622`. Compact Pages authority is
  `ec0f2ba`; compact-cover receipt authority is `6450f01`. No art byte, `ui.R`,
  release source, opportunity state, estimator, bundle, manifest, Connect runtime,
  Driver adapter, or ecological disposition changed.
- **Fresh production evidence:** cache-busted Pages passed visual and DOM QA at
  1440×900, 390×844, and 320×800. Each width had no horizontal overflow, one H1,
  one CTA, one Driver route, zero H2/method/card blocks, a 52 px CTA, and a 44 px
  collapsed honesty control. At 390 and 320 the full artwork loaded first and the
  footer began exactly at 844 and 800 CSS px; at desktop the footer began at 900.
  The WebP completed at its intrinsic 1200×800 dimensions with local PNG fallback,
  and browser warning/error logs were empty.
- **Reusable prevention:** cover validators must combine required-presence and
  prohibited-absence checks. Require one poster/CTA/Driver route/disclosure and
  reject metric, methods, truth, boundary, second-bridge, and suite-directory
  layers. From Birds onward, browser QA must also prove artwork-first narrow order
  and first-viewport CTA visibility where geometry permits.
- **Validation/non-impact:** started from clean synchronized `origin/master`
  `2508104deca59265478f31b1664fdf2dff45a534` with no rebuild lock; the complete
  handoff, suite loop, revamp plan, playbook, and repository instructions were read.
  Documentation UTF-8/LF/no-BOM, control-character, fence/table-shape, identity,
  exact changed-file scope, and `git diff --check` gates passed. Driver R/build and
  browser gates are N/A because no Driver runtime input or public surface changed.
  Canonical Driver SHA-256 values remain cascade
  `47b98e48ebf3891c151588c87691fee63760bdf8b66196dc4e7ffa3d0ae1f3fe`, search
  `a11a072d331afc72fe04aeedfe200bfab28a3122f59dfd556ee78901c0374f0e`, meta
  `00120c52a156fffe49146d952cfc3b871805ce8911869374e51fa2ac5b8d14de`, codebook
  `a79cc754a0d984e8593fdbf84ccde518a6a6416a7bfbbc86d87e9de49a4138c3`, and
  manifest `92b46277d4aa9cee08941855a3693296298c14c74c774d7b5452f93a63441e79`.
  No rebuild, generation, promotion, lock, stage, backup, or temporary Driver data
  was created.
- **Evidence invalidated:** only the earlier claim that Mosquito Pages already met
  the concise Living Poster first-impression contract. Its dated visual acceptance
  remains historical evidence for the static artwork and responsive mechanics.
  All science, release, manifest, bundle, Connect, and Driver evidence remains
  valid.
- **Residual risk/next action:** browser coverage is finite and this docs-only
  Driver reconciliation still requires review, green CI, merge, and master/Pages
  verification. Then begin Breeding Birds Pass 7; do not rebuild Driver v2 before
  all nine app packages and the suite-synthesis gate are complete.

### 2026-08-03 10:20 EDT - Breeding Birds Pass 7 production closeout / Codex

- **Changed/classification:** reconciled the app-local production package into this
  handoff, the suite evidence register, revamp plan, and reusable playbook.
  Classification is `suite-platform`, `scientific-contract`, and
  `Driver-impacting` documentation. The ecological disposition is **`CONTEXT /
  HOLD DRIVER INGESTION / NO DRIVER BYTE CHANGE`**; no Driver adapter, build,
  runtime, source lock, estimator, data, manifest, or public surface changed.
- **Official release evidence:** Breeding Birds Run 14 `30454799557` ran on exact
  reviewed head `2da56ee499c10064b47b468bd23330fba6b35892`. Producer job
  `90585528840`, independent validator `90662811450`, and restricted publisher
  `90672878106` succeeded. Candidate `e3ec1cd35cc75891ac6eebd87da307d8266f8ca5`
  binds release ID
  `sha256:28cf09453f25d5d8fc509d414c7549fbefec45f6f89dc611946360944976a3ac`,
  manifest SHA-256
  `14f7425c3134ee217af4ab4331a5805c72dbc23e56724207c190877df5a767d2`,
  121 runtime files, 91 pinned packages, and the complete 47-site opportunity and
  context family.
- **Merge and production identity:** recovery PR #3 exact head
  `ffd0f05d13a716118d1efc63a0abbbfaca7f054a` passed exact-head CI
  `30817207865` / job `91697774641` and merged as
  `97c3e4c25b69068c7d8b3d56bc3da3bc019e5097`. Candidate, recovery head, and
  merge share exact tree `61cd60092c87e2e127e0baeef9ae3a1f0447b8f3`.
  Master CI `30818593951` / `91702470321`, Pages `30818592101`, and production
  smoke `30818593688` / `91702467072` passed. Smoke proved Pages marker
  `breeding-birds-poster-v1` and Connect marker
  `breeding-birds-release-2026-v1` served the same release ID without startup-
  failure text.
- **App-local documentation authority:** closeout PR #4 exact head
  `812df303f74a85880d9bafe2f49db55b07923c26` passed CI `30820481561` / job
  `91708865944` and merged as
  `07c852c2ed56357b39fb0315ecca1f12ebff962b`. The resulting master CI
  `30821230065` / `91711360010`, Pages deployment `30821227931` (build
  `91711362808`, deploy `91711428197`, report `91711428122`), and production
  smoke `30821231664` / `91711364275` all succeeded. This docs-only authority did
  not replace scientific/runtime authority `97c3e4c`.
- **Contract adopted as context:** the app retains 47 sites, 26,365 valid physical
  counts with 117 supported zeros, 24,509 supported point-years with 79 supported
  zeros, exact 2017–2024 comparison support, rarefaction target 90, and separate
  47/47 temperature-source versus 45/47 complete-realized-month support. `BARR`
  and `TOOL` retain `NA`; no partial average, imputation, or unrelated-row loss is
  allowed. Birds per count is a detection index, and rarefaction standardizes
  effort rather than creating abundance, occupancy, or causality.
- **Reusable prevention:** pull-request validators must evaluate the literal review
  head, not GitHub's synthetic merge revision. Set the source SHA to
  `github.event.pull_request.head.sha || github.sha`, checkout that SHA, assert
  `git rev-parse HEAD` equality, and bind any promotion/merge to the same head.
  A green merge-ref build cannot prove the bytes the reviewer actually approved.
- **Validation/non-impact:** work began from clean current Driver `master`
  `d80be866d681336e04c5ac397ed3d9332f986596`. Documentation scope and receipt
  checks pass; Driver runtime/build/browser gates are not applicable because no
  Driver byte changed. Canonical SHA-256 values remain cascade
  `47b98e48ebf3891c151588c87691fee63760bdf8b66196dc4e7ffa3d0ae1f3fe`, search
  `a11a072d331afc72fe04aeedfe200bfab28a3122f59dfd556ee78901c0374f0e`, meta
  `00120c52a156fffe49146d952cfc3b871805ce8911869374e51fa2ac5b8d14de`, codebook
  `a79cc754a0d984e8593fdbf84ccde518a6a6416a7bfbbc86d87e9de49a4138c3`, and
  manifest `92b46277d4aa9cee08941855a3693296298c14c74c774d7b5452f93a63441e79`.
- **Evidence invalidated:** central Birds `PASS PENDING`, eight-manifest-mismatch,
  one-helper-test, startup-only, and next-pass statements are superseded as current
  state. They remain dated baseline history. No Driver release, science, manifest,
  determinism, or publication evidence is invalidated.
- **Next action:** publish this docs-only Driver reconciliation through exact-head
  review and post-merge checks, then begin Water Chemistry Pass 8. Driver v2 remains
  gated on all nine packages and suite synthesis.

### 2026-08-03 15:41 EDT - verified sibling releases and Water recovery checkpoint / Codex

- **Changed/classification:** reconciled only verified sibling-release evidence into
  this handoff, the central suite register, revamp plan, and reusable playbook.
  Classification is `suite-platform`, `scientific-contract`, and
  `Driver-impacting` documentation. Ecological disposition remains **`CONTEXT /
  HOLD DRIVER INGESTION / NO DRIVER BYTE CHANGE`** for Water and every already-held
  sibling signal; no Driver adapter, build, runtime, source lock, estimator, data,
  manifest, or public surface changed.
- **Verified companion continuity:** Plant Diversity Living Poster authority
  `dfb44231` remains supported by main validation `29963570916`, Pages
  `29963570413`, and production health `29963570919`. Ground Beetle artistic
  release `89caa435` remains supported by CI `30023971987`, Pages `30023970965`,
  and semantic smoke `30023973253`. Mosquito runtime `935420e`, science/runtime
  receipt `91b4c71`, compact Pages authority `ec0f2ba`, and cover receipt
  `6450f01` retain their recorded green receipts. Breeding Birds runtime
  `97c3e4c` and docs authority `07c852c` retain their exact validation, Pages, and
  production-smoke receipts. This session changed no authority or ecological
  disposition for those four apps.
- **Phenology current authority:** current-data PR #9 exact head
  `3089dc8e527340245735efbc62c95aa2faee5b25` merged as
  `7d0f29f7886cfae1c760a9ffc9e056184ec6fc68`, retaining the approved Living
  Poster. Merged-main validation `30842200764`, Pages `30842196863`, and exact
  production health `30842199076` all completed successfully on that merge. The
  earlier Poster authority `50106f20` remains historical cover provenance rather
  than the current release head.
- **Water recovery review and merge:** recovery PR #12 exact head
  `04130a34cd2e4b315d181d954339b2beefe7afb7` passed run `30844732454`, including
  candidate build, independent validation, and clean Ubuntu 22.04 / R 4.5.2
  Connect cold start. It merged as
  `d5101f2187b30b1492b2119607875f6305c35d19`. The recovery preserved the merged
  scientific/data bytes, restored a reviewed 103-package Connect graph, restricted
  the manifest to the exact six required runtime files, and added readiness
  metadata bound to all six checksums.
- **Water production identity:** Pages deployment `30846455599` and production
  smoke `30846458474` succeeded on exact merge `d5101f2`. The smoke independently
  derived the six-file receipt, received HTTP 200 plus the expected semantic body
  from Connect and Pages on its first attempt, and rejected Posit Startup Error
  text. The released runtime reports 48 quarantined collapsed unit-mismatch groups
  representing 99 source rows, 11,679 registered missing-label fills without
  numeric conversion, 198 plausibility exclusions, and zero PRPO high-variance
  exclusions.
- **Held refresh boundary:** full refresh run `30846587801` remains pending
  candidate review. It is not a production receipt and supplies no accepted data-
  through date, metric delta, artifact, or new release authority. Water Pass 8
  remains open until its independently validated candidate and final knowledge
  package are reviewed. No automatic merge, Driver ingestion, or suite-synthesis
  promotion is authorized by the recovery.
- **Reusable prevention:** a constant ready marker identifies an app family but
  cannot prove the deployed revision. Emit an exact runtime receipt derived from
  the sorted explicit allowlist checksums and make post-deploy smoke recompute and
  match it while rejecting host error pages. Keep package/runtime recovery separate
  from data refresh so a restored deployment cannot implicitly bless new data.
- **Validation/non-impact:** work began from clean synchronized Driver
  `origin/master` `13edc725fcb361e0a22da674a261a45967226698` with no rebuild lock.
  Documentation UTF-8/LF/no-BOM, control-character, fence/table-shape, exact changed-
  file scope, stale-current-state, and `git diff --check` gates pass. Driver
  R/build/browser gates are not applicable because no Driver runtime input or
  public surface changed. Canonical SHA-256 values remain cascade
  `47b98e48ebf3891c151588c87691fee63760bdf8b66196dc4e7ffa3d0ae1f3fe`, search
  `a11a072d331afc72fe04aeedfe200bfab28a3122f59dfd556ee78901c0374f0e`, meta
  `00120c52a156fffe49146d952cfc3b871805ce8911869374e51fa2ac5b8d14de`, codebook
  `a79cc754a0d984e8593fdbf84ccde518a6a6416a7bfbbc86d87e9de49a4138c3`, and
  manifest `92b46277d4aa9cee08941855a3693296298c14c74c774d7b5452f93a63441e79`.
  No rebuild, generation, promotion, lock, stage, backup, or temporary Driver data
  was created.
- **Evidence invalidated:** current-state claims that Phenology authority stops at
  `50106f20`, Birds retains eight mismatches and one helper test, and Water remains
  a three-mismatch/no-test/startup-only baseline are superseded. The dated
  2026-07-18 baseline remains historical. No prior app science or release receipt
  is invalidated, and Water full-refresh evidence is deliberately not inferred.
- **Next action:** review run `30846587801` and its exact Water candidate if and
  only if producer, independent validator, and publisher succeed. Close Pass 8 only
  after human delta review, promotion, merged production verification, and the
  complete app-local knowledge package. Driver v2 remains gated on all nine passes
  and suite synthesis.

### 2026-08-03 16:02 EDT - Inverts partial release audit correction / Codex

- **Changed/classification:** independently reviewed the four uncommitted Driver
  documentation changes against current My Little Inverts main and production,
  then corrected the central register, revamp plan, handoff, and reusable playbook.
  Classification is `suite-platform`, `scientific-contract`, and
  `Driver-impacting` documentation. Disposition is **`CONTEXT / HOLD DRIVER
  INGESTION / NO DRIVER BYTE CHANGE`**; no Driver or sibling runtime, data,
  manifest, estimator, deployment, or public byte changed.
- **Exact Inverts authority:** refresh/data merge
  `fd509ae6821aae556a51ac05820e7f4f5dafbad5` retains the 34-site family reporting
  830 bouts, 6,430 samples, 9,392 search rows, and source stamp `2026-06-22`.
  Documentation PR #5 literal head
  `31ff4cbe181be87f6c351affd28c903ab0ef62e1` passed producer and independent
  validator run `30829357856`, then merged as current main
  `114f91db92bb2d47e032af5d70d564f719b8ec2f`.
- **Release/manifest evidence:** current manifest SHA-256 is
  `a6b5056f4c786f8cbbccc8613cdbed80eebbb1d76ac4894df867247be8914c98`,
  binding R 4.5.2, 91 packages, and 48 runtime files. Run `30829357856` evaluated
  the literal review head, rebuilt derived release data in its clean validator,
  and passed the exact candidate verifier. This supersedes the current-state claim
  of nine manifest mismatches and no executable release validation; it does not
  validate the ecological estimand.
- **Pages and production evidence:** Pages run `30833410378` passed build, deploy,
  and status on exact `114f91d`. The live 47,895-byte page is byte-identical to
  current `docs/index.html`, both SHA-256
  `11b4deac721d62a638f382475a0c7e2b7acac3b5e5bd40eca218756612147f45`.
  Connect returned HTTP 200 and a real Shiny surface with Shiny, Plotly, Leaflet,
  and Selectize dependencies rather than a Startup Error page, but the repository
  has no post-deploy exact marker/receipt; availability cannot bind the worker to
  `114f91d`. Declared Open Graph/Twitter `og-image.png` returned HTTP 404.
- **Scientific hold:** `scripts/build_inv_data.R` constructs `tax` from taxonomy
  rows, creates `obs` with `tax %>% inner_join(fld, by = "sampleID")`, and derives
  `samp`, `bout_ids`, and `bouts` from `obs`. A field sampling opportunity with no
  taxonomy outcome therefore cannot enter the released sample/bout family as a
  sampled zero. No independent opportunity/zero ledger currently reconciles
  positive, sampled-empty, unusable, and missing-effort states. The 830/6,430
  counts, density index, richness, composition, and EPT summaries are released
  surfaces, not Pass-9-safe opportunity-complete science evidence.
- **Required Pass-9 closeout:** build the field-opportunity ledger before outcomes;
  add adversarial zero, expansion, benthic-area, sampler, habitat, water-type,
  taxonomy, rarefaction, and EPT fixtures; add an exact Connect runtime receipt;
  repair the social asset; complete browser/accessibility and expert review; and
  publish the final app-local knowledge package. Until then infer no absence,
  density trend, impairment/health grade, causal link, or Driver vote.
- **Water continuity:** run `30846587801` remained `in_progress` on exact recovery
  merge `d5101f2` at 16:02 EDT. Its candidate remains pending review and supplies
  no accepted data authority; the Water wording and Driver hold remain unchanged.
- **Reusable prevention:** release safety and scientific opportunity safety are
  separate gates. An immutable producer, independent manifest validator, green
  Pages deployment, and booting app can faithfully preserve a catch-conditioned
  transform. Require the sampling-opportunity ledger before outcome joins and
  record partial release health without promoting the product pass.
- **Validation/non-impact:** work remains based on clean synchronized Driver
  `origin/master` `13edc725fcb361e0a22da674a261a45967226698` with no rebuild lock.
  Documentation UTF-8/LF/no-BOM, control-character, fence/table-shape, exact changed-
  file scope, stale-current-state, and `git diff --check` gates pass. Driver
  R/build/browser gates remain not applicable. Canonical SHA-256 values remain
  cascade `47b98e48ebf3891c151588c87691fee63760bdf8b66196dc4e7ffa3d0ae1f3fe`,
  search `a11a072d331afc72fe04aeedfe200bfab28a3122f59dfd556ee78901c0374f0e`,
  meta `00120c52a156fffe49146d952cfc3b871805ce8911869374e51fa2ac5b8d14de`,
  codebook `a79cc754a0d984e8593fdbf84ccde518a6a6416a7bfbbc86d87e9de49a4138c3`,
  and manifest `92b46277d4aa9cee08941855a3693296298c14c74c774d7b5452f93a63441e79`.
  No rebuild, generation, promotion, lock, stage, backup, or temporary Driver data
  was created.
- **Evidence invalidated:** only the new uncommitted current-state claim that
  Inverts retained its untouched nine-mismatch/no-test/startup-only baseline is
  superseded. Its dated 2026-07-18 baseline and current scientific/product gaps
  remain factual. No Water, Inverts, Driver, or other sibling release/science
  receipt is invalidated.
- **Next action:** keep Water refresh `30846587801` held for exact candidate review.
  After Pass 8 closes, execute the full Inverts Pass 9 from the opportunity ledger;
  do not treat the repaired release plumbing as a completed scientific pass.

### 2026-08-04 EDT - Water Chemistry Pass 8 production closeout / Codex

- **Changed/classification:** reconciled the final Water refreshed release into
  this handoff, the suite evidence register, and the revamp plan while preserving
  the earlier recovery and pending-review entries as dated history. Classification
  is `suite-platform`, `scientific-contract`, and `Driver-impacting`
  documentation. The ecological disposition remains **`CONTEXT / HOLD DRIVER
  INGESTION / NO DRIVER BYTE CHANGE`**; no Driver adapter, build, runtime, source
  lock, estimator, data, manifest, or public-surface byte changed.
- **Authoritative source and candidate:** full-fetch workflow `30872232876` ran at
  exact source `e2ea753a25257492e4a9e82970c8275d898a2788`. Its signed replay
  contains 238,488 lab rows, 8,599 field rows, and the canonical 34-site
  coordinate roster. Producer, replay, independent validator, exact six-file cold
  boot, manifest, and restricted publisher passed. Candidate
  `27512485a2252e994be501eca3e8440e7659d2c1` is the direct child of that source.
- **Reviewed release:** reviewer-authenticated PR #15 bound the exact candidate to
  full run `30872232876`; exact-head check `30876917859` passed before the PR
  merged as `ee95af3e270099980ea5bc98b28b549456b3f0b2`. The released bundle SHA-256
  is `50f6e57981cae7cee2f1d5cb68f9beff306ed7d8e59ce461503c62b26963f78c`
  and contains 200,953 observations, 34 analytes, and 34 sites through 2026-07-15.
- **Scientific receipt:** unit policy
  `explicit-targets-audited-exclusions-value-invariant-v4` rewrites 14,422 exact
  registered missing labels, excludes 75 audited source rows, and changes zero
  numeric values. The clean independent replay reconstructed the same candidate
  and reported runtime exclusions `0/0`. Source, bundle, index, codebook, manifest,
  and receipt checks remained fail closed.
- **Production identity:** Pages run `30878152320` and production-health run
  `30878153073` passed on exact merge `ee95af3`. Public Pages returned HTTP 200 and
  was byte-identical to the committed surface. Connect content
  `019ebf59-b2ff-a20a-cb35-6d227ca6261a` publication #67 served the exact merge
  without Startup Error text.
- **Driver decision:** Pass 8 is complete, but release quality does not create an
  ecological vote. Aquatic chemistry remains descriptive condition/aridity
  context. Driver join/support is **UNMEASURED, not zero**; any future use requires
  a separately reviewed pinned adapter, measured eligible site-time support, a
  registered role and claim limits, old/new parity, and suite-synthesis review.
- **Validation/non-impact:** the Driver worktree remains based on
  `13edc725fcb361e0a22da674a261a45967226698` with no rebuild lock. The intended
  scope is exactly the four Markdown authorities. Documentation UTF-8/LF/no-BOM,
  control-character, fence/table-shape, stale-current-state, canonical-hash, and
  `git diff --check` gates pass. Driver runtime/build/browser gates are not
  applicable because no Driver input or public surface changed. Canonical SHA-256
  values remain cascade
  `47b98e48ebf3891c151588c87691fee63760bdf8b66196dc4e7ffa3d0ae1f3fe`, search
  `a11a072d331afc72fe04aeedfe200bfab28a3122f59dfd556ee78901c0374f0e`, meta
  `00120c52a156fffe49146d952cfc3b871805ce8911869374e51fa2ac5b8d14de`, codebook
  `a79cc754a0d984e8593fdbf84ccde518a6a6416a7bfbbc86d87e9de49a4138c3`, and
  manifest `92b46277d4aa9cee08941855a3693296298c14c74c774d7b5452f93a63441e79`.
  No rebuild, generation, promotion, lock, stage, backup, or temporary Driver data
  was created.
- **Evidence invalidated:** current-state claims that Water stopped at recovery
  merge `d5101f2`, full refresh remained pending, or Pass 8 remained open are
  superseded. The dated recovery/pending-review entries remain factual history;
  no prior Water, Driver, or sibling science/release receipt is invalidated.
- **Next action:** complete My Little Inverts Pass 9 and its app-local publication
  receipts, then reconcile that exact package here before the cross-product
  synthesis and complementary-product decision. Do not ingest either aquatic app
  into Driver without the independent adapter and measured-support gate.

### 2026-08-04 EDT - My Little Inverts Pass 9 production closeout / Codex

- **Changed/classification:** reconciled the completed Inverts scientific release,
  exact candidate review, merge, Pages, Connect, and live-production receipt into
  this handoff, the suite evidence register, revamp plan, and reusable playbook.
  Classification is `suite-platform`, `scientific-contract`, and
  `Driver-impacting` documentation. Final disposition is **`CONTEXT / HOLD DRIVER
  INGESTION / NO DRIVER BYTE CHANGE`**; no Driver adapter, build, runtime, source
  lock, estimator, data, manifest, or public-surface byte changed.
- **Authoritative source:** official `DP1.20120.001` `RELEASE-2026`, DOI
  `10.48443/hp56-s582`, full-fetch run `30885526988` ran at publication source
  `a685e01c61938fcbd49325d7cf365aa272fae58a`. Source artifact `8883372756`
  contains raw RDS SHA-256
  `13345d39682bcc27ec45fca490cd63888b18c98735e6575737a79c6c109b67d0`;
  source receipt SHA-256 is
  `0426ccdc31b4db9e00e768e90ad28918df533fc271078ead42c31293ff138a28`,
  and maximum source publication date is `2025-12-09`. The raw family contains
  7,201 field rows, 6,446 per-sample rows, and 320,240 taxonomy rows; three `.DNA`
  field rows remain quarantined.
- **Scientific receipt:** the release begins from all 7,198 remaining field
  opportunities across 34 sites before taxonomy outcomes. It reconciles 830
  events, 1,679 exact event strata, 6,477 primary opportunities, 6,213 count
  eligible, 6,213 density eligible, 181,922 collapsed taxonomy rows, and 85,874
  taxon-stratum search rows. Its exhaustive display-status partition is 719
  unstratifiable, 2 nonstandard collection, 34 processing unknown, 230 count
  unavailable, and 6,213 quantified community. Source `uid`/`sampleID`, practical
  opportunities lacking processing, taxonomy placeholders, method, habitat, water
  type, area, and support remain explicit. Unknown is not zero; density is a
  supported-area within-site/index quantity; EPT is composition, not health,
  impairment, a causal claim, or a Driver vote.
- **Reviewed candidate and release identity:** validated candidate
  `b7dffb6c1e149c52d094c4347483435df07856f6` is the direct child of source
  `a685e01c61938fcbd49325d7cf365aa272fae58a`. Its 43-file publication allowlist
  matches validated artifact `8883990535` byte for byte; artifact ZIP SHA-256 is
  `ec37be5bd0f3fe56cb9dde50e56f80193af024b7aa5a233bc5749db29f55b22d`.
  Identity SHA-256 is
  `f0be51e0da7cc41176abdda57c52e202019579c1df3890e6ab7df18f8a1a1f46`,
  manifest SHA-256 is
  `26b94b5e8ddc5e22618ad47faf1b388802dfa76354fd38f0a33a5c4c1a0eb8d2`,
  and release ID is
  `sha256:fcee160ddb5e6ecedbca84811dea57993263507bbb8c38570b5243d5d7644ee5`.
  Exact R 4.5.2 / 91-package proof uses dated Posit forms with no moving alias or
  `cran.rstudio.com` reference.
- **Human review and publication:** exact-head PR workflow `30888675725` passed on
  candidate `b7dffb6c`; reviewer-authenticated PR #6 merged as
  `ff23e994e289982c747b91e48c5ff0907c1672d2`. Pages run `30890184235` passed on
  that merge. Connect publication #17
  (`019fcbca-a610-e368-7562-54b93e2056d0`) served the same release. Production run
  `30890185880` / smoke job `91930207585` passed exact Pages and Connect HTTP
  identity plus a live bidirectional Shiny session. Signed-in QA loaded the local
  Living Poster, Leaflet, all 34 sites, SYCA's five hero statistics, and Help with
  no horizontal overflow or browser error.
- **Executable evidence:** the authoritative workflow passed source, science,
  producer, release-verifier, and loaded-app contracts; the recorded suite totals
  are 143, 109, 43, 58, and 110 checks. Source/release identity, manifest,
  opportunity/status, area/density, taxonomy/EPT, cover, responsive, accessibility,
  and production contracts are closed. Earlier safe-failure runs remain preserved
  as nonauthoritative diagnostic history and published no candidate byte.
- **Driver decision:** release quality and opportunity-complete science still do
  not create an ecological vote. Driver join/support is **UNMEASURED, not zero**.
  Keep every Driver artifact unchanged. Any future use requires a separately
  reviewed pinned adapter, measured eligible site-time support, a registered
  role/mechanism and claim limits, plus old/new parity during suite synthesis.
- **Validation/non-impact:** the Driver worktree remains based on
  `13edc725fcb361e0a22da674a261a45967226698` with no rebuild lock. Intended scope
  is exactly the four Markdown authorities. Documentation UTF-8/LF/no-BOM,
  control-character, fence/table-shape, stale-current-state, canonical-hash, and
  `git diff --check` gates pass. Driver runtime/build/browser gates are not
  applicable because no Driver input or public surface changed. Canonical SHA-256
  values remain cascade
  `47b98e48ebf3891c151588c87691fee63760bdf8b66196dc4e7ffa3d0ae1f3fe`, search
  `a11a072d331afc72fe04aeedfe200bfab28a3122f59dfd556ee78901c0374f0e`, meta
  `00120c52a156fffe49146d952cfc3b871805ce8911869374e51fa2ac5b8d14de`, codebook
  `a79cc754a0d984e8593fdbf84ccde518a6a6416a7bfbbc86d87e9de49a4138c3`, and
  manifest `92b46277d4aa9cee08941855a3693296298c14c74c774d7b5452f93a63441e79`.
  No rebuild, generation, promotion, lock, stage, backup, or temporary Driver data
  was created.
- **Evidence invalidated:** current-state claims that Inverts stops at `114f91d`,
  retains a taxonomy-first 830-bout / 6,430-sample / 9,392-search-row family, lacks
  the social asset, or has no exact production receipt are superseded. The dated
  2026-07-18 baseline and 2026-08-03 partial-audit entry remain factual history;
  none of their historical hashes, failures, or observations was rewritten.
- **Next action:** run the cross-product synthesis and record the formal
  complementary-product build/defer decision. Do not automatically ingest Inverts,
  Water, or any other companion into Driver; only accepted immutable inputs may
  enter a deliberate Driver v2 adapter/rebuild.

### 2026-08-04 06:26 EDT - My Little Inverts governance/tooling publication closeout / [Codex]

- **Changed/classification:** reconciled the separately published Inverts
  governance/tooling candidate and current production receipt into this handoff,
  the suite evidence register, revamp plan, and reusable playbook. Classification
  is `suite-platform`, `scientific-contract`, and `Driver-impacting`
  documentation. Scope is exactly these four Driver Markdown authorities; no
  Driver or Inverts runtime, estimator, data, manifest, generated artifact, or
  public-surface byte was edited here.
- **Authority/receipt model:** `ff23e994e289982c747b91e48c5ff0907c1672d2`
  remains the Inverts science/data/runtime authority. The later governance stream
  began at `1b059cb04e32c02c171d21a9d47b22cf6c060db2`; direct-child candidate
  `ecbb23cd313632727e78896ab4473b600b456b34` passed PR #7 exact-head check
  `30894827652` and merged as governance/tooling and production-identity authority
  `6972817382491cc9312ae4588b75bc67ed422987`. Final BUILD-only merge
  `53991b6f460a97a4abfcee9f62e94cd77c167f89` is the current deployed-revision
  receipt; because it changes only the identity-excluded handoff, it replaces
  neither authority nor the Driver-facing science/runtime pin.
- **Identity/domain receipt:** the cycle-free production identity uses the
  Pages-payload domain v2 and binds every root `docs/*.md` file
  except the literal mutable `docs/BUILD-TEST-HANDOFF.md`; closure status belongs
  in that excluded handoff and the central Driver register. Any other root-doc
  change requires regenerated identity, a clean validator, and a newly reviewed
  exact candidate. Governance manifest SHA-256 is
  `7dceb40616052bb22e05a1ba68b56c47896ede68d08394b67c502bc81cd1ec8d`,
  production ID is
  `sha256:e1d3f1be5620706c71a53783e87b4570c6985fe8d9ed5554ece0b51954aa7aa8`,
  and Pages payload SHA-256 is
  `43b16e7b44d160055c8fa59039d2c922e802342042b1db1238e65c0249a44fff`.
  Runtime payload SHA-256 remains byte-identical at
  `87900f675a1ef34d4f5c47c6788fbaac08a8549d82c4ef900a1b28726e925278`.
- **Published governance receipt:** Pages run `30896544721` passed on exact merge
  `6972817`. Connect publication #18
  (`019fcc1b-5672-3278-21c6-9ead85568da2`) served the same governance production
  identity. Production run `30896548595` / job `91950703053` passed
  exact Pages and Connect identity plus a live bidirectional Shiny round trip.
  The reviewed candidate/source diff proves the science, data, runtime, poster,
  index, and social-image bytes were unchanged.
- **Executable production QA:** live Pages index, poster/art, and social assets
  matched the reviewed checkout byte for byte. Stable 1280-, 390-, and 320-pixel
  layouts had no persistent horizontal overflow and exposed visible keyboard
  focus. Console, page, request, same-origin HTTP, stylesheet, and poster-image
  failures were fail-closed. The live SYCA path reported 193 field opportunities,
  121 count-eligible, 121 density-eligible, 245 mixed-rank taxa, and 17 events.
  Playwright 1.55.1 ran on Node >=18; `npm audit` reported zero vulnerabilities.
- **Final BUILD-only receipt:** PR #8 exact head
  `6c01244c7eeb756c7305a6dfaa3f1c67adac3833` passed exact-head run
  `30898431839`; its publisher skipped with zero steps before exact-head merge
  `53991b6f460a97a4abfcee9f62e94cd77c167f89`. Pages run `30900109522`, Connect
  publication #19 (`019fcc48-823f-0cc5-f8dc-4ef8c302f3cb`), and production run
  `30900110643` / job `91962182435` passed on that merge. Connect published in
  five seconds without a Startup Error, signed-in QA confirmed the exact
  `sha256:e1d3f1be…` identity and 193/121/121/245/17 SYCA view, and the production
  smoke proved exact Pages bytes at 1280/390/320 plus a live bidirectional Shiny
  session. This append-only closeout moved neither runtime/science authority nor
  any identity-bound byte.
- **Driver decision:** disposition remains **`CONTEXT / HOLD DRIVER INGESTION /
  NO DRIVER BYTE CHANGE`**. Governance quality and exact production verification
  do not create an ecological vote. Driver join/support is **UNMEASURED, not
  zero**; future use still requires a separately reviewed pinned adapter, measured
  eligible site-time support, registered role/mechanism and claim limits, and
  old/new parity during suite synthesis.
- **Validation/non-impact:** the Driver worktree remains based on
  `29052fc077859ab6ff746ecdfac918b75fcc43a5` with no rebuild lock. Documentation
  UTF-8/LF/no-BOM, control-character, fence/table-shape, stale-current-state,
  placeholder-absence, canonical-hash, changed-path, and `git diff --check` gates
  pass. Driver runtime/build/browser gates are not applicable because no Driver
  input or public surface changed. Canonical SHA-256 values remain cascade
  `47b98e48ebf3891c151588c87691fee63760bdf8b66196dc4e7ffa3d0ae1f3fe`, search
  `a11a072d331afc72fe04aeedfe200bfab28a3122f59dfd556ee78901c0374f0e`, meta
  `00120c52a156fffe49146d952cfc3b871805ce8911869374e51fa2ac5b8d14de`, codebook
  `a79cc754a0d984e8593fdbf84ccde518a6a6416a7bfbbc86d87e9de49a4138c3`, and
  manifest `92b46277d4aa9cee08941855a3693296298c14c74c774d7b5452f93a63441e79`.
  No rebuild, generation, promotion, lock, stage, backup, or temporary Driver data
  was created.
- **Evidence invalidated:** current-state claims that the Inverts governance
  package or BUILD-only closeout was staged/pending, that `ff23e994` owned the
  governance identity, or that `6972817` was still the current deployed repository
  commit are superseded. The historical `ff23e994` science/data/runtime authority,
  `6972817` governance/tooling and identity authority, manifests, production IDs,
  Pages/Connect/live-Shiny receipts, and all earlier factual history remain valid.
- **Next action:** begin cross-product synthesis and record the formal
  complementary-product build/defer decision; do not ingest Inverts automatically.

### 2026-08-04 06:36 EDT - Driver dependency-resolution contract repair / [Codex]

- **Changed/classification:** repaired the release infrastructure exposed by the
  first PR #51 validation attempt. Changed only `.github/workflows/ci.yml`, both
  dependency-install sites in `.github/workflows/refresh-data.yml`, this append-only
  handoff, and the already-in-scope reusable playbook. Classification is
  `suite-platform` / release infrastructure; ecological Driver implication is
  explicitly **NONE**. No Driver source, input, estimator, manifest, generated
  artifact, or public-surface byte changed.
- **Failure/root cause:** PR #51 exact head
  `f3497e17b894f907b8139555e9ed0d72a6e10e0c` failed run `30900961084` / job
  `91964895890` at `Validate committed snapshot and extract immutable source lock`
  with `runtime package version drift: bslib=0.12.0 (manifest 0.11.0)`. Checkout,
  dependency installation, deterministic OpenBLAS verification, static checks,
  workflow/helper contracts, and the full cascade contract fixture set had passed;
  sibling fetch, rebuild, exact-artifact reproduction, semantic-manifest comparison,
  and final diff checks were skipped. The workflow requested unversioned `bslib`
  while the immutable manifest requires `0.11.0`, allowing the pinned Posit snapshot
  to resolve the newer library.
- **Repair:** pinned `bslib@0.11.0` beside the existing exact Plotly pin in all
  three CI/refresh dependency lists and rolled the shared cache contract from
  `cascade-ppm-2026-07-15-v1` to `cascade-ppm-2026-07-15-v2`. The manifest drift
  guard remains strict. Independent review found no P0-P2 concern: the failed
  validator reported no other package mismatch, the exact version satisfies the
  committed Shiny/rmarkdown constraints, and all producer/validator install sites
  use the same pin and fresh cache namespace.
- **Local validation/non-impact:** both edited workflows parse as YAML; exact
  pin/cache cardinality is three; no unpinned workflow `bslib` or old cache key
  remains; the manifest target is exactly `0.11.0`; workflow-receipt guard and
  manifest-comparator fixtures pass; and `git diff --check` passes. The local
  system Python is 3.9.6, so `scripts/test_trusted_publish.py` stops at its existing
  `Path.write_text(..., newline=...)` test-harness requirement; the unchanged test
  passed on the preceding GitHub runner before the package-version gate. A fresh
  exact-head GitHub run remains authoritative for dependency installation and every
  downstream rebuild/reproducibility gate. Canonical SHA-256 values remain cascade
  `47b98e48ebf3891c151588c87691fee63760bdf8b66196dc4e7ffa3d0ae1f3fe`, search
  `a11a072d331afc72fe04aeedfe200bfab28a3122f59dfd556ee78901c0374f0e`, meta
  `00120c52a156fffe49146d952cfc3b871805ce8911869374e51fa2ac5b8d14de`, codebook
  `a79cc754a0d984e8593fdbf84ccde518a6a6416a7bfbbc86d87e9de49a4138c3`, and
  manifest `92b46277d4aa9cee08941855a3693296298c14c74c774d7b5452f93a63441e79`.
- **Evidence invalidated/residual risk:** the prior four-Markdown-path statement
  remains true for the completed Inverts reconciliation commit, but no longer
  describes the complete PR after this release-infrastructure repair. No Inverts
  authority, production receipt, ecological disposition, or Driver artifact
  evidence is invalidated. The repair is not complete until a new literal PR head
  passes every previously skipped gate.
- **Next action:** commit and push the focused repair, require a fully green
  exact-head PR #51 run, then exact-head merge and verify `master`, Pages, and the
  signed-in Connect publication before beginning cross-product synthesis.

### 2026-08-04 06:45 EDT - Driver dependency repair exact-head validation / [Codex]

- **Changed/classification:** appended the immutable validation receipt for the
  focused dependency-resolution repair. This entry is `suite-platform` release
  evidence only; ecological Driver implication remains explicitly **NONE**. No
  workflow, source, input, estimator, manifest, artifact, or public-surface byte
  changed after the reviewed repair head.
- **Exact-head receipt:** PR #51 head
  `e10a667671fefef431829096abe67fffc3dde927` passed run `30901537212` / job
  `91966748824`. The job checked out that immutable SHA, installed the fresh pinned
  dependency set, verified Haswell OpenBLAS with one thread, validated the committed
  snapshot and 73-package / 12-file manifest, and extracted all seven source locks.
  It fetched the seven recorded sibling commits detached, rebuilt all nine stages,
  ended `ALL CASCADE CONTRACT TESTS PASSED`, verified runtime-integrity fault
  fixtures, booted the exact staged app with 510 annual rows and 12 registered
  associations, and reverified the manifest after boot and promotion.
- **Reproduction/non-impact:** the four committed scientific artifacts reproduced
  with an empty exact-byte diff; manifest semantics reproduced for 73 packages and
  12 deploy checksums; and final whitespace rejection passed. The canonical five
  hashes recorded above remain unchanged. This closes the dependency-repair risk
  and validates all downstream gates skipped by failed run `30900961084`.
- **Residual risk/next action:** this handoff-only receipt requires one final
  literal-head PR run. After it passes, exact-head merge PR #51 and verify the
  resulting `master` CI, Pages publication, signed-in Connect deployed revision,
  and live Driver surface before beginning cross-product synthesis.

### 2026-08-04 15:48 EDT - Driver v2 cross-product synthesis Gate 0 / [Codex]

- **Changed/classification:** completed Pass 10 cross-product synthesis from the
  nine production companion packages and added an executable, immutable
  compatibility audit plus a machine-readable decision ledger. Updated the suite
  register, learning loop, revamp plan, complementary-product audit, README,
  reusable playbook/lesson, and CI/refresh contract lists. Classification is
  `scientific-contract`, `suite-platform`, and Driver-governance documentation.
  No Driver source pin, adapter, estimator, schema, prior, vote, manifest entry,
  generated artifact, or public-surface byte changed.
- **Formal decision:** Gate 0 is **`PASS 10 COMPLETE / DRIVER V2 SIGNAL CHANGES
  HELD / NO CANONICAL BYTE CHANGE`**. Reusable app contracts are accepted
  independently of ecological signals; every new signal remains non-voting. The
  two published v1 temperature-to-green-up screens remain unchanged historical
  artifacts and are held for v2 re-authorization through a separately specified
  current-Phenology adapter, censoring policy, registered model, and old/new
  parity. A blind seven-repository repin is rejected.
- **Measured compatibility:** exact app-supported/direct-calendar site-years are
  Mammal `410/410`, Phenology `346/346`, Vegetation `151/156`, Beetles `388/388`,
  Mosquito `200/203`, and Birds `381/384`. Plant Diversity annual support remains
  `UNMEASURED` because the frozen family lacks an opportunity denominator. Water
  is `0/387` by exact terrestrial site key and `351/387` by descriptive domain-year
  proxy; Inverts is `0/307` exact and `307/307` proxy. Proxy compatibility is not
  an eligible integration key and cannot repair either zero exact join.
- **Complementary-product decision:** **`DEFER BUILD / ACQUIRE EVIDENCE ONLY`**.
  Acquire pinned Continuous Discharge first and reopen only at at least three
  recorded-stream sites with at least six common QC-cleared discharge x Inverts
  years. Acquire Herbaceous Clip Harvest second and reopen only at at least three
  temperate-grassland sites with at least six common coverage-cleared clip x
  Driver-precipitation years. Litterfall remains separate descriptive forest
  context. No complementary app, adapter, prior, or vote is authorized here.
- **Companion governance receipts:** Mosquito PR #10 repair head
  `273fabda1494c35d26a4b74b062d72d65833aa68` passed `30941882521` and merged as
  `ff505c9f64dd3b99bc543f4078eb2e4dddb6a0f1`; Water PR #16 head
  `6c662ad1d8adc964946b19072040eb7108f15348` passed `30940612037` and merged as
  `9e2946ca5f07f0c81eac790ad10dcef0c9f0f3d9`; Phenology PR #10 repair head
  `1fc8e7d60a7009b6f1ec15edc2ee95ce05aa662f` passed `30942442471` and merged as
  `30be615dc438b60e4fa6454973b3b42589b22234`; Plant Diversity PR #16 repair head
  `af89a1556e3d7268cbe1fc6514ccac517e029b99` passed `30942526938` and merged as
  `28fab5b0bb5fa0fb87b7f5bbf4c2aa690cc5b612`. Their first manifest-producing
  checks exposed moving `bslib` resolution, plus `zip` in Phenology; exact
  `bslib@0.11.0` / `zip@3.0.1` pins and fresh cache namespaces closed those
  release-platform failures without changing data or science bytes.
- **Publication receipts:** the four governance merges have green Pages/production
  pairs: Mosquito `30943576642` / `30943578793`, Water `30942884939` /
  `30942886333`, Phenology `30943932550` / `30943933630`, and Plant Diversity
  `30944079772` / `30944081214`. At this snapshot the supplemental merged-default
  full validators `30943578486`, `30943934425`, and `30944081691` were still
  running; no completion is asserted for them in this entry. Their amended PR
  heads had already passed the same full canonical validators.
- **Executable audit:** for each ledger product, ran
  `Rscript --vanilla scripts/audit_suite_compatibility.R ../../repos <product>` in
  its own process. All nine passed exact-commit reads, data/knowledge ancestry,
  required knowledge-package presence, measured-count reproduction, and current
  default data-tree identity. Water explicitly compares `data/neon_swc.rds`; every
  compared Git object must exist, preventing `NA == NA` from becoming a false
  identity receipt. The audit never checks out a sibling ref or runs sibling code.
- **Local validation:** `Rscript --vanilla scripts/test_suite_synthesis.R` passed
  ledger schema, all nine authorities, legacy pins, measured counts, the no-vote
  gate, and the unchanged 510-row/46-site/552-link/12-prior Driver baseline. Both
  new R scripts parse, both edited workflows parse as YAML, `git diff --check`
  passes, and independent adversarial re-review returned **MERGE-READY** with no
  remaining scientific or governance blocker. `scripts/test_helpers.R` is not a
  valid local gate because this Mac runtime lacks `dplyr`; `verify_manifest.R`
  correctly refused local R 4.5.3 against the committed R 4.5.2 platform. Canonical
  Ubuntu 24.04 / R 4.5.2 / dated Posit 2026-07-15 / Haswell / one-thread CI remains
  the authoritative full helper, rebuild, semantic-manifest, and exact-byte proof.
- **Artifact/non-impact receipt:** no `.cascade-rebuild.lock` existed and no local
  Driver rebuild, generation, promotion, backup, or staging operation was run.
  SHA-256 values remain cascade
  `47b98e48ebf3891c151588c87691fee63760bdf8b66196dc4e7ffa3d0ae1f3fe`, search
  `a11a072d331afc72fe04aeedfe200bfab28a3122f59dfd556ee78901c0374f0e`, meta
  `00120c52a156fffe49146d952cfc3b871805ce8911869374e51fa2ac5b8d14de`, codebook
  `a79cc754a0d984e8593fdbf84ccde518a6a6416a7bfbbc86d87e9de49a4138c3`, and
  manifest `92b46277d4aa9cee08941855a3693296298c14c74c774d7b5452f93a63441e79`.
- **Next action:** publish this synthesis through exact-head canonical CI, merge it
  only after the unchanged bytes reproduce, and verify `master`, Pages, and
  production. Then specify the independent current-Phenology v2 adapter and acquire
  pinned discharge feasibility evidence; do not inspect new effects or build a
  complementary app before its recorded reopening gate is met.

### 2026-08-04 20:16 EDT - Driver v2 synthesis publication closeout / [Codex]

- **Changed/classification:** appended the immutable PR, default-branch, Pages,
  and signed-in Connect receipt for the completed Gate 0 synthesis. This entry is
  `suite-platform` publication evidence only; ecological Driver implication is
  explicitly **NONE**. No workflow, source pin, adapter, estimator, schema, prior,
  vote, manifest, generated artifact, or public-surface byte changed after the
  reviewed synthesis head.
- **Exact-head validation and merge:** PR #52 exact head
  `34a1789b11d214862f3e7a3f8dc6ceec092f6b4d` passed canonical run
  `30945187045` / job `92113293064`. The job installed the pinned runtime, verified
  Haswell OpenBLAS with one thread, ran the new synthesis ledger gate and the full
  helper/manifest contract set, fetched all seven recorded siblings detached,
  rebuilt all nine Driver stages, booted the staged app, and reproduced every
  committed scientific artifact exactly. The clean, non-draft exact head merged
  as `a99e0c849998253f47ddd01946f89aedab295418`.
- **Default-branch and companion validators:** merge-head CI `30945683263` / job
  `92114951480` passed the same complete rebuild contract on `a99e0c8`; Pages run
  `30945682541` passed build, deploy, and report on that exact merge. Supplemental
  merged-default validators previously pending in the Gate 0 entry also completed
  successfully: Mosquito `30943578486` on `ff505c9f64dd3b99bc543f4078eb2e4dddb6a0f1`,
  Phenology `30943934425` on `30be615dc438b60e4fa6454973b3b42589b22234`,
  and Plant Diversity `30944081691` on
  `28fab5b0bb5fa0fb87b7f5bbf4c2aa690cc5b612`. No failed step or rerun was hidden.
- **Signed-in Connect receipt:** GitHub-connected publication #111
  (`019fce5a-cb89-1eef-718e-7e6d91c84d40`) published successfully from exact
  source commit `a99e0c849998253f47ddd01946f89aedab295418` at 15:58 EDT in five
  seconds, using Shiny with R 4.5.2. Signed-in history identified that commit and
  the public share URL loaded the Response Atlas with 46 sites and the unchanged
  510-row/12-prior artifact. A real public Shiny session switched from Overview to
  QC and returned the site-specific panel; browser console warning/error logs were
  empty. Connect logs contained only the previously accepted benign
  plotly/shinyjs package-built-under-R-4.5.3 warnings and a successful listener/
  worker connection, with no Startup Error.
- **Live Pages receipt:** the public project page served the expected Response
  Atlas title, launch link, nine companion explorers, 46-site disclosure, four
  measurement layers, construct warning, and attribution. It linked to the same
  public Connect content and produced no browser warning/error log.
- **Reproduction/non-impact:** canonical SHA-256 values remain cascade
  `47b98e48ebf3891c151588c87691fee63760bdf8b66196dc4e7ffa3d0ae1f3fe`, search
  `a11a072d331afc72fe04aeedfe200bfab28a3122f59dfd556ee78901c0374f0e`, meta
  `00120c52a156fffe49146d952cfc3b871805ce8911869374e51fa2ac5b8d14de`, codebook
  `a79cc754a0d984e8593fdbf84ccde518a6a6416a7bfbbc86d87e9de49a4138c3`, and
  manifest `92b46277d4aa9cee08941855a3693296298c14c74c774d7b5452f93a63441e79`.
  The formal decision remains **`PASS 10 COMPLETE / DRIVER V2 SIGNAL CHANGES
  HELD / NO CANONICAL BYTE CHANGE`**.
- **Next action:** merge this append-only receipt, then publish the no-look
  Phenology v2 adapter specification before implementing support-only code. In
  parallel, preserve the Continuous Discharge `RELEASE-2026` acquisition plan as
  feasibility evidence only; neither track may inspect effects, add a vote, or
  change Driver artifacts before its recorded gate is independently cleared.

### 2026-08-04 20:43 EDT - Phenology v2 specification review checkpoint / [Codex]

- **Safe branch/base:** resumed on `agent/phenology-v2-adapter-spec`, based on the
  exact Driver receipt merge `928ae23d22bb28b6649bdbec25404e64c4a4dfaa`.
  The post-merge `master` CI run `30963302148` and Pages run `30963301347` both
  completed successfully at that exact head.
- **Draft scope:** created only `docs/PHENOLOGY-V2-ADAPTER-SPEC.md`. It is explicitly
  marked `DRAFT / ADVERSARIAL REVIEW IN PROGRESS — NOT A REGISTRY AUTHORITY`.
  No adapter, effect path, source pin, workflow, manifest, generated artifact,
  canonical Driver byte, deployment, merge, or ecological vote changed.
- **No-look status:** no current-release climate/green-up association, coefficient,
  direction, correlation, rank, interval, or p-value was calculated or inspected.
  Read-only checks were limited to immutable source shape and identity semantics.
- **Open review findings:** the exact current Phenology data tree
  `5a8fd457069d6dcca8dcd0dac9851528509032c6` contains a taxonomically unknown
  observation identity absent from `inds`, plus historical observation `plotID`
  values that can differ from the roster's first-source plot. The draft's initial
  fail-closed wording would reject its own pinned authority and must be replaced
  by an explicit, audited taxonomy-exclusion and visit-plot policy. The review is
  also deciding whether to freeze the primary interval-censored response model in
  this same no-look seal rather than after current support is observed.
- **Next action:** finish the independent scientific review, correct those two
  contracts with `apply_patch`, validate the docs-only diff, and publish a separate
  exact-head no-look PR only when the document can truthfully be marked sealed.
  Do not implement the adapter or expose an effect before that PR merges.

### 2026-08-04 23:15 EDT - Phenology v2 Seal-0 registry ready for publication / [Codex]

- **Changed/classification:** completed the effect-blind Phenology v2 Seal-0
  registry in `docs/PHENOLOGY-V2-ADAPTER-SPEC.md` and aligned the README, Driver v2
  synthesis, and central suite register/backlog. Classification is
  `scientific-contract` and Driver-governance documentation. No adapter, source
  pin, workflow, manifest, generated artifact, public runtime byte, deployment,
  ecological vote, or canonical Driver byte changed.
- **Sealed contract:** the registry fixes separate source-DOY compatibility and
  validated-date v2 clocks; exact duplicate/mixed-status visit handling; the
  narrow taxonomy-null roster exception; historical observation/roster plot
  audit semantics; orthogonal opportunity/censor/support states; exact v1 tie
  parity; conservative earliest-phase interval algebra; context-only leaf-active
  and `thin_greenup`; and a primary Gaussian interval-censored `survreg` response
  with equal species-year cell weights, individual clustering, deterministic
  connected panels, exact fit/prediction gates, and no fallback.
- **Pre-effect/effect boundary:** current v2 compatibility and model support remain
  `UNMEASURED`. Seal 1 is synthetic implementation only; Seal 2 is legacy parity;
  Seal 3A is response-only current support; Seal 3B is a separate values-free
  climate-support mask; Seal 4 may issue only the registered support decision; and
  a later reviewed commit is required to unseal effects. The first effect run is
  limited to the two frozen lag-zero temperature contrasts, with exact
  direction-screen, Holm/BH, REML/Knapp-Hartung, runtime, sensitivity, and claim
  rules. No current v2 response value or effect was calculated, deserialized for
  inspection, printed, ranked, plotted, or summarized in this work.
- **Immutable authorities:** current Phenology data
  `7d0f29f7886cfae1c760a9ffc9e056184ec6fc68`, knowledge/default
  `30be615dc438b60e4fa6454973b3b42589b22234`, generator
  `256989a91d4502feca0b54cea77a24dfe9a02fca`, data tree
  `5a8fd457069d6dcca8dcd0dac9851528509032c6`, manifest SHA-256
  `512737700fdad555264737303439a1816eb189f5ec456e7420aa40dc9165d29b`,
  and legacy pin `81e339e9ed6f34d3d04ca45a7030fea51c4147a5` are frozen. The isolated
  climate-mask source is the canonical Small Mammal origin at commit
  `d2a53282637e4dbd7e5ebef7f64665fa27028531`, exact `data/env` tree
  `3825e1f68fd6c99367d3959b64086a849c57538d`, and 46 archived files; no Driver
  response artifact is an allowed climate source.
- **Independent review:** separate read-only reviewers returned **MODEL-READY**,
  **MERGE-READY**, and **DOCS-READY** after all authority, model, denominator,
  roster/plot, two-clock, support-mask, seal-order, pooling, multiplicity,
  runtime, fixture, hard-failure/abstention, link, and stale-status blockers were
  corrected. Reviewers made no edits and accessed no effects.
- **Validation/non-impact:** `Rscript --vanilla scripts/test_suite_synthesis.R`
  passed; `git diff --check` passed; all four changed-document link targets
  resolve; no `.cascade-rebuild.lock` exists; and the Small Mammal origin/commit/
  tree/46-file assertions resolve locally. A synthetic, non-source `survreg` trial
  had already passed the registered formula, rank, weight, and finite-prediction
  gates; its local package version is not adopted as canonical. No rebuild,
  generation, promotion, stage, backup, or temporary Driver data was created.
  Canonical SHA-256 values remain cascade
  `47b98e48ebf3891c151588c87691fee63760bdf8b66196dc4e7ffa3d0ae1f3fe`, search
  `a11a072d331afc72fe04aeedfe200bfab28a3122f59dfd556ee78901c0374f0e`, meta
  `00120c52a156fffe49146d952cfc3b871805ce8911869374e51fa2ac5b8d14de`, codebook
  `a79cc754a0d984e8593fdbf84ccde518a6a6416a7bfbbc86d87e9de49a4138c3`, and
  manifest `92b46277d4aa9cee08941855a3693296298c14c74c774d7b5452f93a63441e79`.
- **Evidence invalidated/residual risk:** the 20:43 draft/checkpoint state and its
  two open source-contract questions are superseded by this reviewed registry.
  No Gate-0, publication, source-shape, app-support, legacy, or canonical-byte
  evidence is invalidated. This narrow documentation scope is not an adapter,
  support receipt, effect result, Driver release, or product completion. The
  registry authority is not immutable until the exact reviewed head passes
  canonical CI and merges to `master`.
- **Next action:** commit and push the exact reviewed docs-only head, open a
  guarded PR to `master`, require exact-head canonical CI, merge only that head,
  and verify default-branch CI/Pages/publication. Then start Seal 1 from the exact
  merge with no current-source support or effect access.

### 2026-08-04 20:38 MST - Phenology Seal-0 publication receipt and literal-head CI correction / [Codex]

- **Publication/classification:** Phenology Seal-0 PR #54 published head
  `381f26e083fe6f9a5ceb08579bc4a60d7260a275` and merged to `master` as
  `61568339de3585db59e0ed73fed2d4b203a29bef`. This is a
  `scientific-contract` publication receipt plus a `suite-platform` CI correction;
  Driver artifact/ecological impact remains **NONE**. No current v2 response,
  support distribution, climate value, association, effect, vote, source pin,
  generated artifact, manifest byte, or public application byte was changed or
  inspected.
- **Exact published-commit evidence:** default-branch push run `30972228069` / job
  `92198882319` checked out exact merge commit `61568339...`, verified the pinned
  Ubuntu 24.04 / R 4.5.2 / 2026-07-15 snapshot / Haswell / one-thread runtime,
  fetched all seven recorded sibling commits detached, completed the full guarded
  nine-stage rebuild and contract suite, and reproduced every committed scientific
  artifact and semantic manifest successfully. Pages run `30972227489` also
  completed successfully on that exact merge. The registry is therefore immutable
  at `61568339...`, and Seal 1 starts from that commit.
- **Corrected PR-CI evidence:** retrospective log inspection found that PR run
  `30971888672` / job `92197832889` used GitHub's synthetic PR merge revision
  `0785cf7b1174db04de4dbffbc50c4803ad35725e`, not literal submitted head
  `381f26e...`, because `.github/workflows/ci.yml` checked out
  `${{ github.sha }}` on `pull_request`. Its green result is valid merge-simulation
  evidence but is not exact-head evidence; any earlier description of that PR run
  as literal-head validation is superseded by this correction. The subsequent
  exact published-commit run above supplies the canonical scientific proof, so no
  rollback or artifact regeneration is required.
- **Workflow repair staged for Seal 1:** branch `agent/phenology-v2-seal1` was
  created directly from exact `61568339...`. CI now derives `SOURCE_SHA` from
  `${{ github.event.pull_request.head.sha || github.sha }}`, checks out that
  revision, and immediately asserts `git rev-parse HEAD == SOURCE_SHA`. The first
  Seal-1 PR run must prove from its logs that this guard executes the literal head
  before the PR can merge.
- **Non-impact receipt:** no `.cascade-rebuild.lock` exists and no local rebuild,
  generation, promotion, backup, or staging operation ran. All five canonical
  Driver hashes remain those recorded in the preceding entry.
- **Next action:** checkpoint the literal-head workflow repair, then implement the
  three isolated Seal-1 modules and independent synthetic tests on this branch.
  Do not deserialize current or legacy Phenology bundles, create Seal-3 receipts,
  source effect code, or expose any new response/climate/effect value.

### 2026-08-04 21:54 MST - Phenology v2 Seal-1 implementation candidate / [Codex]

- **Safe base and code authority:** branch `agent/phenology-v2-seal1` starts from
  exact merged Seal-0 authority
  `61568339de3585db59e0ed73fed2d4b203a29bef`. Literal-head checkout repair was
  checkpointed as `2cc02149fc8f96e1b7463e48ef4217bf6608dd85`; the complete
  reviewed Seal-1 implementation is commit
  `ff643116678e8115d8817268913c6c4408838bf1`. Publication remains pending the
  first PR run that proves both jobs executed this branch's literal head.
- **Changed/classification:** added `R/phenology_adapter_v2.R`,
  `R/phenology_response_model_v2.R`,
  `R/phenology_climate_support_mask_v2.R`,
  `scripts/test_phenology_adapter_v2.R`, the exact runtime receipt at
  `docs/receipts/phenology-v2-seal1-runtime.json`, and an isolated Seal-1 CI job.
  This is `scientific-contract` implementation plus `suite-platform` validation.
  It changes no source pin, published data schema, prior, vote, manifest entry,
  generated Driver artifact, app runtime, or public-surface byte.
- **Pure adapter:** the synthetic-only Driver-owned adapter implements the frozen
  source/date two-clock contract, exact duplicate and mixed-status visit rules,
  conservative earliest-phase censor envelope, roster/taxonomy/plot audits,
  recurrent connected panels, compatibility and v2 annual support, context-only
  leaf-active support, exact 510-row/46-site calendar topology, and a direct
  adapter-to-response schema. Climate/effect-like bundle, column, calendar, and
  audit payloads fail closed.
- **Response and mask isolation:** the sole response model is the registered
  Gaussian interval-censored `survreg` with equal species-year cell weights,
  stable individual clustering, exact controls, full-rank and covariance gates,
  two-fit determinism, full species-by-year latent predictions, and equal-species
  annual medians. The response-presence projection is values-free and enforces the
  six-year eligibility gate. The separate climate builder accepts only that
  boolean mask and allowlisted monthly climate input, applies exact completeness,
  range, and equality-retaining within-site MAD rules, and emits only keyed
  booleans, counts, and opaque digest material. Neither module can call an effect.
- **Runtime authority:** canonical execution is Ubuntu 24.04 / R 4.5.2 / Posit
  2026-07-15 / Haswell OpenBLAS / one thread. The receipt pins
  `survival 3.8-9` archive SHA-256
  `741f925dca22ef8f0aa67f798df19148ad56be3b09e8c8eea09e351ac5f99282`,
  `metafor 5.0-1` archive SHA-256
  `953f1a43794a9d660225cad666849f1100263e5cad486fb8becc1ad32f81e73f`,
  and the complete 20-package hard-dependency inventory digest
  `f94392ce27024f6c7828ade4c3ff025f618d08e90ef68210fa3fed68f7c7d01a`.
  CI re-downloads and hashes both source archives, reconstructs dependency
  closure, and checks the loaded OS/R/BLAS/thread identity before testing.
- **Synthetic verification:** 38 fixture families pass across two clean
  `static-lock`, two clean `adapter-response`, and two clean `climate-mask`
  processes. Stdout and stderr reproduce byte-for-byte. The response processes
  also emit only opaque SHA-256 receipt
  `188dca20ce8e3373e88233025336fcede6008941cb005a88952226d7cd1ae239`
  locally over canonical model rows, every full-grid species-year latent
  prediction, annual responses, and diagnostics; both production prediction
  vectors are exactly identical and every value agrees with the independent
  numerical oracle within the registered tolerance. The fit object and response
  values are never printed.
- **Adversarial coverage:** fixtures cover exact interval algebra, all registered
  status/state vocabularies, same-visit conflicts, source/date disagreement,
  left/right censoring, roster exceptions and failures, recurrent/panel/support
  boundaries, factor coding, warnings/nonconvergence/covariance/range failure,
  response/mask eligibility contradictions, leaf-active and coverage boundaries,
  monthly completeness/range/MAD equality, order and locale invariance, malformed
  schemas, whitespace identities, ALTREP/dimensioned columns, payload smuggling,
  effect-function aliasing, and generated-artifact nonmutation. Independent
  architecture and runtime reviews found no remaining P0/P1/P2 contract defect.
- **No-look receipt:** no current or legacy Phenology RDS was checked out,
  deserialized, summarized, modeled, or repaired during Seal 1. CI verifies only
  immutable Git commit/tree/manifest identities without checking out Phenology
  data. No new response support, response value, climate pair, association,
  coefficient, sign, rank, interval, p-value, effect, or vote was accessed or
  exposed. Current v2 compatibility/model support remains `UNMEASURED` and every
  effect path remains sealed.
- **Local validation/non-impact:** the full six-process orchestrator,
  `scripts/test_suite_synthesis.R`, parsing of all four new R/test files, workflow
  YAML parsing, runtime-receipt JSON parsing, inventory-digest reconstruction, and
  `git diff --check` passed. No `.cascade-rebuild.lock` exists; no local rebuild,
  generation, promotion, backup, staging, or Phenology-data operation ran.
  Canonical SHA-256 values remain cascade
  `47b98e48ebf3891c151588c87691fee63760bdf8b66196dc4e7ffa3d0ae1f3fe`, search
  `a11a072d331afc72fe04aeedfe200bfab28a3122f59dfd556ee78901c0374f0e`, meta
  `00120c52a156fffe49146d952cfc3b871805ce8911869374e51fa2ac5b8d14de`, codebook
  `a79cc754a0d984e8593fdbf84ccde518a6a6416a7bfbbc86d87e9de49a4138c3`, and
  manifest `92b46277d4aa9cee08941855a3693296298c14c74c774d7b5452f93a63441e79`.
- **Next action:** commit the aligned registers/handoff, push the exact branch,
  open a guarded PR, require literal-head Seal-1 plus full canonical rebuild CI,
  merge only that head, and verify exact merged-default CI and Pages. After a
  publication receipt, begin only Seal 2 against legacy pin `81e339e9...`; do not
  inspect current response/effect output to repair parity or begin Seal 3 early.

### 2026-08-04 22:02 MST - Seal-1 PR #55 first-run CI parser repair / [Codex]

- **Exact failed evidence:** draft PR #55 ran exact literal head
  `593140eed242c93ebcb0dec0af53b775693b48a5` in workflow run
  `30976845525`. Job `phenology-v2-seal1-synthetic` / `92212514600` reached
  the locked Ubuntu 24.04 / R 4.5.2 / Haswell / one-thread runtime and then
  failed in `Verify the complete sealed runtime lock` with
  `ValueError: not enough values to unpack (expected 4, got 1)`. The synthetic
  adapter/model/mask suite did not run, so this failed job is not Seal-1 evidence.
  The concurrent canonical rebuild job was still running when the failure was
  diagnosed; no result is claimed for it here.
- **Root cause and narrow repair:** the embedded R inventory emitter lives inside
  a Python raw string, but its tab, unit-separator, newline, and CR/LF escapes were
  double-escaped. R therefore printed literal escape text rather than four
  delimiter-separated fields. The workflow-only repair uses the intended single
  R escapes `\t`, `\037`, `\n`, `\r`; it changes no runtime authority,
  inventory value/digest, dependency rule, adapter/model/mask code, fixture,
  source identity, artifact, or ecological disposition.
- **Local regression:** an exact-framing probe executed the repaired embedded R
  emitter through Python and parsed 4/4 installed-package rows into four fields,
  with three dependency subfields per row. Workflow YAML parsing and
  `git diff --check` pass. Canonical CI must still prove the complete 20-package
  inventory and all Seal-1 contracts on the amended literal head.
- **Next action:** commit and push the workflow-only repair, update PR #55 to its
  new exact head, and require fresh literal-head success from both jobs. Do not
  rerun the failed job against the superseded head or merge partial evidence.

### 2026-08-04 22:09 MST - Seal-1 PR #55 hard-closure correction / [Codex]

- **Exact failed evidence:** amended literal head
  `490ff71d9919f40c80761a03b4e8f3d6f88b993b` ran as
  `30977182631`. The repaired framing passed and job
  `phenology-v2-seal1-synthetic` / `92213534519` then failed closed with
  `runtime lock omits hard dependencies: ['compiler']`. The job again stopped
  before the synthetic contract suite, so it is not Seal-1 evidence. Its
  concurrent canonical rebuild result is not reused after the head changes.
- **Root cause:** the receipt's 20-row inventory omitted R base package
  `compiler`. Exact installed DESCRIPTION traversal exposes the chain
  `metafor -> pbapply -> parallel -> compiler`; local R independently confirms
  `parallel` imports `tools, compiler`. Because the registered inventory includes
  implicit base packages and all `Depends`/`Imports`/`LinkingTo` closure, omission
  is a receipt defect rather than an allowable installer-only exclusion.
- **Narrow authority correction:** add radix-ordered row
  `compiler<TAB>4.5.2<TAB>base<TAB>r-4.5.2-base` between `base` and `digest`.
  The corrected 21-row canonical inventory SHA-256 is
  `b2263019cdcd50af0230c0fb69b1422ef064e55b2ecbe521bde6548cb9846f0f`.
  This supersedes the earlier 20-row / `f94392ce...` inventory claim. The direct
  `survival`/`metafor` versions and archive hashes, OS/R/snapshot/BLAS/thread
  authority, scientific implementation, tests, no-look boundary, and all Driver
  artifact hashes remain unchanged.
- **Next action:** independently verify the corrected row/digest, commit and push
  the receipt plus CI expectation and this append-only correction, and require a
  third fresh literal-head run. Merge no partial or superseded evidence.

### 2026-08-04 22:17 MST - Seal-1 PR #55 cross-platform MAD-fixture repair / [Codex]

- **Exact failed evidence:** corrected-closure head
  `2999ccbaacce69fdd8d555ea8fa257308bf032ad` ran as
  `30977613684`. Job `phenology-v2-seal1-synthetic` / `92214882028`
  passed the complete 21-package runtime lock, immutable Phenology identity-only
  gate, all adapter/response fixtures, and two clean Ubuntu response processes.
  Their opaque full-grid numerical receipt was
  `496d1465d7da21be60f9ba0b929ca34b6b7e3fd52ae5eaf0b4e44469e3857a73`
  and reproduced byte-for-byte inside that canonical job. The job then failed
  only `equality-retained MAD boundary is invariant to monthly row order` in
  fixture 37; its concurrent rebuild result is not reused after the head changes.
- **Root cause:** one fixture asked a deliberately ill-conditioned decimal monthly
  vector to do two jobs: expose order-sensitive summation and land exactly on the
  six-degree inclusive MAD boundary. Canonical month ordering worked, but the
  constructed annual mean rounded just above six on Ubuntu while landing on six
  locally. That is a platform-sensitive synthetic-fixture assumption, not a
  production algorithm or threshold failure.
- **Test-only correction:** retain the ill-conditioned vector solely to require
  identical ordered/reversed support, counts, and digest material, without
  asserting its platform-specific MAD classification. Add a separate exact
  six-year boundary fixture with five years of monthly zero and 2023 monthly six.
  Both values are exactly representable; for both registered contrasts the median
  and MAD are zero, threshold and deviation are exactly six, and the frozen `<=`
  rule must retain the year. Ordered/reversed support, counts, and digests must
  also match.
- **Independent/local verification:** fixture review found no contract issue and
  confirmed that the split preserves both the floating-order stress test and the
  exact inclusive-boundary test. Climate-only and full six-clean-process runs pass
  locally with unchanged opaque local response receipt `188dca20...`; all five
  generated artifact hashes remain unchanged. No production module, runtime pin,
  source authority, response/effect boundary, or Driver ecological decision
  changed.
- **Next action:** commit and push only the corrected fixture plus this failure
  receipt, update PR #55 to the fourth exact head, and require both jobs to rerun
  from scratch. Merge no result attached to a superseded head.

### 2026-08-04 22:35 MST - Phenology v2 Seal-1 publication receipt / [Codex]

- **Exact reviewed authority:** PR #55 exact head
  `35c2ca79a135303c00027dd32d9dd961a07bca2a` passed literal-head workflow run
  `30977899036`: `phenology-v2-seal1-synthetic` job `92215796752` and
  `rebuild-contracts` job `92215796821` both succeeded. GitHub's exact-head merge
  guard then merged only that head as master authority
  `6cb1e9e8a0fce646ced26ee296cf8ee75d991f4d` at 2026-08-04 22:29 MST.
- **Merged-default validation:** push run `30978285438` checked out and asserted
  literal merge SHA `6cb1e9e8...`. Seal-1 job `92217038888` passed the complete
  21-package runtime lock, immutable identity-only gate, and all 38 fixture
  families twice across six isolated clean processes. Rebuild job `92217038849`
  fetched the seven recorded sibling commits detached, reproduced every canonical
  artifact exactly, reproduced the deploy manifest semantically, and passed the
  whitespace gate.
- **Runtime and numerical receipts:** the canonical lock remains Ubuntu 24.04 / R
  4.5.2 / Posit Package Manager 2026-07-15 / Haswell OpenBLAS / one thread, with
  21-row hard-closure digest
  `b2263019cdcd50af0230c0fb69b1422ef064e55b2ecbe521bde6548cb9846f0f`.
  Canonical Ubuntu response processes reproduced opaque full-grid receipt
  `496d1465d7da21be60f9ba0b929ca34b6b7e3fd52ae5eaf0b4e44469e3857a73`
  byte-for-byte within each Seal-1 job. That isolated path printed or promoted no
  fit, prediction, response value, or effect.
- **Pages/publication:** Pages run `30978284811` built and deployed exact merge
  `6cb1e9e8...`; build job `92217038921`, status job `92217111182`, and deploy job
  `92217111221` succeeded. The public root
  `https://tgilbert14.github.io/NEON-Driver-Cascade/` returned HTTP 200 after
  deployment. Seal 1 changed no public app/runtime byte, so no Connect deployment
  was required or attempted.
- **No-look/effect-lock receipt:** the isolated Seal-1 synthetic jobs and this
  documentation-only receipt checked out, deserialized, summarized, modeled, or
  inspected neither current nor legacy Phenology RDS. No current v2
  response/support/effect value was accessed and no v2 effect code ran; current v2
  compatibility/model support remains `UNMEASURED`; all v2 effect paths remain
  sealed. The separate canonical `rebuild-contracts` jobs necessarily exercised
  the unchanged published v1 builder against its recorded legacy pins; that is
  exact artifact-reproduction evidence only, not Seal-1 data access or a new v2
  effect. This scoped receipt supersedes any unscoped reading of earlier
  shorthand no-look claims.
- **Driver impact:** `NONE`. No source pin, prior, vote, eligible row, manifest
  entry, generated artifact, or ecological disposition changed. Canonical SHA-256
  remains cascade `47b98e48ebf3891c151588c87691fee63760bdf8b66196dc4e7ffa3d0ae1f3fe`,
  search `a11a072d331afc72fe04aeedfe200bfab28a3122f59dfd556ee78901c0374f0e`,
  meta `00120c52a156fffe49146d952cfc3b871805ce8911869374e51fa2ac5b8d14de`,
  codebook `a79cc754a0d984e8593fdbf84ccde518a6a6416a7bfbbc86d87e9de49a4138c3`,
  and manifest `92b46277d4aa9cee08941855a3693296298c14c74c774d7b5452f93a63441e79`.
- **Next action:** publish this documentation-only receipt, then branch Seal 2
  from its exact merge. Seal 2 may access only exact legacy pin `81e339e9...` for
  registered sections 8.3/9.3 parity. Current response/effect output and every
  effect execution remain forbidden until their separately reviewed later gates.

### 2026-08-04 23:34 MST - Phenology v2 Seal-2 legacy schema HOLD candidate / [Codex]

- **Published receipt base:** receipt PR #56 exact head
  `a26428a66a7e8dcadf9fa26c4f42d870a6ff36be` merged as
  `c952687399abfef9c155ccaf207b83a79ea698a4`. PR run `30979039907` passed
  rebuild job `92219313582` and Seal-1 job `92219313600`; post-merge run
  `30979297006` passed Seal-1 job `92220080404` and rebuild job `92220080424`.
  Pages run `30979295789` passed build `92220078640`, deploy `92220171068`, and
  status `92220171073`; the public root returned HTTP 200.
- **Seal-2 boundary exercised:** the candidate acquired only exact legacy commit
  `81e339e9ed6f34d3d04ca45a7030fea51c4147a5` and its `data/sites` tree
  `30abe869b0f78931929c21e544ffc85ec2238e35`. It schema-scanned all 46 legacy
  bundles before any registered parity comparison. Forty-five bundles had a
  nonempty `trend`; one bundle had a typed, non-`NULL` `trend` with every required
  column and zero rows.
- **Registered stop:** the frozen validator correctly raised its registered hard
  failure `empty_required_table`. Formal sections 8.3/9.3 parity was **NOT
  ATTEMPTED**. A manual diagnostic adapted one nonempty legacy bundle
  successfully, but that single-bundle result proves no full-set count, key,
  tolerance, or digest parity and is explicitly not parity evidence.
- **Isolation receipt:** `current_fetched = false`, `current_deserialized = false`,
  `effect_module_sourced = false`, and `effect_function_called = false`. These
  no-current/no-effect claims apply to the isolated Seal-2 gate only. The existing
  canonical rebuild separately uses its recorded legacy v1 pins, so it is exact
  v1 artifact-reproduction evidence rather than a no-look gate.
- **Implementation/classification:** scientific-contract + suite-platform CI;
  Driver impact decision `NONE / HOLD`; no app-local change. The new two-VM gate
  fetches the literal legacy SHA in an empty object database, exports only the
  verified 46-file site tree plus a values-free receipt, destroys the object
  database, and runs the restricted parity surface without network access. The
  parity job waits for legacy acquisition, the unchanged canonical rebuild, and
  the unchanged Seal-1 suite. The HOLD path stops before adapter sourcing,
  baseline deserialization, oracle/model work, or any effect path.
- **Local and independent validation:** R parse, runner `--static`, runner
  `--synthetic`, the exact 46-bundle legacy gate, and the unchanged full Seal-1
  38-fixture/six-process suite passed. The real gate emitted exactly one ordered
  HOLD JSON object and zero stderr bytes. The synthesis-ledger and manifest-
  comparator fixtures, JavaScript syntax, YAML parse, all seven new shell blocks,
  all four workflow Python blocks, immutable action-pin review, canonical hashes,
  and `git diff --check` passed. Independent review improved the boundary so
  reordered and duplicate-key JSON are rejected; expected HOLD and the latent
  PASS schema remain accepted. Local `verify_manifest.R` correctly refused the
  host R 4.5.3 versus sealed R 4.5.2 mismatch, and the host Python 3.9.6 cannot
  execute the existing Python-3.10+ trusted-publish fixture; exact Ubuntu 24.04 /
  R 4.5.2 CI remains required before merge.
- **Cleanup/residual risk:** the acquisition object database and archive were
  destroyed immediately; the extracted temporary legacy payload and validation
  outputs were deleted after the final HOLD check and are not recoverable from
  this workspace. The one typed-empty source bundle prevents registered parity;
  CI viability of the hosted network namespace and exact sealed runtime remains
  to be demonstrated on the candidate head.
- **Contract and Driver impact:** `HOLD / NONE`. The adapter, frozen
  `docs/PHENOLOGY-V2-ADAPTER-SPEC.md`, canonical artifacts, and every Driver
  ecological disposition remain unchanged. Canonical SHA-256 remains cascade
  `47b98e48ebf3891c151588c87691fee63760bdf8b66196dc4e7ffa3d0ae1f3fe`, search
  `a11a072d331afc72fe04aeedfe200bfab28a3122f59dfd556ee78901c0374f0e`, meta
  `00120c52a156fffe49146d952cfc3b871805ce8911869374e51fa2ac5b8d14de`, codebook
  `a79cc754a0d984e8593fdbf84ccde518a6a6416a7bfbbc86d87e9de49a4138c3`, and
  manifest `92b46277d4aa9cee08941855a3693296298c14c74c774d7b5452f93a63441e79`.
  Seal 3 remains sealed.
- **Publication identity:** this is the local HOLD candidate record; no PR, run,
  or merge identity is claimed for it.
- **Next action:** publish this HOLD gate. If the typed-empty legacy schema needs
  an amendment, introduce it only as a new, separately reviewed registry stage;
  never silently normalize or rewrite the frozen contract. Current response
  support and every effect path remain forbidden until their later explicit gates.

### 2026-08-05 04:15 MST - Phenology v2 Seal-2 HOLD publication receipt / [Codex]

- **Publication/classification:** scientific-contract + suite-platform CI;
  Driver impact `NONE / HOLD`; no app-local change. PR #57 exact reviewed head
  `acd08543bf0566b4dc87763dbe10efc2495f3dc2` merged only after its required
  checks as `a10c8ff75a88fed1043162325e19325901167020`.
- **Exact-head evidence:** PR run `30982533042` passed canonical rebuild job
  `92229861895`, exact legacy acquisition job `92229862026`, unchanged Seal-1 job
  `92229862050`, and isolated Seal-2 job `92230756400`. The Seal-2 log emitted
  `HOLD`, `bundles=46`, `affected=1`, `code=empty_required_table`, and
  `parity_attempted=false`; `current_fetched`, `current_deserialized`,
  `effect_module_sourced`, and `effect_function_called` were all false. The
  registered 21-package runtime digest remained
  `b2263019cdcd50af0230c0fb69b1422ef064e55b2ecbe521bde6548cb9846f0f`.
- **Merged-default evidence:** run `30982973823` passed acquisition job
  `92231270151`, canonical rebuild `92231270214`, Seal-1 `92231270259`, and the
  networkless Seal-2 HOLD job `92232268414` on literal merge `a10c8ff...`. The
  merged HOLD receipt repeated exactly: 46 checked, one affected,
  `empty_required_table`, parity not attempted, and all four current/effect flags
  false. Rebuild reproduction and all five canonical hashes remained unchanged.
- **Pages/publication:** Pages run `30982972991` passed build `92231270574`, status
  `92231369592`, and deploy `92231370607` on the same merge. The public Driver root
  returned HTTP 200 after deployment. Seal 2 changed no Driver app/runtime byte,
  so no Connect deployment was required or attempted.
- **Scoped conclusion:** Seal 2 is published as `HOLD`; it did not prove sections
  8.3/9.3 parity. The isolated gate fetched or deserialized no current Phenology
  family and sourced or called no effect path. The separate canonical rebuild
  continued to use recorded legacy v1 pins solely for exact v1 reproduction.
  Current compatibility/model support remains `UNMEASURED`; Seal 3 and every v2
  effect remain sealed.
- **Next action:** do not normalize the typed-empty table or edit the frozen
  registry in place. Either introduce a new, separately reviewed legacy-only
  schema-amendment registry stage, or leave Phenology held and proceed to the
  already authorized discharge feasibility evidence task. No new Driver vote or
  canonical byte is authorized.

### 2026-08-05 09:12 MST - Continuous Discharge Gate F0 no-look candidate / [Codex]

- **Prerequisite receipt closure:** Phenology Seal-2 receipt PR #58 exact head
  `251e989b4f2e280a1f9672ef1c3fb792e66ce027` passed run `31016236215` and
  merged as exact master `609894461fde057fd9d32e3f7d6abadb50bc546a`.
  Merged-default run `31016815527` and Pages run `31016812195` passed, and the
  public root returned HTTP 200. That closes the preceding publication receipt;
  current Phenology response/effects and Seal 3 remain sealed.
- **Classification and authority boundary:** scientific-contract + suite-platform
  candidate; Driver impact `NONE`; no app-local change. F0 freezes only a
  pre-payload specification, pure in-memory reducer, synthetic fixtures, exact
  values-free response-key ledger, and metadata-only authority verifier. It
  authorizes no authenticated discharge request, F1 inventory, payload fetch,
  estimator, app, effect, prior, vote, rebuild, or generated Driver byte. F1
  remains unauthorized until a follow-up receipt binds the exact reviewed F0
  merge and Pages publication and is itself merged and Pages-verified.
- **Frozen release identity:** Continuous Discharge `DP4.00130.001`,
  `RELEASE-2026`, expanded UUID
  `c28725ff-5aa2-41fa-845e-a7f1c8239d09`, generation
  `2026-01-23T00:07:49Z`, DOI `https://doi.org/10.48443/4n6c-gc44`, and
  availability manifest `manifest-available-20260123T000738Z.json` / `2779477`
  bytes / MD5 `33c04c0f24dba030d3082acf704e2c56`. F1 may eventually inspect only the
  authenticated availability/file manifest and independently reviewed
  non-observation schema-metadata allowlist; observation-table URLs remain
  sealed until a later, separately reviewed F2 authority.
- **Exact response authority and honest provenance:** the committed two-column
  ledger `docs/receipts/discharge-inverts-response-site-years.tsv` is SHA-256
  `79bb45911ab734ffc64444f248ac17ca42a78005707657fbe16effaef25e5296` and Git
  blob `c2aefd1aa7db8b1d7de4bf0551b1c95cba73f7a8`. It freezes exactly 210 sorted
  `(siteID, utc_calendar_year)` keys at 24 exact stream sites, 23 with at least
  six response years, from Inverts authority
  `ff23e994e289982c747b91e48c5ff0907c1672d2`, root tree
  `b09c9b54aa5b81290ab6a2dc98072421eae66b03`, `data` tree
  `812be54ac172fe2febaa5a192f90070e87e3fbf0`, and `data/sites` tree
  `080534caad4eb76cdaf0b5a56704ed4e890ed16a`. The earlier one-time manual
  projection necessarily deserialized monolithic Inverts bundles but did not
  index, aggregate, or log ecological outcome fields. That derivation is frozen
  provenance, not an authorized method: F0/F1/F2 may not fetch or deserialize an
  upstream Inverts RDS blob.
- **Scientific contract:** the primary quantity is only
  `qc_pass_record_present_in_utc_year`, left-anchored to every eligible response
  key and retaining explicit `FALSE`. Finite zero qualifies; missing, nonfinite,
  absent, or flagged values do not. The corrected 15-minute and historical
  uncorrected 1-minute tables have exact field/QC predicates, UTC calendar clock,
  ordinary `2021-10-01T00:00:00Z` and BIGC-only
  `2020-10-01T00:00:00Z` cutovers, and chronology-first failure. TOMB fails before
  ordinary schema/QC projection; TOOK remains excluded pending a named-location
  crosswalk. Total five-state Inverts projection and zero-inclusive TOMB/TOOK
  exclusion receipts are retained. Corrected-only and water-year results are
  non-rescuing sensitivities. Machine `REOPEN_REVIEW` / `HOLD` map exactly to
  `REOPEN INDEPENDENT REVIEW` / `HOLD / DO NOT BUILD`; clearing `3 sites x 6
  years` reopens review only and never a build.
- **No-look CI:** two new sparse jobs assert literal `SOURCE_SHA`, remove checkout
  credentials/remotes, inventory every path/mode/SHA before and after, and run in
  a verified empty Linux network namespace with a session-owned `0700` temporary
  directory. The synthetic job checks only the two R scripts. The authority job
  fetches the exact Inverts commit/tree graph with `--filter=blob:none`, asserts
  zero local blob objects before and after, removes its remote, sets
  `GIT_NO_LAZY_FETCH=1`, and reads only the committed TSV. Both jobs destroy only
  their exact owned temporary paths on success or failure and publish no
  artifacts.
- **Adversarial review and invalidated drafts:** independent CI/security,
  science, and documentation/register reviews are clean. Review caught and fixed
  an initial counts-only authority check that could accept the wrong years, TOMB
  schema validation that ran before the special-site short circuit, missing
  executable human-disposition mapping, and stale overlap/exclusion/F1 wording.
  The final fixtures mutate one exact year, exercise a TOMB-only special shape,
  assert chronology-first overlap, exact exclusion tokens, total zero-count
  states, response-anchored `FALSE`, and both sides of the review floor. An
  earlier draft whole-bundle RDS verifier is invalidated and absent; repeating
  that derivation is forbidden.
- **Local verification and environment limits:** `Rscript --vanilla
  scripts/test_discharge_feasibility_contract.R`,
  `scripts/test_suite_synthesis.R`, `scripts/test_manifest_compare.R`, and parse
  checks for all three F0 scripts passed. A locally constructed metadata-only
  repository contained commits/trees and zero blobs; with its remote removed and
  `GIT_NO_LAZY_FETCH=1`, `scripts/test_discharge_inverts_authority.R` passed the
  exact commit/tree/ledger/key assertions before the exact temporary directory
  was destroyed. Bundled Python 3.12.13 passed `scripts/test_trusted_publish.py`;
  JavaScript syntax, workflow YAML (`6` jobs), all `30` workflow shell blocks,
  local Markdown links, ledger counts/hash/blob, and `git diff --check` passed.
  Host `test_boot_integrity.R` could not exercise its intended fixture because
  this local R library lacks `shiny`; the literal Ubuntu 24.04 / R 4.5.2
  canonical rebuild remains required CI evidence rather than being weakened or
  represented as a local pass.
- **Cleanup and non-impact:** no discharge API request, credential, capability
  URL, manifest response, observation payload, discharge value, or upstream RDS
  blob was fetched, logged, retained, or committed in this session. No local
  rebuild, generation, promotion, backup, or staging ran; no rebuild lock exists.
  The metadata-only test directory was deleted after its zero-blob receipt.
  Canonical SHA-256 remains cascade
  `47b98e48ebf3891c151588c87691fee63760bdf8b66196dc4e7ffa3d0ae1f3fe`, search
  `a11a072d331afc72fe04aeedfe200bfab28a3122f59dfd556ee78901c0374f0e`, meta
  `00120c52a156fffe49146d952cfc3b871805ce8911869374e51fa2ac5b8d14de`, codebook
  `a79cc754a0d984e8593fdbf84ccde518a6a6416a7bfbbc86d87e9de49a4138c3`, and
  manifest `92b46277d4aa9cee08941855a3693296298c14c74c774d7b5452f93a63441e79`.
- **Publication status/residual risk:** this is a reviewed local candidate; no F0
  PR, CI run, merge, or Pages identity is claimed yet. Hosted-network namespace,
  GitHub partial-clone behavior, exact canonical rebuild reproduction, and Pages
  publication must still pass on the literal candidate head. Discharge support
  remains `UNMEASURED`.
- **Next action:** commit and push this exact F0 candidate, open a guarded PR,
  require every literal-head job to pass, merge only that reviewed head, then
  verify merged-default CI, Pages, and HTTP 200. Publish a separate follow-up
  receipt binding those exact identities before authorizing any F1 inventory.

### 2026-08-05 09:35 MST - Continuous Discharge F0 implementation publication / append-only receipt candidate / [Codex]

- **Classification and current authority:** documentation-only publication
  receipt candidate for the scientific-contract + suite-platform F0
  implementation; Driver impact `NONE`; no app-local change. The implementation
  is published, but F0 is **not yet passed** and F1 remains unauthorized until
  this append-only receipt itself passes review, merges, passes merged-default
  CI, and publishes through Pages with a public HTTP 200 check.
- **Exact reviewed implementation:** PR #59 exact head
  `0a8b71ccb3c5f47c13a1f7f59d73dd2a297e6d5e` passed exact-head run
  `31024370208`. All six jobs succeeded: authority `92368904355`, Seal 1
  `92368904384`, discharge synthetic `92368904417`, Phenology acquisition
  `92368904433`, canonical rebuild `92368904457`, and Seal 2 HOLD
  `92370103528`.
- **Exact merge and default-branch evidence:** only the reviewed head merged as
  `28f00ecef8091a41af58db3f82ef9519ce940ceb`. Merged-master run
  `31024947729` repeated all six successful jobs: rebuild `92370870240`,
  authority `92370870294`, Seal 1 `92370870359`, acquisition `92370870396`,
  discharge synthetic `92370870524`, and Seal 2 HOLD `92372099261`.
- **Pages and public evidence:** Pages run `31024946671` passed build
  `92370871661`, status `92370999666`, and deploy `92370999669` on exact merge
  `28f00ece...`. The public Driver root returned HTTP 200 after deployment.
- **Connect decision:** no Connect deployment was required. The base-to-merge
  comparison was byte-identical for `global.R`, `ui.R`, `server.R`, every
  tracked file under `R/` and `www/`, all 12 manifest-listed runtime files, the
  four generated data artifacts, and the manifest. The F0 files live outside
  the deployed Driver runtime payload.
- **Scientific and acquisition boundary:** no discharge credential, capability
  URL, manifest response, observation table URL, payload, value, token, or
  upstream Inverts RDS blob was accessed, logged, retained, or committed.
  Discharge support remains `UNMEASURED`; publication of implementation code
  supplies no ecological result, effect, prior, vote, app, or Driver signal.
  The frozen `docs/DISCHARGE-FEASIBILITY-SPEC.md`, reducer, CI, tests, and exact
  values-free response ledger are unchanged by this receipt candidate.
- **Non-impact receipt:** canonical SHA-256 remains cascade
  `47b98e48ebf3891c151588c87691fee63760bdf8b66196dc4e7ffa3d0ae1f3fe`, search
  `a11a072d331afc72fe04aeedfe200bfab28a3122f59dfd556ee78901c0374f0e`, meta
  `00120c52a156fffe49146d952cfc3b871805ce8911869374e51fa2ac5b8d14de`, codebook
  `a79cc754a0d984e8593fdbf84ccde518a6a6416a7bfbbc86d87e9de49a4138c3`, and
  manifest `92b46277d4aa9cee08941855a3693296298c14c74c774d7b5452f93a63441e79`.
- **Receipt status and next action:** this entry records implementation
  publication only; the current documentation commit has no PR, run, merge, or
  Pages identity yet. Commit and push this exact append-only receipt, require its
  literal-head CI, merge only that reviewed head, then verify merged-default CI,
  Pages, and public HTTP 200. Only that published receipt may mark F0 passed and
  authorize a separate F1 metadata-inventory branch. F2, observation payloads,
  all metrics/effects, a new app, and every Driver byte change remain forbidden.

### 2026-08-05 10:05 MST - Continuous Discharge F0 receipt published / F1 metadata inventory authorized / [Codex]

- **Classification and authority transition:** scientific-contract +
  suite-platform documentation receipt; Driver impact `NONE`; no app-local
  change. F0 is now **passed**, and its append-only publication receipt is
  published. Current
  authority stops at F1's authenticated, values-free file inventory and the
  explicitly reviewed non-observation schema-metadata allowlist. F2,
  observation-table bytes, support conclusions, metrics, effects, priors, votes,
  apps, rebuilds, and every Driver byte change remain unauthorized. Discharge
  support remains `UNMEASURED`.
- **Exact receipt head:** PR #60 exact head
  `8954c1f8934356c1c1c41706c35cc42680a8b027` passed all six jobs in exact-head
  run `31026452964`: authority `92376064326`, canonical rebuild `92376064382`,
  Seal 1 `92376064421`, Phenology acquisition `92376064426`, discharge
  synthetic `92376064466`, and Seal 2 parity HOLD `92377263455`.
- **Exact merge and default-branch evidence:** only that reviewed head merged as
  `b75996a85809ed0cd8ba89121e0de18e22063cc7`; its parents are exact prior
  `master` `28f00ecef8091a41af58db3f82ef9519ce940ceb` and exact reviewed head
  `8954c1f...`, and its tree is the reviewed-head tree
  `8e7b774da4fc8486fb3c41e790317c61d5af9379`. Merged-master run
  `31027151110` independently passed rebuild `92378424553`, Phenology
  acquisition `92378424569`, discharge synthetic `92378424583`, authority
  `92378424588`, Seal 1 `92378424748`, and Seal 2 parity HOLD `92379479040`.
- **Pages and public evidence:** Pages run `31027144433` passed build
  `92378404954`, status `92378564211`, and deploy `92378564233` on exact merge
  `b75996a...`. The public root returned HTTP 200, and its served
  `docs/index.html` bytes matched the exact merge at SHA-256
  `0187780bc9986530b6ed0d49daf82f52986b9f61a88993f3e52cbe7736b0918b`.
- **Frozen contract and response authority:** the preregistered specification is
  still exact Git blob `643dbaa3489bb8100de691b2de0ead124f842502` / SHA-256
  `831baf97f6558a7d0bccacb401880929ffccd7a6ebf210b8ee70d536db298ac7`.
  The response ledger remains exact Git blob
  `c2aefd1aa7db8b1d7de4bf0551b1c95cba73f7a8` / SHA-256
  `79bb45911ab734ffc64444f248ac17ca42a78005707657fbe16effaef25e5296`,
  with exactly 210 keys at 24 sites and 23 sites having at least six response
  years. The frozen specification's earlier candidate wording is preserved as
  preregistration history; mutable registers carry the current authority.
- **F1-only acquisition boundary:** F1 may authenticate at runtime for exact
  `DP4.00130.001` / `expanded` / `RELEASE-2026`, inventory sanitized site-month
  file identities, and fetch only explicitly registered non-observation
  metadata. It must never follow an observation-table URL, expose or retain a
  token or signed capability, publish a raw manifest response, infer record
  support from availability, or inspect an Inverts RDS blob. Any F1 receipt must
  be independently verified and published before separate F2 authorization.
- **Secret and implementation state:** the Driver repository currently has no
  configured `NEON_TOKEN` repository secret. No API request was attempted and no
  credential was copied from another repository. This F1 branch may therefore
  implement and adversarially test the F1 contract offline only; a protected,
  manually dispatched acquisition remains blocked on a Driver-owned runtime
  secret and a separately reviewed exact implementation merge.
- **Connect and non-impact receipt:** no Connect deployment was required because
  no app/runtime, generated artifact, or manifest byte changed. Canonical
  SHA-256 remains cascade
  `47b98e48ebf3891c151588c87691fee63760bdf8b66196dc4e7ffa3d0ae1f3fe`, search
  `a11a072d331afc72fe04aeedfe200bfab28a3122f59dfd556ee78901c0374f0e`, meta
  `00120c52a156fffe49146d952cfc3b871805ce8911869374e51fa2ac5b8d14de`, codebook
  `a79cc754a0d984e8593fdbf84ccde518a6a6416a7bfbbc86d87e9de49a4138c3`, and
  manifest `92b46277d4aa9cee08941855a3693296298c14c74c774d7b5452f93a63441e79`.
- **Next action:** publish offline F1 producer, independent verifier, synthetic
  adversarial tests, and manual protected workflow as a separately reviewed PR.
  After exact-head and merged-master verification, provision the Driver-owned
  environment secret, dispatch only from the protected exact `master`, delete
  all raw material, and publish only route-free sanitized receipts to a draft
  review PR. F2 remains sealed until that exact receipt independently passes.

### 2026-08-05 11:07 MST - Continuous Discharge F1 offline implementation candidate / no authenticated acquisition / [Codex]

- **Classification and gate boundary:** scientific-contract + suite-platform F1
  implementation candidate; Driver impact `NONE`; no app-local or runtime
  change. Exact F0 authority remains receipt merge
  `b75996a85809ed0cd8ba89121e0de18e22063cc7` / tree
  `8e7b774da4fc8486fb3c41e790317c61d5af9379`. F1 is authorized only for the
  reviewed manifest and non-observation metadata inventory. No authenticated
  F1 acquisition has run; F2, observation bytes, support/effect calculations,
  adapters, priors, votes, apps, and Driver-byte changes remain unauthorized.
  Discharge support remains `UNMEASURED`.
- **Public release-window recheck:** an unauthenticated, release-filtered read of
  the official `DP4.00130.001` product record established that the exact frozen
  24-site roster is present and its `RELEASE-2026` availability spans
  `2016-08` through `2024-09`. Only that safe aggregate was printed; no raw
  response, token, signed route, file manifest, or data byte was retained. The
  authenticated `/data/query` endpoint was not called.
- **Offline implementation:** added a pure producer contract, one isolated
  network acquisition process, an independent stdlib-only verifier, an
  adversarial fixture family, a dedicated empty-network CI job, and a protected
  manual workflow. Exact positional basenames are classified before a URL field
  may be read; observation routes are never retained or followed. Sanitized
  inventories freeze domain/site/month/package and package/file generation
  identities, normalized table-field declarations, validation rules, referenced
  categorical flag codes, and an exact F2 identity-only allowlist. The raw phase
  returns only route-free immutable objects before cleanup and receipt writing.
- **Publication and credential controls:** the manual workflow is designed for
  an exact `master` SHA in environment `discharge-f1`; that environment must be
  configured with reviewer and literal-master protection before dispatch. It
  injects `NEON_TOKEN` into one `python3 -I -S` process, destroys raw state
  before an independent empty-network verifier and second checkout, and may
  push only one direct-child review commit containing exactly four sanitized
  receipt files. CI binds any such family to that direct-child producer and its
  current blobs; it neither uploads artifacts nor creates/merges a PR
  automatically.
- **Adversarial and static validation:** the complete producer/acquisition/
  independent-verifier suite passes on host Python 3.9.6 and bundled Python
  3.12.13, including metadata masquerades with zero download calls, conflicting
  domain/site/month identities, malformed and impossible UTC generations,
  response-window drift, pre-window/provisional packages, flag-schema mutation,
  route/secret canaries, raw-scope cleanup, `0600` staging, and `0644`
  publication. Both workflow YAML files parse; every F1 Bash block and the
  isolated Python wrapper syntax-check; `git diff --check` passes.
- **Non-impact receipt:** no local Driver rebuild, generation, promotion,
  Connect deployment, authenticated query, availability-manifest download,
  observation fetch, or upstream Inverts RDS access occurred. Canonical SHA-256
  remains cascade
  `47b98e48ebf3891c151588c87691fee63760bdf8b66196dc4e7ffa3d0ae1f3fe`, search
  `a11a072d331afc72fe04aeedfe200bfab28a3122f59dfd556ee78901c0374f0e`, meta
  `00120c52a156fffe49146d952cfc3b871805ce8911869374e51fa2ac5b8d14de`, codebook
  `a79cc754a0d984e8593fdbf84ccde518a6a6416a7bfbbc86d87e9de49a4138c3`, and
  manifest `92b46277d4aa9cee08941855a3693296298c14c74c774d7b5452f93a63441e79`.
- **Publication status and next action:** this is a local offline candidate; no
  implementation PR, CI run, merge, Pages identity, environment protection, or
  Driver-owned `NEON_TOKEN` is claimed yet. Commit and publish the exact branch,
  require literal-head and merged-master CI plus Pages, then configure the
  protected master-only environment and its environment-scoped secret before a
  manual F1 dispatch. Any generated receipt still requires its own exact-head,
  independent review, merge, and Pages receipt before F2 can be considered.

### 2026-08-05 12:04 MST - Continuous Discharge F1 implementation published / protected environment configured / token pending / [Codex]

- **Published implementation:** PR #61 exact head
  `bacb1ea4def8dc70b4a1304fc75f4c9dc406bbd2` passed all seven jobs in run
  `31034934400` and merged as
  `c8ebe39f2ff6a45a523a64666caf5e15ce93b278`. Merged-master cascade run
  `31035535292` and Pages run `31035532263` passed. The F1 offline producer,
  exact-basename no-look classifier, all-row schema normalization, independent
  stdlib verifier, adversarial fixtures, empty-network CI, exact-four publisher,
  and direct-child provenance gate are therefore published.
- **GitHub-only repair:** separate workflow-registration run `31035532958`
  rejected `runner.temp` in job-level `env` before any job started. No token,
  API request, raw response, manifest, metadata, or observation byte was touched.
  Focused repair PR #62 exact head
  `ce85c7c8bdaae490f99a38621dcafeb25ff05c1a` moved the four runner-owned paths
  into a bounded early `GITHUB_ENV` initializer, passed all seven jobs in run
  `31035951191`, and merged as
  `f16ab3ec06659c82a50c32276d0538365e20ef02`.
- **Final publication evidence:** exact final merged-master run `31036991024`
  passed all seven cascade/Discharge/Phenology jobs. Pages run `31036988796`
  passed build, report, and deploy. The public root returned HTTP success and
  matched `f16ab3ec...:docs/index.html` at SHA-256
  `0187780bc9986530b6ed0d49daf82f52986b9f61a88993f3e52cbe7736b0918b`.
- **Protected environment state:** environment `discharge-f1` exists and requires
  reviewer `tgilbert14`; administrator bypass is disabled; deployment is limited
  to the literal `master` branch. Repository Actions defaults remain read-only.
  Within the F1 workflow, only its reviewed publish job requests
  `contents: write` for a unique review branch; the separate allowlisted refresh
  publisher retains its existing scoped write permission. The repository and
  environment contain no secrets, so there is no same-name fallback
  `NEON_TOKEN`.
- **Current boundary and next action:** no authenticated F1 acquisition has run,
  no Driver/app/runtime/generated byte changed, no Connect deployment was needed,
  discharge support remains `UNMEASURED`, and F2 remains unauthorized. Add a
  Driver-owned `NEON_TOKEN` only as an environment secret in `discharge-f1`, then
  dispatch the manual workflow from the exact current `master` with the frozen
  F1 confirmation. Review and merge only its route-free exact-four receipt
  branch; do not authorize F2 from availability alone.

### 2026-08-06 08:17 MST - cover-label policy and companion-publication reconciliation / Codex

- **Classification and policy:** documentation/governance plus companion UI
  publication; Driver impact `NONE`. Exact policy source
  `3889a16dc8cbd5d772650b347988ba293435a640`, direct child of
  `f0fcfc4c9582d4e12448c1be4d6145c3fb1d43c7`, changes only the suite learning
  loop, revamp plan, and playbook. It retires ornamental cover-visible art
  disclaimers, not meaningful alt text, durable provenance, accessibility, or
  scientific claim limits.
- **Publication state:** Small Mammal PR #92 `c1b667b6` -> `fa982438`
  (head/main/Pages/production `31067930858` / `31068784690` / `31068784339` /
  `31068784703`); Vegetation PR #15 `343e072a` -> `fa083293`
  (`31068003862` / `31069040690` / `31069039945`; the central signed-in suite
  receipt binds Connect content `019ee110-8fd3-abae-aee3-02ea8e4274c8` to exact
  `fa083293` under R 4.5.2 / 91 packages, followed by live science/responsive QA);
  Phenology PR #11
  `36e6725e` -> `c704a377` (`31066206050` / `31066622018` / `31066621547` /
  `31066622073`); Plant Diversity PR #17 `f8038f66` -> `7fa45bbe`
  (`31066213366` / `31066454741` / `31066453987` / `31066454742`); Mosquito PR
  #11 `105a7dba` -> `fdb9aa1a` (`31067295881` / `31069571068` /
  `31069570315` / `31069571090`; the central signed-in suite receipt binds
  Connect content `019ef0b1-0099-c999-1edc-4d47826044cc` to exact `fdb9aa1a`
  under R 4.5.2 / 91 packages, followed by live science/responsive QA); Inverts
  PR #9 `21bc350b` ->
  `98c44ec4` (exact-head `31069906944`, Pages `31070821235`, production
  `31070821791`, production identity
  `sha256:eb247cf7ad9f534c3696623604b60277181e1471ae660e9982786a167dd540ca`).
  Breeding Birds PR #5 `a7b954a5` -> `bb18be35` passed exact-head/default
  validation `31108947955` / `31110952060`, recovery Pages `31113290899`, and
  exact production smoke `31110952345` attempt 2. All listed terminal release
  runs are success; the superseded Birds infrastructure failures are classified
  separately below.
- **Final nine-app public QA:** a fresh Playwright 1.55.1 / headless-Chrome sweep
  completed at 2026-08-06 08:06 MST against every registered companion's public
  production surfaces. All 27 Pages cases (1440 x 900, 390 x 844, and 320 x 720
  for each app) and all nine Connect desktop cases (1440 x 900) rendered without
  a host or Shiny output error, broken image, root overflow, visible retired
  disclaimer, or visible `figcaption`; every cover retained a visible control at
  least 44 CSS pixels high. All eight artistic covers retained meaningful image
  alternatives, and Water remained the confirmed no-art/no-op cover.
- **Ground lifecycle/docs closeout:** cover PR #19 `746f909a` -> `1be09b7b`
  passed `31068718372` / `31069632109` / `31069631437` / `31069632097`.
  Lifecycle PR #20 source `76459ec4` produced reviewed artifact `8955558168`
  (digest
  `sha256:65cf82b845ca1a47507d952ed7d1b69b0330ee3f8de59eaf6fcdaaf8da3fcfe4`)
  in run `31070700866`; that source run deliberately ended red at the expected
  pre-promotion generated-byte mismatch gate. Promoted head `832991e2` and merge
  `a5d3e0ef` then passed exact-head `31071059592`, main `31071173398`, Pages
  `31071172870`, and production `31071173390`. Docs PR #21 `fcd01c85` -> current default/deployed
  `0594cfa489333a824e2fb1f3dd78196c5c1fce57`; exact-head `31071704436` /
  artifact `8955904506`, main `31071862375`, Pages `31071861854`, production
  `31071862357`, and Connect #76 /
  `019fd55e-6e87-e75f-6232-8905aad702fc` passed. Science/data authority remains
  `a615d6c`; cover, lifecycle runtime, and docs/default authority remain distinct.
- **Water inspected no-op:** Water already had no visible cover-art disclaimer.
  PR #17 head `1c1031cf` -> merge `7feb49ee` pins only the manifest-producing
  `bslib@0.10.0` closure; exact workflow `31067098412`, Pages `31068098866`, and
  production `31068099200` passed. Science/data/runtime authority stays
  `ee95af3`, governance stays `9e2946ca`, and no cover/app/runtime/data/science/
  Driver byte changed.
- **Breeding Birds terminal release:** scientific/runtime authority stays
  `97c3e4c` and prior docs/default authority stays `07c852c`; the exact cover and
  current default publication chain begins at source
  `44e7cf928b32e75e4089ea5dc6497ae4e402867b`. Authenticated refresh
  `31067221525` produced validated artifact `8960794005` (digest
  `sha256:c46ece7f868c489c4c9f9ee00f8dbfbcc12be4fbabcf080173150dd21ff7e4fa`)
  and direct-child candidate/PR #5 head
  `a7b954a5de4ac20494f9270a355ee8d268a596dc`. Exact-head CI `31108947955`
  passed; the exact candidate merged as current default
  `bb18be3526fd91ac90239bab393c86b83ad3ec78`; default CI `31110952060`
  passed all scientific, manifest, deterministic-byte, offline-source, and
  real-bundle Shiny gates. Release identity is
  `sha256:043aa41d80a5b714b76e0d9bdc035fa636dc87a17200321695b9d9db706502cc`.
  Connect #47 / history `019fd779-48d4-3ca1-31f5-e016c02ef2c1` published exact
  `bb18be35` under R 4.5.2 / 91 packages via request
  `2c597a29-cd83-4f7d-8f41-51fc496e6f3a`. Pages recovery run `31113290899`
  then published the same exact release, and production run `31110952345`
  attempt 2 verified exact Pages/Connect parity.
- **Birds Pages incident boundary:** initial Pages run `31110949642` attempts 1
  and 2 each built and accepted an exact artifact, then the GitHub Pages backend
  remained `deployment_in_progress` for 600 seconds and timed out. Production
  run `31110952345` attempt 1 therefore failed only its exact Pages-release poll;
  Connect was already exact and healthy. A fresh Pages build request from
  unchanged exact `bb18be35` created `31113290899`, whose deploy job
  `92656395730` succeeded after 7m24s; production attempt 2 passed immediately.
  No repository, app, science, data, manifest, or release byte was changed to
  recover the infrastructure publication.
- **Authority separation:** Small science/data stays `c4c46fce`; Vegetation
  `d566b30`; Phenology `7d0f29f`; Plant Diversity source-data `a060ee6` and
  science/runtime `8fc0824`; Mosquito `935420e`; Inverts `ff23e994`. The new
  merges above own cover/default/publication state only to the exact scope proved
  by their app-local receipts.
- **Workspace warning:** the ten publish-intended worktrees were clean at the
  bounded suite sweep, but they are handoff snapshots rather than current-default
  authority after merge. Fourteen historical parallel worktrees still contain
  retired badge markup or copy and are not publication sources. Do not branch,
  publish, or infer deployment from those stale trees; fetch the exact remote
  default into a fresh worktree before future changes. No live pre-PR exception
  remains.
- **Driver non-impact and publication boundary:** canonical SHA-256 remains
  cascade `47b98e48ebf3891c151588c87691fee63760bdf8b66196dc4e7ffa3d0ae1f3fe`,
  search `a11a072d331afc72fe04aeedfe200bfab28a3122f59dfd556ee78901c0374f0e`,
  meta `00120c52a156fffe49146d952cfc3b871805ce8911869374e51fa2ac5b8d14de`,
  codebook `a79cc754a0d984e8593fdbf84ccde518a6a6416a7bfbbc86d87e9de49a4138c3`,
  and manifest `92b46277d4aa9cee08941855a3693296298c14c74c774d7b5452f93a63441e79`.
  No scientific Driver rebuild is required. Publish this exact documentation/
  default head through review, and require Driver CI, Pages, Connect, and public
  verification for the governance receipt.

### 2026-08-06 17:05 MST - Driver context publication receipt / [Codex]

- **Governance scope:** PR #64 (`44acb7a8088515023a6b4873c712206dffa69c79`) merged
  normally as `1eb361f8eb5ba87f3f332a91b31fb7f36c35c63c`. The change is limited to
  the four Driver Markdown handoff/context files listed above; canonical cascade,
  search, meta, codebook, and manifest SHA-256 values remain unchanged.
- **Exact post-merge CI:** `31116430000` attempt 3 completed successfully at
  `2026-08-07T00:00:06Z`; the recovered Seal-1 job was `92725619087` and its
  dependent Seal-2 parity job was `92725879418`. Every scientific, rebuild,
  offline, and parity job passed. Attempts 1 and 2 are retained as infrastructure
  evidence only: hosted-runner action-download service failures during the GitHub
  Actions outage, with no project-step failure.
- **Exact post-merge Pages:** `31116427918` attempt 3 completed successfully at
  `2026-08-06T23:57:17Z`; deploy job `92725623059` published the exact merged
  default head. The earlier attempts failed only during hosted action-download
  setup while GitHub Actions/Pages were degraded; the build and report jobs were
  green.
- **Connect publication:** Driver Connect deployment #123 remains exact at
  content `019ee1cf-a484-44eb-a181-cd495df24b3b`, history
  `019fd7b5-aa8e-ad8e-1811-420dc7259d01`, commit
  `1eb361f8eb5ba87f3f332a91b31fb7f36c35c63c`, and publish request
  `77a5f775-ff95-4a85-9b90-4f36a1e3937b` (R 4.5.2 / 73 packages).
- **Public verification:** the live Driver Pages root returned the updated
  Response Atlas context with no host/Shiny error, root overflow, retired cover
  disclaimer, or visible `figcaption`; Connect remained exact and healthy.
- **Closeout:** all nine registered companion Pages/Connect surfaces have passed
  the final responsive/accessibility sweep. This receipt closes the suite-wide
  cover-disclaimer removal and publication pass; no app science, data, runtime,
  or Driver canonical artifact bytes were changed.

### 2026-08-07 09:41 MST - Driver cover redesign (living-poster hub) / [Claude]

- **Scope:** cover-only. `docs/index.html` rewritten in the suite's living-poster
  language; four new art assets added under `docs/assets/` (`cascade-living-poster.png`
  1672x941, `.webp` 1672w + 840w, `cascade-og.png` 1200x630) and the retired
  `response-atlas-social.png` removed (og/twitter meta now point at `cascade-og.png`).
  `docs/` is in `.rscignore` and outside the manifest allowlist, so the Connect
  deploy bundle and the five canonical Driver artifacts are untouched.
- **Driver implication: NONE.** Canonical SHA-256 verified unchanged this session:
  cascade `47b98e48...`, search `a11a072d...`, meta `00120c52...` (matches the
  2026-08-06 receipt). No rebuild run, no science/data/runtime byte changed.
- **What changed and why:** the 2026-08-06 suite pass left the hub as the only
  cover still in the old constellation style while all nine companions moved to
  the split-hero living-poster language and route here via "Whole suite: Driver
  Cascade". The new cover conforms to the extracted suite token spec (system
  Iowan/Palatino serif two-line question headline with one teal accent line,
  poster-grid with art bleed + gradient weld, feTurbulence film grain, single
  52px pill CTA, cream `#f3e8cb` honesty footer, zero JavaScript) while keeping
  the hub's unique jobs: a 3x3 explorer grid wearing each companion's accent hex
  with its cover question, the four canonical layer hues, the 9/46/open/4 stats,
  and every governed caveat (short chain caveat stays in the hero lead; the full
  mediation/causation sentence moved to the layers band; "How it stays honest"
  body preserved verbatim in the footer disclosure). Kicker now says
  "Driver Cascade · NEON Response Atlas" so arrivals from companion headers can
  confirm they landed at the hub.
- **Art provenance:** hero art generated via Higgsfield (Recraft V4.1 explorations,
  then nano-banana image-referenced variants of the owner-picked Sonoran monsoon
  scene, bytedance 2k upscale), graded to the suite palette; decorative
  illustration only — depicts no data. Owner picked the base scene mid-session;
  a palette-muting regrade was generated and REJECTED in favor of the owner's pick.
- **Test process + evidence:** local Playwright (bundled Chromium) shots at
  1440x900 / 1920x1080 / 800x1000 / 390x844 / 320x720: no horizontal overflow at
  any width (scrollWidth == innerWidth), h1 exactly two lines everywhere, art-first
  stacking below 960px. Five-agent adversarial review (suite-kinship, a11y/QA,
  honesty-preservation, links, code) ran against the draft; both blockers and all
  "important" findings fixed (two-line headline, compact lead, 3x3 grid, two-column
  layers band, 700-960px grid overflow, art overhang occlusion, svh->vh fallbacks,
  footer CTA contrast #a04a38 = 4.9:1, causation clause restored, GitHub link
  relabeled). Consciously rejected: recoloring the four canonical layer hues
  (must stay in sync with the deployed app) and rewriting companions' quoted
  cover questions (provenance wins). All 14 outbound links returned 200 at check
  time. A11y bar: 44px controls, skip link, aria-label'd h1 over the span/em
  split, reduced-motion/contrast/forced-colors blocks, meaningful alt text, no
  figcaption, no cover-art disclaimer.
- **Residual risk:** `assets/cascade-og.png` 404s on live Pages until this branch
  merges to `master` (assets ship in the same commit as the HTML, so the deploy is
  atomic). The suite-jump naming fix is one-sided: companion headers still label
  the hub "Driver Cascade"; the hub kicker now carries both names.
- **Next action:** review + merge PR from `claude/cascade-driver-cover-design-norhf2`
  to `master`, then re-curl the live og:image URL and re-run the responsive QA
  sweep against the deployed Pages root.

### 2026-08-07 11:55 MST - Driver cover: card skins + wording pass / [Claude]

- **Scope:** cover-only follow-up on the same branch/PR (#66). (1) The nine
  explorer cards now wear their own apps' published cover art as dimmed
  "skins" (new `docs/assets/covers/*.webp`, eight 640x360 thumbs ~290KB total,
  recompressed from the siblings' live Pages assets; lazy-loaded, `alt=""`,
  per-card `--pos` focal points, hover/focus brighten+zoom; Water Chemistry has
  no cover art by design, so it carries a CSS droplet pattern in its accent).
  (2) A cringe/AI-wording editorial pass: warm-start note and hero lead
  de-jargoned ("co-displayed" removed), meta/og/twitter descriptions now lead
  with the cover question instead of methods-abstract triads, layers h2 reads
  "Weather and living records", and the seamed causation sentence was split
  back into the two original governed sentences (both verbatim; no caveat
  weakened). Water card tagline is now "What's in the water?" (hub-authored;
  its cover has no question to quote).
- **Review evidence:** copy pass and card-skin critique ran as two independent
  agents. Adopted: per-card `--dim` hook (Plant Diversity .62 — fixes a real
  WCAG AA fail measured ~4.0:1 over its cream art, worst on :focus-visible),
  hover brighten capped at .88, text-shadow on card name/ask, Phenology/Mammals
  focal retunes. Verified post-fix: no horizontal overflow at 320/390/800/1440/
  1920, h1 two lines everywhere, all eight lazy skins load on real scroll at
  390px (a blank card in one fullPage capture was a Playwright lazy-decode
  race, not a page bug).
- **Driver implication: NONE** (no data/runtime/manifest byte changed).
- **Next action:** merge PR #66, then re-check live Pages root, og:image, and
  the nine card skins over the deployed assets.

### 2026-08-07 13:55 MST - hub Water card + suite register addendum / [Claude]

- **Scope:** cover/docs-only follow-up on a fresh `claude/cascade-driver-cover-design-norhf2`
  restarted from merged master `bb56bd35`. The hub's Water Chemistry card now
  wears the real art from the new Water living-poster cover (sibling repo PR #18,
  built this session with the same token spec and art pipeline); the CSS droplet
  placeholder is removed and `docs/assets/covers/water-chemistry.webp` added.
  The card's "What's in the water?" tagline is now the companion cover's actual
  headline — provenance aligned.
- **Learning loop:** dated 2026-08-07 hub + Water cover addendum added to
  `docs/NEON-SUITE-LEARNING-LOOP.md` (register supersession for the two surfaces,
  thumb-refresh coupling, ten-of-ten living-poster closure, naming-drift note);
  coupling lesson appended to `.claude/agents/LESSONS.md`.
- **Driver implication: NONE** (no data/runtime/manifest byte changed).
- **Next action:** after Water PR #18 merges, pin its merge SHA in the register
  addendum on this branch, merge this PR to master, and verify both live Pages.

### 2026-08-09 14:20 MST - Mosquito effort-schema adoption (source pass) / [Claude]

- **Incident:** the scheduled refresh `31298345511` (2026-08-09 06:11 UTC, head
  `0f61ee63`) failed in `rebuild` with `ABBY mosquito effort table lacks required
  field(s): trap_nights`. `validate-artifacts` and `publish` skipped, so no
  artifact byte was written. Canonical SHA-256 verified still cascade
  `47b98e48...`, search `a11a072d...`, meta `00120c52...`; hub Pages and the
  Connect app both returned 200 on the last good family. The cover release
  (`bb56bd35` / `0f61ee63`) is not implicated: `docs/` is outside the build
  surface and the same code reproduced exactly in every PR run.
- **Root cause (upstream, not ABBY-specific):** the Mosquito release merged as
  `fdb9aa1` on 2026-08-05 rebuilt every site bundle under
  `R/mos_bundle_contract.R`, whose `effort_week` emits `effort_days`,
  `opportunities`, and `zero_catches` — no `trap_nights`. The Driver required
  `c("year", "trap_nights")`, so it stopped at the first site alphabetically.
  Timeline fits exactly: Driver refresh 2026-08-02 succeeded on the old bundles,
  the mosquito release merged 08-05, the 08-09 refresh failed.
- **Semantics (this is not a rename):** old
  `trap_nights = ifelse(trapHours > 0, trapHours/24, 0)` summed over every trap
  row; new `effort_days = ifelse(valid_effort, trapHours/24, 0)` summed over
  `valid` rows only, where `valid_effort = occurred & duration_ok & identity_ok`.
  Same unit, QC-screened population. The refreshed denominator can only shrink,
  so `mosq_activity` can only rise, on site-years that contained unusable
  deployments. Mosquito rows are descriptive context and enter no pooled vote, so
  no inferential claim changes.
- **Change in this pass (source only):** `R/source_adapters.R` gains
  `cascade_mosq_effort_field()` (prefers `effort_days`, falls back to
  `trap_nights`, fails closed when neither exists, and refuses a bundle set that
  mixes bases) plus `cascade_mosq_effort_note()`, which appends the QC-screened
  sentence to the published `mosq_trap_nights` codebook entry only when the build
  actually read `effort_days`. `scripts/build_cascade.R` resolves the field and
  uses the note. `scripts/test_helpers.R` resolves the same two names literally
  in the independent recomputation so that check stays independent of the build
  helper. New report-only `scripts/report_mosq_effort_delta.R` prints moved
  mosquito site-years; `refresh-data.yml` gains a `publish` dispatch input
  (default true) that can only narrow publication, and a step that writes the
  delta report to the job summary before staging.
- **Observed CI state (run `31318332872`, head `c838b9e4`):** `rebuild-contracts`
  failed at the FIRST step, `Validate committed snapshot and extract immutable
  source lock`, with `Error: cascade.rds build-logic lineage differs from the
  running source; run scripts/rebuild_all.R.` That is `global.R`'s boot-integrity
  guard comparing the artifact's recorded `build_script_md5` /
  `source_adapters_md5` against the running files; it fires on `source("global.R")`
  long before the `git diff --exit-code` byte gate is reached. An earlier draft of
  this entry predicted the byte gate — that was wrong about WHERE, right about WHY.
  Every later step (sibling fetch, rebuild, byte gate, manifest compare) skipped,
  so this run produced no evidence about whether values move; that evidence only
  exists after a regeneration. No artifact-family change can be inferred from it.
- **Blocked here:** this container has no R, so the artifact family could not be
  regenerated and the value deltas could not be measured locally. Regeneration
  must use the supported entry point (`Rscript --vanilla scripts/rebuild_all.R`)
  with the seven sibling clones present.
- **Hard blocker:** the boot guard is fail-closed by design and there is no
  source-only way past it; the artifact family must be regenerated by the
  supported entry point. That cannot happen in the agent container (no R), and
  building it in an unpinned environment would violate the R 4.5.2 / Haswell /
  one-thread / 2026-07-15-snapshot runtime contract and produce artifacts that
  could not reproduce deterministically. Do not attempt regeneration off-contract.
- **Next action:** run `scripts/rebuild_all.R` on a machine with the pinned R
  4.5.2 toolchain, confirm only the two build-code hashes moved under pinned
  siblings, commit the regenerated family as a direct child of this source head,
  and merge. Then dispatch `refresh-data.yml` with `publish=false` to read the
  mosquito delta report against fresh siblings before any scheduled publication.

### 2026-08-09 15:40 MST - Regenerated artifact family (promotion) / [Claude]

- **Regeneration environment:** the agent container turned out to be the same
  platform as CI (Ubuntu 24.04.4 noble, x86_64), so the pinned toolchain was
  reproduced rather than approximated: R 4.5.2 from Posit r-builds, OpenBLAS
  0.3.26 with `OPENBLAS_CORETYPE=Haswell` and one thread, `TZ=UTC`, and the
  package closure installed with pak from the canonical snapshot
  `https://packagemanager.posit.co/cran/__linux__/noble/2026-07-15`
  (bslib 0.11.0, plotly 4.12.0, dplyr 1.2.1, 73 manifest packages). Siblings were
  cloned detached at the seven commits recorded in the artifact's own source lock
  and each SHA verified. Entry point was the supported
  `Rscript --vanilla scripts/rebuild_all.R`; all 9/9 stages passed and promoted.
- **Two manifest-policy stops hit and fixed correctly, not bypassed:** plain
  `install.packages()` records no `Remote*` fields, so `Repository: RSPM` without
  `RemoteRepos` tripped `RSPM provenance is not the canonical pinned snapshot: DT`
  — fixed by installing the closure with pak, exactly as CI's
  `setup-r-dependencies` does. A versioned pak spec (`plotly@4.12.0`) then wrote
  `RemoteEtag`/`RemotePackaged`, tripping `unexpected package provenance
  field(s)`; since the pinned snapshot already serves 4.12.0, the redundant
  version pin was dropped and plotly reinstalled clean. No policy was relaxed.
- **What actually moved (prediction was WRONG about scope, right about values):**
  an earlier entry predicted only `cascade_meta.rds` would change. In fact
  `cascade.rds`, `search_index.rds`, `cascade_meta.rds`, and `manifest.json` all
  changed, because the build-code lineage is embedded in `cascade.rds$meta` and
  propagates. Component-level comparison against the committed baseline shows
  **every scientific component byte-identical**: `annual` (510 x 54), `pooled`
  (12 x 20), `priors`, `signals`, `codebook` (52 x 7), `site_meta` (46 x 24),
  `suite_links` (552 x 33). Only `meta` differs, in exactly three entries:
  `build_script_md5` `76ebf785...` -> `74f9c9e0...`, `source_adapters_md5`
  `c6d129ba...` -> `e05f7dbc...`, and the `local_build_inputs` inventory row
  carrying those same two hashes (the other four input hashes unchanged). In
  `search_index.rds` only `source_bundle_md5` differs (the digest of
  `cascade.rds`); `links`, `link_catalog`, `site_strength`, `prior_pooled`,
  every version/note field, `built`, `n_sites`, and `n_links` are identical.
  `data/neon-cascade-codebook.csv` is byte-identical, which independently
  confirms `cascade_mosq_effort_note()` returned the base sentence because the
  pinned mosquito bundle still publishes `trap_nights`.
- **New canonical SHA-256:** cascade
  `b398d41a653ea878145c217bad8d01b029ef05bc0f9d327164d636870c873799`, search
  `64da05fa7e30ca6d77c4734ff0a76ad599bd45692370d3570e9962e1537dc8cb`, meta
  `1e3a55d4a787c6ef104914b7d8443d138ed77d5e77ace80f538423357b710051`, codebook
  unchanged at `a79cc754a0d984e8593fdbf84ccde518a6a6416a7bfbbc86d87e9de49a4138c3`.
- **Local gates green before push:** `global.R` boots (the exact guard that failed
  CI run `31318332872`), plus `workflow_guard.R self-test`, `test_helpers.R`,
  `test_suite_synthesis.R`, `verify_manifest.R`, and `test_manifest_compare.R`.
  Mosquito contract tests passed at 416 site-years including
  `mosquito index matches effort-calendar source recomputation`, so the adapter's
  `trap_nights` fallback is proved against the pinned bundles.
- **Still unproved here:** no fresh-sibling build was run, so the `effort_days`
  path and the size of the mosquito value deltas remain unmeasured. That evidence
  comes only from a `publish=false` dry run after merge.
- **Next action:** confirm exact-head CI green on the promoted head, merge, then
  dispatch `refresh-data.yml` with `publish=false` and read the delta report
  before any scheduled run publishes.

### 2026-08-09 16:05 MST - Canonical-family re-registration / [Claude]

- **Why more changed than the artifacts:** promoting a new artifact family is not
  finished when the four data files are committed. Five LIVE gates and three LIVE
  spec tables pin the canonical SHA-256 set, and CI run `31320826587` failed
  `phenology-v2-seal1-synthetic` and `discharge-feasibility-f1-offline` on exactly
  that tripwire (`[FAIL] registered generated-artifact baseline`) while
  `rebuild-contracts` failed its own inline `sha256sum` assertions. This is the
  design working: an artifact family cannot move without a conscious
  re-registration.
- **Re-registered (old -> new):** cascade `47b98e48` -> `b398d41a`, search
  `a11a072d` -> `64da05fa`, meta `00120c52` -> `1e3a55d4`, manifest `92b46277` ->
  `9af0d211`; codebook stays `a79cc754` (unchanged, as expected). Updated in
  `.github/workflows/ci.yml`, `.github/workflows/discharge-f1-inventory.yml`,
  `scripts/test_phenology_adapter_v2.R`, `scripts/discharge_f1_contract.py`,
  `scripts/verify_discharge_f1_inventory.py`, `docs/DISCHARGE-FEASIBILITY-SPEC.md`,
  `docs/PHENOLOGY-V2-ADAPTER-SPEC.md`, and `docs/DRIVER-V2-SYNTHESIS.md`.
- **Second-order authority chain:** editing `DISCHARGE-FEASIBILITY-SPEC.md` changed
  the spec's own registered identity, so `test_discharge_f1_contract.py` then failed
  `spec_authority_mismatch`. Its `SPEC_SHA256` `831baf97...` -> `9a007397...` and
  `SPEC_BLOB` `643dbaa3...` -> `97df24d0...` were re-registered in the same three
  discharge files. Expect this chain on any future spec-table edit.
- **Deliberately NOT touched:** dated receipts in this handoff (35 historical
  references to the old hashes remain, because rewriting a dated receipt would
  falsify the record), and `prototypes/site-explorer/*`, which is outside the build
  surface and whose recorded hash documents the artifact it was DERIVED FROM.
- **Local gate sweep, all green on this head:** `global.R` boot integrity,
  `test_helpers.R`, `test_suite_synthesis.R`, `verify_manifest.R`,
  `test_manifest_compare.R`, `test_phenology_adapter_v2.R`,
  `test_discharge_f1_contract.py`, `test_discharge_feasibility_contract.R`,
  `test_trusted_publish.py`, `workflow_guard.R self-test`, `git diff --check`.
  (`test_discharge_inverts_authority.R` and `verify_discharge_f1_inventory.py`
  require CI-supplied path arguments and were not runnable standalone here.)
- **Next action:** confirm exact-head CI green, merge, then dispatch
  `refresh-data.yml` with `publish=false` to read the mosquito delta report.

### 2026-08-09 16:40 MST - Container regeneration REVERTED (not byte-compatible) / [Claude]

- **Reverted:** the regenerated family (`467a400`) and the canonical
  re-registration (`0e4a3f9`) are backed out. `data/`, `manifest.json`, the five
  gate registries, and the three spec tables are restored to the master values
  (cascade `47b98e48...`, manifest `92b46277...`). Only the source change and
  documentation remain on this branch. Treat the hashes announced in the
  2026-08-09 15:40 and 16:05 entries above as WITHDRAWN — they were produced by a
  non-conforming builder and must not be registered anywhere.
- **Why: the agent container is content-correct but NOT byte-compatible.** CI run
  `31321196779` reached the byte gate and reported all three RDS differing while
  `data/neon-cascade-codebook.csv` (plain text) matched exactly — the signature of
  a serialization difference rather than a content difference. The decisive test
  then settled it: a clean worktree at unmodified master `0f61ee63`, rebuilt in
  this container with the same pinned siblings, FAILED to reproduce master's own
  committed artifacts. So the delta is environmental and pre-existing, not caused
  by the mosquito change.
- **Exact character of the delta:** `readRDS` comparison of the CI-built
  `cascade.rds` against this container's rebuild of identical code returns
  `identical content: TRUE`, with sizes 110113 (CI) vs 110122 (container) — a
  9-byte compressed-stream difference on byte-identical content. `saveRDS` is
  called with default compression (`scripts/build_cascade.R:1250`); sweeping
  gzip/xz/bzip2 at levels 1-9 reproduced neither CI's size nor its bytes, so this
  is a zlib/runtime-level difference in the deflate stream that cannot be dialed
  in from R. Ubuntu 24.04.4 + Posit R 4.5.2 + the pinned RSPM closure is close
  enough to compute identical results and pass every content contract, but not to
  emit identical bytes.
- **What IS proved and should be kept:** the adapter change is correct. Under the
  pinned siblings the full contract suite passed in this container, including
  `mosquito index matches effort-calendar source recomputation` at 416 site-years
  and `mosquito effort-only zero-catch years remain explicit zeroes`, and the
  codebook regenerated byte-identical, confirming `cascade_mosq_effort_note()`
  held the base sentence on the `trap_nights` path. Content-level equivalence of
  every scientific component was also confirmed. Those are content facts and do
  not depend on the byte environment.
- **Design gap to decide on (owner):** a build-code change necessarily changes the
  recorded lineage, so `rebuild-contracts` cannot go green on a source-only head;
  the artifacts must be regenerated by a byte-conforming builder, and the eight
  registries then re-registered to whatever that builder produced. This repository
  currently has no in-CI path that produces and commits such a family from a PR
  branch (`refresh-data.yml` builds on `ubuntu-24.04` and would be byte-correct,
  but its gate and publisher are restricted to `master`). Options: (a) regenerate
  on the owner's pinned machine and commit the family plus the registry updates as
  a direct child of this head; (b) merge this source change with
  `rebuild-contracts` knowingly red, then run `refresh-data.yml` on master to
  produce a conforming family, and follow it immediately with the registry update;
  (c) add a PR-scoped regeneration workflow that uploads a CI-built family for
  promotion. (a) is the documented entry point; (c) is the durable fix.
- **Next action:** owner decision on the above. The weekly refresh stays red until
  a conforming family lands. No live surface is affected meanwhile.

### 2026-08-09 17:10 MST - PR-scoped regeneration workflow (durable fix) / [Claude]

- **Closes the design gap** recorded in the 16:40 entry: a build-code change
  rewrites the recorded lineage, so `rebuild-contracts` can never go green on a
  source-only head, and this repository had no in-CI way to obtain a
  byte-conforming family from a PR branch. New
  `.github/workflows/regenerate-artifacts.yml` runs on `workflow_dispatch` from
  any branch, rebuilds on the same runtime as `rebuild-contracts`
  (`ubuntu-24.04`, R 4.5.2, identical dependency pins and action SHAs, OpenBLAS
  Haswell / one thread), and uploads the four data artifacts plus `manifest.json`
  and a SHA-256 receipt for reviewed promotion.
- **Safety shape:** `permissions: contents: read`, `persist-credentials: false`,
  no commit/push/deploy step; the family leaves only as a workflow artifact and
  promotion stays a reviewed step. It omits exactly two things from
  `rebuild-contracts` — the `source("global.R")` boot guard (which fails by
  design on the head being regenerated; that failure is the workflow's reason to
  exist) and the byte-reproduction gate (bytes are expected to move). Every other
  contract still runs inside `rebuild_all.R`, which stays fail-closed.
- **`siblings` input:** `pinned` (default) rebuilds against the recorded source
  lock, so values must not move and only lineage changes — the correct mode for
  promoting this PR. `current` fetches each sibling default branch and is the
  mode that will exercise the mosquito `effort_days` path.
- **Next action:** dispatch it on `claude/mosq-effort-schema-adopt` with
  `siblings=pinned`, promote the uploaded family, re-register the eight canonical
  registries from the receipt, confirm exact-head CI, merge; then dispatch with
  `siblings=current` (or `refresh-data.yml` with `publish=false`) to read the
  mosquito deltas before publication.

### 2026-08-09 17:45 MST - CI-built family promoted / [Claude]

- **Path taken:** the durable fix first. `regenerate-artifacts.yml` landed on
  master via PR #69 (7/7 green, no build input, no artifact touched), was
  dispatched against this branch at `ba0b705` with `siblings=pinned`, and run
  `31323917044` succeeded. Its uploaded family was downloaded, verified against
  the run's own SHA-256 receipt (5/5 OK), and promoted here. These bytes come
  from the CI runner itself, so they satisfy the byte contract that the agent
  container could not.
- **Values did not move, independently reproduced.** Component comparison of the
  CI-built `cascade.rds` against the committed baseline repeats the earlier local
  finding exactly: `annual`, `codebook`, `pooled`, `priors`, `signals`,
  `site_meta`, and `suite_links` all identical; `meta` differs only in
  `build_script_md5`, `source_adapters_md5`, and the `local_build_inputs` row
  carrying them; `search_index.rds` differs only in `source_bundle_md5`. The
  codebook stayed byte-identical at `a79cc754...`, confirming again that
  `cascade_mosq_effort_note()` held the base sentence on the `trap_nights` path.
- **New canonical SHA-256 (CI-built, authoritative):** cascade
  `e2a1fb39f67940b7ab9e8267406745b95ec36537880e2a496f924449ba201f3e`, search
  `dc354b115502d071b0e34fede06b4fa3be3b07abe4d305a4895f3a8aeae8096c`, meta
  `0cf51b0222d4a01fb07591d7675cdd5b148d63697087809347c3b9eafa05425b`, codebook
  unchanged `a79cc754a0d984e8593fdbf84ccde518a6a6416a7bfbbc86d87e9de49a4138c3`,
  manifest `e9128a76cf63c06ae517bfc30b2b3ec667992be1ead805d74a521d02c5f201e9`.
  Re-registered across all eight live registries; the spec authority chain moved
  to `SPEC_SHA256` `04666026...` / `SPEC_BLOB` `b7751e97...`.
- **Local sweep green on this head:** boot integrity, `test_helpers.R`,
  `test_suite_synthesis.R`, `verify_manifest.R`, `test_manifest_compare.R`,
  `test_phenology_adapter_v2.R`, `test_discharge_f1_contract.py`,
  `test_discharge_feasibility_contract.R`, `test_trusted_publish.py`,
  `git diff --check`.
- **Next action:** confirm exact-head CI green and merge; then dispatch
  `regenerate-artifacts.yml` with `siblings=current` to exercise the
  `effort_days` path and read the mosquito delta report before any publication.

### 2026-08-09 18:05 MST - Mosquito fix merged; SECOND upstream drift found / [Claude]

- **Merged:** PR #68 (`c4fff672`) with 7/7 green, including `rebuild-contracts`.
  The mosquito effort adapter and the CI-built family are on `master`; the
  canonical set is cascade `e2a1fb39`, search `dc354b11`, meta `0cf51b02`,
  codebook `a79cc754` (unchanged), manifest `e9128a76`. PR #69 (`c4a4bdf6`) added
  `regenerate-artifacts.yml`, which produced that family.
- **The mosquito fix works.** The first fresh-sibling regeneration
  (run `31324614386`, `siblings=current`) got PAST the mosquito adapter — it
  reached `assembling 47 sites` — so `effort_days` resolved without error on real
  upstream data. The `trap_nights` failure that broke the 2026-08-09 refresh is
  closed.
- **A second, independent drift was hiding behind the first,** exactly as the
  2026-08-09 14:20 entry warned (the build aborts at the first failure, so nothing
  downstream had ever been exercised). The fresh build now fails closed at
  `scripts/build_cascade.R:1009` with
  `missing strict NEON-domain mapping for: PUUM`.
- **Cause:** the same Mosquito release that renamed the effort column also
  EXPANDED COVERAGE from 46 to 47 sites. Pinned mosquito ships 46 site bundles and
  no PUUM; fresh mosquito `main` ships 47 including `PUUM.rds`. `ALL_SITES` is
  derived from the assembled annual table, so PUUM enters the site set, and
  `R/site_metadata.R` (`neon_sites`, 46 rows) has no PUUM row — no domain, so the
  strict one-to-one domain guard aborts generation. Vegetation Structure also
  carries a PUUM bundle even at its pinned commit, so the site becomes reachable
  the moment any sibling contributes it to `annual`.
- **NOT a mechanical fix — needs an explicit disposition.** Adding PUUM to
  `neon_sites` is a coverage decision, not a lookup repair: it changes the atlas's
  site universe, the published "46 NEON sites" figure on the cover and in the
  stats row, the per-site biome/domain classification, and potentially
  pooled-vote eligibility and spatial sensitivity groupings. PUUM is Pu'u Maka'ala
  (Hawaii); its NEON domain must be taken from NEON's authoritative site table,
  not asserted from memory, and it needs the same `neon_sites` fields every other
  row carries (name, state, lat/lng, biome description). Whether a single-product
  Hawaiian tropical site should join a 46-site continental family at all is a
  scientific call for `cass`/`hk`, not a build repair.
- **Nothing is at risk meanwhile:** no bytes were written by the failed run, the
  canonical family and both live surfaces are current and healthy, and the merged
  mosquito fix means the next scheduled refresh will reach exactly this point
  rather than the earlier one.
- **Next action (owner/`cass` decision):** either (a) register PUUM in
  `neon_sites` with authoritative NEON domain/metadata and accept a 47-site atlas
  (updating the cover's site count and the register), or (b) add an explicit,
  documented site-scope filter so the Driver's universe stays the reviewed 46 and
  new upstream sites are excluded by decision rather than by omission. (b)
  preserves the current published family; (a) expands it and needs a coverage
  review. Do not simply append a row to silence the guard.

### 2026-08-28 - [Claude] suite basemap outage: CARTO "API KEY REQUIRED" watermark

- **Reported:** the maps in the NEON explorer apps display "need api key for
  layers/basemap" across the basemap, in a lot — as it turns out, all — of the suite.
- **Diagnosed:** CARTO now burns an `API KEY REQUIRED / carto.com/basemaps/apikey`
  watermark into unauthenticated raster tiles from `basemaps.cartocdn.com`,
  server-side. The tile request still returns HTTP 200 with a valid PNG, so no app
  errors, logs, or falls back — the map simply renders defaced. Verified by fetching
  `light_all` (`CartoDB.Positron`) and `dark_all` (`CartoDB.DarkMatter`) tiles and
  inspecting the images. Both variants are affected.
- **Scope:** all **nine** companion apps, **on first load** — every one of them puts
  `CartoDB.Positron` on its landing/site-picker map, which needs no interaction.
  Apps whose main explore map defaults to an `Esri.*` layer look correct until the
  user switches the Basemap select to "Light". **Driver-Cascade is unaffected:** it
  ships no Leaflet map (no `leaflet`, `addTiles`, or `addProviderTiles` in
  `global.R`, `ui.R`, `server.R`, or `R/`), and this change touched only `docs/` and
  `.claude/`, both outside the `DEPLOY_APP_FILES` allowlist, so no artifact,
  manifest, or deploy surface moved.
- **Ruled out with evidence, so no one re-walks it:** not an R package regression
  (`leaflet.providers` 2.0.0 and 3.0.0 ship byte-identical CartoDB/Esri url
  templates with no `{apikey}` placeholder, and the apps pinning each version were
  equally affected); not a leaflet-providers API-key code path (the bundled JS only
  throws `No such provider`); not referer/Origin/CORS (identical watermarked bytes
  returned with browser headers and a live Connect Cloud referer); not CSP, not a
  manifest pin, not something a redeploy clears; and no app's own source contains an
  "api key" string.
- **Decided (owner, 2026-08-28):** `CartoDB.Positron` → `Esri.WorldGrayCanvas`
  (keyless, fetched and visually confirmed clean); `CartoDB.DarkMatter` → CSS-invert
  the Leaflet **tile pane only**, synthesising a dark canvas from the same grey
  basemap so markers, labels and the attribution control are untouched; existing
  `Esri.*` choices unchanged. A CARTO API key was rejected (public in any
  client-side tile URL, nine deployments to manage, and CARTO is retiring raster
  basemaps regardless).
- **Caveat carried on the fix:** Esri has already announced the same sunset for the
  legacy `server.arcgisonline.com` basemap endpoints this moves onto. This is a fix
  with a shelf life, recorded as a standing risk rather than presented as settled.
- **Not done here:** the nine companion repos are **not yet patched**. Their per-file
  call sites, the CSS-invert open questions, the max-zoom check, and a rebuild recipe
  for the local sibling checkouts are all in
  `docs/SUITE-BASEMAP-INCIDENT-2026-08.md` §6.
- **Environment limit found:** headless-browser verification of the deployed apps is
  impossible in this container — Chromium is installed and Playwright configured, but
  every navigation fails `net::ERR_CONNECTION_RESET`, including `https://example.com`,
  routed through the agent proxy or not. `curl` works. The evidence here is therefore
  tile-level: decisive for the cause, but no one has yet *seen* a fixed app.
- **Next action:** settle the CSS-invert selector and the `Canvas/World_Light_Gray_Base`
  max zoom, then apply the patch to the nine companion repos — one branch and draft PR
  each, respecting each repo's default branch (Driver-Cascade `master`; Small Mammal and
  Vegetation `main`) and its CI manifest gate, which is byte-exact in the siblings where
  Driver-Cascade's is semantic.

### 2026-08-28 (later) - [Claude] the basemap fix was refuted by its own audit

- **What changed:** the fix recorded in the entry above — blanket
  `CartoDB.Positron` → `Esri.WorldGrayCanvas` plus a CSS-invert dark canvas — was
  put through a nine-app audit and a four-lens adversarial review. **All four
  lenses refuted it.** The plan in `docs/SUITE-BASEMAP-INCIDENT-2026-08.md` is now
  a per-map-ROLE plan (§4), and two owner decisions (§5) block rollout. The
  diagnosis in the earlier entry is unchanged and still correct; only the remedy moved.
- **Why, measured:** `Canvas/World_Light_Gray_Base` has had no content update since
  2021. At z16 it returns a single-colour blank tile (`RGB(239,239,239)`) for **17 of
  46** NEON terrestrial sites; SCBI z15 and z16 are byte-identical; above z16 every
  request is the same 2,521-byte "Map data not yet available" placeholder. Verified
  by hand for SCBI: z13 = 224 distinct colours (hairline roads, no labels), z16 = 1.
  `Esri.WorldTopoMap`, `Esri.WorldImagery`, `USGS.USTopo`, `USGS.USImageryTopo`,
  `OpenStreetMap.Mapnik` and `CartoDB.Positron` are all 0/46 blank. So the swap is
  sound for the national pickers (z2-5) and wrong for every plot-scale map.
- **The proposed `maxNativeZoom = 16` mitigation does not mitigate** — it upscales an
  already-blank tile and hides the defect from a visual check.
- **The CSS-invert workstream is cancelled, superseded not deferred.**
  `Canvas/World_Dark_Gray_Base` is a real, keyless, labelled dark canvas — verified
  live (z4: 5,456 B, 283 distinct colours, dominant `RGB(63,63,65)`). It is simply
  absent from `leaflet.providers`, so it needs a raw `addTiles()`. The earlier
  "there is no keyless dark canvas" line was FALSE; the question asked what the
  wrapper exposed, never what the provider serves.
- **Three further defects the audit surfaced:** the swap makes marker contrast ~8-10%
  WORSE (Esri `#efefef` is darker than Positron `#fafaf8`, and every marker palette is
  darker still); `leaflet.providers` emits a stale Esri attribution ("DeLorme, NAVTEQ")
  that omits the OpenStreetMap credit the service's own live `copyrightText` requires,
  so the swap would trade a compliant credit line for a non-compliant one; and
  `neon-my-little-inverts` uses the object form `leaflet::providers$CartoDB.Positron`,
  which a quoted-string grep misses entirely. Sweep with `-E 'CartoDB[."$]|cartocdn'`.
- **Also found:** ground-beetle's dark branch is read inside `renderLeaflet`, so dark
  mode cannot be deferred to a later wave; small-mammal `server.R:2491`/`:2514` suppress
  attribution entirely and are non-compliant today with CARTO and equally with Esri;
  and `neon-my-little-inverts` and `neon-waterchemistry-analyte-viewer-app` have **no
  `ci.yml` at all** — the two repos with the two non-standard idioms are the two with
  no pre-merge gate. No repo in the suite asserts any provider string, which is why
  this shipped unnoticed.
- **Nothing at risk:** docs-only again; `docs/` and `.claude/` stay outside
  `DEPLOY_APP_FILES`, no artifact or manifest moved, and no companion repo was touched.
- **Next action (owner decision, blocking):** two questions in
  `docs/SUITE-BASEMAP-INCIDENT-2026-08.md` §5 that could dissolve most of the work —
  (1) is there a University of Arizona institutional ArcGIS Online licence, which
  removes the "keyless or bust" constraint entirely; (2) should the picker be tileless
  at all, given `prototypes/site-explorer` already renders real geography with no tiles
  and the suite once shipped a tileless scattergeo picker. The free CARTO key is
  deliberately re-opened as a third option: it restores Positron AND DarkMatter with
  zero re-tuning and no blank tiles. Do not start the nine-repo rollout before these
  are answered.

### 2026-08-28 (decision) - [Claude] basemap: take the free CARTO key

- **Owner decision:** take the free CARTO basemap key and keep `CartoDB.Positron`
  and `CartoDB.DarkMatter` exactly as they are. Disposition `ADOPT`. This is the
  only option that changes nothing visually — same tiles, same `maxZoom = 20`,
  same retina, zero blank tiles, no marker-palette or CSS re-tuning, no contrast
  regression, no attribution regression, and ground-beetle's dark theme keeps
  working untouched. Every defect recorded in the previous entry exists *because*
  the alternatives moved the basemap; this one does not.
- **Retired by this decision:** the blanket `Esri.WorldGrayCanvas` swap (REJECTED
  — blank at plot scale) and the CSS-invert dark canvas (REJECTED, superseded).
  The per-map-role split survives only as the keyless fallback inside the new
  helper, so a missing or revoked key degrades to a clean canvas rather than a
  defaced one. The two blocking questions from the previous entry (UA institutional
  ArcGIS licence; tileless picker) are no longer needed for the fix and move to the
  register as durability options.
- **BLOCKED on one owner action no agent can perform:** request the key at
  <https://carto.com/basemaps/apikey> (email + domain + one-line description;
  emailed straight back, no account, no approval queue; fair use 5M tile
  requests/calendar month). Everything downstream is written and waiting.
- **Key mechanics settled and recorded in §4 of the incident doc:** it is a `?key=`
  QUERY PARAMETER; `addProviderTiles()` cannot carry it (the pinned CartoDB template
  has an `{r}` slot but no `{apikey}` placeholder), so it needs a raw `addTiles()`
  with attribution supplied by hand. An `add_suite_basemap()` helper is written,
  keyed with a keyless Esri-canvas fallback.
- **The key is NOT a secret, and the plan says so explicitly.** It rides in the tile
  URL and every request is issued client-side, so it lands in page source regardless;
  CARTO's terms §9.c bans server-side proxying, so it cannot be hidden.
  `Sys.getenv("CARTO_BASEMAP_KEY")` buys exactly two things — it keeps the key out of
  nine public git histories and makes rotation a Connect Cloud setting rather than
  nine releases. Connect Cloud does support this (content settings → Variables,
  encrypted at rest, read at runtime; NOT part of `manifest.json`). Cost: nine apps
  × one manual variable, and a republish is likely needed — untested.
- **Cannot be verified without the real key:** an INVALID key returns the
  byte-identical watermarked tile as no key at all (same ETag), so there is no
  negative test. Smoke-test the URL form once with the real key before any PR opens.
- **Rollout gate discovered and recorded (§5):** every companion repo has a
  byte-exact `manifest.json` gate and `ui.R`/`server.R`/`R/*.R`/`global.R` are all on
  the deploy surface, so a source edit REQUIRES the manifest regenerated in the same
  commit. Never hand-edit it — Small Mammal and Vegetation carry a blessed
  `regenerate-manifest.yml` whose own header says it exists to end the loop that
  "made the ChatGPT/Codex cover rework fail merges over and over". The two repos with
  NO `ci.yml` (little-inverts, water-chemistry) still ship a manifest and have nothing
  to catch a stale one — do those last. Small Mammal `DEPLOY.md:9-13` forbids
  automation pushing to `main`: open PRs, do not merge them.
- **Nothing at risk:** docs-only again; `docs/` and `.claude/` stay outside
  `DEPLOY_APP_FILES`; no companion repo touched.
- **Next action:** owner requests the key; then smoke-test the URL form, set the
  Connect variable, and canary ONE repo end to end — patch, manifest, merge, deploy,
  and actually look at the live map — before touching the other eight.

## 2026-08-31 [Claude] — clear the last three PRs; two new problems found

**Done.** The three blocked basemap PRs are unblocked; all nine repos now have a
mergeable PR. Two problems surfaced that the rollout had not anticipated — one of
them a production incident unrelated to basemaps. Full record:
`docs/SUITE-BASEMAP-INCIDENT-2026-08.md` §10.

- **Breeding Birds `master` was broken, and it is the branch Connect watches.** Head
  `08eb093 "update"` carries an unresolved merge: nine conflict-marker lines committed
  inside `manifest.json`'s `files` map, so the file is not valid JSON and every gate
  that parses it fails. CI run #8 on that commit failed. Cause: `8128680` regenerated
  the manifest on `efda16e`, a months-old base with neither PR #5's release work nor
  the basemap change. Bounded by luck — `git diff --name-status bb18be3 origin/master`
  is exactly one line — so the corrupt side was discarded wholesale. The repair rides
  in PR #6: one merge fixes `master` and ships the basemap change together.
- **Birds' authority regenerated without R, and proved before use.** The schema-v3
  stamp is deterministic, so it was reimplemented and validated by reproducing the
  committed `bb18be3` stamp byte-for-byte (125 payload files, both receipt digests,
  `payload_sha256`, and the derived `release_id` — all four match) before being applied
  to the new tree. Manifest MD5 model validated the same way, 121/121. Exactly three
  checksums moved; the six non-file contract fields are unchanged, so
  `manifest_contract_sha256` holds by construction.
- **Mosquito and Inverts shuttled.** Mosquito's CI now exports its validated manifest
  unconditionally (the gap was CI shape, not code); its artifact's 112 checksums all
  match the tree, everything else differing is 73 package `Built` timestamps — a fresh
  case for promoting this repo's semantic `compare_manifests.R` to the byte-exact
  siblings. Inverts' dispatched validator succeeded in all four jobs; its three
  authority files were shuttled after byte-comparing the whole branch.
- **Water Chemistry's map is blank, and the cause is NOT the code.** The live app is
  provably running the merged bytes (`ddl-runtime-receipt` matches the six file MD5s
  exactly), the helper is byte-identical to Ground Beetle's, and all three tile
  endpoints answer 200. That leaves the key's *value*: a trailing newline in Connect
  Cloud's Variables field interpolates into the tile URL and blanks the basemap
  silently — a *missing* key is loud (the watermark), a *malformed* one is not.
  PR #20 adds `trimws()` + a shape check + a `message()` in the fallback branch.

**⚠️ Not verified end-to-end.** The Water Chem diagnosis is airtight except for the
actual stored value of `CARTO_BASEMAP_KEY`, which only the Connect settings page shows.
Tile URLs travel over the Shiny websocket, so they are not observable from a container.

**Nothing at risk here:** docs-only in this repo; `docs/` and `.claude/` stay outside
`DEPLOY_APP_FILES`.

**Next action:** land the §10.3 hardening in the remaining EIGHT repos in one pass —
they all carry the unhardened helper and are each one padded paste away from the same
silent blank map. Each needs its own manifest regeneration, so run it as a rollout
using the shuttle flow already documented here, not as a drive-by patch.

## 2026-09-24 [Claude] — PUUM held out by decision; metafor pinned; THIRD drift (Vegetation) found

**Why:** the scheduled refresh has been red since 2026-08 (run `34741752015`,
2026-09-13: `missing strict NEON-domain mapping for: PUUM`). The 2026-08-09 18:05
entry asked for an owner disposition; it is now given.

- **Owner disposition (2026-09-24): HOLD at 46 sites.** `scripts/build_cascade.R`
  now carries an explicit `DRIVER_SITE_SCOPE` (the 46 reviewed codes, checked
  unique and each present in `neon_sites`). Assembly is the intersection of the
  upstream union with that scope; any upstream site outside it is named in the build
  log (`site scope: excluding 1 upstream site(s) … : PUUM`), never silently absorbed
  and never a crash. The strict domain guard is untouched. Expanding scope stays a
  coverage review; adding a code to the vector alone is not enough, and the comment
  says so. This is option (b) of the 2026-08-09 entry.
- **Found and fixed: metafor floated in every rebuild install.** `ci.yml`
  (`rebuild-contracts`), `refresh-data.yml` (×2) and `regenerate-artifacts.yml`
  requested `metafor` unpinned. On a cache miss, pak built **metafor 5.2-1** even
  though the workflows name a 2026-07-15 PPM snapshot (regen run `35958204671`), and
  `metafor_version` / `build_toolchain` are persisted inside `cascade_meta.rds`. The
  meta values were bit-identical, but the bytes moved, so a scheduled refresh could
  have published a family CI cannot reproduce. All four installs now pin
  `metafor@5.0-1`, the version the committed family was built with and the one the
  phenology seal jobs already pin.
- **Promoted a CI-built family, values unchanged.** `regenerate-artifacts.yml` run
  `35958710091` (`siblings=pinned`, head `63d4bbf`) passed 9/9; its receipt verified
  5/5. Compared with the prior family: `annual`, `signals`, `priors`, `codebook`,
  `suite_links`, `pooled` and `site_meta` are identical; `meta` differs only in
  `build_script_md5` and `local_build_inputs`; `search_index` only in
  `source_bundle_md5`; `cascade_meta` values are bit-identical, and only its three
  lineage attributes moved (metafor is back at 5.0.1). Manifest: three data
  checksums plus package `Built` timestamps (the semantic gate ignores those).
  New canonical SHA-256: cascade `dababae4…f478`, search `a7aa0d5e…a8af`, meta
  `6ed4fd96…f2ec`, codebook unchanged `a79cc754…38c3`, manifest `065e0c97…ceb8`.
  Re-registered across the eight live registries, and the spec chain moved to
  `SPEC_BLOB` `faaba86f…` / `SPEC_SHA256` `0621ebb5…`.
- **THIRD upstream drift. It blocks the refresh and needs a science disposition.**
  With PUUM excluded, the `siblings=current` build (run `35958206479`) now fails
  closed in `cascade_plot_design()`: `vegetation structure plot table has
  duplicate/conflicting plotID/area records: ABBY_001, …`. This was first seen on
  2026-08-09 (run `31326013244`, the unmerged `claude/site-scope-weather-coverage`
  branch) and never recorded. **Cause:** Vegetation `main` (`53667a1`) changed
  `plots` from one row per plot (7 columns, pinned `5e73e0d`) to one row per
  plot × `eventID` (62 columns, including `tree_support` /
  `held_opportunity_unknown` states). `trees` kept every old column and the same
  rows. **It cannot be collapsed mechanically:** the design areas
  (`area_trees` / `area_shrub`) genuinely differ between events for the same plot at
  45 of 46 sites (e.g. a shrub area of 80 m² in one survey and 400 m² in another);
  only WOOD collapses cleanly, and it gains 14 new plots. A correct adapter must
  divide each measurement by the area of ITS OWN event and decide how held events
  count. That moves `veg_ba_ha` / the structure classification, so it is a Driver
  value change that needs a `cass`/`hk` disposition, not a build repair.
- **Nothing at risk:** pinned values did not move; PUUM was never in the published
  family; the refresh stays red until the Vegetation adapter lands (as it already
  was).
- **Next action (`cass`/`hk`):** specify a Vegetation plot×event adapter (per-event
  area matching and held-event rules) with old/new parity on the pinned bundle; then
  dispatch `regenerate-artifacts.yml` with `siblings=current` to find any fourth
  drift before publication.

## 2026-09-24 [Claude] — UI/UX pass (revamp §4D): layout and accessibility fixes, no data change

Screenshot audit of all 7 tabs at 1400px and 390px, light and dark, against
`docs/NEON-SUITE-REVAMP-PLAN.md` §4D. Fixed what was visibly broken; changed no
scientific copy, data artifact, or input id.

- **Compact site header clipped text mid-line** on every non-Overview tab (its
  `max-height` counted padding, and positioned `<b>` runs painted past the clamp).
  Now a clean 2-line clamp (3 on phones) with an ellipsis; the site-group pill is
  hidden in compact mode only (the full Overview header still shows it).
- **Inline ⓘ icons inflated every line they sat on** (a 70px inline box for the 44px
  target), leaving big gaps in the Timeline note and the Driver Lab p/CI note. The
  44px hit area now lives on an absolutely positioned `::before`, so WCAG 2.2 target
  size is kept and the text line stays 18px.
- **The first-visit tip sat over charts on every tab** (and a fifth of a phone
  screen). It now retires when the visitor switches tabs, and on phones it is a slim
  bar without mascots.
- **Timeline:** rotated layer titles were taller than their strips and overlapped;
  they are now horizontal labels above each strip (`<axis> domain` annotations). The
  chart is 640px tall, and on ≥992px the association-card column scrolls at 760px
  instead of stretching the chart card.
- **"Inspect a climate year" banner** fragmented into flex items (". Exact-zero…"
  on its own line); its text is now one wrapped span, in all three banner states.
- **Phone tab strip:** the trailing edge fades to show it scrolls, and the active tab
  scrolls into view.
- Overview picker label "Driver Lab: explore…" → "Response to explore (Driver Lab)"
  (same `response` id). Added an inline SVG favicon.
- **Gates:** manifest checksums refreshed with `trusted_publish.py update-manifest`;
  manifest re-registered (`065e0c97…` → `f4c29889…`) across the eight registries;
  spec chain → `SPEC_BLOB` `cf95db9d…`. Locally green: `smoke_app.R`,
  `test_boot_integrity.R`, `test_helpers.R`, `test_suite_synthesis.R`,
  `test_trusted_publish.py`, `test_discharge_f1_contract.py`, `verify-manifest`,
  `node --check`. `test_phenology_adapter_v2.R` fails identically on unmodified
  `master` in this R 4.3.3 container (environment only), so CI's pinned R 4.5.2 is
  the arbiter.
- **Not done (needs `cass`):** the Overview hero sentence is still a dense
  statistical paragraph (Holm p, site votes) and runs to ~16 lines on a phone. A
  plain-language lead with the statistics as a secondary line would follow the
  playbook, but it rewrites scientific copy, so it needs a disposition. Tab
  consolidation to Overview/Explore/Compare/Data & QC/Methods is also still open.
- **Next action:** confirm the live Connect app after the merge deploy; then take the
  hero-copy rewrite to `cass`.
