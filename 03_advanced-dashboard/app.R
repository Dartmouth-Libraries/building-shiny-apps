# 03_advanced-dashboard/app.R -------------------------------------------------
# Purpose: A fuller dashboard showing common interactive techniques:
#            A. Filters + an animated year slider that drive every output
#            B. Value boxes (headline numbers) that update with the filters
#            C. Linked charts: click a bubble to add that country to a trend chart
#            D. Tabs, with a searchable table and a CSV download button
#          Colors and fonts come from the style guide (style-guide/_brand.yml).
# Inputs:  data/raw/gapminder.csv, style-guide/_brand.yml
# Outputs: none saved, except the CSV a user downloads from the Data tab.
#
# How to run: open this file and click "Run App", or in the Console:
#             shiny::runApp("03_advanced-dashboard")
# Chart functions live in R/plots.R (Shiny loads that folder automatically).
# -----------------------------------------------------------------------------


# 0. Setup --------------------------------------------------------------------
library(shiny)
library(bslib)
library(dplyr)
library(ggplot2)
library(plotly)   # interactive charts (hover, click)
library(DT)       # interactive tables (search, sort, pages)
library(here)

source(here("style-guide", "brand_helpers.R"))  # theme_brand(), brand_palette(), ...

# Settings you may want to change
data_file         <- here("data", "raw", "gapminder.csv")
app_title         <- "Gapminder Explorer"
default_year      <- 2007
default_countries <- c("China", "India", "United States")


# Load data -------------------------------------------------------------------
gapminder <- read.csv(data_file)

continents <- sort(unique(gapminder$continent))
years      <- sort(unique(gapminder$year))

# One fixed color per continent. Built from ALL continents so a continent keeps
# its color even when filters hide the others.
continent_colors <- brand_palette(continents)


# 1. UI -----------------------------------------------------------------------
ui <- page_sidebar(
  title = app_title,
  theme = bs_theme(brand = here("style-guide", "_brand.yml")),

  # A. Filters ----
  sidebar = sidebar(
    width = 300,
    checkboxGroupInput("continents", "Continents",
                       choices = continents, selected = continents),
    sliderInput("year", "Year",
                min = min(years), max = max(years), value = default_year,
                step = 5, sep = "",
                animate = animationOptions(interval = 1200)),  # adds a play button
    selectizeInput("countries", "Countries to compare",
                   choices = sort(unique(gapminder$country)),
                   selected = default_countries, multiple = TRUE),
    helpText("Tip: click a bubble to add or remove a country.")
  ),

  # B. Value boxes ----
  layout_column_wrap(
    width = 1/4, fill = FALSE,
    value_box("Countries shown",          textOutput("kpi_countries")),
    value_box("Average life expectancy",  textOutput("kpi_life")),
    value_box("Median GDP per person",    textOutput("kpi_gdp")),
    value_box("Total population",         textOutput("kpi_pop"))
  ),

  # D. Tabs ----
  navset_card_tab(
    nav_panel(
      "Explore",
      # C. Linked charts: the bubble chart (left) drives the trend chart (right)
      layout_columns(
        col_widths = c(7, 5),
        card(full_screen = TRUE,
             card_header(textOutput("bubble_title")),
             plotlyOutput("bubbles")),
        card(full_screen = TRUE,
             card_header("Life expectancy over time"),
             plotlyOutput("trends"))
      )
    ),
    nav_panel(
      "Data",
      downloadButton("download", "Download CSV", class = "btn-sm mb-2 align-self-start"),
      DTOutput("table")
    )
  )
)


# 2. Server -------------------------------------------------------------------
server <- function(input, output, session) {

  # A. One shared filtered dataset. Every output below uses it, so the
  #    filtering happens once per change instead of once per output.
  year_data <- reactive({
    # req() pauses outputs (instead of erroring) while no continent is ticked
    req(input$continents)
    gapminder |> filter(continent %in% input$continents, year == input$year)
  })

  # Keep the country list in step with the continent filter
  observeEvent(input$continents, {
    available <- sort(unique(gapminder$country[gapminder$continent %in% input$continents]))
    updateSelectizeInput(session, "countries", choices = available,
                         selected = intersect(input$countries, available))
  }, ignoreInit = TRUE)

  # B. Value boxes
  kpis <- reactive(summarise_kpis(year_data()))
  output$kpi_countries <- renderText(kpis()$n_countries)
  output$kpi_life      <- renderText(paste(round(kpis()$mean_life, 1), "years"))
  output$kpi_gdp       <- renderText(scales::label_dollar()(round(kpis()$median_gdp)))
  output$kpi_pop       <- renderText(scales::label_number(scale_cut = scales::cut_short_scale(),
                                                          accuracy = 0.1)(kpis()$total_pop))

  # C. Linked charts
  output$bubble_title <- renderText(paste("Wealth and health in", input$year))

  output$bubbles <- renderPlotly({
    plot_bubbles(year_data(), continent_colors, selected = input$countries,
                 x_limits = range(gapminder$gdpPercap),
                 y_limits = range(gapminder$lifeExp))
  })

  # When a bubble is clicked, add that country to the selection
  # (or remove it if it was already selected). Updating the input
  # then redraws the trend chart automatically.
  observeEvent(event_data("plotly_click", source = "bubble"), {
    clicked <- event_data("plotly_click", source = "bubble")$customdata
    new_selection <- if (clicked %in% input$countries) {
      setdiff(input$countries, clicked)
    } else {
      c(input$countries, clicked)
    }
    updateSelectizeInput(session, "countries", selected = new_selection)
  })

  output$trends <- renderPlotly({
    validate(need(input$countries, "Click a bubble or pick countries in the sidebar."))
    trend_data <- gapminder |> filter(country %in% input$countries)
    plot_trends(trend_data, continent_colors, current_year = input$year)
  })

  # D. Data table and download
  output$table <- renderDT({
    datatable(
      year_data() |> arrange(country),
      rownames = FALSE,
      colnames = c("Country", "Continent", "Year", "Life expectancy",
                   "Population", "GDP per person"),
      options = list(pageLength = 15)
    ) |>
      formatRound("lifeExp", 1) |>
      formatCurrency("gdpPercap", digits = 0) |>
      formatRound("pop", 0)
  })

  output$download <- downloadHandler(
    filename = function() paste0("gapminder_", input$year, ".csv"),
    content  = function(file) write.csv(year_data(), file, row.names = FALSE)
  )
}


# 3. Run the app --------------------------------------------------------------
shinyApp(ui, server)
