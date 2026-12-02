# 00_get-data.R ---------------------------------------------------------------
# Purpose: Save the Gapminder dataset as a plain CSV file so both example apps
#          read data the same way you will read your own data (from a file).
# Inputs:  the `gapminder` R package (installed by renv::restore())
# Outputs: data/raw/gapminder.csv  (1,704 rows x 6 columns)
#
# You only need to run this once. The CSV is already included in the repo,
# so this script is here mainly to show where the data came from.
# -----------------------------------------------------------------------------

library(here)

out_file <- here("data", "raw", "gapminder.csv")
dir.create(dirname(out_file), recursive = TRUE, showWarnings = FALSE)

gapminder_df <- as.data.frame(gapminder::gapminder)

# Sanity checks: catch silent problems before anything else uses the file
stopifnot(
  nrow(gapminder_df) == 1704,
  ncol(gapminder_df) == 6,
  !anyNA(gapminder_df)
)

write.csv(gapminder_df, out_file, row.names = FALSE)
message("Saved ", nrow(gapminder_df), " rows to ", out_file)
