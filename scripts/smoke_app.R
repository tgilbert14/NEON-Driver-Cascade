# Fail a generation before promotion if the exact staged app cannot boot.
setwd_repo_root <- function() {
  if (file.exists("global.R")) return(invisible(normalizePath(".", winslash = "/")))
  arg <- grep("^--file=", commandArgs(trailingOnly = FALSE), value = TRUE)
  if (length(arg)) {
    script <- normalizePath(sub("^--file=", "", arg[1L]),
                            winslash = "/", mustWork = TRUE)
    root <- dirname(dirname(script))
    if (file.exists(file.path(root, "global.R"))) {
      setwd(root)
      return(invisible(root))
    }
  }
  stop("cannot locate repository root (global.R)", call. = FALSE)
}

setwd_repo_root()
scan_env <- new.env(parent = baseenv())
sys.source("scripts/manifest_files.R", envir = scan_env)
runtime_font_files <- c(
  scan_env$DEPLOY_APP_FILES[!grepl("\\.rds$", scan_env$DEPLOY_APP_FILES,
                                  ignore.case = TRUE)],
  "manifest.json")
font_rules <- c(
  bslib_google_font = "\\bfont_google\\s*\\(",
  google_fonts_api = "fonts\\s*\\.\\s*googleapis\\s*\\.\\s*com",
  google_fonts_asset = "fonts\\s*\\.\\s*gstatic\\s*\\.\\s*com",
  remote_font_file = "(?:https?:)?\\s*//[^\\s\"'<>)]*\\.(?:woff2?|ttf|otf|eot)(?:[?#][^\\s\"'<>)]*)?",
  remote_css_import = "@import\\s+(?:url\\s*\\(\\s*)?[\"']?\\s*(?:https?:)?\\s*//",
  remote_font_face = "@font-face\\s*\\{[^}]*\\bsrc\\s*:[^}]*url\\s*\\(\\s*[\"']?\\s*(?:https?:)?\\s*//")
font_leaks <- character()
for (path in runtime_font_files) {
  if (!file.exists(path))
    stop(sprintf("runtime font audit file is missing: %s", path), call. = FALSE)
  text <- paste(readLines(path, warn = FALSE, encoding = "UTF-8"), collapse = "\n")
  hit <- names(font_rules)[vapply(font_rules, function(rule)
    grepl(rule, text, ignore.case = TRUE, perl = TRUE), logical(1))]
  if (length(hit))
    font_leaks <- c(font_leaks, sprintf("%s [%s]", path, paste(hit, collapse = ", ")))
}
if (length(font_leaks))
  stop(sprintf("deployed text has remote-font reference(s): %s",
               paste(font_leaks, collapse = "; ")), call. = FALSE)
for (path in c("global.R", "ui.R", "server.R",
               "R/cascade_helpers.R", "R/site_metadata.R")) {
  parse(path, keep.source = FALSE)
}
eval(parse(file = "global.R", encoding = "UTF-8", keep.source = FALSE), envir = .GlobalEnv)
eval(parse(file = "ui.R", encoding = "UTF-8", keep.source = FALSE), envir = .GlobalEnv)
eval(parse(file = "server.R", encoding = "UTF-8", keep.source = FALSE), envir = .GlobalEnv)
if (!grepl("UTF-?8", Sys.getlocale("LC_CTYPE"), ignore.case = TRUE))
  stop("the app did not activate a UTF-8 runtime locale", call. = FALSE)

if (!exists("ui", inherits = FALSE) || is.null(ui))
  stop("ui.R did not construct the application UI", call. = FALSE)
if (!exists("server", inherits = FALSE) || !is.function(server))
  stop("server.R did not construct a server function", call. = FALSE)

app <- shiny::shinyApp(ui = ui, server = server)
if (!inherits(app, "shiny.appobj"))
  stop("the staged UI and server did not construct a Shiny application", call. = FALSE)

# DEFAULT_SITE: SRER is the owner's settled suite default. Pin it on the
# committed bundle, then replay global.R's own DEFAULT_SITE expression with SRER
# removed so the fallback is proven explicit (JORN/ONAQ/SJER/MOAB first) and
# announced with message(), never silent.
if (!identical(DEFAULT_SITE, "SRER"))
  stop(sprintf("DEFAULT_SITE resolved to '%s' on the committed bundle; expected SRER",
               DEFAULT_SITE), call. = FALSE)
default_site_expr <- Filter(function(e)
  is.call(e) && identical(e[[1L]], as.name("<-")) &&
    identical(e[[2L]], as.name("DEFAULT_SITE")),
  as.list(parse(file = "global.R", encoding = "UTF-8", keep.source = FALSE)))
if (length(default_site_expr) != 1L)
  stop("global.R must contain exactly one top-level DEFAULT_SITE assignment", call. = FALSE)
resolve_default_site <- function(sites) {
  env <- new.env(parent = globalenv())
  env$ALL_SITES <- sites
  env$SITE_LAYERS <- SITE_LAYERS[sites]
  env$RICH_SITES <- intersect(RICH_SITES, sites)
  msgs <- character()
  value <- withCallingHandlers(
    eval(default_site_expr[[1L]][[3L]], env),
    message = function(m) {
      msgs <<- c(msgs, conditionMessage(m))
      invokeRestart("muffleMessage")
    })
  list(value = value, messages = msgs)
}
with_srer <- resolve_default_site(ALL_SITES)
if (!identical(with_srer$value, "SRER") || length(with_srer$messages))
  stop("DEFAULT_SITE replay with SRER present must return SRER without a message",
       call. = FALSE)
preferred_fallback <- c("JORN", "ONAQ", "SJER", "MOAB")
for (sites in list(setdiff(ALL_SITES, "SRER"),
                   setdiff(ALL_SITES, c("SRER", preferred_fallback)))) {
  fb <- resolve_default_site(sites)
  expected_msg <- sprintf("DEFAULT_SITE: SRER unavailable; falling back to %s\n", fb$value)
  if (length(fb$value) != 1L || !(fb$value %in% sites) ||
      !identical(fb$messages, expected_msg))
    stop(sprintf("DEFAULT_SITE fallback was not explicit and announced (got '%s')",
                 paste(fb$value, collapse = ",")), call. = FALSE)
  if (any(preferred_fallback %in% sites) && !(fb$value %in% preferred_fallback) &&
      any(vapply(intersect(preferred_fallback, sites), function(s)
        isTRUE(unname(.has_phen(s))) && SITE_LAYERS[[s]] >= 4L, logical(1))))
    stop(sprintf("DEFAULT_SITE fallback skipped an eligible desert/arid site (got '%s')",
                 fb$value), call. = FALSE)
  cat(sprintf("[PASS] DEFAULT_SITE fallback without SRER%s -> %s (announced)\n",
              if (any(preferred_fallback %in% sites)) "" else " or JORN/ONAQ/SJER/MOAB",
              fb$value))
}
cat("[PASS] DEFAULT_SITE resolves to SRER on the committed bundle\n")

rendered <- htmltools::renderTags(ui)
rendered_points <- utf8ToInt(rendered$html)
forbidden_controls <- c(0:8, 11:12, 14:31, 127:159)
if (any(rendered_points %in% forbidden_controls))
  stop("rendered UI contains a forbidden control code point", call. = FALSE)
if (!grepl("\U0001F517", rendered$html, fixed = TRUE))
  stop("the rendered UI lost its UTF-8 brand mark", call. = FALSE)
if (!is.list(rendered) || !is.character(rendered$html) ||
    length(rendered$html) != 1L || !nzchar(rendered$html))
  stop("the staged UI could not be serialized", call. = FALSE)
# The suite's shared dialog block (www/dialog-focus.js) is the same bytes in every NEON app
# and is on the page as a deferred script, after jQuery and Bootstrap. ci/phone.mjs checks
# in a browser that focus goes back to the control that opened a dialog (DIALOG_OPENERS in
# ci/app.conf); this keeps the block unforked and in the page. A new suite version of the
# block changes the md5 here too.
dialog_focus_md5 <- "8f62d373fa194fc91c31a124a2ef33ed"
if (!file.exists("www/dialog-focus.js") ||
    !identical(unname(tools::md5sum("www/dialog-focus.js")), dialog_focus_md5) ||
    !grepl('<script src="dialog-focus\\.js\\?v=[0-9]+" defer></script>', paste(rendered$head, collapse = "\n")))
  stop(sprintf("the page does not load the suite's shared dialog block (www/dialog-focus.js, md5 %s) as a deferred script",
               dialog_focus_md5), call. = FALSE)
cat(sprintf("[PASS] the page loads the suite's shared dialog block, md5 %s (www/dialog-focus.js)\n", dialog_focus_md5))

# Focus stays on the timeline's keyboard picker when its value changes; the card it opens
# is read out from a polite live region that is on the page from the start, outside the
# picker's output (Shiny makes every output a live region, and one should not sit inside
# another). www/cascade.js fills it.
if (!grepl('<div id="ladderPickLive" class="visually-hidden" role="status" aria-live="polite" aria-atomic="true"></div>',
           rendered$html, fixed = TRUE))
  stop("the timeline has no polite live region of its own to read out the card its picker opens", call. = FALSE)
cat("[PASS] the timeline's picker reads its card out from a polite live region on the page (#ladderPickLive)\n")
# Text the runtime prints from the bundle and the site table: it must satisfy the
# artifact text contract and keep its non-ASCII glyphs through htmltools.
runtime_text_probe <- list(
  links = c(SRCH_CATALOG$phrase, SRCH_CATALOG$labels, SITE_GRID$label),
  signals = SIGNALS$label,
  units = SIGNALS$unit,
  measures = CASCADE_RESPONSES$measure,
  cards = c(CARDS$setting_line, CARDS$driver_line, CARDS$caveat_line, CARDS$confidence_line, CARDS$note_line),
  aquatic = c(AQUATIC_CARDS$setting_line, AQUATIC_CARDS$driver_line, AQUATIC_CARDS$caveat_line,
              AQUATIC_CARDS$note_line, AQUATIC_CARDS$pixel_caveat, names(aquatic_site_choices())),
  bio = site_bio("BLAN"),
  site_choices = names(unlist(cascade_site_choices())),
  qc = unlist(lapply(ALL_SITES, function(site) vapply(
    cascade_qc(site_annual(site), site_links_cached(site), SIGNALS, site)$flags,
    `[[`, character(1), "title")), use.names = FALSE))
cascade_assert_artifact_text(runtime_text_probe, "rendered runtime text probe")
escaped_probe <- as.character(htmltools::htmlEscape(
  paste(unlist(runtime_text_probe, use.names = FALSE), collapse = " | ")))
