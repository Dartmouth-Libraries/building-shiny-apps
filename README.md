# Visualization Dashboards with R Shiny

A short, step-by-step tutorial for R users who want to build **interactive, good-looking dashboards** with [Shiny](https://shiny.posit.co/r/), and who want to use **AI coding assistants** to build one quickly from their own data.

## 1. What this tutorial does, and why

Dashboards let people explore data themselves: pick a category, move a slider, click a chart, and see the answer update. Shiny builds them in R, so you don't need web development skills.

This tutorial gives you:

- a short **intro** to dashboards and to how Shiny works (slides)
- a **small app** to run and modify, with step-by-step exercises
- a **fuller dashboard** showing reusable interactive techniques
- a **style guide**: one file that controls the colors and fonts of every app
- a **prompt template** for getting good results from an AI assistant with your own data

### Learning objectives

After completing the tutorial you will be able to:

1. Explain when a dashboard is useful and what makes one effective.
2. Describe the parts of a Shiny app (UI, server, reactivity) and modify a simple app.
3. Use common interactive techniques: shared filters, value boxes, linked charts, tabs, tables and downloads.
4. Restyle a dashboard by editing a single style-guide file.
5. Write an effective prompt to build a dashboard from your own data with AI, and check the result.

**Level:** Beginner–intermediate · **Time:** about 3 hours, plus time with your own data
**You need:** basic R (reading a CSV, `dplyr::filter()`, a simple `ggplot()`), R 4.4 or later, and RStudio.

## 2. One-time setup

Full instructions with troubleshooting: [`setup/setup.qmd`](setup/setup.qmd).

1. Install [R](https://cran.r-project.org/) and [RStudio Desktop](https://posit.co/download/rstudio-desktop/).
2. Download this repository (green **Code** button → **Download ZIP**, then unzip) or clone it with git.
3. Double-click `building-shiny-apps.Rproj` to open the project in RStudio.
4. In the RStudio **Console**, install the exact package versions this tutorial uses:

   ```r
   install.packages("renv")   # only if renv is not installed yet
   renv::restore()
   ```

5. Check that everything works:

   ```r
   source("setup/scripts/00_setup.R")
   ```

## 3. The steps, in order

The easiest way to follow along is the tutorial website. Build it once from the project folder (**PowerShell** or **Git Bash**, or the RStudio **Terminal** tab):

```
quarto render
```

Then open `_site/index.html` in your browser. Or read the `.qmd` files directly in RStudio. All R commands below go in the RStudio **Console**.

| Step | Read | Run |
|---|---|---|
| 0. Setup | `setup/setup.qmd` | `source("setup/scripts/00_setup.R")` |
| 1. Intro to dashboards and Shiny | `01_intro/01_intro-slides.qmd` | — |
| 2. Your first Shiny app | `02_first-app/02_first-app-guide.qmd` | `shiny::runApp("02_first-app")` |
| 3. A more advanced dashboard | `03_advanced-dashboard/03_advanced-dashboard-guide.qmd` | `shiny::runApp("03_advanced-dashboard")` |
| 4. Customize the style guide | `style-guide/style-guide.qmd` | edit `style-guide/_brand.yml`, then re-run step 3 |
| 5. Build your own with AI | `04_build-your-own-with-ai/04_prompting-guide.qmd` | your own app |

You can also open any `app.R` file and click **Run App** at the top right of the editor.

## 4. What each step reads and writes

| File or step | Reads | Writes |
|---|---|---|
| `data/00_get-data.R` (already run; optional) | `gapminder` R package | `data/raw/gapminder.csv` |
| `02_first-app/app.R` | `data/raw/gapminder.csv` | nothing |
| `03_advanced-dashboard/app.R` | `data/raw/gapminder.csv`, `style-guide/_brand.yml` | a CSV only when you click **Download CSV** |
| `quarto render` | all tutorial `.qmd` files, `style-guide/_brand.yml` | `_site/` (the website) |

### Folder layout

```
data/raw/                     example data (never edited); put your own CSV here too
01_intro/                     intro slides
02_first-app/                 small, heavily commented app + guide
03_advanced-dashboard/        fuller dashboard: app.R, R/plots.R (chart functions) + guide
style-guide/                  _brand.yml (colors, fonts), brand_helpers.R (chart helpers) + guide
04_build-your-own-with-ai/    prompting guide, prompt template, filled-in example
setup/                        setup instructions and check script
_quarto.yml, index.qmd        tutorial website settings and home page
```

## 5. Creator + AI Statement

Designed by: Jeremy Mikecz, Research Facilitation, Dartmouth Libraries
Assistance: First drafts of much of the code were produced by an AI coding assistant (Claude Opus 5.5, Dec. 2026) 
following Jeremy's design and detailed instruction. Jeremy reviewed and revised all code to comply with the tutorials intended pedagogical purpose.

## 6. License

Instructional materials are available under the [CC BY-NC 4.0](https://creativecommons.org/licenses/by-nc/4.0/deed.en) license. Code is available for reuse under the Open Source Initiative's [The MIT License](https://opensource.org/license/mit-0).

## 7. Acknowledgements

- Example data: [Gapminder](https://www.gapminder.org/data/), via the [gapminder R package](https://cran.r-project.org/package=gapminder) by Jennifer Bryan.
- This repository was created using the [R Tutorial Template](https://github.com/Dartmouth-Libraries/R-tutorial-template) (Research Facilitation, Dartmouth Libraries).
