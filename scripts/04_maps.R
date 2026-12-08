
################################################################################
############                       MAP DATA                         ##########
################################################################################

# Packages and Load the Data ---------------------------------------------------

library(tidyverse)
library(sf)
library(tigris)

################################################################################
############              MAP 1: NEW JERSEY LOCATION                  ##########
################################################################################

# Download New Jersey counties

nj_counties <- counties(
  state = "NJ",
  cb = TRUE,
  year = 2024
)

# Download New Jersey towns

nj_towns <- county_subdivisions(
  state = "NJ",
  cb = TRUE,
  year = 2024
)

# Keep Burlington County

burlington <- nj_counties |>
  filter(GEOID == "34005")

# Keep Evesham Township

evesham <- nj_towns |>
  filter(GEOID == "3400522110")

# Check data

dim(nj_counties)
dim(nj_towns)

nrow(burlington)
nrow(evesham)


################################################################################
############                  MAP 2: ACS CENSUS TRACTS                 ##########
################################################################################

# Download Burlington County census tract boundaries

burlington_tracts <- tracts(
  state = "NJ",
  county = "Burlington",
  cb = TRUE,
  year = 2024
)

# Load ACS census tract data

acs_tracts <- read_csv(
  "data/acs_tracts.csv",
  col_types = cols(GEOID = col_character())
)

# Check data

dim(burlington_tracts)
dim(acs_tracts)
names(acs_tracts)

# Combine ACS data with census tract boundaries

burlington_tracts_acs <- burlington_tracts |>
  left_join(acs_tracts, by = "GEOID")

# Make sure both geographic datasets use the same coordinate system

evesham <- st_transform(
  evesham,
  st_crs(burlington_tracts_acs)
)

# Keep census tracts that intersect Evesham Township

evesham_tracts <- st_filter(
  burlington_tracts_acs,
  evesham
)

# Clip census tracts to Evesham Township boundary

evesham_tracts <- st_intersection(
  evesham_tracts,
  evesham
)

# Check results

dim(evesham_tracts)
names(evesham_tracts)

# Prepare ACS data for the map -----------------------------------------------

acs_map_long <- evesham_tracts |>
  pivot_longer(
    cols = c(median_incomeE, median_home_valueE, median_rentE),
    names_to = "variable",
    values_to = "value"
  ) |>
  mutate(
    variable = recode(
      variable,
      "median_incomeE" = "Median Household Income",
      "median_home_valueE" = "Median Owner-Occupied Home Value",
      "median_rentE" = "Median Gross Rent"
    )
  )

################################################################################
############                    SAVE MAP DATA                         ##########
################################################################################

# Save the geographic data for the dashboard

st_write(nj_counties, "app/data/nj_counties.gpkg", delete_dsn = TRUE)
st_write(burlington, "app/data/burlington.gpkg", delete_dsn = TRUE)
st_write(evesham, "app/data/evesham.gpkg", delete_dsn = TRUE)
st_write(evesham_tracts, "app/data/evesham_tracts.gpkg", delete_dsn = TRUE)
