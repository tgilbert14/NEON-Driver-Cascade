# LESSONS — NEON Driver-Cascade (project-local)

> Project-specific institutional memory for THIS app. Agents boot cold: read this on start (grep for your
> own name, `· <agent> ·`) and append a one-line lesson after a run that taught something durable.
>
> The **canonical, cross-cutting** log lives in `TG-Data-Apps/.claude/agents/LESSONS.md`; the deep NEON
> methodology lives in this repo's `docs/neonize-playbook.md`, the suite's one canonical playbook (PR #82).
> `curator` promotes recurring lessons up. Format + protocol:
> `TG-Data-Apps/.claude/agents/_CONVENTIONS.md`.

## How to write an entry
```
- [YYYY-MM-DD] <agent> · <verdict: confirmed|over-flagged|wrong|gap> · <the durable lesson, one line>
```

## Lessons

<!-- newest at the bottom; append, don't rewrite history. Seeded 2026-07-20 from the cross-agent pass. -->
- [2026-07-20] connor · confirmed · This app's manifest gate is SEMANTIC: `compare_manifests.R` projects
  each manifest to files→checksum + package `{source, name, version}` + `locale`/`platform` and IGNORES
  `Built`, the CRAN/RSPM repo label, and descriptive noise — so it is immune to source-compile timestamp
  churn by design (verified by reading `manifest_reproducibility_projection`). The byte-exact siblings
  neutralize the SAME churn a different way: the §6 byte-determinism recipe (strip `Built`, pin `locale`, so
  `git diff` is stable) + the `Regenerate manifest (manual)` workflow for the no-local-R case. **Both work
  — the siblings already stopped flapping**, so adopting this semantic projection there is a ROBUSTNESS
  upgrade (tolerates future non-semantic churn without needing a perfectly-deterministic writer), NOT an
  urgent fix; converge when convenient. The five canonical Driver DATA artifacts stay byte-gated
  (`git diff --exit-code`), which is correct.
- [2026-07-20] cass · confirmed · This is a DERIVED app: `data/cascade.rds` is built FROM sibling bundles.
  CI must `git clone --depth 1` each sibling by its REAL slug (not dir name), copy `data/`, run
  `build_cascade.R`, and commit the derived `.rds`. A sibling that hasn't published a fresh bundle breaks or
  staleness-poisons the build — check sibling freshness before a rebuild. Do NOT blindly copy a sibling's
  `Regenerate manifest` workflow here; the derived build is different.
- [2026-07-20] neonize · gap · Branch default here is `master` (Connect Cloud watches it); the other suite
  apps are `main`. Do not rename without FIRST repointing the external Connect watched-branch setting and
  updating `ci.yml:6` + `refresh-data.yml` (lines ~30/234/243/250-251/301-303, incl. `git push origin
  HEAD:master`) + `DEPLOY.md`. Documented per-repo instead, per owner decision.
  Superseded in part 2026-10-22: the refresh no longer pushes `HEAD:master`; it pushes the review branch
  `automation/atlas-data-refresh` and a person's merge is the deploy (PR #75). The rename warning stands.
- [2026-07-21] cass · confirmed · Botanical model quality (site-explorer `plot.src.html`): two reusable
  patterns proved out on saguaro + Christmas cholla. (1) SWEEP-ONE-TUBE — a single Frenet-framed
  BufferGeometry (`saguaroFlesh`) that ribs+tapers+per-vertex-colours a tube along any curve serves BOTH a
  cactus trunk AND its arms; arms that grow OUT of the trunk (curve base embedded ~0.28×trunkR inside)
  read as connected with NO stuck-on shoulder sphere. (2) BAKE-AND-MERGE — a plant made of dozens of tiny
  meshes (cholla: ~60 cylinders/spines/berries) becomes ≤5 draw calls by baking each part's transform into
  its geometry (`geo.applyMatrix4(compose(pos,quat,scale))`) and concatenating per material; safe & exact
  because these mats use flatShading (normals ignored). 53 dense chollas → 355 total draw calls, <1 s load.
  Gotcha that made cholla read as "scattered sticks": orienting a segment with `rotation.set(cos*tilt,az,
  sin*tilt)` (Euler) does NOT point it along the dir vector used to place its child — use a quaternion
  `setFromUnitVectors(UP, dir)` so tip==child-base. A gated `?dbg` hook (exposes scene/camera/buildPlant +
  a walk-cam setter) lets a headless Playwright harness verify models IN the real plot scene/grade, not
  just a standalone harness — the plot's filmic tone-map shifts colours enough that harness-only tuning lies.
- [2026-07-21] cass · confirmed · Saguaro botanical realism (site-explorer): a swept-tube cactus reads as a
  real Carnegiea when the FLUTES are organic, not machined. In `saguaroFlesh`, drive the rib at a drifted
  angle `thE = th + twist·t + wob·sin(1.7·2π·t+φ) + warp·sin(2·th+φ)` and modulate per-rib DEPTH by a
  seamless hash `ribDepth(round(ribCount·thE/2π) mod ribCount)` — ribs then spiral/wander/converge and vary
  in depth (no dead-straight uniform grooves). Depth needs real amplitude: ribAmp≈0.13 + ribPow≈1.15 (sharp
  valleys) + vertex-colour AO `0.62+0.38·rib^0.8` to throw shadow. Arms read as candelabra (not a bent
  elbow) via a 5-pt CatmullRom: embedded base → shoulder reaching out with only a SLIGHT sag → elbow at
  branch height just turning up → smooth sweep → tip drawn back toward the trunk (parallel). Keep the
  shoulder sag small (dip≈armR·0.15–0.45) or the arm droops and re-enters the trunk (self-intersection
  hole). Spread arm azimuths (`azBase + i·2π/n`) and stagger heights (0.40–0.76·colH) so many-arm plants
  don't tangle. Base variety must sit ABOVE grade: `swell·exp(-t·4.5)` (not exp(-t·10), which buries it).
  Two agent critic rounds (view renders → rank fixes) converged this; the reference-photo tells (curved
  arms, wandering shadow-lines, pinched/swollen bases, cristate crest) all map to explicit params.
- [2026-08-04] codex · confirmed · Separate reusable-contract disposition from ecological-signal
  disposition, and separate app support from calendar compatibility from eligible integration: an `ADOPT`
  process rule or an exact site-year/domain-year match does not authorize a Driver adapter, prior, or vote;
  keep missing opportunity ledgers and candidate intersections explicitly `UNMEASURED`.
- [2026-08-05] codex · confirmed · For no-look acquisition, token-matching a filename is not an allowlist:
  require an exact positional basename grammar before reading its route, scope raw bytes and capabilities
  out of existence before receipt construction, publish normalized flag schemas, and bind receipts to the
  exact direct-child producer commit in independent CI.
- [2026-08-07] cass · confirmed · The suite cover language is a reusable token spec, not a vibe: system
  serif stack (Iowan Old Style→Georgia) two-line question h1 (one accent <em> line + aria-label carrying
  the full sentence), poster-grid split with art-bleed (negative margin to the true gutter:
  `min(-24px, calc((1440px - 100vw)/2))`) + 90deg night→transparent weld gradient, feTurbulence data-URI
  film grain, single 52px pill CTA, cream #f3e8cb honesty footer with <details> disclosure, 44px controls,
  zero JS. Cover-art pipeline that worked: Recraft V4.1 text-only for style exploration (accepts exact
  palette hexes via `colors`), nano-banana image-ref variants to iterate the owner's pick (steer the LEFT
  edge dark so it welds under the copy panel), bytedance 2k upscale, sharp → 1672/840 webp + 1200x630 og.
  Honesty survives design compression by splitting: short chain-caveat ON the hero lead, full
  mediation/causation sentence in the layers band, verbatim methods copy in the footer disclosure.
  Gotcha: art director agents will push to strip hero caveats and recolor canonical layer hues — both are
  governed, reject with reasons. Owner taste beats reviewer palette notes on decorative art.
