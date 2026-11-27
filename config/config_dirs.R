# config_dirs.R
# purpose: set function to define dirs for each workflow

init_workflow_dirs <- function(analysis_dir, workflow_name, use_workdir = TRUE) {
  
  base_dir <- if (use_workdir) "." else analysis_dir
  
  workflow_dir <- file.path(base_dir, workflow_name)
  
  dirs <- list(
    workflow_dir = workflow_dir,
    figures_dir  = file.path(workflow_dir, "figures"),
    tables_dir   = file.path(workflow_dir, "tables"),
    logs_dir     = file.path(workflow_dir, "logs"),
    db_dir       = file.path(workflow_dir, "methylDB"),
    rds_workflow = file.path(workflow_dir, "rds")
  )
  
  invisible(lapply(dirs, dir.create,
                   recursive = TRUE,
                   showWarnings = FALSE))
  
  return(dirs)
}

# init_workflow_dirs <- function(analysis_dir, workflow_name) {
#   
#   workflow_dir <- file.path(analysis_dir, workflow_name)
#   
#   dirs <- list(
#     workflow_dir = workflow_dir,
#     figures_dir  = file.path(workflow_dir, "figures"),
#     tables_dir   = file.path(workflow_dir, "tables"),
#     logs_dir     = file.path(workflow_dir, "logs"),
#     db_dir       = file.path(workflow_dir, "methylDB"),
#     
#     rds_dir      = file.path(analysis_dir, "rds"),
#     rds_workflow = file.path(analysis_dir, "rds", paste0("RDS_", workflow_name))
#   )
#   
#   invisible(lapply(dirs, dir.create,
#                    recursive = TRUE,
#                    showWarnings = FALSE))
#   
#   return(dirs)
# }

#---- layout of results dirs ----

# analysis_dir
#   |-- workflow1/
#   |   |   |-- figures/
#   |   |   |-- tables/
#   |   |   |-- logs/
#   |   |   `-- methylDB/
#   |-- rds

