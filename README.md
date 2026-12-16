# STA 220 Dashboard: Evesham Township Schools

## What is this?

This project is an interactive dashboard examining educational outcomes across the six elementary schools in Evesham Township, New Jersey:
- Helen L. Beeler Elementary School
- Frances S. DeMasi Elementary School
- Robert B. Jaggard Elementary School
- Marlton Elementary School
- Richard L. Rice Elementary School
- J. Harold Van Zant Elementary School

The dashboard compares these schools using data from the New Jersey Department of Education (NJDOE), including English Language Arts (ELA) and math proficiency and student growth. It also contains selected community and housing characteristics across census tracts that intersect Evesham Township to provide additional geographic context. 

**The town:** Evesham Township, Burlington County, New Jersey

**The audience:** includes Evesham Township families, community members, and residents interested in understanding local elementary school performance and community characteristics. 

**The decision:** How can Evesham Township families and residents use school-level academic proficiency and student growth results to compare the township's six elementary schools, while also exploring local community and housing characteristics?

## Where did the data come from? 

### Source 1: New Jersey Department of Education

Agency: New Jersey Department of Education (NJDOE) 
Dataset: 2024-2025 School Performance Reports Database
Data year: 2024-2025 school year
File downloaded: 
- School-level database (Excel)
  - Downloaded: 11/2/2026
