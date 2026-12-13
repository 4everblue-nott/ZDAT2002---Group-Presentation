
#=== LOAD PREPPED DATA===

team_results <- read.csv(
  "output/team_results.csv",
  stringsAsFactors = FALSE
)

#restore variable types
team_results$date <- as.Date(team_results$date)

team_results$venue <- factor(
  team_results$venue,
  levels = c("Home", "Away")
)

team_results$result <- factor(
  team_results$result,
  levels = c("Win", "Draw", "Loss")
)

#===CREATE JOINT FREQUENCY TABLE===
joint_counts <- table(
  Venue = team_results$venue,
  Result = team_results$result
)

joint_counts

#===CALC JOINT PROBABILITY DISTRIBUTION
joint_probabilities <- prop.table(joint_counts)

round(joint_probabilities, 4)

#===CALC MARGINALS===
#by venue

venue_probabilities <- prop.table(
  margin.table(joint_counts, 1)
)

result_probabilities <- prop.table(
  margin.table(joint_counts, 2)
)

round(result_probabilities, 4)


#===CALC CONDITIONAL PROBABILITIES===
conditional_probabilities <- prop.table(
  joint_counts,
  margin = 1
)

round(conditional_probabilities, 4)


#===EXTRACT MAINA COMPARISONS===
home_win_probability <-
  conditional_probabilities["Home", "Win"]

away_win_probability <-
  conditional_probabilities["Away", "Win"]

home_draw_probability <-
  conditional_probabilities["Home", "Draw"]

away_draw_probability <-
  conditional_probabilities["Away", "Draw"]

home_loss_probability <-
  conditional_probabilities["Home", "Loss"]

away_loss_probability <-
  conditional_probabilities["Away", "Loss"]

#home win advantage
home_win_advantage_pp <- 100 * (
  home_win_probability -
    away_win_probability
)

round(home_win_advantage_pp, 1)


#==ASSESS INDEPENDENCE===
expected_probabilities <- outer(
  venue_probabilities,
  result_probabilities
)

rownames(expected_probabilities) <-
  names(venue_probabilities)

colnames(expected_probabilities) <-
  names(result_probabilities)

round(expected_probabilities, 4)

#compare observed and expected
independence_comparison <-
  joint_probabilities - expected_probabilities

round(independence_comparison, 4)


#chi squared check

independence_test <- chisq.test(joint_counts)

independence_test

#hypotheses are H0: Venue and match result are independent, H1: Venue and match result are associated

independence_test$expected
independence_test$residuals
independence_test$p.value

#=== LIMITATION OF CHI-SQUARED TEST ===

# The chi-squared test assumes independent observations.
#
# Our dataset contains two observations per fixture:
# one for the home team and one for the away team.
#
# These observations are dependent:
# - A home win automatically means an away loss.
# - A draw produces two draw observations.
#
# Therefore, the standard chi-squared p-value
# should not be interpreted as a valid significance
# test for this dataset.
#
# We retain the analysis for comparison and use
# a binomial test as an alternative.

#=== BINOMIAL TEST - ALTERNATIVE APPROACH ===

# Test whether home teams win more frequently
# than away teams in matches with a winner.
#
# H0: P(Home Win | Decisive Match) = 0.5
# H1: P(Home Win | Decisive Match) != 0.5
#
# Each fixture is counted once.
# Drawn matches are excluded.

home_wins <- as.integer(
  joint_counts["Home", "Win"]
)

away_wins <- as.integer(
  joint_counts["Home", "Loss"]
)

decisive_matches <- home_wins + away_wins

home_advantage_test <- binom.test(
  x = home_wins,
  n = decisive_matches,
  p = 0.5,
  alternative = "two.sided",
  conf.level = 0.95
)

print(home_advantage_test)

# Display summary
cat("Home wins:", home_wins, "\n")
cat("Away wins:", away_wins, "\n")
cat("Decisive matches:", decisive_matches, "\n")

cat(
  "Home win percentage (decisive matches):",
  round(100 * home_wins / decisive_matches, 2),
  "%\n"
)

cat(
  "95% confidence interval:",
  round(100 * home_advantage_test$conf.int, 2),
  "%\n"
)

cat(
  "Binomial test p-value:",
  home_advantage_test$p.value,
  "\n"
)

#===CREATE PLOT===
plot_probabilities <-
  t(conditional_probabilities) * 100


bar_positions <- barplot(
  plot_probabilities,
  beside = TRUE,
  col = c("#2E75B6", "#A5A5A5", "#ED7D31"),
  ylim = c(0, 60),
  xlab = "Venue",
  ylab = "Percentage of matches",
  main = "Match outcomes by venue",
  legend.text = rownames(plot_probabilities),
  args.legend = list(
    x = "topright",
    bty = "n"
  )
)

text(
  x = bar_positions,
  y = plot_probabilities,
  labels = paste0(
    round(plot_probabilities, 1),
    "%"
  ),
  pos = 3,
  cex = 0.8
)

#export tpo png
png(
  "output/home_away_outcomes.png",
  width = 1600,
  height = 900,
  res = 180
)

bar_positions <- barplot(
  plot_probabilities,
  beside = TRUE,
  col = c("#2E75B6", "#A5A5A5", "#ED7D31"),
  ylim = c(0, 60),
  xlab = "Venue",
  ylab = "Percentage of matches",
  main = "Match outcomes by venue",
  legend.text = rownames(plot_probabilities),
  args.legend = list(
    x = "topright",
    bty = "n"
  )
)

text(
  x = bar_positions,
  y = plot_probabilities,
  labels = paste0(
    round(plot_probabilities, 1),
    "%"
  ),
  pos = 3,
  cex = 0.8
)

dev.off()

#save analysis tables
write.csv(
  as.data.frame.matrix(joint_counts),
  "output/joint_counts.csv"
)

write.csv(
  as.data.frame.matrix(
    round(joint_probabilities, 4)
  ),
  "output/joint_probabilities.csv"
)

write.csv(
  as.data.frame.matrix(
    round(conditional_probabilities, 4)
  ),
  "output/conditional_probabilities.csv"
)