escaped_points <- utf8ToInt(escaped_probe)
# degree sign, middle dot, superscript two, minus sign, en dash
required_glyphs <- c("\u00b0C", "\u00b7", "m\u00b2", "r = \u2212", "oak\u2013hickory")
if (any(escaped_points %in% forbidden_controls) ||
    !all(vapply(required_glyphs, grepl, logical(1), x = escaped_probe, fixed = TRUE)))
  stop("htmltools corrupted a required UTF-8 runtime glyph", call. = FALSE)
remote_dependency <- vapply(rendered$dependencies, function(dep) {
  src <- unlist(dep$src, recursive = TRUE, use.names = FALSE)
  any(grepl("^\\s*(?:https?:)?//", src, ignore.case = TRUE, perl = TRUE))
}, logical(1))
if (any(remote_dependency))
  stop(sprintf("the staged UI has remote boot dependencies: %s",
               paste(vapply(rendered$dependencies[remote_dependency], `[[`, character(1), "name"),
                     collapse = ", ")), call. = FALSE)
remote_boot_tag <- "<(?:link|script|img|source|video|audio|iframe)\\b[^>]*(?:src|href)\\s*=\\s*['\"]\\s*(?:https?:)?//"
if (grepl(remote_boot_tag, rendered$html, ignore.case = TRUE, perl = TRUE))
  stop("the serialized UI embeds a remote boot resource", call. = FALSE)
for (token in c('class="standing-stock-status"', 'role="status"',
                'aria-live="polite"', 'aria-atomic="true"'))
  if (!grepl(token, rendered$html, fixed = TRUE))
    stop(sprintf("standing-stock live region omitted %s", token), call. = FALSE)

# Page title and lang (suite lint L1): the page call carries both, and the
# serialized head has the title.
if (!identical(attr(ui, "lang"), "en"))
  stop("the page is not lang=\"en\"", call. = FALSE)
if (!grepl("<title>NEON Cross-Product Response Atlas</title>", rendered$head %||% "", fixed = TRUE) &&
    !grepl("<title>NEON Cross-Product Response Atlas</title>", rendered$html, fixed = TRUE))
  stop("the page title is missing", call. = FALSE)
cat("[PASS] page title and lang=\"en\"\n")

# Suite registry: ten explorers, each a GitHub Pages cover, in the footer row.
if (nrow(SUITE_APPS) != 10L || anyDuplicated(SUITE_APPS$slug) ||
    !all(grepl("^https://tgilbert14\\.github\\.io/NEON-[A-Za-z-]+/$", SUITE_APPS$url)))
  stop("SUITE_APPS is not the ten-app registry", call. = FALSE)
footer_links <- regmatches(rendered$html, gregexpr('class="sfr-link"', rendered$html, fixed = TRUE))[[1]]
if (length(footer_links) != 10L ||
    !all(vapply(SUITE_APPS$url, grepl, logical(1), x = rendered$html, fixed = TRUE)))
  stop(sprintf("the footer suite row renders %d links, not the ten registry covers", length(footer_links)),
       call. = FALSE)
cat("[PASS] footer suite row renders ten registry links\n")

# Data-through wording, on hand-written rows with the sentences written out: a land
# line gives the span and each release once; the aquatic line names each product
# with its own date and release, and the provisional date apart from the release.
dt_fx <- data.frame(
  product = c("mammal", "phe", "beetle", "water", "inv", "veg", "plant", "mosq"),
  label = c("Small mammals", "Plant phenology", "Ground beetles", "Water chemistry",
            "Aquatic invertebrates", "Vegetation structure", "Plant diversity", "Mosquitoes"),
  dpid = NA_character_,
  release = c("RELEASE-2026", "unrecorded", "unrecorded", "RELEASE-2026", "RELEASE-2026",
              "RELEASE-2026; unrecorded", "RELEASE-2026", "RELEASE-2026"),
  data_through = c("2024-11", "2024-12", "2023-12", "2026-11", "2024-11", "2024-12", "2024", "2025-03"),
  provisional_from = c(NA, NA, NA, "2025-01-06", NA, NA, NA, "2025-01"),
  doi = c(NA, NA, NA, NA, NA, "10.48443/pypa-qf12", NA, NA),
  stringsAsFactors = FALSE)
dt_want <- list(
  land = "Data through Dec 2023 to Dec 2024, depending on the product (NEON RELEASE-2026; release not recorded in the site bundles the Atlas reads for plant phenology and ground beetles).",
  aquatic = "Data through Nov 2026 for water chemistry (NEON RELEASE-2026, with provisional data from 2025-01-06) and Nov 2024 for aquatic invertebrates (NEON RELEASE-2026).",
  aquatic_one = "Data through Nov 2024 for aquatic invertebrates (NEON RELEASE-2026).",
  one = "Data through Nov 2024 (NEON RELEASE-2026).",
  tie = "Data through Dec 2024 (NEON RELEASE-2026).",
  mixed = "Data through Nov 2024 to Mar 2025, depending on the product (NEON RELEASE-2026; release not recorded in some site bundles the Atlas reads for vegetation structure; provisional data from Jan 2025 for mosquitoes).",
  water = "NEON RELEASE-2026, with provisional data from 2025-01-06",
  veg = "data through Dec 2024 (NEON RELEASE-2026 where a site bundle records one, doi:10.48443/pypa-qf12)")
dt_tie <- dt_fx[c(7, 6), ]          # a bare year first, then a month that ends the same
dt_tie$release <- "RELEASE-2026"
dt_got <- list(
  land = data_through_sentence(dt_fx[1:3, ]),
  aquatic = data_through_sentence(dt_fx[4:5, ], by_product = TRUE),
  aquatic_one = data_through_sentence(dt_fx[5, ], by_product = TRUE),
  one = data_through_sentence(dt_fx[1, ]),
  tie = data_through_sentence(dt_tie),
  mixed = data_through_sentence(dt_fx[c(1, 6, 8), ]),
  water = release_words(dt_fx[4, ]),
  veg = release_text(dt_fx[6, ]))
dt_bad <- names(dt_want)[!vapply(names(dt_want), function(k) identical(dt_got[[k]], dt_want[[k]]), logical(1))]
if (length(dt_bad))
  stop(sprintf("data-through wording drifted: %s", paste(sprintf("%s reads \"%s\"", dt_bad,
       vapply(dt_bad, function(k) paste(dt_got[[k]], collapse = " | "), character(1))), collapse = "; ")),
       call. = FALSE)
cat(sprintf("[PASS] data-through wording: %d hand-written sentences\n", length(dt_want)))

wood_meta <- SITE_META[SITE_META[["site"]] == "WOOD", , drop = FALSE]
if (nrow(wood_meta) != 1L ||
    !identical(as.character(wood_meta[["veg_design_status"]][1]),
               "unsupported-unmatched-plots") ||
    !is.na(wood_meta[["veg_ba_ha"]][1]) ||
    as.integer(wood_meta[["veg_unmatched_record_rows"]][1]) != 452L ||
    as.integer(wood_meta[["veg_unmatched_record_plots"]][1]) != 14L)
  stop("WOOD unsupported vegetation metadata drifted from its reviewed source audit",
       call. = FALSE)

