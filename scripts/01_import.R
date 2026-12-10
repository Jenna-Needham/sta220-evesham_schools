# IMPORTANT: CENSUS API KEY SETUP 
# This script requires a Census API key to download ACS data. 
#
# Before running this script: 
#
# 1. Obtain a Census API key from https://api.census.gov/data/key_signup.html
# 2. Register the key in R by running the following command in the R console: 
#
# library(tidycensus)
# library(dplyr)
#
# census_api_key("YOUR_API_KEY_HERE", install = TRUE)
#
# 3. Restart R
#
# The API key is saved locally on the user's computer. Do not upload or share your API key


# Packages ---------------------------------------------------------------------------------------

library(tidycensus)
library(tidyverse)

# ACS variables to download

acs_variables <- c(
  median_income = "B19013_001", 
  median_home_value = "B25077_001",
  median_rent = "B25064_001"
)

# ACS: New Jersey ---------------------------------------------------------------------------------------

acs_nj <- get_acs(
  geography = "state", 
  state = "NJ", 
  variables = acs_variables, 
  year = 2024, 
  survey = "acs5",
  output = "wide"
) |>
  mutate(Geography = "New Jersey")

# ACS: Burlington County ---------------------------------------------------------------------------------------

acs_burlington <- get_acs(
  geography = "county", 
  state = "NJ", 
  variables = acs_variables, 
  year = 2024, 
  survey = "acs5",
  output = "wide"
) |>
  filter(GEOID == "34005") |>
  mutate(Geography = "Burlington County")

# ACS: Evesham Township ---------------------------------------------------------------------------------------
acs_evesham <- get_acs(
  geography = "county subdivision", 
  state = "NJ", 
  county = "Burlington", 
  variables = acs_variables, 
  year = 2024, 
  survey = "acs5",
  output = "wide"
) |>
  filter(GEOID == "3400522110") |>
  mutate(Geography = "Evesham Township")

# ACS: Marlton CDP ---------------------------------------------------------------------------------------
acs_marlton <- get_acs(
  geography = "place", 
  state = "NJ", 
  variables = acs_variables, 
  year = 2024, 
  survey = "acs5",
  output = "wide"
) |>
  filter(GEOID == "3444100") |>
  mutate(Geography = "Marlton CDP")

# Combine the four places ---------------------------------------------------------------------------------------

# Stack the four tables on top of each other

acs_comparison <- bind_rows(
  acs_nj,
  acs_burlington,
  acs_evesham,
  acs_marlton
)

# Three checks (expect four rows, one for each place)

dim(acs_comparison)
names(acs_comparison)
summary(acs_comparison)

# A filter on a GEOID returns 0 rows without an error if the code is wrong so confirm that each NAME is the place we meant 

acs_comparison |>
  select(Geography, GEOID, NAME)

# ACS: Burlington County census tracts ---------------------------------------------

# Download ACS data for the Burlington County census tracts

acs_tracts <- get_acs(
  geography = "tract",
  state = "NJ",
  county = "Burlington",
  variables = acs_variables,
  year = 2024,
  survey = "acs5",
  output = "wide"
)

# Three checks

dim(acs_tracts)
names(acs_tracts)
summary(acs_tracts)

# Check for duplicate GEOIDs (expect 0 rows)

acs_tracts |> 
  count(GEOID) |> 
  filter(n > 1)

# LOAD NJDOE DATA ---------------------------------------------------------------------------------------

# NJDOE Source, ELA Performance ---------------------------------------------------------------------------------------

# col_types = cols(school_code = col_character()) ensures that the school_code column is read as a character type
# which is important for preserving leading zeros in school codes

njdoe_ela <- read_csv(
  "data/njdoe_2024-2025_ela_performance_test.csv",
  col_types = cols(school_code = col_character())
)

 
# Three checks

dim(njdoe_ela)
names(njdoe_ela)
summary(njdoe_ela)

# Keep Only ALL STUDENTS

ela_clean <- njdoe_ela |> 
  filter(student_group == "All Students") |>
  select(
    school_code,
    school_name,
    school_year,
    grade_test,
    valid_scores_school,
    proficiency_rate_school,
    proficiency_rate_state
  )

# Check cleaned data (expect 18 rows, one for each school in each grade (six schools, three grades))

dim(ela_clean)
names(ela_clean)
summary(ela_clean)

# NJDOE Source, Math Performance ---------------------------------------------------------------------------------------

njdoe_math <- read_csv(
  "data/njdoe_2024-2025_math_performance_test.csv",
  col_types = cols(school_code = col_character())
)

# Three checks

dim(njdoe_math)
names(njdoe_math)
summary(njdoe_math)

# Keep Only ALL STUDENTS

math_clean <- njdoe_math |> 
  filter(student_group == "All Students") |>
  select(
    school_code,
    school_name,
    school_year,
    grade_test,
    valid_scores_school,
    proficiency_rate_school,
    proficiency_rate_state
  )

# Check cleaned data (expect 18 rows, one for each school in each grade (six schools, three grades))
dim(math_clean)
names(math_clean)
summary(math_clean)

# NJDOE Source, Overall Student Growth ---------------------------------------------------------------------------------------

njdoe_student_growth <- read_csv(
  "data/njdoe_2024-2025_student_growth_trends.csv",
  col_types = cols(school_code = col_character())
)

# Three checks
dim(njdoe_student_growth)
names(njdoe_student_growth)
summary(njdoe_student_growth)

# Keep All Students
growth_clean <- njdoe_student_growth |>
  filter(student_group == "All Students") |>
  select(
    school_code,
    school_name,
    school_year,
    ela_median_student_growth_percentile_school,
    ela_median_student_growth_percentile_school_category,
    math_median_student_growth_percentile_school,
    math_median_student_growth_percentile_school_category
  )

# Check cleaned data (expect six rows, one for each school)
dim(growth_clean)
names(growth_clean)
summary(growth_clean)

# SAVE THE DATA ----------------------------------------------------------------

# The app only reads the files that are also saved in app/data 

# ACS geographic comparison (used by the app as a benchmark in Map 2)

write_csv(acs_comparison, "data/acs_comparison.csv")
write_csv(acs_comparison, "app/data/acs_comparison.csv")

# ACS Census tracts (04_maps.R reads this one)

write_csv(acs_tracts, "data/acs_tracts.csv")

# ELA and math performance (02_merge.R reads these) 

write_csv(ela_clean, "data/ela_clean.csv")

write_csv(math_clean, "data/math_clean.csv")

# Student growth (02_merge.R reads this and the app uses it)

write_csv(growth_clean, "data/growth_clean.csv")
write_csv(growth_clean, "app/data/growth_clean.csv")
