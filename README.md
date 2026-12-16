# NEON Cross-Product Response Atlas

A Shiny app that shows each land site's yearly numbers from seven
[National Ecological Observatory Network (NEON)](https://www.neonscience.org/) data products beside
the weather expected to matter in that site's climate, for 46 NEON field sites. Each site has a
climate setting (Santa Rita is a monsoon desert). For each setting, the suite's table of stated
drivers names in advance the weather window expected to matter for each yearly measure, or says that
no weather driver is expected. The Atlas tests only those stated links, one site at a time, and
counts across sites how often each went the stated way. It is an exploratory screen built from the
suite's own data bundles and Daymet weather: it cannot show that weather sets any of these numbers,
and no page is a tested chain. Two aquatic products, water chemistry and aquatic invertebrates, are
shown beside it as context at NEON's 34 aquatic sites. Their site codes differ from the land sites,
so they are never paired with a land site or counted across sites.

[![Shiny](https://img.shields.io/badge/built%20with-Shiny-1f9bcf?logo=rstudio)](https://shiny.posit.co/)
[![R](https://img.shields.io/badge/R-4.5.2-276DC3?logo=r)](https://www.r-project.org/)
[![Data](https://img.shields.io/badge/data-9%20NEON%20products-1a7f37)](#data)

**Live:** the [Posit Connect Cloud app](https://019ee1cf-a484-44eb-a181-cd495df24b3b.share.connect.posit.cloud/)
and the [cover page](https://tgilbert14.github.io/NEON-Driver-Cascade/).

![The Atlas opened on SRER, Santa Rita Experimental Range: the site name and its years, the climate setting line (Monsoon desert: 52% of the year's rain falls in July to September), the counts of years with a record, measurement layers and measures with a stated weather driver, then the four tabs and the site menu](assets/readme-hero.jpg)

---

## Use it in a minute

1. **Pick a site.** The app opens on SRER (Santa Rita Experimental Range, Arizona). Change it from
   the Site menu at the top of **This site**, or open **Browse all 46 sites by name**. The line
   under the menu says how far each product's data run.

   ![The Site menu set to SRER, the site's one-line description, the data-through line, and the list of all 46 sites opened by name](assets/walkthrough-01-pick-a-site.jpg)

2. **Read the site's table.** *The weather expected to matter here, and what the record shows*
   opens with the site's climate setting and the fact behind it. Below, one row per yearly measure
   names the expected main driver, the years on record and the result. Where no weather driver is
   expected, the row says so and gives the reason. That is a result too.

   ![SRER's table of yearly measures: the climate setting, then one row per measure with its expected main driver, the years on record and the result: suggestive, not settled for small mammals (r = +0.73 over 8 year-pairs), plant species and mosquitoes, no clear link for ground beetles (r = −0.22 over 7 year-pairs, in the other direction) and birds, and no weather driver stated for green-up, introduced plant cover or tree growth; each of the five stated drivers here is marked low confidence](assets/walkthrough-02-measures.jpg)

3. **Read the timeline.** *Weather and living records, year by year* draws the site's stated
   weather windows and every plant and animal measure as one line each, scaled to its own average
   year, so 0 is a usual year. Compare when lines rise and fall, not how high they sit. A hollow
   point is a year the product app marks too thinly sampled: it is drawn, and left out of every test.

   ![SRER's timeline: two weather lines from 2013 to 2025, a green-up line for 2022 to 2024, then plant and animal lines from 2016, each scaled to its own average, with hollow points for the years a product app marks too thinly sampled and notes on what the chart shows and cannot show](assets/walkthrough-03-timeline.jpg)

4. **Open one link.** Select a row (here, small mammals) to open it on **One link**: the climate
   setting, the expected main driver and why it was stated, then one dot per year-pair. Under six
   year-pairs the page shows the dots and nothing else: no r, no line, no direction.

   ![One link at SRER: small mammals, expected main driver July to September rain the year before, suggestive and not settled in 8 year-pairs (r = +0.73, p = 0.046), stated with low confidence, and the eight years plotted with a dashed fitted line, with the thin year 2020 drawn hollow](assets/walkthrough-04-one-link.jpg)

5. **Compare across NEON.** **All sites** counts, for each stated link, the sites where the record
   went the stated way. A link with five or more voting sites is tested, one with three or four is
   counted, and one with one or two is named by site. Links stated with low confidence are counted
   with no sign test across sites. *Each site on its own* tallies every site's result, low
   confidence included, and says how many of them chance alone would give, the same split by the
   confidence each driver was stated with, and how many could read supported, or why none can.
   Below, *Every site, every measure* shows each site's result
   for all eight measures, ordered by climate setting, and *Aquatic sites, shown as context* opens
   the water chemistry and invertebrate cards of one aquatic site.

   ![All sites: green-up came earlier after a warmer pre-season at 22 of 24 sites, the count by climate setting, the links named by site, the rows stated with low confidence, counted with no sign test across sites, and tree growth shown as context, not tested](assets/walkthrough-05-all-sites.jpg)

6. **Check the data.** **About** opens with the data checks for the selected site. Each flag marks
   a value worth a second look, not an error; open one to list the rows behind it. Further down:
   what the Atlas can and cannot say, how the expected drivers are chosen, the table of stated
   drivers, where the weather comes from, and the codebook.

   ![About at SRER: four data-check flags, among them an unusually high or low year and green-up resting on a short phenology record, a QC report download, and the start of the notes on what the Atlas can and cannot say](assets/walkthrough-06-about-checks.jpg)

7. **Take the numbers with you.** **Site report (.csv)** and **Site report (.pdf)** in the top bar
   export the selected site. **One link** has the year-pairs behind the open link; **All sites** has
   the counts and the every-site table; **About** has the QC report, the table of stated drivers,
   the site's annual data, its stated links and the codebook. Each export with yearly rows carries
   the note the product app wrote for that year (a protocol change, or why the year is thin), in
   the app's own words: `feed_note` on a row of one measure, `feed_notes` on a row of one year
   (`<column>: <note>`, joined with ` | `), and an empty cell where the app wrote none.

## Highlights

**One calendar for seven land products, and two aquatic ones beside it.** Small mammals, plant
diversity, vegetation structure, plant phenology, breeding birds, mosquitoes and ground beetles,
lined up by year at each site beside seasonal weather from Daymet. Each product keeps its own
explorer in the suite. For small mammals, plants, tree growth, birds, mosquitoes and ground beetles
this app reads the yearly number that explorer publishes in its own feed, so a site-year reads the
same in both. It computes only green-up and the vegetation stand context, and lines everything up by
year. Water chemistry and aquatic invertebrates are read from their explorers' feeds the same way
and shown as context at NEON's aquatic sites, each card as its explorer shows it.

**Drivers stated in advance, by climate.** Each site gets one of ten climate settings by rule from
its 1991 to 2020 normals. The suite's table of stated drivers (version 2026-12-4: 95 rows for land
sites and 68 for aquatic sites) names the weather window expected to matter for each measure in each
setting, with its reason, its confidence and a source. The Atlas holds no driver list of its own and
picks nothing by its correlation. The table was written by people who had already seen earlier
results from these sites, so nothing tested against it is a fresh test, and the page says so beside
every count.

**No stated driver is a result.** Where the table expects no weather driver, the row says so with
the same weight as a row with a number. At Harvard Forest that is the small-mammal row: forest mice
and chipmunks follow the previous autumn's seed crop, not a season's weather.

**Statistics sized for short records.** No r, line or direction under six year-pairs; a shuffle
test for each stated link; "supported" only for an expected main driver stated with moderate or
strong confidence and ten or more year-pairs (one stated with low confidence reads suggestive at
most); across sites, one vote per site, with r never compared between sites; and beside the tally
of site results, how many chance alone would give.

![The every-site table ordered by climate setting: cold desert and cold, snow-bound sites against eight measures, tree growth among them, with cells reading no clear link, suggestive, too few years or none stated](assets/highlight-every-site-grid.jpg)

**Data checks you can open.** Flags for excluded green-up records, years far from a site's usual,
stated drivers with under six year-pairs and other values worth a second look, each with its rows, a
per-flag CSV and a full QC report.

**Exports with provenance.** Every CSV export carries the bundle's build stamp and the nine source
commits in its header, so a number can be traced to the sibling data it came from.

**Works on a phone.** The measures and codebook tables restack into one block per row, the
every-site table scrolls sideways inside its card, and the main controls are 44 px tap targets.

<img src="assets/phone-first-screen.jpg" width="300" alt="The Atlas on a 375 px phone: the app name, the SRER climate setting line and counts, and the tab bar">

## How the numbers work

Definitions are taken from the app's About tab, its codebook and the code
(`R/cascade_helpers.R`, `R/climate.R`, `server.R`).

| Number | Definition and caveat |
| --- | --- |
| Years with a plant or animal record | Years in which at least one plant or animal signal has a value at the site. |
| Measurement layers | How many of the four layers (weather, plant timing, plants, animals) have any value at the site. |
| Measures with a weather driver stated in advance | How many of the eight yearly measures (tree growth included) have an expected main driver in the site's climate setting. The others state that no weather driver is expected, with the reason. |
| Timeline lines | Each signal is z-scored within the site, so 0 is that signal's average year. Heights are not comparable across lines, and stacking the strips does not test a chain. |
| Expected main driver | The weather window the table of stated drivers names for a measure in a climate setting, with a direction and a timing (the same year or the year before). The page calls it the expected main driver until the result reads "Supported at this site". |
| Year-pair | One year of the weather window set against one year of the yearly number. Where the driver is stated a year ahead, this year's rain is paired with next year's number. |
| r | The Pearson correlation of one site's year-pairs. Under six year-pairs the page shows the points and no r, no line and no direction. r is a within-site number: the page never ranks or compares it between sites. |
| p (shuffle test) | The yearly numbers are shuffled among their years 2,000 times. p is the share of shuffles whose correlation is at least as large as the one observed, counting the observed order as one of them, so it is never zero. |
| Result | "No clear link": p is 0.05 or more. "Suggestive, not settled": p under 0.05 in the stated direction. "Supported at this site": an expected main driver stated with moderate or strong confidence, with ten or more year-pairs, p under 0.01, a 95% interval clear of zero and an r that still clears zero with the trend removed. A lead stated with low confidence stops at suggestive whatever its record shows; with six or more year-pairs it is still tested and counted in *Each site on its own*, and its card says so. "Opposite to expected": p under 0.05 in the reverse direction. "Too few years (under 6)", "Not measured here", "Not ready", "Not tested in this release" (tree growth) and "No weather driver stated" carry no r. |
| Corrected p | Where a card states more than one driver, each p is also corrected for all of them. A second driver is read on the corrected p and never says more than suggestive. Where a setting has two rainy seasons and the plant survey falls late in the year (Santa Rita's in August), the winter rain is counted in the lead's corrected p and is never listed as a result of its own. |
| Each site on its own (All sites) | How many expected main drivers with six or more year-pairs (one per site and measure, low confidence included) read supported, suggestive, no clear link or opposite. Beside it, one sentence says how many chance alone would give with no link at any site (2.5% of them suggestive or supported, 2.5% opposite). A second splits the suggestive results by the confidence the driver was stated with (moderate or strong, and low), each group beside 2.5% of itself. A third, counted from the bundle, says how many could read supported (ten or more year-pairs and an expectation stated with moderate or strong confidence) and how many of those chance would give (0.5%), or, where none could, why: no record that long yet, or every record that long stated with low confidence. |
| Went the stated way (All sites) | One vote per site with six or more year-pairs: did r go the stated way. A site votes only where the link is its setting's expected main driver, stated with moderate or strong confidence, on a yearly number that is ready to read. Five or more voting sites get an exact one-sided sign test, Holm-corrected across every link tested this way; three or four get the count only; one or two are named by site. |
| Stated with low confidence, not tested across sites | Rows the table states with low confidence are shown as counts, with no sign test across sites and no p on the page. Their sign-test p is in the counts download only, in a column marked exploratory. Each site's own test still counts in *Each site on its own*. |
| Years left out | Beside each tested link, the same count with the years NEON sampled less left out: 2020, and 2020 with 2021. A site left with under six year-pairs does not vote in that count. |

What the main signals measure:

| Signal | Definition and caveat |
| --- | --- |
| Seasonal weather | Daymet totals and means for the windows the table of stated drivers uses: October to March and October to May rain (keyed to the year the window ends), July to September, April to September and August to November rain, June to August temperature, peak snow water and the snow-free date. Daymet is modelled from weather stations, so a value is an estimate for the 1 km cell that holds the site, not a reading at the tower, and its snow values are modelled too. |
| Pre-season temperature | The Daymet mean for the month green-up usually falls in at the site and the two months before it. Where green-up falls early in its month, the window's last month includes days after green-up. |
| Annual rain and temperature | The Daymet January to December total (mm) and mean (°C). Context only: never a stated driver. |
| Green-up timing index | A yearly index of when plants leafed out at a site, computed in the Atlas from NEON phenology visits. Each species is centred on its own usual timing before species are averaged, so a smaller value means earlier than usual, not a calendar date. A refresh can revise past values, and NEON's changes in visit frequency (2020 to 2021, August 2024, January 2026) can move it on their own. |
| Small-mammal catch index | The Small Mammal Tracker's own yearly number, read from its feed: captures per 100 trap-nights in each plot and month, minus what the site usually catches in that calendar month, averaged over the year. Zero is a usual year for the months trapped. A relative index within one site, not a headcount and not comparable across sites. A year with under 3 trapped months or under 300 trap-nights is thin. |
| Bird detection index | The Breeding Bird Explorer's own number, read from its feed: eligible non-flyover birds per valid six-minute count, counts with no detection included. Descriptive only. A year whose valid counts are under half the site's median is thin. |
| Mosquito activity | The Mosquito Pulse's own number, read from its feed: mosquitoes per 24 trap-hours over field-season night intervals, annual rather than matched to a season. A year whose sampled weeks or effort fall under half the site's median year, or whose night trapping covered under half of the site's usual season, is thin. |
| Ground-beetle activity | The Ground Beetle Tracker's own number, read from its feed: ground beetles caught per 100 trap-nights, counting every sampled plot-bout including those that caught none, with traps left open more than 21 days left out. Catch reflects how active beetles are as well as how many there are. A year whose trap-nights are under half the site's median year, or come mostly from traps left open more than 21 days, is thin. The feed's rarefied richness (species expected among 50 beetles named to species) is in the site's annual data; it compares years within one site only and is not tested. |
| Plant species per 1 m² quadrat, introduced cover | The Plant Diversity Explorer's own numbers, read from its feed: mean species per 1 m² quadrat, and the introduced share of relative cover, in the site's fixed survey bout. A year with fewer than the larger of 5 and half the site's median plots is thin. At the two monsoon-desert sites the app uses the late-summer survey. The feed states the month each site's survey usually falls in, and the stated driver follows it: usually August at Santa Rita and September at Jornada, so the summer monsoon rain of the same year leads at both. Introduced cover at both waits for a spring survey. |
| Tree diameter growth | The Vegetation Structure Explorer's own number, read from its feed: yearly trunk diameter growth of live trees of 10 cm or more measured twice about a year apart (each plot's median change, then the median over plots). Shown as context: the suite table marks it not testable in this release, so it shows its stated driver, where one is stated, and never an r, a test or a vote. A year with fewer than 5 plots or 20 stems remeasured is thin. |
| Specific conductance, dissolved organic carbon | The Water Chemistry Analyte Viewer's own numbers, read from its feed: the median of the monthly medians over each water year (October to September, named by the year it ends in). Shown as context at the aquatic sites, as the explorer's card shows them. |
| Invertebrate collection density, EPT share | My Little Inverts' own numbers, read from its feed by calendar year: the bout-adjusted collection density (individuals per m², log10, from the site's usual) and the share of mayflies, stoneflies and caddisflies. The stated driver follows the month the feed gives as each site's usual survey. Collection density, not population density, and EPT share is descriptive, not a condition score. Shown as context at the aquatic sites. |
| Thin years | A year a product app marks thin is drawn as a hollow point on the timeline and on the One link scatter, and is left out of every test, count and average here, as in the app. Its value stays in the bundle (`annual_long` in `data/cascade.rds`), with the product app's note on why the year is thin. |
| Puerto Rico | The weather record at the Puerto Rico sites (GUAN, LAJA) does not hold Hurricane Maria in September 2017. A year-pair with 2017 weather there is kept, and each card it touches says that the record misses the storm. |
| Fruiting peak | The highest observed-month share of plants fruiting (months with at least 5 individuals): an opportunistic maximum, not a fixed-season estimate. Context only. |
| Woody structure | Mean live basal area (m²/ha) among plots with qualifying records, one value per site, not annual. Zero-stem and unobserved plots are not imputed; it is not a site-wide stock or productivity rate. |
| Climate setting | One of ten settings, set by rule from the site's 1991 to 2020 Daymet normals: how much of evaporative demand a year's precipitation covers, the share of the year's rain in July to September and in October to March, and the months below freezing. The rule never reads a result. |

A blank cell is never a zero: it means the signal failed its coverage or composition rule that
year. The downloadable codebook (About tab) documents every rule, and
[`docs/METHODS.md`](docs/METHODS.md) holds the long-form methods and measurement limits.

## Data

| Product | NEON data product | Explorer |
| --- | --- | --- |
| Small mammals | [DP1.10072.001](https://data.neonscience.org/data-products/DP1.10072.001) Small mammal box trapping | [Small Mammal Tracker](https://tgilbert14.github.io/NEON-Small-Mammal-Tracker-App/) |
| Plant diversity | [DP1.10058.001](https://data.neonscience.org/data-products/DP1.10058.001) Plant presence and percent cover | [Plant Diversity Explorer](https://tgilbert14.github.io/NEON-Plant-Diversity/) |
| Vegetation structure | [DP1.10098.001](https://data.neonscience.org/data-products/DP1.10098.001) Vegetation structure | [Vegetation Structure Explorer](https://tgilbert14.github.io/NEON-Vegetation-Structure-Explorer/) |
| Breeding birds | [DP1.10003.001](https://data.neonscience.org/data-products/DP1.10003.001) Breeding landbird point counts | [Breeding Bird Explorer](https://tgilbert14.github.io/NEON-Breeding-Birds/) |
| Plant phenology | [DP1.10055.001](https://data.neonscience.org/data-products/DP1.10055.001) Plant phenology observations | [Plant Phenology Explorer](https://tgilbert14.github.io/NEON-Plant-Phenology-Explorer/) |
| Mosquitoes | [DP1.10043.001](https://data.neonscience.org/data-products/DP1.10043.001) Mosquitoes sampled from CO2 traps | [Mosquito Pulse](https://tgilbert14.github.io/NEON-Mosquito-Pulse/) |
| Ground beetles | [DP1.10022.001](https://data.neonscience.org/data-products/DP1.10022.001) Ground beetles sampled from pitfall traps | [Ground Beetle Tracker](https://tgilbert14.github.io/NEON-Ground-Beetle-Tracker/) |
| Water chemistry (context, aquatic sites) | [DP1.20093.001](https://data.neonscience.org/data-products/DP1.20093.001) Chemical properties of surface water | [Water Chemistry Analyte Viewer](https://tgilbert14.github.io/NEON-WaterChemistry-Analyte-Viewer-App/) |
| Aquatic invertebrates (context, aquatic sites) | [DP1.20120.001](https://data.neonscience.org/data-products/DP1.20120.001) Macroinvertebrate collection | [My Little Inverts](https://tgilbert14.github.io/NEON-My-Little-Inverts/) |

Weather is not a NEON product here. It comes from
[Daymet version 4 R1](https://doi.org/10.3334/ORNLDAAC/2129), daily at 1 km, read at the cell that
holds each site's coordinates for 1991 to 2025, through the suite's climate bundle
(`data/climate.rds`), and at each aquatic site's sampling point through its aquatic bundle
(`data/climate_aquatic.rds`). NEON's own tower and rain-gauge series stay in the product explorers'
monthly charts: they have missing months at many sites, and a season with a missing month cannot be
totalled.

- **How it is built.** `scripts/rebuild_all.R` reads, at recorded commits, the yearly numbers the
  Small Mammal, Plant Diversity, Vegetation Structure, Breeding Bird, Mosquito, Ground Beetle, Water
  Chemistry and My Little Inverts apps publish in their own `data/annual_signals.rds` (contract
  `neon-annual-signals-v1`, checked on every build; the Atlas computes none of those numbers), the
  Plant Phenology site bundles and the Vegetation Structure stand bundles, the
  suite's climate bundles (`data/climate.rds`, `data/climate_aquatic.rds` and
  `data/aquatic_settings.csv`) and its table of stated drivers (`data/driver_priors.csv`). It does
  not download from NEON or Daymet or run sibling code, and it calls the suite's climate method
  (`R/climate.R`) for every stated link and every aquatic card. The deployed app reads four files in
  `data/` (`cascade.rds`, `search_index.rds`, `cascade_meta.rds` and `neon-cascade-codebook.csv`);
  the climate bundles, the driver table and `R/climate.R` are build inputs and are not deployed.
- **Last refresh.** The About tab's *Snapshot and provenance* fold shows the source state, the
  analysis cutoff and the nine source commits of the deployed build, and *Source data products*
  lists each product's release and data-through month; this file does not repeat them.
- **Release.** The eight feeds state the NEON release their numbers come from (`RELEASE-2026` at
  the last build) and the date their data run to. The Water Chemistry feed also states the date its
  provisional data begin (2025-01-06), and the Atlas keeps that date apart from the release. The
  data-through line on This site covers the seven products measured at land sites; the aquatic card
  on All sites gives water chemistry and aquatic invertebrates their own line. The Plant Phenology
  site bundles the Atlas reads record no release, and the app says so for them. A feed carries no
  release DOI, so the app shows a DOI link only where a sibling bundle declares one.
- **How to cite NEON.** Cite each product you use with its release, following
  [NEON's citation guidelines](https://www.neonscience.org/data-samples/guidelines-policies/citing):
  "NEON (National Ecological Observatory Network). *Product name* (*DPID*), *RELEASE-YYYY*.
  https://doi.org/*release DOI*. Dataset accessed from
  https://data.neonscience.org/data-products/*DPID*/*RELEASE-YYYY* on *date*." NEON data are provided
  under CC BY 4.0. This is an independent tool, not endorsed by NEON, Battelle or the NSF.

## Run it locally

Tested on R 4.5.2 (macOS, Apple silicon) on 2026-12-04; Connect Cloud runs R 4.5.2 from
`manifest.json`.

```sh
git clone https://github.com/tgilbert14/NEON-Driver-Cascade.git
cd NEON-Driver-Cascade
Rscript -e 'pkgs <- c("shiny", "bslib", "bsicons", "dplyr", "plotly", "htmltools", "shinyjs", "shinycssloaders", "DT", "jsonlite"); install.packages(setdiff(pkgs, rownames(installed.packages())), repos = "https://cloud.r-project.org")'
Rscript -e 'shiny::runApp(".", port = 7415)'
```

Then open http://127.0.0.1:7415. The app opens on SRER.

Before it starts, the app checks `global.R`, `ui.R`, `server.R`, `R/`, `www/` and `data/` against
the checksums in `manifest.json` and refuses to boot on a mismatch. After editing any of those files,
refresh the checksums with:

```sh
python3 scripts/trusted_publish.py update-manifest manifest.json
```

The contract tests that CI runs on every pull request include `Rscript --vanilla scripts/test_helpers.R`,
`Rscript --vanilla scripts/smoke_app.R` and `Rscript --vanilla scripts/test_coverage_regression.R`.

## How it refreshes and deploys

- `.github/workflows/refresh-data.yml` fires every Saturday at 13:17 UTC (06:17 in Arizona). Its gate
  proceeds on the second Saturday of the month, one week after the siblings refresh; a manual run
  always proceeds.
- The rebuild job has no write token. It fetches the nine sibling repositories at their
  default-branch heads, runs `scripts/rebuild_all.R`, and compares the candidate with the committed
  bundle (`scripts/check_coverage_regression.R`). A drop in sites or site-years beyond the gate's limits
  stops the run unless an owner-approved row in `data/coverage-overrides.tsv` names that exact change
  and the sibling data it was seen on (`DEPLOY.md` has the row format).
- A fresh read-only job rechecks the four data files. Only then does the publisher push the review
  branch `automation/atlas-data-refresh`; it never pushes `master`. A manual run publishes only when its
  `publish` input is set to true.
- A person opens and merges the pull request. Posit Connect Cloud watches `master`: the merge is the
  deploy, and `.github/workflows/post-deploy.yml` then checks that the live app serves the merged data
  and assets.
- A failed scheduled run opens the issue "Atlas refresh failed". [DEPLOY.md](DEPLOY.md) has the full
  runbook.

## Repo layout

```
global.R                 packages, the boot integrity check, bundle loading, shared helpers, suite registry
ui.R                     page layout: top bar, summary band and the four tabs
server.R                 every output and download, the About tab and the PDF site report
R/cascade_helpers.R      the stated links per site, the count across sites, page wording and the data checks
R/site_metadata.R        NEON site codes to names, domains and one-line descriptions
R/source_adapters.R      the feed contract, validator and registry, and the readers for the other siblings'
                         site bundles (build time only, not deployed)
R/climate.R              the suite's climate method: settings, stated drivers, the per-site test (build time only)
www/                     styles.css (suite chrome), cascade.css and cascade.js (this app), dialog-focus.js
                         (the suite's shared dialog block: focus returns to a dialog's opener)
data/                    the deployed family, the climate build inputs (climate.rds, climate_aquatic.rds,
                         aquatic_settings.csv, driver_priors.csv) and coverage-overrides.tsv for the refresh gate
manifest.json            Connect Cloud runtime manifest and the 12-file checksum map
scripts/                 rebuild_all.R (the only rebuild entry), contract tests, manifest and workflow guards
.github/workflows/       ci.yml, refresh-data.yml, post-deploy.yml, regenerate-artifacts.yml, discharge-f1-inventory.yml
docs/                    the cover page (index.html), METHODS.md, project-status.md, BUILD-TEST-HANDOFF.md, specs
assets/                  README screenshots (not deployed)
prototypes/              design prototypes outside the deploy surface
DEPLOY.md                deploy and refresh runbook
```

## The rest of the suite

Each explorer covers one NEON data product; this Atlas reads all nine, the last two as context at
the aquatic sites.

| Explorer | NEON data product | Live app |
| --- | --- | --- |
| [Small Mammal Tracker](https://tgilbert14.github.io/NEON-Small-Mammal-Tracker-App/) | DP1.10072.001 | [open](https://019ec337-7100-317e-5052-c3bf32ffcb79.share.connect.posit.cloud/) |
| [Plant Diversity Explorer](https://tgilbert14.github.io/NEON-Plant-Diversity/) | DP1.10058.001 | [open](https://019ee109-30ae-006e-cb3b-143afeac57e3.share.connect.posit.cloud/) |
| [Breeding Bird Explorer](https://tgilbert14.github.io/NEON-Breeding-Birds/) | DP1.10003.001 | [open](https://019ee116-75d9-5940-8ccd-9b8c7afabce4.share.connect.posit.cloud/) |
| [Plant Phenology Explorer](https://tgilbert14.github.io/NEON-Plant-Phenology-Explorer/) | DP1.10055.001 | [open](https://019ee118-bf17-1622-bd5d-e59cab3b36a7.share.connect.posit.cloud/) |
| [Vegetation Structure Explorer](https://tgilbert14.github.io/NEON-Vegetation-Structure-Explorer/) | DP1.10098.001 | [open](https://019ee110-8fd3-abae-aee3-02ea8e4274c8.share.connect.posit.cloud/) |
| [Ground Beetle Tracker](https://tgilbert14.github.io/NEON-Ground-Beetle-Tracker/) | DP1.10022.001 | [open](https://019ec8ff-2a4b-e0e9-871d-07a047a571d3.share.connect.posit.cloud/) |
| [Mosquito Pulse](https://tgilbert14.github.io/NEON-Mosquito-Pulse/) | DP1.10043.001 | [open](https://019ef0b1-0099-c999-1edc-4d47826044cc.share.connect.posit.cloud/) |
| [Water Chemistry Analyte Viewer](https://tgilbert14.github.io/NEON-WaterChemistry-Analyte-Viewer-App/) | DP1.20093.001 | [open](https://019ebf59-b2ff-a20a-cb35-6d227ca6261a.share.connect.posit.cloud/) |
| [My Little Inverts](https://tgilbert14.github.io/NEON-My-Little-Inverts/) | DP1.20120.001 | [open](https://019ef4fb-c6c4-7ddf-2667-7e1021b2ef10.share.connect.posit.cloud/) |

## License

The code in this repository is released under the [MIT License](LICENSE): use it, change it and share it, and keep the copyright and license notice with any copy. Copyright (c) 2026 Desert Data Labs LLC.

The NEON data shown here is not covered by that license. It belongs to the National Ecological Observatory Network and is used under [NEON's data policy](https://www.neonscience.org/data-samples/data-policies-citation), which asks that you cite the data product and release you use.

## Built by Desert Data Labs

desertdatalabs@gmail.com. Not affiliated with NEON, Battelle or the NSF.
