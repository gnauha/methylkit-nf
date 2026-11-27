# config_logging.R
# purpose: record what happened with human readable timeline

log_message <- function(msg, logfile) {
cat(
  sprintf("[%s] %s\n", Sys.time(), msg),
  file = logfile,
  append = TRUE
)
}
