##Irene code to edit C.MacRae code list

##collapse by 'attribute_Disease'

library(readr)

library(tidyverse)

HDRUK_McRae_all_codes <- read_csv("inst/extdata/HDRUK_McRae_all_codes.csv")

x <- HDRUK_McRae_all_codes


codelist <- x |>
  select(attributes_Disease, attributes_Medcode, phenotype_name, phenotype_id) |>
  group_by(attributes_Disease) |>
  summarise(
    across(c(attributes_Medcode, phenotype_name, phenotype_id), ~ {
      v <- trimws(unlist(strsplit(as.character(.x), ",")))  # split any comma-separated cells, trim spaces
      v <- unique(v[!is.na(v) & v != "" & v != "NA"])       # drop blanks, NAs and duplicates
      paste(v, collapse = ", ")                              # one string per disease
    }),
    .groups = "drop"
  )


library(writexl)

write_xlsx(codelist, "inst/extdata/codelist_no_groupings.xlsx")