- [2026-08-07] cass · confirmed · Hub card skins are STATIC copies of companion cover art
  (docs/assets/covers/*.webp): any sibling poster refresh must also refresh its Driver thumb, or the hub
  silently shows stale art. Water Chem got its living-poster cover the same day (repo PR #18) using the
  same token spec + art pipeline; its hub card question "What's in the water?" is now the real cover
  headline, not hub-authored copy.
- [2026-08-09] cass · confirmed · A sibling can break the DERIVED Driver build without touching the Driver:
  Mosquito's release renamed `effort_week$trap_nights` to `effort_days` AND narrowed it to QC-valid rows
  (`occurred & duration_ok & identity_ok`), so the Driver refresh failed closed at the first site (ABBY was
  alphabetical, not special) while every PR stayed green — because `ci.yml` rebuilds against the sibling
  commits recorded INSIDE `data/cascade.rds` (source-lock), whereas `refresh-data.yml` pulls moving sibling
  HEADs. Two lessons: (1) green PR CI is NOT evidence that the next scheduled refresh will build; the pinned
  and moving lanes can diverge silently, so read a sibling's release notes before its data reaches a refresh;
  (2) when adopting a renamed upstream field, check whether the POPULATION changed too, not just the name —
  here the denominator became a subset, so derived rates move. Fix shape that works: resolve the field
  (prefer the current name, fall back to the old, fail closed on neither, refuse mixed bases across one
  bundle set) and make the codebook sentence conditional on the resolved basis, so the caveat travels with
  the number and the byte gate stays meaningful under pinned siblings. Gotcha: `cascade_meta.rds` records
  `build_script_md5`/`source_adapters_md5`, so ANY build-code edit necessarily fails the exact-reproduction
  gate and needs a regenerated family promoted as a direct child — expect that red, don't "fix" it.
- [2026-08-09] connor · confirmed · Promoting a regenerated Driver artifact family is a TWO-LAYER job, and the
  second layer is easy to miss: after `rebuild_all.R` writes the four data files, EIGHT live registries pin the
  canonical SHA-256 set and fail closed until re-registered — `ci.yml` (inline sha256sum asserts),
  `discharge-f1-inventory.yml`, `test_phenology_adapter_v2.R` ("registered generated-artifact baseline"),
  `discharge_f1_contract.py`, `verify_discharge_f1_inventory.py`, plus the live tables in
  DISCHARGE-FEASIBILITY-SPEC / PHENOLOGY-V2-ADAPTER-SPEC / DRIVER-V2-SYNTHESIS. There is a SECOND-ORDER chain:
  editing DISCHARGE-FEASIBILITY-SPEC.md changes its own registered identity, so `SPEC_SHA256` + `SPEC_BLOB`
  (git hash-object, not sha256) must be re-registered in the three discharge files or the F1 contract fails
  `spec_authority_mismatch`. Never sed the hash globally: dated handoff receipts are HISTORY (rewriting them
  falsifies the record) and `prototypes/` records what it was DERIVED FROM. Also proved: this agent container
  can reproduce the pinned build contract exactly (noble 24.04 == CI), but the closure MUST be installed with
  pak — plain install.packages() omits the Remote* fields and trips "RSPM provenance is not the canonical
  pinned snapshot", while a versioned pak spec (pkg@ver) adds RemoteEtag/RemotePackaged and trips "unexpected
  package provenance field(s)"; install unpinned from the dated snapshot instead.
- [2026-08-09] connor · confirmed · Matching the platform is NOT the same as being byte-compatible. This agent
  container (Ubuntu 24.04.4 noble == CI's runner OS, Posit R 4.5.2, pinned RSPM closure via pak) computed
  byte-identical CONTENT and passed every content contract, yet could not reproduce master's own committed
  `cascade.rds`: 110113 bytes (CI) vs 110122 (container) on `identical content: TRUE` — a ~9-byte deflate-stream
  difference that no gzip/xz/bzip2 level 1-9 sweep could dial in. DECISIVE TEST for any future "can I build the
  artifacts here?" question: rebuild UNMODIFIED master in a clean worktree and diff against its own committed
  artifacts. If that fails, the environment cannot produce publishable artifacts, full stop — do not ship them
  and do not re-register hashes from them. Text artifacts (the codebook CSV) still match, so a diff where only
  the compressed RDS move is the tell-tale signature of an encoding, not content, difference.
- [2026-08-28] cass · confirmed · A third-party basemap can break EVERY app in the suite at once with no
  error, no log line, and no deploy: on 2026-08-28 CARTO began burning an "API KEY REQUIRED" watermark into
  unauthenticated `basemaps.cartocdn.com` raster tiles server-side. The request still returns HTTP 200 and a
  valid PNG, so nothing fails loudly — the map just renders defaced. All nine companion apps were hit on
  FIRST LOAD because every one of them puts `CartoDB.Positron` on its landing/site-picker map; Driver-Cascade
  was untouched only because it ships no Leaflet map. DECISIVE TEST when a hosted map "looks wrong": fetch one
  raw tile with curl and LOOK AT THE IMAGE (`curl -s -o t.png "https://a.basemaps.cartocdn.com/light_all/6/13/24.png"`).
  Do not start from the R package — the two `leaflet.providers` versions in the suite (2.0.0 and 3.0.0) ship
  byte-identical CartoDB/Esri url templates with no `{apikey}` placeholder, and the apps pinning each were
  equally affected, which by itself rules the package out. Referer/Origin/CORS were also ruled out: the same
  watermarked bytes come back with browser headers and a live Connect Cloud referer. GENERAL LESSON: a free
  tile provider is an unversioned, uncontracted runtime dependency of the deploy surface that no manifest pin
  covers — the fix (`Esri.WorldGrayCanvas`) has a shelf life too, because Esri has already announced the same
  sunset for the legacy `server.arcgisonline.com` endpoints. Full record: `docs/SUITE-BASEMAP-INCIDENT-2026-08.md`.
- [2026-08-28] cass · confirmed · "Unwatermarked" is not "usable", and HTTP 200 proves neither. The obvious fix
  for the CARTO watermark — swap `CartoDB.Positron` for the keyless `Esri.WorldGrayCanvas` — was REFUTED by
  measurement after it had already been written down as decided. `Canvas/World_Light_Gray_Base` has had no
  content update since 2021: at z16 it returns a tile with exactly ONE distinct colour (RGB 239,239,239) for
  17 of NEON's 46 terrestrial sites, and SCBI z15/z16 are byte-identical, so the `maxNativeZoom = 16` mitigation
  upscales an already-blank tile and HIDES the defect from an eyeball check. DECISIVE TEST for any basemap
  change: decode the tile and count distinct RGB values at the zooms the app actually uses (the picker's z3-4
  AND the plot map's z13-16) — a single-colour tile is blank, and Esri's "Map data not yet available"
  placeholder is md5 `f27d9de7f80c13501f470595e327aa6d`. Three further traps found the same way: the swap makes
  marker contrast ~8-10% WORSE (three sub-audits asserted the opposite — #efefef is darker than Positron's
  #fafaf8, and every marker palette is darker still); `leaflet.providers` hardcodes a STALE Esri attribution
  ("DeLorme, NAVTEQ") that omits the OpenStreetMap credit the service's own live `copyrightText` requires, so
  the swap trades a compliant credit line for a non-compliant one; and a `grep '"CartoDB'` misses
  `leaflet::providers$CartoDB.Positron` (the object form, used in My Little Inverts) — sweep with
  `-E 'CartoDB[."$]|cartocdn'`. GENERAL LESSON: ask what the PROVIDER serves, not what the wrapper exposes. The
  "there is no keyless dark canvas" claim in the first draft of this incident was false — `Canvas/World_Dark_Gray_Base`
  is real, keyless and labelled; it is simply absent from leaflet-providers. That single mis-framed question had
  already produced a signed-off CSS-invert workstream that was pure waste. Full record + per-role plan:
  `docs/SUITE-BASEMAP-INCIDENT-2026-08.md`.
- [2026-08-31] cass · confirmed · A generated artifact regenerated on the WRONG BASE is worse than one not
  regenerated at all: it looks like progress and it lands on the deploy branch. Breeding Birds `master` head
  `08eb093 "update"` shipped NINE conflict-marker lines inside `manifest.json`'s `files` map, making the file
  invalid JSON and failing every gate that parses it (`verify_manifest.R`, `write_release_stamp.R`, Connect's
  own bundle read) — on the branch Posit Connect Cloud watches. Root cause: `8128680` ran the regeneration on
  `efda16e`, a months-old line with neither the release work nor the change it claimed to regenerate for, then
  was merged without resolving the collision. CHECK `git merge-base --is-ancestor <base> HEAD` BEFORE running
  any regeneration script, and treat conflict markers in a generated file as a production incident, not a merge
  nit. Blast radius was bounded only by luck: `git diff --name-status bb18be3 origin/master` returned exactly
  one line, so the corrupt side could be discarded wholesale.
- [2026-08-31] cass · confirmed · You CAN regenerate a deterministic authority artifact without its runtime —
  but only by reproducing a KNOWN-GOOD one byte-for-byte first. Birds' schema-v3 release stamp (a two-phase,
  self-referential manifest→stamp→manifest contract) was reimplemented outside R and validated by reproducing
  the committed `bb18be3` stamp exactly: same 125 payload files, same receipt digests, same `payload_sha256`,
  same `release_id`. Only then was it applied to the new tree. That is not hand-editing — the implementation is
  checked against ground truth before it is trusted, and a mismatch anywhere aborts. Same technique validated
  the manifest MD5 model (121/121 checksums reproduced). Corollary: a contract digest that EXCLUDES the files
  map cannot move on a source-only edit, so carrying it over verbatim is provable, not assumed.
- [2026-08-31] cass · confirmed · A free-tier API key is a runtime input, so validate it like one. The CARTO
  basemap key rides in the tile URL via `sprintf()`; a value pasted into Connect Cloud's Variables field with a
  TRAILING NEWLINE interpolates straight into the URL and every tile request fails — the map goes BLANK behind
  an otherwise-working Leaflet frame. Note the asymmetry that makes this nasty: a MISSING key is loud (CARTO's
  "API KEY REQUIRED" watermark, the incident that started all this), a MALFORMED key is silent, and neither
  errors or logs. Tile URLs travel over the Shiny websocket, so it is invisible from outside the container.
  Fix is three characters of defence — `trimws()` plus `grepl("^[A-Za-z0-9_-]+$", key)` — so a padded paste
  still authenticates and a mangled one degrades to a working fallback instead of nothing, plus a `message()`
  in the fallback branch so the next occurrence is one log line rather than a blank rectangle. GENERAL LESSON:
  when a human pastes a value into a settings box, the code owns the whitespace. Full record:
  `docs/SUITE-BASEMAP-INCIDENT-2026-08.md` §10.3.
- [2026-09-24] cass · confirmed · A NAMED package snapshot is not a PINNED package. The rebuild workflows
  set a dated PPM URL, yet on a cache miss pak built metafor 5.2-1 while the committed family carried 5.0.1.
  Values were bit-identical, but `metafor_version` is persisted in `cascade_meta.rds`, so the BYTES moved.
  Any package whose version is written into a byte-gated artifact must be pinned by `pkg@version` in every
  install line that can build that artifact. Check the persisted toolchain attributes when diffing a
  regenerated family, not only the values.
- [2026-09-24] cass · confirmed · A fail-closed build hides drifts in series, so record every failure a
  side-branch run reveals, even when that branch is abandoned. The Vegetation plot×event change was first
  hit on 2026-08-09 by an unmerged branch's regen run and went unrecorded for six weeks, behind PUUM.
- [2026-10-20] lead+opus · confirmed · The MSC plot-catalog method carried to a Shiny app whole: one card
  per surface, keep / fix / simplify / move / remove, the one-breath rule, the counts-first line and the
  four plain lines. Two Opus lanes editing one server.R in named regions with Edit only collided nowhere;
  the lead cut ui.R first as the id contract. The runtime integrity check means every local test of a
  changed deploy file needs `trusted_publish.py update-manifest` first, and a lane must run it in a copy.
- [2026-10-20] lead · gap · DEFAULT_SITE's "has green-up" guard meant the owner's SRER default never fired
  (the app opened on SCBI); a default rule that depends on data coverage needs a test that the default
  actually resolves to the settled site.
- [2026-10-21] twinblade · gap · Re-anchoring a seal to a frozen SHA must respect each consumer's sandbox:
  the Discharge F1 contract/acquirer/verifier ban subprocess (AST-tested, token-bearing process), so
  they hash a read-only copy the workflow materializes with git cat-file; sparse checkouts are blob:none,
  so read the frozen blobs before `git remote remove origin` or the later cat-file has no promisor.
- [2026-10-21] maze · gap · a rebuilt candidate can lose coverage silently (mosq 413->200, bird 2025 dropped) while every contract passes; gate each product on finite site-years, sites and max year against the committed baseline before staging (scripts/check_coverage_regression.R), with overrides keyed to the exact candidate sibling commit so they cannot carry over. Locally, rebuild_all.R stage 4 fails on this Mac (metafor/tie check), so export the stage-1 bundle from a scratch copy to exercise the gate.
- [2026-10-21] neonize · gap · Header comments in R/cascade_helpers.R, scripts/build_cascade.R and scripts/cascade_meta.R are NOT free to edit: their md5 is locked into the cascade.rds / cascade_meta.rds lineage (global.R .expected_local_build_paths and .expected_local_meta_paths), so a rename sweep must skip them or ship with a data rebuild; and a longer app name in a nowrap top-bar h1 overlapped the action buttons at 320-414 px, so measure the top bar after any title change.
- [2026-10-21] neonize · confirmed · A per-event source (Vegetation v2) adapts cleanly by building one-row-per-plot design tables from the selected events and feeding the UNCHANGED legacy classifier and stand helpers per channel (41/41 sites match the science owner within 3e-15). Two traps: "plots with an admissible event" includes recorded-absence plots that carry no rows (CPER 42 vs 13 record plots), so count area-eligible among record-bearing plots or n_plots <= eligible <= record breaks; and a manual stage-1 build_cascade.R needs CASCADE_GENERATION_ROOT/TOKEN plus a staged dir with no leftover .cascade-source-snapshot*.
- [2026-10-21] cass · confirmed · A sibling's held state judges the sibling's estimand, not ours: NEON VST
  held_opportunity_unknown mixes four reasons and a first-check short-circuit hides later gates, so admit by
  reason, re-apply the skipped gates, and treat status-only rows (Removed) and explicit absences as census
  evidence, or removed trees come back from an older survey (KONZ_059).
- [2026-10-21] cass · gap · Exact parity on sum()-based values is platform-bound: arm64 R has no long double
  while the CI ubuntu-24.04 runner does (6.4e-14 drift), so prove byte parity in CI only and compare locally
  with a 1e-10 relative tolerance.
- [2026-10-21] hk · gap · Carrying stems forward across surveys resurrects trees a later census never
  re-recorded: at SOAP_059 25 of 26 trees alive in 2015 have no row in the 2023 post-fire survey, so the suite's
  "death is never an absent row" claim is false there. Admit a pre-2020 held survey only when it has rows for
  the channel, or an empty survey erases a full census (JERC 29 -> 19 plots).
- [2026-10-21] lead · confirmed · Anchor artifact-hash seals to a frozen commit, not to working-tree bytes:
  after every registry read SEAL_FAMILY_SHA through git cat-file, a manifest-changing PR passed all seven CI
  checks with no re-registration. A test that mutates a copy of a read-only frozen family must copy content
  only (shutil.copyfile, not copy2), or the write fails on mode 0444 in CI and passes on a laptop.
- [2026-10-21] cedar · gap · VST presence is per growth form: saplings and small trees ride on treesPresent,
  so a shrub/sapling-channel presence test needs the joint rule; targetTaxaPresent=N is overloaded (no stems,
  or below the 10% cover sampling threshold), so never read it as absence; status-only rows prove a zero state
  only when they account for every previously live individual. Name an audit count for what it counts: a
  "disturbance" hold count built from samplingImpractical codes mostly counted snow and close-out holds.
- [2026-10-22] twinblade · gap · A rename PR must grep the post-deploy smoke markers too: #77 renamed the cover
  while scripts/post_deploy_smoke.sh still defaulted to "NEON Response Atlas", so the first healthy deploy after
  #80 would have opened an outage issue; pass the markers explicitly in post-deploy.yml.
- [2026-10-22] twinblade · confirmed · built_when proves the data, not the code: prove a deploy's revision by the
  md5 of the served www/ assets against the merged files (asset_url's ?v= is a file mtime, not a revision).
- [2026-10-22] twinblade · gap · A "graph unchanged" guard that compares an in-memory object with itself can
  never fire; re-read the written bytes from disk before os.replace, and prove it with a fixture that injects a
  bad render. In a workflow, fetch Actions job logs with curl: gh 2.98 refuses logs with escape sequences.
- [2026-10-22] grinch · confirmed · Replacing a slogan h2 with a plain label can make it repeat its kicker word
  for word; after a heading change, read the kicker and the h2 together on the rendered page.
- [2026-10-22] neonize · gap · htmltools puts whitespace between inline children, so p("a ", tags$a(..), ", b")
  renders "link , b"; build linked running text as one HTML string and check the rendered page, not the source.
- [2026-10-22] neonize · confirmed · Pin cards port into a Plotly-only app with no new www file: pass the card
  HTML through htmlwidgets::onRender(data=), bind in that callback (it re-runs after every purge), key cards on
  customdata, and give keyboard users an existing picker as the open path.
- [2026-10-22] neonize · wrong · The Atlas copy said "NEON and Daymet weather", but the build reads only the
  Small Mammal app's NEON tower overlays (DP1.00002.001, DP1.00044.001); check a data-source claim against the
  build code before repeating it.
- [2026-10-22] cass · gap · Pinned sibling bundles record no release, DOI or schema, so a provisional label
  cannot come from them: date it from NEON's release coverage (RELEASE-2026 observational data through 2024-12)
  and update that constant when RELEASE-2027 publishes.
- [2026-10-22] cass · confirmed · Dropping the provisional 2025 year would change no link, vote or pooled result
  (2025 carries only climate, bird_index with no prior, and fruiting), so the Atlas keeps it and labels it.
- [2026-10-26] neonize · pattern · When a sibling's bundle change alters an estimand, carry the basis in the
  artifact's own signal row (here mammal_cpue unit "per 100 TN" vs "CPUE anomaly") and let the UI and the
  contract tests key on it; a builder edit then needs no new meta element, and the schema1 path stays byte-identical.
- [2026-10-26] neonize · confirmed · Vegetation contract v3 relabels without moving the estimand (all 41 sites equal v2) but
  joins hold reasons ("samplingImpractical is missing; dataCollected=partial reviewed as ..."), so reason matching stays per contract.
- [2026-12-04] neonize · gap · Coverage-gate overrides key to exact sibling commits, and on 2026-12-04 five of seven sibling heads moved in two hours (Small Mammal three times with an unchanged `data/` tree), so an override row is stale by the time anyone merges it; take the rows from a `publish` false run, merge them, and dispatch the publishing run at once.
- [2026-12-04] neonize · wrong · "46 site-years lost = one provisional year per site" was a guess the bundles refuted: the mammal 46 were index-gate years trapped in 1 or 2 months (2015 to 2024, none in 2025), and of 60 lost precip site-years 46 fell to the 90%-of-days rule and only 14 to the release cutoff; attribute a coverage drop by diffing the site-year keys and the source months, never by the arithmetic of the totals.
- [2026-12-04] neonize · confirmed · A dated `RSPM` alone does not freeze installs: `setup-r` adds a moving CRAN mirror and pak takes the newest version of a bare direct ref (shiny 1.15.0, 2026-11-20). Set `cran:` to the same snapshot on every `setup-r` step and drop the version pins; a pin on a version the repos serve as current leaves `pkg@version` in RemotePkgRef, which the manifest policy rejects (Atlas run 47455002229, then green run 47468646558).
- [2026-12-04] neonize · confirmed · Key a coverage-gate override to a digest of the sibling inputs the build records (`meta$source_inputs`: path, md5, bytes), not the sibling commit, and put the signal in the key: six of seven siblings then moved commits in 35 minutes with byte-identical `data/sites` and `data/env`, and all ten rows written against the earlier commits still matched, while `precip` and `precip_monsoon` both refused `max_year` 2025 to 2024, so a product-level key printed two identical rows. An empty approver or date must mean "awaiting approval" and bypass nothing.
- [2026-12-05] neonize · gap · The Atlas's `rebuild_all.R` cannot finish off the CI runner (stage 5's manifest policy admits only the Ubuntu 24.04 Posit Package Manager builds; a branch that leaves that policy alone stops there on a Mac, and unmodified `master` stops one stage earlier, at an arm64 tie fixture), so a branch that changes the bundle schema cannot carry its own artifacts until `regenerate-artifacts.yml` is dispatched on it, and `ci.yml` fails at the boot step until then. Prove the change in a scratch stage (the repo's own stage writers with a scratch token, plus `trusted_publish.py update-manifest` on a copy of the manifest), label every number "not canonical bytes", and say first in the hand-off which workflow the lead has to dispatch.
- [2026-12-05] neonize · confirmed · Swapping the weather source changes the test, not only its coverage: NEON gauge and Daymet seasonal rain agree within a site at a median r of 0.74 for July to September (19 sites, lowest -0.15 at SJER), and at SRER the gauge read 164 mm for July to September 2020 where Daymet reads 24 mm. Report a before and after r as two different tests, and pin the stated driver, lag and wording in the contract test, never the r (the design's +0.73 over 8 pairs was the Small Mammal feed's series; the Atlas's own series reads +0.66 over 9).
- [2026-12-05] neonize · confirmed · To find what a big removal left behind, list the functions the old tree defined that the new one does not (`git show HEAD:<file>` against the file) and grep the whole tree for each removed name and each retired CSS class: that found a comment still naming the deleted `site_links()` and five dead `.biome-tag` rules that no markup used, none of which a test or a screenshot could show.
- [2026-12-05] neonize · confirmed · Before saying every `ci.yml` command passes, grep `ci.yml` for each path in the diff: here only the `rebuild-contracts` job runs the changed files; the Discharge, Inverts and Seal jobs check out frozen revisions and hash the blobs at `SEAL_FAMILY_SHA`, so a schema change or a data refresh leaves them alone, and Seal-2's sparse checkout asserts `scripts/build_cascade.R`, `scripts/cascade_meta.R` and `scripts/rebuild_all.R` are absent. Run the first step twice, in a scratch stage that should be green and in a copy of the branch head that should fail only where the old artifacts cannot satisfy the new code, and put both in the pull request.
- [2026-12-05] neonize · confirmed · Before explaining why the Atlas and an app disagree, rebuild the OLD code on the NEW sibling commit as a control: phase A's code on the Small Mammal app's current commit already read SRER at r = +0.73 over 8 year-pairs (the app's own number), so the Atlas's +0.66 over 9 came from an older copy of the app's bundle and not from the adapters, and switching to the app's feed was right but did not produce that gap. Then dry-run the coverage gate (the committed bundle against the scratch build) before committing: a thin-year rule the apps apply left 10 to 13% fewer site-years for three products and pushed the bird feed's last year back from 2025 to 2024, so the gate refused four rows honestly, and the answer is a person's signature in the overrides file, never a looser gate. A QC screen keyed to the old scale (log1p of a pooled rate) must be re-keyed when the index becomes a difference that goes negative; recompute its base rate before and after (small mammals 3.7% to 3.4% of eligible site-years) and read the sites it now lists (SRER 2017 and 2022 are real booms with 3,869.5 and 1,248.5 trap-nights).
- [2026-12-05] neonize · gap · Adding an approved sibling breaks every step that reads the committed bundle's own provenance: once `SOURCE_LOCK` lists nine products, `workflow_guard.R source-lock` refuses a committed family that records seven, so `regenerate-artifacts.yml` with `pinned` cannot build that head and `current` has to take its sibling list from `workflow_guard.R approved-sources` (as `refresh-data.yml` already did); the branch's `ci.yml` stays red at the source-lock count until the regenerated family is promoted, and that is by design, not a fault to patch.
- [2026-12-05] neonize · over-flagged · A Playwright element screenshot of an element taller than the viewport drew the Atlas's fixed, off-screen skip link over the aquatic picker at 390 px; in the live viewport the link sat at top -59 px with focus on the tab, so it was a capture artifact. Read the element's live rect and `document.activeElement` before filing an overlap seen only in a tall element shot.
- [2026-12-05] neonize · wrong · A card line written for the count across sites ("Stated with low confidence, so it is not counted in any tested verdict.") turned false the day a per-site tally began counting those same leads (80 of the 107 it counts are low confidence), and a "0 supported" tally read as "no weather signal" until a second sentence, counted from the bundle, said none could qualify (all 16 records of ten or more year-pairs stated with low confidence). When a new count is added, reread every sentence that says what a row is or is not counted in, and make any "why" sentence conditional on the bundle, with a fixture for each branch.
- [2026-12-06] neonize · gap · A feed's `release` attribute is free text: the Water Chemistry feed states "RELEASE-2026, and PROVISIONAL from 2025-01-06", so the Atlas's This site data-through line printed "NEON RELEASE-2026, RELEASE-2026, and PROVISIONAL from 2025-01-06" and ran to Nov 2026 at land sites, while every bundle comparison (tiers, tallies, each data part to 1e-12) passed; when a new feed is read, check each page line built from feed attributes against that feed's own values before the regeneration is dispatched, since any fix after it costs another regeneration.
- [2026-12-06] neonize · gap · A smoke check that regexes rendered Shiny HTML needs `(?s)`: htmltools puts a tag's children on new lines, so `<p class="data-through">.*?</p>` matched nothing on the Atlas aquatic card, and a per-site check written as "refuse more than one line" passed on zero; assert the exact count the data implies (one line wherever a measure has a year on file), and scope any line that spans products to the products measured at that page's kind of site.
- [2026-12-06] neonize · confirmed · To choose which README screenshots a change moved, first render the old head with the same Playwright script, viewport, theme and JPEG quality: on the Atlas the render of 312c1e3 matched all nine committed JPEGs byte for byte, so a byte compare of the promoted render named exactly the two shots the data-through line changed (hero, site panel) and left seven untouched, with no eyeballing and no churn.
- [2026-12-06] neonize · gap · When a page helper is applied at a listed set of call sites (here `climate_nbsp()` on the Atlas), sweep every container that draws the same text, not only the listed ones: a 320 to 440 px sweep took the listed places from 469 broken statistics to 0, yet the same OSBS setting fact ("13 °C") stayed plain in the hero and the This site summary while bound in the card, and the year detail under the scatter still broke "15.9 °C" at 375 px; list such places for the lead rather than widening the brief.
- [2026-12-06] neonize · gap · A version-bump doc sweep that greps only the outgoing version misses older strings: the Atlas METHODS line naming the driver table in use said 2026-12-1 through the 2026-12-3 release and the first 2026-12-4 sweep, while README and the new section said 2026-12-4; grep every `version 20YY-MM-N` in present-tense text against the current one, and leave the lines that name the release that made a change.
- [2026-12-06] neonize · gap · A report-only gate section can stay blind for a whole release: the Atlas coverage gate's result section keyed on `from`, `to`, `verdict`, `sites` and `k`, columns the Atlas's tables never had, so every real run printed "No site-pairing comparison" and would have hidden the ground-beetle switch's two tier moves; test such a section on a copy of the committed artifact with one known move put in (one lead's tier, one pooled row's count), and require the move in the report on a pass and on a refusal.
- [2026-12-06] neonize · gap · A zero that rests on missing rows is not a measured zero: the Ground Beetle feed rated DSNY 2013 and OSBS 2013 at 0 per 100 trap-nights over 3,654 and 2,506 trap-nights because the bundle keeps carabid sorting rows only and cannot tell "sorted, none" from "no sorting record"; the producer holds no rate for such a year (thin, NA, a note), and the Atlas refuses a tested ground-beetle zero, so a Ground Beetle feed that brings one back stops the build at stage 4 (no other feed is gated for this; the playbook's "The yearly feed" states the rule for all of them).
- [2026-12-06] neonize · gap · Hand-written About text that names a hold goes stale when a release lifts the hold: the Atlas About said the monsoon-desert plant rows and "some yearly numbers" were held as not ready while the family held none; `scripts/smoke_app.R` now matches every "held as not ready" clause on the About tab against the cards' `not_ready` tiers, and fails on master's family and on the unfixed text.
- [2026-12-06] neonize · gap · A feed note on a row that is not thin reached no reader in the Atlas: the timeline and scatter pin cards and the One link year detail printed a note only for a thin year, and no export carries the `note` column, so a producer's caveat on a tested year (the Ground Beetle 2023 plot cut) was a mark nobody could see; before resolving a hold on "the feed carries a mark", find where the mark reaches the page. The year detail now prints it ("Note from the <app> app: ..."), and `scripts/smoke_app.R` reads one case per product.
- [2026-12-06] neonize · gap · A smoke check that takes the first case per product cannot be the evidence for one named case: the Atlas note-line check picks each product's first noted tested year, so the runner's log showed JORN 2018 ("3 traps per plot from 2018") and no 2023 beetle row the lead wanted to read; when a reviewer must read a specific line in a CI log, the check has to select that case by rule (for example the latest noted year per product), or the line is read in a scratch run and labelled as such.
- [2026-12-06] neonize · gap · Relabelling a METHODS section as measured on a new family obliges re-measuring every number in it, not only the ones the change moved: the Atlas count-across-sites section still said green-up 14 of 17 with 2020 and 2021 left out (a 2026-12-05 scratch number) while every promoted family since held 16 of 19; it surfaced only because the promotion rewrote the section's "Measured on" line.
- [2026-12-06] neonize · gap · htmlwidgets serializes a widget's data with jsonlite, which renames a repeated list name `<key>.1`, so a second pin card under the same key never reaches the browser: the Atlas timeline built a no-value card for every year and then the thin card under the same key, and a tapped hollow point opened the no-value card with a NaN leader line (since `acdb839`, found in PR #92). Read cards in a smoke check by the key the browser looks up, and build one card per drawn point.
- [2026-12-06] neonize · wrong · A check that counts the points a chart draws must apply the chart's own drawing rule: the Atlas timeline draws a series through `zscore()`, which gives NA when every value is equal, so a smoke oracle that took thin years with a value on series of three or more values expected 288 thin cards where 282 are drawn (6 sit on introduced-cover series that are 0 in every year at BARR, HEAL and TOOL), and a count of thin keys holding a no-value card gave the lead 293. Count drawn points by the plot's rule (three or more values and sd > 0) or read them from the built widget.
- [2026-12-09] neonize · gap · A native `<select>` cannot be driven by ArrowDown or Enter in headless Chromium, Firefox or WebKit on macOS (the menu is native and never opens); only type-ahead (a digit) commits a value and fires `change`, so measure a select-based keyboard path by type-ahead and say the arrow path is unmeasured, and scroll with `behavior: "instant"` before reading a Plotly point's pixel position (a smooth scroll moved the Atlas chart under a tap that then opened no card).
- [2026-12-09] neonize · gap · Shiny 1.14 sets `aria-live="polite"` on every bound output container that has no `aria-live` of its own (measured on the Atlas: `#scatterDetail`), so a live region rendered inside a `uiOutput()` is nested in Shiny's; put a picker's live region in `ui.R`, outside the output, and when a `renderUI()` redraws the select whose change triggered it, put focus back on the new select on `shiny:value` or the keyboard user lands on `<body>`.