Source
- [NJDOE School Performance Reports - Downloadable Data](https://www.nj.gov/education/spr/download/). 

The NJDOE provides official, comparable school-level assessment and student growth information, along with statewide benchmarks. The following worksheets from the doenloadable Excel database were used: 
- ELAPerformanceByTest
- MathPerformanceByTest
- StudentGrowthTrends
- HeaderContact

### Source 2: U.S. Census Bureau

Agency: U.S. Census Bureau 
Dataset: 2024 American Community Survey (ACS) 5-Year Estimates (2020-2024)
Data year: 2020-2024 (five-year estimates) 
Data Collection: Census API accessed through the 'tidycensus' package in R
Downloaded: 11/2/2026
Sources: 
- [U.S. Census Bureau - 2024 ACS 5-Year Data](https://www.census.gov/data/developers/data-sets/acs-5year/2024.html).
- [Census API Key Registration](https://api.census.gov/data/key_signup.html).

The original Census Bureau data and any analyses drawn from it are the responsibility of the project author and do not represent the views of the U.S. Census Bureau. 

### Source 3: U.S. Census Bureau - 2024 Cartographic Boundary Files 

Agency: U.S. Census Bureau 
Dataset: 2024 Cartographic Boundary Files (counties, county subdivisions, and census tracts)
Data year: 2024
Data Collection: Geographic boundary data was accessed using the 'tigris' package in R
Downloaded: 12/09/2026
Source: 
- [U.S. Census Bureau - Cartographic Boundary Files](https://www.census.gov/geographies/mapping-files/time-series/geo/cartographic-boundary.html)

### Source 4: U.S. Census Bureau - Census Geocoder 

Agency: U.S. Census Bureau 
Tool: Census Geocoder 
Data year: Benchmark: Public_AR_Current, Vintage: ACS2024_Current
Purpose: Used to obtain the latitude and longitude coordinates for the six Evesham Township elementary school addresses 
Date used: 12/08/2026
Address source: School-level database from [NJDOE School Performance Reports - Downloadable Data](https://www.nj.gov/education/spr/download/) in the sheet: Header_Contact
Source: 
- [U.S. Census Bureau - Census Geocoder](https://geocoding.geo.census.gov/geocoder/)

## Accessing the Data 

The original NJDOE Excel file is too large to store in this GitHub repository. The Database_SchoolDetail is 322 MiB.

The manually prepared NJDOE CSV files needed by the scripts are included in data/. Therefore, you do not need to download the original Excel database to run the existing scripts or open the dashboard.

If you want to repeat the original manual data cleaning, [go to the NJDOE School Performance Downloadable Data](https://www.nj.gov/education/spr/download/) and choose the 2024-2025 School Year. Then, choose the Excel file named "School" next to 2024-2025 Performance Reports Database - Excel. 

After downloading, place the file in its corresponding folder in the project directory: 
- 'data/njdoe_2024-2025_school/' 

See the section: "Manually Preparing the Data" to learn more about cleaning the data. You only need the Excel files if you want to repeat the manual steps to obtain the data. 

## How do I run the project? 

There are two ways to use this project, depending on whether you want to run the existing dashboard or fully reproduce the entire data-preparation process. 

## Option 1: Run the Shiny Dashboard

**You do not need a Census API key to run the dashboard.** The repository includes the prepared datasets and geographic files required by the app in app/data/. 

1. Install R and RStudio. This project was made with R version 4.6.1 and tidyverse version 2.0.0. It also needs ggplot2 3.5.0 or newer.
2. Install the required packages: install.packages(c("shiny", "tidyverse", "sf"))
3. Open the .Rproj file in RStudio and restart R (Session > Restart R).
4. Open app/app.R and select Run App.

## Option 2: Reproduce the Data and Figures

1. Install R and these packages: install.packages(c("tidyverse", "tidycensus", "sf", "tigris", "shiny")). This project was made with R version 4.6.1 and tidyverse version 2.0.0. It also needs ggplot2 3.5.0 or newer.
2. Set up a Census API key (see section "Census API Key Setup)
3. Open the .Rproj file in Rstudio and restart R (Session > Restart R).
4. Run the scripts in order: scripts/01_import.R, 02_merge.R, 03_figures.R, and 04_maps.R.
5. Open app/app.R and click "Run App" to see the dashboard 

### Census API Key Setup

The ACS download portion of 01_import.R requires a free Census API key 
 
1. Obtain a Census API key from the [U.S. Census Bureau API Key Registration Page](https://api.census.gov/data/key_signup.html).
2. Register the key in R using the following commands in the CONSOLE (not the script):

library(tidycensus) 
census_api_key("YOUR_API_KEY_HERE", install = TRUE) 

3. Restart RStudio before running the import script 

## What does each script do? 
- 01_import.R downloads the ACS data, reads the three manually prepared NJDOE CSV files, keeps only the "All Students" group, and saves the cleaned files in data/.
- 02_merge.R combines the cleaned ELA and Math files into data/schools_merged.csv
- 03_figure.R makes the figures saved in output/.
- 04_maps.R downloads the Census boundary files, joins the ACS tract data to the tract shapes, and saves the map files (.gpkg).
- app/app.R is the Shiny dashboard

## What is in each folder? 
- data/ contains the manually prepared NJDOE CSV files, school_locations.csv, and the cleaned and merged files made by the scripts. The original NJDOE Excel files are kept on a local computer but are not on GitHub (because of the large file size)
- scripts/ contain all the R scripts, and are meant to be run in order by number
- output/ contains the figures made by 03_figures.R
- app/ contains the Shiny dashboard (ap.R), manifest.json and the rsconnect/ folder
  - manifest.json lists the R packages needed to run the dashboard when published online
  - rsconnect/ stores information about the dashboard's online publication so it can be updated/published again
  - app/data/ contains copies of the prepared CSV and geographic files used to create the dashboard (this also allows the dashboard to run without downloading the ACS data

## Manually Preparing the Data

The following changes were made manually to prepare the NJDOE data for use in R. 

### ELA Data
- Used the 'ELAPerformanceByTest' sheet in Database_SchoolDetail
- Removed the first three rows containing introductory/header information
- Removed the final row which indicated the end of the worksheet
- Changed all columns to lower snakecase (e.g. School Code to school_code)
- Filtered the data to include only the 2024-2025 school year
- Filtered the data to include only grades 3, 4, and 5
- Filtered the data to include only Evesham Township School District (filtered column district_name (after converting to lower snakecase) and its six elementary schools (school_name)
  - The schools are as follows: Helen L Beeler, Robert B Jaggard School, J Harold Van Zant, Marlton Elementary, Frances DeMasi Elementary School, and Richard L Rice School)
- Removed percentage signs, so 68.4% became 68.4
- Saved as a .csv

### Math Data
- Used the 'MathPerformanceByTest' sheet in Database_SchoolDetail
- Removed the first three rows containing introductory/header information
- Removed the final row which indicated the end of the worksheet
- Changed all columns to lower snakecase (i.e. School Code to school_code)
- Filtered the data to include only the 2024-2025 school year
- Filtered the data to include only grades 3, 4, and 5
- Filtered the data to include only Evesham Township School District (filtered column district_name (after converting to lower snakecase) and its six elementary schools (school_name)
  - The schools are as follows: Helen L Beeler, Robert B Jaggard School, J Harold Van Zant, Marlton Elementary, Frances DeMasi Elementary School, and Richard L Rice School)
- Removed percentage signs, so 68.4% became 68.4
- Saved as a .csv

### Student Growth Trends Data
- Used the 'StudentGrowthTrends' sheet in Database_SchoolDetail
- Removed the first three rows containing introductory/header information
- Removed the final row which indicated the end of the worksheet
- Changed all columns to lower snakecase (i.e. School Code to school_code)
- Filtered the data to include only the 2024-2025 school year
- Filtered the data to include only Evesham Township School District (filtered column district_name (after converting to lower snakecase) and its six elementary schools (school_name)
  - The schools are as follows: Helen L Beeler, Robert B Jaggard School, J Harold Van Zant, Marlton Elementary, Frances DeMasi Elementary School, and Richard L Rice School)
- Saved as a .csv

### School Locations Data
- Used the 'HeaderContact' sheet in Database_SchoolDetail
- Removed the first three rows containing introductory/header information
- Removed the final row which indicated the end of the worksheet
- Changed all columns to lower snakecase (i.e. School Code to school_code)
- Filtered the data to include only Evesham Township School District (filtered column district_name (after converting to lower snakecase) and its six elementary schools (school_name))
  - The schools are as follows: Helen L Beeler, Robert B Jaggard School, J Harold Van Zant, Marlton Elementary, Frances DeMasi Elementary School, and Richard L Rice School)  
- Kept the school_name, school_address, and city_state_zip and copied the street address and the city/state/zip into one cell for each school, separated by a comma (e.g. 60 Caldwell Ave/Marlton NJ 08053 becomes 60 Caldwell Ave, Marlton NJ 08053)

Then: 
- Opened the Census Geocoder, and then the tab titled, "Find Geographies Using One Line Address"
- Entered each of the six addresses in the "One Line Address" box
- Benchmark: Public_AR_Current, Vintage: ACS2024_Current
- Copied the coordinates returned. X is the longitude and Y is the latitude
- Saved as data/school_locations.csv: six rows with four variables (school_name, address, latitude, longitude)

## ACS Data

The ACS data was retrieved and prepared in R using the 'tidycensus' package. The ACS did not need to be edited in Excel beforehand. The R code keeps the three estimates and the rows for the places below. 

### Selecting Variables

Three variables were used for the analysis 
- 'B19013_001': Median household income
- 'B25077_001': Median value of owner-occupied housing units
- 'B25064_001': Median gross rent

These variables were stored in a vector named 'acs_variables' and passed into each 'get_acs()' function. The 'output = "wide"' argument was used to return one row per place, with an estimate column ending in E and a margin-of-error column ending in M for each variable.

### Geographic Data

Four separate datasets were retrieved using 'get_acs()'. Each dataset used the 2024 ACS five-year estimates ('year = 2024', 'survey = 'acs5"'). These are the comparison medians shown in the subtitle of Map 2. 

**1. New Jersey** 
- Geography: State
- State Identifier: NJ
- Retrieved the selected ACS variables for NJ
- Added a 'Geography' column identifying the dataset as "New Jersey"

**2. Burlington County** 
- Geography: County
- State: NJ
- GEOID: 34005
- Filtered the county dataset to keep only Burlington County
- Added a 'Geography' column to identify the dataset as "Burlington County".

**3. Evesham Township** 
- Geography: County subdivision
- State: NJ
- County: Burlington
- GEOID: 3400522110
- Filtered the county subdivision dataset to keep only Evesham Township
- Added a 'Geography' column to identify the dataset as "Evesham Township"

The three one-row tables are stacked into data/acs_comparison.csv (has three rows). 

Census tracts for Burlington County were downloaded the same way and saved as data/acs_tracts.csv. Map 2 uses the tracts that intersect Evesham Township. ACS estimates describe the whole tract, including any part outside of the township. 

## Who made it, and when was it last updated? 
Jenna Needham, 12/15/2026
