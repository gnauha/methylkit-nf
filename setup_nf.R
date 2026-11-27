#setup_nf.R

# Fallback for interactive RStudio testing
if (is.null(params$result_dir) || params$result_dir == "null") {
  res_dir <- file.path(getwd(), "results")
} else {
  res_dir <- params$result_dir
}

# Define analysis dir
analysis_dir <- file.path(res_dir, params$analysis_name)

# Config loading
project_dir <- params$pipeline_dir
source(file.path(project_dir, "config", "config_global.R"))
source(file.path(project_dir, "config", "config_libraries.R"))
source(file.path(project_dir, "config", "config_dirs.R"))
source(file.path(project_dir, "config", "config_colors.R"))
source(file.path(project_dir, "config", "config_logging.R"))

# Initialize workflow directories
dirs <- init_workflow_dirs(
    analysis_dir  = analysis_dir,
    workflow_name = params$workflow_name
  )

# expose commonly used paths
workflow_dir <- dirs$workflow_dir
figures_dir  <- dirs$figures_dir
tables_dir   <- dirs$tables_dir
logs_dir     <- dirs$logs_dir
db_dir       <- dirs$db_dir

#rds_dir      <- dirs$rds_dir
rds_workflow <- dirs$rds_workflow

# print for sanity check
dirs

# # override output dirs in Nextflow mode
# if (!is.null(params$nf_mode) && params$nf_mode) {
#   
#   workflow_dir <- getwd()
#   
#   tables_dir  <- file.path(workflow_dir, "tables")
#   figures_dir <- file.path(workflow_dir, "figures")
#   rds_dir     <- file.path(workflow_dir, "rds")
#   logs_dir    <- file.path(workflow_dir, "logs")
#   
#   dir.create(tables_dir, recursive = TRUE, showWarnings = FALSE)
#   dir.create(figures_dir, recursive = TRUE, showWarnings = FALSE)
#   dir.create(rds_dir, recursive = TRUE, showWarnings = FALSE)
#   dir.create(logs_dir, recursive = TRUE, showWarnings = FALSE)
# }