# testServer() does not hydrate input defaults from the UI. Supply the actual
# landing-state values, flush, and materialize representative outputs so req()
# cannot let a broken initial session pass this smoke test vacuously.
shiny::testServer(server, {
  session$setInputs(
    site = DEFAULT_SITE,
    linkPick = "mammal_cpue",
    tabs = "site",
    colorMode = "light",
    sbSort = "default",
    vw = 1200L
  )
  session$flushReact()
  representative <- c(
    "heroStats", "siteBio", "siteSummary", "signalTable", "measuresTable",
    "ladderPlot", "ladderLines", "linkCard", "linkScatterHeader", "linkScatter",
    "linkContext", "linkNotes", "networkPanel", "scoreboard", "aquaticPanel", "qcFlags",
    "aboutPanel")
  runtime_warnings <- character()
  materialized <- withCallingHandlers(
    stats::setNames(lapply(representative, function(id) output[[id]]),
                    representative),
    warning = function(w) {
      runtime_warnings <<- c(runtime_warnings, conditionMessage(w))
      invokeRestart("muffleWarning")
    })
  if (length(runtime_warnings))
    stop(sprintf("initial app outputs emitted warning(s): %s",
                 paste(unique(runtime_warnings), collapse = "; ")), call. = FALSE)
  empty <- names(materialized)[vapply(materialized, function(value) {
    is.null(value) || (is.character(value) && !any(nzchar(value)))
  }, logical(1))]
  if (length(empty))
    stop(sprintf("initial app smoke produced empty output(s): %s",
                 paste(empty, collapse = ", ")), call. = FALSE)

  empty_note <- plotly::plotly_build(note_plot("Empty-state font smoke"))
  note_annotations <- empty_note$x$layout$annotations
  note_family <- if (length(note_annotations) && is.list(note_annotations[[1L]]$font))
    note_annotations[[1L]]$font$family else NULL
  if (!identical(note_family, APP_FONT_STACK))
    stop("Plotly empty-state annotation does not use APP_FONT_STACK", call. = FALSE)

  # About renders the ten-app registry card.
  about_html <- paste(materialized$aboutPanel$html, collapse = "\n")
  n_suite <- lengths(regmatches(about_html, gregexpr('class="suite-app-link', about_html, fixed = TRUE)))
  if (n_suite != 10L)
    stop(sprintf("About suite card renders %d links, not ten", n_suite), call. = FALSE)
  cat("[PASS] About suite card renders ten links\n")

  # Report PDF: the handler exists and writes a non-empty PDF.
  pdf_path <- output[["dlReportPdf"]]
  if (!is.character(pdf_path) || !file.exists(pdf_path) || file.info(pdf_path)$size < 1000 ||
      !identical(readBin(pdf_path, "raw", 4L), charToRaw("%PDF")))
    stop("dlReportPdf did not write a PDF", call. = FALSE)
  cat(sprintf("[PASS] dlReportPdf wrote a %d-byte PDF\n", as.integer(file.info(pdf_path)$size)))

  # Per-flag CSV: every row behind the open flag, not the 200-row view.
  qset <- cascade_qc(site_annual(DEFAULT_SITE), site_links_cached(DEFAULT_SITE), SIGNALS, DEFAULT_SITE)$sets
  qkeys <- names(qset)[vapply(qset, function(x) is.data.frame(x) && nrow(x) > 0, logical(1))]
  if (!length(qkeys)) stop("no QC flag with rows at the default site to exercise dlQcFlag", call. = FALSE)
  session$setInputs(qcInspect = qkeys[1])
  session$flushReact()
  flag_path <- output[["dlQcFlag"]]
  flag_rows <- utils::read.csv(flag_path, comment.char = "#", check.names = FALSE)
  if (nrow(flag_rows) != nrow(qset[[qkeys[1]]]))
    stop(sprintf("dlQcFlag wrote %d rows; the flag has %d", nrow(flag_rows), nrow(qset[[qkeys[1]]])),
         call. = FALSE)
  cat(sprintf("[PASS] dlQcFlag wrote all %d row(s) of flag %s\n", nrow(flag_rows), qkeys[1]))

  # ---- Page text: what a reader is told, read from the rendered outputs ----
  html_of <- function(x) if (is.list(x) && is.character(x$html)) paste(x$html, collapse = "\n")
    else paste(as.character(x), collapse = "\n")
  text_of <- function(x) gsub("\\s+", " ", gsub("<[^>]+>", " ", html_of(x)))
  # A printed correlation or p value: "r = +0.66", "r = \u22120.30", "p = 0.068", "p under 0.001".
  # On the page the spaces beside "=" are no-break spaces (climate_nbsp()).
  shows_number <- function(x)
    grepl("\\br[ \u00a0]=[ \u00a0](\\+|-|\u2212|\\\\u2212)[0-9]|\\b[pP][ \u00a0]=[ \u00a0][0-9]|\\b[pP] under 0", x)
  # A statistic the page would let a narrow screen break: a plain space beside the "="
  # of an r or a p, or between a number and degrees C. The page draws every one of
  # them with no-break spaces; the downloads keep plain spaces.
  plain_stat <- function(x) grepl("(?<![[:alnum:]_.])[rp] = |[0-9] \u00b0C", x, perl = TRUE)
  bound_stat <- function(x) grepl("(?<![[:alnum:]_.])[rp]\u00a0=\u00a0|[0-9]\u00a0\u00b0C", x, perl = TRUE)
  causal_word <- function(x) grepl("\\b(drives|causes|explains)\\b", x, ignore.case = TRUE)
  measure_row <- function(html, response) {
    rows <- strsplit(html, '<tr class="pt-row"', fixed = TRUE)[[1]][-1L]
    hit <- rows[grepl(sprintf('data-shiny-value="%s"', response), rows, fixed = TRUE)]
    if (length(hit) != 1L)
      stop(sprintf("measuresTable renders %d rows for %s", length(hit), response), call. = FALSE)
    gsub("\\s+", " ", gsub("<[^>]+>", " ", sub("</tr>.*$", "", hit)))
  }
  go <- function(site, response) {
    session$setInputs(site = site, linkPick = response)
    session$flushReact()
  }
  lead_of <- function(site, response)
    SUITE_LINKS[SUITE_LINKS$site == site & SUITE_LINKS$response == response &
                  SUITE_LINKS$role == "lead", , drop = FALSE]

  # Santa Rita, a monsoon desert: small mammals name July to September rain the
  # year before, as an expected driver and not as a finding.
  go("SRER", "mammal_cpue")
  srer_table <- html_of(output[["measuresTable"]])
  srer_row <- measure_row(srer_table, "mammal_cpue")
  srer_card <- text_of(output[["linkCard"]])
  if (!grepl("Expected main driver", srer_table, fixed = TRUE) ||
      !grepl("July to September rain, the year before", srer_row, fixed = TRUE) ||
      !grepl("Expected main driver: July to September rain, the year before.", srer_card, fixed = TRUE) ||
      grepl("temperature", srer_row, ignore.case = TRUE) ||
      (!identical(lead_of("SRER", "mammal_cpue")$tier, "supported") &&
         grepl("Supported at this site", paste(srer_row, srer_card), fixed = TRUE)))
    stop("SRER small mammals do not name July to September rain the year before as the expected main driver",
         call. = FALSE)
  cat("[PASS] SRER small mammals name July to September rain, the year before, as the expected main driver\n")

  # Harvard Forest, a temperate forest: no weather driver is stated for small
  # mammals, and the page says so with the same weight as a result.
  go("HARV", "mammal_cpue")
  harv_row <- measure_row(html_of(output[["measuresTable"]]), "mammal_cpue")
  harv_card <- text_of(output[["linkCard"]])
  if (nrow(lead_of("HARV", "mammal_cpue")) ||
      !grepl("none stated", harv_row, fixed = TRUE) ||
      !grepl("No weather driver stated", harv_row, fixed = TRUE) ||
      !grepl("No weather driver is stated for small mammals here.", harv_card, fixed = TRUE) ||
      !grepl("Waiting for ", harv_card, fixed = TRUE) ||
      shows_number(harv_row) || shows_number(harv_card))
    stop("HARV small mammals do not state 'no weather driver' in the table row and on the card",
         call. = FALSE)
  cat("[PASS] HARV small mammals state that no weather driver is expected, in the row and on the card\n")

  # Monsoon-desert plants follow each site's survey month, which the Plant Diversity
  # feed now states (the hold is lifted). Santa Rita surveys in August: species per m2
  # leads with the same year's summer monsoon rain, the card says so, and the winter
  # rain stays only in the lead's corrected p, never listed as a result. The Jornada
  # reads the same way, from its late-summer survey (usually September). No plant row is held anywhere.
  go("SRER", "plant_richness_m2")
  plant_card <- text_of(output[["linkCard"]])
  srer_plant <- SUITE_LINKS[SUITE_LINKS$site == "SRER" & SUITE_LINKS$response == "plant_richness_m2", , drop = FALSE]
  if (!identical(lead_of("SRER", "plant_richness_m2")$driver, "precip_monsoon") ||
      !grepl("usually in August", plant_card, fixed = TRUE) ||
      any(srer_plant$driver == "precip_winter") ||
      !identical(lead_of("SRER", "plant_richness_m2")$p_adj_also_counts, "precip_winter") ||
      grepl("October to March", text_of(output[["linkDrivers"]]), fixed = TRUE))
    stop("SRER plant species do not follow the August survey, or list the kept winter row as a result", call. = FALSE)
  go("JORN", "plant_richness_m2")
  jorn_card <- text_of(output[["linkCard"]])
  if (!identical(lead_of("JORN", "plant_richness_m2")$driver, "precip_monsoon") ||
      !grepl("usually in September", jorn_card, fixed = TRUE))
    stop("JORN plant species do not follow the late-summer survey", call. = FALSE)
  if (any(SUITE_LINKS$response %in% c("plant_richness_m2", "plant_intro_pct") & SUITE_LINKS$tier == "not_ready"))
    stop("a plant row is still held as not ready", call. = FALSE)
  cat("[PASS] SRER plants follow the August survey (monsoon leads, the winter row only in the corrected p); JORN the September survey, the same way; no plant row is held\n")

  # Every site and measure: a correlation or a p is on the page only where the
  # main driver has six or more year-pairs, and nothing says drives, causes or explains.
  result_states <- c("supported", "suggestive", "no_clear_link", "opposite")
  rows_read <- 0L; rows_with_number <- 0L; lines_bound <- 0L
  facts_bound <- 0L; pins_read <- 0L; pins_bound <- 0L; details_bound <- 0L
  # The One link pin cards, one per plotted year, from the scatter widget's render hook.
  pin_htmls <- function() {
    spec <- tryCatch(jsonlite::fromJSON(paste(as.character(output[["linkScatter"]]), collapse = "\n"),
                                        simplifyVector = FALSE), error = function(e) NULL)
    pins <- unlist(lapply(spec$jsHooks$render, function(h) lapply(h$data$cards, function(cd) cd$html)))
    if (is.null(pins)) character() else pins
  }
  for (s in ALL_SITES) {
    session$setInputs(site = s)
    session$flushReact()
    table_html <- html_of(output[["measuresTable"]])
    if (plain_stat(table_html))
      stop(sprintf("%s: the measures table draws an r, a p or a degree value with a plain space", s), call. = FALSE)
    # The setting fact ("the coldest month averages 13 \u00b0C") in the hero and the This site summary.
    hero_html <- html_of(output[["heroStats"]])
    summary_html <- html_of(output[["siteSummary"]])
    if (plain_stat(hero_html) || plain_stat(summary_html))
      stop(sprintf("%s: the hero or the This site summary draws a degree value with a plain space", s), call. = FALSE)
    facts_bound <- facts_bound + bound_stat(hero_html) + bound_stat(summary_html)
    first_screen <- paste(text_of(output[["siteSummary"]]), text_of(output[["heroStats"]]))
    if (shows_number(first_screen) || causal_word(first_screen) ||
        causal_word(gsub("<[^>]+>", " ", table_html)))
      stop(sprintf("%s: the first screen prints a correlation, or says drives, causes or explains", s),
           call. = FALSE)
    for (resp in CASCADE_RESPONSES$response) {
      state <- SITE_GRID$state[SITE_GRID$site == s & SITE_GRID$response == resp]
      session$setInputs(linkPick = resp)
      session$flushReact()
      row <- measure_row(table_html, resp)
      card <- text_of(output[["linkCard"]])
      has <- state %in% result_states
      if (!identical(shows_number(row), has) || !identical(shows_number(card), has))
        stop(sprintf("%s %s (%s): the page %s", s, resp, state,
                     if (has) "omits the result" else "prints a correlation or p without six year-pairs"),
             call. = FALSE)
      card_html <- html_of(output[["linkCard"]])
      context_html <- html_of(output[["linkContext"]])
      if (plain_stat(card_html) || plain_stat(context_html) || (has && !bound_stat(card_html)))
        stop(sprintf("%s %s: the card or the season line draws a statistic with a plain space", s, resp),
             call. = FALSE)
      lines_bound <- lines_bound + bound_stat(card_html) + bound_stat(context_html)
      if (causal_word(card))
        stop(sprintf("%s %s: the card says drives, causes or explains", s, resp), call. = FALSE)
      rows_read <- rows_read + 1L; rows_with_number <- rows_with_number + has
      # Every pin card (the driver's words for the year and the test sentence), then the
      # year detail under the scatter at a year whose driver words hold a degree value.
      pins <- pin_htmls()
      if (any(plain_stat(pins)))
        stop(sprintf("%s %s: a pin card draws a statistic with a plain space", s, resp), call. = FALSE)
      pins_read <- pins_read + length(pins); pins_bound <- pins_bound + sum(bound_stat(pins))
      deg_years <- names(pins)[grepl("[0-9][ \u00a0]\u00b0C", pins)]
      if (length(deg_years)) {
        session$setInputs(scatterYearPick = deg_years[1L])
        session$flushReact()
        detail_html <- html_of(output[["scatterDetail"]])
        if (plain_stat(detail_html) || !bound_stat(detail_html))
          stop(sprintf("%s %s %s: the year detail draws a degree value with a plain space", s, resp, deg_years[1L]),
               call. = FALSE)
        details_bound <- details_bound + 1L
        session$setInputs(scatterYearPick = "")
        session$flushReact()
      }
    }
  }
  cat(sprintf("[PASS] r and p appear only with six or more year-pairs: %d rows and cards read, %d with a number\n",
              rows_read, rows_with_number))
  cat(sprintf("[PASS] the measures table, the card and the season line bind every r, p and degree value with no-break spaces (%d cards and season lines hold one)\n",
              lines_bound))
  if (!facts_bound || !pins_bound || !details_bound)
    stop(sprintf("the hero, pin card and year detail checks read no statistic (%d setting facts, %d pin cards, %d year details)",
                 facts_bound, pins_bound, details_bound), call. = FALSE)
  cat(sprintf("[PASS] the hero, the This site summary, the pin cards and the year detail bind every r, p and degree value (%d setting facts, %d of %d pin cards, %d year details hold one)\n",
              facts_bound, pins_bound, pins_read, details_bound))

  # Under six year-pairs the points are drawn and nothing else: the figure carries
  # no r, no fitted line and says six are needed.
  few <- SITE_GRID[SITE_GRID$state == "too_few" & SITE_GRID$n >= 1L, , drop = FALSE]
  if (!nrow(few))
    stop("no main driver has between one and five year-pairs, so the under-six figure is untested",
         call. = FALSE)
  go(few$site[1L], few$response[1L])
  few_plot <- paste(as.character(output[["linkScatter"]]), collapse = "\n")
  few_spec <- jsonlite::fromJSON(few_plot, simplifyVector = FALSE)
  few_modes <- vapply(few_spec$x$data, function(tr) tr$mode %||% "", character(1))
  if (!grepl("six are needed", few_plot, fixed = TRUE) || shows_number(few_plot) ||
      any(few_modes == "lines"))
    stop(sprintf("%s %s: the under-six figure prints a correlation or draws a fitted line",
                 few$site[1L], few$response[1L]), call. = FALSE)
  cat(sprintf("[PASS] under six year-pairs the figure shows points only (%s %s, %d so far)\n",
              few$site[1L], few$response[1L], few$n[1L]))

  # A tested year whose feed row carries a note: the year detail prints that note once,
  # as the feed gives it, after "Note from the <app> app:" with the app's suite name.
  # Two cases for each feed product whose tested years carry a note, from the feed rows
  # (annual_long) and the lead's year-pairs: the first in site order and the newest
  # year (for ground beetles, JORN 2018 and the 2023 plot cut at SRER). Each case prints
  # the line it read, so the log shows the notes. A thin year keeps its note in the
  # sd-thin line only, and a tested year without a note prints no note line.
  unescape <- function(x) gsub("&amp;", "&", gsub("&lt;", "<", gsub("&gt;", ">", gsub("&#39;", "'",
    gsub("&quot;", "\"", x, fixed = TRUE), fixed = TRUE), fixed = TRUE), fixed = TRUE), fixed = TRUE)
  flat <- function(x) gsub("\\s+", " ", gsub(" ", " ", x))
  times_in <- function(needle, hay) lengths(regmatches(hay, gregexpr(needle, hay, fixed = TRUE)))
  detail_at <- function(site, response, year) {
    go(site, response)
    session$setInputs(scatterYearPick = as.character(year))
    session$flushReact()
    d <- list(html = html_of(output[["scatterDetail"]]), text = flat(unescape(text_of(output[["scatterDetail"]]))))
    session$setInputs(scatterYearPick = "")
    session$flushReact()
    d
  }
  lead_years <- LINK_PAIRS[LINK_PAIRS$role == "lead", c("site", "response", "response_year"), drop = FALSE]
  lead_years$key <- CASCADE_RESPONSES$signal[match(lead_years$response, CASCADE_RESPONSES$response)]
  lead_years <- merge(lead_years, ANNUAL_LONG[, c("site", "key", "year", "product", "thin", "note")],
                      by.x = c("site", "key", "response_year"), by.y = c("site", "key", "year"))
  lead_years <- lead_years[order(lead_years$product, lead_years$site, lead_years$response,
                                 lead_years$response_year, method = "radix"), , drop = FALSE]
  noted <- lead_years[!lead_years$thin & nzchar(trimws(lead_years$note)), , drop = FALSE]
  newest <- noted[order(noted$product, noted$response_year, noted$site, noted$response,
                        method = "radix"), , drop = FALSE]
  note_cases <- unique(rbind(noted[!duplicated(noted$product), , drop = FALSE],
                             newest[!duplicated(newest$product, fromLast = TRUE), , drop = FALSE]))
  note_cases <- note_cases[order(note_cases$product, note_cases$response_year, note_cases$site,
                                 method = "radix"), , drop = FALSE]
  if (!nrow(note_cases))
    stop("no tested year carries a feed note, so the year detail's note line is untested", call. = FALSE)
  for (i in seq_len(nrow(note_cases))) {
    nc <- note_cases[i, ]
    want <- flat(sprintf("Note from the %s app: %s", SUITE_APPS$name[SUITE_APPS$key == nc$product][1], nc$note))
    d <- detail_at(nc$site, nc$response, nc$response_year)
    if (times_in(want, d$text) != 1L || times_in('class="sd-note"', d$html) != 1L ||
        grepl('class="sd-thin"', d$html, fixed = TRUE))
      stop(sprintf("%s %s %d: the year detail does not print the feed's note once as \"%s\"",
                   nc$site, nc$response, nc$response_year, want), call. = FALSE)
    cat(sprintf("[PASS] the year detail at %s %s %d prints \"%s\" once\n",
                nc$site, nc$response, nc$response_year, want))
  }
  bare <- lead_years[!lead_years$thin & !nzchar(trimws(lead_years$note)), , drop = FALSE][1L, ]
  d <- detail_at(bare$site, bare$response, bare$response_year)
  if (!nzchar(d$text) || grepl("sd-note", d$html, fixed = TRUE) || grepl("Note from the", d$text, fixed = TRUE))
    stop(sprintf("%s %s %d: a year without a feed note prints a note line, or no detail",
                 bare$site, bare$response, bare$response_year), call. = FALSE)
  thin_noted <- LINK_THIN_PAIRS[LINK_THIN_PAIRS$role == "lead" & nzchar(trimws(LINK_THIN_PAIRS$note)), , drop = FALSE]
  if (!nrow(thin_noted))
    stop("no thin year with a note is drawn beside a lead, so the note's single print is untested", call. = FALSE)
  tn <- thin_noted[1L, ]
  d <- detail_at(tn$site, tn$response, tn$response_year)
  if (!grepl('class="sd-thin"', d$html, fixed = TRUE) || grepl("sd-note", d$html, fixed = TRUE) ||
      times_in(flat(tn$note), d$text) != 1L)
    stop(sprintf("%s %s %d: a thin year's note is not printed once, in its thin line",
                 tn$site, tn$response, tn$response_year), call. = FALSE)
  cat(sprintf("[PASS] the year detail prints a tested year's feed note once, led by the app's name (%d cases above); a thin year's note stays in its thin line (%s %s %d); a year without a note prints none (%s %s %d)\n",
              nrow(note_cases), tn$site, tn$response, tn$response_year, bare$site, bare$response, bare$response_year))

  # The timeline pin cards, by the key the browser looks up ("<signal>|<year>"). Each key
  # holds one card: where two cards share a key, the widget's JSON renames the second
  # "<key>.1" and the page never shows it, so no key may carry that suffix, and every card
  # shows a value (a year with no value draws no point). A year the feed does not mark
  # thin prints the note the feed gives it once, in the card's foot, in the year detail's
  # words. A thin year the timeline draws has its own card, with its value and its "Why
  # thin" row holding the note once, and no feed note line; those cards equal the thin
  # years drawn (a value, on a drawn series). A year without a note prints none. First
  # the longest note of each product on a drawn series (for ground beetles a 2023 note
  # joined to the app's other notes), then every card at every site.
  ladder_cards <- function(site) {
    session$setInputs(site = site)
    session$flushReact()
    spec <- tryCatch(jsonlite::fromJSON(paste(as.character(output[["ladderPlot"]]), collapse = "\n"),
                                        simplifyVector = FALSE), error = function(e) NULL)
    cards <- list()
    for (h in spec$jsHooks$render) {
      cc <- h$data$cards
      odd <- names(cc)[!grepl("^[A-Za-z0-9_]+\\|[0-9]{4}$", names(cc))]
      if (length(odd))
        stop(sprintf("%s: the timeline holds card keys the browser never looks up (%s): two cards shared a key",
                     site, paste(head(odd, 3), collapse = ", ")), call. = FALSE)
      for (j in seq_along(cc)) cards[[names(cc)[j]]] <- cc[[j]]$html
    }
    cards
  }
  ladder_feed <- ANNUAL_LONG[ANNUAL_LONG$key %in% LADDER_KEYS, , drop = FALSE]
  ladder_feed$card <- paste(ladder_feed$key, ladder_feed$year, sep = "|")
  ladder_feed$want <- ""
  has_note <- !ladder_feed$thin & nzchar(trimws(ladder_feed$note))
  ladder_feed$want[has_note] <- flat(sprintf("Note from the %s app: %s",
    SUITE_APPS$name[match(ladder_feed$product[has_note], SUITE_APPS$key)], ladder_feed$note[has_note]))
  card_kind <- function(site, card, html) {
    r <- ladder_feed[ladder_feed$site == site & ladder_feed$card == card, , drop = FALSE]
    txt <- flat(unescape(text_of(html)))
    where <- sprintf("%s %s", site, sub("|", " ", card, fixed = TRUE))
    if (grepl("<dt>Value</dt><dd>no value</dd>", html, fixed = TRUE))
      stop(sprintf("%s: a timeline card for a year with no value, which draws no point", where), call. = FALSE)
    if (nrow(r) == 1L && nzchar(r$want)) {
      if (times_in(r$want, txt) != 1L || times_in("class='pin-foot'", html) != 1L ||
          grepl("Why thin", txt, fixed = TRUE))
        stop(sprintf("%s: the timeline card does not print the feed's note once as \"%s\"", where, r$want),
             call. = FALSE)
      return("noted")
    }
    if (grepl("pin-foot", html, fixed = TRUE) || grepl("Note from the", txt, fixed = TRUE))
      stop(sprintf("%s: the timeline card prints a feed note line for a year %s", where,
                   if (nrow(r) == 1L && r$thin) "the app marks thin" else "without a note"), call. = FALSE)
    if (nrow(r) == 1L && r$thin) {
      if (!grepl("Why thin", txt, fixed = TRUE) ||
          (nzchar(trimws(r$note)) && times_in(flat(r$note), txt) != 1L))
        stop(sprintf("%s: the card for a year the app marks thin does not show its Why thin row with the note once",
                     where), call. = FALSE)
      return("thin")
    }
    "none"
  }
  # A series the timeline draws: three or more years with a value, not all equal (zscore()
  # leaves a series with no spread blank, and its thin years with it).
  drawn_series <- function(site, key) {
    v <- if (key %in% names(ANNUAL)) ANNUAL[[key]][ANNUAL$site == site] else numeric()
    sum(is.finite(v)) >= 3L && isTRUE(stats::sd(v, na.rm = TRUE) > 0)
  }
  on_drawn <- function(d) d[vapply(seq_len(nrow(d)), function(i) drawn_series(d$site[i], d$key[i]), logical(1)), , drop = FALSE]
  longest <- on_drawn(ladder_feed[nzchar(ladder_feed$want) & is.finite(ladder_feed$value), , drop = FALSE])
  longest <- longest[order(longest$product, -nchar(longest$note), longest$site, longest$key, longest$year,
                           method = "radix"), , drop = FALSE]
  longest <- longest[!duplicated(longest$product), , drop = FALSE]
  if (!nrow(longest))
    stop("no drawn timeline year carries a feed note, so the timeline card's note line is untested", call. = FALSE)
  for (i in seq_len(nrow(longest))) {
    lc <- longest[i, ]
    html <- ladder_cards(lc$site)[[lc$card]]
    if (is.null(html))
      stop(sprintf("%s %s %d: the timeline draws no card for a noted year", lc$site, lc$key, lc$year), call. = FALSE)
    card_kind(lc$site, lc$card, html)
    cat(sprintf("[PASS] the timeline card at %s %s %d prints \"%s\" once\n", lc$site, lc$key, lc$year, lc$want))
  }
  # The timeline's keyboard picker (output$ladderPicker, a native select) lists exactly the
  # cards the chart holds, under the keys the browser looks up, after a prompt with an empty
  # value: one group per series labelled as its cards' Signal row, the years in order, a
  # year the app marks thin named "<year>, thin year" as the chart names it. A site with
  # no card shows no picker.
  ladder_picker <- function(site, cards) {
    html <- tryCatch(html_of(output[["ladderPicker"]]), error = function(e) NULL)
    if (!length(cards)) {
      if (length(html) && grepl("<select", html, fixed = TRUE))
        stop(sprintf("%s: the timeline picker lists years the chart holds no card for", site), call. = FALSE)
      return(c(plotted = 0L, thin = 0L))
    }
    if (!length(html) || !grepl('<select[^>]* id="ladderPick"', html))
      stop(sprintf("%s: the timeline has no keyboard picker for its %d cards", site, length(cards)), call. = FALSE)
    if (grepl("selectize", html, fixed = TRUE))
      stop(sprintf("%s: the timeline picker is not a native select", site), call. = FALSE)
    sel <- regmatches(html, regexpr('(?s)<select[^>]* id="ladderPick".*?</select>', html, perl = TRUE))
    opts <- regmatches(sel, gregexpr('<option value="[^"]*"[^>]*>[^<]*</option>', sel))[[1]]
    value_of <- function(o) unescape(sub('^<option value="([^"]*)".*$', "\\1", o))
    text_in <- function(o) unescape(sub("^<option[^>]*>([^<]*)</option>$", "\\1", o))
    if (!length(opts) || value_of(opts[1]) != "" || text_in(opts[1]) != "Choose a series and year…")
      stop(sprintf("%s: the timeline picker does not open on the prompt \"Choose a series and year…\" with an empty value", site), call. = FALSE)
    grp <- regmatches(sel, gregexpr('(?s)<optgroup label="[^"]*">.*?</optgroup>', sel, perl = TRUE))[[1]]
    rows <- do.call(rbind, lapply(grp, function(g) {
      op <- regmatches(g, gregexpr('<option value="[^"]*"[^>]*>[^<]*</option>', g))[[1]]
      data.frame(group = unescape(sub('(?s)^<optgroup label="([^"]*)">.*$', "\\1", g, perl = TRUE)),
                 value = value_of(op), text = text_in(op), stringsAsFactors = FALSE)
    }))
    if (is.null(rows) || length(opts) != nrow(rows) + 1L || anyDuplicated(rows$value) ||
        !setequal(rows$value, names(cards)) || nrow(rows) != length(cards))
      stop(sprintf("%s: the timeline picker lists %d years in groups (%d options in all) against the chart's %d cards",
                   site, if (is.null(rows)) 0L else nrow(rows), length(opts) - 1L, length(cards)), call. = FALSE)
    html_card <- unlist(cards[rows$value], use.names = FALSE)
    signal <- unescape(sub("(?s)^.*?<dt>Signal</dt><dd>([^<]*)</dd>.*$", "\\1", html_card, perl = TRUE))
    thin <- grepl("<dt>Why thin</dt>", html_card, fixed = TRUE)
    yr <- sub("^.*\\|", "", rows$value)
    want <- ifelse(thin, paste0(yr, ", thin year"), yr)
    bad <- which(rows$group != signal | rows$text != want)
    if (length(bad))
      stop(sprintf("%s %s: the timeline picker names it \"%s\" under \"%s\", the card reads \"%s\" for \"%s\"",
                   site, rows$value[bad[1]], rows$text[bad[1]], rows$group[bad[1]], want[bad[1]], signal[bad[1]]),
           call. = FALSE)
    for (g in split(as.integer(yr), factor(rows$group, unique(rows$group))))
      if (is.unsorted(g)) stop(sprintf("%s: the timeline picker lists a series' years out of order", site), call. = FALSE)
    c(plotted = sum(!thin), thin = sum(thin))
  }
  kinds <- character(); picked <- c(plotted = 0L, thin = 0L)
  for (s in ALL_SITES) {
    cards <- ladder_cards(s)
    kinds <- c(kinds, vapply(names(cards), function(cd) card_kind(s, cd, cards[[cd]]), character(1)))
    picked <- picked + ladder_picker(s, cards)
  }
  if (sum(picked) != length(kinds))
    stop(sprintf("the timeline pickers list %d years against %d timeline cards", sum(picked), length(kinds)), call. = FALSE)
  cat(sprintf("[PASS] the timeline's keyboard picker at %d sites lists exactly the %d cards the chart holds (%d plotted years, %d thin years), after a prompt with an empty value, one group per series\n",
              length(ALL_SITES), sum(picked), picked[["plotted"]], picked[["thin"]]))
  thin_drawn <- on_drawn(ladder_feed[ladder_feed$thin & is.finite(ladder_feed$value), , drop = FALSE])
  if (!sum(kinds == "noted") || !nrow(thin_drawn) || sum(kinds == "thin") != nrow(thin_drawn))
    stop(sprintf("the timeline cards read %d noted cards and %d thin-year cards, against %d thin years drawn",
                 sum(kinds == "noted"), sum(kinds == "thin"), nrow(thin_drawn)), call. = FALSE)
  go(tn$site, tn$response)
  cat(sprintf("[PASS] every timeline card at %d sites sits under its own key with a value and prints a year's feed note once, in the year detail's words (%d of %d cards); each of the %d thin years drawn has its own card with its Why thin row and no feed note line\n",
              length(ALL_SITES), sum(kinds == "noted"), length(kinds), sum(kinds == "thin")))

  # The network view. Only a tested link prints a p, with its family size. Rows
  # stated with low confidence are counted across sites with no sign test and
  # carry no p anywhere on the page; each site's own test still counts in the
  # per-site tally, and the block says so rather than that they enter no verdict.
  net_html <- html_of(output[["networkPanel"]])
  net_parts <- strsplit(net_html, '<div class="net-block">', fixed = TRUE)[[1]]
  net_head <- gsub("<[^>]+>", " ", net_parts[1L])
  net_blocks <- gsub("<[^>]+>", " ", net_parts[-1L])
  low_head <- "Stated with low confidence, not tested across sites"
  low_block <- net_blocks[grepl(low_head, net_blocks, fixed = TRUE)]
  n_low <- sum(POOLED$class == "low_confidence")
  n_tested <- sum(POOLED$display == "tested")
  if (any(shows_number(net_blocks)) ||
      length(low_block) != as.integer(n_low > 0L) ||
      (n_low > 0L && lengths(regmatches(net_parts[-1L][grepl(low_head, net_blocks, fixed = TRUE)],
                                        gregexpr("<li>", net_parts[-1L][grepl(low_head, net_blocks, fixed = TRUE)],
                                                 fixed = TRUE))) != n_low) ||
      (n_low > 0L && (!grepl("A count of sites only, with no sign test across sites.", low_block, fixed = TRUE) ||
                        !grepl("own test still counts in the tally below.", low_block, fixed = TRUE))) ||
      grepl("tested verdict", gsub("<[^>]+>", " ", net_html), fixed = TRUE))
    stop("the network view prints a p for a link that is not tested, drops a low-confidence row, or says a low-confidence row enters no verdict",
         call. = FALSE)
  if (n_tested > 0L &&
      (!shows_number(net_head) ||
         !grepl(sprintf("corrected for %d pooled test", POOLED$family_size[1L]), net_head, fixed = TRUE) ||
         !all(vapply(NETWORK_LINES$tested, function(t) grepl(t$headline, net_head, fixed = TRUE), logical(1)))))
    stop("the network view does not print the tested count with its p and family size", call. = FALSE)
  if (plain_stat(net_html) ||
      !all(vapply(NETWORK_LINES$tested, function(t)
        grepl(htmltools::htmlEscape(climate_nbsp(t$detail)), net_html, fixed = TRUE), logical(1))))
    stop("the network view draws a statistic with a plain space", call. = FALSE)
  if (!grepl("No weather driver leads at ", net_head, fixed = TRUE) ||
      !grepl(PRIOR_TABLE_STATUS, net_head, fixed = TRUE) || causal_word(gsub("<[^>]+>", " ", net_html)))
    stop("the network view lost its 'no weather driver' line or its not-a-fresh-test line", call. = FALSE)
  cat(sprintf("[PASS] network view: %d tested with a p and the family size; %d low-confidence rows counted, no p\n",
              n_tested, n_low))

  # Beside the network's per-site tally, three sentences in this order: how many
  # would come out that way by chance, the same split by stated confidence, and
  # how many could read supported or why none can.
  tally_block <- net_blocks[grepl("Each site on its own", net_blocks, fixed = TRUE)]
  if (length(tally_block) != 1L || !grepl(TIER_TALLY$tally, tally_block, fixed = TRUE) ||
      !nzchar(TIER_TALLY$chance) || !nzchar(TIER_TALLY$split_line) || !nzchar(TIER_TALLY$supported_line) ||
      !grepl("By chance alone", tally_block, fixed = TRUE) ||
      !grepl(paste(TIER_TALLY$chance, TIER_TALLY$split_line, TIER_TALLY$supported_line), tally_block, fixed = TRUE))
    stop("the network view lost the per-site tally or one of the three sentences beside it, or their order", call. = FALSE)
  cat(sprintf("[PASS] network view: the tally (%d leads, %d suggestive) prints its three sentences beside it: %s %s %s\n",
              TIER_TALLY$leads, TIER_TALLY$suggestive, TIER_TALLY$chance, TIER_TALLY$split_line,
              TIER_TALLY$supported_line))

  # The all-sites grid: five kinds of empty cell, and a cell's tooltip carries r
  # only where six or more year-pairs exist.
  board <- html_of(output[["scoreboard"]])
  board_cells <- regmatches(board, gregexpr('<td class="sb-cell[^>]*>', board))[[1]]
  board_states <- sub('^<td class="sb-cell sb-clk st-([a-z_]+)".*$', "\\1", board_cells)
  if (length(board_cells) != nrow(SITE_GRID) ||
      !identical(sort(unname(table(board_states)[result_states[result_states %in% board_states]])),
                 sort(unname(table(SITE_GRID$state)[result_states[result_states %in% board_states]]))) ||
      any(shows_number(board_cells) != (board_states %in% result_states)) ||
      !grepl("Five different kinds of empty cell", board, fixed = TRUE) ||
      !grepl("never sorted or coloured by it", board, fixed = TRUE) || causal_word(gsub("<[^>]+>", " ", board)))
    stop("the all-sites grid shows r in a cell without six year-pairs, or lost its legend", call. = FALSE)
  cat(sprintf("[PASS] all-sites grid: %d cells, r in the tooltip of %d\n", length(board_cells),
              sum(board_states %in% result_states)))

  # Puerto Rico: wherever a GUAN or LAJA link with a 2017 weather year is shown, one
  # line says the weather record there does not hold Hurricane Maria: on the card,
  # under the site's table and in the grid cell's tooltip.
  pr <- CARDS[grepl(CASCADE_MARIA_LINE, CARDS$note_line, fixed = TRUE), c("site", "response"), drop = FALSE]
  if (!nrow(pr) || !all(pr$site %in% c("GUAN", "LAJA")))
    stop("no Puerto Rico card carries the Hurricane Maria line, or a card elsewhere does", call. = FALSE)
  for (i in seq_len(nrow(pr))) {
    go(pr$site[i], pr$response[i])
    pr_cell <- board_cells[grepl(sprintf('data-shiny-value="%s|%s"', pr$site[i], pr$response[i]), board_cells, fixed = TRUE)]
    if (!grepl(CASCADE_MARIA_LINE, text_of(output[["linkCard"]]), fixed = TRUE) ||
        lengths(regmatches(text_of(output[["measuresTable"]]),
                           gregexpr(CASCADE_MARIA_LINE, text_of(output[["measuresTable"]]), fixed = TRUE))) != 1L ||
        length(pr_cell) != 1L || !grepl(CASCADE_MARIA_LINE, pr_cell, fixed = TRUE))
      stop(sprintf("%s %s: the card, the table or the grid cell omits the Hurricane Maria line", pr$site[i], pr$response[i]),
           call. = FALSE)
  }
  cat(sprintf("[PASS] Hurricane Maria line on the card, under the table and in the grid cell: %s\n",
              paste(pr$site, pr$response, collapse = ", ")))

  # The aquatic context: the desert stream opens it, and every aquatic site renders
  # one card per aquatic measure, water chemistry by water year, a number only with
  # six or more years, never a land site and never a count across sites.
  aq_open <- html_of(output[["aquaticPanel"]])
  if (!grepl(sprintf("%s · ", AQUATIC_DEFAULT_SITE), aq_open, fixed = TRUE) || !identical(AQUATIC_DEFAULT_SITE, "SYCA"))
    stop("the aquatic context does not open at Sycamore Creek (SYCA)", call. = FALSE)
  aq_read <- 0L; aq_number <- 0L; aq_lines <- 0L
  for (s in AQUATIC_SITE_TABLE$site) {
    session$setInputs(aqSite = s)
    session$flushReact()
    h <- html_of(output[["aquaticPanel"]])
    parts <- strsplit(h, '<div class="aq-card aq-', fixed = TRUE)[[1]][-1L]
    cd <- AQUATIC_CARDS[AQUATIC_CARDS$site == s, , drop = FALSE]
    tiers <- sub('^([a-z_]+)".*$', "\\1", parts)
    if (plain_stat(h) || (any(tiers %in% result_states) && !bound_stat(h)))
      stop(sprintf("aquatic site %s: the panel draws a statistic with a plain space", s), call. = FALSE)
    if (length(parts) != nrow(cd) || !setequal(tiers, as.character(cd$tier)) ||
        causal_word(gsub("<[^>]+>", " ", h)) || length(intersect(regmatches(h, gregexpr("\\b[A-Z]{4}\\b", h))[[1]], setdiff(ALL_SITES, s))))
      stop(sprintf("aquatic site %s: wrong cards, a causal word or a land site on the panel", s), call. = FALSE)
    for (j in seq_along(parts)) {
      txt <- gsub("\\s+", " ", gsub("<[^>]+>", " ", parts[j]))
      has <- tiers[j] %in% result_states
      if (!identical(shows_number(txt), has))
        stop(sprintf("aquatic site %s (%s): the card %s", s, tiers[j],
                     if (has) "omits its result" else "prints a correlation or p without six years"), call. = FALSE)
      aq_read <- aq_read + 1L; aq_number <- aq_number + has
    }
    if (sum(grepl("by water year", parts, fixed = TRUE)) != sum(cd$response %in% c("swc_spc", "swc_doc")))
      stop(sprintf("aquatic site %s: a water chemistry card is not labelled by water year", s), call. = FALSE)
    aq_dt <- regmatches(h, gregexpr('(?s)<p class="data-through">.*?</p>', h, perl = TRUE))[[1]]
    if (length(aq_dt) != as.integer(any(is.finite(cd$first_year))) || grepl("PROVISIONAL", h, fixed = TRUE) ||
        (length(aq_dt) && grepl("small mammals|plant|birds|mosquitoes|beetles|vegetation", aq_dt, ignore.case = TRUE)))
      stop(sprintf(paste0("aquatic site %s: %d data-through lines (one when a measure has a year on file), ",
                          "the feed's compound release, or a land product on the line"), s, length(aq_dt)),
           call. = FALSE)
    aq_lines <- aq_lines + length(aq_dt)
  }
  cat(sprintf("[PASS] aquatic context: %d cards at %d sites, %d with a number, water chemistry by water year; %d data-through lines\n",
              aq_read, nrow(AQUATIC_SITE_TABLE), aq_number, aq_lines))

  # Data-through lines. Santa Rita's line covers the seven products measured at land
  # sites and, at the reviewed sibling pins, reads Dec 2023 to Dec 2024: no aquatic
  # product, no feed's compound release, provisional data only when a land product
  # records a date, and each release tag once. Sycamore Creek's aquatic card names
  # each product on file there with its feed's date and release, and the date its
  # provisional data begin as its own part.
  sp_now <- CASCADE$meta$source_products
  land_sp <- sp_now[!sp_now$product %in% c("water", "inv"), , drop = FALSE]
  go("SRER", "mammal_cpue")
  srer_through <- trimws(text_of(output[["dataThrough"]]))
  land_tags <- unique(unlist(regmatches(land_sp$release, gregexpr("RELEASE-[0-9]{4}", land_sp$release))))
  tag_count <- vapply(land_tags, function(t)
    lengths(regmatches(srer_through, gregexpr(t, srer_through, fixed = TRUE))), integer(1))
  if (nrow(land_sp) != 7L ||
      !grepl("Data through Dec 2023 to Dec 2024, depending on the product (", srer_through, fixed = TRUE) ||
      grepl("PROVISIONAL", srer_through, fixed = TRUE) ||
      grepl("provisional", srer_through, fixed = TRUE) != any(!is.na(land_sp$provisional_from)) ||
      grepl("water chemistry|aquatic invertebrates", srer_through, ignore.case = TRUE) ||
      !length(land_tags) || any(tag_count != 1L))
    stop(sprintf(paste0("SRER's data-through line reads \"%s\". It must cover the seven land products only, read ",
                        "Dec 2023 to Dec 2024 at the reviewed sibling pins (when a land product's data-through date ",
                        "moves, update this expectation by commit), carry no compound release and state each release once"),
                 srer_through), call. = FALSE)
  session$setInputs(aqSite = "SYCA")
  session$flushReact()
  syca_html <- html_of(output[["aquaticPanel"]])
  syca_line <- regmatches(syca_html, gregexpr('(?s)<p class="data-through">.*?</p>', syca_html, perl = TRUE))[[1]]
  syca_text <- trimws(gsub("\\s+", " ", gsub("<[^>]+>", " ", paste(syca_line, collapse = " "))))
  syca_cards <- AQUATIC_CARDS[AQUATIC_CARDS$site == "SYCA", , drop = FALSE]
  syca_products <- unique(CASCADE_AQUATIC_RESPONSES$product[
    CASCADE_AQUATIC_RESPONSES$response %in% syca_cards$response[is.finite(syca_cards$first_year)]])
  aq_word <- c(water = "water chemistry", inv = "aquatic invertebrates")
  syca_want <- vapply(syca_products, function(p) {
    r <- sp_now[sp_now$product == p, , drop = FALSE]
    sprintf("for %s (NEON %s%s)", aq_word[[p]], r$release,
            if (is.na(r$provisional_from)) "" else sprintf(", with provisional data from %s", r$provisional_from))
  }, character(1))
  if (length(syca_line) != 1L || !"water" %in% syca_products ||
      !all(vapply(syca_want, grepl, logical(1), x = syca_text, fixed = TRUE)) ||
      grepl("PROVISIONAL", syca_text, fixed = TRUE))
    stop(sprintf("SYCA's aquatic data-through line reads \"%s\"; it must name %s", syca_text,
                 paste(syca_want, collapse = " and ")), call. = FALSE)
  cat(sprintf("[PASS] data-through lines: SRER \"%s\" | SYCA \"%s\"\n", srer_through, syca_text))

  # The release lines on About and in the site report read the same parts: About
  # lists all nine products, none with the compound release; the PDF report of a land
  # site names the seven land products only.
  about_rel <- regmatches(about_html, gregexpr('(?s)<span class="src-release">.*?</span>', about_html, perl = TRUE))[[1]]
  about_rel_text <- gsub("\\s+", " ", gsub("<[^>]+>", " ", about_rel))
  water_sp <- sp_now[sp_now$product == "water", , drop = FALSE]
  water_about <- sprintf("(NEON %s%s)", water_sp$release,
                         if (is.na(water_sp$provisional_from)) "" else
                           sprintf(", with provisional data from %s", water_sp$provisional_from))
  pdf_text <- unlist(lapply(report_pdf_blocks("SRER"), function(b) if (is.list(b)) b$text))
  pdf_rel <- pdf_text[grepl("^(Releases|Data): ", pdf_text)]
  if (length(about_rel) != 9L || any(grepl("PROVISIONAL", about_rel_text, fixed = TRUE)) ||
      !any(grepl(water_about, about_rel_text, fixed = TRUE)) ||
      length(pdf_rel) != 2L || any(grepl("PROVISIONAL", pdf_rel, fixed = TRUE)) ||
      any(grepl("water chemistry|aquatic invertebrates|DP1[.]20093|DP1[.]20120", pdf_rel, ignore.case = TRUE)) ||
      lengths(regmatches(pdf_rel[1], gregexpr("data through ", pdf_rel[1], fixed = TRUE))) != 7L)
    stop("About or the SRER site report prints a release line with the compound release or an aquatic product on a land site",
         call. = FALSE)
  cat("[PASS] About lists nine release lines; the SRER report names the seven land products only\n")

  # About: the retired number is named once, and the pre-season window is described.
  about_text <- gsub("\\s+", " ", gsub("<[^>]+>", " ", about_html))
  about_required <- c(
    "Until December 2026 this read 15 of 18 with NEON tower annual temperature.",
    "The pre-season window ends in the month green-up usually falls at the site",
    "computed in the Atlas",
    "It cannot show that weather sets any of these numbers.",
    "Rows stated with low confidence are shown as counts, with no sign test across sites.",
    "own test still counts in the All sites tally.",
    "Only an expected main driver stated with moderate or strong confidence can reach it",
    "A lead stated with low confidence can never read supported, though with six or more year-pairs it is tested and counted in the All sites tally like any other.",
    "Tree growth is shown as context and not tested in this release.",
    "the weather record at the Puerto Rico sites does not hold Hurricane Maria in September 2017",
    "is a water-year number (October to September, named by the year it ends in)")
  about_missing <- about_required[!vapply(about_required, grepl, logical(1), x = about_text, fixed = TRUE)]
  if (length(about_missing) || causal_word(about_text) || grepl("tested verdict", about_text, fixed = TRUE) ||
      lengths(regmatches(about_text, gregexpr("15 of 18", about_text, fixed = TRUE))) != 1L)
    stop(sprintf("About tab omitted or repeated required sentence(s): %s",
                 paste(about_missing, collapse = " | ")), call. = FALSE)
  cat("[PASS] About names the retired 15 of 18 once and describes the pre-season window\n")

  # The About tab names no hold the family does not contain. Each clause there that
  # says something is held as not ready must name only measures the family's cards
  # hold as not ready; a clause that names no measure needs at least one such card.
  held_now <- unique(CARDS$response[CARDS$tier %in% "not_ready"])
  hold_measures <- list(
    "\\bplants?\\b" = c("plant_richness_m2", "plant_intro_pct"), "\\bbeetles?\\b" = "beetle_activity",
    "\\bmammals?\\b" = "mammal_cpue", "\\bmosquito(es)?\\b" = "mosq_activity", "\\bbirds?\\b" = "bird_index",
    "\\bgreen-up\\b" = "greenup_doy", "\\btrees?\\b" = "veg_dbh_increment")
  about_tab_text <- gsub("\\s+", " ", gsub("<[^>]+>", " ", paste(
    c(materialized$qcFlags$html, about_html, output[["codebook"]]$html), collapse = "\n")))
  hold_clauses <- unlist(strsplit(unlist(strsplit(about_tab_text, "(?<=[.!?])\\s+", perl = TRUE)),
                                  "[,;:]\\s+"))
  hold_clauses <- hold_clauses[grepl("held as not ready", hold_clauses, fixed = TRUE)]
  hold_false <- hold_clauses[vapply(hold_clauses, function(clause) {
    named <- Filter(function(rx) grepl(rx, clause, ignore.case = TRUE, perl = TRUE), names(hold_measures))
    if (!length(named)) return(!length(held_now))
    !all(vapply(named, function(rx) any(hold_measures[[rx]] %in% held_now), logical(1)))
  }, logical(1))]
  if (length(hold_false))
    stop(sprintf("About names a hold the family does not contain (cards held as not ready: %s): %s",
                 if (length(held_now)) paste(held_now, collapse = ", ") else "none",
                 paste(hold_false, collapse = " | ")), call. = FALSE)
  cat(sprintf("[PASS] About names no hold the family does not contain: %d clause(s) name a hold; cards held as not ready: %s\n",
              length(hold_clauses), if (length(held_now)) paste(held_now, collapse = ", ") else "none"))

  # Exports: every CSV handler writes a table that reads back with the rows of
  # the table it exports, so no handler still reads the old pairing shape.
  go(DEFAULT_SITE, "mammal_cpue")
  read_export <- function(id) {
    path <- output[[id]]
    if (!is.character(path) || !file.exists(path) || file.info(path)$size < 1L)
      stop(sprintf("%s did not write a file", id), call. = FALSE)
    list(lines = readLines(path, warn = FALSE, encoding = "UTF-8"),
         table = utils::read.csv(path, comment.char = "#", check.names = FALSE, stringsAsFactors = FALSE))
  }
  expect_rows <- c(
    dlAnnual = nrow(site_annual(DEFAULT_SITE)),
    dlLinks = nrow(site_links_cached(DEFAULT_SITE)),
    dlPairs = sum(LINK_PAIRS$site == DEFAULT_SITE),
    dlSuite = nrow(SUITE_LINKS), dlPooled = nrow(POOLED), dlPriors = nrow(PRIORS),
    dlCodebook = nrow(CODEBOOK))
  exports <- lapply(stats::setNames(names(expect_rows), names(expect_rows)), read_export)
  wrong_rows <- names(expect_rows)[vapply(names(expect_rows), function(id)
    nrow(exports[[id]]$table) != expect_rows[[id]], logical(1))]
  if (length(wrong_rows))
    stop(sprintf("export(s) with the wrong row count: %s", paste(wrong_rows, collapse = ", ")), call. = FALSE)
  pooled_export <- exports$dlPooled
  tested_export <- pooled_export$table[pooled_export$table$display == "tested", , drop = FALSE]
  if (!all(c("p_sign", "p_holm", "family_size", "p_exploratory", "went_without_2020",
             "voting_without_2020", "went_without_2020_2021") %in% names(pooled_export$table)) ||
      !any(grepl("EXPLORATORY ONLY", pooled_export$lines, fixed = TRUE)) ||
      any(grepl("tested verdict", pooled_export$lines, fixed = TRUE)) ||
      !any(exports$dlSuite$lines == sprintf("# %s", TIER_TALLY$tally)) ||
      !any(exports$dlSuite$lines == sprintf("# %s", cascade_tally_chance_text(TIER_TALLY))) ||
      !all(c("site", "response", "role", "driver", "lag", "tier", "n", "r", "p", "p_adj", "lo", "hi",
             "r_detrended", "years") %in% names(exports$dlSuite$table)) ||
      any(c("from", "to", "biome", "biome_class") %in%
            unlist(lapply(exports, function(e) names(e$table)))) ||
      (nrow(tested_export) > 0L && anyNA(tested_export$went_without_2020)) ||
      !all(vapply(exports[c("dlLinks", "dlSuite", "dlPooled", "dlPairs")], function(e)
        any(grepl("not comparable between sites", e$lines, fixed = TRUE)), logical(1))))
    stop("an export lost its stated-link columns, its exploratory label, its tally sentences or its within-site note",
         call. = FALSE)
  # A feed's note travels with its row in every export that writes annual rows, in the
  # product app's own words. A row of one series (year-pairs, the unusual-year QC rows)
  # carries it in feed_note with nothing added; a row of one year (the annual CSV, the
  # report's annual signals) carries every note of that year in feed_notes, each after the
  # column it belongs to ("<column>: <note>"), joined with " | ". An empty cell means the
  # app wrote no note. Each check reads the file back with read.csv() and counts its fields
  # line by line; each is its own function so it can be run alone.
  feed_note_of <- function(site, key, year) {
    i <- match(paste(site, key, year), paste(ANNUAL_LONG$site, ANNUAL_LONG$key, ANNUAL_LONG$year))
    w <- ANNUAL_LONG$note[i]
    w[is.na(w) | !nzchar(trimws(w))] <- ""
    w
  }
  read_back <- function(path, what) {
    tab <- utils::read.csv(path, comment.char = "#", check.names = FALSE, stringsAsFactors = FALSE,
                           colClasses = "character", encoding = "UTF-8")
    widths <- utils::count.fields(path, sep = ",", quote = "\"", comment.char = "#", blank.lines.skip = TRUE)
    if (any(widths != ncol(tab)))
      stop(sprintf("%s: lines with %s fields against %d columns", what, paste(unique(widths), collapse = "/"), ncol(tab)), call. = FALSE)
    list(tab = tab, lines = readLines(path, warn = FALSE, encoding = "UTF-8"))
  }
  wide_want <- function(site, years, keys) vapply(years, function(y) {
    n <- feed_note_of(site, keys, y)
    if (!any(nzchar(n))) "" else paste(sprintf("%s: %s", keys[nzchar(n)], n[nzchar(n)]), collapse = " | ")
  }, character(1), USE.NAMES = FALSE)
  note_checks <- list(
    "no feed note holds the separator \" | \"" = function(notes = ANNUAL_LONG$note) {
      held <- which(grepl(" | ", notes, fixed = TRUE))
      if (length(held))
        stop(sprintf("%d feed note(s) hold \" | \", which feed_notes uses to join notes: %s", length(held),
                     substr(notes[held[1]], 1, 80)), call. = FALSE)
      sprintf("none of the %d feed notes holds \" | \"", sum(!is.na(notes) & nzchar(trimws(notes))))
    },
    "year-pairs export: feed_note" = function() {
      pair_feed <- function(site) {
        lp <- LINK_PAIRS[LINK_PAIRS$site == site, , drop = FALSE]
        feed_note_of(lp$site, CASCADE_RESPONSES$signal[match(lp$response, CASCADE_RESPONSES$response)], lp$response_year)
      }
      all_notes <- unlist(lapply(ALL_SITES, function(s) setNames(pair_feed(s), rep(s, sum(LINK_PAIRS$site == s)))))
      busy <- all_notes[nzchar(all_notes)]
      busy <- busy[order(-nchar(gsub("[^,;]", "", busy)), names(busy), method = "radix")]
      out <- character()
      for (s in unique(c("SRER", names(busy)[1]))) {
        session$setInputs(site = s); session$flushReact()
        r <- read_back(output[["dlPairs"]], sprintf("%s year-pairs export", s))
        want <- pair_feed(s)
        lp <- LINK_PAIRS[LINK_PAIRS$site == s, , drop = FALSE]
        if (!"feed_note" %in% names(r$tab) || nrow(r$tab) != length(want) || !identical(unname(r$tab$feed_note), want) ||
            !any(startsWith(r$lines, "# feed_note = the note the product app wrote")))
          stop(sprintf("%s: the year-pairs export does not carry each response year's feed note in feed_note", s), call. = FALSE)
        if (s == "SRER") {
          hit <- which(CASCADE_RESPONSES$signal[match(lp$response, CASCADE_RESPONSES$response)] == "beetle_activity" & lp$response_year == 2023L)
          if (!length(hit) || !all(r$tab$feed_note[hit] == "6 plots per site from 2023") || all(nzchar(r$tab$feed_note)))
            stop("SRER: the year-pairs export does not read \"6 plots per site from 2023\" on ground beetles 2023, or has no row without a note", call. = FALSE)
        }
        out <- c(out, sprintf("%s %d of %d rows noted", s, sum(nzchar(r$tab$feed_note)), nrow(r$tab)))
      }
      paste0(paste(out, collapse = ", "), "; SRER ground beetles 2023 reads \"6 plots per site from 2023\"")
    },
    "unusual-year QC rows: feed_note" = function() {
      found <- NULL
      for (s in ALL_SITES) {
        u <- cascade_qc(site_annual(s), site_links_cached(s), SIGNALS, s)$sets$unusual_year
        if (is.data.frame(u) && nrow(u)) {
          n <- feed_note_of(u$site, u$index, u$year)
          if (any(nzchar(n))) { found <- list(site = s, want = n); break }
        }
      }
      if (is.null(found)) stop("no unusual-year QC row carries a feed note, so the QC export's feed_note is untested", call. = FALSE)
      session$setInputs(site = found$site); session$flushReact()
      session$setInputs(qcInspect = "unusual_year"); session$flushReact()
      r <- read_back(output[["dlQcFlag"]], sprintf("%s unusual-year QC export", found$site))
      if (!"feed_note" %in% names(r$tab) || !identical(unname(r$tab$feed_note), found$want) ||
          !any(startsWith(r$lines, "# feed_note = the note the product app wrote")))
        stop(sprintf("%s: the unusual-year QC export does not carry each row's feed note in feed_note", found$site), call. = FALSE)
      sprintf("%s %d of %d rows noted%s", found$site, sum(nzchar(found$want)), length(found$want),
              if (any(!nzchar(found$want))) ", the rest empty" else "")
    },
    "annual CSV: feed_notes" = function() {
      out <- character(); empty <- 0L
      for (s in c("JERC", "SJER", "SRER")) {
        session$setInputs(site = s); session$flushReact()
        r <- read_back(output[["dlAnnual"]], sprintf("%s annual CSV", s))
        cols <- setdiff(names(r$tab), c("year", "feed_notes"))
        if (!identical(tail(names(r$tab), 1L), "feed_notes") ||
            !identical(unname(r$tab$feed_notes), wide_want(s, as.integer(r$tab$year), cols)) ||
            !any(startsWith(r$lines, "# feed_notes = the notes the product apps wrote")))
          stop(sprintf("%s: the annual CSV does not end with feed_notes holding each year's notes as <column>: <note>", s), call. = FALSE)
        cell <- function(y) r$tab$feed_notes[r$tab$year == as.character(y)]
        if (s == "JERC") {
          jn <- feed_note_of("JERC", "veg_dbh_increment", 2016L)
          if (nchar(jn) != 148L || !paste0("veg_dbh_increment: ", jn) %in% strsplit(cell(2016), " | ", fixed = TRUE)[[1]])
            stop("JERC 2016: the tree-growth note (148 characters) does not come back whole from the annual CSV", call. = FALSE)
        }
        if (s == "SJER") {
          parts <- strsplit(cell(2023), " | ", fixed = TRUE)[[1]]
          keys <- sub(":.*$", "", parts)
          held <- ANNUAL_LONG[ANNUAL_LONG$site == "SJER" & ANNUAL_LONG$year == 2023L & !is.na(ANNUAL_LONG$note) &
                                nzchar(trimws(ANNUAL_LONG$note)), ]
          if (length(parts) != sum(held$key %in% cols) || !all(keys %in% cols))
            stop(sprintf("SJER 2023: feed_notes splits into %d notes on \" | \", against %d notes on columns of the row", length(parts),
                         sum(held$key %in% cols)), call. = FALSE)
          out <- c(out, sprintf("SJER 2023 splits into %d notes, each after a column of the row (%d notes in the feed rows, %d on series the CSV does not carry)",
                                length(parts), nrow(held), sum(!held$key %in% cols)))
        }
        empty <- empty + sum(!nzchar(r$tab$feed_notes))
      }
      if (!empty) stop("no year at JERC, SJER or SRER is without a note, so an empty feed_notes cell is untested", call. = FALSE)
      sprintf("JERC 2016 tree growth (148 characters) comes back whole; %s; %d years with no note are empty", out, empty)
    },
    "report CSV annual signals: feed_notes" = function() {
      go("SRER", "mammal_cpue")
      lines <- readLines(output[["dlReport"]], warn = FALSE, encoding = "UTF-8")
      at <- match("## Annual signals (one row per year)", lines)
      if (is.na(at)) stop("SRER: the report has no annual signals section", call. = FALSE)
      end <- at + match("", lines[(at + 1L):length(lines)])
      tab <- utils::read.csv(text = lines[(at + 1L):(end - 1L)], check.names = FALSE, stringsAsFactors = FALSE, colClasses = "character")
      if (!identical(tail(names(tab), 1L), "feed_notes") ||
          !"beetle_activity: 6 plots per site from 2023" %in% strsplit(tab$feed_notes[tab$year == "2023"], " | ", fixed = TRUE)[[1]] ||
          !any(startsWith(lines, "# feed_notes (the last column of the annual signals) = ")))
        stop("SRER: the report's annual signals do not end with feed_notes carrying ground beetles 2023's note", call. = FALSE)
      "SRER 2023 carries \"beetle_activity: 6 plots per site from 2023\""
    })
  for (nm in names(note_checks)) cat(sprintf("[PASS] %s: %s\n", nm, note_checks[[nm]]()))
  go(DEFAULT_SITE, "mammal_cpue")
  report_lines <- readLines(output[["dlReport"]], warn = FALSE, encoding = "UTF-8")
  if (!any(grepl("^# Climate setting: ", report_lines)) ||
      !any(grepl("## Stated links at this site", report_lines, fixed = TRUE)) ||
      !any(grepl("July to September rain, the year before", report_lines, fixed = TRUE)) ||
      any(causal_word(report_lines)))
    stop("the site report CSV lost its climate setting or its stated links", call. = FALSE)
  qc_report <- utils::read.csv(output[["dlQcReport"]], comment.char = "#", check.names = FALSE)
  if (!nrow(qc_report)) stop("dlQcReport wrote no rows", call. = FALSE)
  cat(sprintf("[PASS] %d CSV exports read back with the stated-link shape\n", length(exports) + 2L))

  # The downloads read the stored lines, so they keep plain spaces: no CSV holds a
  # no-break space, and the site report and its PDF still print r and p plainly.
  nbsp_bytes <- as.raw(c(0xc2, 0xa0))
  dl_ids <- c(names(expect_rows), "dlReport", "dlQcReport")
  dl_nbsp <- dl_ids[vapply(dl_ids, function(id) {
    path <- output[[id]]
    length(grepRaw(nbsp_bytes, readBin(path, "raw", file.info(path)$size), fixed = TRUE)) > 0L
  }, logical(1))]
  # Every string the PDF sets: its paragraphs and the cells of its tables.
  pdf_all <- as.character(unlist(report_pdf_blocks(DEFAULT_SITE), use.names = FALSE))
  if (length(dl_nbsp) || any(grepl("\u00a0", pdf_all, fixed = TRUE)) ||
      !any(plain_stat(report_lines)) || !any(plain_stat(pdf_all)))
    stop(sprintf("a download holds a no-break space or lost its plain statistics: %s",
                 paste(c(dl_nbsp, if (any(grepl("\u00a0", pdf_all, fixed = TRUE))) "dlReportPdf"), collapse = ", ")),
         call. = FALSE)
  cat(sprintf("[PASS] %d downloads and the %s report PDF keep plain spaces\n", length(dl_ids), DEFAULT_SITE))

  session$setInputs(site = "WOOD")
  session$flushReact()
  wood <- output[["standingStock"]]
  wood_html <- if (is.list(wood) && is.character(wood$html))
    paste(wood$html, collapse = "\n") else ""
  if (!grepl("standing-stock-unsupported", wood_html, fixed = TRUE))
    stop("WOOD standingStock did not render the unsupported state", call. = FALSE)
  wood_text <- tolower(gsub("\\s+", " ", gsub("<[^>]+>", " ", wood_html)))
  # Both source shapes disclose the same counts: the legacy text says "14 plot
  # IDs with no design-table match", the plot-event (v2) text "14 plots whose
  # surveys all lack a matching NEON sampling record".
  wood_required <- c(
    "estimate withheld",
    "452 vegetation records across 14 plot",
    "no partial subset or area imputation was used",
    "estimate and classification remain unavailable")
  wood_missing <- wood_required[!vapply(wood_required, function(text)
    grepl(text, wood_text, fixed = TRUE), logical(1))]
  if (length(wood_missing))
    stop(sprintf("WOOD standingStock omitted required disclosure(s): %s",
                 paste(wood_missing, collapse = ", ")), call. = FALSE)
})


cat(sprintf("APP BOOT SMOKE PASSED: %d annual rows, %d stated links at %d sites, %d driver-table rows.\n",
            nrow(ANNUAL), nrow(SUITE_LINKS), length(ALL_SITES), nrow(PRIORS)))
