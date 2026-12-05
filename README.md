# NEON Cross-Product Response Atlas

A Shiny app that puts annual weather, plant timing and animal counts from seven
[National Ecological Observatory Network (NEON)](https://www.neonscience.org/) data products on
one calendar, site by site, for 46 NEON field sites. Pick a site to see how its records rose and
fell year by year, then read twelve fixed pairings (weather to plants, weather or plants to
animals) at that site and across NEON. Two pairings, temperature and the timing of spring
green-up, are judged across sites; the other ten are shown for context. It is an exploratory
screen built from the suite's own data bundles: it cannot show that weather drives plants or that
plants drive animals, and no page is a tested chain.

[![Shiny](https://img.shields.io/badge/built%20with-Shiny-1f9bcf?logo=rstudio)](https://shiny.posit.co/)
[![R](https://img.shields.io/badge/R-4.5.2-276DC3?logo=r)](https://www.r-project.org/)
[![Data](https://img.shields.io/badge/data-7%20NEON%20products-1a7f37)](#data)

**Live:** the [Posit Connect Cloud app](https://019ee1cf-a484-44eb-a181-cd495df24b3b.share.connect.posit.cloud/)
and the [cover page](https://tgilbert14.github.io/NEON-Driver-Cascade/).

![The Atlas opened on SRER, Santa Rita Experimental Range: the site name and its years, a one-paragraph summary, the counts of years on record, measurement layers and years with complete weather, then the four tabs](assets/readme-hero.jpg)

---

## Use it in a minute

1. **Pick a site.** The app opens on SRER (Santa Rita Experimental Range, Arizona). Change it from
   the Site menu at the top of **This site**, or open **Browse all 46 sites by name**. The line
   under the menu says how far each product's data run.

   ![The Site menu set to SRER, the site's one-line description, the data-through line, and the list of all 46 sites opened by name](assets/walkthrough-01-pick-a-site.jpg)

2. **Read the timeline.** *Weather and living records, year by year* draws every measurement at the
   site as one line, scaled to its own average year, so 0 is a usual year. Compare when lines rise
   and fall, not how high they sit.

   ![SRER's timeline: weather, plant and animal lines from 2016 to 2025, each scaled to its own average, with notes on what the chart shows and cannot show](assets/walkthrough-02-timeline.jpg)

3. **Scan the pairings.** *Pairings at this site* lists the twelve pairings with the years they
   share (n), their correlation (r) and a plain reading such as "Fits the expected direction" or
   "Too few years to judge". The two judged pairings come first.

   ![The pairings table at SRER: the two judged temperature and green-up pairings are not testable there, and ten context pairings follow with n, r and a reading](assets/walkthrough-03-pairings.jpg)

4. **Open one pairing.** Click a row (here, monsoon rain then next year's small-mammal catch) to open
   it on **One pairing**: one dot per year, with a line drawn only at six or more years. **More
   numbers** below the chart holds the p-value, the 95% range and the sensitivity checks.

   ![One pairing at SRER: monsoon rain against next year's small-mammal catch rate, seven dots from 2017 to 2023 with r = +0.72](assets/walkthrough-04-one-pairing.jpg)

5. **Compare across NEON.** **All sites** counts the sites where each judged pairing fits the
   expected direction (warmer years, earlier green-up), then shows every site against every
   pairing. Tick **Show the ten context pairings** to add the rest.

   ![All sites: the two judged temperature and green-up pairings with the number of sites that fit, and the start of the site-by-pairing table](assets/walkthrough-05-all-sites.jpg)

6. **Check the data.** **About** opens with the data checks for the selected site. Each flag marks
   a value worth a second look, not an error; open one to list the rows behind it. Further down:
   what the Atlas can and cannot say, the twelve pairings and their sources, and the codebook.

   ![About at SRER: five data-check flags, such as climate missing where biology is present and no usable green-up years, and a QC report download](assets/walkthrough-06-about-checks.jpg)

7. **Take the numbers with you.** **Site report (.csv)** and **Site report (.pdf)** in the top bar
   export the selected site. The codebook and the site's annual data are on **About**; the pooled
   and every-site tables are on **All sites**.

## Highlights

**One calendar for seven products.** Small mammals, plant diversity, vegetation structure, plant
phenology, breeding birds, mosquitoes and ground beetles, plus NEON tower weather, lined up by year
at each site. Each product keeps its own explorer in the suite; this app only aligns them.

**Twelve fixed pairings, two judged.** Each pairing has a literature-motivated direction and lag,
fixed for the build; a reader cannot slide them. The pairings were chosen and revised while these
data were explored. They are not preregistered, and every result is exploratory.

**Statistics sized for short records.** No verdict below six shared years; a circular-shift p-value
that reports its own floor; a block-bootstrap 95% range that is often very wide; and across sites,
one vote per site with Holm adjustment. Each number carries its caveat on screen.

**Winter and monsoon rain at dryland sites.** At desert and semi-desert sites, **This site** splits
rain into winter (October to March) and monsoon (July to September) and sets each against next
year's small-mammal catch. It is a single-site illustration, not a pooled result.

![SRER: winter and monsoon rain totals by year, and the rain-to-catch correlations for annual and monsoon rain with their year counts](assets/highlight-seasonal-rain.jpg)

**Data checks you can open.** Flags for climate gaps, excluded green-up records and other values
worth a second look, each with its rows, a per-flag CSV and a full QC report.

**Exports with provenance.** Every CSV export carries the bundle's build stamp and the seven source
commits in its header, so a number can be traced to the sibling data it came from.

**Works on a phone.** The pairings and codebook tables restack into one block per row, the
every-site table scrolls sideways inside its card, and the main controls are 44 px tap targets.

<img src="assets/phone-first-screen.jpg" width="300" alt="The Atlas on a 375 px phone: the app name on its own line, the SRER summary and counts, and the tab bar">

## How the numbers work

Definitions are taken from the app's About tab, its codebook and the code
(`R/cascade_helpers.R`, `server.R`).

| Number | Definition and caveat |
| --- | --- |
| Years on record | Years in which at least one signal has a value at the site. |
| Measurement layers | How many of the four layers (weather, plant timing, plants, animals) have any value at the site. |
| Years with complete weather | Years with an annual temperature or an annual rain total; each needs all 12 distinct months. |
| Timeline lines | Each signal is z-scored within the site, so 0 is that signal's average year. Heights are not comparable across lines, and stacking the strips does not test a chain. |
| n | Years in which both the driver and the response (shifted by the pairing's lag) have a value. |
| r | The Pearson correlation of those aligned years. Below 3 years there is no comparison ("Not testable here"); 3 to 5 years are shown but not judged ("Too few years to judge"); 6 or more get a direction verdict. |
| Reads as | "Fits the expected direction": the stated direction and a 95% range that excludes zero (a clean per-site direction, not significance). "Fits, but the range includes zero": the same direction, with a range that crosses zero. "Runs the other way": the opposite direction. "No direction": an effectively zero or undefined correlation, which casts no vote. |
| p (circular shift) | The response is rotated over its full calendar grid, keeping missing years, to ask whether the alignment could be luck. Its exact floor, 1 / (valid null shifts + 1), is reported with it. It is transparency, not a per-site significance claim. |
| 95% range | A circular moving-block bootstrap that resamples wrapped blocks of years. With about six years it is often very wide; it diagnoses instability rather than promising precision. |
| Sites that fit (All sites) | One vote per site with six or more years for each judged temperature to green-up pairing. The exact-binomial p is one-sided against 0.5 sign symmetry, shown raw and Holm-adjusted. Exploratory, because the family was not preregistered. |
| Companion meta-analysis | For judged rows with at least five eligible sites: a REML random-effects summary with truncated Knapp-Hartung inference, a 95% prediction interval and I². The prediction interval and heterogeneity lead; it does not upgrade any per-site verdict. |

What the main signals measure:

| Signal | Definition and caveat |
| --- | --- |
| Annual rain and temperature | The annual total (mm) and the annual mean (°C); both need all 12 distinct months. A within-site filter can blank an implausible temperature year. |
| Seasonal weather | Winter rain: the October to March total, keyed to the year it ends (6 of 6 months). Monsoon rain: July to September (3 of 3). March to May temperature: the mean of 3 of 3 months. Rebuilt from the monthly NEON tower overlays. |
| Green-up timing index | A yearly index of when plants leafed out at a site, from NEON phenology visits. Each species is centred on its own usual timing before species are averaged, so a smaller value means earlier than usual, not a calendar date. A refresh can revise past values, and NEON's changes in visit frequency (2020 to 2021, August 2024, January 2026) can move it on their own. |
| Small-mammal catch rate | 100 × captures / deployed trap-nights (sprung or disturbed traps count as half a trap-night; captures counted by tag). A relative index within one site, not a headcount and not comparable across sites. The first refresh after the Small Mammal schema-2 bundles switches it to a month-adjusted index (`docs/MAMMAL-INDEX-DRYRUN-2026-10-26.md`). |
| Bird detection index | Detected cluster size per observed point-count visit, flyovers excluded; visits with no detections may be absent. Descriptive only. |
| Mosquito and ground-beetle activity | Mosquito activity is catch per trap-night with a complete effort calendar, annual rather than matched to a season. Ground-beetle activity is catch per 100 trap-nights, but its effort covers only events with a catch: it is not a valid catch-per-effort series. Both are descriptive. |
| Plant richness | The observed species count: an effort-sensitive measure of composition, not productivity. |
| Fruiting peak | The highest observed-month share of plants fruiting (months with at least 5 individuals): an opportunistic maximum, not a fixed-season estimate. Context only. |
| Woody structure | Mean live basal area (m²/ha) among plots with qualifying records, one value per site, not annual. Zero-stem and unobserved plots are not imputed; it is not a site-wide stock or productivity rate. |
| Site group | A keyword rule on the site's one-line description (desert, sagebrush or semi-desert), not a measured climate class. It can misgroup dry forests, semiarid grasslands and mixed sites. |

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
| Weather | [DP1.00002.001](https://data.neonscience.org/data-products/DP1.00002.001) Single aspirated air temperature and [DP1.00044.001](https://data.neonscience.org/data-products/DP1.00044.001) Precipitation, weighing gauge | monthly overlays in the Small Mammal Tracker's bundle |

- **How it is built.** `scripts/rebuild_all.R` reads the siblings' committed bundles at recorded
  commits; it does not download from NEON or run sibling code. The app runs entirely from the four
  files in `data/` (`cascade.rds`, `search_index.rds`, `cascade_meta.rds` and
  `neon-cascade-codebook.csv`).
- **Last refresh.** The committed family was built from the siblings' source state of 2026-07-03
  17:52:46 UTC, and its annual snapshot ends at 2025. The About tab's *Snapshot and provenance* fold
  shows the values for the deployed build, with the seven source commits.
- **Release.** The committed family records no NEON release for any product; the app says
  "release not recorded". A refresh records the release tag and DOI that each sibling bundle declares.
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
- The rebuild job has no write token. It fetches the seven sibling repositories at their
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
R/cascade_helpers.R      alignment, correlations, circular-shift p, block bootstrap and the data checks
R/site_metadata.R        NEON site codes to names, domains and one-line descriptions
R/source_adapters.R      readers for each sibling bundle (build time only, not deployed)
www/                     styles.css (suite chrome), cascade.css and cascade.js (this app)
data/                    the deployed family plus coverage-overrides.tsv for the refresh gate
manifest.json            Connect Cloud runtime manifest and the 12-file checksum map
scripts/                 rebuild_all.R (the only rebuild entry), contract tests, manifest and workflow guards
.github/workflows/       ci.yml, refresh-data.yml, post-deploy.yml, regenerate-artifacts.yml, discharge-f1-inventory.yml
docs/                    the cover page (index.html), METHODS.md, project-status.md, BUILD-TEST-HANDOFF.md, specs
assets/                  README screenshots (not deployed)
prototypes/              design prototypes outside the deploy surface
DEPLOY.md                deploy and refresh runbook
```

## The rest of the suite

Each explorer covers one NEON data product; this Atlas reads the first seven.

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
