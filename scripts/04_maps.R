############                       MAP DATA                         ###########

# Packages and Load the Data ---------------------------------------------------

library(tidyverse)
library(sf)
library(tigris)
library(tidycensus)

# MAP 1: New Jersey Location ---------------------------------------------------

# Download New Jersey's counties

nj_counties <- counties(
  state = "NJ", 
  cb = TRUE, 
  year = 2024
)

# Download New Jersey's towns 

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

# Check the results

dim(nj_counties)
dim(nj_towns)

nrow(burlington)
nrow(evesham)

# MAP 2: ACS Census Tracts  ---------------------------------------------------

# ACS variables 

acs_variables <- c(
  median_income = "B19013_001",
  median_home_value = "B25077_001",
  median_rent = "B25064_001"
)

# Download Burlington County census tract boundaries 

burlington_tracts <- tracts(
  state = "NJ",
  county = "Burlington",
  cb = TRUE,
  year = 2024
)

# Download ACS data for Burlington County census tracts

acs_tracts <- get_acs(
  geography = "tract",
  state = "NJ",
  county = "Burlington",
  variables = acs_variables,
  year = 2024,
  survey = "acs5",
  output = "wide",
)


# Check the Data  ---------------------------------------------------

# Check for any duplicate GEOIDs 

acs_tracts |> 
  count(GEOID) |> 
  filter(n > 1)

# Check whether each census tract has a matching record (expect 0 rows)

burlington_tracts |>
  st_drop_geometry() |> 
  anti_join(acs_tracts, by = "GEOID")

# Merge ACS Data with Census Tract Boundaries   ---------------------------------------------------

# Keep the geographic shapes on the left side of the join 

burlington_tracts <- burlington_tracts |> 
  left_join(acs_tracts, by = "GEOID")

# Keep Census Tracts that Intersect Evesham Township  ---------------------------------------------------

# Make sure both geographic datasets use the same type of coordinate system 

evesham <- st_transform(
  evesham, 
  st_crs(burlington_tracts)
)

# Identify the tracts that intersect Evesham

tract_intersections <- st_intersects(
  burlington_tracts, 
  evesham
)

# Keep only those census tracts

evesham_tracts <- burlington_tracts[
  lengths(tract_intersections) > 0, 
]

# Check the Results   ---------------------------------------------------

dim(evesham_tracts)
names(evesham_tracts)

# SCHOOL LOCATIONS   ---------------------------------------------------

# Load the school location dataset into the school locations script 

school_locations <- read_csv(
  "data/school_locations.csv"
)

# Convert the school locations into geographic points.

school_points <- st_as_sf(
  school_locations,
  coords = c("longitude", "latitude"),
  crs = 4326,
  remove = FALSE
)

# Use the same coordinate system as the census tracts.

school_points <- st_transform(
  school_points,
  st_crs(evesham_tracts)
)


# SAVE THE MAP DATA ------------------------------------------------------------

# Save to data/

saveRDS(nj_counties, "data/nj_counties_2024.rds")
saveRDS(burlington, "data/burlington_2024.rds")
saveRDS(evesham, "data/evesham_2024.rds")
saveRDS(evesham_tracts, "data/evesham_tracts_2024.rds")
saveRDS(school_points, "data/school_points.rds")


# Save copies to app/data/

saveRDS(nj_counties, "app/data/nj_counties_2024.rds")
saveRDS(burlington, "app/data/burlington_2024.rds")
saveRDS(evesham, "app/data/evesham_2024.rds")
saveRDS(evesham_tracts, "app/data/evesham_tracts_2024.rds")
saveRDS(school_points, "app/data/school_points.rds")