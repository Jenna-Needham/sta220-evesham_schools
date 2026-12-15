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
    n = ifelse(subject == "ELA", ela_valid_scores, math_valid_scores),
    state_proficiency = ifelse(subject == "ELA", ela_state, math_state)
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
# These are the benchmarks for the Map caption 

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
  
  p(HTML("<b>Audience:</b> Evesham Township families, parents, residents, and community members who are interested in comparing
         academic proficiency and student growth across the township's six public elementay schools and understanding local community 
         characteristics.")),
  
  p(HTML("<b>The decision:</b> How can Evesham Township families and residents use school-level academic proficiency and student growth 
         results to compare the township's six elementary schools, while also exploring local community and housing characteristics?")),

  
  # Figure 1 -----------------------------------------------------------------------
  
  h3("Figure 1. DeMasi and Jaggard Have the Highest ELA and Math Proficiency Rates Across Schools"),
  
  selectInput(
    inputId = "pick",
    label = "Select a grade",
    choices = c("Grade 3", "Grade 4", "Grade 5")
  ),
  
  plotOutput(outputId = "fig_1"),
  
  p("This figure compares the percentage of students meeting or exceeding expectations in ELA and Math across
    the six Evesham Township elementary schools for the selected grade level. Each bar represents the percentage of valid test scores meeting or exceeding expectations. The labels show the number of
    valid scores (n) contributing to each school's proficiency rate. The vertical reference lines represent New Jersey's statewide proficiency rates for the selected grade and subject. Results reflect the 
    'All Students' group for the 2024-2025 school year. The tests used were the New Jersey State Learning Assessment (NJSLA) and Dynamic Learning maps (DLM)."),
  
  p(HTML("<b>Key Takeaways:</b> The school with the highest proficiency rate depends on the grade and subject. In Grade 3, Jaggard has the highest ELA proficiency rate, while DeMasi
         has the highest Math rate. In Grades 4 and 5, DeMasi has the highest rates in both subjects. This means that schools' relative performance changes depending on which grade and subject
         are being examined.")),
  
  p("The statewide benchmark lines provide another point of comparison. A school can rank relatively high among the six schools but its performance should also be considered in relation to the corresponding
    New Jersey benchmark. Most schools across grades and subjects fall close to the average, so while there may be differences between the schools, schools generally score close to the average benchmark. However, 
    in Grade 5, some schools (notably Marlton Elementary) fall below the average."),
  
  # Figure 2 -----------------------------------------------------------------------
  
  h3("Figure 2. DeMasi Has Higher Median Growth Percentiles Than Other Evesham Schools in ELA and Math"),
  
  plotOutput(outputId = "fig_2"),
  
  p("This figure compares school-level median student growth percentiles (mSGPs) in ELA and math across the six elementary schools. Growth is 
    only reported for grades 4 and 5 because a student needs a prior year's test score from the NJSLA in order to calculate the percentile. Testing starts in Grade 3. 
    A student's growth percentile compares their academic progress from one year to the next with that of peers who had similar prior test scores, and a school's mSGP is the 
    middle value among its students' growth percentiles. In other words, half of a school's students had growth at or above that number."),
    
  p("NJDOE considers growth below 35 low, growth from 35 to 64 typical, and growth 65 or above to be high, and the shaded area marks this range. Schools are ordered by the average of their 
    ELA and math mSGPs. The dashed vertical lines mark the lower and upper boundaries of the typical growth range. Results reflect the 'All Students' group for the 2024-2025 school year."),
  
  p(HTML("<b>Key Takeaways:</b> DeMasi has the highest median growth percentiles, but no school reaches the high-growth range. 11 of the 12 school-subject results
         fall within NJDOE's typical range of the 35th to 64th percentiles. Richard L. Rice's ELA result is the only one below that range, while none of the schools' results
         exceeds the 64th percentile. Most schools are within the typical range, despite different proficiency scores.")),
  
  # Map -----------------------------------------------------------------------
  
  h3("Map 1. Neighborhood and Housing Characteristics Vary Across Evesham Census Tracts"),
  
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
  
  p(HTML("<b>Key Takeaways:</b> For median household income, darker shading appears in the southernmost and northeastern portions (near DeMasi) of 
         the township, while areas near Van Zant and Beeler have the lightest shading. For median owner-occupied home value, most areas have 
         consistent estimates close to the county and township average. However for median gross rent, most areas are consistent with the township
         average. Across the township as a whole, most tracts are relatively consistent with the township average, however DeMasi tends to include
         higher estimates, while Van Zant and Beeler have lower estimates.")),
 
  # Limitations -----------------------------------------------------------------------
   
  h3("What this dashboard cannot tell you"),
  
  p("The dashboard provides school-level summaries of academic performance and student growth for the 2024-2025 school year. It describes what the data shows, but not why the schools differ, and
    it does not provide information about individual student outcomes."),

  p("Proficiency and growth measure different aspects of student performance, and neither is a single measure of a school's quality. Proficiency is measured using the NJSLA and DLM, while growth rates are measured
  using the NJSLA in comparison to peers' and the student's prior NJSLA score. Growth is also only reported for each school as a whole and only for
    Grades 4 and 5, and the NJDOE does not provide the number of student scores that contribute to the median."),
  
  p("The results come from a single school year, so the dashboard cannot show whether a school is improving/declining over time. They also reflect the 'All Students' group and do not show whether performance
    differs across student demographic groups."),
  
  p("The map displays census tracts rather than school attendance zones, so it cannot identify which school a child should attend, and the estimates should not be interpreted as characteristics of individual households or 
    school communities.")

)

# The Server (how the figures are made) ----------------------------------------------------------

server <- function(input, output) {
  
  # Map: ACS Census Tract Data -----------------------------------------------
  
  output$map_2 <- renderPlot({
    
    map_data <- acs_map_long |>
      filter(variable == input$acs_variable)
    
    # Medians for New Jersey, Burlington County, and Evesham Township
    
    benchmarks <- acs_benchmarks |>
      filter(variable == input$acs_variable)
    
    benchmark_text <- paste0(
      benchmarks$Geography, ": ", scales::dollar(benchmarks$estimate), # this formats the numbers into dollar amounts (instead of showing 82500 it shows as $82,500)
      collapse = "; " # tells R to combine all geographic comparisons into one string, separted with semicolons
    )
    
    ggplot(map_data) +
      geom_sf(aes(fill = value), color = "white") +
      geom_sf( # this adds the school locations
        data = schools_sf,
        color = "black",
        size = 2
      ) +
      geom_sf_text( # this labels the elementary schools
        data = schools_sf,
        aes(label = school_label),
        size = 4,
        nudge_y = 0.005
      ) +
      scale_fill_gradient( # this establishes the color scale of the map
        low = "lightblue",
        high = "steelblue",
        labels = scales::label_dollar(),
        name = "ACS Median Estimate (USD)"
      ) +
      coord_sf(datum = NA) + # this removes latitude and longitude from the map
      labs(
        title = paste("Neighborhood and Housing Characteristics Vary Across Evesham Census Tracts"),
        subtitle = paste0(
          "Comparison: ",
          benchmark_text
        ),
        caption = paste(
          "Sources: U.S. Census Bureau, 2024 ACS five-year estimates (2020-2024); 2024 Cartographic Boundary Files.\nCensus tract boundaries are clipped to Evesham Township for display, but the estimates represent the entire census tracts."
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
      geom_text( # this adds n values to each proficient score for each grade
        aes(label = paste0("n = ", n)),
        position = position_dodge(width = 0.9),
        hjust = -0.15,
        size = 3
      ) +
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
        title = paste(input$pick, "DeMasi and Jaggard Have the Highest ELA and Math Proficiency Rates Across Schools"),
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
        xmax = 64,
        ymin = -Inf,
        ymax = Inf,
        fill = "gray85",
        alpha = 0.5
      ) +
      geom_col(position = "dodge") +
      geom_vline(
        xintercept = c(35, 64),
        linetype = "dashed",
        color = "gray40"
      ) +
      scale_x_continuous(
        limits = c(0, 100),
        breaks = seq(0, 100, 20)
      ) +
      labs(
        title = "DeMasi Has the Highest Growth Percentiles, but No School Reaches the High-Growth Range",
        subtitle = "Schools are ordered by highest growth percentile.",
        x = "Median Student Growth Percentile (mSGP)",
        y = "Elementary School",
        caption = "The dashed vertical lines represent the lower (35th percentile) and upper (64th percentile) boundaries 
        of NJDOE's typical student growth range, represented by the shaded area (35th-64th percentiles). Values below this range
        indicate lower student growth relative to peers, while values above this range indicate higher student growth. The mSGP is
        the median of students' individual growth percentile relative to peers with similar prior test scores. It is not a percentage 
        increase in test scores. 
        
        Source: NJDOE, 2024-2025 School Performance Reports (ONLY Grades 4 and 5)",
        fill = "Subject",
        alt = "Horizontal bar chart of median student growth percentiles in ELA and Math. Each pair of bars is one of Evesham's six elementary schools, 
        ordered from lowest to highest average. A gray band marks the 35th to 64th percentile range, which NJDOE considers typical student growth. Dashed vertical lines mark the lower and upper boundaries of that range."
      )
  })
}

# Run the App ------------------------------------------------------------------------------------

shinyApp(ui = ui, server = server)
