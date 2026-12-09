# app.R
# Evesham Township Elementary School Performance Dashboard 
# This app presents school performance, student growth, and ACS community characteristics
# Based on "Hello Shiny!" https://shiny.posit.co/r/gallery/start-simple/faithful/

library(shiny)
library(tidyverse)
library(sf)


# The Data ---------------------------------------------------------------------------------------

# Load cleaned data
schools_merged <- read_csv("data/schools_merged.csv")
growth_clean <- read_csv("data/growth_clean.csv")

# Load Map Data ---------------------------------------------------------------

nj_counties <- st_read("app/data/nj_counties.gpkg")
burlington <- st_read("app/data/burlington.gpkg")
evesham <- st_read("app/data/evesham.gpkg")
evesham_tracts <- st_read("app/data/evesham_tracts.gpkg")

# Prepare ELA and Math Proficiency Data -----------------------------------------

schools_long <- schools_merged |>
  pivot_longer(
    cols = c(ela_proficient, math_proficient),
    names_to = "subject",
    values_to = "proficiency"
  ) |>
  mutate(
    subject = ifelse(subject == "ela_proficient", "ELA", "Math"),
    proficiency = as.numeric(proficiency),
    state_proficiency = ifelse(
      subject == "ELA",
      as.numeric(ela_state),
      as.numeric(math_state)
    ),
    school_name = str_remove(school_name, " Elementary School")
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
    subject = ifelse(
      subject == "ela_median_student_growth_percentile_school",
      "ELA",
      "Math"
    ),
    growth = as.numeric(growth),
    school_name = str_remove(school_name, " Elementary School")
  )

# Prepare ACS Data for Map ----------------------------------------------------

acs_map_long <- evesham_tracts |>
  pivot_longer(
    cols = c(median_incomeE, median_home_valueE, median_rentE),
    names_to = "variable",
    values_to = "value"
  ) |>
  mutate(
    variable = recode(
      variable,
      median_incomeE = "Median Household Income",
      median_home_valueE = "Median Owner-Occupied Home Value",
      median_rentE = "Median Gross Rent"
    )
  )

# The UI (what the reader sees) ------------------------------------------------------------------

ui <- fluidPage(
  
  titlePanel("Evesham Township Elementary School Performance Dashboard"),
  
  p("For: Evesham Township families, residents, and community members 
    interested in understanding elementary school performance."),
  
  p("The decision: This dashboard is designed to help readers compare
    school-level academic proficiency and student growth across Evesham 
    Township's six elementary schools and identify areas for further research"),
  
  # Map 1  -----------------------------------------------------------------------
  
  h3("Map 1. Evesham Township's Location in New Jersey"),
  
  plotOutput(outputId = "map_1"),
  
  p("This map shows the location of Evesham Township within Burlington County
    and New Jersey."),
  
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
  
  p("This map compares three community characteristics across the 19 census tracts that intersect Evesham Township using the 
    2024 American Community Survey (ACS) five-year estimates. The measures include median household income, median owner-occupied home value, and 
    median gross rent. Darker shading on the map represents higher estimates.
    
    Source: U.S. Census Bureau, 2024 American Community Survey (ACS) five-year estimates"),
  
  # Figure 1 -----------------------------------------------------------------------
  
  selectInput(
    inputId = "pick",
    label = "Select a grade:",
    choices = c("Grade 3", "Grade 4", "Grade 5")
  ),
  
  h3("Figure 1. ELA and Math Proficiency Rates Vary Across Evesham Elementary Schools and Grade Levels"),
  
  plotOutput(outputId = "fig_1"),
  
  p("This figure compares the percentage of students meeting or exceeding expectations in ELA and Math across
    the six Evesham Township elementary schools for the selected grade level. The dashed vertical line represents
    statewide ELA proficiency, while the dotted vertical line represents statewide Math proficiency. Results reflect the
    'All Students' group for the 2024-2025 school year."),
  
  # Figure 2 -----------------------------------------------------------------------
  
  h3("Figure 2. Student Growth Patterns Differ Between ELA and Math Across Evesham Elementary Schools"),
  plotOutput(outputId = "fig_2"),
  p("This figure compares the median student growth percentiles in ELA and Math across the six Evesham Township elementary schools. 
    The dashed vertical lines identify the boundaries of NJDOE's typical student growth range, shown by the shaded area. These measures
    provide an additional perspective on academic performance by examining student progress relative to peers with similar prior test 
    scores."),
  
  h3("What this dashboard cannot tell you"),
  p("The data used is able to provide school-level summaries of academic performance and student growth for the 
    2024-2025 school year. However, the data does not provide information about individual student outcomes 
    or explain the reasons for differences between the schools. The proficiency growth measures capture different 
    aspects of student academic performance and should not be interpreted as a single measure of a school's 
    quality. Plus, the student growth data is presented at the school level rather than by grade. Both datasets
    only use the 'All Students' group, and does not provide comparisons between or across subgroups.")
  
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
        caption = "Source: U.S. Census Bureau, 2024 Cartographic Boundary Files."
      ) +
      theme_void()
    
  })
  
  # Map 2: ACS Census Tract Data -----------------------------------------------
  
  output$map_2 <- renderPlot({
    
    map_data <- acs_map_long |>
      filter(variable == input$acs_variable)
    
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
        caption = "Source: U.S. Census Bureau, 2024 American Community Survey (ACS) five-year estimates. 
        Census tract boundaries are from the 2024 Cartographic Boundary Files."
      ) +
      theme_void()
    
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
        school_name = reorder(school_name, avg_proficiency)
      )
    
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
        caption = "Dashed line: Statewide ELA proficiency. Dotted line: Statewide Math proficiency. Source: NJDOE, 2024-2025 School Performance Reports.",
        fill = "Subject"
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
        school_name = reorder(school_name, avg_growth)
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
        
        Source: NJDOE, 2024-2025 School Performance Reports.",
        fill = "Subject"
      )
    
  })
}


# Run the App ------------------------------------------------------------------------------------

shinyApp(ui = ui, server = server)
