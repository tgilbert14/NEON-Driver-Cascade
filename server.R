# ===========================================================================
# NEON Cross-Product Response Atlas, server.R
# The app reads the stated links, cards and year-pairs the build precomputed.
# It runs no test and chooses no driver.
# ===========================================================================
server <- function(input, output, session) {
  focus_after_update <- function(id = NULL, tab = NULL, delay = 160L) {
    payload <- list(delay = as.integer(delay))
    if (!is.null(id)) payload$id <- id
    if (!is.null(tab)) payload$tab <- tab
    session$sendCustomMessage("cascade-focus", payload)
  }
  export_provenance <- function() {
    sp <- CASCADE$meta$source_products
    source_short <- if (is.data.frame(sp) && nrow(sp))
      paste(sprintf("%s:%s", sp$product, substr(sp$commit, 1L, 12L)), collapse = "; ")
    else "unavailable"
    c(
      sprintf("# Snapshot cutoff: %s (%s)", CASCADE$meta$last_complete_year,
              CASCADE$meta$last_complete_year_basis),
      sprintf("# Bundle built from source state: %s; schema=%s; table of stated drivers=%s",
              CASCADE$meta$built_when, CASCADE$meta$schema_version, CASCADE$meta$priors_version),
      sprintf("# %s", PRIOR_TABLE_STATUS),
      sprintf("# %s", weather_source_sentence()),
      sprintf("# Source snapshot method: %s; source inputs=%d; build fingerprint=%s",
              CASCADE$meta$source_snapshot_method %||% "recorded commits and verified input hashes",
              if (is.data.frame(CASCADE$meta$source_inputs)) nrow(CASCADE$meta$source_inputs) else 0L,
              CASCADE$meta$build_script_md5 %||% "unavailable"),
      sprintf("# Source commits: %s", source_short))
  }
  # Every export of a correlation says what it can and cannot be compared with.
  R_NOT_COMPARABLE <- "# Every yearly number is a within-site index. r is a within-site number and is not comparable between sites."
  is_dark <- function() identical(input$colorMode, "dark")
  # export = TRUE shows the hover modebar with one PNG button named for the site.
  theme_plotly <- function(p, export = TRUE) { dark <- is_dark(); ink <- if (dark) "#e8eef2" else "#1f2a30"
    grid <- if (dark) "rgba(220,230,240,0.10)" else "rgba(31,42,48,0.08)"
    p <- p %>% plotly::layout(paper_bgcolor="rgba(0,0,0,0)", plot_bgcolor="rgba(0,0,0,0)",
      font=list(color=ink, family = APP_FONT_STACK),
      hoverlabel=list(bgcolor="rgba(11,23,51,0.96)", bordercolor="#2dd4bf", font=list(color="#eaf2ff", family = APP_FONT_STACK, size=12)))
    if (export) plotly_export_config(p, sprintf("response-atlas-%s", isolate(input$site) %||% "site"))
    else plotly::config(p, displayModeBar=FALSE, responsive=TRUE) }
  note_plot <- function(msg) plotly::plot_ly(type="scatter", mode="markers") %>%
    plotly::layout(paper_bgcolor="rgba(0,0,0,0)", plot_bgcolor="rgba(0,0,0,0)", xaxis=list(visible=FALSE), yaxis=list(visible=FALSE),
      annotations=list(list(text=msg, showarrow=FALSE,
        font=list(color=if(is_dark())"#9fb0c4" else "#53606d", family=APP_FONT_STACK, size=14)))) %>%
    theme_plotly(export = FALSE)

  ann    <- reactive({ req(input$site); site_annual(input$site) })
  links  <- reactive({ req(input$site); site_links_cached(input$site) })   # precomputed at build time
  grid   <- reactive({ req(input$site); SITE_GRID[SITE_GRID$site == input$site, , drop = FALSE] })
  cards  <- reactive({ req(input$site); CARDS[CARDS$site == input$site, , drop = FALSE] })
  setting <- reactive({ req(input$site); site_setting(input$site) })
  summary_lines <- reactive(cascade_site_summary(grid()))

  # ---- plain-word helpers shared by the tabs ----
  RESULT_TIERS <- c("supported", "suggestive", "no_clear_link", "opposite")
  tier_lab <- function(t) vapply(as.character(t), function(x)
    if (x %in% names(TIER_META)) TIER_META[[x]]$lab else x, character(1), USE.NAMES = FALSE)
  reg_row <- function(response) CASCADE_RESPONSES[CASCADE_RESPONSES$response == response, , drop = FALSE]
  # The Puerto Rico line, where the link's card carries it: the weather record
  # there does not hold Hurricane Maria, so a 2017 year-pair is kept but misses it.
  maria_note <- function(site, response) {
    cd <- CARDS[CARDS$site == site & CARDS$response == response, , drop = FALSE]
    if (nrow(cd) && grepl(CASCADE_MARIA_LINE, cd$note_line[1], fixed = TRUE)) CASCADE_MARIA_LINE else ""
  }
  # The note a product app's feed gives a year it does not mark thin, as one line
  # led by the app's suite name; NULL when there is none. Read from the feed rows
  # the bundle keeps (annual_long), so it needs no rebuild. Printed in two places:
  # the year detail on One link and the year's pin card on the timeline.
  feed_note_line <- function(site, key, year) {
    if (is.null(ANNUAL_LONG) || length(key) != 1L || is.na(key)) return(NULL)
    r <- ANNUAL_LONG[ANNUAL_LONG$site == site & ANNUAL_LONG$key == key & ANNUAL_LONG$year == year &
                       !ANNUAL_LONG$thin, , drop = FALSE]
    if (nrow(r) != 1L || !nzchar(trimws(r$note[1]))) return(NULL)
    app <- SUITE_APPS$name[SUITE_APPS$key == r$product[1]]
    sprintf("Note from the %s app: %s", if (length(app)) app[1] else "product", r$note[1])
  }
  # The note a product app wrote for one year of one series (a protocol change, why the
  # year is thin), for export rows: the feed's own words with nothing added, one cell per
  # row, "" when the app wrote none (a weather signal has no feed).
  feed_note_cells <- function(site, key, year) {
    out <- character(length(key))
    if (is.null(ANNUAL_LONG) || !length(key)) return(out)
    i <- match(paste(site, key, year, sep = "|"), paste(ANNUAL_LONG$site, ANNUAL_LONG$key, ANNUAL_LONG$year, sep = "|"))
    n <- ANNUAL_LONG$note[i]
    n[is.na(n) | !nzchar(trimws(n))] <- ""
    n
  }
  # The same notes for a wide row (one row per year): each after the column it belongs
  # to ("<column>: <note>"), in the codebook's order, joined with " | "; "" when no app
  # wrote one that year. Only columns of the row: a series the export does not carry
  # has no column for its note to refer to.
  feed_notes_wide <- function(site, years, keys) {
    vapply(years, function(y) {
      n <- feed_note_cells(site, keys, y)
      if (!any(nzchar(n))) "" else paste(sprintf("%s: %s", keys[nzchar(n)], n[nzchar(n)]), collapse = " | ")
    }, character(1), USE.NAMES = FALSE)
  }
  FEED_NOTE_LINE <- "# feed_note = the note the product app wrote for that year (such as a protocol change, or why the year is thin), in its own words; empty when it wrote none."
  FEED_NOTES_LINE <- "# feed_notes = the notes the product apps wrote for that year (such as a protocol change, or why the year is thin), each in the app's own words after the column it belongs to (<column>: <note>), joined with \" | \"; empty when no app wrote one."
  pairs_word <- function(lag, n) {
    w <- if (isTRUE(lag >= 1L)) "year-pair" else "year"
    paste0(w, if (isTRUE(n == 1L)) "" else "s")
  }
  driver_cell <- function(label, lag) sprintf("%s%s", label,
    if (isTRUE(lag == 1L)) ", the year before" else if (isTRUE(lag > 1L)) sprintf(", %d years before", lag) else "")
  plain_unit <- function(k) switch(sig_unit(k),
    "per 100 TN" = "per 100 trap-nights", "per 24 trap-hr" = "per 24 trap-hours",
    "species per m\u00b2" = "species per 1 m\u00b2 quadrat", "birds/count" = "birds per six-minute count",
    "species (rarefied)" = "species (rarefied, fixed effort per site)",
    "DOY-anchored index" = "(day-of-year index)",
    "CPUE anomaly" = "per 100 trap-nights from the site's usual for those months", sig_unit(k))
  # Short lower-case names for sentences; the tables keep the bundle's labels.
  plain_name <- function(k) switch(k,
    greenup_doy = "green-up timing", mammal_cpue = MAMMAL_UI$plain_name,
    fruiting_pct = "fruiting peak",
    tolower(sub(" \\(.*\\)$", "", sig_label(k))))
  cap_first <- function(x) paste0(toupper(substring(x, 1, 1)), substring(x, 2))
  # A driver label inside a sentence: a month keeps its capital ("July to
  # September rain"), anything else starts lower-case ("peak snow water").
  in_sentence <- function(label) if (grepl(sprintf("^(%s)\\b", paste(month.name, collapse = "|")), label)) label
    else paste0(tolower(substring(label, 1, 1)), substring(label, 2))
  # Which way a record went against the stated direction. A result that is
  # suggestive, supported or opposite already says so; "no clear link" does not.
  direction_words <- function(d) switch(as.character(d), "as stated" = "in the stated direction",
    "other way" = "in the other direction", "flat" = "flat", "")
  direction_note <- function(state, d) if (identical(as.character(state), "no_clear_link") && nzchar(d))
    sprintf(", %s", direction_words(d)) else ""
  fmt_val <- function(v, k) {
    if (length(v) == 0 || !is.finite(v)) return("no value")
    d <- if (abs(v) >= 100) 0 else 1
    u <- plain_unit(k)
    sprintf("%s%s%s", format(round(v, d), big.mark = ",", nsmall = d, trim = TRUE),
            if (identical(u, "°C")) "" else " ", u)
  }
  sig_product <- function(k) {
    if (k %in% SIGNALS$key[SIGNALS$layer == "climate"]) return("Daymet weather (modelled, 1 km)")
    if (k %in% c("greenup_doy", "fruiting_pct")) return("NEON plant phenology (DP1.10055.001)")
    if (grepl("^plant_", k)) return("NEON plant diversity (DP1.10058.001)")
    if (grepl("^mammal_", k)) return("NEON small mammals (DP1.10072.001)")
    if (grepl("^bird_", k)) return("NEON breeding birds (DP1.10003.001)")
    if (grepl("^mosq_", k)) return("NEON mosquitoes (DP1.10043.001)")
    if (grepl("^beetle_", k)) return("NEON ground beetles (DP1.10022.001)")
    if (grepl("^veg_", k)) return("NEON vegetation structure (DP1.10098.001)")
    "NEON"
  }
  # Four short lines under a chart: Shows, Example, From, Cannot.
  plain_lines <- function(shows, example, from, cannot) {
    row <- function(lab, txt) div(class = "plain-row", tags$b(class = "plain-lab", lab), span(class = "plain-txt", txt))
    div(class = "plain-lines", row("Shows", shows), row("Example", example),
        row("From", from), row("Cannot", cannot))
  }
  # The weather windows drawn for a site: the drivers stated for its setting, the
  # main driver of each measure first. A site-specific label ("February to April
  # temperature") replaces the generic one where the link carries it.
  site_weather_keys <- function(lk) {
    d <- lk[lk$role %in% c("lead", "second") & nzchar(lk$driver), , drop = FALSE]
    d <- d[order(match(d$role, c("lead", "second"))), , drop = FALSE]
    keys <- unique(d$driver)
    keys <- keys[keys %in% names(ANNUAL)]
    stats::setNames(d$label[match(keys, d$driver)], keys)
  }
  weather_label <- function(k, lk = links()) {
    w <- site_weather_keys(lk)
    if (k %in% names(w)) unname(w[[k]]) else sig_label(k)
  }

  # ---- pin cards: one site-year per card (www/cascade.js draws and anchors them) ----
  # The support behind one signal in one year: the effort or coverage field that
  # gates it, as plain text, or NULL when the bundle carries none.
  fmt_eff <- function(v) format(round(v, if (v >= 100) 0 else 1), big.mark = ",", trim = TRUE)
  support_text <- function(k, row) {
    g <- function(col) if (col %in% names(row) && nrow(row) && is.finite(row[[col]][1])) row[[col]][1] else NA_real_
    v <- NA_real_
    if (k %in% SIGNALS$key[SIGNALS$layer == "climate"]) {
      return("Daymet, every day of the window present")
    } else if (k %in% c("greenup_doy", "greenup_doy_additive")) {
      v <- g("greenup_n_individuals"); sp <- g("greenup_n_species")
      if (is.finite(v)) return(sprintf("%d plants%s", as.integer(v),
        if (is.finite(sp)) sprintf(", %d species", as.integer(sp)) else ""))
    } else if (k == "fruiting_pct") {
      v <- g("fruiting_n_eligible_months"); if (is.finite(v)) return(sprintf("%d eligible months", as.integer(v)))
    } else if (identical(sig_source(k), "feed")) {
      # the feed's own effort for the year, in the feed's own unit
      v <- g(paste0(k, "_effort")); u <- sig_effort_unit(k)
      if (is.finite(v) && nzchar(u)) return(sprintf("%s %s", fmt_eff(v), u))
    }
    NULL
  }
  pin_card_html <- function(title, rows, foot = NULL) {
    paste0("<div class='pin-title'>", htmlEscape(title), "</div><dl class='pin-dl'>",
      paste0(vapply(rows, function(r) sprintf("<dt>%s</dt><dd>%s</dd>", htmlEscape(r[1]), htmlEscape(r[2])),
                    character(1)), collapse = ""),
      "</dl>", if (!is.null(foot)) paste0("<p class='pin-foot'>", htmlEscape(foot), "</p>") else "")
  }

  # ---- clickable scatter dots: the year being inspected on One link ----
  # A new site or link clears the year before the outputs run (priority above
  # 0): the year picker and the year detail read scatterYear() beside the site
  # and the link, so cleared after them they would be invalidated again in the
  # flush they had just run in. Shiny 1.14's browser refuses a whole flush that
  # sends a value for an output in that state when the output was reported
  # hidden in the same message (Water Chemistry on a phone, 2026-12-06).
  scatterYear <- reactiveVal(NULL)
  observeEvent(input$site,     scatterYear(NULL), ignoreInit = TRUE, priority = 100)
  observeEvent(input$linkPick, scatterYear(NULL), ignoreInit = TRUE, priority = 100)
  observeEvent(input$scatterYear, {
    y <- suppressWarnings(as.integer(round(as.numeric(input$scatterYear$year))))
    if (is.finite(y)) {
      scatterYear(y)
      focus_after_update(id = "scatterDetailPanel", delay = 220L)
    }
  })
  # The picker keeps focus when its value changes (an arrow key on a closed select
  # changes it on some systems); the detail is announced from its output, which
  # Shiny makes a polite live region.
  observeEvent(input$scatterYearPick, {
    y <- suppressWarnings(as.integer(input$scatterYearPick))
    scatterYear(if (is.finite(y)) y else NULL)
  })
  observeEvent(input$clearScatter, {
    scatterYear(NULL)
    focus_after_update(id = "scatterYearPick")
  })

  output$siteBio <- renderUI({ b <- site_bio(input$site); if (is.null(b)) return(NULL)
    div(class="site-bio", bs_icon("info-circle-fill"), span(b)) })

  # ---- hero: one counts-first line, then what the stated drivers show ----
  site_facts <- reactive({
    a <- ann(); req(nrow(a)); lp <- layers_present(a, SIGNALS); g <- grid()
    living <- intersect(SIGNALS$key[SIGNALS$layer != "climate"], names(a))
    has_any <- rowSums(!is.na(a[, living, drop = FALSE])) > 0
    yrs <- if (any(has_any)) range(a$year[has_any], na.rm = TRUE) else range(a$year)
    row <- neon_sites[neon_sites$site == input$site, ]
    # A year counts as on record when at least one plant or animal signal has a value.
    list(name = if (nrow(row)) row$name[1] else input$site, years = sum(has_any), yrs = yrs,
         layers = sum(lp), n_layers = length(lp),
         stated = sum(g$state != "none"), measures = nrow(g))
  })
  counts_line <- function(f, site) {
    sprintf("%s, %s: %d years with a plant or animal record (%s to %s), %d of %d measurement layers.",
            site, f$name, f$years, f$yrs[1], f$yrs[2], f$layers, f$n_layers)
  }
  output$heroStats <- renderUI({
    f <- site_facts(); st <- setting()
    compact <- !is.null(input$tabs) && !identical(input$tabs, "site")
    hero <- function(v,l,icon,tone) div(class=paste0("hero-stat hero-",tone),
      div(class="hs-icon", bs_icon(icon)), div(div(class="hs-v", v), div(class="hs-l", l)))
    div(class=paste("hero-band", if (compact) "hero-band-compact" else ""),
      div(class="hero-title", bs_icon("diagram-3-fill"), tags$b(sprintf("%s · %s", input$site, f$name)),
        tags$span(class="hero-sub", sprintf("%s to %s", f$yrs[1], f$yrs[2])),
        # The site picker sits at the top of This site; the link opens that tab and
        # scrolls the picker into view.
        tags$a(class="hero-change", href="#sitePanel", `data-cascade-action`="change-site",
          bs_icon("pin-map"), " change site")),
      # On phones the sentence is clamped to four lines; the toggle shows the rest.
      div(class="hero-verdict hero-line",
        tags$span(class="hv-text", id="heroVerdictText", tags$b(climate_nbsp(st$fact)), " ", counts_line(f, input$site)),
        if (!compact) tags$button(type="button", class="hero-more", `aria-expanded`="false",
          `aria-controls`="heroVerdictText", "more")),
      p(class="prereg-caveat hero-prereg", "Not a fresh test: the expected drivers were written by people who had already seen earlier results from these sites."),
      div(class="hero-grid hero-grid-3",
        hero(f$years, "years with a plant or animal record", icon="calendar3", tone="terra"),
        hero(sprintf("%d of %d", f$layers, f$n_layers), "measurement layers", icon="layers", tone="navy"),
        hero(sprintf("%d of %d", f$stated, f$measures), "measures with a weather driver stated in advance", icon="cloud-sun", tone="gold")))
  })

  # Scope chips: every site-scoped tab head names the site it is showing.
  scope_text <- reactive({ req(input$site); f <- site_facts(); sprintf("%s · %s", input$site, f$name) })
  output$scopeSite <- renderText(scope_text())
  output$scopeLink <- renderText(scope_text())
  output$scopeQc <- renderText(scope_text())

  # URL state: ?site= is read once on load; later site changes replace the query
  # string (no new history entry), so a reload or a shared link keeps the site.
  observeEvent(session$clientData$url_search, {
    q <- shiny::parseQueryString(session$clientData$url_search %||% "")
    want <- toupper(trimws(q$site %||% ""))
    if (nzchar(want) && want %in% ALL_SITES && !identical(want, input$site))
      updateSelectInput(session, "site", selected = want)
  }, once = TRUE)
  observeEvent(input$site, {
    req(input$site %in% ALL_SITES)
    updateQueryString(paste0("?site=", input$site), mode = "replace")
  }, ignoreInit = TRUE)
  # "Data through" line for This site: one line, shown only when the bundle
  # carries per-product release columns. A land site's line covers the products
  # measured at land sites; water chemistry and aquatic invertebrates have their
  # own line on the aquatic card.
  output$dataThrough <- renderUI({
    ri <- source_release_info(); if (is.null(ri)) return(NULL)
    txt <- data_through_sentence(ri[ri$product %in% LAND_PRODUCTS, , drop = FALSE])
    if (is.null(txt)) return(NULL)
    p(class = "data-through", bs_icon("calendar-check"), paste0(" ", txt))
  })
  output$siteStatus <- renderText({
    f <- site_facts()
    sprintf("%s loaded. %s %s", input$site, setting()$fact, paste(summary_lines(), collapse = " "))
  })

  # Conditional woody-structure context. A legacy source lacks visit effort needed
  # to distinguish sampled-zero from unsampled plots; the plot-event source records
  # absences, but the Atlas keeps the same conditional estimand. Either way this
  # is not a site-wide stock.
  output$standingStock <- renderUI({
    sm <- SITE_META[SITE_META$site == input$site, , drop = FALSE]
    events <- veg_rows_event_contract(sm)
    pop <- cpop(if (events) "standing_events" else "standing")
    status <- if (nrow(sm) && "veg_design_status" %in% names(sm))
      as.character(sm$veg_design_status[1]) else NA_character_
    if (identical(status, "unsupported-unmatched-plots")) {
      unmatched <- if ("veg_unmatched_record_plots" %in% names(sm))
        sm$veg_unmatched_record_plots[1] else NA_integer_
      records <- if ("veg_unmatched_record_rows" %in% names(sm))
        sm$veg_unmatched_record_rows[1] else NA_integer_
      audit <- if (all(is.finite(c(unmatched, records)))) {
        if (events)
          sprintf("The reviewed source has %d vegetation records across %d plots whose surveys all lack a matching NEON sampling record.",
                  records, unmatched)
        else
          sprintf("The reviewed source has %d vegetation records across %d plot IDs with no design-table match.",
                  records, unmatched)
      } else "The reviewed vegetation records have no matching plot-design support."
      return(div(class = "standing-stock standing-stock-unsupported",
        bs_icon("exclamation-triangle-fill"),
        HTML(" Conditional woody structure: <b>estimate withheld</b>"),
        pop,
        tags$span(class = "ss-note", paste(
          audit,
          "No partial subset or area imputation was used; the estimate and classification remain unavailable."))))
    }
    ba <- site_ba(input$site); if (!is.finite(ba)) return(NULL)
    se <- site_ba_se(input$site)
    used <- if (nrow(sm) && "veg_n_plots" %in% names(sm)) sm$veg_n_plots[1] else NA_integer_
    eligible <- if (nrow(sm) && "veg_area_eligible_plots" %in% names(sm)) sm$veg_area_eligible_plots[1] else NA_integer_
    recorded <- if (nrow(sm) && "veg_record_plots" %in% names(sm)) sm$veg_record_plots[1] else NA_integer_
    if (events) {
      year_min <- if ("veg_event_year_min" %in% names(sm)) sm$veg_event_year_min[1] else NA_real_
      year_max <- if ("veg_event_year_max" %in% names(sm)) sm$veg_event_year_max[1] else NA_real_
      surveys <- if (all(is.finite(c(year_min, year_max)))) {
        if (year_min == year_max) sprintf(", surveys %d", as.integer(year_min))
        else sprintf(", surveys %d to %d", as.integer(year_min), as.integer(year_max))
      } else ""
      se_text <- if (is.finite(se)) sprintf(", &plusmn;%s plot-to-plot SE (%s plots%s)",
        format(round(se, 1), nsmall = 1),
        if (is.finite(used)) as.character(used) else "?", surveys) else ""
      coverage <- if (all(is.finite(c(used, eligible, recorded))))
        sprintf("%d plots with a qualifying live stem used; %d plots with a usable survey among %d plots with vegetation records.",
                used, eligible, recorded) else "Plot-support counts are unavailable."
      return(div(class="standing-stock", bs_icon("tree-fill"),
        HTML(sprintf(" Conditional woody structure: <b>%s m&sup2;/ha</b> mean live basal area%s",
          format(round(ba, 1), nsmall = 1), se_text)),
        pop,
        tags$span(class = "ss-note", paste0(coverage,
          " Plots whose selected survey has no qualifying live stem, including NEON-recorded absences, are left out rather than counted as zero; this is structural context, not productivity."))))
    }
    coverage <- if (all(is.finite(c(used, eligible, recorded))))
      sprintf("%d qualifying-stem plots used; %d area-eligible plots among %d plots with vegetation records.",
              used, eligible, recorded) else "Plot-support denominators are unavailable."
    div(class="standing-stock", bs_icon("tree-fill"),
      HTML(sprintf(" Conditional woody structure: <b>%s m&sup2;/ha</b>%s mean live basal area",
        format(round(ba, 1), nsmall = 1),
        if (is.finite(se)) sprintf(" &plusmn;%s", format(round(se, 1), nsmall = 1)) else "")),
      pop,
      tags$span(class = "ss-note", paste0(coverage,
        " Zero-stem and unobserved plots were not imputed; this is structural context, not productivity.")))
  })
  # Where a yearly number comes from, and how many of this site's years the product app marks thin.
  sig_source_text <- function(k) switch(sig_source(k), feed = "the app's own feed", Daymet = "Daymet", "computed in the Atlas")
  thin_note <- function(k) {
    n <- if (is.null(ANNUAL_LONG)) 0L else sum(ANNUAL_LONG$site == input$site & ANNUAL_LONG$key == k & ANNUAL_LONG$thin)
    if (n > 0L) sprintf(" + %d thin", n) else ""
  }
  output$signalTable <- renderUI({
    a <- ann(); req(nrow(a)); wk <- site_weather_keys(links()); st <- setting()
    rows <- lapply(c("climate","phenology","producer","consumer"), function(L){
      ks <- if (L == "climate") names(wk) else SIGNALS$key[SIGNALS$layer==L & SIGNALS$key %in% LADDER_KEYS]
      lm <- LAYER_META[[L]]
      lapply(ks, function(k){ v <- a[[k]]; nf <- sum(is.finite(v)); if (nf < 1) return(NULL)
        yrs <- range(a$year[is.finite(v)])
        tags$tr(tags$td(`data-label`="Layer",
            span(class=paste0("sig-dot sig-", L), `aria-hidden`="true"),
            span(class="sig-layer-name", lm$title)),
          tags$td(`data-label`="Signal", if (L == "climate") unname(wk[[k]]) else sig_label(k)),
          tags$td(class="st-unit", `data-label`="Unit", sig_unit(k)),
          tags$td(class="st-src", `data-label`="Number from", sig_source_text(k)),
          tags$td(`data-label`="Years", sprintf("%d yr%s", nf, thin_note(k))),
          tags$td(class="st-yr", `data-label`="Span", sprintf("%s to %s", yrs[1], yrs[2]))) }) })
    rows <- Filter(Negate(is.null), unlist(rows, recursive=FALSE))
    tagList(
      tags$table(class="inspect-tbl sig-tbl stack-tbl",
        tags$caption(class="visually-hidden", "Signals measured at the selected NEON site"),
        tags$thead(tags$tr(tags$th(scope="col", "Layer"), tags$th(scope="col", "Signal"),
          tags$th(scope="col", "Unit"), tags$th(scope="col", "Number from"), tags$th(scope="col", "Years"), tags$th(scope="col", "Span"))),
        tags$tbody(rows)),
      p(class = "pt-note", "The weather rows are the windows stated for this site's climate setting. ", weather_source_sentence()),
      p(class = "pt-note", tags$b("Climate setting: "), sprintf("%s, set by rule from the 1991 to 2020 normals (%s). Aridity is a year's precipitation divided by evaporative demand.",
                                                                 st$label, st$rule)))
  })

  # ---- the site's first screen: its climate setting, then one row per measure ----
  output$siteSummary <- renderUI({
    st <- setting(); lines <- summary_lines()
    div(class = "site-summary",
      p(class = "ss-setting", climate_nbsp(st$fact), cpop("setting")),
      p(class = "ss-lines", paste(lines, collapse = " ")))
  })
  output$measuresTable <- renderUI({
    g <- grid(); req(nrow(g)); lk <- links(); cd <- cards()
    row_ui <- function(i) {
      r <- g[i, ]; R <- reg_row(r$response)
      none <- lk[lk$response == r$response & lk$role == "none", , drop = FALSE]
      card <- cd[cd$response == r$response, , drop = FALSE]
      driver <- if (r$state == "none") "none stated" else driver_cell(r$label, r$lag)
      record <- if (r$state == "none") "" else if (r$state == "not_measured") "no yearly value"
        else if (r$state == "too_few") sprintf("%d %s so far", r$n, pairs_word(r$lag, r$n))
        else if (r$state == "not_tested") sprintf("%d %s on file", r$n, pairs_word(r$lag, r$n))
        else sprintf("%d %s", r$n, pairs_word(r$lag, r$n))
      result <- switch(r$state,
        none = if (nrow(none)) sprintf("%s.", sub("\\.$", "", none$reason[1])) else "No weather driver is stated.",
        too_few = "Six are needed before a direction is stated.",
        not_measured = sprintf("The Atlas holds no yearly value for %s at this site.", R$plural),
        not_ready = cascade_cap(sub("^Not ready:? ?(here: )?", "", if (nrow(card)) card$caveat_line[1] else R$ready_reason)),
        not_tested = "Shown as context: the suite table marks this measure not testable in this release, so no r is read.",
        sprintf("%s, %s%s.", cascade_fmt_r(r$r), cascade_fmt_p(r$p), direction_note(r$state, r$direction)))
      low <- nrow(card) && nzchar(card$confidence_line[1])
      tags$tr(class = "pt-row", role = "button", tabindex = "0",
        `data-shiny-input` = "openLink", `data-shiny-value` = r$response,
        `aria-label` = sprintf("Open %s: %s", R$measure, tier_lab(r$state)),
        tags$td(class = "mt-measure", `data-label` = "Measure", R$measure),
        tags$td(class = "mt-driver", `data-label` = "Expected main driver", driver,
          if (low) tags$span(class = "mt-low", " (low confidence)")),
        tags$td(class = "mt-record", `data-label` = "Record", record),
        tags$td(class = "mt-result", `data-label` = "Result",
          tags$span(class = paste0("st-chip st-", r$state), tier_lab(r$state)),
          tags$span(class = "mt-result-text", " ", climate_nbsp(result))))
    }
    tagList(
      tags$table(class = "inspect-tbl measures-tbl",
        tags$caption(class = "visually-hidden", "Yearly measures at this site and the weather driver stated for each"),
        tags$thead(tags$tr(tags$th(scope = "col", "Measure"), tags$th(scope = "col", "Expected main driver"),
          tags$th(scope = "col", "Record"), tags$th(scope = "col", "Result"))),
        tags$tbody(lapply(seq_len(nrow(g)), row_ui))),
      if (any(grepl(CASCADE_MARIA_LINE, cd$note_line, fixed = TRUE)))
        p(class = "pt-note mt-maria", CASCADE_MARIA_LINE),
      p(class = "pt-note", "Select a row for the years behind it. A driver is expected, not shown to act: under six year-pairs no direction is read, and r is a within-site number."))
  })
  observeEvent(input$openLink, {
    v <- input$openLink
    if (!v %in% CASCADE_RESPONSES$response) return()
    updateTabsetPanel(session, "tabs", selected = "link")
    updateSelectInput(session, "linkPick", selected = v)
    focus_after_update(id = "linkPick", delay = 220L)
  })

  # ---- the year-by-year chart ----
  # The timeline's series and its pin cards, built once for the chart and for its
  # keyboard picker (output$ladderPicker), so a card opened either way is the same card.
  ladder_model <- reactive({
    a <- ann(); req(nrow(a)); lk <- links(); wk <- site_weather_keys(lk)
    layers <- c("climate","phenology","producer","consumer")
    dl <- lapply(layers, function(L) ladder_layer(a, SIGNALS, L, keys = if (L == "climate") names(wk) else NULL))
    names(dl) <- layers
    if (!is.null(dl$climate) && nrow(dl$climate)) dl$climate$label <- unname(wk[dl$climate$key])
    # thin years the product app marks too thinly sampled: drawn hollow, never tested
    thin_dl <- lapply(layers, function(L) ladder_thin(ANNUAL_LONG, input$site, dl[[L]]))
    names(thin_dl) <- layers
    present <- layers[vapply(dl, function(x) !is.null(x) && nrow(x)>0, logical(1))]
    if (!length(present)) return(list(dl = dl, thin_dl = thin_dl, present = present, cards = list(), thin_keys = character()))
    # One pin card per plotted point: the year, the value and its support, how
    # many of this site's stated links use that year of the signal, and the note
    # the product app gives that year (the same line as the year detail). Only
    # years with a value: a thin year is blank here and gets its own card below,
    # which must be the only card under its key, since the widget's JSON renames
    # a second card under one key ("<key>.1") and the page never shows it.
    zs <- do.call(rbind, dl[present])
    zs <- zs[is.finite(zs$raw), , drop = FALSE]
    lp <- LINK_PAIRS[LINK_PAIRS$site == input$site, , drop = FALSE]
    lp$signal <- CASCADE_RESPONSES$signal[match(lp$response, CASCADE_RESPONSES$response)]
    cards <- stats::setNames(lapply(seq_len(nrow(zs)), function(i) {
      k <- zs$key[i]; yr <- zs$year[i]; row <- a[a$year == yr, , drop = FALSE]
      used <- sum((lp$driver == k & lp$year == yr) | (lp$signal == k & lp$response_year == yr))
      in_links <- if (!used) "No stated link uses this year"
        else sprintf("%d stated link%s at this site", used, if (used == 1L) "" else "s")
      list(x = yr, y = zs$z[i], html = pin_card_html(sprintf("%d · %s", yr, input$site), list(
        c("Signal", zs$label[i]),
        c("Value", fmt_val(zs$raw[i], k)),
        c("Against its average year", if (is.finite(zs$z[i])) sprintf("%+.2f standard deviations", zs$z[i]) else "no value"),
        c("Effort", support_text(k, row) %||% "not recorded"),
        c("Year enters", in_links)),
        foot = climate_nbsp(feed_note_line(input$site, k, yr))))
    }), paste(zs$key, zs$year, sep = "|"))
    # one card per thin point too: the value the app computed, the effort behind it and why
    # the app marks it thin; a thin year is never part of a stated link
    thin_keys <- character()
    ths <- do.call(rbind, thin_dl[present])
    if (!is.null(ths) && nrow(ths)) {
      tc <- stats::setNames(lapply(seq_len(nrow(ths)), function(i) {
        k <- ths$key[i]
        list(x = ths$year[i], y = ths$z[i], html = pin_card_html(sprintf("%d · %s", ths$year[i], input$site), list(
          c("Signal", ths$label[i]),
          c("Value", fmt_val(ths$raw[i], k)),
          c("Against its average year", sprintf("%+.2f standard deviations, from the years that enter the tests", ths$z[i])),
          c("Effort", if (nzchar(ths$effort_unit[i])) sprintf("%s %s", fmt_eff(ths$effort[i]), ths$effort_unit[i]) else "not recorded"),
          c("Year enters", "No stated link: the product app marks this year too thinly sampled"),
          c("Why thin", if (nzchar(ths$note[i])) ths$note[i] else "not given"))))
      }), paste(ths$key, ths$year, sep = "|"))
      cards <- c(cards, tc)
      thin_keys <- names(tc)
    }
    list(dl = dl, thin_dl = thin_dl, present = present, cards = cards, thin_keys = thin_keys)
  })

  output$ladderPlot <- renderPlotly({
    m <- ladder_model(); dl <- m$dl; thin_dl <- m$thin_dl; present <- m$present; cards <- m$cards
    if (!length(present)) return(note_plot("No multi-year signals to align at this site"))
    # Per-LAYER hue ramp (one encoding): every line in a strip shares its layer's
    # colour family (climate=blue, green-up=lime, producers=forest, consumers=cardinal),
    # the SHADE distinguishes signals within the strip. Index resets per strip, so no
    # global counter ever bleeds one layer's hue into another or wraps into a clash.
    LADDER_PAL <- if (is_dark()) list(
      climate   = c("#43b8e8","#2a8fc4","#7fd0f0","#5eb5dc"),
      phenology = c("#9bd24a","#7fb533","#b8e06f","#86bd45"),
      producer  = c("#5fb56a","#86c98e","#4ea85f","#75bd7e"),
      consumer  = c("#fb8a7e","#e86a5e","#ffb0a6","#df7065"))
    else list( # darker light-theme strokes clear the 3:1 graphical-object threshold
      climate   = c("#176b98","#255d86","#0f718d","#355b78"),
      phenology = c("#527d17","#456b13","#5d761c","#386419"),
      producer  = c("#287a3b","#356f3e","#176d35","#486b38"),
      consumer  = c("#b74338","#a64237","#9e4c42","#8f3e36"))
    dark_hex <- function(hex) if (!is_dark()) hex else {     # col2rgb is 0-255; rgb2hsv's default
      hsv <- grDevices::rgb2hsv(grDevices::col2rgb(hex))      # maxColorValue is 255, do NOT pre-divide
      grDevices::hsv(hsv[1], max(0, hsv[2]*0.82), min(1, hsv[3]*1.1)) }   # ease saturation, gentle lift for dark bg
    plist <- lapply(present, function(L){ dd <- dl[[L]]; lm <- LAYER_META[[L]]
      ramp <- LADDER_PAL[[L]] %||% c("#2f7fb5","#16386e","#6db3e0"); j <- 0L
      p <- plotly::plot_ly()
      for (k in unique(dd$key)) { sub <- dd[dd$key==k,]; sub <- sub[order(sub$year),]; j <- j + 1L
        col <- dark_hex(ramp[(j-1) %% length(ramp) + 1])
        nfin <- sum(is.finite(sub$raw))   # surface coverage: a 3-yr line must not look as solid as a 12-yr one
        sub$pin <- paste(k, sub$year, sep = "|")
        th <- thin_dl[[L]]; th <- if (is.null(th)) th else th[th$key == k, , drop = FALSE]
        nthin <- if (is.null(th)) 0L else nrow(th)
        p <- p %>% plotly::add_trace(data=sub, x=~year, y=~z, customdata=~pin, type="scatter", mode="lines+markers",
          name=sprintf("%s (n=%d%s)", sub$label[1], nfin, if (nthin) sprintf(", %d thin", nthin) else ""),
          legendgroup=L, line=list(width=2.6, color=col),
          marker=list(size=6, color=col),
          hovertemplate=paste0("<b>",sub$label[1],"</b> (n=",nfin,")<br>%{x}: %{y:.2f}, where 0 is its average year (",lm$title,")<extra></extra>"))
        if (nthin) {
          th$pin <- paste(k, th$year, sep = "|")
          p <- p %>% plotly::add_trace(data=th, x=~year, y=~z, customdata=~pin, type="scatter", mode="markers",
            name=paste0(sub$label[1], ", thin years"), legendgroup=L, showlegend=FALSE,
            marker=list(symbol="circle-open", size=9, color=col, line=list(width=2, color=col)),
            hovertemplate=paste0("<b>",sub$label[1],"</b>, thin year<br>%{x}: left out of every test<extra></extra>"))
        } }
      p %>% plotly::layout(yaxis=list(title=list(text=""),
        zeroline=TRUE, zerolinecolor=if(is_dark())"rgba(220,230,240,0.25)" else "rgba(31,42,48,0.18)",
        gridcolor=if(is_dark())"rgba(220,230,240,0.07)" else "rgba(31,42,48,0.06)", tickfont=list(size=9)))
    })
    narrow <- isTRUE((input$vw %||% 1200) < 760)
    # Layer names sit horizontally above each strip: rotated y-titles were taller
    # than a strip and overlapped their neighbours.
    strip_notes <- lapply(seq_along(present), function(i) {
      L <- present[i]
      col <- if (is_dark()) LAYER_META[[L]]$col else
        switch(L, climate="#176b98", phenology="#4b7314", producer="#287a3b", consumer="#b74338", "#53606d")
      list(text = paste0("<b>", toupper(LAYER_META[[L]]$title), "</b>"), font = list(size = 10.5, color = col),
           xref = "paper", x = 0, xanchor = "left",
           yref = paste0(if (i == 1) "y" else paste0("y", i), " domain"), y = 1, yanchor = "bottom",
           showarrow = FALSE)
    })
    lpz <- plotly::subplot(plist, nrows=length(present), shareX=TRUE, titleY=FALSE, margin=c(0, 0, 0.055, 0.02)) %>%
      theme_plotly() %>%
      plotly::layout(showlegend = TRUE, legend=list(orientation="h", y=if (narrow) -0.14 else -0.1, yanchor="top", font=list(size=if (narrow) 9 else 10)),
        xaxis=list(title="", dtick=1, gridcolor=if(is_dark())"rgba(220,230,240,0.07)" else "rgba(31,42,48,0.06)"),
        annotations = strip_notes,
        margin = list(l = 44, r = 20, t = 30, b = if (narrow) 190 else 80))
    htmlwidgets::onRender(lpz, "function(el, x, data){ if (window.cascadePinBind) window.cascadePinBind(el, data, 'ladder'); }",
      data = list(cards = cards, sig = paste(input$site, paste(present, collapse = ","), sep = "|")))
  })

  # The keyboard path into the timeline: one option per card the chart holds, grouped
  # by series in the chart's order, thin years named as the chart names them.
  # www/cascade.js opens the chosen card from the chart's own cards, the card a tap opens.
  output$ladderPicker <- renderUI({
    m <- ladder_model(); req(length(m$cards))
    keys <- names(m$cards)
    key_of <- sub("\\|[0-9]{4}$", "", keys); yr <- as.integer(sub("^.*\\|", "", keys))
    groups <- list(); labels <- character()
    for (L in m$present) {
      d <- m$dl[[L]]
      for (k in unique(d$key)) {
        on <- which(key_of == k); if (!length(on)) next
        on <- on[order(yr[on])]
        shown <- ifelse(keys[on] %in% m$thin_keys, paste0(yr[on], ", thin year"), as.character(yr[on]))
        groups[[length(groups) + 1L]] <- as.list(stats::setNames(keys[on], shown))
        labels <- c(labels, d$label[match(k, d$key)])
      }
    }
    names(groups) <- labels
    div(class = "ladder-pick-control",
      selectInput("ladderPick", "Keyboard alternative: open the card for a series and year",
        choices = c(list("Choose a series and year…" = ""), groups),
        selected = "", selectize = FALSE, width = "100%"))
  })

  # ---- the four plain lines under the timeline ----
  output$ladderLines <- renderUI({
    a <- ann(); req(nrow(a)); f <- site_facts(); wk <- site_weather_keys(links())
    clim <- names(wk)
    cons <- intersect(SIGNALS$key[SIGNALS$layer == "consumer" & SIGNALS$key %in% LADDER_KEYS], names(a))
    ex <- NULL
    for (i in order(a$year, decreasing = TRUE)) {
      ck <- clim[vapply(clim, function(k) is.finite(a[[k]][i]), logical(1))]
      rk <- cons[vapply(cons, function(k) is.finite(a[[k]][i]), logical(1))]
      if (length(ck) && length(rk)) { ex <- list(year = a$year[i], ck = ck[1], rk = rk[1], i = i); break }
    }
    example <- if (is.null(ex))
        sprintf("%s has no year with both a stated weather window and an animal count.", input$site)
      else sprintf("In %d at %s, %s was %s and %s was %s.", ex$year, input$site,
                   in_sentence(unname(wk[[ex$ck]])), fmt_val(a[[ex$ck]][ex$i], ex$ck),
                   plain_name(ex$rk), fmt_val(a[[ex$rk]][ex$i], ex$rk))
    keys <- c(clim, setdiff(LADDER_KEYS, SIGNALS$key[SIGNALS$layer == "climate"]))
    keys <- keys[vapply(keys, function(k) k %in% names(a) && sum(is.finite(a[[k]])) >= 2, logical(1))]
    prods <- unique(vapply(keys, sig_product, character(1)))
    # a hollow point is a year a product app marks too thinly sampled (drawn, never tested)
    n_thin <- if (is.null(ANNUAL_LONG)) 0L else
      sum(ANNUAL_LONG$site == input$site & ANNUAL_LONG$thin & is.finite(ANNUAL_LONG$value) & ANNUAL_LONG$key %in% keys)
    thin_sentence <- if (n_thin > 0L) " A hollow point is a year the product app marks too thinly sampled: it is drawn, and left out of every test." else ""
    plain_lines(
      shows = paste0("Each line is one measurement, scaled to its own average year at this site: 0 is that signal's average. The weather strip holds the windows stated for this site's climate setting. Compare when lines rise and fall, not how high they sit.", thin_sentence),
      example = example,
      from = sprintf("%s, %s to %s.", paste(prods, collapse = "; "), f$yrs[1], f$yrs[2]),
      cannot = "Show that one line moves another. Heights are not comparable across lines.")
  })

  # ---- One link: one measure at this site, its stated driver and the years behind it ----
  default_measure <- function(g) {
    hit <- which(g$state %in% RESULT_TIERS)
    if (!length(hit)) hit <- which(g$state != "none")
    if (!length(hit)) hit <- 1L
    g$response[hit[1]]
  }
  # The measure follows the site (the first one with a result there) until the
  # reader picks one. After that the choice is kept when the site changes, so the
  # same measure can be read at one site after another.
  link_user_set <- reactiveVal(FALSE)
  auto_pick <- reactiveVal(NULL)
  observeEvent(input$site, {
    if (isTRUE(link_user_set())) return()
    d <- default_measure(grid())
    auto_pick(d)
    updateSelectInput(session, "linkPick", selected = d)
  })
  observeEvent(input$linkPick, {
    if (!identical(input$linkPick, auto_pick())) link_user_set(TRUE)
  }, ignoreInit = TRUE)
  sel_response <- reactive({
    v <- input$linkPick %||% ""
    if (!v %in% CASCADE_RESPONSES$response) v <- default_measure(grid())
    v
  })
  sel_rows <- reactive({ lk <- links(); lk[lk$response == sel_response(), , drop = FALSE] })
  sel_lead <- reactive({
    d <- sel_rows(); d <- d[d$role == "lead", , drop = FALSE]
    if (nrow(d)) d[1, , drop = FALSE] else NULL
  })
  pairs_for <- function(L) {
    m <- LINK_PAIRS[LINK_PAIRS$site == L$site & LINK_PAIRS$response == L$response & LINK_PAIRS$role == L$role &
                      LINK_PAIRS$driver == L$driver & LINK_PAIRS$lag == L$lag, , drop = FALSE]
    m[order(m$response_year), , drop = FALSE]
  }
  sel_pairs <- reactive({
    L <- sel_lead(); if (is.null(L)) return(NULL)
    m <- pairs_for(L)
    if (nrow(m)) m else NULL
  })
  # Years the product app marks thin: drawn hollow on the scatter, never tested.
  sel_thin <- reactive({
    L <- sel_lead(); if (is.null(L) || is.null(LINK_THIN_PAIRS) || !nrow(LINK_THIN_PAIRS)) return(NULL)
    m <- LINK_THIN_PAIRS[LINK_THIN_PAIRS$site == L$site & LINK_THIN_PAIRS$response == L$response &
                           LINK_THIN_PAIRS$role == L$role & LINK_THIN_PAIRS$driver == L$driver &
                           LINK_THIN_PAIRS$lag == L$lag, , drop = FALSE]
    if (nrow(m)) m[order(m$response_year), , drop = FALSE] else NULL
  })
  # The chart card and the table of other stated drivers are shown only when
  # there is something to draw or list.
  output$linkHasPairs <- reactive(!is.null(sel_pairs()))
  outputOptions(output, "linkHasPairs", suspendWhenHidden = FALSE)
  output$linkHasSecond <- reactive(any(sel_rows()$role == "second"))
  outputOptions(output, "linkHasSecond", suspendWhenHidden = FALSE)
  readable <- function(L) !is.null(L) && L$tier %in% RESULT_TIERS && isTRUE(L$n >= 6L)
  axis_unit <- function(k) switch(sig_unit(k),
    "per 100 TN" = "per 100 trap-nights", "per 24 trap-hr" = "per 24 trap-hours",
    "species per m\u00b2" = "species per 1 m\u00b2 quadrat", "birds/count" = "birds per six-minute count",
    "DOY-anchored index" = "day-of-year index", sig_unit(k))
  pair_words <- function(row, driver) if (nzchar(row$words)) row$words else fmt_val(row$x, driver)

  # The card: the suite's three lines (climate_card_lines(), stored at build
  # time), the same block whether the table states a driver or states none.
  output$linkCard <- renderUI({
    resp <- sel_response(); R <- reg_row(resp)
    cd <- cards(); cd <- cd[cd$response == resp, , drop = FALSE]; req(nrow(cd) == 1L)
    state <- as.character(cd$tier)
    d <- sel_rows(); main <- d[d$role %in% c("lead", "none"), , drop = FALSE][1, , drop = FALSE]
    src <- if (nzchar(main$source_label)) tagList(" ",
      tags$b(if (identical(main$basis, "published study")) "Source: " else "Related: "),
      if (nzchar(main$source_url))
        tagList(tags$a(href = main$source_url, target = "_blank", rel = "noopener", .noWS = "after", main$source_label), ".")
      else paste0(main$source_label, "."))
    why <- if (identical(main$role, "none"))
        p(class = "ec-why", tags$b("Basis: "), sprintf("%s.", main$basis), src)
      else p(class = "ec-why", tags$b("Why this driver. "), sprintf("%s. ", sub("\\.$", "", main$reason)),
             tags$b("Basis: "), sprintf("%s.", main$basis), src)
    div(class = paste0("ec ec-climate st-rail-", state), role = "group",
        `aria-label` = sprintf("%s at %s: %s", R$measure, input$site, tier_lab(state)),
      div(class = "ec-eyebrow", tags$span(class = "ec-measure", R$measure),
          tags$span(class = paste0("st-chip st-", state), tier_lab(state))),
      p(class = "ec-clim-setting", climate_nbsp(cd$setting_line), cpop("setting")),
      p(class = "ec-clim-line", climate_nbsp(cd$driver_line)),
      if (nzchar(cd$caveat_line)) p(class = "ec-clim-caveat", climate_nbsp(cd$caveat_line),
                                    if (state %in% RESULT_TIERS) cpop("tier")),
      if (nzchar(cd$confidence_line)) p(class = "ec-clim-conf", cd$confidence_line),
      # The layer's note (the survey month a card was read at) and, at the Puerto
      # Rico sites, the line on what the weather record misses in 2017.
      if (nzchar(cd$note_line %||% "")) p(class = "ec-clim-note", cd$note_line),
      why)
  })

  output$linkScatterHeader <- renderUI({
    L <- sel_lead(); if (is.null(L)) return(NULL)
    R <- reg_row(L$response)
    p(class = "scatter-head", tags$b(driver_cell(L$label, L$lag)), " across, ",
      tags$b(tolower(R$noun)), " up. Each label is the year the ", tolower(R$noun), " was measured.",
      if (isTRUE(L$lag >= 1L)) cpop("lag"))
  })
  output$linkScatter <- renderPlotly({
    L <- sel_lead(); m <- sel_pairs(); req(!is.null(L), !is.null(m))
    R <- reg_row(L$response)
    narrow <- isTRUE((input$vw %||% 1200) < 760)
    ok <- readable(L)
    th <- sel_thin()
    # close points put their years on different sides, thin years included
    pos <- label_positions(c(m$x, if (!is.null(th)) th$x), c(m$y, if (!is.null(th)) th$y))
    m$pos <- pos[seq_len(nrow(m))]
    if (!is.null(th)) th$pos <- pos[nrow(m) + seq_len(nrow(th))]
    point_col <- if (is_dark()) "#43b8e8" else "#126c91"
    point_outline <- if (is_dark()) "#07131f" else "#ffffff"
    fit_col <- if (is_dark()) "#9aa6b2" else "#596777"
    lab_col <- if (is_dark()) "#c5d2e0" else "#3b4652"
    x_unit <- sig_unit(L$driver); y_unit <- axis_unit(R$signal)
    p <- plotly::plot_ly(m, x = ~x, y = ~y, type = "scatter", mode = "markers+text",
      customdata = ~response_year, text = ~response_year, textposition = ~pos, cliponaxis = FALSE,
      textfont = list(size = if (narrow) 10 else 11, color = lab_col, family = APP_FONT_STACK),
      marker = list(size = 11, color = point_col, line = list(color = point_outline, width = 1.5)),
      hovertemplate = paste0("<b>%{customdata}</b> · select for detail<br>", L$label,
                             if (isTRUE(L$lag >= 1L)) " the year before" else "", ": %{x} ", x_unit,
                             "<br>", R$noun, ": %{y:.1f} ", y_unit, "<extra></extra>"))
    # A fitted line only with six or more year-pairs. Below that the points stand alone.
    if (ok) { fit <- stats::lm(y ~ x, data = m); xr <- range(m$x)
      p <- p %>% plotly::add_lines(x = xr, y = stats::predict(fit, newdata = data.frame(x = xr)), inherit = FALSE,
        line = list(color = fit_col, width = 2, dash = "dash"), showlegend = FALSE, hoverinfo = "skip") }
    # A year the product app marks thin: a hollow point, drawn and left out of the test and the line.
    if (!is.null(th)) p <- p %>% plotly::add_trace(data = th, x = ~x, y = ~y, type = "scatter",
      mode = "markers+text", inherit = FALSE, customdata = ~response_year,
      text = ~paste0(response_year, " thin"), textposition = ~pos, cliponaxis = FALSE,
      textfont = list(size = if (narrow) 10 else 11, color = lab_col, family = APP_FONT_STACK),
      marker = list(size = 11, symbol = "circle-open", color = point_col, line = list(color = point_col, width = 2)),
      hovertemplate = paste0("<b>%{customdata}</b> · a thin year: drawn, not tested<br>", L$label,
                             if (isTRUE(L$lag >= 1L)) " the year before" else "", ": %{x} ", x_unit,
                             "<br>", R$noun, ": %{y:.1f} ", y_unit, "<extra></extra>"))
    # On-figure box, so a saved image carries its own support. No r under six.
    stat_txt <- if (ok) sprintf("%s · %d %s · %d to %d", cascade_fmt_r(L$r), L$n, pairs_word(L$lag, L$n),
                                min(m$response_year), max(m$response_year))
      else sprintf("%d %s so far · six are needed", nrow(m), pairs_word(L$lag, nrow(m)))
    tm <- TIER_META[[L$tier]]
    box_col <- if (is_dark()) tm$col else tm$text_col
    anns <- list(list(x = 0, y = 1.03, xref = "paper", yref = "paper", xanchor = "left", yanchor = "bottom",
      text = stat_txt, showarrow = FALSE, align = "left",
      font = list(size = if (narrow) 11 else 12, color = box_col, family = APP_FONT_STACK),
      bgcolor = if (is_dark()) "rgba(20,30,45,0.72)" else "rgba(255,255,255,0.88)",
      bordercolor = box_col, borderwidth = 1, borderpad = 4))
    x_title <- sprintf("%s%s%s(%s)", L$label, if (isTRUE(L$lag >= 1L)) " the year before" else "",
                       if (narrow) "<br>" else " ", x_unit)
    y_title <- sprintf("%s%s(%s)", R$noun, if (narrow) "<br>" else " ", y_unit)
    sp <- p %>% theme_plotly() %>% plotly::layout(showlegend = FALSE, annotations = anns,
      xaxis = list(title = list(text = x_title, standoff = 12, font = list(size = if (narrow) 11 else 12.5)), automargin = TRUE),
      yaxis = list(title = list(text = y_title, standoff = 10, font = list(size = if (narrow) 11 else 12.5)), automargin = TRUE),
      margin = list(l = if (narrow) 62 else 80, r = if (narrow) 26 else 34, t = 62, b = if (narrow) 64 else 54))
    # One pin card per plotted year, keyed by the year on the label.
    a <- ann()
    enters <- if (ok) climate_nbsp(sprintf("One of the %d %s behind %s", L$n, pairs_word(L$lag, L$n), cascade_fmt_r(L$r)))
      else "Plotted. Six are needed before a direction is read"
    cards <- stats::setNames(lapply(seq_len(nrow(m)), function(i) {
      ry <- m$response_year[i]; rrow <- a[a$year == ry, , drop = FALSE]
      list(x = m$x[i], y = m$y[i], html = pin_card_html(sprintf("%d · %s", ry, input$site), list(
        c(L$label, climate_nbsp(sprintf("%d: %s", m$year[i], pair_words(m[i, ], L$driver)))),
        c(R$noun, sprintf("%d: %s", ry, fmt_val(m$y[i], R$signal))),
        c("Effort", support_text(R$signal, rrow) %||% "not recorded"),
        c("In this test", enters))))
    }), as.character(m$response_year))
    if (!is.null(th)) cards <- c(cards, stats::setNames(lapply(seq_len(nrow(th)), function(i) {
      ry <- th$response_year[i]
      list(x = th$x[i], y = th$y[i], html = pin_card_html(sprintf("%d · %s", ry, input$site), list(
        c(L$label, climate_nbsp(sprintf("%d: %s", th$year[i], pair_words(th[i, ], L$driver)))),
        c(R$noun, sprintf("%d: %s", ry, fmt_val(th$y[i], R$signal))),
        c("Effort", if (is.finite(th$effort[i])) sprintf("%s %s", fmt_eff(th$effort[i]), th$effort_unit[i]) else "not recorded"),
        c("In this test", sprintf("Left out: the product app marks this year thin%s",
                                  if (nzchar(th$note[i])) sprintf(" (%s)", th$note[i]) else "")))))
    }), as.character(th$response_year)))
    htmlwidgets::onRender(sp, "function(el, x, data){ el.on('plotly_click', function(d){
      if (d && d.points && d.points.length){ var yr = d.points[0].customdata;
        if (yr != null && window.Shiny && Shiny.setInputValue) Shiny.setInputValue('scatterYear', {year: yr, n: Math.random()}); } });
      if (window.cascadePinBind) window.cascadePinBind(el, data, 'scatter'); }",
      data = list(cards = cards, sig = paste(input$site, L$response, L$driver, L$lag, sep = "|")))
  })
  # The season in context: where the lowest and highest plotted seasons sit in the
  # site's own Daymet record.
  output$linkContext <- renderUI({
    L <- sel_lead(); m <- sel_pairs(); if (is.null(L) || is.null(m)) return(NULL)
    lo <- m[which.min(m$x), , drop = FALSE]; hi <- m[which.max(m$x), , drop = FALSE]
    # "24 mm, the driest of 35 years" becomes "24 mm in 2020 (the driest of 35 years)".
    placed <- function(row) {
      w <- pair_words(row, L$driver)
      if (grepl(", ", w, fixed = TRUE)) sprintf("%s in %d (%s)", sub(", .*$", "", w), row$year, sub("^[^,]*, ", "", w))
      else sprintf("%s in %d", w, row$year)
    }
    p(class = "clim-note", tags$b("The season in context. "),
      climate_nbsp(sprintf("In these years %s ran from %s to %s.", in_sentence(L$label), placed(lo), placed(hi))),
      if (isTRUE(L$lag >= 1L)) sprintf(" Each is set against the %s of the year after.", tolower(reg_row(L$response)$noun)))
  })
  output$scatterYearPicker <- renderUI({
    m <- sel_pairs(); if (is.null(m)) return(NULL)
    th <- sel_thin()
    yrs <- sort(unique(c(m$response_year, if (!is.null(th)) th$response_year)))
    selected <- scatterYear()
    div(class = "scatter-year-control",
      selectInput("scatterYearPick", "Keyboard alternative: inspect a plotted year",
        choices = c("Choose a year…" = "", stats::setNames(as.character(yrs), yrs)),
        selected = if (is.null(selected) || !selected %in% yrs) "" else as.character(selected),
        selectize = FALSE, width = "100%"))
  })
  # ---- select a plotted year -> that year's detail ----
  output$scatterDetail <- renderUI({
    yr <- scatterYear(); L <- sel_lead(); m <- sel_pairs()
    if (is.null(yr) || is.null(L) || is.null(m)) return(NULL)
    row <- m[m$response_year == yr, , drop = FALSE]
    th <- sel_thin(); thin_row <- if (!is.null(th)) th[th$response_year == yr, , drop = FALSE] else NULL
    is_thin <- !nrow(row) && !is.null(thin_row) && nrow(thin_row) > 0L
    if (is_thin) row <- thin_row[, c("site", "response", "role", "driver", "lag", "year", "response_year", "x", "y", "words")]
    if (!nrow(row)) return(NULL)
    R <- reg_row(L$response); a <- ann(); arow <- a[a$year == yr, , drop = FALSE]
    sigs <- setdiff(LADDER_KEYS, SIGNALS$key[SIGNALS$layer == "climate"])
    sigs <- sigs[vapply(sigs, function(k) nrow(arow) == 1L && is.finite(arow[[k]][1]), logical(1))]
    # A tested year's note from the product app's feed (a design change, a bout left
    # out), in the app's own words; a thin year's note is in its sd-thin line.
    note_line <- if (is_thin) NULL else feed_note_line(input$site, R$signal, yr)
    div(id = "scatterDetailPanel", class = "scatter-detail", role = "region",
      tabindex = "-1", `aria-live` = "polite", `aria-atomic` = "true",
      `aria-label` = sprintf("Details for %d at %s", yr, input$site),
      div(class = "sd-head", bs_icon("calendar-event"), tags$b(sprintf(" %d · %s", yr, input$site)),
        actionLink("clearScatter", bs_icon("x-lg"), class = "sd-clear",
                   title = "Close year detail", `aria-label` = "Close year detail")),
      div(class = "sd-pair",
        span(class = "sd-driver", climate_nbsp(sprintf("%s, %d: %s", L$label, row$year, pair_words(row, L$driver)))),
        span(class = "sd-resp", sprintf("%s, %d: %s", R$noun, yr, fmt_val(row$y, R$signal)))),
      if (is_thin) p(class = "sd-thin", sprintf("The product app marks %d thin%s, so it is drawn hollow and left out of the test.",
                                               yr, if (nzchar(thin_row$note[1])) sprintf(" (%s)", thin_row$note[1]) else "")),
      if (!is.null(note_line)) p(class = "sd-note", climate_nbsp(note_line)),
      div(class = "sd-sigs", lapply(sigs, function(k)
        span(class = "sd-chip", tags$b(sig_label(k)), sprintf(" %s", fmt_val(arow[[k]][1], k))))))
  })
  # Every driver stated for this measure here. A second driver is judged on the p
  # corrected for all the drivers on the card and never says more than "suggestive".
  output$linkDrivers <- renderUI({
    d <- sel_rows(); d <- d[d$role %in% c("lead", "second"), , drop = FALSE]
    if (!any(d$role == "second")) return(NULL)
    p_num <- function(v) if (!is.finite(v)) "" else if (v < 0.001) "under 0.001"
      else formatC(v, format = "f", digits = if (v < 0.1) 3 else 2)
    row_ui <- function(i) { L <- d[i, ]
      ok <- L$tier %in% RESULT_TIERS
      tags$tr(
        tags$td(`data-label` = "Driver", L$label),
        tags$td(`data-label` = "Role", if (identical(L$role, "lead")) "expected main driver" else "second"),
        tags$td(`data-label` = "Timing", if (isTRUE(L$lag >= 1L)) "the year before" else "same year"),
        tags$td(`data-label` = "Pairs", if (is.finite(L$n)) as.character(L$n) else ""),
        tags$td(`data-label` = "r", if (ok) sub("^r = ", "", cascade_fmt_r(L$r)) else tolower(sub(" \\(.*$", "", tier_lab(L$tier)))),
        tags$td(`data-label` = "Corrected p", if (ok) p_num(L$p_adj) else ""),
        tags$td(`data-label` = "Reads as", tags$span(class = paste0("st-chip st-", L$tier), tier_lab(L$tier))))
    }
    tagList(
      tags$table(class = "inspect-tbl clim-table stack-tbl",
        tags$caption(class = "visually-hidden", "Every weather driver stated for this measure at this site"),
        tags$thead(tags$tr(tags$th(scope = "col", "Driver"), tags$th(scope = "col", "Role"),
          tags$th(scope = "col", "Timing"), tags$th(scope = "col", "Pairs"), tags$th(scope = "col", "r"),
          tags$th(scope = "col", "Corrected p"), tags$th(scope = "col", "Reads as"))),
        tags$tbody(lapply(seq_len(nrow(d)), row_ui))),
      p(class = "pt-note", "Corrected p counts every driver stated on this card. Only the expected main driver can be called supported; a second driver never says more than suggestive."))
  })
  output$linkNotes <- renderUI({
    L <- sel_lead(); if (is.null(L) || L$tier %in% c("not_ready", "not_measured", "not_tested")) return(NULL)
    R <- reg_row(L$response)
    row <- function(lab, ...) div(class = "plain-row", tags$b(class = "plain-lab", lab), span(class = "plain-txt", ...))
    tagList(
      div(class = "plain-lines",
        row("Number", R$ready_reason),
        row("Years", "Every year with a value enters the test, except a year the product app marks thin (too little sampling, such as 2020 where NEON visited less). A thin year is drawn hollow on the timeline and left out of every test."),
        row("Weather", weather_source_sentence()),
        row("Cannot", "Show that the weather sets this number. r is a within-site number; do not compare it between sites.")),
      div(class = "codebook-dl",
        downloadButton("dlPairs", tagList(bs_icon("filetype-csv"), " These year-pairs (CSV)"), icon = NULL,
                       class = "btn-outline-dark btn-sm")))
  })
  output$dlPairs <- downloadHandler(
    filename = function() sprintf("%s-response-atlas-year-pairs.csv", input$site),
    content = function(file) {
      m <- LINK_PAIRS[LINK_PAIRS$site == input$site, , drop = FALSE]
      m$feed_note <- feed_note_cells(m$site, CASCADE_RESPONSES$signal[match(m$response, CASCADE_RESPONSES$response)], m$response_year)
      hdr <- c(sprintf("# NEON Cross-Product Response Atlas · %s: the year-pairs behind every stated link at this site.", input$site),
               "# year = the year of the weather window; response_year = the year the response was measured; x = the window's value; y = the yearly number.",
               "# feed_note = the note the product app wrote for the response year (such as a protocol change), in its own words; empty when it wrote none.",
               "# A link with fewer than six year-pairs is listed here and carries no correlation anywhere in the app.",
               R_NOT_COMPARABLE)
      writeLines(c(hdr, export_provenance(), ""), file)
      suppressWarnings(utils::write.table(m, file, sep = ",", row.names = FALSE, append = TRUE, qmethod = "double"))
    })

  # ---- QC-flag panel (§7 gold standard): ranked "verify, not wrong" flags for the
  # selected site, behind its own tab (clean by default, never in the Overview). Each
  # flag is a chip that EXPANDS to the exact offending rows on click. ----
  qc <- reactive({ req(input$site); cascade_qc(ann(), links(), SIGNALS, input$site) })
  qc_icon <- function(level) switch(level, high="exclamation-octagon-fill",
    warn="exclamation-triangle-fill", info="info-circle-fill", "check-circle-fill")
  # House copy rule: no em dashes on screen or in an export.
  qc_plain <- function(x) gsub("\\s*\u2014\\s*", ", ", x)
  output$qcFlags <- renderUI({
    q <- qc(); qf <- q$flags
    has_real <- length(qf) && !identical(qf[[1]]$level, "clean")
    selected_key <- input$qcInspect %||% ""
    tagList(
      p(class="qc-cap-note qc-intro", "Each flag marks a value worth a second look, not an error. ",
        info_pop("Why these are flags, not bugs",
          p("The atlas applies stated rules: green-up years need enough recurrent species and plants that were not already active at the first visit, and a stated driver needs six year-pairs before any direction is read."),
          p("This panel shows ", tags$b("where those rules bit"), " for the selected site, ranked worst-first, so a reader checks a thin or missing value before reading too much into it."))),
      div(class="qc-flags", lapply(qf, function(f){
        clickable <- !identical(f$level, "clean") && f$n > 0
        div(class = paste0("qc-flag qc-flag-", f$level, if (clickable) " qc-flag-click" else ""),
          role = if (clickable) "button" else NULL, tabindex = if (clickable) "0" else NULL,
          `data-shiny-input` = if (clickable) "qcInspect" else NULL,
          `data-shiny-value` = if (clickable) f$key else NULL,
          `aria-label` = if (clickable) sprintf("%s, %d flagged row%s: inspect", f$title, f$n, if (f$n == 1) "" else "s") else NULL,
          `aria-controls` = if (clickable) "qcInspectRegion" else NULL,
          `aria-expanded` = if (clickable) if (identical(selected_key, f$key)) "true" else "false" else NULL,
          bs_icon(qc_icon(f$level)),
          div(class="qcf-body",
            div(class="qcf-title", f$title, if (f$n > 0) tags$span(class="qcf-n", f$n)),
            div(class="qcf-detail", qc_plain(f$detail))),
          if (clickable) tags$span(class="qcf-go", bs_icon("chevron-right"))) })),
      if (has_real) div(class="qcf-hint", bs_icon("hand-index-thumb"),
        " activate a flag to list the exact rows behind it"),
      uiOutput("qcInspectPanel"),
      div(class="qc-toolbar",
        downloadButton("dlQcReport", tagList(bs_icon("filetype-csv"), " Download QC report (CSV)"), icon = NULL,
          class="btn-outline-dark btn-sm")))
  })

  # clickable inspector: the exact offending rows for the activated flag
  observeEvent(input$qcInspect, {
    focus_after_update(id = "qcInspectRegion", delay = 220L)
  }, ignoreInit = TRUE)
  output$qcInspectPanel <- renderUI({
    key <- input$qcInspect; q <- qc(); req(!is.null(key), key %in% names(q$sets))
    st <- q$sets[[key]]; req(!is.null(st), nrow(st))
    f <- Filter(function(x) identical(x$key, key), q$flags)[[1]]
    cols <- names(st); head_n <- min(nrow(st), 200L); sv <- st[seq_len(head_n), cols, drop=FALSE]
    fmt <- function(v) if (is.numeric(v)) ifelse(is.na(v), "NA", format(round(v, 2), trim=TRUE)) else format(v)
    div(id = "qcInspectRegion", class="qc-inspector", role = "region",
      tabindex = "-1", `aria-live` = "polite", `aria-atomic` = "true",
      `aria-label` = sprintf("Rows behind the %s quality-control flag", f$title),
      div(class="qci-head", bs_icon(qc_icon(f$level)),
        tags$b(sprintf(" %s · %d row%s", f$title, f$n, if (f$n==1) "" else "s")),
        downloadButton("dlQcFlag", tagList(bs_icon("filetype-csv"), sprintf(" All %d row%s (CSV)", nrow(st), if (nrow(st) == 1) "" else "s")),
          icon = NULL, class = "btn-outline-dark btn-sm qci-dl")),
      div(class="qc-cap-scroll", tags$table(class="inspect-tbl",
        tags$caption(class="visually-hidden", sprintf("Exact rows behind the %s quality-control flag", f$title)),
        tags$thead(tags$tr(lapply(cols, function(col) tags$th(scope="col", col)))),
        tags$tbody(lapply(seq_len(nrow(sv)), function(i)
          tags$tr(lapply(cols, function(cc) tags$td(fmt(sv[[cc]][i])))))))),
      if (nrow(st) > head_n) p(class="qc-cap-note", sprintf("Showing first %d of %d.", head_n, nrow(st))))
  })
  # Per-flag CSV: every row behind the open flag (the inspector shows at most 200).
  output$dlQcFlag <- downloadHandler(
    filename = function() sprintf("%s-response-atlas-qc-%s.csv", input$site,
                                  gsub("[^A-Za-z0-9_-]", "-", input$qcInspect %||% "flag")),
    content = function(file) {
      key <- input$qcInspect; q <- qc()
      req(!is.null(key), key %in% names(q$sets))
      st <- q$sets[[key]]
      if (identical(key, "unusual_year") && all(c("site", "year", "index") %in% names(st)))
        st$feed_note <- feed_note_cells(st$site, st$index, st$year)
      f <- Filter(function(x) identical(x$key, key), q$flags)
      title <- if (length(f)) f[[1]]$title else key
      level <- if (length(f)) f[[1]]$level else "unknown"
      hdr <- c(sprintf("# NEON Cross-Product Response Atlas · %s data-quality flag: %s (level %s, %d row%s; verify, not wrong).",
                       input$site, title, level, nrow(st), if (nrow(st) == 1) "" else "s"),
               "# Every row behind this flag. Each is a value worth a second look, not automatically an error.",
               if ("feed_note" %in% names(st)) FEED_NOTE_LINE)
      writeLines(c(hdr, export_provenance(), ""), file)
      suppressWarnings(utils::write.table(st, file, sep=",", row.names=FALSE, append=TRUE, qmethod="double"))
    })
  output$dlQcReport <- downloadHandler(
    filename = function() sprintf("%s-response-atlas-qc.csv", input$site),
    content = function(file){ rep <- cascade_qc_report(ann(), links(), SIGNALS, input$site)
      if (is.null(rep)) rep <- data.frame(note="No data-quality flags at this site.")
      for (col in intersect(c("flag", "detail"), names(rep))) rep[[col]] <- qc_plain(as.character(rep[[col]]))
      hdr <- c(sprintf("# NEON Cross-Product Response Atlas · %s data-quality review (verify, not wrong).", input$site),
               "# Each flag is a value worth a second look, not automatically an error; review the documented QC rule and source record.")
      writeLines(c(hdr, export_provenance(), ""), file)
      suppressWarnings(utils::write.table(rep, file, sep=",", row.names=FALSE, append=TRUE, qmethod="double")) })

  # ---- the site's rows for a table: one per measure, the words on the first screen ----
  measure_rows <- function(g, lk, cd = cards()) {
    do.call(rbind, lapply(seq_len(nrow(g)), function(i) {
      r <- g[i, ]; R <- reg_row(r$response)
      card <- cd[cd$response == r$response, , drop = FALSE]
      none <- lk[lk$response == r$response & lk$role == "none", , drop = FALSE]
      maria <- if (nrow(card) && grepl(CASCADE_MARIA_LINE, card$note_line[1], fixed = TRUE)) paste0(" ", CASCADE_MARIA_LINE) else ""
      data.frame(
        Measure = R$measure,
        `Expected main driver` = if (r$state == "none") "none stated" else driver_cell(r$label, r$lag),
        Record = if (r$state %in% c("none", "not_measured")) "" else sprintf("%d %s", r$n, pairs_word(r$lag, r$n)),
        Result = paste0(switch(r$state,
          none = sprintf("No weather driver stated. %s.", if (nrow(none)) sub("\\.$", "", none$reason[1]) else "No reason recorded"),
          too_few = "Too few years. Six are needed.",
          not_measured = sprintf("The Atlas holds no yearly value for %s here.", R$plural),
          not_ready = if (nrow(card)) card$caveat_line[1] else R$ready_reason,
          not_tested = "Not tested in this release. Shown as context; no r is read.",
          sprintf("%s. %s, %s%s.", tier_lab(r$state), cascade_fmt_r(r$r), cascade_fmt_p(r$p),
                  direction_note(r$state, r$direction))), maria),
        check.names = FALSE, stringsAsFactors = FALSE)
    }))
  }

  # ---- ALL SITES: what the stated links show across NEON ----
  # Every sentence is computed once at boot (NETWORK_LINES) from the bundle's
  # pooled table, so the page, the report and the tests read the same strings.
  # A row stated with low confidence is a count here and never carries a p.
  output$networkPanel <- renderUI({
    nl <- NETWORK_LINES
    items <- function(x) tags$ul(class = "net-list", lapply(x, function(s) tags$li(paste0(cascade_cap(s), "."))))
    block <- function(title, lines, note = NULL) if (length(lines)) div(class = "net-block",
      tags$h4(class = "net-h", title), if (!is.null(note)) p(class = "net-note", note), items(lines))
    tested <- lapply(nl$tested, function(t) div(class = "net-tested",
      p(class = "pooled-headline", tags$b(t$headline), " ", climate_nbsp(t$detail), cpop("vote")),
      p(class = "net-verdict", paste(c(t$verdict, t$against, t$waiting), collapse = " ")),
      p(class = "net-setting", tags$b("By climate setting: "), sprintf("%s.", t$by_setting)),
      if (identical(t$response, "greenup_doy")) p(class = "net-note",
        "Green-up here is a timing index computed in the Atlas from NEON phenology visits. The pre-season window is the month green-up usually falls in at each site and the two months before it.")))
    rs <- RESPONSE_SUMMARY
    sum_row <- function(i) { r <- rs[i, ]
      held <- r$sites_six == 0L && r$sites_not_ready > 0L
      context <- r$sites_six == 0L && r$sites_not_tested > 0L
      tags$tr(
        tags$th(scope = "row", `data-label` = "Measure", r$measure),
        tags$td(`data-label` = "Sites with a stated driver", sprintf("%d of %d", r$sites_lead, r$n_sites)),
        tags$td(`data-label` = "With six or more year-pairs",
                if (context) "not tested" else if (held) "not ready" else as.character(r$sites_six)),
        tags$td(`data-label` = "Went the stated way", if (r$sites_six > 0L) sprintf("%d of %d", r$sites_went, r$sites_six) else ""),
        tags$td(`data-label` = "No weather driver leads", sprintf("%d of %d", r$sites_no_lead, r$n_sites)))
    }
    tagList(
      if (length(tested)) tested,
      if (!is.null(nl$only)) p(class = if (length(tested)) "net-only" else "pooled-headline", nl$only),
      p(class = "net-only net-none", nl$none_line, " The table of stated drivers says so for those climate settings, and that is a result."),
      p(class = "prereg-caveat", PRIOR_TABLE_STATUS),
      block("Counted, not tested", nl$counted, "Three or four sites with six years: a count and no p."),
      block("Named by site", nl$named, "The stated link, then the one or two sites with six years, each with its own result."),
      block("Waiting for six years", nl$waiting, "The stated link. No site has six years yet."),
      block("Stated with low confidence, not tested across sites", nl$low,
            "A count of sites only, with no sign test across sites. Each site's own test still counts in the tally below."),
      block("Not ready", nl$not_ready, "The stated link. Nothing is counted: the yearly number is not yet the measure the row is written for, or the month it is taken in is not stated, so the weather window cannot be shown to come first."),
      block("Shown as context, not tested", nl$context, "The suite table marks these measures not testable in this release. They enter no count."),
      div(class = "net-block",
        tags$h4(class = "net-h", "Each site on its own"),
        p(class = "net-tally-line", TIER_TALLY$tally),
        p(class = "net-chance-line", cascade_tally_chance_text(TIER_TALLY))),
      div(class = "net-block",
        tags$h4(class = "net-h", "Every measure"),
        tags$table(class = "inspect-tbl net-tbl stack-tbl",
          tags$caption(class = "visually-hidden", "For each yearly measure: sites with a stated weather driver, sites with six or more year-pairs, sites that went the stated way, and sites where no weather driver leads"),
          tags$thead(tags$tr(tags$th(scope = "col", "Measure"), tags$th(scope = "col", "Sites with a stated driver"),
            tags$th(scope = "col", "With six or more year-pairs"), tags$th(scope = "col", "Went the stated way"),
            tags$th(scope = "col", "No weather driver leads"))),
          tags$tbody(lapply(seq_len(nrow(rs)), sum_row))),
        p(class = "pt-note", "Went the stated way is a count of sites, whatever each site's own result, and it includes rows stated with low confidence.")))
  })

  # ---- ALL SITES: every site, every measure ----
  # A cell shows how far the stated main driver's record goes and which way it
  # went. r sits in the tooltip; the grid is never sorted or coloured by r.
  GRID_WORD <- c(supported = "supported", suggestive = "suggestive", no_clear_link = "no clear link",
                 opposite = "opposite", too_few = "too few years", none = "none stated",
                 not_measured = "not measured", not_ready = "not ready", not_tested = "not tested")
  grid_glyph <- function(state, direction) switch(state,
    supported = "✓✓", suggestive = "✓", opposite = "✗", too_few = "…",
    none = "∅", not_measured = "–", not_ready = "◐", not_tested = "○",
    no_clear_link = switch(direction, "as stated" = "(✓)", "other way" = "(✗)", "(0)"), "")
  MEASURE_SHORT <- c(mammal_cpue = "Mam", greenup_doy = "Grn", plant_richness_m2 = "Spp", plant_intro_pct = "Intr",
                     beetle_activity = "Btl", mosq_activity = "Mosq", bird_index = "Bird",
                     veg_dbh_increment = "Tree")
  output$scoreboard <- renderUI({
    g <- SITE_GRID; req(nrow(g))
    resp <- CASCADE_RESPONSES$response
    sm <- SITE_META[, c("site", "setting", "setting_label"), drop = FALSE]
    by_setting <- !identical(input$sbSort %||% "default", "abc")
    sm <- if (by_setting) sm[order(sm$setting_label, sm$site), , drop = FALSE] else sm[order(sm$site), , drop = FALSE]
    cell_for <- function(s, k) {
      r <- g[g$site == s & g$response == k, , drop = FALSE]
      R <- reg_row(k)
      if (!nrow(r)) return(tags$td(class = "sb-cell"))
      state <- as.character(r$state)
      word <- if (identical(state, "no_clear_link") && nzchar(r$direction))
        sprintf("no clear link, %s", if (identical(r$direction, "as stated")) "stated way" else if (identical(r$direction, "other way")) "other way" else "flat")
        else GRID_WORD[[state]]
      detail <- switch(state,
        none = "No weather driver is stated for this climate setting.",
        not_measured = sprintf("Expected main driver: %s. The Atlas holds no yearly value here.", driver_cell(r$label, r$lag)),
        not_ready = sprintf("Expected main driver: %s. The yearly number is not ready to read.", driver_cell(r$label, r$lag)),
        not_tested = sprintf("Expected main driver: %s. %d %s on file, shown as context; no r is read.",
                             driver_cell(r$label, r$lag), r$n, pairs_word(r$lag, r$n)),
        too_few = sprintf("Expected main driver: %s. %d %s so far; six are needed.", driver_cell(r$label, r$lag), r$n, pairs_word(r$lag, r$n)),
        sprintf("Expected main driver: %s. %s over %d %s%s.", driver_cell(r$label, r$lag), cascade_fmt_r(r$r), r$n,
                pairs_word(r$lag, r$n), direction_note(state, r$direction)))
      mn <- maria_note(s, k)
      ttl <- sprintf("%s · %s: %s. %s%s%s", s, R$measure, tier_lab(state), detail,
                     if (identical(r$confidence, "low") && !identical(state, "not_tested")) " Stated with low confidence." else "",
                     if (nzchar(mn)) paste0(" ", mn) else "")
      tags$td(class = paste0("sb-cell sb-clk st-", state), title = ttl, role = "button", tabindex = "0",
        `aria-label` = paste(ttl, "Open this link."), `data-word` = word,
        `data-shiny-input` = "sbCell", `data-shiny-value` = sprintf("%s|%s", s, k),
        tags$span(class = "sb-g", `aria-hidden` = "true", grid_glyph(state, as.character(r$direction))),
        tags$span(class = "sb-w", word))
    }
    row_for <- function(i) {
      s <- sm$site[i]
      tags$tr(tags$th(class = "sb-site", scope = "row",
        tags$a(href = "#", class = "sb-sitelink", `data-shiny-input` = "goSite", `data-shiny-value` = s,
          `aria-label` = sprintf("Open site %s", s), s),
        if (!by_setting) tags$div(class = "sb-setting", sm$setting_label[i])),
        lapply(resp, function(k) cell_for(s, k)))
    }
    rows <- if (by_setting) unlist(lapply(unique(sm$setting_label), function(lab) {
        idx <- which(sm$setting_label == lab)
        c(list(tags$tr(class = "sb-group", tags$th(scope = "colgroup", colspan = length(resp) + 1L,
            sprintf("%s · %d site%s", lab, length(idx), if (length(idx) == 1L) "" else "s")))),
          lapply(idx, row_for))
      }), recursive = FALSE) else lapply(seq_len(nrow(sm)), row_for)
    key <- function(state, glyph, text) tags$span(class = paste0("sb-key st-", state),
      tags$span(class = "sb-g", `aria-hidden` = "true", glyph), " ", text)
    tagList(
      tags$table(class = "sb-table sb-grid",
        tags$caption(class = "visually-hidden", "For each NEON site and yearly measure: how far the stated main driver's record goes and which way it went"),
        tags$thead(tags$tr(tags$th(class = "sb-site", scope = "col", "Site"),
          lapply(resp, function(k) { R <- reg_row(k)
            tags$th(class = "sb-col", scope = "col", title = R$measure,
              tags$span(class = "sb-h-long", sub(" per m²$", "", sub(" date$", "", R$measure))),
              tags$span(class = "sb-h-short", `aria-hidden` = "true", MEASURE_SHORT[[k]])) }))),
        tags$tbody(rows)),
      div(class = "sb-legend", role = "group", `aria-label` = "What each cell means",
        p(class = "sb-legend-h", "A stated main driver with six or more year-pairs"),
        div(class = "sb-keyline",
          key("supported", "✓✓", "supported at this site"), key("suggestive", "✓", "suggestive, not settled"),
          key("no_clear_link", "(✓)", "no clear link, went the stated way"),
          key("no_clear_link", "(✗)", "no clear link, went the other way"),
          key("opposite", "✗", "opposite to expected")),
        p(class = "sb-legend-h", "Five different kinds of empty cell"),
        div(class = "sb-keyline",
          key("none", "∅", "none stated: the table states no weather driver here, which is a result"),
          key("too_few", "…", "too few years: under six year-pairs, waiting"),
          key("not_measured", "–", "not measured here: the Atlas holds no yearly value"),
          key("not_ready", "◐", "not ready: the yearly number is not yet the measure the row is written for, and the card says why"),
          key("not_tested", "○", "not tested: shown as context in this release (tree growth), with its stated driver and no r"))),
      p(class = "qc-cap-note", "Select a cell to open that link at that site. r is in each cell's tooltip; it is a within-site number, so the grid is never sorted or coloured by it."))
  })

  # ---- ALL SITES: the aquatic sites, shown as context ----
  # Water chemistry and aquatic invertebrates at NEON's aquatic sites: the card each
  # product app shows, built with the same layer call at build time. Their site
  # codes differ from the land sites, so a card is never paired with a land site,
  # never counted across sites and never tallied.
  output$aquaticPanel <- renderUI({
    s <- input$aqSite %||% AQUATIC_DEFAULT_SITE
    if (!s %in% AQUATIC_SITE_TABLE$site) s <- AQUATIC_DEFAULT_SITE
    cd <- AQUATIC_CARDS[AQUATIC_CARDS$site == s, , drop = FALSE]
    cd <- cd[order(match(cd$response, CASCADE_AQUATIC_RESPONSES$response)), , drop = FALSE]
    req(nrow(cd))
    st <- AQUATIC_SITE_TABLE[AQUATIC_SITE_TABLE$site == s, , drop = FALSE]
    pix <- unique(cd$pixel_caveat[nzchar(cd$pixel_caveat)])
    card_ui <- function(i) {
      r <- cd[i, ]
      A <- CASCADE_AQUATIC_RESPONSES[CASCADE_AQUATIC_RESPONSES$response == r$response, , drop = FALSE]
      yw <- A$year_word
      ys <- function(n) paste0(yw, if (isTRUE(n == 1L)) "" else "s")
      lead <- AQUATIC_LINKS[AQUATIC_LINKS$site == s & AQUATIC_LINKS$response == r$response &
                              AQUATIC_LINKS$role == "lead", , drop = FALSE]
      record <- if (!is.finite(r$first_year)) sprintf("No %s on file.", ys(2L))
        else sprintf("On file: %s %d to %d, %d with a value%s.", ys(2L), r$first_year, r$last_year, r$n_years,
                     if (r$n_thin > 0L) sprintf(" and %d thin (a thin %s is left out of the test)", r$n_thin, yw) else "")
      div(class = paste0("aq-card aq-", r$tier),
        div(class = "aq-card-h",
          tags$h4(class = "aq-measure", A$measure,
            tags$span(class = "aq-basis", if (identical(yw, "water year")) " · by water year" else " · by year")),
          tags$span(class = paste0("st-chip st-", r$tier), tier_lab(r$tier))),
        p(class = "aq-driver", climate_nbsp(r$driver_line)),
        if (nzchar(r$caveat_line)) p(class = "aq-caveat", climate_nbsp(r$caveat_line)),
        if (nrow(lead) && identical(lead$confidence[1], "low") && !identical(r$tier, "none"))
          p(class = "aq-conf", "The table states this driver with low confidence."),
        if (nzchar(r$note_line)) p(class = "ec-clim-note", r$note_line),
        p(class = "aq-record", record),
        p(class = "aq-from", "From the ", suite_link(if (identical(A$product, "water")) "water" else "inverts", A$app),
          " app's yearly feed."))
    }
    # The data-through line for this site's products: the ones with a year on file
    # here, each with the date its feed runs to and its release.
    on_file <- unique(CASCADE_AQUATIC_RESPONSES$product[
      CASCADE_AQUATIC_RESPONSES$response %in% cd$response[is.finite(cd$first_year)]])
    ri <- source_release_info()
    aq_through <- if (!is.null(ri))
      data_through_sentence(ri[ri$product %in% on_file, , drop = FALSE], by_product = TRUE)
    tagList(
      p(class = "aq-site-line", tags$b(sprintf("%s · %s", s, st$waterbody[1])), " · ", climate_nbsp(cd$setting_line[1])),
      if (!is.null(aq_through)) p(class = "data-through", bs_icon("calendar-check"), paste0(" ", aq_through)),
      if (length(pix)) p(class = "aq-pixel", pix[1]),
      div(class = "aq-grid", lapply(seq_len(nrow(cd)), card_ui)),
      p(class = "pt-note", "Water chemistry is a water-year number: October to September, named by the year it ends in. These cards are context. Under six years nothing is read, and r is a within-site number."))
  })

  # ---- top-bar Report: the selected site's report (one self-describing CSV) ----
  output$dlReport <- downloadHandler(
    filename = function() sprintf("response-atlas-%s-report-card.csv", input$site),
    content = function(file){
      s <- input$site
      row <- neon_sites[neon_sites$site == s, ]
      nm  <- if (nrow(row)) row$name[1] else s
      st  <- if (nrow(row)) row$state[1] else ""
      lk <- links(); a <- ann(); f <- site_facts(); stg <- setting()
      con <- file(file, open = "w", encoding = "UTF-8")
      on.exit(close(con))
      writeLines(c(
        sprintf("# NEON Cross-Product Response Atlas: site report for %s (%s%s)", s, nm,
                if (nzchar(st)) paste0(", ", st) else ""),
        sprintf("# Climate setting: %s", stg$fact),
        sprintf("# Setting rule (from the 1991 to 2020 Daymet normals): %s", stg$rule),
        sprintf("# NEON domain: %s", if (nrow(row)) row$domain[1] else "unknown"),
        sprintf("# %s", counts_line(f, s)),
        sprintf("# %s", paste(summary_lines(), collapse = " ")),
        "# The expected drivers are stated in the suite table before any test. A correlation here cannot show that weather sets a number.",
        R_NOT_COMPARABLE,
        sub("^# feed_notes = ", "# feed_notes (the last column of the annual signals) = ", FEED_NOTES_LINE),
        ""), con)
      writeLines(c(export_provenance(), ""), con)
      writeLines("## Yearly measures and the weather driver stated for each", con)
      suppressWarnings(utils::write.table(measure_rows(grid(), lk), con, sep = ",", row.names = FALSE, qmethod = "double"))
      writeLines("", con)
      writeLines("## Stated links at this site (one row per measure, role, driver and lag; no number under six year-pairs)", con)
      suppressWarnings(utils::write.table(lk, con, sep = ",", row.names = FALSE, qmethod = "double"))
      writeLines("", con)
      site_context <- SITE_META[SITE_META$site == s, , drop = FALSE]
      if (nrow(site_context)) {
        writeLines("## Site context (vegetation values are conditional on qualifying-record plots)", con)
        suppressWarnings(utils::write.table(site_context, con, sep = ",", row.names = FALSE, qmethod = "double"))
        writeLines("", con)
      }
      writeLines("## Annual signals (one row per year)", con)
      a_out <- a
      a_out$feed_notes <- feed_notes_wide(s, a_out$year, CODEBOOK$key[CODEBOOK$key %in% names(a_out)])
      suppressWarnings(utils::write.table(a_out, con, sep = ",", row.names = FALSE, qmethod = "double"))
      writeLines("", con)
      qcrep <- tryCatch(cascade_qc_report(a, lk, SIGNALS, s), error = function(e) NULL)
      if (!is.null(qcrep)) for (col in intersect(c("flag", "detail"), names(qcrep))) qcrep[[col]] <- qc_plain(as.character(qcrep[[col]]))
      writeLines("## Data-quality review (each flag is a prompt to inspect the source/support, not automatically an error)", con)
      if (is.null(qcrep) || !nrow(qcrep))
        writeLines("All clear: no flags at this site.", con)
      else
        suppressWarnings(utils::write.table(qcrep, con, sep = ",", row.names = FALSE, qmethod = "double"))
    })

  # ---- top-bar Report (.pdf): the same site story on paper ----
  # Base graphics via atlas_report_pdf() in global.R: the climate setting, the
  # measures and their stated drivers, the signal table and the build stamp.
  report_pdf_blocks <- function(s) {
    row <- neon_sites[neon_sites$site == s, ]
    nm <- if (nrow(row)) row$name[1] else s
    st <- if (nrow(row)) row$state[1] else ""
    a <- ann(); lk <- links(); f <- site_facts(); stg <- setting(); wk <- site_weather_keys(lk)
    sig_rows <- do.call(rbind, lapply(c("climate", "phenology", "producer", "consumer"), function(L) {
      ks <- if (L == "climate") names(wk) else SIGNALS$key[SIGNALS$layer == L & SIGNALS$key %in% LADDER_KEYS]
      do.call(rbind, lapply(ks, function(k) {
        v <- a[[k]]; nf <- sum(is.finite(v)); if (nf < 1) return(NULL)
        yrs <- range(a$year[is.finite(v)])
        data.frame(Layer = LAYER_META[[L]]$title, Signal = if (L == "climate") unname(wk[[k]]) else sig_label(k),
                   Unit = sig_unit(k), Years = as.character(nf), Span = sprintf("%s to %s", yrs[1], yrs[2]),
                   stringsAsFactors = FALSE)
      }))
    }))
    m <- CASCADE$meta
    list(
      list(type = "title", text = "NEON Cross-Product Response Atlas: site report"),
      list(type = "p", font = 2, text = sprintf("%s · %s%s", s, nm, if (nzchar(st)) paste0(", ", st) else "")),
      list(type = "p", font = 2, text = stg$fact),
      list(type = "p", text = paste(c(summary_lines(), counts_line(f, s)), collapse = " ")),
      list(type = "note", text = paste(
        PRIOR_TABLE_STATUS,
        "Each expected driver is stated for the site's climate setting before any test. A correlation over a few years cannot show that weather sets a number.",
        "Under six year-pairs no correlation is shown. r is a within-site number and is not comparable between sites.",
        "Every yearly number is a within-site index, not a headcount.")),
      list(type = "h2", text = "Yearly measures and the weather driver stated for each"),
      list(type = "table", df = measure_rows(grid(), lk), widths = c(1.4, 1.9, 0.9, 3.2), empty = "No measures at this site."),
      list(type = "h2", text = "What is measured here"),
      list(type = "table", df = sig_rows, widths = c(1.3, 2.4, 1.3, 0.7, 1.1), empty = "No signals with a value at this site."),
      list(type = "h2", text = "Build and sources"),
      list(type = "p", text = sprintf("Bundle built from source state %s; snapshot ends %s (%s); schema %s; table of stated drivers %s.",
                                      m$built_when, m$last_complete_year, m$last_complete_year_basis,
                                      m$schema_version, m$priors_version)),
      # A land site's report names the products measured at land sites.
      if (!is.null(ri <- source_release_info()) && nrow(ri <- ri[ri$product %in% LAND_PRODUCTS, , drop = FALSE]))
        list(type = "p", text = paste0("Releases: ",
          paste(vapply(seq_len(nrow(ri)), function(i) sprintf("%s %s", tolower(ri$label[i]), release_text(ri[i, ])), character(1)),
                collapse = "; "), ".")),
      list(type = "p", text = paste0("Data: NEON ",
        with(SOURCE_PRODUCTS[SOURCE_PRODUCTS$product %in% LAND_PRODUCTS, , drop = FALSE],
             paste(sprintf("%s (%s)", tolower(label), dpid), collapse = ", ")),
        ". ", weather_source_sentence(),
        " NEON data are provided under CC BY 4.0. This is an independent tool, not endorsed by NEON, Battelle or the NSF.")))
  }
  output$dlReportPdf <- downloadHandler(
    filename = function() sprintf("response-atlas-%s-report-card.pdf", input$site),
    content = function(file) {
      s <- input$site
      atlas_report_pdf(file, report_pdf_blocks(s),
        footer = sprintf("NEON Cross-Product Response Atlas · %s · built %s · expected drivers, within-site only",
                         s, CASCADE$meta$built_when))
    })

  # ---- About ----
  output$aboutPanel <- renderUI({
    pr <- PRIORS
    about_fold <- function(icon, title, ...) tags$details(class = "picker-list about-fold",
      tags$summary(class = "picker-list-summary",
        tags$span(class = "pls-label", bs_icon(icon), " ", title),
        tags$span(class = "pls-chevron", bs_icon("chevron-down"))),
      div(class = "measured-body", ...))
    gloss <- function(term, def) div(class="gloss-item", tags$b(term), tags$span(HTML(def)))
    n_settings <- length(unique(SITE_META$setting))
    tested <- POOLED[POOLED$display == "tested", , drop = FALSE]
    n_lead <- sum(pr$tier == "lead"); n_none <- sum(pr$tier == "none"); n_second <- sum(pr$tier == "second")
    # The table of stated drivers, one row per setting, measure and role.
    setting_words <- stats::setNames(as.character(SETTINGS$setting_label), as.character(SETTINGS$setting))
    setting_words <- setting_words[!duplicated(names(setting_words))]
    set_lab <- function(id) { w <- unname(setting_words[id]); ifelse(is.na(w), id, w) }
    # An early-green-up site, to show what the pre-season window can include.
    clbj <- local({
      v <- ANNUAL$greenup_doy[ANNUAL$site == "CLBJ"]; v <- v[is.finite(v)]
      lab <- as.character(SITE_META$preseason_label[SITE_META$site == "CLBJ"])
      if (length(v) && length(lab) == 1L && nzchar(lab))
        sprintf(" At CLBJ the usual green-up is day %d and the window is %s.", as.integer(round(stats::median(v))), lab)
      else ""
    })
    used <- pr[pr$setting %in% SITE_META$setting, , drop = FALSE]
    used <- used[order(set_lab(used$setting), match(used$response, CASCADE_RESPONSES$response),
                       match(used$tier, c("lead", "second", "none"))), , drop = FALSE]
    drv_lab <- function(d) { hit <- match(d, SUITE_LINKS$driver)
      if (identical(d, "temp_preseason")) "Pre-season temperature"
      else if (!is.na(hit)) as.character(SUITE_LINKS$label[hit]) else if (nzchar(d)) sig_label(d) else "" }
    prow <- function(i) { r <- used[i, ]
      R <- reg_row(r$response)
      tagList(
        tags$tr(class = "pr-row",
          tags$td(set_lab(r$setting), if (nzchar(r$site)) sprintf(" (%s only)", r$site)),
          tags$td(R$measure),
          tags$td(switch(r$tier, lead = "expected main driver", second = "second", none = "none stated")),
          tags$td(if (identical(r$tier, "none")) "" else sprintf("%s%s", drv_lab(r$driver),
                  if (isTRUE(as.integer(r$lag_years) >= 1L)) ", the year before" else "")),
          tags$td(if (identical(r$tier, "none")) "" else if (identical(r$sign, "+")) "more, then higher or later"
                  else "more, then lower or earlier"),
          tags$td(r$confidence), tags$td(r$basis)),
        tags$tr(class = "pr-note-row", tags$td(class = "pr-note", colspan = "7",
          tags$span(class = "visually-hidden", "Reason: "), sprintf("%s.", sub("\\.$", "", r$reason)),
          if (nzchar(r$waiting_for)) sprintf(" Waiting for %s.", sub("\\.$", "", r$waiting_for)))))
    }
    div(class="about-wrap",
      div(class="about-card", h3("\U0001F517 What this is"),
        p(HTML(paste0("The NEON Cross-Product Response Atlas shows each land site's yearly numbers from seven NEON products beside the weather that the site's climate setting says should matter, and counts across sites how often each stated link went the stated way. NEON is the National Ecological Observatory Network, which measures the same things the same way at sites across the United States. Each product has its own explorer in the suite: ",
          paste(vapply(list(c("mammal", "small mammals"), c("plant", "plant diversity"), c("veg", "vegetation structure"),
                            c("phe", "plant phenology"), c("bird", "breeding birds"), c("mosq", "mosquitoes")),
                       function(k) as.character(suite_link(k[1], k[2])), character(1)), collapse = ", "),
          " and ", as.character(suite_link("beetle", "ground beetles")), ". ",
          as.character(suite_link("water", "Water chemistry")), " and ",
          as.character(suite_link("inverts", "aquatic invertebrates")),
          " are measured at NEON's aquatic sites, whose codes differ from the land sites. They are shown as context on the All sites tab and never paired with a land site.")))),

      div(class="about-card about-plain", h3(bs_icon("exclamation-triangle"), " What this can and cannot say"),
        tags$ul(
          tags$li("It shows eight yearly measures per land site beside seasonal weather from Daymet. Tree growth is shown as context and not tested in this release."),
          tags$li("It tests only the links stated in the suite's table of drivers, one site at a time, with the same test every product explorer uses. The Atlas holds no driver list of its own and picks nothing by its correlation."),
          tags$li("It counts across sites how often each stated link went the stated way: one vote per site, and r is never compared between sites."),
          tags$li(PRIOR_TABLE_STATUS),
          tags$li("It cannot show that weather sets any of these numbers. Under six year-pairs it reads no direction at all."))),

      div(class="about-card about-plain", h3(bs_icon("signpost-split"), " How the expected drivers are chosen"),
        p(sprintf("Each site gets one climate setting, set by rule from its 1991 to 2020 Daymet normals: how much of evaporative demand a year's precipitation covers, how much of the year's rain falls in July to September or October to March, how many months stay below freezing. The %d sites here fall into %d settings.",
                  nrow(SITE_META), n_settings)),
        p(sprintf("For each setting and each yearly measure the suite's table (version %s) states an expected main driver, sometimes a second driver, or that no weather driver is expected. It holds %d rows: %d main drivers, %d second drivers and %d rows that state none. Each row gives its reason, its confidence (low, moderate or strong) and its basis.",
                  CASCADE$meta$priors_version, nrow(pr), n_lead, n_second, n_none)),
        p("A row that states no weather driver is a result. Forest mice follow the seed crop; a perennial understory does not turn over from year to year. The page shows those rows with the same weight as a row with a number."),
        about_fold("table", "The table of stated drivers for the settings on this page",
          tags$table(class="inspect-tbl priors-tbl",
            tags$caption(class="visually-hidden", "The table of stated drivers: climate setting, measure, role, driver, direction, confidence and basis, each followed by its reason"),
            tags$thead(tags$tr(tags$th(scope="col", "Climate setting"), tags$th(scope="col", "Measure"),
              tags$th(scope="col", "Role"), tags$th(scope="col", "Driver"), tags$th(scope="col", "Stated direction"),
              tags$th(scope="col", "Confidence"), tags$th(scope="col", "Basis"))),
            tags$tbody(lapply(seq_len(nrow(used)), prow))),
          div(class="codebook-dl",
            downloadButton("dlPriors", tagList(bs_icon("filetype-csv"), " Table of stated drivers (CSV)"), icon = NULL,
                           class="btn-outline-dark btn-sm")))),

      div(class="about-card about-plain", h3(bs_icon("calculator"), " How far a result goes"),
        gloss("Year-pair", "One year of the weather window set against one year of the yearly number. Where the driver is stated a year ahead, this year's rain is paired with next year's number."),
        gloss("Too few years", "Under <b>six year-pairs</b> the points are shown and nothing else: no correlation, no line, no direction."),
        gloss("The shuffle test", "With six or more, the yearly numbers are shuffled among their years 2,000 times. p is the share of shuffles whose correlation is at least as large as the one observed, counting the observed order as one of them, so p is never zero."),
        gloss("No clear link", "p is 0.05 or more. The sign of r still says which way the record leans, and that sign is the site's one vote across sites."),
        gloss("Suggestive, not settled", "p is under 0.05 in the stated direction. With this many sites, a p near 0.05 at one of them is expected by chance."),
        gloss("Supported at this site", "Only an expected main driver stated with moderate or strong confidence can reach it: ten or more year-pairs, p under 0.01, a 95% interval clear of zero, and the same direction with the trend removed from both series. A lead stated with low confidence can never read supported, though with six or more year-pairs it is tested and counted in the All sites tally like any other."),
        gloss("Opposite to expected", "p is under 0.05 and the direction is the reverse of the stated one."),
        gloss("Not tested in this release", "The suite table marks the measure not testable for now (tree growth). Its stated driver and the years on file are shown; no r is read and it enters no count."),
        gloss("By chance", "Each site's test is its own, so across many sites some results reach suggestive by chance alone. Beside the count of results by tier, the All sites tab gives how many would reach each tier if no site had any link."),
        gloss("Corrected p", "Where a card states more than one driver, each p is also corrected for all of them. A second driver is read on the corrected p and never says more than suggestive.")),

      div(class="about-card about-plain", h3(bs_icon("globe-americas"), " The count across sites"),
        p("A stated link is one measure, one kind of driver (water, temperature or snow), one direction and one timing. The same link stated in several climate settings is one question, and each site answers it with its own setting's window."),
        tags$ul(
          tags$li("One vote per site: did r go the stated way. The size of r plays no part. An r of exactly zero abstains, and a site under six year-pairs does not vote."),
          tags$li("A site votes only where the link is its setting's expected main driver, stated with moderate or strong confidence, on a yearly number that is ready to read, with a window that ends before or in the month the response is usually measured."),
          tags$li("Five or more voting sites: an exact one-sided sign test, corrected (Holm) for every link tested this way. Three or four: the count only. One or two: the sites by name."),
          tags$li("A link holds across sites only with a corrected p under 0.05, most sites going the same way with the trend removed, and most NEON domains going the same way. Sites in one domain share weather years, so the domain count guards against counting one pattern many times."),
          tags$li("Rows stated with low confidence are shown as counts, with no sign test across sites. Their sign-test p values are in the pooled download only, marked exploratory. Each site's own test still counts in the All sites tally.")),
        if (nrow(tested)) p(sprintf("In this snapshot %s tested this way: %s.",
          if (nrow(tested) == 1L) "one link is" else sprintf("%s links are", cascade_num_word(nrow(tested))),
          paste(vapply(seq_len(nrow(tested)), function(i) sprintf("%s at %d of %d sites", tolower(tested$phrase[i]), tested$went[i], tested$sites_voting[i]), character(1)), collapse = "; "))),
        p(tags$b("Green-up and pre-season temperature. "), "Until December 2026 this read 15 of 18 with NEON tower annual temperature. That number is retired, not corrected: the weather now comes from Daymet, which has no missing months, and the window is the pre-season."),
        p("The pre-season window ends in the month green-up usually falls at the site and covers that month and the two before it, the window Menzel and others (2006) used. Where green-up falls early in its month, the window's last month includes days after green-up.", clbj),
        p("Green-up is a timing index computed in the Atlas from NEON phenology visits, not a date published by the Plant Phenology explorer."),
        p("NEON sampled less in 2020 and 2021. Beside each tested link the page gives the same count with 2020 left out and with both years left out. A site left with under six year-pairs does not vote in that count.")),

      div(class="about-card about-plain", h3(bs_icon("cloud-sun"), " Where the weather comes from"),
        p(weather_source_sentence(), " ",
          tags$a(href = WEATHER_SOURCE$url, target = "_blank", rel = "noopener", WEATHER_SOURCE$url)),
        p("Daymet is modelled from weather stations, so a value is an estimate for the 1 km cell, not a reading at the tower. Its snow values are modelled too. It replaced NEON's own tower and gauge series here because those have missing months at many sites, and a season with a missing month cannot be totalled.")),

      local({
        m <- CASCADE$meta; sp <- m$source_products
        about_fold("fingerprint", "Snapshot and provenance",
          p(HTML(sprintf("The displayed snapshot ends at <b>%s</b> (<code>%s</code>). Its deterministic source-state timestamp is <code>%s</code>.",
            m$last_complete_year, m$last_complete_year_basis, m$built_when))),
          p(HTML(sprintf("Bundle schema <code>%s</code>; table of stated drivers <code>%s</code> (checksum <code>%s</code>); climate bundle <code>%s</code> (checksum <code>%s</code>); source snapshot <code>%s</code>.",
            m$schema_version, m$priors_version, m$priors_md5, m$climate_schema, m$climate_md5,
            m$source_snapshot_method %||% "recorded commits + verified input hashes"))),
          if (is.data.frame(sp) && nrow(sp)) tags$details(
            tags$summary(sprintf("%s source commits · %d tracked RDS inputs", cascade_cap(cascade_num_word(nrow(sp))),
                                 nrow(m$source_inputs))),
            tags$ul(lapply(seq_len(nrow(sp)), function(i)
              tags$li(tags$code(sp$product[i]), ": ", tags$code(sp$commit[i]), " · ", sp$origin[i]))),
            p(class="qc-cap-note", "The full relative-path input hashes and local build-code fingerprints are stored in the downloadable bundle metadata and repeated in export headers."))
          else p(class="qc-cap-note", "Source provenance is unavailable; this should have failed the runtime contract."))
      }),

      div(class="about-card about-plain", h3(bs_icon("chat-square-text"), " Plain words for the terms on screen"),
        gloss("Climate setting", sprintf("One of %d settings on this page, set by rule from the site's 30-year normals and never from its results. The rule and the numbers behind it are in each site's What is measured here.", n_settings)),
        gloss("Expected main driver", "The weather window the table states for a measure in a climate setting, before any test. It stays expected until the record supports it."),
        gloss("Green-up timing index", "A yearly index of when plants leafed out at a site, computed in the Atlas from NEON phenology visits. Each species is centred on its own usual timing before species are averaged, so a smaller value means earlier than usual, not a calendar date. A data refresh can revise past values. NEON changed how often plants were observed during the record (fewer visits from March 2020 through 2021 because of COVID-19, one visit a week at gradient sites from August 2024, and core sites only from January 2026), so a change in visit frequency can move the index on its own."),
        gloss(MAMMAL_UI$gloss_title, MAMMAL_UI$gloss_body),
        gloss("The timeline", "Each strip is one measurement layer, scaled to that signal's own average year: up is above average, down is below. Compare timing, not heights; stacking the strips does not test a chain.")),

      div(class="about-card", h3(bs_icon("database"), " Data and limits"),
        p("Small mammals, plants, birds, mosquitoes, ground beetles, tree growth, water chemistry and aquatic invertebrates are each product app's own yearly number, read from the feed that app publishes; the Atlas does not recompute them. Green-up is still computed in the Atlas from the product bundles. ",
          tags$b(MAMMAL_UI$about_label), MAMMAL_UI$about_text,
          tags$b("Plant species"), " per 1 m\u00b2 quadrat in the monsoon desert follows the month of each site's survey, which the Plant Diversity feed states: at an August survey the expected main driver is the summer monsoon rain of the same year, and at an April survey the winter rain before it. At an August survey the winter rain is still counted in the corrected p and is never listed as a result of its own. ",
          tags$b("Ground beetles"), " are counted per 100 trap-nights over every sampled plot-bout, those that caught none included, with traps left open more than 21 days left out. Catch reflects how active beetles are as well as how many there are. Rarefied beetle richness (the species expected among 50 beetles named to species) compares years within one site only, so it is in the site's annual data and is not tested. ",
          tags$b("Tree growth"), " is shown as context: the suite table marks it not testable in this release, so its stated driver is shown with no r and no count. ",
          tags$b("Water chemistry"), " is a water-year number (October to September, named by the year it ends in). ",
          tags$b("Years"), " a product app marks thin are drawn hollow and left out of every test. ",
          tags$b("Puerto Rico:"), " the weather record at the Puerto Rico sites does not hold Hurricane Maria in September 2017, so a year-pair with 2017 weather there is kept but misses the storm, and each card it touches says so."),
        p(bs_icon("envelope"), " ", tags$a(href="mailto:desertdatalabs@gmail.com","desertdatalabs@gmail.com"))),

      div(class="about-card", h3(bs_icon("table"), " Codebook and downloads"),
        p("Every signal, its units, how it is derived and its gates, plus CSV exports."),
        uiOutput("codebook")),

      cascade_sources(),

      local({
        ri <- source_release_info()
        rel_for <- function(prod) {
          if (is.null(ri)) return(NULL)
          r <- ri[ri$product == prod, , drop = FALSE]
          if (!nrow(r)) return(NULL)
          r <- r[1, ]; dl <- release_doi_link(r)
          tags$span(class = "src-release", HTML(paste0(
            htmlEscape(sprintf(" · data through %s (%s", through_label(r$data_through),
                               release_words(r, doi = FALSE, provisional = FALSE))),
            if (!is.null(dl)) paste0(", ", as.character(dl)) else "",
            htmlEscape(paste0(provisional_words(r), ")")))))
        }
        div(class="about-card", h3(bs_icon("database-check"), " Source data products"),
          tags$ul(class = "src-products",
            lapply(seq_len(nrow(SOURCE_PRODUCTS)), function(i) tags$li(
              tags$b(SOURCE_PRODUCTS$label[i]), " ",
              product_link(SOURCE_PRODUCTS$dpid[i]),
              rel_for(SOURCE_PRODUCTS$product[i]))),
            tags$li(tags$b("Weather"), " ", WEATHER_SOURCE$name, ", ",
              tags$a(href = WEATHER_SOURCE$url, target = "_blank", rel = "noopener", WEATHER_SOURCE$url),
              sprintf(" · %d to %d, not a NEON product", WEATHER_SOURCE$years[1], WEATHER_SOURCE$years[2]))),
          p(class = "qc-cap-note", if (is.null(ri))
            "Each product page lists its releases and their DOIs. This snapshot does not record which release each product came from."
            else "Each product page lists its releases and their DOIs."))
      }),

      div(class="about-card", h3(bs_icon("award"), " Data attribution & license"),
        p(class="qc-cap-note",
          "Built with data from the National Ecological Observatory Network (NEON), a U.S. National Science Foundation program operated by Battelle. NEON data are provided under a Creative Commons Attribution 4.0 International (CC BY 4.0) license (",
          tags$a(href="https://creativecommons.org/licenses/by/4.0/", target="_blank", rel="noopener", "creativecommons.org/licenses/by/4.0"),
          "). This app aggregates and derives summary metrics from the raw NEON data products; the underlying measurements are unaltered. It is an independent, unofficial tool and is not endorsed by NEON, Battelle, or the NSF."),
        p(class="qc-cap-note", style="margin-top:6px",
          "To cite a product: NEON (National Ecological Observatory Network). <Product name> (<DPID>), <release>. https://data.neonscience.org/data-products/<DPID>. Add the date you accessed it and, if you used this app, the bundle stamp ",
          tags$code(CASCADE$meta$built_when), ".")),

      suite_registry_card())
  })

  # ---- DOWNLOADS (the suite's signature export funnel) ----
  site_name <- function(s) { r <- neon_sites[neon_sites$site == s, ]; if (nrow(r)) r$name[1] else s }
  LINK_EXPORT_NOTE <- c(
    "# One row per site, measure (response), role, driver and lag. role = lead (expected main driver), second, or none (the table states no weather driver).",
    "# n = year-pairs. r, p, p_adj, lo, hi and r_detrended are blank under six year-pairs and where the yearly number is not ready, not measured or not tested in this release (tree growth).",
    "# p_adj_also_counts names a driver kept in the lead's corrected p at a late survey (for example the winter rain before an August plant survey in the monsoon desert); that driver is never listed as a result of its own.",
    "# vote = +1 when r went the stated way, -1 the other way, 0 flat; only an expected main driver with six or more year-pairs has one. vote_eligible marks the rows that may enter a tested count across sites.")
  output$dlAnnual <- downloadHandler(
    filename = function() sprintf("%s-response-atlas-annual.csv", input$site),
    content = function(file) {
      a <- ann()
      # Export every documented signal and support/audit denominator. The
      # codebook is the source of truth, so a future builder field cannot be
      # silently omitted by a stale hand-maintained keep-vector here.
      cols <- c("year", CODEBOOK$key[CODEBOOK$key %in% names(a)])
      beetle_blank <- beetle_richness_blank_line(ANNUAL_LONG, input$site)
      hdr <- c(sprintf("# NEON Cross-Product Response Atlas · %s (%s), %s", input$site, site_slabel(input$site), site_name(input$site)),
               MAMMAL_UI$export_header,
               sprintf("# %s", weather_source_sentence()),
               "# A weather window that starts in the previous calendar year (October to March, October to May) is keyed to the year it ends. temp_preseason is this site's own pre-season window.",
               "# All documented coverage counts, effort denominators, and excluded-catch audit fields are included. See the codebook for units, NA semantics, and gates.",
               if (!is.null(beetle_blank)) sprintf("# beetle_richness is blank in every year at this site. %s", beetle_blank))
      out <- a[, cols, drop = FALSE]
      out$feed_notes <- feed_notes_wide(input$site, out$year, setdiff(cols, "year"))
      writeLines(c(hdr, FEED_NOTES_LINE, export_provenance(), ""), file)
      suppressWarnings(utils::write.table(out, file, sep=",", row.names=FALSE, append=TRUE, qmethod="double"))
    })
  output$dlLinks <- downloadHandler(
    filename = function() sprintf("%s-response-atlas-stated-links.csv", input$site),
    content = function(file) {
      lk <- links()
      hdr <- c(sprintf("# NEON Cross-Product Response Atlas · %s: the weather drivers stated for each yearly measure, and what the record shows.", input$site),
               LINK_EXPORT_NOTE, R_NOT_COMPARABLE)
      writeLines(c(hdr, export_provenance(), ""), file)
      suppressWarnings(utils::write.table(lk, file, sep=",", row.names=FALSE, append=TRUE, qmethod="double"))
    })
  output$dlSuite <- downloadHandler(
    filename = function() "neon-response-atlas-stated-links-all-sites.csv",
    content = function(file) {
      hdr <- c("# NEON Cross-Product Response Atlas · every site: the weather drivers stated for each yearly measure, and what the record shows.",
               LINK_EXPORT_NOTE, R_NOT_COMPARABLE,
               sprintf("# %s", TIER_TALLY$tally), sprintf("# %s", cascade_tally_chance_text(TIER_TALLY)))
      writeLines(c(hdr, export_provenance(), ""), file)
      suppressWarnings(utils::write.table(SUITE_LINKS, file, sep=",", row.names=FALSE, append=TRUE, qmethod="double"))
    })
  output$dlPooled <- downloadHandler(
    filename = function() "neon-response-atlas-count-across-sites.csv",
    content = function(file) {
      # Beside each tested link: the same count with the thin-sampling years left out.
      pl <- POOLED
      for (set in names(attr(CASCADE_META, "leave_out"))) {
        went <- voting <- under <- rep(NA_integer_, nrow(pl))
        for (x in CASCADE_META) {
          i <- which(pl$unit == x$unit & pl$display == "tested")
          lo <- x$leave_out[[set]]
          if (length(i) == 1L && !is.null(lo)) { went[i] <- lo$went; voting[i] <- lo$voting; under[i] <- lo$under_six }
        }
        pl[[paste0("went_without_", set)]] <- went
        pl[[paste0("voting_without_", set)]] <- voting
        pl[[paste0("under_six_without_", set)]] <- under
      }
      hdr <- c(
        "# NEON Cross-Product Response Atlas · the count across sites: one row per stated link (measure, kind of driver, direction, timing) and class.",
        "# One vote per site: did r go the stated way. went / sites_voting is the count. p_sign = exact one-sided sign test, only for a link with five or more voting sites; p_holm = corrected across the family_size links tested this way.",
        "# p_exploratory: the same sign test for rows stated with low confidence. EXPLORATORY ONLY: these rows enter no verdict across sites and the page does not print this p. Each site's own test still counts in the per-site tally.",
        "# went_detrended and domains_went are counts beside the verdict and carry no p. The went_without_ columns repeat the count with those response years left out (NEON sampled less in 2020 and 2021); a site left with under six year-pairs does not vote.",
        sprintf("# %s", PRIOR_TABLE_STATUS),
        R_NOT_COMPARABLE)
      writeLines(c(hdr, export_provenance(), ""), file)
      suppressWarnings(utils::write.table(pl, file, sep=",", row.names=FALSE, append=TRUE, qmethod="double"))
    })
  output$dlPriors <- downloadHandler(
    filename = function() sprintf("neon-suite-stated-drivers-%s.csv", CASCADE$meta$priors_version),
    content = function(file) {
      hdr <- c(sprintf("# NEON Explorer Suite · the table of stated drivers, version %s, as carried in the climate bundle this Atlas was built from.", CASCADE$meta$priors_version),
               "# tier = lead (expected main driver), second, or none (no weather driver is stated). A blank site means the row holds for every site in the setting.",
               sprintf("# %s", PRIOR_TABLE_STATUS))
      writeLines(c(hdr, export_provenance(), ""), file)
      suppressWarnings(utils::write.table(PRIORS, file, sep=",", row.names=FALSE, append=TRUE, qmethod="double"))
    })

  output$dlCodebook <- downloadHandler(
    filename = function() "neon-response-atlas-codebook.csv",
    content = function(file) {
      cb <- CODEBOOK
      hdr <- c("# NEON Cross-Product Response Atlas · data codebook (every emitted signal, its unit, NA-semantics, and n-gate).",
               "# Generated from the actual exported keep-vector, so it cannot drift from the columns the app emits.",
               "# na_meaning = the QC gate that produces an NA cell; n_gate = the per-signal coverage gate.",
               sprintf("# Source: NEON multi-product synthesis (%s), CC BY 4.0 (https://creativecommons.org/licenses/by/4.0/); weather from %s (%s); aggregated and derived by this app.",
                       paste(SOURCE_PRODUCTS$dpid, collapse = ", "), WEATHER_SOURCE$name, WEATHER_SOURCE$url))
      writeLines(c(hdr, export_provenance(), ""), file)
      suppressWarnings(utils::write.table(cb, file, sep=",", row.names=FALSE, append=TRUE, qmethod="double"))
    })

  # ---- CODEBOOK (the cheapest credibility win) ----
  output$codebook <- renderUI({
    rows <- lapply(seq_len(nrow(SIGNALS)), function(i){ s <- SIGNALS[i,]
      tags$tr(tags$td(tags$code(s$key)), tags$td(s$label),
        tags$td(span(class=paste0("sig-dot sig-", s$layer))), tags$td(s$layer),
        tags$td(class="st-unit", s$unit), tags$td(s$higher_is)) })
    tagList(
      tags$table(class="inspect-tbl codebook-tbl",
        tags$caption(class="visually-hidden", "NEON Cross-Product Response Atlas signal codebook"),
        tags$thead(tags$tr(tags$th(scope="col", "key"), tags$th(scope="col", "signal"),
          tags$th(scope="col", "Layer color"), tags$th(scope="col", "layer"),
          tags$th(scope="col", "unit"), tags$th(scope="col", "“more” ="))),
        tags$tbody(rows)),
      tags$ul(class="codebook-notes",
        tags$li(HTML(sprintf("<b>Weather windows</b> (<code>precip_*</code>, <code>temp_*</code>, <code>swe_max_mm</code>, <code>melt_doy</code>) are %s values at the site's coordinates, %d to %d: totals in mm, means in &deg;C. A window that starts in the previous calendar year (October to March, October to May) is keyed to the year it ENDS. <b>temp_preseason</b> is the mean over the month green-up usually falls in at the site and the two before it, so its months differ by site. Snow values are modelled.",
                             htmlEscape(WEATHER_SOURCE$name), WEATHER_SOURCE$years[1], WEATHER_SOURCE$years[2]))),
        tags$li(HTML("<b>greenup_doy</b> is a legacy key for a full-precision, DOY-anchored composition-adjusted timing index computed in the Atlas, not a pooled observed date. Left-censored earliest records are excluded; retained species need &ge;3 bounded individual midpoint estimates in &ge;3 years. The connected, species-centered/equal-species annual index needs &ge;2 recurrent species and therefore at least 6 contributors. <b>greenup_doy_additive</b> fits an unweighted species+year model over the same eligible cells as an alternate method; it is a sensitivity field, not a second timeline signal. Both are retrospective full-panel standardizations: a refresh can revise historical values when the eligible species&times;year panel changes. Censoring, exclusions, contributor/species support, reference, interval-width diagnostics, and snapshot hashes are exported.")),
        tags$li(HTML(MAMMAL_UI$codebook_note)),
        tags$li(HTML("<b>plant_richness</b> = mean species per 1 m&sup2; quadrat in the site's fixed survey bout, and <b>plant_intro_pct</b> = the introduced share of relative cover (canonical <code>I</code> only; ambiguous <code>NI</code> is unknown, not introduced), each the Plant Diversity app's own yearly number read from its feed; <code>plant_richness_effort</code> and <code>plant_intro_pct_effort</code> are quadrat-visits. In the monsoon desert the expected main driver for the plant rows follows the month of each site's survey, which the feed states. <b>fruiting_pct</b> is an opportunistic maximum across observed eligible months (&ge;5 individuals), not a fixed-season annual estimate. <code>fruiting_n_eligible_months</code> and <code>fruiting_peak_n_individuals</code> expose unequal observation opportunity.")),
        tags$li(HTML("<b>bird_index</b> = eligible non-flyover birds per valid six-minute count, counts with no detection included; <b>bird_richness</b> = species expected in the site's fixed number of valid counts, so compare years within a site only. <b>mosq_activity</b> = mosquitoes per 24 trap-hours over field-season night intervals; <b>mosq_richness</b> = species per the site's fixed number of trap intervals. <b>beetle_activity</b> = ground beetles caught per 100 trap-nights, every sampled plot-bout counted including those that caught none, traps left open more than 21 days left out; <b>beetle_richness</b> = species expected among 50 beetles named to species, so compare years within a site only. Each is the product app's own yearly number read from its feed, NA for a year the app marks thin (the value stays in the bundle's <code>annual_long</code> table).")),
        if (VEG_EVENT_SHAPED)
          tags$li(HTML("<b>Conditional woody structure</b> (per site, not annual) is the mean live basal area m&sup2;/ha over plots whose selected survey has a qualifying live stem. Each plot contributes its latest usable NEON survey, and its stems are divided by that survey's own sampled area. <code>veg_n_plots</code>, <code>veg_area_eligible_plots</code>, and <code>veg_record_plots</code> expose its denominator, and <code>veg_event_year_min</code> to <code>veg_event_year_max</code> give the survey years. The Atlas keeps the conditional estimand: plots whose selected survey has no qualifying live stem, including NEON-recorded absences, are left out rather than counted as zero; this is not a site-wide stock or productivity rate."))
        else
          tags$li(HTML("<b>Conditional woody structure</b> (per site, not annual) is the mean live basal area m&sup2;/ha among plots containing qualifying records. <code>veg_n_plots</code>, <code>veg_area_eligible_plots</code>, and <code>veg_record_plots</code> expose its denominator. Because the source cannot distinguish sampled-zero from unsampled plots, zero-stem and unobserved plots are not imputed; this is not a site-wide stock or productivity rate.")),
        tags$li(HTML("<b>Year-pair gates:</b> under 6 year-pairs no correlation is shown anywhere. With 6 or more a stated driver gets r, a shuffle-test p, a 95% interval and r with the trend removed. Supported needs an expected main driver, 10 or more year-pairs, p under 0.01, an interval clear of zero and the same direction with the trend removed.")),
        tags$li(HTML("<b>NA semantics:</b> a blank/NA cell is never a zero; it means the signal failed its documented coverage/composition gate that year (for example, too few recurrent green-up species, or no trapping effort). The downloadable codebook CSV documents every rule."))),
      div(class="codebook-dl",
        downloadButton("dlAnnual", tagList(bs_icon("filetype-csv"), " This site's annual data"), icon = NULL, class="btn-outline-dark btn-sm"),
        downloadButton("dlLinks",  tagList(bs_icon("filetype-csv"), " This site's stated links"), icon = NULL, class="btn-outline-dark btn-sm"),
        downloadButton("dlCodebook", tagList(bs_icon("filetype-csv"), " Codebook (every signal, unit, NA-rule)"), icon = NULL, class="btn-outline-dark btn-sm"),
        tags$span(class="codebook-dl-note", "(the all-sites CSVs are on the All sites tab)")))
  })

  # A site link (the browse list, the All sites table) selects that site and opens This site.
  observeEvent(input$goSite, {
    req(input$goSite)
    updateSelectInput(session, "site", selected = input$goSite)
    updateTabsetPanel(session, "tabs", selected = "site")
    focus_after_update(tab = "site")
  })

  # ---- All sites: a grid cell opens that measure at that site on One link ----
  observeEvent(input$sbCell, {
    parts <- strsplit(input$sbCell %||% "", "|", fixed = TRUE)[[1]]
    if (length(parts) != 2) return()
    if (!parts[1] %in% ALL_SITES || !parts[2] %in% CASCADE_RESPONSES$response) return()
    link_user_set(TRUE)
    updateSelectInput(session, "site", selected = parts[1])
    updateSelectInput(session, "linkPick", selected = parts[2])
    updateTabsetPanel(session, "tabs", selected = "link")
    focus_after_update(tab = "link")
  })
  observeEvent(input$help, showModal(modalDialog(easyClose = TRUE,
    title = tagList(bs_icon("question-circle"), " How to read this"),
    tags$ul(
      tags$li(tags$b("Pick a site."), " On This site, choose a NEON site from the list or browse them by name."),
      tags$li(tags$b("Read its climate setting."), " The first line says what kind of climate the site has. That setting, not the site's results, decides which weather is expected to matter for each yearly measure."),
      tags$li(tags$b("Read the rows."), " Each yearly measure has a weather driver stated in advance, or a stated reason why none is expected. Both are results."),
      tags$li(tags$b("Open one link."), " One link shows the years behind a row, one labelled dot per year. Under six year-pairs there is no correlation to read."),
      tags$li(tags$b("See all sites."), " All sites counts how often each stated link went the stated way, one vote per site.")),
    footer = modalButton("Got it"))))
}
