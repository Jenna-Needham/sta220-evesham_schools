# scripts/03_figure.R

# This script makes the saved figures for the output/ folder
# These use the same design as the figures in the Shiny app (app/app.R)

# Figure 1: ELA and Math proficiency by school with one figure per grade
# Figure 2: median student growth percentile by school 

# Run 02_merge.R first 

# Packages and Load the Data ---------------------------------------------------

library(tidyverse)

# Merged ELA/Math data 

schools_merged <- read_csv(
  "data/schools_merged.csv",
  col_types = cols(school_code = col_character())
)

# Three checks (expect 18 rows and 10 columns) 
dim(schools_merged)
names(schools_merged)
summary(schools_merged)

# Growth data

growth_clean <- read_csv(
  "data/growth_clean.csv",
  col_types = cols(school_code = col_character())
)

# Three checks (expect six rows and seven columns) 
dim(growth_clean)
names(growth_clean)
summary(growth_clean)


# Figure 1: Proficiency Data ------------------------------------------------------------

# Prepare the Proficiency Data ------------------------------------------------------------

# One row per school, grade, and subject. Expect 36 rows (18 rows x 2 subjects) and 10 merged columns

schools_long <- schools_merged |>
  pivot_longer(
    cols = c(ela_proficient, math_proficient),
    names_to = "subject",
    values_to = "proficiency"
  ) |>
  mutate(
    subject = ifelse(subject == "ela_proficient", "ELA", "Math"),
    state_proficiency = ifelse(subject == "ELA", ela_state, math_state)
)

# Check data
dim(schools_long)
names(schools_long)
summary(schools_long)

# Expect 18 rows for ELA and 18 rows for Math
schools_long |>
  count(subject)

# Create statewide benchmarks (expect 6 rows: 3 grades x 2 subjects)

state_lines <- schools_long |>
  distinct(grade_test, subject, state_proficiency)

state_lines
  

# Figure 1, Grade 3 ------------------------------------------------------------

# Schools are ordered by their average ELA and Math proficiency 
# na.rm = TRUE only affects the ordering, and a result that NJDOE did not report stays as NA 
# so the school has no bar for that subject 

grade3 <- schools_long |>
  filter(grade_test == "Grade 3") |>
  group_by(school_name) |>
  mutate(
    avg_proficiency = mean(proficiency, na.rm = TRUE) # combines ELA and math proficiency to get average
  ) |>
  ungroup() |>
  mutate(
    school_name = fct_reorder(school_name, avg_proficiency)
  )

# The statewide rate for each subject, expect 2 rows (one ELA and one math)

grade3_state <- state_lines |>
  filter(grade_test == "Grade 3")

# Create figure

fig_grade3 <- ggplot(
  grade3, 
  aes(x = proficiency, y = school_name, fill = subject) 
) +
  geom_col(position = "dodge") + # dodge places the bars next to each other
  geom_vline( # this is the benchmark line
    data = grade3_state, 
    aes(xintercept = state_proficiency, linetype = subject), # linetype tells R to use different lines for ELA and Math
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
    title = "Grade 3 ELA and Math Proficiency Across Evesham Schools",
    subtitle = "Each bar is one school. Schools are ordered by average ELA and Math proficiency", 
    x = "Students Meeting or Exceeding Expectations (%)",
    y = "Elementary School",
    caption = "Source: New Jersey Department of Education (NJDOE), 2024-2025 School Performance Reports.\nVertical lines are the New Jersey statewide rates for Grade 3.", 
    fill = "Subject", 
  )

fig_grade3

# Figure 1, Grade 4 ------------------------------------------------------------

grade4 <- schools_long |>
  filter(grade_test == "Grade 4") |>
  group_by(school_name) |>
  mutate(
    avg_proficiency = mean(proficiency, na.rm = TRUE)
  ) |>
  ungroup() |>
  mutate(
    school_name = reorder(school_name, avg_proficiency)
  )

# Statewide Benchmark (expect two rows, one ELA and one Math)

