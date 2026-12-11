# app.R
# Evesham Township Elementary School Performance Dashboard 
# This app presents school performance, student growth, and ACS community characteristics
# Based on "Hello Shiny!" https://shiny.posit.co/r/gallery/start-simple/faithful/

library(shiny)
library(tidyverse)
library(sf)

# Load the data -------------------------------------------------------------

# Codes stay as text so leading zeros are not lost

schools_merged <- read_csv(
  "data/schools_merged.csv",
  col_types = cols(school_code = col_character())
)

growth_clean <- read_csv(
  "data/growth_clean.csv",
  col_types = cols(school_code = col_character())
)

acs_comparison <- read_csv(
  "data/acs_comparison.csv",
  col_types = cols(GEOID = col_character())
)


# Load the map data ---------------------------------------------------------

nj_counties <- read_sf("data/nj_counties.gpkg")
burlington <- read_sf("data/burlington.gpkg")
evesham <- read_sf("data/evesham.gpkg")
evesham_tracts <- read_sf("data/evesham_tracts.gpkg")
schools_sf <- read_sf("data/schools_sf.gpkg")

# Prepare ELA and Math Proficiency Data -----------------------------------------

# One row per school, grade, and subject

schools_long <- schools_merged |>
  pivot_longer(
    cols = c(ela_proficient, math_proficient),
    names_to = "subject",
    values_to = "proficiency"
  ) |>
  mutate(
    subject = ifelse(subject == "ela_proficient", "ELA", "Math"),
    state_proficiency = if_else(subject == "ELA", ela_state, math_state)
)
    
# Prepare Student Growth Data --------------------------------------------------

growth_long <- growth_clean |>
  pivot_longer(
    cols = c(
      ela_median_student_growth_percentile_school,
      math_median_student_growth_percentile_school
    ),
    names_to = "subject",
    values_to = "growth"
  ) |>
  mutate(
    subject = if_else(subject == "ela_median_student_growth_percentile_school", "ELA", "Math")
  )

# Prepare ACS Data for Map ----------------------------------------------------

acs_map_long <- evesham_tracts |>
  pivot_longer(
    cols = c(median_incomeE, median_home_valueE, median_rentE),
    names_to = "variable",
    values_to = "value"
  ) |>
  mutate(
    variable = case_when(
      variable == "median_incomeE" ~ "Median Household Income",
      variable == "median_home_valueE" ~ "Median Owner-Occupied Home Value",
      variable == "median_rentE" ~ "Median Gross Rent"
    )
  )

# The same three estimates for New Jersey, Burlington County and Evesham Township
# These are the benchmarks for the Map 2 caption 

acs_benchmarks <- acs_comparison |>
  pivot_longer(
    cols = c(median_incomeE, median_home_valueE, median_rentE),
    names_to = "variable",
    values_to = "estimate"
  ) |>
  mutate(
    variable = case_when(
      variable == "median_incomeE" ~ "Median Household Income",
      variable == "median_home_valueE" ~ "Median Owner-Occupied Home Value",
      variable == "median_rentE" ~ "Median Gross Rent"
    )  
)

# The UI (what the reader sees) ------------------------------------------------------------------

