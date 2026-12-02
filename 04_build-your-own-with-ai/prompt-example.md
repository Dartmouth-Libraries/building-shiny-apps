# Prompt example: the template, filled in

This is `prompt-template.md` filled in for the Gapminder data, written as if we were starting from scratch. Compare it with the template to see how much detail is "enough". Attach the four reference files listed in the template along with it.

---

I'm building an interactive dashboard in R with Shiny. I know some R (dplyr, ggplot2) but I'm new to Shiny. Please write the app for me and explain it in plain language.

## My data

- File: `data/raw/gapminder.csv`
- Each row is one country in one year (every 5 years, 1952–2007).
- Here is the output of `dplyr::glimpse()` on my data:

```
Rows: 1,704
Columns: 6
$ country   <chr> "Afghanistan", "Afghanistan", "Afghanistan", …
$ continent <chr> "Asia", "Asia", "Asia", "Asia", "Asia", …
$ year      <int> 1952, 1957, 1962, 1967, 1972, 1977, 1982, …
$ lifeExp   <dbl> 28.801, 30.332, 31.997, 34.020, 36.088, …
$ pop       <int> 8425333, 9240934, 10267083, 11537966, …
$ gdpPercap <dbl> 779.4453, 820.8530, 853.1007, 836.1971, …
```

- Notes on the columns: `lifeExp` is life expectancy at birth in years; `gdpPercap` is GDP per person in inflation-adjusted US dollars; there are no missing values.

## Audience and purpose

- Who will use it: undergraduates in an intro global health course, not R users.
- The questions it should answer:
  1. How are a country's wealth and health related, and how has that changed over time?
  2. How does a chosen country compare with others over the whole period?

## What I want on the page

- Filters in a sidebar: continents (checkboxes, all ticked to start), year (slider with a play button), countries to compare (multi-select).
- Headline numbers (value boxes): number of countries shown, average life expectancy, median GDP per person, total population.
- Charts: a bubble chart of GDP per person (log scale) vs. life expectancy, bubble size = population, color = continent; a line chart of life expectancy over time for the selected countries.
- Interactivity: hover tooltips on both charts; clicking a bubble adds/removes that country from the line chart.
- A Data tab with a searchable table and a CSV download button: yes.

## How to build it

- Follow the structure and patterns of the attached `app.R` and `R/plots.R`: settings at the top, `bslib::page_sidebar()`, one shared `reactive()` for filtered data, chart functions in `R/plots.R`.
- Apply the attached style guide: `bs_theme(brand = here("style-guide", "_brand.yml"))`, `theme_brand()` on ggplots, `brand_palette()` for category colors, `brand_plotly()` on plotly charts.
- Use packages I already have: shiny, bslib, dplyr, ggplot2, plotly, DT, here. Ask before adding any other package.
- Use `here::here()` for file paths. Read the data once, outside the server.
- There are no missing values, but please add a check that stops with a clear message if any appear.
- Add short comments explaining *why* each part exists, written for a beginner.

## What to give me back

1. The complete files (`app.R` and `R/plots.R`), ready to save and run.
2. A short list of where each feature lives in the code.
3. Any assumptions you made about my data, so I can check them.

If anything about my data or goals is unclear, ask me before writing code.