grade4_state <- state_lines |>
  filter(grade_test == "Grade 4")

# Create figure 

fig_grade4 <- ggplot( 
  grade4, 
  aes(x = proficiency, y = school_name, fill = subject)
) +
  geom_col(position = "dodge") + 
  geom_vline(
    data = grade4_state, 
    aes(xintercept = state_proficiency, linetype = subject), 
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
    title = "Grade 4 ELA and Math Proficiency Across Evesham Schools",
    subtitle = "Each bar is one school. Schools are ordered by average ELA and Math proficiency", 
    x = "Students Meeting or Exceeding Expectations (%)",
    y = "Elementary School",
    caption = "Source: New Jersey Department of Education (NJDOE), 2024-2025 School Performance Reports.\nVertical lines are the New Jersey statewide rates for Grade 4.",
    fill = "Subject",
) 

fig_grade4

# Figure 1, Grade 5 ------------------------------------------------------------

grade5 <- schools_long |>
  filter(grade_test == "Grade 5") |>
  group_by(school_name) |>
  mutate(
    avg_proficiency = mean(proficiency, na.rm = TRUE)
  ) |>
  ungroup() |>
  mutate(
    school_name = reorder(school_name, avg_proficiency)
  )

# Statewide Benchmark (expect two rows, one ELA and one Math)

grade5_state <- state_lines |>
  filter(grade_test == "Grade 5")

# Create figure

fig_grade5 <- ggplot(
  grade5, 
  aes(x = proficiency, y = school_name, fill = subject)
) +
  geom_col(position = "dodge") + 
  geom_vline(
    data = grade5_state, 
    aes(xintercept = state_proficiency, linetype = subject), 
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
    title = "Grade 5 ELA and Math Proficiency Across Evesham Schools",
    subtitle = "Each bar is one school. Schools are ordered by average ELA and Math proficiency", 
    x = "Students Meeting or Exceeding Expectations (%)",
    y = "Elementary School",
    caption = "Source: New Jersey Department of Education (NJDOE), 2024-2025 School Performance Reports.\nVertical lines are the New Jersey statewide rates for Grade 5.",
    fill = "Subject"
)

fig_grade5


# Figure 2: Student Growth ------------------------------------------------------------

# Prepare the Data ------------------------------------------------------------

# One row per school and subject, expect 12 rows (6 schools x 2 subjects) and 7 columns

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
      subject == "ela_median_student_growth_percentile_school", "ELA", "Math")
    )

# Three checks
dim(growth_long)
names(growth_long)
summary(growth_long)

# Expect six rows for ELA and six for Math

growth_long |> 
  count(subject)

# Create Figure

# Schools are ordered by the average of their ELA and Math mSGP 

growth_plot <- growth_long |>
  group_by(school_name) |>
  mutate(
    avg_growth = mean(growth, na.rm = TRUE)
  ) |>
  ungroup() |>
  mutate(
    school_name = reorder(school_name, avg_growth)
  )

# The shaded portion is the 35th to 65th percentile. NJDOE considers an individual student's growth 
# percentile as "typical" in this range. Here it is only a reference range for the medians of each school and not 
# an official rating of a school 

fig_growth <- ggplot(
  growth_plot, 
  aes(x = growth, y = school_name, fill = subject)
) + 
  annotate( # this will create the shaded NJDOE benchmark on the graph
    "rect", 
    xmin = 35, 
    xmax = 65, 
    ymin = -Inf,
    ymax = Inf, 
    fill = "gray85", 
    alpha = 0.5 # this makes the gray shading transparent 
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

fig_growth

# Save the figures ------------------------------------------------------------

ggsave("output/grade3_performance.png", fig_grade3, width = 10, height = 6)
ggsave("output/grade4_performance.png", fig_grade4, width = 10, height = 6)
ggsave("output/grade5_performance.png", fig_grade5, width = 10, height = 6)
ggsave("output/student_growth.png", fig_growth, width = 10, height = 6)

