# NEON suite learning loop

This is the durable program record for improving the nine product apps, deciding
whether a complementary app is warranted, and then returning to the Driver Response
Atlas with stronger data, estimators, and ecological understanding. The work is a
sequence of evidence-producing app passes, not nine isolated redesigns.

## Program outcome

Every app pass must produce two things:

1. a better, tested product app (or an evidence-backed no-change/withheld
   decision), published only when authorized and every release gate is green; and
2. a compact knowledge package that states what the Driver can adopt now, what must
   remain contextual or hypothetical, and what missing product would unlock.

This file, in the Driver repository, is the central suite register. Each sibling
keeps its detailed local handoff, but a completed app pass is not closed until its
knowledge package and Driver decision are recorded here.

The Driver is the integration layer. It should not absorb a metric merely because a
sibling displays it. A candidate Driver signal still needs a stable definition,
sampling/effort support, compatible site-year keys, a defensible scale, honest
missing/zero handling, and a pre-stated mechanism or an explicit context-only role.

## Ten-app inventory and sequence

The current Driver is the baseline and final integration target. The nine product
apps visible in the suite cover are:

1. NEON Small Mammal Tracker;
2. NEON Plant Diversity;
3. NEON Plant Phenology Explorer;
4. NEON Vegetation Structure Explorer;
5. NEON Ground Beetle Tracker;
6. NEON Mosquito Pulse;
7. NEON Breeding Birds;
8. NEON Water Chemistry Analyte Viewer; and
9. NEON My Little Inverts.

The default progression moves from the flagship and terrestrial foundation through
fast/slow consumers, then into the aquatic pair. The owner may change the order for
readiness or scientific dependency, but each app remains a separate completed pass.

The 2026-07-18 suite audit changed the working order: Small Mammals remains first as
the companion release reference, but Phenology now precedes Plant Diversity because
green-up timing is the suite's strongest supported hinge and establishes the timing
contract that later producer/consumer passes must respect. The detailed baseline,
per-app briefs, visual system, and completion gates are in
`docs/NEON-SUITE-REVAMP-PLAN.md`.

Current cover/default publication identity is in the dated 2026-08-06 register
below; the following paragraphs retain earlier pass-closeout chronology and
science/data authorities.

Owner direction on 2026-07-22 resumed the program after Pass 4 and inserted one
cover-alignment checkpoint before Pass 5. Plant Diversity PR #11 merged as
`dfb44231e67fff49f229a835eb9fcdc2bfcefe0d`; Plant Phenology PR #5 merged as
`50106f205a38ab5abf1e807f1c54e44a9b5d8885`. Their pinned validation, Pages, and
semantic-production workflows passed, and both public surfaces now use the
approved Suite Living Poster V1 frame without changing their scientific contracts
or Driver dispositions. Phenology current-data PR #9 later merged as
`7d0f29f7886cfae1c760a9ffc9e056184ec6fc68`, retaining that approved poster; its
merged-main validation `30842200764`, Pages `30842196863`, and exact production
health `30842199076` all passed. Ground Beetle Pass 5 subsequently completed the
full release/science cycle and its static artistic Living Poster on exact
production merge `89caa4359019d95fe99dd9d916163ec269b6572e`. Mosquito Pulse Pass 6 then
published an opportunity-complete 47-site release, a static nocturnal-wetland
Living Poster, and production-verified reactive-output and accessibility gates on
authoritative runtime `935420e1e1aa79dcc3cf54d03ef150f6f0332b8d`. A later
Pages-only correction removed the surplus methods/card layer and published
the approved compact first-impression flow as
`ec0f2ba4df71040d1760c23338da39233b92db96`, with receipt authority
`6450f0197ac3ee535c0059b80a5e041b5dfe0b9a`; no runtime, science, data, manifest,
or Driver byte changed. Breeding Birds Pass 7 is now production-verified on
scientific/runtime authority `97c3e4c25b69068c7d8b3d56bc3da3bc019e5097`; its
app-local documentation authority is `07c852c2ed56357b39fb0315ecca1f12ebff962b`.
Its context-only disposition changed no Driver byte. Water Chemistry Pass 8 is
complete and production-verified on refreshed-data PR #15 merge
`ee95af3e270099980ea5bc98b28b549456b3f0b2`. Full-fetch run `30872232876`
produced direct-child candidate `27512485a2252e994be501eca3e8440e7659d2c1`
from source `e2ea753a25257492e4a9e82970c8275d898a2788`; exact-head review, Pages,
Connect, and content-aware production smoke all passed. My Little Inverts Pass 9
then replaced its catch-conditioned family with an official `DP1.20120.001`
`RELEASE-2026` field-first release. Full-fetch run `30885526988` at source
`a685e01c61938fcbd49325d7cf365aa272fae58a` produced direct-child candidate
`b7dffb6c1e149c52d094c4347483435df07856f6`; reviewer-authenticated PR #6 merged
it as `ff23e994e289982c747b91e48c5ff0907c1672d2`, and Pages run `30890184235`
passed. The 34-site family preserves 7,198 non-DNA field opportunities, including
6,213 quantified-community opportunities, before taxonomy outcomes. Connect
publication #17 (`019fcbca-a610-e368-7562-54b93e2056d0`) and production run
`30890185880` / job `91930207585` then passed exact HTTP identity and a live
bidirectional Shiny session. Pass 9 is complete and production-verified. A later
governance/tooling publication began at source
`1b059cb04e32c02c171d21a9d47b22cf6c060db2`, produced direct-child candidate
`ecbb23cd313632727e78896ab4473b600b456b34`, passed PR #7 exact-head check
`30894827652`, and merged as
`6972817382491cc9312ae4588b75bc67ed422987`. Pages `30896544721`, Connect
publication #18 (`019fcc1b-5672-3278-21c6-9ead85568da2`), and production run
`30896548595` / job `91950703053` passed. That merge is governance/tooling and
production-identity authority; `ff23e994` remains science/data/runtime authority.
The runtime payload stayed
`87900f675a1ef34d4f5c47c6788fbaac08a8549d82c4ef900a1b28726e925278`, while
the identity-bound Pages/governance family moved to release
`sha256:e1d3f1be5620706c71a53783e87b4570c6985fe8d9ed5554ece0b51954aa7aa8`.
Final BUILD-only PR #8 exact head `6c01244c` passed run `30898431839` and merged as
then-current deployed-revision receipt `53991b6f460a97a4abfcee9f62e94cd77c167f89`.
Pages `30900109522`, Connect #19 (`019fcc48-823f-0cc5-f8dc-4ef8c302f3cb`), and
production `30900110643` / job `91962182435` passed with release identity
`sha256:e1d3f1be…` unchanged, so neither authority moved.

```text
Driver baseline
  -> Phase 0 release-health stabilization
  -> nine one-at-a-time product passes
  -> cross-product synthesis and gap audit [COMPLETE]
  -> complementary-product decision [DEFER BUILD; ACQUIRE EVIDENCE]
  -> Driver v2 integration gate [NO BLIND REPIN; PHENOLOGY SEAL 1 VERIFIED]
  -> Phenology Seal 2 [PUBLISHED LEGACY SCHEMA HOLD; PARITY NOT ATTEMPTED]
  -> separately reviewed schema decision [CURRENT RELEASE + SEAL 3 SEALED]
  -> Discharge F1 [OFFLINE IMPLEMENTATION PUBLISHED; ACQUISITION PENDING TOKEN; F2 UNAUTHORIZED]
  -> full suite cross-link/deployment audit
```

The formal pass-10 decision is now **DEFER every new app build / AUTHORIZE staged
feasibility evidence only**. Discharge F0 and its append-only receipt are passed,
and the reviewed F1 offline implementation is published. Current authority stops
at F1's authenticated values-free file inventory and reviewed non-observation
schema metadata; the protected environment still lacks its Driver-owned token,
so no authenticated F1 run has occurred. F2 remains unauthorized, and discharge
support remains `UNMEASURED`. Discharge remains first and herbaceous clip harvest
second; reopen independent review only
from the registered common-support floors in
`docs/COMPLEMENTARY-APP-GAP-AUDIT.md`. Any later build requires separate
authority.
Litterfall remains separate descriptive forest context. No catalog roster or
domain proxy is an eligible join.

## Phase 0 release-health stabilization

The one-app scientific cycle does not excuse a broken or unsafe public release
layer. Before any app is marked complete, repair the suite-wide prerequisites found
in the 2026-07-18 audit:

- The three baseline Startup Error states are closed. Small Mammal Pass 1 restored
  its release and Cover V5 is production-verified through PR #86 / merge
  `c4c46fce` and Connect #125. Ground Beetle Pass 5 replaced its catch-conditioned
  family with 46 validated opportunity-complete bundles, repaired the custom
  handlers and semantic-ready contract, and passed exact CI, Pages, and production
  smoke on merge `89caa4359019d95fe99dd9d916163ec269b6572e`.
- At the 2026-07-18 baseline, every companion manifest disagreed with at least one
  tracked runtime file. Unresolved drift remains a release blocker for each later
  pass until exact file/checksum and semantic-manifest validation closes it.
- An HTTP 200 or cover prewarm is not app health. Post-deploy smoke must reject
  host error pages and require both an app-specific ready marker and an exact
  revision/runtime receipt when the app can expose one.
- Moving action tags, moving package snapshots, combined write-enabled
  build/validate/publish jobs, and date-gated six-second "successes" must be replaced
  with the independently validated release shape proven in the Driver baseline.
- Each companion receives an app-local `AGENTS.md`, complete build/test handoff, and
  Driver knowledge-package scaffold as its pass begins.

This is `suite-platform` work. It does not authorize bulk ecological edits or allow
one app's pass to be closed from a cross-suite script alone.

## One-app learning cycle

Run this cycle to completion before beginning the next app.

### 1. Freeze the starting evidence

- Read that repository's `AGENTS.md`, complete build/test handoff, and this suite
  loop (or a synchronized copy).
- Record timestamp/time zone, owner, objective, branch, commit, relevant tool
  versions, generated-data lineage and hashes, deployment target, live URL, and
  current test state.
- Inventory the starting worktree, existing user changes, and active publishers
  before editing; record the final ownership/status at close.
- State the product's sampling unit, observational unit, response opportunity, and
  effort denominator before judging charts or estimators.

### 2. Audit science and data from raw records upward

- Confirm the exact DPID/tables, sampling design, spatial support, revisit structure,
  censoring, structural zeros, missingness, and protocol changes.
- Recompute headline metrics with an independent raw-source oracle.
- Identify pseudoreplication, unequal opportunity, denominator, nested-area,
  detection, and snapshot-versus-trend traps.
- Write a `CAN / CANNOT / HELD` claim list before promoting new conclusions.
- Prefer a reviewed `NA` or context-only result over an unsupported estimate.

### 3. Improve the product app

- Preserve product-native units and scientific identity; reuse suite chrome and
  interaction patterns only where they remain honest.
- Use **Suite Living Poster V1** on both Pages and the in-app first-run surface:
  the same structural frame, but app-native art and content. The companion face has
  DDL identity, exactly one Driver route, an app/unofficial eyebrow, a 3–7-word
  hook, a 6–12-word plain promise, one contextual CTA, one dominant responsive
  editorial artwork with meaningful alt text and durable provenance, and a compact
  scope/honesty/Source/Feedback footer. It has no metric band, method block, second
  marketing bridge, release receipt, or full suite directory. Driver owns the full
  registry; each app still owns its palette, motif, crop, words, and scientific
  limitation. Do not spend visible poster space on an illustration disclaimer;
  preserve art status in alt text and provenance while keeping real scientific
  claim limits visible.
- Make QC inspectable: flag -> exact rows -> export, phrased as "verify, not wrong."
- Keep startup bundle-only and network-independent; update the cover, social card,
  sibling registry, and direct GitHub Pages URL when publishing.
- Record any reusable UI, accessibility, packaging, browser, CI, or deployment
  pattern in `docs/neonize-playbook.md` rather than leaving it in chat history.

### 4. Verify adversarially

- Run static syntax, unit/contract, raw-oracle, build, determinism, manifest,
  runtime-boot, and desktop/mobile browser gates in the repository's required order.
- Test real user events, empty states, keyboard paths, exports, local-only boot
  assets, console/network failures, and published URLs.
- Include at least one fresh diff review focused separately on science/statistics,
  R correctness, frontend lifecycle/accessibility, and deployment/security.
- Record failed attempts and cleanup with the same care as passing evidence.
- Record exact commands, environment, expected result, actual result, and
  `PASS`/`FAIL`/`BLOCKED`/`N/A`; a screenshot or remembered outcome is not a gate.
- After publication, bind the green PR head, merge commit, and deployed Pages
  commit in one receipt. Verify stable desktop/mobile geometry after reload or
  remeasurement, canonical/social metadata, natural social-image dimensions,
  console/network health, and every public link; persistent overflow blocks release.

### 5. Produce the Driver knowledge package

Every app pass ends with the following fields. `Unknown` is valid; omission is not.

| Field | Required content |
|---|---|
| Product identity | app/repository, DPID, immutable source commit, bundle/schema version |
| Unit and support | entity, sampling unit, spatial grain, temporal grain, revisit structure |
| Opportunity/effort | denominator, structural-zero rule, missingness, censoring, support gates |
| Trusted signals | definition, unit, direction meaning, uncertainty, exact eligible keys |
| Driver joins | compatible site/year/domain keys, match rate, proxy status, rejected joins |
| Mechanisms | candidate driver -> response, sign, lag, season, stratum, citations/status |
| Honesty limits | CAN / CANNOT / HELD statements and failure-closed outcomes |
| Reusable engineering | code/UI/QC/build/deploy pattern plus tests that proved it |
| Learning class | app-local, suite-platform, scientific-contract, and/or Driver-impacting |
| Driver decision | `ADOPT`, `HOLD`, `CONTEXT`, `COMPLEMENT`, or `REJECT`, with evidence |
| Next dependency | first missing data, method, or validation that would change the decision |

