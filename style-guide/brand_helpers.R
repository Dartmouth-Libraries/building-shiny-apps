# brand_helpers.R --------------------------------------------------------------
# Purpose: Make charts match the style guide. Shiny styles the page from
#          _brand.yml on its own, but charts need a little help; these
#          functions read the same file so you never type a color twice.
# Inputs:  style-guide/_brand.yml
# Outputs: functions you can use in any app or script:
#            brand_color()   - one color by name ("primary", "forest", ...)
#            brand_palette() - chart colors, matched to your categories
#            theme_brand()   - a ggplot2 theme using the brand colors
#            brand_plotly()  - applies brand fonts/colors to a plotly chart
#
# Use it with:  source(here::here("style-guide", "brand_helpers.R"))
# -----------------------------------------------------------------------------

library(ggplot2)

brand_file <- here::here("style-guide", "_brand.yml")

#' Read the style guide file
#'
#' @param path Path to a brand.yml file. Defaults to style-guide/_brand.yml.
#' @return A nested list of everything in the file. Color roles that point to
#'   palette names (like `primary: forest`) are already turned into hex codes,
#'   and dashes in names become underscores (`chart-1` becomes `chart_1`).
read_brand <- function(path = brand_file) {
  brand.yml::read_brand_yml(path)
}

#' Look up one color from the style guide
#'
#' Works with role names ("primary", "foreground") and palette names ("forest").
#'
#' @param name Name of the color.
#' @param brand The style guide, as returned by read_brand().
#' @return A hex color code such as "#00693E".
brand_color <- function(name, brand = read_brand()) {
  name <- gsub("-", "_", name)  # accept "chart-1" (as in the file) or "chart_1"
  value <- brand$color[[name]] %||% brand$color$palette[[name]]
  if (is.null(value)) stop("No color called '", name, "' in _brand.yml")
  value
}

#' Chart colors, one per category
#'
#' Pairs each category with a chart color (chart-1, chart-2, ...) in order.
#' Pass ALL possible categories, not just the ones currently shown, so a
#' category keeps the same color when filters hide others.
#'
#' @param levels Category names, e.g. unique(data$continent).
#' @param brand The style guide, as returned by read_brand().
#' @return A named vector of hex colors, ready for scale_color_manual(values = ...).
brand_palette <- function(levels, brand = read_brand()) {
  palette <- brand$color$palette
  chart_colors <- unlist(palette[grepl("^chart[-_]", names(palette))])
  if (length(levels) > length(chart_colors)) {
    stop(length(levels), " categories but only ", length(chart_colors),
         " chart colors in _brand.yml. Add more chart-N colors or group small categories into 'Other'.")
  }
  setNames(unname(chart_colors[seq_along(levels)]), levels)
}

#' A ggplot2 theme that matches the style guide
#'
#' A clean, minimal theme: light gridlines, brand text color, bold titles.
#'
#' @param base_size Base font size in points.
#' @param brand The style guide, as returned by read_brand().
#' @return A ggplot2 theme, added to a plot with `+ theme_brand()`.
theme_brand <- function(base_size = 14, brand = read_brand()) {
  text_color <- brand_color("foreground", brand)
  theme_minimal(base_size = base_size) +
    theme(
      text = element_text(color = text_color),
      axis.text = element_text(color = text_color),
      plot.title = element_text(face = "bold", color = text_color),
      panel.grid.minor = element_blank(),
      panel.grid.major = element_line(color = "#E3E6E8", linewidth = 0.4),
      legend.position = "top"
    )
}

#' Apply style-guide fonts and colors to a plotly chart
#'
#' ggplotly() keeps the ggplot colors but not the web fonts, so this sets the
#' font and the hover-box style directly.
#'
#' @param p A plotly chart (e.g. the result of ggplotly()).
#' @param brand The style guide, as returned by read_brand().
#' @return The same chart with brand fonts and hover styling.
brand_plotly <- function(p, brand = read_brand()) {
  font_family <- brand$typography$base$family
  text_color <- brand_color("foreground", brand)
  plotly::layout(
    p,
    font = list(family = font_family, color = text_color),
    hoverlabel = list(font = list(family = font_family), bgcolor = "white"),
    paper_bgcolor = "rgba(0,0,0,0)",
    plot_bgcolor = "rgba(0,0,0,0)"
  )
}
