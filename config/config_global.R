# config_global.R
# Applies to all workflows (1-5)


## reproducibility & safe defaults
options(
  stringsAsFactors = FALSE,   # Prevents character vectors from being automatically converted to factors. This avoids silent bugs in joins, plotting, and sample / gene name handling.
  scipen = 999  # Disable scientific notation for better readability in tables and outputs.
)
set.seed(123) # ## Set a fixed random seed to ensure reproducibility of any stochastic operations (e.g. clustering, sampling, segmentation heuristics).

## parallel defaults (safe for laptops and clusters)
N_CORES <- max(1, parallel::detectCores() - 1) # Use all available cores minus one, but never less than one core.


## global ggplot theme
ggplot2::theme_set(
  ggplot2::theme_classic(base_size = 12)
) # Set a clean, neutral default theme for all ggplot2 figures to ensure; consistent, publication-ready visuals across workflows.