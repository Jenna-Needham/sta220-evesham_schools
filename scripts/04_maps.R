# scripts/04_maps.R

# This script downloads the Census boundary files, joins the ACS tract data to the tract 
# shapes, and saves the map data. 

# Run scripts/01_import.R first to create the cleaned ACS data (data/acs_tracts.csv)
# data/school_locations.csv was made by hand, so no script creates it (see the README) 

# Packages and Load the Data ---------------------------------------------------

library(tidyverse)
library(sf)
library(tigris)

# Map 1: New Jersey location ------------------------------------------------

# Download New Jersey counties

nj_counties <- counties(
  state = "NJ",
  cb = TRUE,
  year = 2024
)

# Download New Jersey towns (Census calls them county subdivisions)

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

# Check data (expect 21 counties and 1 row each for Burlington and Evesham)
# A wrong GEOID will return 0 rows, so check the GEOID if you get 0 rows.

dim(nj_counties)
dim(nj_towns)

nrow(burlington)
nrow(evesham)

# Map 2: ACS census tracts --------------------------------------------------

# Download Burlington County census tract boundaries

burlington_tracts <- tracts(
  state = "NJ",
  county = "Burlington",
  cb = TRUE,
  year = 2024
)

# Check coordinate reference system
st_crs(burlington_tracts)

# Load ACS census tract data (GEOID stays as text so the join matches)

acs_tracts <- read_csv(
  "data/acs_tracts.csv",
  col_types = cols(GEOID = col_character())
)

# Three Checks 

dim(burlington_tracts)
names(burlington_tracts)
summary(burlington_tracts)

dim(acs_tracts)
names(acs_tracts)
summary(acs_tracts)

# Join check 1: is GEOID in both datasets? Expect 0 rows each

burlington_tracts |> 
  st_drop_geometry() |>
  count(GEOID) |>
  filter(n > 1)

acs_tracts |>
  count(GEOID) |>
  filter(n > 1)

# Join check 2: Does every tract have a match (expect 0 rows each) 

burlington_tracts |>
  st_drop_geometry() |>
  anti_join(acs_tracts, by = join_by(GEOID))

acs_tracts |>
  anti_join(st_drop_geometry(burlington_tracts), by = join_by(GEOID))

# Combine ACS data with census tract boundaries (the shapes go on the left so the result is still a map)
# Expect the same number of rows as burlington_tracts

burlington_tracts_acs <- burlington_tracts |>
  left_join(acs_tracts, by = "GEOID")

# Check the join 
dim(burlington_tracts_acs)
names(burlington_tracts_acs)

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

# Check results. Every tract listed here should be one you can find on the map
# A tract only touches that only touches the township boundary will be clipped to the township boundary

dim(evesham_tracts)
names(evesham_tracts)

evesham_tracts |>
  st_drop_geometry() |>
  select(GEOID, median_incomeE, median_home_valueE, median_rentE)

# School Locations -----------------------------------------------

# This file was made by hand. See the README for where the coordinates came from

schools_location <- read_csv("data/school_locations.csv")

# Three checks (expect six rows, one for each elementary school)

dim(schools_location)
names(schools_location)
summary(schools_location)

# Convert school coordinates into spatial points
schools_sf <- st_as_sf(
  schools_location,
  coords = c("longitude", "latitude"),
  crs = 4269
)


# Check the coordinate reference systems. This should be TRUE 

st_crs(schools_sf)
st_crs(evesham_tracts)
st_crs(schools_sf) == st_crs(evesham_tracts)

# Create shortened school names for map labels (Map 2)

# Short school names for the map labels (for Map 2)
schools_sf <- schools_sf |>
  mutate(
    school_label = case_when(
      str_detect(school_name, "Beeler") ~ "Beeler",
      str_detect(school_name, "DeMasi") ~ "DeMasi",
      str_detect(school_name, "Jaggard") ~ "Jaggard",
      str_detect(school_name, "Marlton") ~ "Marlton",
      str_detect(school_name, "Van Zant") ~ "Van Zant",
      str_detect(school_name, "Rice") ~ "Rice",
      .default = school_name
    )
  )

# Verify school locations (expect six schools and no school keeps its long name)
nrow(schools_sf)

schools_sf |>
  st_drop_geometry() |>
  select(school_name, school_label)

################################################################################
############                    SAVE MAP DATA                         ##########
################################################################################

# Save the geographic data for the dashboard

# data/ is the project copy. app/data/ is the copy the Shiny app reads.
st_write(nj_counties, "data/nj_counties.gpkg", delete_dsn = TRUE)
st_write(burlington, "data/burlington.gpkg", delete_dsn = TRUE)
st_write(evesham, "data/evesham.gpkg", delete_dsn = TRUE)
st_write(evesham_tracts, "data/evesham_tracts.gpkg", delete_dsn = TRUE)
st_write(schools_sf, "data/schools_sf.gpkg", delete_dsn = TRUE)

st_write(nj_counties, "app/data/nj_counties.gpkg", delete_dsn = TRUE)
st_write(burlington, "app/data/burlington.gpkg", delete_dsn = TRUE)
st_write(evesham, "app/data/evesham.gpkg", delete_dsn = TRUE)
st_write(evesham_tracts, "app/data/evesham_tracts.gpkg", delete_dsn = TRUE)
st_write(schools_sf, "app/data/schools_sf.gpkg", delete_dsn = TRUE)
