#verify against phenotype library


library(devtools)
devtools::install_github("SwanseaUniversityMedical/ConceptLibraryClient")

# Non-authenticated API
## HDRUK (phenotypes.healthdatagateway.org/)
client = ConceptLibraryClient::Connection$new(
  public=TRUE,
  url=ConceptLibraryClient::DOMAINS$HDRUK
)

##search for caliber phenotypes

search_results = client$phenotypes$get(
  search='asthma',
  collections= "CALIBER"
)

template_list = client$templates$get(collections = "CALIBER")


template_list = client$concepts$get(collections = "CALIBER")


## find caliber code lists


cols <- client$collections$get()
print(cols)


caliber_id <- cols$id[grepl("^CALIBER$", cols$name, ignore.case = TRUE)]
caliber_id


get_all_phenotypes <- function(client, ...) {
  first <- client$phenotypes$get(..., page = 1)
  n_pages <- attr(first, "total_pages")
  rest <- if (!is.null(n_pages) && n_pages > 1)
    lapply(2:n_pages, function(p) client$phenotypes$get(..., page = p)) else list()

  pages <- lapply(c(list(first), rest), function(d) {
    d <- jsonlite::flatten(d)   # unnest data-frame columns
    rownames(d) <- NULL         # drop the clashing 1–20 row names
    d
  })
  dplyr::bind_rows(pages)
}

caliber_phenotypes <- get_all_phenotypes(client, collections = caliber_id)


#compare caliber phenotypes with ones on my list

devtools::install_github("AlistairCarr/ConditionCodes")

library(ConditionCodes)
library(dplyr)

CMS <- ConditionCodes::CMS

caliber_phenotypes2 <- caliber_phenotypes |>
  select(phenotype_id, name, coding_system)

caliber_phenotypes2$coding_system

CMS <- CMS |>
  select(Condition_category, phenotype_name, Code_list_source)

CMS <- CMS |>
  rename(name = phenotype_name)

joined <- left_join(CMS, caliber_phenotypes2, by = "name")

##all conditions in CMS list exist as caliber phenotypes
