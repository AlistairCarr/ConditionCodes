#demonstration code

#uninstall.package
remove.packages("ConditionCodes")


#install from gt hub

remotes::install_github("AlistairCarr/ConditionCodes", force = TRUE)

library(ConditionCodes)


?fetch_codes

?measure_outcome

##

###### Making code lists #######


CMS_codelist <- ConditionCodes::CMS

cardiometabolic_codelist <- ConditionCodes::cardiometabolic


### What's required is HDRUK Phenotype URL

# 1. Make a list of your phenotypes

mental_health_codelist <- ConditionCodes::mental_health

##SSRI phenotype based on prescriptions, rest based on CALIBER phenotypes

## multiple phenotypes per condition

cardimetabolic_codelist <- ConditionCodes::cardiometabolic

CMS_codelist <- ConditionCodes::CMS

# 2. Use fetch_codes()

CMS_codelist_with_codes <- fetch_codes(CMS_codelist,
                                                collapse_phenotypes = TRUE)


# load pre prepared data it not working

# library(readxl)
# example_codelist_with_codes <- read_excel("inst/extdata/example_codelist_with_codes.xlsx")

#default is to present codes per phenotype

#can group by larger condition category if desider (dewfault = FALSE)


mental_health_codelist_with_codes2 <- fetch_codes(mental_health_codelist, collapse_phenotypes = TRUE)


#you may also wish in long-form to see the description of all individual codes

mental_health_codelist3 <- fetch_codes(mental_health_codelist,
                                                      collapse_phenotypes = FALSE,
                                                      wide_format = FALSE)


## if you're using Biobank data, also function to create a three character ICD10 code variable

mental_health_codelist_with_codes4 <- fetch_codes(mental_health_codelist,
                                                      collapse_phenotypes = FALSE,
                                                      wide_format = TRUE,
                                                  three_char_ICD10 = TRUE)

#but not relevent for here

#CMS list of conditions defined with ICD10 codes



CMS_codelist_with_codes <- fetch_codes(CMS, three_char_ICD10 = TRUE)

#realistically you'd only make the codelist with codes once then save that file


# saveRDS(mental_health_codelist_with_codes, "mental_health_codelist_with_codes.rds")

fetch_codes


cardiometabolic_codelist_with_codes <- fetch_codes(cardiometabolic, three_char_ICD10 = TRUE)

## can only select one of the codelists if desired

cardiometabolic_codelist_with_codes <- cardiometabolic_codelist_with_codes |>
  dplyr::select(Condition_category, Dx, phenotype_name, Code_list_source, three_char_ICD10)

#realistically you'd only make the codelist with codes once then save that file


# rm(list = setdiff(ls(), c("CMS_codelist_with_codes", "cardiometabolic_codelist_with_codes")))

#could create altnerative codelists e.g. Barnett, Ho etc


### calculate outcome with codelist as a lookup file

data <- ConditionCodes::ukb_synthetic


outcome_CMS <- measure_outcome(
  data = data,  #long form data frame with unique patient IDs, diagnostic codes per pt, date of diagnosis, and source of diagnosis
  condition_list = CMS_codelist_with_codes, #lookup file created with fetch_condition()
  mm_outcome_name = "CMS", #suffix for multimorbidity outcome var. Useful if you want to look at multiple way to diagnose mm.
  condition_threshold = 2, #threshold at which to measure multimorbidity,
  coding_systems = "three_char_ICD10",  #could select only read codes, only ICD10 etc
  patient_ID = "eid", #unique study ID / patient identifier
)



outcome_cardiometabolic <- measure_outcome(
  data = data,  #long form data frame with unique patient IDs, diagnostic codes per pt, date of diagnosis, and source of diagnosis
  condition_list = cardiometabolic_codelist_with_codes, #lookup file created with fetch_condition()
  mm_outcome_name = "cardiometabolic", #suffix for multimorbidity outcome var. Useful if you want to look at multiple way to diagnose mm.
  condition_threshold = 2, #threshold at which to measure multimorbidity,
  coding_systems = "three_char_ICD10",  #could select only read codes, only ICD10 etc
  patient_ID = "eid", #unique study ID / patient identifier
  contributing_conditions = TRUE, ##show condition that contribute to cardiometabolic mm
  condition_diagnoses = FALSE, #don't show all conditions diagnosed
  condition_count = FALSE #don't show condition count
)


outcomes_combined <- dplyr::left_join(outcome_CMS, outcome_cardiometabolic, by = "eid")


#can also report by condition phenotyper if desired

outcome_cardiometabolic_all_phenotypes <- measure_outcome(
  data = data,  #long form data frame with unique patient IDs, diagnostic codes per pt, date of diagnosis, and source of diagnosis
  condition_list = cardiometabolic_codelist_with_codes, #lookup file created with fetch_condition()
  mm_outcome_name = "cardiometabolic", #suffix for multimorbidity outcome var. Useful if you want to look at multiple way to diagnose mm.
  condition_threshold = 2, #threshold at which to measure multimorbidity,
  coding_systems = "three_char_ICD10",  #could select only read codes, only ICD10 etc
  patient_ID = "eid", #unique study ID / patient
  by_phenotype = TRUE, #report per phenotype rather than condition group
  contributing_conditions = TRUE, ##show condition that contribute to cardiometabolic mm
  condition_diagnoses = TRUE, #don't show all conditions diagnosed
  condition_count = TRUE #don't show condition count
)


#can also change threshold e.g. to >= 4 conditions

outcome_cardiometabolic <- measure_outcome(
  data = data,  #long form data frame with unique patient IDs, diagnostic codes per pt, date of diagnosis, and source of diagnosis
  condition_list = cardiometabolic_codelist_with_codes, #lookup file created with fetch_condition()
  mm_outcome_name = "cardiometabolic4+", #suffix for multimorbidity outcome var. Useful if you want to look at multiple way to diagnose mm.
  condition_threshold = 4, #threshold at which to measure multimorbidity,
  coding_systems = "three_char_ICD10",  #could select only read codes, only ICD10 etc
  patient_ID = "eid", #unique study ID / patient identifier
  contributing_conditions = TRUE, ##show condition that contribute to cardiometabolic mm
  condition_diagnoses = FALSE, #don't show all conditions diagnosed
  condition_count = FALSE #don't show condition count
)


#things to note

#based if multiple conditions diagnosed on same date, selects first two based on alphabetical ordering
#could fix in future update

#HDRUK Phenotype website can be really slow

#may need to change time out option
#options(timeout = 1200) e.g.timeout after 20 mins if can't get a connection
#so not really timeout from my end, it's due to the HDRUK server

#can print the function to interrogate
#call it something else e.g. fetch_codes2 and edit with Claude until works
#then send me working version to update onto package for others to use
#server can be temporarily overloaded, try at different times

fetch_codes

?measure_outcome

outcome <- measure_outcome(example_codelist_with_codes,
                           data = data,
                           mm_outcome_name = "broad_mm",
                          condition_threshold = 2,
                          coding_systems = "all",
                          patient_ID = "eid")