ui <- fluidPage(
  
  titlePanel("Evesham Township Elementary Schools: Academic Performance, Student Growth, and Community Characteristics"),
  
  p(HTML("<b>Audience:</b> Evesham Township families, residents, and community members interested in comparing elementary school 
    performance and understanding local community characteristics")),
  
  p(HTML("<b>The decision:</b> How can Evesham Township families and residents compare school-level academic proficiency and student 
         growth across the township's six elementary schools and use geographic information to inform further questions about its education?")),
  
  # Map 1  -----------------------------------------------------------------------
  
  h3("Map 1. Evesham Township's Location in New Jersey"),
  
  plotOutput(outputId = "map_1"),
  
  p("Evesham Township is highlighted in orange within Burlington County, which is highlighted in blue within New Jersey. This map provides 
    geographic context for the community and school information presented in the dashboard."),
  
  # Map 2 -----------------------------------------------------------------------
  
  h3("Map 2. Community Characteristics Across Evesham Township Census Tracts"),
  
  selectInput(
    inputId = "acs_variable",
    label = "Select an ACS variable:",
    choices = c(
      "Median Household Income",
      "Median Owner-Occupied Home Value",
      "Median Gross Rent"
    )
  ),
  
  plotOutput(outputId = "map_2"),
  
  p("This map displays selected community and housing estimates across census tracts that intersect Evesham Township. Use the dropdown
  menu to view median household income, median owner-occupied home value, or median gross rent. Darker shading represents higher estimates, while 
  the black points and labels identify the locations of the six public elementary schools. Although the census tract shapes are clipped only for Evesham 
  Township, the ACS estimates describe the entire census tract, including any areas outside the township."),
  
  # Figure 1 -----------------------------------------------------------------------
  
  h3("Figure 1. ELA and Math Proficiency Rates Vary Across Evesham Elementary Schools and Grade Levels"),
  
  selectInput(
    inputId = "pick",
    label = "Select a grade:",
    choices = c("Grade 3", "Grade 4", "Grade 5")
  ),
  
  plotOutput(outputId = "fig_1"),
  
  p("This figure compares the percentage of students meeting or exceeding expectations in ELA and Math across
    the six Evesham Township elementary schools for the selected grade level. The dashed vertical line represents
    statewide ELA proficiency, while the dotted vertical line represents statewide Math proficiency. Results reflect the
    'All Students' group for the 2024-2025 school year."),
  
  # Figure 2 -----------------------------------------------------------------------
  
  h3("Figure 2. Student Growth Patterns Differ Between ELA and Math Across Evesham Elementary Schools"),
  plotOutput(outputId = "fig_2"),
  p("This figure compares school-level median student growth percentiles (mSGPs) in ELA and math across the six elementary schools. Growth is 
    only reported for grades 4 and 5 because a student needs a prior year's test score in order to calculate the percentile. Testing starts in Grade 3. 
    A student's growth percentile compares their academic progress from one year to the next with that of peers who had similar prior test scores, and a school's mSGP is the 
    middle value among its students' growth percentiles. In other words, half of a school's students had growth at or above that number."),
    
  p("NJDOE considers growth below 35 low, growth from 35 to 65 typical, and growth above 65 to be high, and the shaded area marks this range. Schools are ordered by the average of their 
    ELA and math mSGPs. The dashed vertical lines mark the lower and upper boundaries of the typical growth range. Results reflect the 'All Students' group for the 2024-2025 school year."),
  
  h3("What this dashboard cannot tell you"),
  
  p("The dashboard provides school-level summaries of academic performance and student growth for the 2024-2025 school year. It describes what the data shows, but not why the schools differ, and
    it does not provide information about individual student outcomes."),

  p("Profiency and growth measure different aspects of student performance, and neither is a single measure of a school's quality. Growth is also only reported for each school as a whole and only for
    grades 4 and 5."),
  
  p("The results come from a single school year, so the dashboard cannot show whether a school is improving/declining over time."),
  
  p("Map 2 shows census tracts, not school attendance zones, so it cannot tell you which school a child should attend.")

)

# The Server (how the figures are made) ----------------------------------------------------------

server <- function(input, output) {
  
  # Map 1: New Jersey location map
  
  output$map_1 <- renderPlot({
    
    ggplot(nj_counties) +
      geom_sf(
        fill = "gray95",
        color = "gray70"
      ) +
      geom_sf(
        data = burlington,
        fill = "lightblue",
        color = "steelblue"
      ) +
      geom_sf(
        data = evesham,
        fill = "orange",
        color = "darkorange"
      ) +
      labs(
        title = "Evesham Township Is Located in Burlington County, New Jersey",
        caption = "Source: U.S. Census Bureau, 2024 Cartographic Boundary Files.",
        alt = "Map of New Jersey's 21 counties. Burlington County is shaded blue, and Evesham Township is shaded orange within it."
      ) +
      theme_void()
    
  })
  
  # Map 2: ACS Census Tract Data -----------------------------------------------
  
  output$map_2 <- renderPlot({
    
    map_data <- acs_map_long |>
      filter(variable == input$acs_variable)
    
    # Medians for New Jersey, Burlington County, and Evesham Township
    
    benchmarks <- acs_benchmarks |>
      filter(variable == input$acs_variable)
    
    benchmark_text <- paste0(
      benchmarks$Geography, ": ", scales::dollar(benchmarks$estimate), 
      collapse = "; "
    )
    
    ggplot(map_data) +
      geom_sf(aes(fill = value), color = "white") +
      geom_sf(
        data = schools_sf,
        color = "black",
        size = 2
      ) +
      geom_sf_text(
        data = schools_sf,
        aes(label = school_label),
        size = 4,
        nudge_y = 0.005
      ) +
      scale_fill_gradient(
        low = "lightblue",
        high = "steelblue",
        labels = scales::label_dollar(),
        name = "ACS Median Estimate (USD)"
      ) +
      coord_sf(datum = NA) +
      labs(
        title = paste(input$acs_variable, "Across Evesham Census Tracts"),
        subtitle = paste0(
          "Comparison: ",
          benchmark_text
        ),
        caption = paste(
          "Sources: U.S. Census Bureau, 2024 ACS five-year estimates (2020-2024); 2024 Cartographic Boundary Files."
        ),
        alt = paste0(
          "Map of the census tracts in Evesham Township shaded by ", tolower(input$acs_variable), 
          ". Darker blue shading means a higher estimate. The six elementary schools are labeled with black points."
        )
      ) +
      theme_void() +
      theme(
        plot.caption = element_text(hjust = 0.5),
        plot.caption.position = "plot"
      )
    
  })
  
  
  # Figure 1: ELA and Math Proficiency -------------------------------------------
  
  output$fig_1 <- renderPlot({
    
    fig_data <- schools_long |>
      filter(grade_test == input$pick) |>
      group_by(school_name) |>
      mutate(
        avg_proficiency = mean(proficiency, na.rm = TRUE)
      ) |>
      ungroup() |>
      mutate(
        school_name = fct_reorder(school_name, avg_proficiency)
      )
    
    # The statewide rate for each subject
    
    state_lines <- fig_data |>
      distinct(subject, state_proficiency)
    
    ggplot(
      fig_data,
      aes(x = proficiency, y = school_name, fill = subject)
    ) +
      geom_col(position = "dodge") +
      geom_vline(
        data = state_lines,
        aes(
          xintercept = state_proficiency,
          linetype = subject
        ),
        color = "black",
        linewidth = 0.9
      ) +
      scale_linetype_manual(
        values = c("ELA" = "dashed", "Math" = "dotted"),
        name = "Statewide Benchmark"
      ) +
      scale_x_continuous(
        limits = c(0, 100),
        breaks = seq(0, 100, 20)
      ) +
      labs(
        title = paste(input$pick, "ELA and Math Proficiency Across Evesham Schools"),
        subtitle = "Schools are ordered by average ELA and Math proficiency.",
        x = "Students Meeting or Exceeding Expectations (%)",
        y = "Elementary School",
        caption = "Source: New Jersey Department of Education (NJDOE), 2024-2025 School Performance Reports
        Vertical benchmark lines represent the corresponding New Jersey statewide proficiency rates for the selected grade",
        fill = "Subject",
        alt = paste0(
          "Horizontal bar chart of ", input$pick, " ELA and Math proficiency. Each pair of bars is one of Evesham's six elementary schools, ",
          "ordered from lowest to highest average. Dashed and dotted vertical lines mark the New Jersey statewide ELA and Math rates."
        )
      )
    
  })
  
  
  # Figure 2: Student Growth -----------------------------------------------------
  
  output$fig_2 <- renderPlot({
    
    fig_data <- growth_long |>
      group_by(school_name) |>
      mutate(
        avg_growth = mean(growth, na.rm = TRUE)
      ) |>
      ungroup() |>
      mutate(
        school_name = fct_reorder(school_name, avg_growth)
      )
    
    ggplot(
      fig_data,
      aes(x = growth, y = school_name, fill = subject)
    ) +
      annotate(
        "rect",
        xmin = 35,
        xmax = 65,
        ymin = -Inf,
        ymax = Inf,
        fill = "gray85",
        alpha = 0.5
      ) +
      geom_col(position = "dodge") +
      geom_vline(
        xintercept = c(35, 65),
        linetype = "dashed",
        color = "gray40"
      ) +
      scale_x_continuous(
        limits = c(0, 100),
        breaks = seq(0, 100, 20)
      ) +
      labs(
        title = "Student Growth Patterns Differ Between ELA and Math Across Evesham Schools",
        x = "Median Student Growth Percentile (mSGP)",
        y = "Elementary School",
        caption = "The dashed vertical lines represent the lower (35th percentile) and upper (65th percentile) boundaries 
        of NJDOE's typical student growth range, represented by the shaded area (35th-65th percentiles). Values below this range
        indicate lower student growth relative to peers, while values above this range indicate higher student growth. The mSGP is
        the median of students' individual growth percentile relative to peers with similar prior test scores. It is not a percentage 
        increase in test scores. 
        
        Source: NJDOE, 2024-2025 School Performance Reports (ONLY Grades 4 and 5)",
        fill = "Subject",
        alt = "Horizontal bar chart of median student growth percentiles in ELA and Math. Each pair of bars is one of Evesham's six elementary schools, 
        ordered from lowest to highest average. A gray band marks the 35th to 65th percentile range, which NJDOE considers typical student growth. Dashed vertical lines mark the lower and upper boundaries of that range."
      )
  })
}

# Run the App ------------------------------------------------------------------------------------

shinyApp(ui = ui, server = server)
