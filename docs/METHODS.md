# NEON Cross-Product Response Atlas: methods, limits and project notes

The long-form methods and measurement limits. The README is the quick start. The counts quoted
here were measured on 2026-12-05 from scratch builds on macOS (Apple silicon) with R 4.5.2, against
the sibling commits each build records (`meta$source_products`). The phase B tables (the feed switch)
read the four yearly feeds as committed that morning and the other three siblings' bundles of
2026-06-24; the section on the climate layer 2026-12-3 and the counts across sites read all nine
siblings' watched branches as merged that evening. No such build is the canonical family: the
canonical bytes come from the CI runner, and these counts are measured again when the family is
promoted. The ground beetle section and the count across sites were measured on the family promoted
on 2026-12-06 (the CI runner's build, run 47714264505). The app and its downloads always show the
current values.

## Scope

An exploratory atlas of direct weather-response associations across the suite's nine NEON products.
Seven are measured at land sites (small mammals, breeding birds, plant diversity, vegetation
structure, plant phenology, mosquitoes and ground beetles), and the atlas **lines those seven pinned
inputs up** at shared terrestrial field sites on a common annual calendar. Six of them (small
mammals, plant diversity, vegetation structure's tree growth, birds, mosquitoes and ground beetles)
are the yearly numbers each app publishes in its own committed feed; green-up and the vegetation stand
context come from the apps' committed site bundles. Water chemistry and aquatic invertebrates are
measured at NEON's aquatic sites, whose codes differ from the land sites. They are read from their own
feeds and shown as context at those sites, never paired with a land site and never counted across
sites.

## Construct warning and design history

> **Construct warning:** the current measurements do not supply a defensible annual production/seed-resource rung or
> a mediated-path test. The layered display is a co-display of candidate bottom-up pathways, **not a tested trophic cascade**.

> **Design history and future requirements:** [`docs/CASCADE-ROADMAP.md`](CASCADE-ROADMAP.md) is
> a historical expansion roadmap, not current product documentation. Its older chain proposals are
> retained to show what would have to be remeasured and prospectively registered before any future
> sequential or mediation analysis could be defended.

## What changed in December 2026

Until December 2026 the Atlas held twelve fixed pairings of its own, read weather from the monthly
NEON tower and rain-gauge series in the Small Mammal bundle, and grouped sites by a keyword in their
one-line description. Four things were wrong with that.

- Weather was missing for most site-years. A season with a missing month cannot be totalled, so
  annual rain existed for 108 site-years at 18 sites and July to September rain for 148 at 19.
- The same twelve pairings were shown at every site, whatever its climate. Santa Rita is a monsoon
  desert, and it was read against the same list as a boreal forest.
- The list of pairings was the Atlas's own, and each product explorer had another.
- The yearly numbers were the Atlas's own too, built from older copies of each app's bundle. At
  Santa Rita the Atlas read small mammals after July to September rain at r = +0.66 over 9
  year-pairs ("no clear link") where the Small Mammal app read +0.73 over 8 ("suggestive").

The rework changes four things.

- **Weather is Daymet.** Every window is read from `data/climate.rds`, the suite's Daymet bundle, so
  every season is complete at every site.
- **Each site has a climate setting**, set by rule from its 1991 to 2020 normals.
- **The Atlas holds no driver list of its own.** The suite's table of stated drivers
  (`data/driver_priors.csv`, version 2026-12-4) says, for each climate setting and each yearly
  measure, which weather window is expected to matter, in which direction and how far ahead, or
  that no weather driver is expected.
- **Four yearly numbers are the product apps' own.** Small mammals, plant species and introduced
  cover, birds and mosquitoes are read from each app's committed feed (next section), so a site-year
  reads the same in the app and here. Green-up, ground beetles and vegetation structure were then
  still computed in the Atlas from the siblings' site bundles; tree growth joined the feeds with the
  climate layer 2026-12-3, and ground beetles on 2026-12-06 (below).

Site-years with a value, of 598 possible (46 sites, 2013 to 2025):

| Weather window | Before: NEON tower and gauge | After: Daymet |
| --- | --- | --- |
| Annual temperature | 326 at 44 sites | 598 at 46 sites |
| Annual rain | 108 at 18 sites | 598 at 46 sites |
| March to May temperature | 351 at 45 sites | 598 at 46 sites |
| October to March rain | 119 at 18 sites | 598 at 46 sites |
| July to September rain | 148 at 19 sites | 598 at 46 sites |

Six windows are new and complete at every site: pre-season temperature, October to May rain, April
to September rain, June to August temperature, August to November rain and peak snow water. The
snow-free date exists only where Daymet models a snowpack to melt: 239 site-years at 19 sites.
Annual rain and annual temperature stay in the table of signals and are never a stated driver.

## The ground beetle feed 2026-12-06

Ground beetles are read from the Ground Beetle Tracker's own feed (`data/annual_signals.rds`, the
same contract as the other feeds), with the units and wording the beetle specialist signed on
2026-12-06. The Atlas's own beetle rate (`ann_beetle()` in `scripts/build_cascade.R`) is gone. Its
trap-nights counted only plot-bouts with a catch, so a plot-bout that caught nothing added no effort,
and the two stated beetle rows (July to September rain at SRER and JORN) were held as not ready.

- **Activity.** Ground beetles caught per 100 trap-nights, counting every sampled plot-bout including
  those that caught none, with plot-bouts whose traps stayed open more than 21 days left out of both
  the catch and the trap-nights. Catch reflects how active beetles are as well as how many there are.
  A year the app marks thin is drawn and left out of every test.
- **Richness.** The feed's rarefied richness, the species expected among 50 beetles named to species,
  is in the site's annual data as `beetle_richness`. It is a within-site index: it is never drawn on
  the timeline and never tested. At Guanica (GUAN) it is blank in every year, and the site's annual
  data say why, from the feed's own notes: too few beetles were named to species in any year.
- **A year with no carabid record.** The beetle bundle keeps only carabid sorting rows, so it cannot
  tell a sample sorted with no carabids from a sample with no sorting record. The Ground Beetle app
  gives such a site-year no rate, as it already did for a year with no usable trap-nights (YELL 2022,
  TALL 2020). The Atlas adds no rule of its own; its contract test refuses a family in which any
  tested beetle activity value is zero.
- **A partial season.** Since 2026-12-15 the Ground Beetle app also marks thin a year whose missed months
  usually hold at least half of the site's trap-nights, and its note names those months. Six tested
  site-years left the tests (DELA 2017, HEAL 2015, KONZ 2015, TOOL 2020, UKFS 2015, WREF 2020; 351 to
  345), at sites where no beetle driver is stated, so no result moved.
- **NEON's 2023 plot cut.** NEON trapped ground beetles on 6 plots per site from 2023; JORN and
  SRER had 10 in 2021 and 2022 (the Ground Beetle bundle). The feed says so in the note of every
  2023 row of both signals, "6 plots per site from 2023", and the 2018 rows say "3 traps per plot
  from 2018"; the One link year detail prints that note under a tested year. Both tested series
  include 2023. On the promoted family, July to September rain against beetle activity at JORN:
  8 year-pairs, 2015 to 2023, r = −0.19, p = 0.648; at SRER: 7 year-pairs, 2016 to 2023,
  r = −0.22, p = 0.588; no clear link at both, the same n, r, p, tier and years as the Ground
  Beetle app's own test. With 2023 left out, JORN: 7 year-pairs, 2015 to 2022, r = +0.15,
  p = 0.756; SRER: 6 year-pairs, 2016 to 2022, r = −0.11, p = 0.700. Neither site changes tier,
  but JORN's r turns from negative to positive, so the low-confidence beetle count across sites
  would read 1 of 2 sites in place of 0 of 2. Over 2017 to 2022, the rate on the 6 plots NEON kept
  for 2023 was 1.087 times the rate on every plot sampled at JORN and 0.971 times at SRER, inside
  the 0.8 to 1.25 band; outside it the Ground Beetle app adds the ratio to the 2023 note ("2023
  plots: 0.53x the old rate"), at BARR, MOAB, ORNL, PUUM and RMNP, where the Atlas tests no beetle
  series. Both series keep 2023.
- **Holds.** No measure is held as not ready now. The `not_ready` state, its colour and its legend
  key stay for a future hold, and the contract test keeps that path tested with a hold the test makes.

## The climate layer 2026-12-4

The suite's climate layer moved from version 2026-12-3 to 2026-12-4 (`R/climate.R`,
`data/driver_priors.csv`, `data/climate_aquatic.rds`, `data/aquatic_settings.csv` and
`scripts/test_climate.R`, byte for byte from the suite release; `data/climate.rds` unchanged). The
release changes wording only. A scratch build on 2026-12-06 (macOS arm64, R 4.5.2), on the sibling
commits of master's family, moved no tier, number, driver, lag or count against that family.

- **Reasons.** Three small-mammal reasons in the table were reworded to say what is expected to
  follow the season's rain. The new text shows under "Why this driver" on the One link card at the
  14 sites of those settings and in the About table. The release's other text edits are aquatic
  table text (four conductance reasons and the desert-stream wait), which the Atlas does not print.
- **One aquatic card line.** The no-driver line for collection density at SYCA now speaks of "a
  three-year record at one desert stream", since the row prints at every site of its setting.
- **A statistic stays on one line.** On a narrow screen a line could break between "r =" and its
  value, between "p =" and its value, or between a number and "°C". The page now puts a no-break
  space there with `climate_nbsp()`, copied from the layer into `R/cascade_helpers.R`, because the
  layer is a build input and is never deployed (`scripts/test_helpers.R` requires the copy to give
  the layer's bytes on every line stored in the bundle). It is applied only where `server.R` draws a
  line: the setting fact in the hero and the This site summary, the land card, "The season in
  context", the aquatic cards, the measures table's result, the pooled detail, the pin card's driver
  row and test sentence, and the year detail under the scatter. The bundle, every download and the
  report PDF keep plain spaces, and `scripts/smoke_app.R` checks both. In a sweep of every width from
  320 to 440 px at SRER and OSBS, a statistic in the card, the season line, the measures table and
  the pin card's sentence broke across two lines in 469 of 4,840 checks (40 statistics, 121 widths)
  before the change and in none after; on BLDE's aquatic cards, 102 of 726 before and none after; in
  the year detail at OSBS and DELA, 46 of 242 before and none after.

## The climate layer 2026-12-3

The suite's climate layer moved from version 2026-12-1 to 2026-12-3 (`R/climate.R`,
`data/driver_priors.csv` and `scripts/test_climate.R`, byte for byte from the suite release;
`data/climate.rds` unchanged). With it the Atlas reads all nine product apps.

- **Tree growth joins as context.** The Vegetation Structure feed's yearly trunk diameter growth is an
  eighth measure on every land site's page: 136 site-years at 26 sites, with 68 more the feed marks
  thin. The table states a driver for it at 14 sites and marks it not testable in this release, so
  its rows show the stated driver and the years on file and never an r, a test or a vote ("Not tested
  in this release" on the page, `not_tested` in the bundle).
- **Aquatic context.** Specific conductance and dissolved organic carbon (Water Chemistry) and
  collection density and EPT share (My Little Inverts) are read from their feeds and shown on All
  sites, one aquatic site at a time, with the layer call each app makes: the climate setting at the
  sampling point (`data/climate_aquatic.rds`, `data/aquatic_settings.csv`), the stated driver and
  what the app's own test reads. 136 cards at 34 aquatic sites, 38 of them with a number. Water
  chemistry is a water-year number (October to September, named by the year it ends in), and each of
  its cards says so.
- **The survey month.** The Plant Diversity feed now states each site's usual survey month, and the
  layer chooses the season from it. At Santa Rita (usually August) the summer monsoon rain of the same
  year leads, and the winter rain, which ended before the survey, is counted in the lead's corrected
  p and never listed as a result of its own or given a tier (`p_adj_also_counts` names it). Jornada
  reads the same way since 2026-12-15, when the Plant Diversity app moved its yearly series there from
  the April survey to the late-summer one (usually September). The holds on the
  monsoon-desert plant rows are lifted and `CASCADE_RESPONSE_HOLDS` is gone. Rule (d) uses the same
  month: a same-year plant driver must end by the site's survey month. My Little Inverts states a
  survey month per site too, and the aquatic cards pass it.
- **Low confidence caps the tier.** A lead stated with low confidence reads suggestive at most, and
  its card says why ("because the expectation was stated with low confidence"). The Atlas never
  promotes it. With six or more year-pairs it is still tested at its site and counted in the tally,
  and its card says so in one line: "Stated with low confidence: it is tested at this site and
  counted in the All sites tally, but it can never read supported." Untested (too few years, not
  ready or not measured), the line is "Stated with low confidence, so it can never read supported."
  Across sites it does not vote (below).
- **The tally and the three sentences beside it.** All sites tallies every expected main driver with
  six or more year-pairs by its result, low confidence included. Beside the tally, all counted from
  the bundle by `cascade_tier_tally()`: a first sentence says how many would read suggestive and how
  many opposite by chance alone with no link at any site; a second splits the suggestive results by
  the confidence the driver was stated with, moderate or strong against low, each group beside 2.5%
  of itself with the same rounding (a group with no lead drops its half); a third says what
  supported needs (ten or more year-pairs and an expectation stated with moderate or strong
  confidence) and how many leads qualify, with the chance count for them, and where none qualifies it
  says why instead: no record that long yet, or every record that long stated with low confidence.
  The third changes when the bundle stops bearing it out, so a count of 0 supported is not left to
  read as "no weather signal".
- **Thin years on the scatter.** A year the app marks thin is drawn hollow on the One link scatter
  as well as on the timeline, with its own pin card, and stays out of the test (`link_thin_pairs`).
- **Hurricane Maria.** The weather record at the Puerto Rico sites does not hold Hurricane Maria
  (September 2017). Year-pairs with 2017 weather at GUAN and LAJA are kept, and each card, table row
  and grid cell they touch carries one line saying the record misses the storm.

The table's own edits also move results. Small mammals and mosquitoes at SRER and JORN, and plant
species at MOAB and ONAQ, went from moderate to low confidence; green-up at BARR, BONA, DEJU, HEAL,
NIWO and TOOL went from strong to moderate, which moves no result.

Results over the site-by-measure cells (each site and measure's lead or none row), master's
canonical family against the build of this pass:

| Result | Before (322 cells) | After (368 cells) | Why it moved |
| --- | --- | --- | --- |
| Supported at this site | 2 | 0 | CPER mosquitoes (r = +0.75 over 10 years) and STER small mammals (+0.84 over 10) are stated with low confidence and now read suggestive |
| Suggestive, not settled | 18 | 22 | the two capped leads; SRER plant species (July to September rain, r = +0.78 over 8 years) and JORN plant species (October to March rain, +0.74 over 9), no longer held |
| No clear link | 84 | 85 | JORN introduced cover (October to March rain, r = -0.01), no longer held |
| Opposite to expected | 0 | 0 | |
| Too few years | 14 | 14 | |
| Not ready | 6 | 2 | the four monsoon-desert plant holds lifted; the two beetle rows stay |
| Not measured here | 5 | 5 | |
| Not tested in this release | 0 | 14 | tree growth where a driver is stated |
| No weather driver stated | 193 | 226 | tree growth at 32 sites; SRER introduced cover, which waits for a spring survey |

The JORN plant rows of this table are superseded: see "Plant species in the monsoon desert" below.

The two second rows held at SRER and JORN plant species are gone: at SRER the monsoon became the lead
and the winter row is folded into its corrected p, and at an April survey the layer states no monsoon
row at JORN.

## Climate settings

| Setting | Sites |
| --- | --- |
| Cold desert | 2 |
| Cold, snow-bound | 6 |
| Grassland and savanna | 9 |
| Maritime conifer forest | 2 |
| Monsoon desert | 2 |
| Mountain, snow-fed | 2 |
| Temperate forest | 12 |
| Tropical dry forest | 2 |
| Warm, humid Southeast | 6 |
| Winter-wet, summer-dry | 3 |

The rule reads only the site's 1991 to 2020 Daymet normals: how much of evaporative demand a year's
precipitation covers, the share of the year's rain that falls in July to September and in October to
March, and how many months stay below freezing. It never reads a result. Each site's rule and the
numbers behind it are stored in the bundle (`settings$rule`, `settings$fact`) and shown on the page.
The setting replaces the keyword grouping; `biome_class` and its keyword test are gone.

## The table of stated drivers

Version 2026-12-4 holds 95 rows for land sites: 32 expected main drivers (two of them for tree
growth, which is not testable in this release), 7 second drivers and 56 rows that state no weather
driver (nine of them for tree growth). Of the 32 expected main drivers, 24 are stated with low
confidence, 7 with moderate and 1 with strong. Each row gives its reason, its confidence, its basis
and a source, and every row that states no driver says what it waits for. Three rows are written for
one site (MOAB, TEAK, YELL); all three are second drivers. The aquatic sites have 68 rows of their
own in the same file, which the aquatic cards read.

A row that states no weather driver is a result, and the page shows it with the same weight as a row
with a number. Forest mice follow the seed crop; a perennial understory does not turn over from year
to year.

The table was written by people who had already seen earlier results from these sites, so nothing
tested against it is a fresh test. The page says so beside every count. The bundle records the
table's version and checksum; where the table sits beside the app, boot refuses a family built from
other bytes.

## Yearly numbers from the product apps

Small Mammal Tracker, Vegetation Structure, Ground Beetle Tracker, Water Chemistry and My Little
Inverts (`main`), and Plant Diversity, Breeding Birds and Mosquito Pulse (`master`) each commit
`data/annual_signals.rds` on the
branch they deploy from: one row per site, year and signal, with the app's number, its unit, the
effort behind it and a flag for a year too thinly sampled. The Atlas reads that file at the commit its
source lock records and computes none of those numbers. The feed is a contract
(`neon-annual-signals-v1`) and the build stops on any file that breaks it. The first five feeds
below were read from phase B on and ground beetles from 2026-12-06; tree growth and the aquatic four
joined with the climate layer 2026-12-3.

| Yearly measure | The product app's number | Per |
| --- | --- | --- |
| Small-mammal catch index | Each trapped plot-month's captures per 100 trap-nights minus the site's mean for that calendar month, averaged over the year | trap-nights |
| Plant species | Mean species per 1 m² quadrat in the site's fixed survey bout, or the late-summer survey at monsoon-desert sites | 1 m² quadrat-visits |
| Introduced plant cover | The introduced species' share of relative cover in the same bout, as a mean per plot | 1 m² quadrat-visits |
| Bird detection index | Eligible non-flyover birds per valid six-minute count | valid six-minute counts |
| Mosquito activity | Mosquitoes per 24 trap-hours over field-season night intervals | 24 trap-hours |
| Ground-beetle activity | Ground beetles caught per 100 trap-nights over the year, counting every sampled plot-bout including those that caught none, with plot-bouts whose traps stayed open more than 21 days left out of both the catch and the trap-nights | trap-nights |
| Tree diameter growth (context, not tested) | Live trees of 10 cm or more measured twice, 0.75 to 1.35 years apart, at the same point: each plot's median change, then the median over plots, filed under the year of the later reading | stems remeasured about a year apart |
| Specific conductance (aquatic context) | The median of the monthly medians over each water year (October to September, named by the year it ends in) | sampled months |
| Dissolved organic carbon (aquatic context) | The median of the monthly medians over each water year | sampled months |
| Invertebrate collection density (aquatic context) | In one water type, habitat and sampler per site, each bout's mean individuals per m² (log10) minus the site's mean for that bout season, averaged over the year's bouts | bouts |
| EPT share (aquatic context) | In the same stratum, each bout's share of counted individuals that are mayflies, stoneflies or caddisflies minus the site's mean for that bout season, averaged over the year's bouts; wadeable streams only | bouts |

The aquatic feeds never join the land sites' analysis table. Their rows are kept, thin years
included, in the bundle's `aquatic_long`, and the cards built from them in `aquatic_cards` and
`aquatic_links`. Collection density is not population density, and EPT share is descriptive, not a
condition score.

The feeds also carry six support signals that no stated driver uses. Bird species richness and
mosquito species richness (both rarefied to a fixed effort), ground-beetle species richness (rarefied
to 50 beetles named to species) and the Culex share of the mosquito catch are in the site's annual
download; the pooled small-mammal rate and the pooled mosquito rate (day and
night) stay in `annual_long` only.

**The contract.** Nine columns in a fixed order (site, year, signal, value, unit, effort,
effort_unit, thin, note) and the attributes `contract`, `product`, `release`, `data_through`,
`thin_rule` and `signals` (one sentence per signal); the plant and invertebrate feeds add
`survey_month`, and the build records both in `meta$survey_months`. The
validator (`cascade_feed_validate()` in `R/source_adapters.R`) refuses a file with a missing
required value, a repeated site-year-signal, an effort that is not finite and at least zero, a
missing value on a year that is not thin, a missing value with no note, more than one unit for a
signal at a site (only rarefied richness may differ between sites), a signal the registry does not
name, an attribute outside the contract, or text that is not UTF-8. The registry
(`CASCADE_FEED_REGISTRY`) says which feed signal is which yearly measure; adding one is a commit.

**Thin years.** A year the app marks thin keeps its row. The Atlas draws it as a hollow point on
the timeline and on the One link scatter, each with the app's reason, and leaves it out of every
test, count and average, as the app does: only years that are not thin go into
`climate_driver_test()`. Its value and effort stay in the bundle's `annual_long` table, and its
year-pairs in `link_thin_pairs`; in the analysis table that the exports read, the year is blank.
The exports carry each year's feed note (the contract's `note`) word for word, a thin year's reason
included: `feed_note` on the year-pairs and the unusual-year QC rows, and `feed_notes` as the last
column of the site's annual data and of the report's annual signals, each note after the column it
belongs to (`<column>: <note>`, joined with ` | `), with an empty cell where the app wrote none.

The feed switch of phase B, measured then (the counts did not move with the climate layer 2026-12-3):

| Yearly measure | Site-years before | In the feed | Thin | Used in tests | Sites | Last year |
| --- | --- | --- | --- | --- | --- | --- |
| Small-mammal catch index | 410 | 410 | 46 (26 sites) | 364 | 46 | 2024 |
| Plant species | 430 | 438 | 62 (30 sites) | 376 | 46 | 2024 |
| Introduced plant cover | 430 | 438 | 62 (30 sites) | 376 | 46 | 2024 |
| Bird detection index | 416 | 381 | 1 (STER) | 380 | 46 | 2025 before, 2024 now |
| Mosquito activity | 413 | 413 | 47 (28 sites) | 366 | 46 | 2024 |

Before is the Atlas's own series at the previous commit. The bird count falls partly because the
Atlas held a provisional 2025 year (43 site-years) that the Breeding Birds feed, which ends on
2024-07-16, does not have. Mosquito species richness reaches 44 sites where the Atlas's own series
reached 46.

**What stays in the Atlas.** Green-up (computed from phenology visits) and the vegetation stand
context (basal area) are not read from a feed in this release. They are
read from the siblings' site bundles, and no year of theirs is marked thin. The Atlas's own support
counts for the four phase B feed products (captures,
trap-nights, tag and trap-event audit counts, point visits and bird counts, plant plot and
sampling-unit counts and the Hill q1 and q2 numbers, mosquito total catch) are gone from the analysis table: each measure now has one
effort column from its feed, `<measure>_effort`, in the feed's effort unit.

**The unusual-year data check.** For each site with five or more years, the check lists a year that sits
more than 3.5 robust spreads from the site's usual, so a person looks at its effort. Mosquito and beetle
activity are screened on a log scale; the small-mammal catch index, a difference from the site's usual for
the trapped months that goes negative, and green-up timing on their own scale. Over the eligible
site-years it lists 12 for small mammals at 8 of 41 sites (3.4%), against 15 at 11 of 44 (3.7%) on the
Atlas's own series, and 11 for mosquito activity (3.1%) against 9 (2.2%). At SRER it lists the small-mammal
years 2017 and 2022, two high-catch years with 3,869.5 and 1,248.5 trap-nights behind them; both enter the link.

**Plant species in the monsoon desert.** The Plant Diversity feed keeps one survey bout per site
and year, and states the month of that bout in `survey_month` (since 2026-12-05; it was NA at every
site before). At the two monsoon-desert sites NEON surveys plants twice in some years, and the
stated plant drivers depend on which bout is kept. The layer reads the month: at SRER the bout is
usually in August, so the summer monsoon rain of the same year leads, the card says that rain after
the survey is in that total, and the winter rain is counted only in the lead's corrected p. Since
2026-12-15 the Plant Diversity app uses the late-summer survey at both sites, set by the climate
setting after both seasons had been viewed, so JORN (usually September) reads the same way.
Its April series had stood at October to March rain, r = +0.74 over 9 years, p = 0.028, suggestive,
with an August 2015 survey in it; the late-summer series reads July to September rain, r = +0.37
over 8 years, p = 0.355, no clear link. SRER gains 2024: r = +0.78 over 9 years, p = 0.013, and
0.023 with both seasonal drivers counted. Introduced cover at both states no driver and waits for a
spring survey. Until 2026-12-05 these four rows were held as not ready. The same month
now settles rule (d) at every site, so the same-year plant-species drivers at JORN, MOAB, ONAQ, SOAP
and TEAK pass it. All are stated with low confidence, so none votes.

## One site, one stated link

For each site and each yearly measure the builder calls the suite's `climate_driver_test()`
(`R/climate.R`, the file every product explorer carries) with the yearly series the Atlas holds.
Nothing in the Atlas picks a driver by its correlation.

- **Year-pair.** One year of the weather window set against one year of the yearly number. Where the
  driver is stated a year ahead, this year's rain is paired with next year's number.
- **Under six year-pairs** the page shows the points and nothing else: no r, no line, no direction.
- **The shuffle test.** With six or more, the yearly numbers are shuffled among their years 2,000
  times. p is the share of shuffles whose correlation is at least as large as the one observed,
  counting the observed order as one of them, so p is never zero.
- **No clear link.** p is 0.05 or more. The sign of r still says which way the record leans.
- **Suggestive, not settled.** p is under 0.05 in the stated direction.
- **Supported at this site.** Only an expected main driver stated with moderate or strong confidence
  can reach it: ten or more year-pairs, p under 0.01, a 95% interval clear of zero, and an r that
  still clears zero, in the same direction, with the trend removed from both series. A lead stated
  with low confidence stops at suggestive whatever its record shows, and its card says so. Until a
  driver is supported the page calls it the expected main driver.
- **Opposite to expected.** p is under 0.05 and the direction is the reverse of the stated one.
- **Second drivers.** Where a card states more than one driver, each p is also corrected for all of
  them. A second driver is read on the corrected p and never says more than suggestive. A season
  that ended before a late survey (the winter rain before SRER's August plant survey) is counted in
  the lead's corrected p and is never listed as a result of its own.
- **Not tested in this release.** Tree growth: the stated driver and the years on file, no r.

r is a within-site number. The page never ranks or compares it between sites, and the all-sites
table is never sorted or coloured by it. The 95% interval is the Fisher z interval for r. The
bundle stores r to two decimals and p to three, as the suite method does.

**Pre-season temperature.** The window green-up is tested against ends in the month the site's
median green-up day falls in and covers that month and the two before it, the window Menzel and
others (2006) used. Where green-up falls early in its month, the window's last month includes days
after green-up. At the 40 sites with green-up years the window comes from the site's own median; at
the other six it is the window the setting states. Green-up itself is a timing index computed in the
Atlas from NEON phenology visits, not a date published by the Plant Phenology explorer.

**Thin years.** Every year with a value enters the test, except a year the product app marks thin
(a year NEON sampled much less, such as 2020 at many sites): it is drawn hollow and left out. Where
the yearly number is computed in the Atlas (green-up, vegetation structure) no year is marked
yet. The count across sites repeats itself with 2020, and with 2020 and 2021, left out
(below).

## The count across sites

A stated link is one measure, one kind of driver (water, temperature or snow), one direction and one
timing. The same link stated in several climate settings is one question, and each site answers it
with its own setting's window.

- **One vote per site:** did r go the stated way. The size of r plays no part. A site under six
  year-pairs does not vote, and a stored r of zero abstains.
- **Who votes.** A site votes only where the link is its setting's expected main driver, written for
  the whole setting, stated with moderate or strong confidence, on a yearly number that is ready to
  read, with a driver that comes first: a lag of a year or more, the pre-season window for green-up,
  or a same-year window that ends by the month the measure is usually taken (the site's survey month
  from the Plant Diversity feed for plant species and introduced cover; June for birds, September
  for ground beetles and mosquitoes). Tree growth is not tested in this release and enters no count.
- **Five or more voting sites:** an exact one-sided sign test, corrected (Holm) across every link
  tested this way under one version of the table. The page prints the size of that family.
- **Three or four voting sites:** the count only. **One or two:** the sites by name, each with its
  own result, and no count sentence.
- **Holds across sites** needs a corrected p under 0.05, most sites going the same way with the
  trend removed, and most NEON domains going the same way. Sites in one domain share weather years,
  so the domain count guards against counting one pattern many times.
- **Low confidence.** Rows stated with low confidence do not vote: they are shown as counts under
  "Stated with low confidence, not tested across sites", with no sign test across sites. Their
  sign-test p is in the pooled download only, in a column marked exploratory. Each site's own test
  still counts in the per-site tally.
- **Not ready and none.** A link whose yearly number is not ready is listed and nothing is counted.
  A row that states no weather driver is outside every count and has its own line.

Measured on the family promoted on 2026-12-06 with the ground beetle feed (the CI runner's build,
run 47714264505). A value in brackets is the one before it, where it moved: on the build of the
climate layer 2026-12-3 for ground beetles and the totals they enter, in phase B for the rest.

- One link is tested. Green-up came earlier after a warmer pre-season at 22 of 24 sites with six or
  more years: exact one-sided sign test p = 301/2^24, about 0.00002, in a family of one; 22 of 24
  with the trend removed; 10 of 11 NEON domains; the other way at GRSM and NIWO. Until December 2026
  this read 15 of 18 with NEON tower annual temperature. That number is retired, not corrected.
- Two links are named by site: plant species in years with a wetter October to March at JORN
  (suggestive: r = +0.74 over 9 year-pairs, p = 0.028), and introduced cover in years with a wetter
  October to May at MOAB and ONAQ (no clear link at both). [Small mammals the year after a wetter July
  to September and mosquitoes in years with a wetter July to September were named at JORN and SRER;
  version 2026-12-3 states both with low confidence there, so they are counted below.] The SRER
  small-mammal card still reads the Small Mammal app's number: July to September rain the year
  before, r = +0.73 over 8 year-pairs, p = 0.046, suggestive, now stated with low confidence.
- Counted across sites with no sign test, at low confidence: small mammals after rain in the stated season 12 of 14
  [10 of 12]; green-up after a warmer pre-season 5 of 7; mosquitoes with a warmer June to August 5 of
  6; mosquitoes with rain in the stated season 26 of 34 [24 of 32]; birds 2 of 5; plant species with
  rain in the stated season 9 of 13 [6 of 10]; introduced cover in years with a wetter October to
  March 0 of 1, at JORN [held]; ground beetles in years with a wetter July to September 0 of 2, at
  JORN and SRER [not ready].
- Each site on its own: of the 109 [107] expected main drivers with six or more year-pairs, 0 are
  supported, 22 suggestive, 87 [85] show no clear link and 0 run opposite to what was expected. By
  chance alone, with no link at any site, about 3 of these 109 would read suggestive and about 3
  opposite. Of the 27 stated with moderate or strong confidence, 8 read suggestive, where fewer than
  one would by chance; of the 82 [80] stated with low confidence, 14 do, where about 2 would (0.025 x
  27 = 0.675 and 0.025 x 82 = 2.05, rounded as in the first sentence). The two added are the ground
  beetle leads at JORN and SRER, both no clear link.
  None can read supported: that needs ten or more year-pairs and an expectation stated with moderate
  or strong confidence, and all 16 of these with ten or more year-pairs were stated with low
  confidence.
- No weather driver leads at 30 of 46 sites for small mammals, 4 for green-up, 30 for plant species,
  43 for introduced plant cover [42], 44 for ground beetles, 2 for mosquitoes, 41 for birds and 32
  for tree growth.

`data/cascade_meta.rds` holds, for every tested link, the same count with the years NEON sampled
less left out: 2020, and 2020 with 2021. A site left with under six year-pairs does not vote in that
count. For green-up the counts are 22 of 24 and 16 of 19 (five sites fall under six year-pairs).
The file holds no pooled correlation and no p: r is never averaged between sites, and the build
loads no meta-analysis package.

## What is not ready to read

No measure is held as not ready in this release.

- **Tree growth** is not held but not tested: the suite table marks it not testable in this
  release, so its 14 stated rows show the driver and the years and no result.

One switch holds a measure everywhere (`CASCADE_RESPONSES$ready` in `R/cascade_helpers.R`; no
measure is held today). The contract test pins it, and a hold is lifted by a commit, not by the data.
A held row shows its driver and its years and no result. Ground beetles were held this way until
2026-12-06, when the Atlas began to read the Ground Beetle app's rate, which counts every sampled
plot-bout. The per-setting holds on the two plant
measures in the monsoon desert (`CASCADE_RESPONSE_HOLDS`) were lifted on 2026-12-05, when the Plant
Diversity feed began to state each site's survey month; the contract test checks that the table is
gone.

## What the page never says

- A driver never "drives", "causes" or "explains" a number. The page-text test fails on those words.
- No r appears under six year-pairs, on the page or in the bundle.
- No p appears beside a low-confidence count.
- No chain is tested. The layered timeline is a co-display, and stacking the strips shows no pathway.

## Default site

The default site is **SRER** (Santa Rita
Experimental Range, the suite-wide default), and if a bundle ever lacks SRER the app falls back to the first of
JORN, ONAQ, SJER or MOAB among its best-covered sites, else the best-covered site, and logs a message naming the
fallback.

## Data and measurement limits

`data/cascade.rds` is `list(annual, annual_long, signals, priors, settings, codebook, suite_links,
pooled, response_summary, cards, link_pairs, link_thin_pairs, aquatic_cards, aquatic_links,
aquatic_long, site_meta, meta)`. `annual_long` holds every row of the six land feeds the Atlas
reads, thin years included, with the value, unit, effort, thin flag and the app's note.
`suite_links` has one row per site, measure,
role (lead, second or none), driver and lag, with the tier, the year-pairs, r, both p values, the
95% interval, the detrended r, the years and, at a late survey, the season counted only in the
lead's corrected p (`p_adj_also_counts`). `link_pairs` holds the year-pairs behind every row that
has any, and `link_thin_pairs` the year-pairs of thin years, drawn and never tested. `cards` holds
the lines the suite method writes for each site and measure, which the page prints as stored, with
any note (the survey month, Hurricane Maria) in `note_line`. `pooled` is the count across sites and
`response_summary` the totals per measure. `aquatic_long`, `aquatic_cards` and `aquatic_links` hold
the aquatic feeds' rows and the context cards built from them; nothing in them is paired with a land
site.

The yearly numbers are read from the sibling apps' committed files: the eight feeds
(`data/annual_signals.rds`) and, for green-up and the vegetation stand context, the site bundles. The builder does not refetch NEON data or execute sibling application code. The bundle
records, for every product, the commit, each input file's size and checksum, and for a feed its
contract, release, data-through date and thin rule (`meta$source_products`, `meta$source_inputs`,
`meta$feeds`), and each site's survey month where a feed states one (`meta$survey_months`).
`meta$feeds` keeps a feed's release as the feed states it. `meta$source_products` splits it in
two: the release tag (`RELEASE-2026`) and, when the feed says its data run past that release, the
date its provisional data begin (the Water Chemistry feed states "RELEASE-2026, and PROVISIONAL
from 2025-01-06"). A release in any other form stops the build (`cascade_feed_release()`). The
data-through line on This site covers the seven products measured at land sites; the aquatic card
gives water chemistry and aquatic invertebrates their own line, product by product.

Weather comes from `data/climate.rds`: Daymet version 4 R1 (doi:10.3334/ORNLDAAC/2129), daily at
1 km, read at the pixel that holds each site's coordinates, 1991 to 2025. Daymet is modelled from
weather stations, so a value is an estimate for the 1 km cell, not a reading at the tower, and its
snow values are modelled too. A window that starts in the previous calendar year (October to March,
October to May) is keyed to the year it ends. NEON's own tower and rain-gauge series stay in the
product explorers' monthly charts. The aquatic cards read `data/climate_aquatic.rds`, the same
Daymet record at each aquatic site's sampling point, with each site's setting from
`data/aquatic_settings.csv`; where the stream drains a far larger area, or snow falls higher in the
catchment, the card says so. The weather record at the Puerto Rico sites (GUAN, LAJA, CUPE, GUIL)
does not hold Hurricane Maria in September 2017: Daymet reads that September as drier than usual. A
year-pair with 2017 weather there is kept, never dropped, and every land card, table row and grid
cell it touches says the record misses the storm. At the two Puerto Rico streams (CUPE, GUIL) the
layer states no driver for any of the four aquatic measures, and its own reasons name the storm, so
the line is not added there.

Each feed measure travels with its effort (`<measure>_effort`: trap-nights, 1 m² quadrat-visits,
valid six-minute counts, trap-hours, stems remeasured), blank where the measure is blank. The yearly numbers are the
apps' own: bird flyovers are excluded and counts with no detection are included in the bird index.
Beetle trap-nights count every sampled plot-bout, those that caught none included, and leave out
plot-bouts whose traps stayed open more than 21 days.

Phenology excludes left-censored first visits and uses a species-centered, equal-species, DOY-anchored
timing index with explicit contributor, species, exclusion, and onset-interval-width support. The additive
species+year construction is a full-precision sensitivity estimate. Both are retrospective full-panel
standardizations: a refresh can revise earlier values when the eligible species×year panel changes.

`fruiting_pct` is an opportunistic maximum over observed eligible months, not a fixed-season annual
estimate; `fruiting_n_eligible_months` and `fruiting_peak_n_individuals` expose unequal opportunity.
The vegetation context is a mean live basal area per hectare **conditional on plots with qualifying stem
records**. `veg_n_plots`, `veg_area_eligible_plots`, and `veg_record_plots` expose the denominator. The
source cannot distinguish sampled-zero from unsampled plots, so zero-stem and unobserved plots are not
imputed and this value must not be read as universal site-wide standing stock or productivity.
When the Vegetation sibling publishes its plot-event contract (`NEON-VST-DP1.10098.001-v2` or `-v3`), the Atlas
uses one survey per plot, the latest usable one, and divides its stems by that survey's own sampled area;
the number then describes each plot's most recent usable survey, and plots whose selected survey has no
qualifying live stem, including NEON-recorded absences, are still left out rather than counted as zero.

## Reproducible rebuilds

Run only `Rscript scripts/rebuild_all.R`. Set `CASCADE_ROOT` to the directory
containing all nine current input repositories.

Ubuntu 24.04 with R 4.5.2 and the dated Posit snapshot is the canonical
release-byte environment, and CI requires its scientific artifacts to reproduce
exactly. Windows keeps strict schema, class, attribute, key, text, support, and
scientific-decision checks plus only explicitly named bounded full-precision
diagnostics; artifacts are never rounded to manufacture cross-platform identity. Each repository must be at its canonical origin; the archived input scope (each feed product's `data/annual_signals.rds`, the site-bundle siblings' `data/sites` (Vegetation Structure reads both), plus mammal `data/env`) must be clean and all consumed inputs tracked. Unrelated editor metadata outside those inert data roots cannot affect the build. The builder
records the exact commits and input hashes, creates an immutable `git archive` snapshot of each recorded
commit, verifies the extracted inputs against that inventory, and reads only those snapshots. A final live-source
check detects ordinary source changes during the run.

Unless overridden, the analysis cutoff is deterministic: **UTC year of the newest source commit minus one**.
`CASCADE_LAST_COMPLETE_YEAR` is accepted only as an exact four-digit historical year no later than the source-derived ceiling.

The single-writer rebuild lock prevents concurrent publishers. An empty isolated generation is populated from
an in-memory snapshot of the build/deploy code, then runs cascade → search → leave-years-out companion →
raw-source/artifact contracts → manifest write and verification → malformed/mixed-generation rejection tests →
UI/server serialization and initial reactive smoke → final manifest verification. Only then are the five generated
files checksum-verified and promoted; ordinary failures restore the previous byte-exact family, and the live
manifest is verified again before the lock is released. The manifest is promoted last, and app boot checks its
exact 12-file checksum map before sourcing repository code or deserializing RDS, so an interrupted promotion
refuses to serve a mixed generation.

The suite climate method (`R/climate.R`), the Daymet bundle (`data/climate.rds`) and the table of
stated drivers (`data/driver_priors.csv`) are build inputs, copied byte for byte from the suite
release. `rebuild_all.R` snapshots them with the code, the bundle records their checksums, and the
contract stage runs the suite's own checks (`scripts/test_climate.R`). They are not part of the
12-file deploy surface: the app reads only what the build stored and never runs the climate method.

The manifest's exact allowlist is the verified **runtime contract**. A git-backed Connect deployment may still
archive support files from the repository target directory, so the allowlist is not an assertion that scripts,
reviews, `README.md`, or `docs/` are physically absent. The app never sources or reads those support files;
`docs/index.html` remains the separate GitHub Pages landing page.


## Research status notes

Each note is as of the date or run it names.

> **2026-08-05 suite synthesis:** all nine companion passes are complete. The
> measured [Driver v2 synthesis](DRIVER-V2-SYNTHESIS.md) rejects a blind pin
> refresh, authorizes no new ecological vote or canonical artifact change, and
> defers every complementary-app build pending exact feasibility support. The
> current atlas remains the frozen, exploratory v1 snapshot described below.

> **Phenology v2:** the effect-blind
> [adapter and primary-model registry](PHENOLOGY-V2-ADAPTER-SPEC.md) and
> synthetic Seal 1 are published. Seal 2 stopped at its frozen legacy schema gate:
> one of 46 bundles has a typed required-column `trend` table with zero rows, so
> formal parity was not attempted. Current response support and every effect path
> remain sealed; the v1 artifact is unchanged.

> **Discharge F0 passed / F1 implementation published / acquisition pending token:** the
> [pre-payload specification](DISCHARGE-FEASIBILITY-SPEC.md), pure reducer,
> synthetic fixtures, and
> [values-free response ledger](receipts/discharge-inverts-response-site-years.tsv)
> freeze exact `RELEASE-2026`, response-key, two-table/QC, UTC-clock, zero/missing,
> and special-site rules before any discharge payload is accessed. The ledger
> freezes the prior pass-10/manual projection at Git blob
> `c2aefd1aa7db8b1d7de4bf0551b1c95cba73f7a8` / SHA-256
> `79bb45911ab734ffc64444f248ac17ca42a78005707657fbe16effaef25e5296`;
> F0 CI checks only its bytes and exact Inverts commit/tree metadata, never an RDS
> blob. PR #59 exact head `0a8b71ccb3c5f47c13a1f7f59d73dd2a297e6d5e`
> passed run `31024370208` and merged as
> `28f00ecef8091a41af58db3f82ef9519ce940ceb`; merged-master run
> `31024947729`, Pages run `31024946671`, and the public HTTP 200 check passed on
> that exact merge. Receipt PR #60 exact head
> `8954c1f8934356c1c1c41706c35cc42680a8b027` passed run `31026452964` and
> merged as `b75996a85809ed0cd8ba89121e0de18e22063cc7`; merged-master run
> `31027151110` and Pages run `31027144433` passed, and the public root returned
> HTTP 200 with bytes matching that exact merge. F1 implementation PR #61 exact
> head `bacb1ea4def8dc70b4a1304fc75f4c9dc406bbd2` passed run `31034934400`
> and merged as `c8ebe39f2ff6a45a523a64666caf5e15ce93b278`. A GitHub-only
> runner-context validation defect was repaired by PR #62 exact head
> `ce85c7c8bdaae490f99a38621dcafeb25ff05c1a`, which passed run
> `31035951191` and merged as `f16ab3ec06659c82a50c32276d0538365e20ef02`.
> Final merged-master run `31036991024` and Pages run `31036988796` passed all
> seven jobs and deploy stages; the public root bytes match that exact merge.
> The protected `discharge-f1` environment now requires reviewer `tgilbert14`,
> disables administrator bypass, and permits only literal `master`; its
> Driver-owned `NEON_TOKEN` is not yet configured, so no authenticated F1 run
> has occurred. F0 is passed. F1 is authorized only for the
> values-free availability/file inventory and reviewed non-observation schema
> metadata; F2 and observation-table bytes remain unauthorized, and discharge
> support remains `UNMEASURED`. The eventual gate can measure only
> response-anchored discharge-site-year and QC-pass record
> presence and may reopen review, not a build, metric, effect, prior, vote, Driver
> rebuild, or Driver byte change.
