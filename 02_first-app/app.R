# 02_first-app/app.R ----------------------------------------------------------
# Purpose: A very small Shiny app. Pick a continent and a year; see how wealth
#          (GDP per person) relates to life expectancy in that slice of data.
# Inputs:  data/raw/gapminder.csv
# Outputs: none saved; the app shows an interactive page in your browser.
#
# How to run: open this file in RStudio and click "Run App" (top right of the
#             editor), or type in the Console:  shiny::runApp("02_first-app")
#
# Every Shiny app has the same three parts, marked below:
#   1. UI      - what the page looks like (inputs and outputs, and where they go)
#   2. Server  - the R code that turns inputs into outputs
#   3. shinyApp() - joins the two and starts the app
# -----------------------------------------------------------------------------


# 0. Setup --------------------------------------------------------------------
library(shiny)    # the app framework
library(bslib)    # modern page layouts (sidebars, cards)
library(dplyr)    # filtering data
library(ggplot2)  # charts
library(here)     # file paths that work on any computer

# Settings you may want to change live here, at the top, in one place
data_file    <- here("data", "raw", "gapminder.csv")
app_title    <- "Gapminder: Wealth and Health"
default_year <- 2007   # Gapminder data comes in 5 year increments: 
                        ## 1952, 1957 .... 2002, 2007


# Load data -------------------------------------------------------------------
# Read the data ONCE, when the app starts (not inside the server), so it is
# not re-read every time someone moves a slider.
gapminder <- read.csv(data_file)

continents <- sort(unique(gapminder$continent))
years      <- sort(unique(gapminder$year))


# 1. UI: what the user sees ---------------------------------------------------
# page_sidebar() gives a classic dashboard layout: controls on the left,
# results on the right.
ui <- page_sidebar(
  title = app_title,

  # Inputs go in the sidebar. Each input has an ID (the first argument);
  # the server reads its current value as input$<ID>.
  sidebar = sidebar(
    selectInput("continent", "Continent", choices = continents),
    sliderInput("year", "Year",
                min = min(years), max = max(years), value = default_year,
                step = 5, sep = "")   # sep = "" shows 2007, not 2,007
  ),

  # Outputs go in the main area. A card is a box with a header.
  # plotOutput("scatter") is an empty slot; the server fills it.
  card(
    card_header("Life expectancy vs. GDP per person"),
    plotOutput("scatter")
  )
)


# 2. Server: how inputs become outputs ----------------------------------------
server <- function(input, output, session) {

  # A "reactive" is a value that recalculates by itself whenever an input
  # it uses changes. Here: the rows for the chosen continent and year.
  filtered_data <- reactive({
    gapminder |>
      filter(continent == input$continent, year == input$year)
  })

  # renderPlot() fills the plotOutput("scatter") slot in the UI.
  # Because it calls filtered_data(), it redraws whenever that changes.
  output$scatter <- renderPlot({
    ggplot(filtered_data(), aes(x = gdpPercap, y = lifeExp)) +
      geom_point(size = 3, alpha = 0.7, color = "steelblue") +
      scale_x_log10(labels = scales::label_dollar(accuracy = 1)) +   # log scale: GDP varies hugely
      labs(x = "GDP per person (US$, log scale)", y = "Life expectancy (years)") +
      theme_minimal(base_size = 14)
  })
}


# 3. Run the app --------------------------------------------------------------
shinyApp(ui, server)