Use these decision meanings consistently:

- `NONE`: a reusable app/release lesson with no ecological Driver change.
- `ADOPT`: the Driver can implement the exact signal/mechanism now.
- `HOLD`: scientifically plausible but awaiting registered analysis, stronger support,
  or held-out observations.
- `CONTEXT`: useful descriptive state but not eligible to vote in Driver inference.
- `COMPLEMENT`: exposes a missing product/hinge worth evaluating after the nine apps.
- `REJECT`: incompatible scale, opportunity, join, or construct; preserve the reason.

### 6. Close the session durably

- Update the app-local handoff with exact commands, environment, expected/actual
  results, artifacts/hashes, invalidated evidence, failures, cleanup, residual risks,
  and next action.
- Update the suite register below and the Driver implication backlog.
- Promote reusable lessons to canonical instructions/playbooks, not only a dated log.
- Return Driver parity failures, incompatible keys/calendars, and missing audit
  fields to the owning app as explicit work rather than compensating silently.
- End with a clean ownership/status check and preserve unrelated work.

## Suite evidence register

This table is the program index. Detailed evidence stays in each app's repository.
Do not mark an app complete from memory or screenshots alone.

| Pass | App | Status | Source/build evidence | Knowledge package | Driver disposition | Published verification |
|---:|---|---|---|---|---|---|
| 0 | Driver Response Atlas baseline | COMPLETE AND PUBLISHED | exact bytes + semantic manifest passed twice in run `29644970791`, final PR run `29646272806`, and master run `29646451583`; merge `430b0b0`; see `BUILD-TEST-HANDOFF.md` | baseline + canonical Ubuntu/Haswell/one-thread and publication contracts captured | integration target; Driver v2 waits for passes 1-9 | Pages root/social card, desktop/mobile, console, metadata, and 12/12 public links verified 2026-07-18 |
| 0A | Suite release-health preflight | COMPLETE — 3/3 STARTUPS RESTORED; PASSES 1–9 RELEASE-SAFE / PRODUCTION VERIFIED | 2026-07-18 baseline found drift in all nine companion manifests, moving release inputs, five apps with no executable tests, and Startup Error states in Small Mammal, Phenology, and Ground Beetle. Pass-specific releases now give every companion pinned validation, restricted refresh candidates, exact manifests, and app-local release evidence. Inverts full-fetch run `30885526988`, direct-child candidate `b7dffb6`, PR #6, and merge `ff23e994` close its science/runtime gap; governance source `1b059cb`, direct-child candidate `ecbb23c`, PR #7 check `30894827652`, merge `6972817`, Pages `30896544721`, Connect #18, and production `30896548595` close its governance/tooling and enhanced-publication gap | revamp plan + nine pinned scientific/release packages; Vegetation docs authority `3391e70` / receipt `da466ea`; Ground Beetle release merge `89caa435`; Mosquito science/runtime receipt `91b4c71`, compact Pages authority `ec0f2ba`, and cover receipt `6450f01`; Birds runtime `97c3e4c` / docs authority `07c852c`; Water production `ee95af3`; Inverts runtime source `a685e01`, candidate `b7dffb6`, science/runtime merge `ff23e994`, governance source `1b059cb`, governance candidate `ecbb23c`, governance merge `6972817`, and pre-cleanup deployed receipt `53991b6` | `NONE` (suite-platform); reuse the validated release shape, but keep product science app-specific | All three baseline startup errors and all nine baseline manifest drifts are closed by pass-specific exact receipts; passes 1–9 have content-aware production evidence. Final Inverts BUILD-only PR #8 merge `53991b6`, Pages `30900109522`, Connect #19 (`019fcc48-823f-0cc5-f8dc-4ef8c302f3cb`), and production `30900110643` / `91962182435` close the append-only receipt with release identity unchanged |
| 1 | Small Mammal Tracker | PASS 1 + COVER V5 COMPLETE / PRODUCTION VERIFIED | Cover V5 source head `3e66ddca`, PR #86, merge `c4c46fce3725126231504d8f9610f52e8f929ef8`; R 4.5.2, 91 packages, 120 manifest files, Haswell/one thread, six-handler JS contract, 11 scientific fixtures, 46/46 site bundles, 46/604/604 indexes, 145 species, offline source, exact checksums, and semantic production health passed; manifest SHA-256 `3fdf334febde34f93f75430bd5ef7daa61cc36f1d6ef7f540578051bee24d3fc`; docs closeout PR #87 merged as `047204e7` and passed post-merge main/semantic/Pages runs `29758617689` / `29758618145` / `29758615636` | pinned package complete; exact physical-event effort, opportunity, detection, exports, limitations, release identities, editorial-screenprint provenance/hashes, shared-frame contract, question-led information architecture, dual-surface Living Poster, and reusable learning recorded | `CONTEXT / NO DRIVER BYTE CHANGE`; physical-event contract parity is closed, but exact current-source Driver join remains held; Cover V5 is suite-platform only and changed no scientific artifact | exact-head CI `29755133857`, main CI `29755368217`, semantic smoke `29755368297`, and Pages `29755366998` passed; Connect #125 published exact `c4c46fce`, resolved `wk 0.9.5` through a full HTTPS CRAN URL, loaded JORN, focused the CTA on the 46-site picker, and preserved species/environmental-driver chart clicks; live desktop/390/320 and responsive seams passed with byte-matched art and zero overflow |
| 2 | Plant Phenology Explorer | PASS 2 + LIVING POSTER REFRESH COMPLETE / CURRENT RELEASE PRODUCTION VERIFIED | release head `cc0151d` passed run `29669603912`; core merge/Pages/Connect `29c0ed1`; R 4.5.2, 92 packages, 60 runtime files, Haswell/one thread, five-handler JS contract, expanded scientific fixtures, 46/46 bundles, two-pass null-container normalization, two-build deterministic indexes, offline source, and exact manifest/data equality passed; manifest SHA-256 `cc5e2a464b2c96772c6e2b441b55a4eabb603f36311c08d4342e4ed0f59a5325`; Living Poster PR #5 head `c1bf55d` passed run `29963446292` and merged as `50106f20`; current-data PR #9 head `3089dc8` merged as current release `7d0f29f` without replacing the approved poster | exact plant-year-week opportunity, onset interval/left censoring, desert coverage/leaf-active alternative, within-species cross-site guardrails, release identities, cover provenance, and reusable learning recorded | `HOLD / NO DRIVER BYTE CHANGE`; app-local onset/leaf-active/coverage are trusted candidates, and both published v1 temperature -> green-up screens remain held for an independent current-release adapter, registered model, and parity review | poster merge `50106f20` passed main validation `29964265558`, Pages `29964264658`, and production health `29964265433`; current release `7d0f29f` passed merged-main validation `30842200764`, Pages `30842196863`, and exact production health `30842199076`; live Pages and Connect retain the approved poster contract |
| 3 | Plant Diversity | PASS 3 + LIVING POSTER REFRESH COMPLETE / PRODUCTION VERIFIED | core code merge `d6c4862`; PR-head run `29695040575` and master run `29695179837` passed R 4.5.2 / 91 packages / 150 manifest files, Haswell/one thread, registered science and portability fixtures, 46 plant + 46 environment bundles, 34 references, two-build deterministic search/manifest, exact bundle/manifest equality, offline source, and six-handler/mobile contracts; runtime `sha256:0765d895...`; manifest SHA-256 `12ffe349...`; Living Poster PR #11 head `3b9137e` passed run `29963358476` and merged as `dfb44231`. A later refreshed family moved source-data authority to `a060ee6` and science/runtime authority to `8fc0824`; documentation `7292465` and governance/default `28fab5b` remain separate. | exact nested-grain/current-state/recurrent-panel, Chao2 lower-bound, cover/nativity/reference/source-limit, export, release, responsive, artistic-poster, and reusable-learning package recorded; governance-only closeout PR #10 merged as `8948930` | `CONTEXT / NO DRIVER BYTE CHANGE`; common-grain richness, native/introduced/unknown cover, cross-scale occurrence, reference completeness, and support remain descriptive frozen-family context; richness is not productivity | core production receipt remains exact; poster merge `dfb44231` passed main validation `29963570916`, Pages `29963570413`, and production health `29963570919`; live Pages and Connect desktop/390/320 poster checks passed |
| 4 | Vegetation Structure Explorer | PASS 4 COMPLETE / PRODUCTION VERIFIED | official `DP1.10098.001` `RELEASE-2026`, DOI `10.48443/pypa-qf12`; candidate head `a8ccb56` run `29715249829`; promotion `800bd5e` exact-parent/54-payload ledger proof; core merge `987c102`; intermediate Plotly gate `91a7814`; runtime enhancement `433bbd25`; reset-picker PR #7 head `8389c9c` passed exact run `29722349642` and merged as `0709bd0`; definitive Plotly PR #8 head `06904fe` passed exact run `29723718100` and merged as authoritative runtime `d566b30`; exact R 4.5.2 / 91-package / 68-runtime-file manifest; 42 site bundles; source/science/DQA/parity/export/offline/browser gates passed | exact event/stem/source/mapping identity; opportunity/support states; disjoint tree-DBH and shrub/sapling stem-base cross-section channels; deterministic network/export/release family; 49 events / 4,365 rows / 11 sites held without invented opportunity fields; accessible loading/tour/pins, byte-shared plot export, artistic Living Poster, Selectize reset lifecycle, raw Plotly-event registration gate, and reusable learning published through docs PR #9 / merge `3391e70`; append-only receipt PR #10 head `a606f92` passed run `29725664115` and merged as receipt authority `da466ea` | `HOLD / CONTEXT ONLY / NO DRIVER DATA BYTE CHANGE`; channel-qualified cross-sectional area is slow standing-structure context, never annual productivity, biomass, carbon, or an annual vote | runtime main CI `29724062900`, Pages `29724062095`, and Connect #59 verified exact `d566b30`; docs PR #9 merge `3391e70` passed CI/Pages/Connect #60; receipt merge `da466ea` passed main `29725954423`, Pages `29725953990`, and Connect #61 with byte-identical runtime manifest/search and clean landings/logs |
| 5 | Ground Beetle Tracker | PASS 5 + AUDIT WAVE 2 LIVE / PRODUCTION VERIFIED | opportunity-complete data PR #14 head `c3dec8d` merged as `4e628f88`; final static-poster PR #15 head `a7950294` merged as cover/runtime authority `89caa435`. Scientific/data authority was `a615d6c` until audit wave 2; at Pass-5 closeout the default/docs authority was `1a768b4`, and the dated 2026-08-06 register records the later cover, lifecycle-runtime, and default/docs identities. Exact R 4.5.2 / 91-package / 112-runtime-file manifest SHA-256 `b3da3599f7601fabd697d592897f2238af02315c286ef829d1ab0715815a9266`; effort, zero-catch, taxonomy, detection, QC, cold-bundle, index, handler, cover, and manifest contracts passed. Suite audit wave 2 (2026-10-21 MST, audit items 15, 17, 18): PR #24 exact head `eb9351c` (the pinned producer's bot commit from dispatch `39692587669`) merged as `9680014`, now both the runtime and the data/science authority. It keys species on the binomial, stops showing the HELD cross-site rank, adds the 2023 trend-verdict rule, and takes `data/precomputed.rds` and `data/search_index.rds` from the pinned producer; the 46 site bundles (100,163 rows / 33,012 opportunity anchors / 67,151 catch rows) are byte-unchanged since `a615d6c`, and the Living Poster cover and art are unchanged | opportunity-complete field-effort grain; individualID expert reconciliation with count conservation; sampled-zero versus invalid/missing effort; detection-frequency and activity-density boundaries; static moss/copper screenprint provenance; identity domains recorded separately. Wave 2 adds the species-key and copy addendum (on `main` at `9680014`) and the production-closeout addendum (docs PR #25 head `0438e79`, open at write time): binomial species key with `scientificName_verbatim`; HELD cross-site rank not shown; the 2023 cut from 10 to 6 plots per site recorded as a comparability break. Reusable engineering: normalise a species key once where the table is cleaned so every consumer inherits it; close marker-bound Leaflet popups with client `closePopup()` because `leaflet::clearPopups()` does not; build derived indexes that contain an ordination in the pinned runtime (a macOS `precomputed.rds` differed from the pinned Linux build only in PCoA coordinates, at most 2.3e-15, enough to make a scheduled refresh propose a false data change) | `CONTEXT / HOLD DRIVER INGESTION / NO DRIVER BYTE CHANGE`; Gate-0 measured 388/388 supported calendar matches across 46 sites, 43 at ≥6 years, on `a615d6c` (site bundles unchanged by wave 2), but no independent adapter, registered mechanism, or ecological vote is authorized. Wave 2: `CONTEXT` for composition and richness (now correctly keyed, still descriptive), `HOLD` for any annual series that includes 2023 until an HK-reviewed plot-matched estimator exists, and `NONE` for the production closeout | exact final release passed CI `30023971987`, Pages `30023970965`, and content-aware Connect/Pages smoke `30023973253`; Pass-5 authorities retain the production contract and the live first-run/representative-site flow. Wave 2 exact-head CI `39692994645`, merged-main validation `39726281467` (now rebuilding both derived indexes in the pinned runtime before its committed-bytes check), Pages `39726280935`, and semantic production `39726281393` passed. Connect served the merged `www/styles.css` (md5 `8491e26a370561f7d544de3a6487058e`), `<title>`, and `lang="en"` 37 s after the merge; a headless Chromium harness (Playwright 1.62.1, 2026-10-22 05:09 UTC) then measured SRER at 41 species, no rank, the ABBY verdict marked as resting on 2023, dashed 2018/2023 trend markers, the site-picker and Biogeography map fixes, `?site=` and remembered-site loads, and the Pages cover at 1280/390/320 px with no overflow or console error; the signed-in Connect deployment history was not inspected |
| 6 | Mosquito Pulse | PASS 6 + COMPACT COVER CORRECTION COMPLETE / PRODUCTION VERIFIED | official `DP1.10043.001` `RELEASE-2026`; producer/validator run `30207972162`; 47 site bundles / 223,048 combined effort-catch rows / 55,114 valid opportunities / 25,076 supported zeros / 103,887 catch rows / 82,875 held rows; data SHA-256 `2679408c4af5387811f2b3ac12642ea22b962fd996c855eb9216e0545838f3ed`; exact R 4.5.2 / 91-package / 112-file manifest SHA-256 `acef14509ce44347d53a99b252cd92814797df1698b5a4365c9e0ac0724cc4ce`; authoritative runtime `935420e`; science/runtime receipt `91b4c71`; compact Pages authority `ec0f2ba`; cover receipt `6450f01` | exact effort identity; continuous `trapHours / 24`; supported-zero, positive, unusable, unknown, and ineligible states; target-taxon and whole-trap expansion gates; activity/population/pathogen/causal claim limits; static poster provenance; runtime lifecycle regression; compact one-poster/one-disclosure presentation contract; release receipts recorded | `CONTEXT / HOLD DRIVER INGESTION / NO DRIVER BYTE CHANGE`; whole-trap-scaled target catch per 24 trap-hours is a within-site activity index, not a population, biting, pathogen, or disease-risk estimate; the cover correction is `suite-platform` only | runtime PRs #3–#5 passed exact-head/main CI, Pages, and semantic production smoke; final runtime `935420e` passed CI `30213225754`, Pages `30213225369`, and production smoke `30213225753`; compact-cover PR #7 head `db732eb` passed `30218822559` and merged as `ec0f2ba`; main `30218905672`, Pages `30218905198`, and smoke `30218905626` passed; live desktop/390/320 QA confirmed one CTA/Driver route, no method/card blocks, local 1200×800 art, no overflow, and clean logs; cover receipt PR #8 head `8998dd4` passed `30219204557` and merged as `6450f01`; receipt main `30219314063`, Pages `30219313524`, and smoke `30219314027` passed |
| 7 | Breeding Birds | PASS 7 COMPLETE / PRODUCTION VERIFIED | official `DP1.10003.001` `RELEASE-2026`; Run 14 `30454799557`; exact 47-site / 121-runtime-file / 91-package release; 26,365 valid physical counts including 117 supported zeros; 24,509 supported point-years including 79 supported zeros; exact 2017–2024 comparison window and rarefaction target 90; recovery PR #3 exact-head CI `30817207865`; authoritative runtime merge `97c3e4c`; app-local docs merge `07c852c` | source presence separated from complete estimand support; physical-count and point-year opportunity kept grain-specific; flyovers/999 distance/method channels preserved; temperature source 47/47 but complete realized-month support 45/47, with `BARR`/`TOOL` retained as `NA` and never imputed; one comparative contract drives app, Search, marks, codebook, and exports | `CONTEXT / HOLD DRIVER INGESTION / NO DRIVER BYTE CHANGE`; rarefied community and birds-per-count signals are descriptive detection context, not abundance, population, density, occupancy, breeding status, territory, causal, or forecast evidence | exact runtime tree `61cd6009` passed master CI `30818593951`, Pages `30818592101`, and production smoke `30818593688`; docs authority passed exact CI `30820481561`, merged-main CI `30821230065`, Pages `30821227931`, and smoke `30821231664`; Pages/Connect markers matched the release |
| 8 | Water Chemistry Analyte Viewer | PASS 8 COMPLETE / PRODUCTION VERIFIED | full-fetch run `30872232876` at source `e2ea753a` passed the signed replay, producer, independent validator, exact six-file cold boot, manifest, and restricted publisher; direct-child candidate `27512485` passed exact-head PR check `30876917859` and merged through PR #15 as `ee95af3`. The reviewed raw family contains 238,488 lab rows, 8,599 field rows, and 34 coordinate records; the release contains 200,953 observations, 34 analytes, and 34 sites through 2026-07-15, with bundle SHA-256 `50f6e57981cae7cee2f1d5cb68f9beff306ed7d8e59ce461503c62b26963f78c` | complete Pass-8 package records source/replay authority, audited unit identities, 14,422 missing-label rewrites, 75 excluded source rows, zero numeric value changes, deterministic quarantine, codebook/index/manifest parity, package-lock provenance, candidate identity, and production evidence | `CONTEXT / HOLD DRIVER INGESTION / NO DRIVER BYTE CHANGE`; direct terrestrial calendar compatibility is measured at 0/387 site-years and the labeled domain-year proxy at 351/387; eligible aquatic integration remains `UNMEASURED`, and no Driver adapter or artifact changed | Pages `30878152320` and production health `30878153073` passed on exact merge `ee95af3`; public Pages was HTTP 200 and byte-identical, and Connect publication #67 served the exact merge without Startup Error text. Independent replay reported runtime exclusions `0/0` |
| 9 | My Little Inverts | PASS 9 COMPLETE / PRODUCTION VERIFIED | official `DP1.20120.001` `RELEASE-2026`, DOI `10.48443/hp56-s582`; full-fetch run `30885526988` at source `a685e01c61938fcbd49325d7cf365aa272fae58a`; direct-child candidate `b7dffb6c1e149c52d094c4347483435df07856f6`; PR #6 science/runtime merge `ff23e994e289982c747b91e48c5ff0907c1672d2`; original production ID `sha256:fcee160ddb5e6ecedbca84811dea57993263507bbb8c38570b5243d5d7644ee5`; exact R 4.5.2 / 91-package science/runtime manifest SHA-256 `26b94b5e8ddc5e22618ad47faf1b388802dfa76354fd38f0a33a5c4c1a0eb8d2`; governance source `1b059cb04e32c02c171d21a9d47b22cf6c060db2`, direct-child candidate `ecbb23cd313632727e78896ab4473b600b456b34`, PR #7 check `30894827652`, and governance/tooling merge `6972817382491cc9312ae4588b75bc67ed422987` retain the exact runtime payload and publish production ID `sha256:e1d3f1be5620706c71a53783e87b4570c6985fe8d9ed5554ece0b51954aa7aa8`; BUILD-only PR #8 merged as pre-cleanup deployed receipt `53991b6f460a97a4abfcee9f62e94cd77c167f89` without changing that identity | complete field-first package records 34 sites; 7,198 non-DNA field opportunities; 6,477 primary, 6,213 count- and density-eligible, 830 events, 1,679 strata, 181,922 collapsed taxonomy rows, and 85,874 taxon-stratum search rows; source identity, opportunity status, method/habitat/water-type support, area-scoped density, taxonomy placeholders, zero/unknown, composition/EPT, claim limits, release identities, adversarial fixtures, identity-domain rules, and exact production-browser gates are explicit | `CONTEXT / HOLD DRIVER INGESTION / NO DRIVER BYTE CHANGE`; `ff23e994` remains the science/data/runtime pin, governance/tooling publication does not create an ecological vote, density is a within-site/index quantity, EPT is composition rather than health/impairment, and current Driver join/support is `UNMEASURED, not zero` | Original runtime closeout Pages `30890184235`, Connect #17, and production `30890185880` passed on `ff23e994`; governance-identity Pages `30896544721`, Connect #18 (`019fcc1b-5672-3278-21c6-9ead85568da2`), and production `30896548595` / job `91950703053` passed on `6972817`, with runtime payload SHA-256 unchanged at `87900f675a1e…`. BUILD-only PR #8 merge `53991b6`, Pages `30900109522`, Connect #19 (`019fcc48-823f-0cc5-f8dc-4ef8c302f3cb`), and production `30900110643` / job `91962182435` passed with release identity unchanged |
| 10 | Complementary-product decision | **COMPLETE — DEFER BUILD / DISCHARGE F0 PASSED / F1 OFFLINE IMPLEMENTATION PUBLISHED / ACQUISITION PENDING TOKEN / F2 UNAUTHORIZED** | 2026-07-18 catalog sweep reconciled on 2026-08-04 against all nine released packages and the exact current Driver artifact; the Driver-owned values-free ledger freezes the prior manual projection from exact Inverts `ff23e994` / `data/sites` tree `080534ca` as 210 UTC-year stream keys at 24 sites, 23 with `n>=6`; ledger Git blob `c2aefd1aa7db8b1d7de4bf0551b1c95cba73f7a8`, SHA-256 `79bb45911ab734ffc64444f248ac17ca42a78005707657fbe16effaef25e5296`; discharge payload support remains `UNMEASURED` | [`docs/COMPLEMENTARY-APP-GAP-AUDIT.md`](COMPLEMENTARY-APP-GAP-AUDIT.md) sets the reopening floor and [`docs/DISCHARGE-FEASIBILITY-SPEC.md`](DISCHARGE-FEASIBILITY-SPEC.md) freezes the claim boundary; F0 implementation/receipt PRs #59/#60 merged as `28f00ece`/`b75996a`; F1 implementation PR #61 head `bacb1ea` passed `31034934400` and merged as `c8ebe39f`; runner-context repair PR #62 head `ce85c7c` passed `31035951191` and merged as `f16ab3ec`; final merged-master `31036991024`, Pages `31036988796`, and exact public bytes passed; CI never reads Inverts RDS blobs | add only a Driver-owned `NEON_TOKEN` to the protected reviewer-gated, master-only `discharge-f1` environment, then run the authorized F1 values-free file and non-observation schema inventory and independently review its exact receipt before any F2 payload authority; no new app, adapter, metric, prior, vote, or Driver byte authorized | F0 and the F1 offline implementation are published; authenticated F1 is not run; F2, support conclusions, and every ecological path remain sealed; canonical Driver hashes unchanged |
| 11 | Driver v2 reintegration | **GATE 0 COMPLETE / PHENOLOGY SEAL 1 PUBLISHED / SEAL 2 HOLD + RECEIPT PUBLISHED — SIGNAL CHANGES HELD / NO CANONICAL BYTE CHANGE** | [`docs/DRIVER-V2-SYNTHESIS.md`](DRIVER-V2-SYNTHESIS.md) and the machine-readable compatibility ledger measure all nine current release families without executing sibling code; [`docs/PHENOLOGY-V2-ADAPTER-SPEC.md`](PHENOLOGY-V2-ADAPTER-SPEC.md) freezes the effect-blind contract; Seal 1 adds only the Driver-owned pure two-clock adapter, response-only interval model, one-way values-free climate mask, 38 synthetic fixture families, and an exact Ubuntu/R/package/BLAS runtime lock; PR #55 head `35c2ca7` merged as `6cb1e9e8`, receipt PR #56 head `a26428a` merged as `c952687`, Seal-2 PR #57 head `acd08543` merged as `a10c8ff7`, and receipt PR #58 head `251e989b` merged as `60989446` | Seal-2 exact-head/default runs `30982533042` / `30982973823` and receipt exact-head/default runs `31016236215` / `31016815527` passed the canonical rebuild, Seal-1, exact legacy acquisition, and networkless HOLD gate; exact legacy commit `81e339e9ed6f34d3d04ca45a7030fea51c4147a5` / `data/sites` tree `30abe869b0f78931929c21e544ffc85ec2238e35` yielded 46 schema-scanned bundles: 45 with nonempty `trend` and one typed non-`NULL` required-column `trend` with zero rows; the frozen registry raised `empty_required_table`, so formal parity was **NOT ATTEMPTED** | no blind repin and no newly eligible vote; Seal 2 remains `HOLD`, current v2 compatibility/model support remains `UNMEASURED`, Driver impact is `NONE`, and Seal 3 plus every v2 effect remains sealed; Discharge F0 and its receipt are published, the F1 offline implementation is published with authenticated acquisition pending a Driver-owned token, F2 remains unauthorized, and no Driver byte changed | receipt Pages `31016812195` passed build `92342897925`, deploy `92343045674`, and status `92343045762` on exact merge `60989446`; the public root returned HTTP 200; next: add only the Driver-owned environment token, run F1 from exact `master`, and independently review its route-free exact-four receipt before considering any F2 authority |

