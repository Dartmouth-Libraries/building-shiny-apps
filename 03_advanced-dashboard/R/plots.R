# plots.R ----------------------------------------------------------------------
# Purpose: Chart and summary functions for the advanced dashboard. Keeping them
#          here keeps app.R short and lets you test a chart outside the app,
#          e.g. plot_bubbles(gapminder[gapminder$year == 2007, ], ...).
# Inputs:  data frames passed in by app.R
# Outputs: plotly charts and a list of summary numbers
#
# Shiny loads every file in an app's R/ folder automatically before app.R,
# so app.R can use these functions without calling source().
# -----------------------------------------------------------------------------

#' Headline numbers for the value boxes
#'
#' @param data Gapminder rows for one year (already filtered).
#' @return A list with n_countries, mean_life, median_gdp and total_pop.
summarise_kpis <- function(data) {
  list(
    n_countries = n_distinct(data$country),
    mean_life   = mean(data$lifeExp),
    median_gdp  = median(data$gdpPercap),
    total_pop   = sum(as.numeric(data$pop))  # as.numeric avoids integer overflow
  )
}

#' Bubble chart: wealth vs. health, one bubble per country
#'
#' Bubble size = population, color = continent. Selected countries get a
#' dark outline so they stand out. Clicking a bubble sends the country name
#' back to the app (see the click handler in app.R).
#'
#' @param data Gapminder rows for one year.
#' @param colors Named vector of continent colors, from brand_palette().
#' @param selected Character vector of selected country names.
#' @param x_limits,y_limits Fixed axis ranges. Keeping the axes the same for
#'   every year means that, when the year slider plays, the bubbles move
#'   instead of the axes jumping around.
#' @return A plotly chart.
plot_bubbles <- function(data, colors, selected = character(0),
                         x_limits = NULL, y_limits = NULL) {
  data <- data |>
    mutate(
      is_selected = country %in% selected,
      tooltip = paste0(
        "<b>", country, "</b> (", continent, ")",
        "<br>Life expectancy: ", round(lifeExp, 1), " years",
        "<br>GDP per person: ", scales::label_dollar()(round(gdpPercap)),
        "<br>Population: ", scales::label_comma()(pop)
      )
    ) |>
    arrange(desc(pop))  # draw big bubbles first so small ones stay on top

  p <- ggplot(data, aes(gdpPercap, lifeExp, size = pop, fill = continent,
                        text = tooltip, customdata = country)) +
    # white outline = a thin gap between overlapping bubbles
    geom_point(shape = 21, color = "white", stroke = 0.4, alpha = 0.8) +
    # selected countries: redraw on top with a dark outline
    geom_point(data = filter(data, is_selected), shape = 21,
               color = brand_color("foreground"), stroke = 1.2) +
    scale_x_log10(limits = x_limits, breaks = c(500, 2000, 10000, 50000),
                  labels = scales::label_dollar(accuracy = 1)) +
    scale_y_continuous(limits = y_limits) +
    scale_size_area(max_size = 18, guide = "none") +
    scale_fill_manual(values = colors, drop = FALSE) +
    labs(x = "GDP per person (US$, log scale)", y = "Life expectancy (years)",
         fill = NULL) +
    theme_brand()

  ggplotly(p, tooltip = "text", source = "bubble") |>
    brand_plotly() |>
    # itemsizing = "constant": legend dots all the same size, whatever the population
    layout(legend = list(orientation = "h", y = 1.1, itemsizing = "constant")) |>
    event_register("plotly_click") |>
    config(displayModeBar = FALSE)
}

#' Trend lines for the selected countries
#'
#' Shows the whole 1952-2007 history so you can see how the selected countries
#' got to where they are. A dashed line marks the year chosen on the slider.
#'
#' @param data All Gapminder rows for the selected countries (all years).
#' @param colors Named vector of continent colors, from brand_palette().
#' @param current_year The year selected on the slider.
#' @return A plotly chart.
plot_trends <- function(data, colors, current_year) {
  # Label each line at its last point instead of relying on the legend alone
  end_labels <- data |> filter(year == max(year))

  p <- ggplot(data, aes(year, lifeExp, color = continent, group = country,
                        text = paste0("<b>", country, "</b><br>", year, ": ",
                                      round(lifeExp, 1), " years"))) +
    geom_vline(xintercept = current_year, linetype = "dashed", color = "grey60") +
    geom_line(linewidth = 0.8) +
    geom_point(size = 1.5) +
    # labels in the text color (not the line color) so they stay readable
    geom_text(data = end_labels, aes(label = country), hjust = 0, nudge_x = 1.5,
              size = 3.5, color = brand_color("foreground"), show.legend = FALSE) +
    scale_color_manual(values = colors, drop = FALSE) +
    scale_x_continuous(breaks = seq(1960, 2000, 20),
                       expand = expansion(mult = c(0.02, 0.35))) +  # room for labels
    labs(x = NULL, y = "Life expectancy (years)", color = NULL) +
    theme_brand()

  ggplotly(p, tooltip = "text") |>
    brand_plotly() |>
    layout(showlegend = FALSE) |>
    config(displayModeBar = FALSE)
}
