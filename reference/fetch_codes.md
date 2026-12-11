# Fetch diagnostic codelists from the HDRUK Phenotype Library

Downloads diagnostic codes for each phenotype in your condition list
from the HDRUK Phenotype Library
(<https://phenotypes.healthdatagateway.org>) and joins them to your
codelist. Requires an internet connection.

## Usage

``` r
fetch_codes(
  x,
  wide_format = TRUE,
  collapse_phenotypes = FALSE,
  three_char_ICD10 = FALSE
)
```

## Arguments

- x:

  A data frame with one row per phenotype. Must contain at minimum:

  - `phenotype_name` — the phenotype name as listed in the HDRUK Library

  - `Code_list_source` — the URL of the phenotype page on the HDRUK
    Library. Rows with `NA` in this column are skipped.

  Built-in codelists
  ([`ConditionCodes::CMS`](https://alistaircarr.github.io/ConditionCodes/reference/CMS.md),
  [`ConditionCodes::cardiometabolic`](https://alistaircarr.github.io/ConditionCodes/reference/cardiometabolic.md),
  [`ConditionCodes::mental_health`](https://alistaircarr.github.io/ConditionCodes/reference/mental_health.md))
  are already in the correct format.

- wide_format:

  Logical. If `TRUE` (default), returns one row per phenotype with codes
  from each coding system in separate list columns (e.g. `ICD10 codes`,
  `Read codes v2`). If `FALSE`, returns a long-format table with one row
  per diagnostic code — useful for inspecting individual codes or
  creating data dictionaries.

- collapse_phenotypes:

  Logical. If `TRUE`, collapses all phenotypes belonging to the same
  condition category (`Dx`) into a single row, with codes combined and
  deduplicated. If `FALSE` (default), one row per phenotype is returned.
  Only applies when `wide_format = TRUE`.

- three_char_ICD10:

  Logical. If `TRUE`, adds a `three_char_ICD10` column containing the
  first three characters of each ICD-10 code (e.g. `"I50.1"` becomes
  `"I50"`). Required for compatibility with UK Biobank diagnostic data,
  which uses three-character ICD-10 codes. Default is `FALSE`.

## Value

A data frame joining the original codelist with the downloaded
diagnostic codes. When `wide_format = TRUE`, each coding system appears
as a separate list column. When `wide_format = FALSE`, the table is in
long format with one row per code. If `three_char_ICD10 = TRUE`, a
`three_char_ICD10` column is added.

## Details

The HDRUK server can be slow or temporarily unavailable. If downloads
time out, try at a different time or increase the timeout before calling
the function: `options(timeout = 1200)`. The function automatically sets
a 10-minute timeout internally, restoring your original setting
afterwards.

## References

Thayer DS, Mumtaz S, Elmessary MA, et al. (2024). Creating a
next-generation phenotype library: the health data research UK Phenotype
Library. *JAMIA Open*, 7.
[doi:10.1093/jamiaopen/ooae049](https://doi.org/10.1093/jamiaopen/ooae049)

Denaxas S, Gonzalez-Izquierdo A, Direk K, et al. (2019). UK phenomics
platform for developing and validating electronic health record
phenotypes: CALIBER. *Journal of the American Medical Informatics
Association*, 26, 1545–1559.
[doi:10.1093/jamia/ocz105](https://doi.org/10.1093/jamia/ocz105)

## Examples

``` r
if (FALSE) { # \dontrun{
# Load a built-in codelist
CMS_codelist <- ConditionCodes::CMS

# ── Basic usage — wide format, one row per phenotype ─────────────────────
CMS_with_codes <- fetch_codes(CMS_codelist)

# ── With three-character ICD-10 codes (required for UK Biobank data) ─────
CMS_with_codes <- fetch_codes(CMS_codelist, three_char_ICD10 = TRUE)

# ── Collapsed — one row per condition category ────────────────────────────
# Combines all phenotypes per condition into a single deduplicated code list
CMS_collapsed <- fetch_codes(CMS_codelist,
                             collapse_phenotypes = TRUE,
                             three_char_ICD10    = TRUE)

# ── Long format — one row per diagnostic code ─────────────────────────────
# Useful for creating data dictionaries or inspecting individual codes
mental_health_long <- fetch_codes(ConditionCodes::mental_health,
                                  wide_format = FALSE)

# ── Save locally to avoid re-downloading ─────────────────────────────────
# The HDRUK server can be slow — save once and reload as needed
saveRDS(CMS_with_codes, "CMS_with_codes.rds")
CMS_with_codes <- readRDS("CMS_with_codes.rds")
} # }
```