Pass-4 boundary evidence is deliberately explicit. JORN exports 50 tree contexts:
25 supported `sampled_absence` zeros plus 25 `held_sampling_impractical` contexts;
the UI shows 25 supported plots and no live trees. WOOD is held-only across all 50
contexts (14 source-missing plus 36 opportunity-unknown), with 452 shrub/sapling
rows / 411 live records and zero supported contexts in either physical channel.
These are tests of support-state integrity, not ecological rankings. PR #7 restored
the complete server-backed picker choice family at initialization and reset; live
Connect #58 proved the BART -> Change site -> exact JORN search path, but its server
logs exposed a remaining `baBar` registration warning that clean visible behavior
and a clean browser console had missed. PR #8 then bound the observer to the raw
registered `plotly_click-baBar` input before reading `event_data()`. Connect #59
proved two identical BART clicks, the reset path, the JORN and WOOD boundaries, the
full responsive matrix, a clean 33-entry browser slice, and server logs with only
benign package-built-under-R-4.5.3 warnings.

App-local documentation PR #9 remains documentation authority `3391e70`.
Append-only receipt PR #10 head `a606f92` passed run `29725664115`, merged as
`da466ea`, and passed main `29725954423`, Pages `29725953990`, and Connect #61.
Manifest/search bytes remained identical; fresh Pages/Connect landing smoke and
worker logs were clean apart from two benign package-version warnings. Receipt
publication does not replace authoritative runtime merge `d566b30`.

