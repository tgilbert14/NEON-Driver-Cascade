# Project Status: NEON Cross-Product Response Atlas (NEON-Driver-Cascade)

As of: 2026-12-04 · Version: `master` @ `a7775da` (PR #82 merge) · Stage: live, frozen exploratory v1
snapshot; the Wave 2 stack (PR #80) and the 2026-12 polish (PR #83) merged on 2026-12-05 UTC, and the
coverage-gate change (`gate/override-keys-and-seasonal-rain`) is in review.

> Shape follows the TG-Data-Apps hub's `docs/project-status.md` (Now / Next / Deliberately deferred).
> Cold-boot agents: read this before flagging. The **Deliberately deferred** section is binding: do not
> re-flag an item there unless its stated condition has changed. Session history lives in
> `docs/BUILD-TEST-HANDOFF.md`; this file is the current state only.

## What is live

- **App:** Posit Connect Cloud, git-backed on `master`
  (https://019ee1cf-a484-44eb-a181-cd495df24b3b.share.connect.posit.cloud/). `post-deploy.yml` passed
  on `7d5ed49` and `a7775da` (runs 47471978901 and 47472701062, 2026-12-05 UTC): "NEON Cross-Product
  Response Atlas" in the app and cover titles, the About tab's `built_when`, and served asset md5s equal
  to `master`.
- **Cover:** GitHub Pages from `docs/index.html` (https://tgilbert14.github.io/NEON-Driver-Cascade/),
  checked by the same runs.
- **Data:** the committed family (`data/cascade.rds`, `search_index.rds`, `cascade_meta.rds`,
  `neon-cascade-codebook.csv`, plus `manifest.json`), source-state timestamp 2026-07-03 17:52:46 UTC.

## In flight

- **PRs #80 and #83 merged** on 2026-12-05 03:12 UTC (`7d5ed49`): the Wave 2 stack (#76, #77, #79: the
  name, the four-tab app, the event-aware Vegetation adapter; rulings in `docs/BUILD-TEST-HANDOFF.md`,
  entry 2026-10-21) and the 2026-12 polish (dated-snapshot installs, phone fixes, the refresh diagnosis).
  PR #82 (the playbook as a single source) followed (`a7775da`).
- **Coverage-gate change** (`gate/override-keys-and-seasonal-rain` -> `master`, draft PR): override rows
  key to the identity of the sibling data the candidate read (`data_identity`, an md5 over the input
  hashes in `meta$source_inputs`), not the sibling commit, and name the refused signal; a row with an
  empty `approved_by` or `approved_on` awaits approval and bypasses nothing; the gate watches
  `precip_winter` and `precip_monsoon`; the summary lists what the candidate moves in results. Entry
  2026-12-04 (coverage gate) in `docs/BUILD-TEST-HANDOFF.md`.
- **PR #81** (`claude/atlas-coverage-overrides-first-refresh` -> `master`, open): three override rows in
  the retired commit-keyed format. Once the gate change merges, the gate rejects that header (exit 2,
  with the re-key instruction), so #81 must not merge as it stands; its rows are rebuilt from a fresh
  template. A local dry run with the new gate on 2026-12-04 evening (sibling heads Small Mammal
  `bc328ce`, Plant Diversity `c8752eb`, Vegetation `cd92c4d`, Breeding Birds `37c01ee`, Phenology
  `4be65b8`, Mosquito `623a4f6`, Ground Beetle `5cfcb1f`) refuses ten rules. #81's three transitions
  are unchanged (bird last year 2025 to 2024, JERC plots 29 to 20, SOAP basal area 23.41 to 19.01).
  `mammal_cpue` site-years 410 to 364 is the month-adjusted index's 3-month gate on 46 site-years
  trapped in 1 or 2 months (foreseen in `docs/MAMMAL-INDEX-DRYRUN-2026-10-26.md`). The other six are
  Small Mammal's precipitation rebuild (its 90%-of-days rule, and released data only, so 2025-07 onward
  is empty): `precip` site-years 108 to 48, sites 18 to 16 and last year 2025 to 2024; `precip_winter`
  site-years 119 to 74 (all 45 lost to the 90% rule; ORNL loses every year); `precip_monsoon`
  site-years 148 to 92 (38 to the 90% rule, the 18 of 2025 to the release cutoff) and last year 2025 to
  2024. Every row needs the owner's approval. Evidence: `docs/BUILD-TEST-HANDOFF.md`, entries
  2026-12-04.
- **The scheduled refresh** failed on 2026-09-13, 2026-10-11 and 2026-11-14: `master` stops at stage 1
  on the Vegetation sibling's duplicate plot IDs, which the event-aware adapter in PR #80 handles. `master`
  had no failure-issue job then (#80 added it), so no issue was opened. The merges of 2026-12-05 reset
  the 60-day schedule clock (next cutoff about 2027-02-03).
- **Installs come from the dated snapshot only (merged with #83):** since 2026-11-20 `setup-r` had added a
  moving CRAN mirror, so pak took shiny 1.15.0 past the manifest's 1.14.0. Every `setup-r` step now sets
  `cran:` to the dated 2026-07-15 snapshot and no manifest package carries a version pin (commit
  `f4ad34b`, run 47468646558 green), so a new CRAN release can no longer move an install.

## How a refresh works

1. `.github/workflows/refresh-data.yml` fires every Saturday 13:17 UTC; the suite's shared calendar
   block in the `gate` job lets only the second Saturday of the month proceed (a manual dispatch always
   proceeds). The gate's step summary also lists open `automation/*` review branches in the seven
   sibling repos.
2. `rebuild` (no write token) fetches the seven SOURCE_LOCK origins at their default-branch heads,
   runs `scripts/rebuild_all.R`, then the coverage gate (`scripts/check_coverage_regression.R` against
   the committed baseline, with owner-approved overrides keyed to the exact transition and to the
   identity of the sibling data the candidate read). A refusal stops the run before anything is
   staged; the step summary also lists what the candidate moves in results (report only).
3. Four data files and a SHA-256 receipt pass to `validate-artifacts`, a fresh read-only job that
   reruns the contracts.
4. `publish` verifies the receipt without deserializing RDS, refreshes manifest checksums (the
   package graph and all text outside the files map must stay byte-identical), and pushes the review
   branch `automation/atlas-data-refresh`. It never pushes `master`.
5. A person opens or updates the PR, approves its checks on the exact head, and merges. **The merge is
   the deploy.** `post-deploy.yml` then requires the cover and app titles, `lang="en"`, the About tab's
   `built_when`, and served `www/` asset md5s equal to the pushed files.
6. A failed scheduled run opens or comments on the issue "Atlas refresh failed"; the next scheduled run
   that passes every job closes it.

## Now

- [ ] Merge the coverage-gate change (lead). Then dispatch `refresh-data.yml` with `publish` false;
  rebuild PR #81 on `master` from the ten-row template that run prints, `reason` filled and the
  approval columns empty; cass and hk review the transitions and the result changes, and the owner
  fills `approved_by` and `approved_on`; merge #81, dispatch `refresh-data.yml` with `publish` true, and
  merge the review branch. Do it before 2026-12-12: that scheduled run refuses unless approved rows
  match the data it fetches. A sibling merge that leaves the recorded inputs byte-identical no longer
  stales the rows; one that changes them does, and so does any shift in the values.
- [ ] Climate provenance (cass, mara and the lead): Small Mammal's env files now hold released-only
  precipitation beside provisional temperature for 2025-07 to 2026-05, so the Atlas's 2025 annual
  temperature at 36 sites rests partly on PROVISIONAL months, and `source_products` gives the climate
  overlays no release label.

## Deliberately deferred (DO NOT re-flag: decided, with the reason)

Each item names its owner and the condition that reopens it.

- **`dataCollected = partial` Vegetation surveys:** held (ruling R7). NEON records the woody scope of a
  partial survey only in free text; 50 of 57 are woody-complete, 7 are not. Cost: JERC 29 to 20 plots
  (basal area -1.6%), OSBS 41 to 39. Reopens when the Vegetation app ships a per-channel completeness
  field (cedar), or Tim approves a reviewed allowlist of the 50 JERC and OSBS events.
- **Protocol stem locator (`tempStemID`):** not used. It is blank on 4.3% of rows and moves only BONA
  (0.45%) and DCFS (0.2%); adopting it without cross-day de-duplication would double count BONA_079 and
  GUAN_011 (cedar). Reopens with Vegetation contract v3's multi-bole rules.
- **"small tree" in both size specs:** kept for this adoption so one thing changes at a time; dropping it
  moves NIWO +4.1% and shrub classification evidence by up to 4.3% (hk, cedar). Owner: cass.
- **The classifier's occupied-plot denominators** (MOAB forest from 3 of 42 plots, ONAQ from 6 of 47):
  owner decision with the zero-fill estimator below.
- **An upper diameter screen:** none in either path; BONA includes a 172 cm aspen (about +6% of its
  value). Adopt the Vegetation app's size-plausibility screen when its v3 bundles carry it (cedar).
- **The zero-fill basal-area estimator (appendix F14 step 2):** owner decision for cedar, cass and hk.
  Zero-filling over area-eligible plots would move MOAB 11.50 to 0.82 and ONAQ 12.92 to 1.65 (flipping it
  to shrubland). Cedar must first show sampled-zero plots can be told from unsampled ones.
- **Deriving `last_complete_year` from release coverage (appendix F16):** decided 2026-10-22 to keep 2025
  and label it `provisional_from`. Deriving it would set 2024 and drop 46 display-only rows (2025
  climate, bird_index, fruiting); cass measured no link, tier, vote or pooled change. Revisit when
  RELEASE-2027 publishes and update the release-coverage constants in `R/source_adapters.R`.
- **The temperature sentinel screen (`temp_min <= -80` or `temp_max >= 55`):** owner decision for cass.
  It flags 383 months in 101 site-years, turns 11 annual temp and 5 March to May values NA, changes 15
  link counts and 3 tiers, and moves the March to May vote from 8/18 to 9/18; the temperature to
  green-up headline stays 15/18. cass recommends adopting it in a later family revision.
- **The Small Mammal month-adjusted index:** built 2026-10-26, keyed on the sibling's bundle schema 2
  (PR #101): `mammal_cpue` becomes the month-adjusted index when every site bundle carries
  `gridCompletion`, `samplingImpractical` and `eventID`, and stays pooled CPUE until then. The values
  arrive with the first refresh after that PR merges; the coverage gate will refuse the drop from 410 to
  364 finite site-years (years with under 3 sampled months or 300 trap-nights) until an override row
  approves it (`docs/MAMMAL-INDEX-DRYRUN-2026-10-26.md`).
- **Vegetation contract v3 support:** built 2026-10-26 against PR #19's real v3 bundles; no site moves
  against v2. Still open for cass and hk: whether the Atlas adopts the sibling's channel-complete reading
  of 53 partial events (JERC 25, OSBS 25, YELL 3) and its `duplicate_of_uid` flags (342 stand rows at BONA,
  TEAK and UKFS), both counted and not applied (`docs/VEGETATION-V3-DRYRUN-2026-10-26.md`).
- **The first data refresh:** held until the sibling PRs land (they had by 2026-12-04 evening), then a
  dry run, PR #81's rows rebuilt from that run's template and approved by the owner, and a published
  refresh.
- **SRER's all-NA green-up:** recorded as the honest left-censor outcome; cass and iris to confirm.
- **The hero-card PNG export:** needs an html-to-image library this app does not ship.
- **A keyboard path to timeline pin cards:** built on `a11y/timeline-keyboard` (2026-12-09), a native
  picker above the timeline that keeps focus; drop this line when it merges.
- **A weekly refresh dry run (audit appendix F4):** decided against on 2026-10-22. It would change the
  calendar block every suite repo shares; failures already reach a person through the "Atlas refresh
  failed" issue and the suite watch in TG-Data-Apps #142.
