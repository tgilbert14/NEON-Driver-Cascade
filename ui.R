# ===========================================================================
# NEON Cross-Product Response Atlas, ui.R
# Four tabs: This site, One link, All sites, About. The output and input ids
# below are the contract the server builds to.
# ===========================================================================
ui <- bslib::page_fillable(
  theme = app_theme, title = "NEON Cross-Product Response Atlas", lang = "en",
  tags$head(
    tags$link(rel = "icon", href = "data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 16 16'%3E%3Crect width='16' height='16' rx='3' fill='%230f6a5b'/%3E%3Cpath d='M3 11 6.5 6.5 9 9l4-5' fill='none' stroke='%23fff' stroke-width='1.8' stroke-linecap='round' stroke-linejoin='round'/%3E%3C/svg%3E"),
    tags$link(rel = "stylesheet", href = asset_url("styles.css")),
    tags$link(rel = "stylesheet", href = asset_url("cascade.css")),
    tags$script(src = asset_url("cascade.js"), defer = NA),
    # the suite's shared dialog block (identical in every NEON app): focus goes back to
    # the control that opened a dialog when it closes
    tags$script(src = asset_url("dialog-focus.js"), defer = NA)
  ),
  useShinyjs(),
  tags$a(class = "skip-link", href = "#mainContent", "Skip to main content"),

  # ---- persistent top bar ---------------------------------------------------
  tags$header(
    class = "top-bar",
    div(
      class = "top-bar-brand",
      tags$span(class = "tb-mark", `aria-hidden` = "true", "\U0001F517"),
      tags$h1(class = "tb-title", "NEON Cross-Product Response Atlas")
    ),
    div(
      class = "top-bar-actions",
      actionButton("help", tagList(bs_icon("question-circle"), tags$span(class = "tb-action-label", "How to read this")),
        `aria-label` = "How to read this: a guide to the NEON Cross-Product Response Atlas",
        class = "btn-outline-dark btn-sm tb-help"
      ),
      downloadButton("dlReport", tagList(bs_icon("file-earmark-arrow-down"), tags$span(class = "tb-action-label", "Site report (.csv)")),
        icon = NULL, `aria-label` = "Site report (.csv) for the selected site",
        class = "btn-outline-dark btn-sm tb-report"
      ),
      downloadButton("dlReportPdf", tagList(bs_icon("file-earmark-pdf"), tags$span(class = "tb-action-label", "Site report (.pdf)")),
        icon = NULL, `aria-label` = "Site report (.pdf) for the selected site",
        class = "btn-outline-dark btn-sm tb-report"
      ),
      div(
        class = "tb-theme",
        tags$span(class = "tb-theme-lab", `aria-hidden` = "true", bs_icon("circle-half")),
        input_dark_mode(id = "colorMode", mode = "light")
      )
    )
  ),
  tags$main(
    class = "app-main", id = "mainContent", tabindex = "-1",
    # The hero: site name, its years, the climate setting line, three tiles.
    uiOutput("heroStats"),
    div(class = "visually-hidden", role = "status", `aria-live` = "polite", `aria-atomic` = "true",
        textOutput("siteStatus", inline = TRUE)),
    div(
      class = "main-tabs-wrap",
      navset_card_tab(
        id = "tabs",

        # ================================================================
        # Tab 1: This site
        # ================================================================
        nav_panel(
          title = tagList(bs_icon("pin-map-fill"), " This site"), value = "site",
          scope_chip("scopeSite"),
          div(
            id = "sitePanel", class = "select-panel",
            div(
              class = "sp-row",
              div(
                class = "sp-field",
                selectInput("site",
                  label = tagList(bs_icon("pin-map-fill"), " Site"),
                  choices = cascade_site_choices(), selected = DEFAULT_SITE, width = "100%"
                )
              )
            ),
            uiOutput("siteBio"),
            uiOutput("dataThrough"),
            local({
              ord <- neon_sites[order(neon_sites$name), ]
              lay <- SITE_LAYERS[ord$site]
              lay[is.na(lay)] <- 0L
              tags$details(
                class = "picker-list",
                tags$summary(
                  class = "picker-list-summary",
                  tags$span(
                    class = "pls-label", bs_icon("list-ul"),
                    tagList(" Browse all ", nrow(ord), " sites by name")
                  ),
                  tags$span(class = "pls-chevron", bs_icon("chevron-down"))
                ),
                div(
                  class = "picker-list-grid",
                  lapply(seq_len(nrow(ord)), function(i) {
                    tags$a(
                      class = "picker-list-link", href = "#",
                      `data-cascade-action` = "select-site", `data-site` = ord$site[i],
                      tags$b(ord$site[i]), sprintf(" · %s ", ord$name[i]),
                      tags$span(class = "pll-meta", sprintf("%s · %d layer%s", ord$state[i], lay[i], if (lay[i] == 1) "" else "s"))
                    )
                  })
                )
              )
            })
          ),
          # The site's first screen: its climate setting, then one row per yearly
          # measure with the weather driver stated for it, or the reason none is.
          card(
            card_head("cloud-sun", "The weather expected to matter here, and what the record shows"),
            uiOutput("siteSummary"),
            uiOutput("measuresTable")
          ),
          # The layered timeline follows the table.
          card(
            full_screen = TRUE,
            card_head("bar-chart-steps", "Weather and living records, year by year"),
            # the keyboard picker sits before the chart, so the card it opens (drawn in
            # the chart) is the next stop in the tab order after it; focus stays on the
            # picker and the card is read out from the live region below it, which sits
            # outside the picker's output (Shiny makes each output a live region too)
            uiOutput("ladderPicker"),
            div(id = "ladderPickLive", class = "visually-hidden", role = "status",
                `aria-live` = "polite", `aria-atomic` = "true"),
            spin(plotlyOutput("ladderPlot", height = "560px")),
            uiOutput("ladderLines")
          ),
          # What is measured here: the signal table and the woody-structure line.
          tags$details(
            class = "picker-list measured-fold",
            tags$summary(
              class = "picker-list-summary",
              tags$span(class = "pls-label", bs_icon("list-check"), " What is measured here"),
              tags$span(class = "pls-chevron", bs_icon("chevron-down"))
            ),
            div(
              class = "measured-body",
              uiOutput("signalTable"),
              div(class = "standing-stock-status", role = "status",
                  `aria-live` = "polite", `aria-atomic` = "true",
                  uiOutput("standingStock"))
            )
          )
        ),

        # ================================================================
        # Tab 2: One link
        # ================================================================
        nav_panel(
          title = tagList(bs_icon("bullseye"), " One link"), value = "link",
          scope_chip("scopeLink"),
          div(class = "select-panel",
            selectInput("linkPick", label = tagList(bs_icon("list-check"), " Measure"),
              choices = stats::setNames(CASCADE_RESPONSES$response, CASCADE_RESPONSES$measure),
              selected = CASCADE_RESPONSES$response[1], selectize = FALSE, width = "100%")),
          # The card: climate setting, the driver stated for it, how far the record goes.
          uiOutput("linkCard"),
          conditionalPanel(
            "output.linkHasPairs",
            card(
              full_screen = TRUE,
              card_head("graph-up", "The years behind it, one dot per year"),
              uiOutput("linkScatterHeader"),
              spin(plotlyOutput("linkScatter", height = "380px")),
              uiOutput("linkContext"),
              uiOutput("scatterYearPicker"),
              uiOutput("scatterDetail")
            )
          ),
          conditionalPanel(
            "output.linkHasSecond",
            card(
              card_head("list-ul", "Every driver stated for this measure here"),
              uiOutput("linkDrivers")
            )
          ),
          uiOutput("linkNotes")
        ),

        # ================================================================
        # Tab 3: All sites
        # ================================================================
        nav_panel(
          title = tagList(bs_icon("grid-3x3-gap-fill"), " All sites"), value = "sites",
          div(class = "scope-row", tags$span(class = "scope-chip scope-all", bs_icon("globe-americas"),
            sprintf(" All %d sites", length(ALL_SITES)))),
          card(
            card_head("clipboard-data", "What the stated links show across NEON",
              downloadButton("dlPooled", tagList(bs_icon("filetype-csv"), " Counts CSV"), icon = NULL,
                class = "btn-outline-dark btn-sm ms-auto")),
            uiOutput("networkPanel")
          ),
          card(
            full_screen = TRUE,
            card_head("grid-3x3-gap", "Every site, every measure",
              downloadButton("dlSuite", tagList(bs_icon("filetype-csv"), " CSV"), icon = NULL, class = "btn-outline-dark btn-sm ms-auto")),
            div(
              class = "sb-sortbar",
              tags$label(class = "sb-sort-lab", `for` = "sbSort", bs_icon("sort-down"), " Order sites by"),
              selectInput("sbSort", NULL, width = "230px", selectize = FALSE,
                choices = c(
                  "Climate setting, then site" = "default",
                  "Site code (A to Z)"         = "abc"
                ), selected = "default")
            ),
            div(class = "sb-scroll", role = "region", tabindex = "0",
                `aria-label` = "Site by measure table", uiOutput("scoreboard"))
          ),
          # The aquatic products at NEON's aquatic sites: context only, never
          # paired with a land site and never counted across sites.
          card(
            card_head("droplet-half", "Aquatic sites, shown as context"),
            p(class = "aq-intro", "Water chemistry and aquatic invertebrates are measured at NEON's aquatic sites. Their site codes differ from the land sites above, so these cards are never paired with a land site and never counted across sites. Each card is the one the product app shows: the climate setting, the driver stated for it, and what the app's own test reads."),
            div(class = "select-panel aq-pick",
              selectInput("aqSite", label = tagList(bs_icon("water"), " Aquatic site"),
                choices = aquatic_site_choices(), selected = AQUATIC_DEFAULT_SITE,
                selectize = FALSE, width = "100%")),
            uiOutput("aquaticPanel")
          )
        ),

        # ================================================================
        # Tab 4: About
        # ================================================================
        nav_panel(
          title = tagList(bs_icon("info-circle"), " About"), value = "about",
          tags$h2(class = "visually-hidden", "About the NEON Cross-Product Response Atlas"),
          card(
            card_head("clipboard-check", "Data checks for this site"),
            scope_chip("scopeQc"),
            uiOutput("qcFlags")
          ),
          uiOutput("aboutPanel")
        )
      )
    )
  ),
  tags$footer(
    class = "ddl-footer",
    div(tags$a(
      class = "custom-cta", href = "mailto:desertdatalabs@gmail.com?subject=NEON%20Response%20Atlas",
      span(class = "hand", "\U0001F44B"), "Questions or feedback? Get in touch with Desert Data Labs."
    )),
    p(
      style = "margin-top:12px", HTML("Built by <strong>Desert Data Labs</strong> · Tucson, AZ · "),
      tags$a(href = "mailto:desertdatalabs@gmail.com?subject=NEON%20Response%20Atlas", "desertdatalabs@gmail.com")
    ),
    suite_footer_row(),
    p(class = "ddl-foot-src", sprintf("Built from NEON DP1.10072.001 (small mammals), DP1.10003.001 (birds), DP1.10058.001 (plants), DP1.10098.001 (veg structure), DP1.10055.001 (phenology), DP1.10043.001 (mosquitoes), DP1.10022.001 (ground beetles), DP1.20093.001 (water chemistry) and DP1.20120.001 (aquatic invertebrates), with weather from %s (doi:%s). Not affiliated with NEON, Battelle, or the NSF.",
      WEATHER_SOURCE$name, sub("^https?://(dx\\.)?doi\\.org/", "", WEATHER_SOURCE$url)))
  )
)
