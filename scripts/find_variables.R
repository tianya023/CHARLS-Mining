# Rscript --vanilla find_variables.R ROOT 'name or English label regex'
args <- commandArgs(trailingOnly = TRUE)
if (length(args) != 2L || !dir.exists(args[1])) {
  stop("Usage: Rscript find_variables.R DTA_DIRECTORY REGEX", call. = FALSE)
}
if (!requireNamespace("haven", quietly = TRUE)) stop("Requires R package haven")
root <- normalizePath(args[1])
files <- list.files(root, pattern = "\\.dta$", full.names = TRUE,
                    recursive = TRUE, ignore.case = TRUE)
files <- files[!startsWith(basename(files), "._")]
if (!length(files)) stop("No extracted .dta files found in ", root)

inspect <- function(path) {
  header <- haven::read_dta(path, n_max = 0, .name_repair = "check_unique")
  labels <- vapply(header, function(x) {
    label <- attr(x, "label", exact = TRUE)
    if (is.null(label)) "" else label
  }, character(1))
  selected <- grepl(args[2], names(header), ignore.case = TRUE) |
    grepl(args[2], labels, ignore.case = TRUE)
  columns <- names(header)[selected]
  value_labels <- vapply(header[selected], function(x) {
    codes <- attr(x, "labels", exact = TRUE)
    if (!length(codes)) return("")
    paste(paste(unname(codes), names(codes), sep = "="), collapse = " | ")
  }, character(1))
  data.frame(file = rep(substring(path, nchar(root) + 2L), length(columns)),
             variable = columns, label = unname(labels[selected]),
             value_labels = unname(value_labels))
}
results <- do.call(rbind, lapply(files, inspect))
write.csv(results, stdout(), row.names = FALSE, na = "")
message(nrow(results), " matching columns across ", length(files), " inspected .dta files")
