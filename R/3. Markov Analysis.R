# Markov Chain Analysis
# Question: How does playing at home affect
# match outcomes and transitions between
# consecutive results?

# ===IMPORT PREPPED TRANSITION DATA===
transition_data <- read.csv(
  "output/transition_data.csv",
  stringsAsFactors = FALSE
)

#restore factors
transition_data$current_result <- factor(
  transition_data$current_result,
  levels = c("Win", "Draw", "Loss")
)

transition_data$next_result <- factor(
  transition_data$next_result,
  levels = c("Win", "Draw", "Loss")
)

transition_data$next_venue <- factor(
  transition_data$next_venue,
  levels = c("Home", "Away")
)

#===CREATE OVERALL TRANSITION MATRIX ===
overall_counts <- table(
  Previous = transition_data$current_result,
  Next = transition_data$next_result
)

overall_matrix <- prop.table(
  overall_counts,
  margin = 1
)

round(overall_matrix, 3)


#==CREATE HOME AND AWAY TRANSITION MATRICES===
#home
home_transitions <- transition_data[
  transition_data$next_venue == "Home",
]

home_counts <- table(
  Previous = home_transitions$current_result,
  Next = home_transitions$next_result
)

home_matrix <- prop.table(
  home_counts,
  margin = 1
)

round(home_matrix, 3)

#away
away_transitions <- transition_data[
  transition_data$next_venue == "Away",
]

away_counts <- table(
  Previous = away_transitions$current_result,
  Next = away_transitions$next_result
)

away_matrix <- prop.table(
  away_counts,
  margin = 1
)

round(away_matrix, 3)


#===COMPARE H & A PROBABILITIES===

transition_difference <- home_matrix - away_matrix

round(transition_difference, 3)

#just look at probabilitie sof winning

win_comparison <- data.frame(
  Previous_Result = rownames(home_matrix),
  Home_Win = home_matrix[, "Win"],
  Away_Win = away_matrix[, "Win"]
)

win_comparison$Difference_pp <- 100 * (
  win_comparison$Home_Win -
    win_comparison$Away_Win
)

win_comparison

#=== TEST HOME VS AWAY TRANSITION DIFFERENCES ===

# Investigate whether next-match outcomes differ
# between home and away fixtures, conditional
# on the previous match result.
#
# H0: Next result and next venue are independent
#     given the previous result.
#
# H1: Next result and next venue are associated
#     given the previous result.
#
# Note: Repeated observations from the same teams
# may violate the independence assumption.
# These tests are exploratory.


# Create function to test each previous result

test_venue_difference <- function(previous_result) {
  
  # Filter to the selected previous result
  subset_data <- transition_data[
    transition_data$current_result == previous_result,
  ]
  
  # Create contingency table
  counts <- table(
    Venue = subset_data$next_venue,
    Next_Result = subset_data$next_result
  )
  
  # Chi-squared test
  test <- chisq.test(counts)
  
  # Display results
  cat("\nPrevious result:", previous_result, "\n")
  
  print(counts)
  
  print(test)
  
  # Check expected frequencies
  print(test$expected)
  
  # Return summary
  data.frame(
    Previous_Result = previous_result,
    Chi_Squared = unname(test$statistic),
    Degrees_Freedom = unname(test$parameter),
    P_Value = test$p.value,
    Min_Expected = min(test$expected)
  )
}


# Run tests for each previous result

test_results <- do.call(
  rbind,
  lapply(
    c("Win", "Draw", "Loss"),
    test_venue_difference
  )
)


# Display summary
print(test_results)


# Add significance classification

test_results$Significant_05 <-
  test_results$P_Value < 0.05

print(test_results)


# Export results

write.csv(
  test_results,
  "output/markov_venue_tests.csv",
  row.names = FALSE
)

# === CREATE HEATMAPS===

#heatmpa function 
draw_transition_heatmap <- function(mat, title) {
  
  image(
    x = 1:3,
    y = 1:3,
    z = t(mat[3:1, ]),
    col = heat.colors(20),
    zlim = c(0, 1),
    axes = FALSE,
    xlab = "Next Result",
    ylab = "Previous Result",
    main = title
  )
  
  axis(
    1,
    at = 1:3,
    labels = colnames(mat)
  )
  
  axis(
    2,
    at = 1:3,
    labels = rev(rownames(mat))
  )
  
  for (i in 1:3) {
    for (j in 1:3) {
      text(
        x = j,
        y = 4 - i,
        labels = paste0(
          round(mat[i, j] * 100, 1),
          "%"
        )
      )
    }
  }
}

#generate heatmaps side by side
par(mfrow = c(1, 2))

draw_transition_heatmap(
  home_matrix,
  "Next Match at Home"
)

draw_transition_heatmap(
  away_matrix,
  "Next Match Away"
)

par(mfrow = c(1, 1))


#output to png

png(
  "output/markov_transition_heatmaps.png",
  width = 2400,
  height = 1050,
  res = 180
)

par(mfrow = c(1, 2))

draw_transition_heatmap(
  home_matrix,
  "Next Match at Home"
)

draw_transition_heatmap(
  away_matrix,
  "Next Match Away"
)

dev.off()

# Reset plotting layout
par(mfrow = c(1, 1))

