# app.R
# A base dashboard to edit for your final project. See "Using the Dashboard Template."
# Based on "Hello Shiny!" https://shiny.posit.co/r/gallery/start-simple/faithful/

library(shiny)
library(tidyverse)


# The Data ---------------------------------------------------------------------------------------

# Save your cleaned data in app/data/, then delete the # below.
# Yes, you will have cleaned data in two places in your repo.

# Load cleaned data
schools_merged <- read_csv("data/schools_merged.csv")
growth_clean <- read_csv("data/growth_clean.csv")


# Prepare Math Proficiency Data ------------------------------------------------

schools_long <- schools_merged |>
  pivot_longer(
    cols = c(ela_proficient, math_proficient),
    names_to = "subject",
    values_to = "proficiency"
  ) |>
  mutate(
    subject = ifelse(subject == "ela_proficient", "ELA", "Math"),
    proficiency = as.numeric(proficiency),
    school_name = str_remove(school_name, " Elementary School")
  )

schools_long_math <- schools_long |>
  filter(subject == "Math")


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
    school_name = str_remove(school_name, "Elementary School")
  )

# The UI (what the reader sees) ------------------------------------------------------------------

ui <- fluidPage(
  
  titlePanel("Evesham Township Elementary School Performance Dashboard"),
  
  p("For: Evesham Township families, residents, and community members 
    interested in understanding elementary school performance."),
  
  p("The decision: This dashboard is desinged to help readers compare
    school-level academic proficiency and student growth across Evesham 
    Township's six elementary schools and identify areas for further research"),
  
  selectInput(inputId = "pick", label = "Pick one:", choices = c("Grade 3", "Grade 4", "Grade 5")),
  
  h3("Figure 1. ELA and Math Proficiency Rates Vary Across Evesham Elementary Schools and Grade Levels"),
  plotOutput(outputId = "fig_1"),
  p("This figure compares school-level ELA and Math proficiency rates across the six Evesham Township
    elementary schools. The dropdown menu allows readers to select Grade 3, Grade 4, or Grade 5 and compare
    proficiency rates between subjects and schools within each grade."),
  
  h3("Figure 2. Student Growth Patterns Differ Between ELA and Math Across Evesham Elementary Schools"),
  plotOutput(outputId = "fig_2"),
  p("This figure compares the median student growth percentiles in ELA and Math across the six Evesham Township
    elementary schools. These measures provide an additional perspective on academic performance by examining 
    student progress relative to peers with similar prior assessment scores."),
  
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
  
  # Figure 1: ELA and Math Proficiency
  
  output$fig_1 <- renderPlot({
    
    fig_data <- schools_long |>
      filter(grade_test == input$pick)
    
    ggplot(
      fig_data,
      aes(x = proficiency, y = school_name, fill = subject)
    ) +
      geom_col(position = "dodge") +
      labs(
        title = paste(input$pick, "ELA and Math Proficiency Across Evesham Schools"),
        x = "Proficiency (%)",
        y = "Elementary School",
        caption = "Source: NJDOE, 2024–2025 School Performance Reports",
        fill = "Subject"
      )
    
  })
  
  
  # Figure 2: Student growth
  # Add vertical benchmark line at 50% 
  
  output$fig_2 <- renderPlot({
    
    ggplot(
      growth_long,
      aes(x = growth, y = school_name, fill = subject)
    ) +
      geom_col(position = "dodge") +
      geom_vline(xintercept = 50, color = "red", linetype = "dashed", size = 1) +
      labs(
        title = "Median Student Growth Across Evesham Schools",
        x = "Median Student Growth Percentile (%)",
        y = "Elementary School",
        caption = "Source: NJDOE, 2024–2025 School Performance Reports",
        fill = "Subject"
      )
    
  })
  
}


# Run the App ------------------------------------------------------------------------------------

shinyApp(ui = ui, server = server)
