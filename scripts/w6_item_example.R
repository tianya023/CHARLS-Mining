# Empirical check of W6 visit selection using a single CES-D item.
args <- commandArgs(trailingOnly = TRUE)
if (length(args) != 1L) stop("Usage: Rscript w6_item_example.R W6_ROOT")
if (!requireNamespace("haven", quietly = TRUE)) stop("Requires R package haven")
read_module <- function(year, module, cols) {
  path <- file.path(args[1], paste0("CHARLS-W6-", year), paste0(module, ".dta"))
  x <- haven::read_dta(path, col_select = tidyselect::all_of(cols))
  stopifnot(is.character(x$ID), !anyNA(x$ID), all(nzchar(x$ID)), !anyDuplicated(x$ID))
  x
}
visits <- do.call(rbind, lapply(2021:2023, function(year) {
  x <- read_module(year, "Cognition_Depression", c("ID", "dc053"))
  x$year <- as.character(year)
  x
}))
sample <- read_module(2023, "Sample_Infor", c("ID", "iyear", "crosssection"))
eligible <- sample[sample$crosssection %in% 1, ]
# Anchor on the eligible roster, retaining those without a matching module.
linked <- merge(eligible, transform(visits, matched = TRUE),
                by.x = c("ID", "iyear"), by.y = c("ID", "year"), all.x = TRUE)
stopifnot(nrow(linked) == nrow(eligible), !anyDuplicated(linked$ID))
item <- linked$dc053
valid <- item %in% 1:4
stopifnot(all(is.na(item) | item %in% c(1:4, 997, 999)), sum(valid) > 0)
counts <- c(module_rows = nrow(visits), unique_module_people = length(unique(visits$ID)),
            eligible_people = nrow(eligible), unmatched_module = sum(is.na(linked$matched)),
            matched_missing_item = sum(!is.na(linked$matched) & is.na(item)),
            dont_know = sum(item %in% 997), refused = sum(item %in% 999),
            valid_item = sum(valid))
stopifnot(sum(counts[c("unmatched_module","matched_missing_item","dont_know","refused",
                       "valid_item")]) == nrow(eligible))
print(counts)
freq <- table(factor(item[valid], levels = 1:4))
print(data.frame(dc053 = 1:4, n = as.integer(freq),
                 unweighted_percent = round(100 * as.numeric(freq) / sum(freq), 2)),
      row.names = FALSE)