The 2026-08-04 synthesis-governance reconciliation is also merged. Phenology PR
#10 passed amended exact-head run `30942442471` and merged as knowledge/default
authority `30be615d`; Plant Diversity PR #16 passed `30942526938` and merged as
`28fab5b0`; Mosquito PR #10 passed `30941882521` and merged as `ff505c9f`; Water
PR #16 passed all jobs in `30940612037` and merged as `9e2946ca`. Mosquito,
Phenology, and Plant Diversity also fixed manifest-producing dependency drift by
pinning the committed `bslib 0.11.0` identity (and Phenology's `zip 3.0.1`) with
fresh cache namespaces. These are package/governance and release-platform
authorities; they change no companion data authority, ecological disposition,
committed manifest, or Driver artifact.

2026-10-21 MST suite audit wave 2: Ground Beetle PR #24 merge `9680014` is now that
app's runtime and data/science authority and supersedes its science/data,
lifecycle-runtime, and default/deployed identities in the 2026-08-06 cover-cleanup
register below; its cover art is unchanged and no Driver byte changed.

2026-10-26 suite audit wave 2: Plant Diversity PR #26 (head `bd2a391`, open) drops exact
duplicate rows (5,678 occurrence rows at 44 sites, 921 ground rows at 35) and records
`neon_release` RELEASE-2026 in each bundle (classes app-local, scientific-contract,
suite-platform). Measured with the Atlas's `ann_plant()`: plant_richness and its plot and
sampling-unit counts change in 0 of 439 site-years; plant_q1 and plant_q2 move in 96 (at most
about 2 effective species) and plant_intro_pct in 72 (at most 0.86 points). The Driver
disposition stays CONTEXT / HOLD DRIVER INGESTION / NO DRIVER BYTE CHANGE until the first
Atlas refresh after that PR merges.

2026-10-26 suite audit wave 2: Breeding Birds PR #8 (head `adb3553`, open) splits detection
rows into incidence and index entry, records a cluster_size_state beside clusterSizeRaw, and
applies wren's PUUM read-as-one rule; mean_ubiquity now uses points counted since 2018. No
Driver-roster count, zero or rarefied value changes. Checked with the Atlas's bird-index
formula on that head: every column the adapter reads is present and the index is identical
at all 381 roster site-years. Disposition unchanged: CONTEXT / HOLD DRIVER INGESTION / NO
DRIVER BYTE CHANGE.

2026-10-26 suite audit wave 2: Vegetation Structure PR #19 (head `9340869`, open) promotes
contract `NEON-VST-DP1.10098.001-v3` (multi-bole Option A, `supported_legacy_schema` for
pre-2020 events with records, reviewed partial-event completeness per channel, row exclusions
`superseded_in_event` and `duplicate_of_uid`, `measuredBy` and `recordedBy` dropped). The Atlas
reads v3 on its plot-event path (PR #80, rulings V3-1 to V3-6) with its own R1 to R7 rules
unchanged: on #19's 42 bundles no site moves against v2. Counted and not applied, for cass
and hk: 53 partial events the sibling reads as channel-complete (JERC 25, OSBS 25, YELL 3) and
342 duplicate-flagged stand rows (BONA 315, TEAK 26, UKFS 1). Disposition: ADOPT THE SHAPE /
HOLD THE SIBLING'S S1 AND S4 RULES / NO DRIVER BYTE CHANGE until the first refresh; #19 merges
after #80.

2026-10-26 suite audit wave 2: Small Mammal PR #101 (head `08dc782`, open) pins RELEASE-2026,
joins `gridCompletion`, `samplingImpractical` and `eventID` onto every trap night (bundle schema
2) and moves its seasonal card to a month-adjusted yearly index (`annual_cpue_index()`). The
Atlas (PR #80) matches it when the bundles carry those columns: `mammal_cpue` becomes the
month-adjusted anomaly on the Atlas's own captures and effort (SRER within 0.05 of the
sibling's values), finite mammal site-years go 410 to 364 under the 3-month and 300-trap-night
gate. Disposition: ADOPT AT THE FIRST REFRESH AFTER #101 MERGES / COVERAGE OVERRIDE REQUIRED /
NO DRIVER BYTE CHANGE now.

2026-12-05 Atlas rework, phase A (branch `effort/2026-12`, draft pull request, not merged; classes
scientific-contract, Driver-impacting, suite-platform): the Atlas drops its own twelve pairings, its
circular-shift null and its keyword site groups. Weather is read from the suite's Daymet climate
bundle, each site takes the bundle's climate setting, and every per-site number comes from the suite's
`climate_driver_test()` on the suite's table of stated drivers (version 2026-12-1). The yearly product
numbers are unchanged (42 annual columns equal the committed bundle's within 1e-9 relative). Measured
on a build of the branch (macOS arm64, R 4.5.2, pinned siblings of 2026-07-03; not canonical bytes):
every rain and temperature window has 598 of 598 site-years (annual rain had 108, July to September
rain 148); one link is tested across sites, green-up after a warmer pre-season at 22 of 24 sites,
where the retired annual-temperature count read 15 of 18; 193 of 322 site-measure cells state no
weather driver. No canonical Driver byte has changed: the family must be regenerated on the CI runner
before the branch can pass CI, and the branch merges only after phases B to D and the owner's single
approval. Pass 11's gate and the `temperature -> green-up` backlog row below were written before
this rework and say to create no new vote; this branch creates one, so the owner's approval has to
settle which record governs. See the 2026-12-05 handoff entry.

2026-12-05 climate layer 2026-12-3 in the Atlas (branch `drivers/2026-12-3` from `master` `8fe971c`,
draft pull request, not merged; classes scientific-contract, Driver-impacting, suite-platform): the
Atlas takes the suite's climate layer 2026-12-3 byte for byte and reads all nine product apps at the
watched-branch commits of that evening (phases A and B merged as PR #88). Vegetation Structure's tree
growth joins as context, never tested in this release; Water Chemistry and My Little Inverts are read
from their feeds and shown as context cards at the 34 aquatic sites, never paired with a land site and
never counted; the Plant Diversity feed's survey month lifts the monsoon-desert plant holds and
settles rule (d) per site; a lead stated with low confidence is capped at suggestive, and its card
says it is tested and counted in the tally but can never read supported; the per-site tally prints
three sentences: what chance alone would give, the same split by stated confidence, and why none can
read supported while that holds; thin years are
drawn on the scatter; the Puerto Rico cards say the
weather record misses Hurricane Maria. Measured on a scratch build (macOS arm64, R 4.5.2; not canonical
bytes): over the site-by-measure cells, supported 2 to 0, suggestive 18 to 22, no clear link 84 to 85,
not ready 6 to 2, not tested 0 to 14, none 193 to 226 (322 cells to 368 with tree growth); green-up 22
of 24 does not move; the coverage gate dry run against `master`'s family passes with every signal
unchanged. For Water Chemistry and My Little Inverts the earlier `HOLD DRIVER INGESTION` dispositions
(passes 8 and 9 in the register above) are superseded for display only: their cards are shown as each app shows them,
and no aquatic number enters a land-site count. On 2026-12-06 the family was regenerated on the CI
runner (run `47624651134`, `siblings: current`, code `ba11221`) and promoted on the branch by explicit
path (`1eea2b3`): every tier, tally and count matched the scratch build, and the nine pins it records
are in the compatibility table (`93242b9`, all `byte_stale`). CI run `47625994473` reproduced the four
scientific artifacts exactly and the manifest semantically. The same day the data-through lines were
fixed on the branch: This site covers the seven land products, the aquatic card has its own line, and
the Water Chemistry feed's release is split into the tag and the date its provisional data begin.
The `siblings: pinned` regeneration of that code (run `47630012608`) was promoted on the branch
(`b10b7a3`): every data part is identical to the family before it, and only water's release fields,
the water caveats, `release_basis` and two build fingerprints moved. Canonical bytes change only when
a person merges PR #89. See the 2026-12-05 and 2026-12-06 `drivers/2026-12-3` handoff entries.

2026-12-06 climate layer 2026-12-4 in the Atlas (branch `layer/2026-12-4` from `master` `b7fc56c`,
draft pull request, not merged; classes app-local and suite-platform; Driver-impacting for text and
version bytes only; Driver implication NONE): PR #88 merged as `8fe971c` (2026-12-05), PR #89 as
`f1a882a` and the setter-priority fix PR #90 as `b7fc56c` (both 2026-12-06), and the backlog rows
below now say so. The branch takes the suite's climate layer 2026-12-4 byte for byte (the five water
files and the test; `data/climate.rds` unchanged). The release is wording only: a scratch build on
the sibling commits of master's family (macOS arm64, R 4.5.2; not canonical bytes) moves no tier,
number, driver, lag or count; 14 small-mammal reasons in the stated links, 3 table reasons and SYCA's
collection-density card line change text. The page copies the layer's `climate_nbsp()` into
`R/cascade_helpers.R`, so a narrow screen never breaks "r =", "p =" or a degree value from its
number; the bundle, the downloads and the PDF keep plain spaces, and the smoke test checks both.
`ci/setter-priority.R` now runs in CI. The `siblings: current` family (run `47694293262`, read from
the nine sibling heads, each the merge of that app's own 2026-12-4 layer) was promoted on the branch
(`50a1d84`): against master's family no number, tier or count moves, the 188 source-input md5s and
the feeds are identical, and the text, version and provenance moves are the ones listed above. The
compatibility table records the nine commits it read, all still `byte_stale`. The `siblings: pinned`
regeneration comes next. See the 2026-12-06 `layer/2026-12-4` handoff entry.

2026-12-06 ground beetles from the Ground Beetle app's feed in the Atlas (branch `feed/ground-beetle`
from `master` `c28928f`, draft pull request #92, not merged; classes scientific-contract and
Driver-impacting): PR #91 merged as `c28928f` (2026-12-06), and its `siblings: pinned` run
`47699896603` matched the promoted bytes. The branch reads `beetle_activity` and
`beetle_richness_rare` from the Ground Beetle app's `data/annual_signals.rds` with the units, wording
and reason line the beetle specialist signed on 2026-12-06, and the Atlas no longer computes a beetle
rate of its own. Activity counts every sampled plot-bout, those that caught none included, and leaves
out plot-bouts whose traps stayed open more than 21 days; rarefied richness stays off the timeline and
untested. The specialist found the feed's only two tested zeros (DSNY 2013 and OSBS 2013)
unconfirmed, because the bundle cannot tell a sample sorted with no carabids from one with no sorting
record. They are fixed in the Ground Beetle app, which will hold no rate for them; the Atlas adds no
rule of its own and refuses any tested zero. Measured on a scratch build with that fix simulated
(macOS arm64, R 4.5.2; not canonical bytes): 351 tested beetle-activity site-years at 46 sites against
385 from the Atlas's own rate; JORN and SRER, the two sites with a stated beetle driver (July to
September rain), move from not ready to no clear link and equal the app's own test; green-up stays 22
of 24; the coverage gate passes with no override used. The gate's result section keyed on columns the
Atlas's tables do not have and reported no comparison; it now lists those moves. The regeneration
waits for the Ground Beetle fix. See the 2026-12-06 `feed/ground-beetle` handoff entry. Updated
2026-12-06: the fix merged as Ground Beetle `5a85175` and the 2023 and 2018 notes as `dbd07ce`; the
`current` run `47714264505` is promoted on the branch as `2b9dabc`. On the runner's family the beetle
numbers equal the scratch build's, nothing outside beetles, their tallies and provenance moves, the
gate passes with no override used, and with 2023 left out neither beetle lead changes tier (JORN's r
turns from -0.19 to +0.15). The `pinned` run is next.

## Driver implication backlog

Add one row for every materially supported or rejected cross-product idea. Never
delete rejected ideas; their reasons prevent future sessions from repeating unsafe
work.

| Source app | Candidate signal/link | Decision | Evidence/support | Required Driver change | Blocker/next test |
|---|---|---|---|---|---|
| Mosquito Pulse | mosquito CO2-trap effort denominator (`effort_week`) | `ADOPT` CONTRACT / `CONTEXT` ECOLOGY / NO CANONICAL BYTE CHANGE IN THIS SOURCE PASS | the mosquito release merged upstream as `fdb9aa1` (2026-08-05) replaced the weekly effort column `trap_nights` with `effort_days`; both are `trapHours / 24`, but the new column sums only rows the source marks `valid_effort` (occurred, usable duration, usable identity) rather than every row with positive trap hours, so the refreshed denominator is a QC-screened subset and `mosq_activity` (catch / trap-nights) can rise where unusable deployments existed. Driver scheduled refresh run `31298345511` (2026-08-09) failed closed at `ABBY mosquito effort table lacks required field(s): trap_nights`; every mosquito site carries the new schema, ABBY is only alphabetically first. `validate-artifacts` and `publish` skipped, canonical cascade/search/meta SHA-256 stayed `47b98e48` / `a11a072d` / `00120c52`, and both live surfaces kept serving the last good family | read whichever effort field the bundle publishes, preferring `effort_days` exactly as the producing app does, and fail closed when neither exists; carry the QC-screened basis onto the published `mosq_trap_nights` codebook note so the caveat travels with the number | the moved values land only through a reviewed refresh candidate, not this source pass; mosquito rows remain descriptive context and enter no pooled vote, so no inferential claim changes; preview the deltas with a `publish=false` dry run before any scheduled publication |
| Driver baseline | temperature -> green-up | HOLD FOR V2 RE-AUTHORIZATION / PHENOLOGY SEAL 2 SCHEMA HOLD PUBLISHED / PARITY NOT ATTEMPTED / V1 ARTIFACT UNCHANGED | the published annual-temperature family still contains 18 eligible sites and 15/18 direction matches; the spring screen contains 8/18, but both were built from the legacy Phenology pin; Seal 1 is published and its receipt is merged as `c952687`; Seal-2 PR #57 head `acd08543` merged as `a10c8ff7` after exact-head run `30982533042`, and default run `30982973823` repeated the green HOLD; exact legacy pin `81e339e9ed6f34d3d04ca45a7030fea51c4147a5` / tree `30abe869b0f78931929c21e544ffc85ec2238e35` produced 46 schema-scanned bundles, 45 nonempty `trend` tables, and one typed non-`NULL` required-column table with zero rows; the frozen registry raised `empty_required_table`, so formal sections 8.3/9.3 parity was not attempted; one manually adapted nonempty bundle is diagnostic only, not parity evidence; the isolated gate's current-fetch/current-deserialization/effect-source/effect-call flags were all false, while the separate canonical rebuild used recorded legacy v1 pins | preserve the exact v1 lineage; create no new vote or canonical byte; keep current compatibility/model support `UNMEASURED`, Driver impact `NONE`, and all v2 effects plus Seal 3 sealed | if a legacy-only schema amendment is warranted, introduce it as a new separately reviewed registry stage and never as silent normalization of the frozen contract; leaving Phenology held is valid |
| Driver baseline | plant richness as productivity | REJECT | composition is not productivity; the producer/periphyton gap audit is complete and did not authorize a build | keep context-only wording | preserve the rejection; only measured Herbaceous Clip Harvest evidence meeting the recorded reopening floor may reopen a productivity candidate |
| Driver baseline | beetle activity as CPUE | CONTEXT (LEGACY DRIVER PIN) | the current Driver pin is catch-event-conditioned; the released Beetle companion now has an opportunity-complete contract and 388/388 supported site-years matching the Driver calendar across 46 sites, with 43 sites at >=6 years | preserve v1 bytes and adopt the opportunity resolver only as a reusable contract; no ecological vote | name and register a mechanism before building an independent adapter; calendar support alone is not ingestion authority |
| Driver baseline | aquatic climate bridge | DEFER BUILD / DISCHARGE F0 PASSED / F1 IMPLEMENTATION PUBLISHED / ACQUISITION PENDING TOKEN / F2 UNAUTHORIZED | released Water and Inverts have zero exact terrestrial Driver site-code matches; domain-year proxies are descriptive diagnostics, not integration keys; F0 defines only response-anchored discharge-site-year and released QC-pass record presence, preserves all `FALSE` rows, and changes no Driver byte; the F1 offline implementation and focused runner-context repair are published, but protected environment `discharge-f1` has no `NEON_TOKEN`, so no authenticated F1 run has occurred and support remains `UNMEASURED` | no Driver artifact, adapter, `ann_flow()`, prior, or vote | add only the Driver-owned environment token; run and independently review the authorized values-free F1 route-free exact-four receipt before any F2 payload authority or support conclusion; reopen review only if a later F2 finds >=3 unambiguous streams each with >=6 common primary years |
| Driver release platform | canonical Ubuntu bytes + strict Windows oracle + independently validated CRAN/RSPM manifest normalization | NONE (suite-platform; validated) | family hashes, dual policy fixtures, raw-source oracle, boot/smoke evidence, and two clean exact-byte/semantic-manifest passes in Driver handoff | no scientific Driver change | reuse this release/test split in each app pass; never round artifacts or normalize unvalidated provenance |
| Driver release platform | fixed BLAS core and one-thread numeric runtime | NONE (suite-platform; validated) | unpinned run drifted; run `29644970791` attempts 1 and 2 loaded Haswell/one thread and reproduced exact bytes plus semantic manifest on unchanged head `526dd3b` | keep loaded core/thread assertions in CI and refresh, with no scientific rounding | reuse the exact loaded-runtime guard and two-run proof in each sibling app that publishes numeric artifacts |
| Driver release platform | PR/merge/Pages identity plus stable public browser receipt | NONE (suite-platform; validated) | final PR and master CI green; Pages built merge `430b0b0`; desktop/mobile, metadata, 1734x907 social asset, empty console, and 12/12 public links passed | no scientific Driver change | reuse the three-identity publication receipt; remeasure after viewport transitions and reject persistent overflow |
| Complementary-app gap audit | streamflow / discharge `DP4.00130.001` as the aquatic hinge | DEFER BUILD / F0 PASSED / F1 IMPLEMENTATION PUBLISHED / ACQUISITION PENDING TOKEN / F2 UNAUTHORIZED | exact Inverts `ff23e994` / `data/sites` tree `080534ca` is represented only by committed ledger blob `c2aefd1a...` / SHA-256 `79bb4591...`: 210 density-eligible UTC-year stream cells across 24 sites, 23 with >=6 years; F0/F1/F2 never fetch or deserialize its RDS blobs; discharge support remains `UNMEASURED`; F0 freezes total response-anchored `FALSE`, `historical_uncorrected_1_min_only`, ordinary/BIGC chronology, pre-QC TOMB rejection, `namedLocation` identity, and `REOPEN_REVIEW`/`HOLD` mappings; F1 implementation PR #61 merged as `c8ebe39f`, runner-context repair PR #62 merged as `f16ab3ec`, and final exact-master CI/Pages/public bytes passed; protected environment `discharge-f1` has no `NEON_TOKEN`, so no authenticated F1 run has occurred | no `ann_flow()`, discharge summary, prior, app, effect, vote, or Driver byte | add only a Driver-owned `NEON_TOKEN` to the reviewer-gated, master-only environment; run and independently review the authorized values-free F1 route-free exact-four receipt before any F2 payload authority; reopen review—not build—only after a later F2 measures >=3 unambiguous exact streams x >=6 common primary years |
| Complementary-app gap audit | biome-conditional producer rung — clip harvest `DP1.10023.001`; litterfall `DP1.10033.001` kept separate | DEFER BUILD / ACQUIRE CLIP EVIDENCE SECOND | the Driver has five temperate-grassland sites with >=6 precipitation years, but clip-harvest coverage and the exact intersection remain `UNMEASURED`; the prior 3–11 site-year estimate was not an audited join | no producer app, adapter, prior, or vote; litterfall remains descriptive forest context only | acquire a pinned clip bundle and reopen only at >=3 temperate-grassland sites x >=6 common coverage-cleared years; never fuse litterfall with clip harvest |
| Complementary-app gap audit | periphyton `DP1.20166.001` aquatic producer rung | HOLD / CONDITIONAL BACKLOG | candidate support and the candidate×Water/Inverts intersection are `UNMEASURED`; the prior "clean 34/34 join" was a panel assumption, not an audited candidate join | no app, adapter, prior, or vote | reconsider only after the discharge gate and a separate pinned periphyton support audit; standing crop is never production |
| Complementary-app gap audit | surface-water temperature `DP1.20053.001` (streams) | HOLD / CONDITIONAL BACKLOG | possible future proxy correction on an internal context-only link; candidate coverage/intersection remain `UNMEASURED` | no driver swap, app, adapter, or vote | reconsider only after higher-value aquatic gates; a better driver does not make an `expected_class='none'` link vote and must not double-count SWC grab `waterTemp` |
| Complementary-app gap audit | ticks (drag-cloth) `DP1.10093.001` consumer rung | HOLD / LOW PRIORITY | an all-event drag-area denominator is useful, but opportunity completeness is no longer unique because Beetle and Mosquito now carry explicit opportunity/outcome-state contracts; the asserted 46/46 join remains unmeasured | no app, adapter, or prior | temperature duplicates Beetle `temp_spring`; moisture remains unwireable without a separately justified VPD acquisition |
| Complementary-app gap audit | fish `DP1.20107.001` aquatic top predator | HOLD / DOWNSTREAM BACKLOG | genuine top-predator concept, but candidate support, denominator eligibility, and exact intersection are `UNMEASURED` | no app, adapter, prior, or vote | contingent on separately reopened discharge, temperature, and producer gates; land-vs-water headline forbidden; never stage phantom `DP1.20108.001` |
| Complementary-app gap audit | water-quality sonde `DP1.20288.001` | CONTEXT / NO BUILD | prospective turbidity and continuous-cadence context; candidate support/intersection are `UNMEASURED` | no app or Driver integration | most channels duplicate released Water Chemistry; chlorophyll remains HELD and is never the periphyton rung |
| Complementary-app gap audit | zooplankton `DP1.20219.001` lake consumer | HOLD / NO BUILD | prospective lake analog of stream macroinverts; candidate support and neighboring-rung intersections are `UNMEASURED` | no standalone app or vote | orphaned until a separately justified lake producer/predator package exists; lakes never pool against streams |
| Complementary-app gap audit | in-situ meteorology "climate-driver app" `DP1.000xx` | REJECT the app framing | terrestrial climate root already borrowed; adds 0 non-NA site-years | no app or new prior in this phase; retain the VPD hypothesis only as backlog and keep the labeled domain climate proxy descriptive | preserve reason — TIS (`DP1.000xx`) vs AIS (`DP1.200xx`) is 0/34; never silently key air-precip to aquatic sites |
| Complementary-app gap audit | soil moisture + soil temp `DP1.00094.001` + `DP1.00041.001` | HOLD | direct plant-available water at desert-thin sites | descriptive within-site anomaly co-display; dated soil-temp prior on green-up | sharpens a driver for a test that does not exist (no coverage-standardized desert response rung; water-limited stratum ≈ SRER-only); breaks "no-refetch" architecture |
| Complementary-app gap audit | AOP greenness NDVI/EVI/LAI/fPAR `DP3.30026/.30012/.30014` | CONTEXT descriptor; productivity-rung framing REJECT | only sensor-standardized cross-site greenness proxy | at most a within-site anomaly QC cross-check beside `veg_ba_ha` | ~3–4-yr flight cadence caps per-site n below the n≥6 gate permanently; cross-site NDVI magnitude = the rejected richness-as-productivity construct |
| Small Mammal Tracker | physical-event trap effort, opportunity-complete species CPUE, and detection-qualified consumer context | CONTEXT / NO DRIVER BYTE CHANGE | the current supported annual family contributes 410/410 direct Driver-calendar matches across 46 sites, with 42 sites at >=6 years; its exact Driver-consumed `data/sites` + `data/env` tree is byte-current | preserve the app contract as descriptive consumer context; no new ecological vote | require a named mechanism, registered model, and independent eligibility review before any signal change |
| Plant Phenology Explorer | plant-year green-up onset, leaf-active duration, and green-up coverage/support | HOLD / SEAL 2 SCHEMA GATE PUBLISHED / PARITY NOT ATTEMPTED / NO BYTE CHANGE | the previously disclosed current release contributes 346/346 direct Driver-calendar matches across 45 sites, with 39 sites at >=6 app-supported years; its data tree differs from the legacy Driver pin; Seal 1, receipt PR #56, and Seal-2 PR #57 / merge `a10c8ff7` are published; exact-head/default CI and Pages passed, but the isolated Seal-2 gate stopped before parity after exact legacy pin `81e339e9...` / tree `30abe869...` produced 45 nonempty `trend` tables and one typed non-`NULL` required-column table with zero rows across 46 schema-scanned bundles; the frozen registry raised `empty_required_table`; a successful manual adaptation of one nonempty bundle is not parity evidence, and current v2 compatibility/model support remains `UNMEASURED` | keep v1 artifacts unchanged; retain source-clock `thin_greenup` only as leaf-active context; use the independent date-clock interval response for v2; the isolated Seal-2 gate fetched or deserialized no current family and sourced or called no effect module/function; scope that claim to the isolated gate because the separate unchanged v1 rebuild used recorded legacy pins for canonical reproduction | any legacy-only schema amendment must be a new separately reviewed registry stage, never silent normalization; leaving Phenology held is valid and Seal 3 remains sealed |
| Plant Diversity | common-grain richness, cover composition, occurrence, reference completeness, and support | CONTEXT / HOLD DRIVER INGESTION / NO DRIVER BYTE CHANGE | the current release data authority differs from the Driver pin; without a sampled-empty opportunity ledger, eligible annual support and Driver join are `UNMEASURED`, not zero | preserve composition != productivity and make no Driver artifact change | recover an auditable opportunity ledger and then measure the exact eligible annual intersection before reconsidering ingestion |
| Vegetation Structure Explorer | channel-qualified tree and shrub/sapling standing-structure context | HOLD / CONTEXT ONLY / NO DRIVER DATA BYTE CHANGE | the current release has 156 supported site-years; 151 directly match the Driver calendar across 36 sites, but no site reaches the >=6-year floor; five supported rows remain outside the direct calendar | preserve physical-channel/support fields and no annual or causal vote | a separately reviewed adapter would still need an explicit estimand, support rule, registered role, and old/new parity; current support cannot clear the vote floor |
| Vegetation Structure Explorer | plot × event adapter: per-event sampled-area denominators, published-support gate, held-event rule (`docs/VEGETATION-V2-ADAPTER-SPEC.md`) | SUPERSEDED 2026-10-22: the adopted rule is PR #80's event-aware adapter (rulings in `docs/BUILD-TEST-HANDOFF.md`, entry 2026-10-21); this spec's published-support gate was not adopted | the sibling's `plots` is one row per `plotID × eventID` since 2026-08 (62 columns; `data/sites` tree `8d6e2377…` at both `53667a1` and `dc7684c`); every 2014–2019 plot-event is `held_opportunity_unknown` because NEON published no effort fields before 2020; a local dry run (Windows R 4.6.1, not the canonical runtime) first reproduced all 17 committed `veg_*` fields on the legacy pin `5e73e0d`, then moved `veg_ba_ha` at 36 of 36 both-finite sites (median 7.9 %, max 54.4 % at STEI), held 4 sites (CPER, DCFS, NOGP, LAJA), flipped no classification, kept WOOD `NA`, with 0 unexplained reason-ledger rows; receipt `docs/receipts/vegetation-v2-adapter-dryrun-2026-10-21.csv` | if ADOPTed: a v2 route in `R/source_adapters.R` and `ann_veg()`, a schema bump, new `veg_v2_*` audit fields, new basis strings, the WOOD lock re-expressed, `server.R` status tokens, then a regenerated family with the eight registries and the spec chain; the roster stays 46 and `veg_ba_ha` stays context-only with no vote | owner disposition in the spec's §10, including HOLD items H1 (`held_metric_invalid`) and H2 (unconditional site mean); sequence after PRs #75–#77; then `regenerate-artifacts.yml` with `siblings=current` to find any fourth drift |
| Ground Beetle Tracker | opportunity-complete Carabidae activity-density, composition, and richness context | CONTEXT / HOLD DRIVER INGESTION / NO DRIVER BYTE CHANGE; WAVE 2 (2026-10-21): `CONTEXT` COMPOSITION AND RICHNESS, `HOLD` ANY ANNUAL SERIES THAT INCLUDES 2023, `NONE` PRODUCTION CLOSEOUT; 2026-12-06 ADDITION: THE LEAD RESOLVED THE 2023 HOLD FOR THE ATLAS'S TWO TESTED SERIES ONLY (JORN, SRER; LAST COLUMN) | Gate-0 measured 388/388 supported site-years matching the Driver calendar across 46 sites, with 43 sites at >=6 years, on `a615d6c`; suite audit wave 2 authority `9680014` (PR #24 merge of exact head `eb9351c`) leaves those site bundles byte-unchanged; the Driver pin is stale and still encodes the older catch-conditioned denominator. Wave 2 keys species on the binomial: 36 of 46 sites had counted at least one species twice (GRSM 60 to 51, UNDE 42 to 39, SRER 42 to 41) and 0 of 46 do now, while abundance totals, the activity-density estimand, the opportunity denominator, and the zero rule are unchanged; UNDE's dominant species is now the introduced *Pterostichus melanarius* (25.2%). The cross-site richness rank stays HELD and is no longer shown. NEON's 2023 cut from 10 to 6 plots per site is a comparability break that per-trap-night effort does not absorb (the kept plots catch 0.53x to 1.33x the old set at the extreme sites), so trend verdicts that rest on 2023 (ABBY, MLBS, HEAL, JORN) are no longer called statistically clear | adopt the opportunity/event resolver and the clean-once binomial species key as reusable contracts only; keep Driver artifacts unchanged | an HK-reviewed plot-matched annual estimator before any annual series that includes 2023 can leave `HOLD`; then require a named seasonal mechanism, independent adapter with measured join and support, registered model, and old/new parity before ecological ingestion. **2026-12-06 addition (lead):** the hold is resolved for the Atlas's two tested series only, July to September rain against ground-beetle activity at JORN and SRER (PR #92), which keep 2023 without the plot-matched estimator; every other annual series that includes 2023 stays held. Measured on the promoted family (run 47714264505, Ground Beetle `dbd07ce`): with 2023, JORN 8 year-pairs 2015 to 2023, r = -0.19, p = 0.648, and SRER 7 year-pairs 2016 to 2023, r = -0.22, p = 0.588; without 2023, JORN 7 year-pairs, r = +0.15, p = 0.756, and SRER 6 year-pairs, r = -0.11, p = 0.700; no clear link in all four, so no tier moves, but JORN's sign flips and the low-confidence beetle count across sites would read 1 of 2 in place of 0 of 2. Kept-plot ratios over 2017 to 2022: JORN 1.087, SRER 0.971, inside the app's 0.8 to 1.25 band. The feed's 2023 rows say "6 plots per site from 2023" and the Atlas's year detail prints it. To reverse: hold the measure (`ready` FALSE for `beetle_activity` in `CASCADE_RESPONSES`, `R/cascade_helpers.R`, with the contract test that pins it), or have the Ground Beetle feed mark the 2023 rows thin at JORN and SRER; then regenerate and promote, and the two leads read not ready or the without-2023 results above |
| Mosquito Pulse | whole-trap-scaled target catch per 24 trap-hours with explicit opportunity and outcome states | CONTRACT ADOPT / ECOLOGY CONTEXT-HOLD / NO DRIVER BYTE CHANGE | the current release contributes 203 supported site-years; 200 match the Driver calendar across 46 sites and 7 sites reach >=6 years; PUUM lies outside the Driver roster | adopt opportunity/outcome-state and restricted-publisher contracts, but create no ecological vote | an independent adapter, registered seasonal/thermal mechanism, and old/new parity remain required; calendar support is not signal authority |
| Breeding Birds | rarefied community context and birds per valid physical count | CONTEXT / HOLD DRIVER INGESTION / NO DRIVER BYTE CHANGE | the current release contributes 384 supported site-years; 381 match the Driver calendar across 46 sites and 46 sites reach >=6 years; PUUM is outside the roster, and the Driver's finite 2025 bird values exceed the official release's 2017–2024 support | preserve grain-specific opportunity/completeness and no ecological vote | independently reconcile the 2025 provenance discrepancy before any adapter or repin; then require a registered mechanism and old/new parity |
| Water Chemistry Analyte Viewer | canonical-unit, plausibility, censoring, support, and analyte-comparison context | CONTRACT ADOPT / ECOLOGY CONTEXT-HOLD / NO DRIVER BYTE CHANGE | the current release contributes 387 supported site-years across 34 sites, all at >=6 years; exact terrestrial Driver site-code matches are 0, while a 351-row domain-year proxy is only a diagnostic | adopt the exact-runtime, unit-identity, replay, and release-recovery contracts; build no ecological adapter or vote | eligible aquatic integration remains `UNMEASURED`; acquire a true aquatic driver/key, starting with discharge, rather than promoting the domain proxy |
| My Little Inverts | field-first aquatic-macroinvertebrate density, composition, and EPT context | CONTRACT ADOPT / ECOLOGY CONTEXT-HOLD / NO DRIVER BYTE CHANGE | the current release contributes 307 supported site-years across 34 sites, 33 at >=6 years; exact terrestrial Driver site-code matches are 0 and the 307-row domain-year proxy is not an eligible join; the stream density subset contains 210 site-years across 24 sites | adopt field-first opportunity/status and supported-area contracts; create no ecological vote | acquire exact discharge support and measure discharge x Inverts at the registered >=3-stream x >=6-year floor; no adapter or app before that gate |
| My Little Inverts governance/tooling | identity-bound knowledge package, authority separation, and exact production-browser gate | NONE / NO DRIVER BYTE CHANGE (suite-platform) | source `1b059cb` produced direct-child candidate `ecbb23c`; PR #7 check `30894827652` and governance merge `6972817` passed. Pages `30896544721`, Connect #18, and production `30896548595` passed exact live bytes, responsive/focus checks, and a Shiny round trip. Runtime payload remained `87900f675a1e…`; only the Pages/governance identity moved to `sha256:e1d3f1be…`. BUILD-only PR #8 merge `53991b6`, Pages `30900109522`, Connect #19, and production `30900110643` then passed with that identity unchanged | preserve `ff23e994` as the science/data/runtime pin and `6972817` as governance/tooling and identity authority; treat `53991b6` only as the pre-cleanup deployed-revision receipt and do not infer a Driver signal from a repository/publication identity change | reuse the identity-domain, exact-browser, and identity-excluded append-only receipt gates in later suite releases |
| Suite Living Poster | concise companion first impression with executable absence checks | NONE / NO DRIVER BYTE CHANGE (suite-platform) | Policy commit `3889a16` removes cover-visible ornamental illustration disclaimers while retaining meaningful alt text, durable provenance, accessibility, and scientific claim limits. The dated cleanup register below separates each app's current cover/default publication from its scientific/data/runtime authority. All eight removals are terminal and Water is an inspected no-op. A final nine-app production sweep passed 27 responsive Pages cases and nine Connect desktop cases without a retired label, visible `figcaption`, overflow, broken image, or host/Shiny error. | no Driver artifact or ecological change; keep full method and claim detail inside the product and durable science package while the cover preserves only the load-bearing scientific limit in a compact disclosure | require one poster, one CTA, one Driver route, and one compact honesty disclosure; prohibit metric/method/truth layers, duplicate bridges/directories, and cover-visible art disclaimers; visually verify artwork-first narrow order and first-viewport CTA visibility where geometry permits |
| Site Explorer prototype (`prototypes/site-explorer/`) | provenance receipt on a derived public surface: stamp the bundle SHA-256, build time, schema and all seven source-product commits into the exported data and render them | NONE (app-local + suite-platform; no ecological change) | The bundle already carried `meta$source_products` with per-product commit SHAs and CI already re-read it; the prototype simply never asked, so every public number said "the committed bundle" without saying which one. Writing the receipt also exposed six wrong or unsourced figures, including a cover statistic normalized to a 1600 m² plot when only 790 m² was surveyed. Driver artifacts rehashed unchanged; see the 2026-07-19 23:11 MST handoff entry | No Driver change. Reusable rule promoted: a derived figure must record its **denominator**, not only its formula; and any surface that publishes a number from a versioned, revised NEON product must name that product's vintage or say `UNKNOWN` with the reason | Reuse the receipt pattern on any sibling surface that renders derived numbers. The prototype's own Plot release tag is unrecoverable (built from a live API query) and is now labelled `UNKNOWN` rather than left silent |
| Atlas rework phase A (2026-12-05) | Daymet seasonal windows from the suite's climate bundle replace the NEON tower and gauge overlays as the weather root | ADOPT / MERGED AS PR #88 (`8fe971c`, 2026-12-05) WITH THE CI FAMILY OF RUN 47578933508 | every rain and temperature window and peak snow water have 598 of 598 site-years at 46 sites; the modelled snow-free date has 239 at 19 (before: annual rain 108 at 18 sites, annual temperature 326 at 44, March to May temperature 351 at 45, October to March rain 119 at 18, July to September rain 148 at 19). The two records are not interchangeable: over shared site-years the within-site correlation between them has a median of 0.74 for July to September rain (lowest -0.15, SJER) and 0.82 for October to March rain (lowest -0.07, TOOL), and at SRER the gauge read 164 mm for July to September 2020 where Daymet reads 24 mm | bundle schema `2026-12-daymet-stated-links-v8`; the five `*_n_months` columns are gone; the codebook names Daymet for every window; the Small Mammal `data/env` overlays are read only for the fruiting peak | regenerate the family on the CI runner; phase C re-keys the coverage gate's weather rows, which still key to the Small Mammal identity |
| Atlas rework phase A (2026-12-05) | stated links: one expected main driver per climate setting and yearly measure from the suite's table (version 2026-12-1), tested per site by the suite's `climate_driver_test()` | ADOPT / MERGED AS PR #88 (`8fe971c`, 2026-12-05); replaces the twelve fixed pairings, the circular-shift null and the keyword site groups | 337 `suite_links` rows (129 lead, 15 second, 193 none) against 552 pairing rows. Over 322 site-measure cells: none stated 193, no clear link 79, not ready 18, suggestive 17, too few years 8, not measured 5, supported 2. Both supported rows are leads stated with low confidence (CPER mosquitoes, STER small mammals) | the Atlas holds no driver list; `R/climate.R`, `data/climate.rds` and `data/driver_priors.csv` are byte-for-byte build inputs, changed only in the suite release | the table was written after earlier results from these sites had been seen, so no count is a fresh test; phase B reads each explorer's published yearly number |
| Atlas rework phase A (2026-12-05) | pre-season temperature -> green-up, one link across climate settings, one vote per site | TESTED / MERGED AS PR #88 (`8fe971c`, 2026-12-05) / RETIRES THE ANNUAL-TEMPERATURE COUNT | 22 of 24 voting sites; exact one-sided sign test p = 301/2^24 in a family of one; 22 of 24 with the trend removed; 10 of 11 NEON domains; 22 of 24 with 2020 left out and 14 of 17 with 2020 and 2021 left out; the other way at GRSM (r = +0.01) and NIWO. The retired count was 15 of 18 on NEON tower annual temperature. Green-up is still the index computed in the Atlas | About carries "Until December 2026 this read 15 of 18 with NEON tower annual temperature." | the `Driver baseline / temperature -> green-up` row above says to create no new vote, so the owner's approval has to settle it; re-read the count from the canonical family |
| Atlas rework phase A (2026-12-05) | July to September rain the year before -> small mammals at SRER (monsoon desert) | SHOWN AS THE EXPECTED MAIN DRIVER / "NO CLEAR LINK" ON THE ATLAS'S OWN SERIES | r = +0.66 over 9 year-pairs, p = 0.068. The retired pairing read +0.72 over 7 years on the NEON gauge. The design's +0.73 over 8 pairs is the Small Mammal explorer's month-adjusted series with thin 2020 left out; the Atlas's pooled yearly rate gives +0.65 over 8 with 2020 left out | none in phase A | DONE IN PHASE B (rows below): the Atlas reads the Small Mammal explorer's published yearly number; nothing was tuned toward +0.73 |
| Atlas rework phase A (2026-12-05) | plant species per m² and ground-beetle activity as responses to a stated driver | HOLD "NOT READY" | the Atlas holds a raw species count, not species per 1 m² quadrat, and a beetle rate whose trap-nights leave out traps that caught nothing; 16 plant rows and 2 beetle rows show the stated driver and no result | one `ready` switch per measure in `CASCADE_RESPONSES`, pinned by the contract test | PLANT ROWS LIFTED IN PHASE B outside the monsoon desert (see the rows below); the two beetle rows stay held until Ground Beetle publishes a feed. BEETLE ROWS LIFTED ON BRANCH `feed/ground-beetle` (PR #92, not merged; last row below) |
| Atlas rework phase B (2026-12-05) | the yearly number of small mammals, plant species (per 1 m² quadrat) and introduced cover, birds and mosquito activity, read from each app's committed `data/annual_signals.rds` (contract `neon-annual-signals-v1`) instead of the Atlas's own `ann_*` series | ADOPT / MERGED AS PR #88 (`8fe971c`, 2026-12-05) WITH THE CI FAMILY OF RUN 47578933508; SUPERSEDES THE "HOLD DRIVER INGESTION" DISPOSITIONS OF THE FOUR APP ROWS ABOVE FOR THE YEARLY NUMBER ONLY | site-years used in tests, before to after (thin left out): small mammals 410 to 364, plant species and introduced cover 430 to 376, birds 416 to 380 (the provisional 2025 year is gone: the Breeding Birds feed ends 2024-07-16), mosquito activity 413 to 366; sites stay 46 (mosquito richness 46 to 44). Thin site-years in the feeds: 46, 62, 1 and 47. Green-up 22 of 24 does not move. Tier counts over 322 cells: suggestive 17 to 16, no clear link 79 to 86, too few years 8 to 14, not ready 18 to 6 | feed registry and validator in `R/source_adapters.R`; the source lock admits `data/annual_signals.rds`; the four `ann_*` adapters and `scripts/dryrun_mammal_index.R` are removed; a thin year is drawn hollow and left out of every test | the refresh gate refuses four rows (small-mammal, plant and mosquito site-years under the 10% rule, birds' last year 2025 to 2024); a person's approval is phase D |
| Atlas rework phase B (2026-12-05) | July to September rain the year before -> small mammals at SRER, now on the Small Mammal explorer's own number | AGREES WITH THE APP | Atlas: precip_monsoon, lag 1, 8 year-pairs, r = +0.73, p = 0.046, suggestive. The app's `climate_driver_test()` on its own feed: the same driver, lag, pairs, r and tier. At all 46 sites the two agree on driver, lag and pairs, and on r to two places and tier at 44 (SOAP and TEAK have under six pairs: the Atlas blanks r, the app prints -0.18 and -0.26) | none | the old +0.66 over 9 came from an older copy of the app's bundle, not from the Atlas's code |
| Atlas rework phase B (2026-12-05) | plant species and introduced cover at the monsoon-desert sites (SRER, JORN) | HOLD "NOT READY" PER SETTING | the Plant Diversity feed on `master` states no `survey_month` at any site, and the stated drivers depend on which survey bout (spring or fall) is kept | `CASCADE_RESPONSE_HOLDS`, one row per measure and setting, pinned by the contract test | lifted by a commit once the feed states the month; until then plant-species rows with a same-year driver cannot pass rule (d) elsewhere either. LIFTED BY PR #89 (`f1a882a`, row below) |
| Climate layer 2026-12-3 in the Atlas (2026-12-05) | the Plant Diversity feed's `survey_month` chooses the plant season per site and settles rule (d) for both plant measures | ADOPT / MERGED AS PR #89 (`f1a882a`, 2026-12-06) WITH THE CI FAMILY OF RUN 47630012608 (`b10b7a3`); LIFTS THE PHASE B HOLD | SRER plant species: July to September rain leads at the August survey, r = +0.78 over 8 year-pairs, p = 0.019 (0.036 with the winter rain counted), low confidence, suggestive; the winter rain is counted only in that corrected p and never listed. JORN plant species: October to March rain leads at the April survey, r = +0.74 over 9, p = 0.028, moderate, suggestive, now a link named by site. JORN introduced cover: no clear link (r = -0.01); SRER introduced cover states no driver and waits for a spring survey. Rule (d) turns true for plant species at JORN, MOAB, ONAQ, SOAP and TEAK. The pooled `not_ready` plant row (MOAB, ONAQ) is gone: version 2026-12-3 states both with low confidence | `CASCADE_FEED_ATTRS_EXTRA` reads `survey_month` for plant and inverts; `meta$survey_months`; `CASCADE_RESPONSE_HOLDS` removed and its absence tested; `p_adj_also_counts` on the lead names the kept season | the lead decides whether the per-site survey month should govern rule (d) at every site (recommended) and confirms the kept row stays unlisted |
| Climate layer 2026-12-3 in the Atlas (2026-12-05) | a lead stated with low confidence stops at suggestive | ADOPT (LAYER RULE) / NO ATLAS OVERRIDE | supported 2 to 0: CPER mosquitoes (r = +0.75 over 10 year-pairs, p under 0.001) and STER small mammals (+0.84 over 10, p = 0.002) now read suggestive and their cards say why. Every lead with ten or more year-pairs in this build is stated with low confidence, so no cell can read supported under version 2026-12-3. The card line no longer says such a lead is "not counted in any tested verdict" (the tally counts it): "Stated with low confidence: it is tested at this site and counted in the All sites tally, but it can never read supported." (lead's decision, 2026-12-05) | none: the tier comes from `climate_evidence_tier()`; the Atlas tests that no low-confidence lead is supported and that every tested low-confidence card is one lead the tally counts | a stronger statement needs a table version that raises a lead's confidence for a stated reason, never because its record looks good |
| Vegetation Structure Explorer (tree growth feed, 2026-12-05) | yearly trunk diameter growth (`veg_dbh_increment`) as a land measure | CONTEXT / NOT TESTED IN THIS RELEASE / NO VOTE | 136 site-years at 26 sites, 68 more thin; the table states a driver at 14 sites (shown "not tested", with the years and no r) and none at 32 | feed registry row, `CASCADE_FEED_AND_SITES` (the stand context still reads the site bundles), the `not_tested` state with its own glyph and legend, kept out of every count | the suite table must mark it testable, and a site needs six annual remeasures, before any r is read |
| Water Chemistry and My Little Inverts (aquatic feeds, 2026-12-05) | specific conductance and DOC by water year; collection density and EPT share by year | CONTEXT ONLY / NEVER PAIRED WITH A LAND SITE / NO VOTE; SUPERSEDES THE TWO APPS' `HOLD DRIVER INGESTION` FOR DISPLAY ONLY | 136 cards at 34 aquatic sites, 38 with a number, rebuilt with the layer call each app makes (0 mismatches against the bundle). Per measure, suggestive / no clear link / too few / none: conductance 3/18/1/12, DOC 1/8/1/24, collection density 1/3/1/29, EPT share 0/4/1/29 | `CASCADE_AQUATIC_PRODUCTS`, the parts `aquatic_long`, `aquatic_cards` and `aquatic_links`, `data/climate_aquatic.rds` and `data/aquatic_settings.csv` as build inputs, the aquatic card on All sites, `climate_ci_check` over both kinds | any aquatic number in a cross-product count still waits on the discharge gate (rows above); the bundle has no aquatic site names, so the picker labels by code and water body; the Water Chemistry feed states its release as one string ("RELEASE-2026, and PROVISIONAL from 2025-01-06"), so the This site data-through line, which spanned all nine products at every site, read "Dec 2023 to Nov 2026 ... (NEON RELEASE-2026, RELEASE-2026, and PROVISIONAL from 2025-01-06 ...)" at land sites (found 2026-12-06). FIXED 2026-12-06 (`3214519`, family `b10b7a3` from run `47630012608`) AND MERGED AS PR #89 (`f1a882a`): `cascade_feed_release()` splits the string into `release` and `provisional_from` and stops the build on any other form; SRER reads "Dec 2023 to Dec 2024 ... (NEON RELEASE-2026; ...)" and the aquatic card "Nov 2026 for water chemistry (NEON RELEASE-2026, with provisional data from 2025-01-06) and Nov 2024 for aquatic invertebrates (NEON RELEASE-2026)" |
| Atlas, all sites (2026-12-05) | three sentences beside the per-site tally | ADOPT / MERGED AS PR #89 (`f1a882a`, 2026-12-06) (lead's decisions: so 0 supported is not read as no weather signal, and so the 22 suggestive are read by the confidence behind them) | of 107 leads with six or more year-pairs: 0 supported, 22 suggestive, 85 no clear link, 0 opposite; "By chance alone, with no link at any site, about 3 of these 107 would read suggestive and about 3 opposite." then "Of the 27 stated with moderate or strong confidence, 8 read suggestive, where fewer than one would by chance; of the 80 stated with low confidence, 14 do, where about 2 would." then "None can read supported: that needs ten or more year-pairs and an expectation stated with moderate or strong confidence, and all 16 of these with ten or more year-pairs were stated with low confidence." | `cascade_tier_tally()` and `cascade_tally_chance_text()` in `R/cascade_helpers.R`; the network panel and the suite-table download header print all three; hand fixtures test each branch, both groups alone, singular verbs and the rounding, and a recount from the grid tests the bundle's | the third sentence changes by itself: to a count of the leads that qualify, with the chance count for them, once one record of ten or more is stated with moderate or strong confidence; the split's groups are counted each build |
| Atlas, Puerto Rico (2026-12-05) | year-pairs with 2017 weather at GUAN and LAJA | KEEP AND SAY SO | the weather record does not hold Hurricane Maria (September 2017); the two cards with such a pair (mosquitoes at GUAN and LAJA, both no clear link) carry one line on the card, in the measures table and in the grid cell | `CASCADE_MARIA_LINE`, tested against the set of cards it must reach | an event list (storm dates) would let the table state a driver there |
| Climate layer 2026-12-4 in the Atlas (2026-12-06) | wording-only release of the suite table; statistics kept on one line on the page | ADOPT / MERGED AS PR #91 (`c28928f`, 2026-12-06) / DRIVER IMPLICATION NONE | scratch build on master's sibling commits: every tier, number, driver, lag and count unchanged against master's family; 14 small-mammal reasons, 3 table reasons and one aquatic card line (SYCA collection density) change text; width sweep 320 to 440 px at SRER and OSBS: 469 of 4,840 statistic checks broke across lines before, 0 after | none: the table version in the bundle meta, `climate_nbsp()` in `R/cascade_helpers.R` with a byte-for-byte test against the layer | `siblings: current` family promoted on the branch (`50a1d84`, run `47694293262`; no value moved); the `siblings: pinned` run `47699896603` matched those bytes, so nothing more was promoted |
| Atlas, ground beetles (2026-12-06) | ground-beetle activity per 100 trap-nights and rarefied richness read from the Ground Beetle app's `data/annual_signals.rds` in place of the Atlas's own catch-event rate | ADOPT ON BRANCH `feed/ground-beetle` (PR #92) / NOT MERGED / PROMOTED ON THE BRANCH AS `2b9dabc` FROM RUN 47714264505 (GROUND BEETLE `dbd07ce`, PR #42, WITH THE 2018 AND 2023 NOTES); THE `pinned` RUN 47724036830 REPRODUCED THE FOUR DATA FILES BYTE FOR BYTE, ITS `manifest.json` PROMOTED AS `e183b0a`; LIFTS THE PHASE A BEETLE HOLD ONCE MERGED | the beetle specialist matched the feed's rate at 393 of 393 site-years with independent code and signed the units, wording and reason line (2026-12-06). On the promoted family (the runner's build): 351 tested site-years at 46 sites, 37 thin, no tested zero; JORN (8 year-pairs, r = -0.19, p = 0.648) and SRER (7, r = -0.22, p = 0.588) no clear link, equal to the app's own test at `dbd07ce` in n, r, p, tier and years; against master's family nothing outside beetles, the tallies their leads feed and provenance moves (no float noise); `COVERAGE GATE: PASS` on the runner, beetle 385 -> 351 within tolerance, no override used or added; the count across sites reads 109 leads with six or more year-pairs, 87 no clear link, 82 low confidence (107, 85, 80 before) and the low-confidence beetle row 0 of 2; green-up 22 of 24. Without 2023 neither tier moves; JORN's r goes from -0.19 to +0.15 (the wave 2 row above, 2026-12-06 addition). Earlier scratch build with the DSNY 2013 and OSBS 2013 fix simulated: 351 tested site-years at 46 sites (385 on the Atlas's own rate), 37 thin, no tested zero; JORN (8 year-pairs, r = -0.19) and SRER (7, r = -0.22) against July to September rain read no clear link, equal to the app's own test; rarefied richness 329 site-years at 45 sites, none at GUAN (at most 16 named to species, and the measure needs 50); green-up 22 of 24; the coverage gate passes with no override used. The merged fix matches the simulation in every value, effort and thin flag | `beetle` in `CASCADE_FEED_PRODUCTS` with the signed registry rows; `ann_beetle` and `CASCADE_BEETLE_REQUIRED` removed; every measure ready, the `not_ready` path kept tested with a hold the test makes; a test that no tested beetle-activity value is zero; `beetle_richness_blank_line()` for the annual CSV; the gate's result section keyed on the Atlas's own tables; About names no hold the family lacks, with a smoke check; the playbook's feed zero rule; the One link year detail prints a tested year's feed note for every product, so the 2023 mark reaches a reader; the timeline pin card prints the same line for a year the feed does not mark thin (one helper, two callers); the README's flag list names no not-ready kind; one card per key on the timeline, so a thin year's card reaches the page, with a smoke check that fails on a renamed key | review and merge (the lead). Done: the `pinned` run (47724036830 on `80e0738`; the four data files byte for byte, `manifest.json` promoted as `e183b0a`); the second Ground Beetle PR merged as `dbd07ce` and the `current` regeneration was promoted; the lead resolved the 2023 hold for the two tested series (the wave 2 row above); the smoke check also takes each product's newest noted tested year (SRER 2023 for ground beetles), so the runner's log prints the 2023 note. Open: the note is in no export; no keyboard path opens a timeline card, and Escape on one sends focus to a hidden picker. Fixed here (`6875cc0`): a thin year's timeline card never reached the page (a second card under one key is renamed in the widget's JSON; on master since `acdb839`) |
| Small Mammal Tracker (2026-12-06, open question) | the month-adjusted catch index at a site with one trapped year: LAJA 2016 | OPEN QUESTION FOR THE SMALL-MAMMAL SPECIALIST / NOTHING CHANGED (LEAD, 2026-12-06) | found in the 2026-12-06 list of tested zeros (every feed row that is not thin and holds exactly 0): the Small Mammal feed (`2ebff84`) gives LAJA 2016 `mammal_cpue` 0 over 4,266.5 trap-nights, thin FALSE, no note. LAJA is the only site with one `mammal_cpue` year, so each trapped month's mean is that year and the index is 0 by its definition, not a measured typical year; the pooled rate that year is 11.41 per 100 trap-nights. With one year it forms no year-pair and enters no test | none | the small-mammal specialist decides whether a site with one trapped year should carry the index (as now), carry it with a note that it has no baseline, or carry no value (thin, NA, a note), as the playbook's feed zero rule ("The yearly feed") reads a zero that rests on no recorded outcome |

### 2026-08-06 cover-cleanup authority register

This UI/publication tranche creates no ecological evidence and does not silently
repin any app's science or data. Detailed immutable receipts remain app-local and
in the Driver handoff.

| App | Scientific/data/runtime authority retained | Current cover/default publication authority | Terminal evidence |
|---|---|---|---|
| Small Mammal Tracker | `c4c46fce` | PR #92 head `c1b667b6` -> `fa982438` | exact-head `31067930858`; main `31068784690`; Pages `31068784339`; production `31068784703` |
| Vegetation Structure Explorer | runtime/science `d566b30`; docs `3391e70`; prior receipt `da466ea` | PR #15 head `343e072a` -> `fa083293` | exact-head `31068003862`; main `31069040690`; Pages `31069039945`; central signed-in suite receipt binds Connect content `019ee110-8fd3-abae-aee3-02ea8e4274c8` to exact `fa083293` under R 4.5.2 / 91 packages, followed by live QA |
| Plant Phenology Explorer | science/data `7d0f29f`; prior poster provenance `50106f20` | PR #11 head `36e6725e` -> `c704a377` | exact-head `31066206050`; main `31066622018`; Pages `31066621547`; production `31066622073` |
| Plant Diversity | source-data `a060ee6`; science/runtime `8fc0824`; docs `7292465`; governance `28fab5b`; prior poster `dfb44231` | PR #17 head `f8038f66` -> `7fa45bbe` | exact-head `31066213366`; main `31066454741`; Pages `31066453987`; production `31066454742` |
| Ground Beetle Tracker | science/data `a615d6c`; cover `1be09b7`; lifecycle runtime `a5d3e0e` | docs/default/deployed PR #21 head `fcd01c85` -> `0594cfa` | cover, lifecycle, and docs chains passed; current main `31071862375`; Pages `31071861854`; production `31071862357`; Connect #76 exact `0594cfa` |
| Mosquito Pulse | science/data/runtime `935420e`; science receipt `91b4c71`; prior compact Pages `ec0f2ba`; prior cover receipt `6450f01` | PR #11 head `105a7dba` -> `fdb9aa1a` | exact-head `31067295881`; main `31069571068`; Pages `31069570315`; production `31069571090`; central signed-in suite receipt binds Connect content `019ef0b1-0099-c999-1edc-4d47826044cc` to exact `fdb9aa1a` under R 4.5.2 / 91 packages, followed by live QA |
| Breeding Birds | science/runtime `97c3e4c`; prior docs/default `07c852c` | source `44e7cf92`; direct-child candidate/PR #5 head `a7b954a5` -> current default `bb18be35` | refresh `31067221525` / artifact `8960794005`; exact-head `31108947955`; main `31110952060`; recovery Pages `31113290899`; production `31110952345` attempt 2; Connect #47 / history `019fd779-48d4-3ca1-31f5-e016c02ef2c1` exact `bb18be35`; release `sha256:043aa41d80a5b714b76e0d9bdc035fa636dc87a17200321695b9d9db706502cc` |
| Water Chemistry Analyte Viewer | science/data/runtime `ee95af3`; governance `9e2946ca` | cover change `N/A`; release-platform-only PR #17 head `1c1031cf` -> `7feb49ee` | inspected no-op; exact-head `31067098412`; Pages `31068098866`; production `31068099200` |
| My Little Inverts | science/data/runtime `ff23e994`; governance/identity `6972817`; prior deployed receipt `53991b6` | PR #9 head `21bc350b` -> `98c44ec4` | exact-head `31069906944`; Pages `31070821235`; production `31070821791`; identity `sha256:eb247cf7ad9f534c3696623604b60277181e1471ae660e9982786a167dd540ca` |

### 2026-08-07 hub + Water cover addendum

This tranche is cover/publication-only; no app science, data, runtime, or Driver
canonical artifact byte changed. For the two rows below it supersedes the
2026-08-06 register's cover/default publication identity.

| Surface | Scientific/data/runtime authority retained | Cover/default publication authority | Evidence |
|---|---|---|---|
| Driver Response Atlas hub cover | canonical artifacts unchanged: cascade `47b98e48`, search `a11a072d`, meta `00120c52`, codebook `a79cc754`, manifest `92b46277` | living-poster redesign PR #66 heads `60e5a39` + `a4a8c71` -> merge `bb56bd35` | 7/7 PR checks green on both heads; live Pages root byte-identical post-deploy with og-image, three poster variants, and eight card-skin thumbs HTTP 200; master run `31213187051` in progress at write time (identical tree to the passing PR head) |
| Water Chemistry Analyte Viewer | science/data/runtime `ee95af3`; governance `9e2946ca` | living-poster cover PR #18 head `6c9d046` -> merge `1e758cce` | gate, build_candidate, and validate_candidate green on the PR run; cover-only diff verified locally at 1440/1920/800/390/320 with no overflow, two-line h1, 44px controls; merged with connect_cold_start (app-wake smoke, diff-independent) still concluding; live Pages verification recorded in the Driver handoff |

Suite-platform notes from this tranche: (1) the cover language is captured as a
reusable token spec (see Driver `.claude/agents/LESSONS.md` 2026-08-07); (2) the
hub's nine explorer cards wear static copies of each companion's cover art under
`docs/assets/covers/` — when a companion ships new poster art, refresh its hub
thumb in the same pass; (3) with Water's artistic cover the suite-wide
living-poster pass is closed at ten of ten surfaces, and future public QA sweeps
should include the hub as a tenth surface; (4) naming drift remains: companions
route here as "Driver Cascade" while the hub titles itself "Response Atlas" —
the hub kicker now carries both; unify when naming is next revisited.

The pass-closeout narrative below is retained as dated scientific/release history.
Where it says "current," the 2026-08-06 register above is authoritative for
cover/default publication identity; it does not replace the separate
scientific/data/runtime authorities.

Passes 1–9 are complete and production-verified. Phenology Living Poster merge
`50106f20` and Plant Diversity Living Poster merge `dfb44231` are published with
green validation, Pages, and semantic production checks. Phenology then-current release
authority is now `7d0f29f`; its merged-main validation, Pages, and exact production
health checks are green while the approved poster remains live. Ground Beetle
cover/runtime authority `89caa435`, then-current audited data authority `a615d6c`, and
then-current default/docs authority `1a768b4` remain distinct; its opportunity-complete
science family and static poster passed exact CI, Pages, Connect/Pages semantic
smoke, and responsive live QA. Its ecological disposition remains contextual and
Driver bytes remain unchanged.
Mosquito runtime `935420e` and science/runtime receipt `91b4c71` close Pass 6 with
an opportunity-complete science family and real-bundle server lifecycle gate.
Compact Pages authority `ec0f2ba` and cover receipt `6450f01` separately verify the
approved one-poster/compact-footer flow at desktop/390/320. Its ecological
disposition remains contextual, PUUM climate overlay remains held, and Driver
bytes remain unchanged.
Breeding Birds scientific/runtime authority `97c3e4c` and app-local documentation
authority `07c852c` close Pass 7 with exact opportunity, annual-support, comparative,
manifest, Pages, and production-smoke receipts. Its ecological disposition remains
contextual, incomplete temperature support remains `NA` without imputation, and
Driver bytes remain unchanged. Water Chemistry Pass 8 is complete and production-
verified on refreshed-data merge `ee95af3`, including exact source, candidate,
Pages, and Connect receipts. Its disposition remains contextual, Driver
direct compatibility is measured at 0/387 site-years with a 351/387 labeled
domain-year proxy, eligible aquatic integration remains `UNMEASURED`, and Driver
bytes remain unchanged. My Little
Inverts release merge `ff23e994` closes the Pass-9 scientific and release repair:
the field-first 34-site family preserves all 7,198 non-DNA opportunities, keeps
unknown separate from zero, and exposes method/habitat/water-type and supported-
area boundaries before density, composition, or EPT summaries. Pages
`30890184235`, Connect publication #17, and production run `30890185880` passed
exact identity plus a live Shiny round trip. The ecological disposition is
`CONTEXT / HOLD DRIVER INGESTION / NO DRIVER BYTE CHANGE`. Governance source
`1b059cb` and candidate `ecbb23c` then passed PR #7 check `30894827652` and merged
as governance/tooling authority `6972817`; Pages `30896544721`, Connect #18, and
production `30896548595` passed the stronger exact-byte, responsive/focus, and
live-session gates. Runtime payload `87900f675a1e…` remains unchanged, so this does
not replace `ff23e994` as the science/runtime pin. Final BUILD-only PR #8 merged as
then-current deployed receipt `53991b6`; Pages `30900109522`, Connect #19
(`019fcc48-823f-0cc5-f8dc-4ef8c302f3cb`), and production `30900110643` / job
`91962182435` passed with release identity unchanged. Cross-product synthesis and
the formal complementary-product decision are now complete. The exact result is
`DEFER BUILD / ACQUIRE EVIDENCE`; Driver v2 makes no canonical byte change at Gate
0. Phenology Seal 0 remains frozen in
`docs/PHENOLOGY-V2-ADAPTER-SPEC.md`, and its pure, effect-locked Seal-1
adapter/model/mask implementation is synthetically verified under the exact
runtime lock. Receipt PR #56 exact head `a26428a66a7e8dcadf9fa26c4f42d870a6ff36be`
merged as `c952687399abfef9c155ccaf207b83a79ea698a4`; its PR, post-merge, and Pages
gates passed and the public root returned HTTP 200. The isolated Seal-2 gate then
acquired exact legacy commit `81e339e9ed6f34d3d04ca45a7030fea51c4147a5` and
tree `30abe869b0f78931929c21e544ffc85ec2238e35` alone. Across 46 schema-only
bundle scans, 45 `trend` tables were nonempty and one was typed, non-`NULL`, and
required-column-complete but had zero rows. The frozen registry raised
`empty_required_table`, so formal parity was **NOT ATTEMPTED**. One manually
adapted nonempty bundle is a diagnostic, not parity evidence. The isolated gate
recorded all four current-fetch/current-deserialization/effect-source/effect-call
flags false; the unchanged canonical rebuild separately used its recorded legacy
v1 pins, so the no-current/no-effect claim is scoped only to the isolated gate.
Driver impact remains `NONE`, canonical artifacts are unchanged, and Seal 3 stays
sealed. Seal-2 PR #57 exact head `acd08543bf0566b4dc87763dbe10efc2495f3dc2`
merged as `a10c8ff75a88fed1043162325e19325901167020`; exact-head run
`30982533042`, merged-default run `30982973823`, and Pages run `30982972991`
passed, and the public root returned HTTP 200. Any legacy-only schema amendment
must be a new separately reviewed registry stage, never a silent normalization;
leaving Phenology held is valid. Discharge F0 is passed and its receipt is published
without building a new app. F1 may now acquire only the values-free file inventory and
reviewed non-observation schema metadata; F2 and every ecological path remain sealed.

## Driver v2 reintegration gate

Gate-0 synthesis is complete in `docs/DRIVER-V2-SYNTHESIS.md`. The current
compatibility ledger finds that only Mammal is byte-current at the exact scope the
Driver consumes; the other six wired inputs differ, and Water/Inverts require an
aquatic key/role rather than a domain proxy. No blind repin is authorized. Driver v2
implementation begins only when:

- all nine knowledge packages exist and their source commits are pinned;
- shared terms have one canonical definition and incompatible constructs stay split;
- site-year/domain joins and match rates are measured, with every proxy labeled;
- signal opportunity, effort, zero/missing, censoring, and support gates are explicit;
- directional priors are registered with sign, lag, season, stratum, citation, and
  exploratory/held status before examining any genuinely held-out result;
- complementary-product candidates are ranked by how many important Driver gaps
  they close, and the build/defer decision is recorded;
- every accepted Driver change has an independent adapter/raw-source oracle rather
  than executing sibling app code or copying a UI headline;
- each semantic change bumps affected bundle/search/meta schemas and updates the
  codebook, coverage, source lineage, search index, and exports;
- expected pre/post row/site counts, scientific pins, votes, sensitivities, meta
  results, headlines, and caveats are declared before rebuilding;
- no sibling input is consumed from a moving branch or half-reviewed app state;
  Driver integration uses only pinned, green source commits;
- each generated family names one canonical release-byte platform/toolchain,
  including any dispatched BLAS core and thread contract, or proves exact
  cross-platform bytes; other-platform diagnosis separates RDS
  headers/serialization, strict schema/key/text equality, hexadecimal numeric
  deltas, and embedded upstream-fingerprint propagation before counting drift;
- Windows/Linux portability is rechecked for locale ordering, justified numeric
  tolerances, line endings, manifest provenance, and immutable workflow pins; and
- the full artifact, manifest, boot-integrity, browser, publication, and rollback
  matrix is rerun for the final unchanged integration.

The desired result is not a larger app at any cost. It is a better-grounded map of
ecological drivers whose links say exactly what the NEON data can and cannot support.
