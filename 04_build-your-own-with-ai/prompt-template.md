# Prompt template: build a Shiny dashboard

Copy everything below the line into your AI assistant. Replace each `[BRACKETED]` part. Delete any line that doesn't apply.

Also **attach these files** (or paste their contents below the prompt) so the AI copies the patterns and style:

- `03_advanced-dashboard/app.R`
- `03_advanced-dashboard/R/plots.R`
- `style-guide/_brand.yml`
- `style-guide/brand_helpers.R`

---

I'm building an interactive dashboard in R with Shiny. I know some R (dplyr, ggplot2) but I'm new to Shiny. Please write the app for me and explain it in plain language.

## My data

- File: `[data/raw/my_data.csv]`
- Each row is one `[e.g. book checkout / survey response / county per year]`.
- Here is the output of `dplyr::glimpse()` on my data:

```
[PASTE glimpse() OUTPUT HERE]
```

- Notes on the columns: `[e.g. "status" has values Open/Closed; "date" is YYYY-MM-DD; "cost" has missing values coded as NA]`

## Audience and purpose

- Who will use it: `[e.g. library department heads, not R users]`
- The questions it should answer:
  1. `[e.g. How have checkouts changed over time?]`
  2. `[e.g. Which branches are busiest?]`
  3. `[optional third question]`

## What I want on the page

- Filters in a sidebar: `[e.g. branch (multi-select), date range]`
- Headline numbers (value boxes): `[e.g. total checkouts, % change from last year]`
- Charts: `[e.g. line chart of checkouts per month; bar chart by branch]`
- Interactivity: `[e.g. hover tooltips; click a bar to filter the line chart]`
- A Data tab with a searchable table and a CSV download button: `[yes/no]`

## How to build it

- Follow the structure and patterns of the attached `app.R` and `R/plots.R`: settings at the top, `bslib::page_sidebar()`, one shared `reactive()` for filtered data, chart functions in `R/plots.R`.
- Apply the attached style guide: `bs_theme(brand = here("style-guide", "_brand.yml"))`, `theme_brand()` on ggplots, `brand_palette()` for category colors, `brand_plotly()` on plotly charts.
- Use packages I already have: shiny, bslib, dplyr, ggplot2, plotly, DT, here. Ask before adding any other package.
- Use `here::here()` for file paths. Read the data once, outside the server.
- Handle missing values by `[e.g. dropping rows with NA in the chart columns / showing them as "Unknown"]`. Tell me how many rows this affects.
- Add short comments explaining *why* each part exists, written for a beginner.

## What to give me back

1. The complete files (`app.R` and `R/plots.R`), ready to save and run.
2. A short list of where each feature lives in the code.
3. Any assumptions you made about my data, so I can check them.

If anything about my data or goals is unclear, ask me before writing code.
