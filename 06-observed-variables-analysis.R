# 06-observed-variables-analysis.R
# author: hannes, mina
# date: 2026-12-07 15:11

# Load packages
library(tidyverse)
library(knitr)

## data cleaning -------------------------------------------------------------

setwd("/home/hannes/nc/qds/ps05-longitudinal-data-analysis/project")
dat <- read.delim("data/0005_wang_ts.tsv", header = TRUE, sep = "\t")
dat$date <- as.Date(dat$date, format = "%Y-%m-%d")

# mina's selection
sel_var <- c("id", "date", "sleep_duration", "stressed", "depressed",
             "sleeping", "act_walking_ep_0", "act_still_ep_0")
sleep <- subset(x = dat, select = sel_var)

## descriptive stats ---------------------------------------------------------

# number of participants
length(unique(sleep$id))

# number of observations
nrow(sleep)

# Missing values
colSums(is.na(dat))

# Number of participants
length(unique(dat$id))

# Number of observations per participant
table(dat$id)

# Missing values per variable
colSums(is.na(dat))

# date span in weeks
date_range <- range(sleep$date, na.rm = TRUE)
as.numeric(difftime(date_range[2], date_range[1], units = "weeks")) |> round()

# correlation matrix
vars <- sleep[, c("stressed", "sleeping", "depressed")]
cor(vars, use = "pairwise.complete.obs")


## some plots ----------------------------------------------------------------

avg_sleep <- aggregate(sleep_duration ~ date, sleep, mean, na.rm = TRUE)
plot(avg_sleep$date, avg_sleep$sleep_duration, type = "l", xlab = "Date",
     ylab = "Average sleep duration", main = "Average sleep duration over time")

avg_stress <- aggregate(stressed ~ date, sleep, FUN = mean, na.rm = TRUE)
avg_depressed <- aggregate(depressed ~ date, sleep, FUN = mean, na.rm = TRUE)

plot(avg_stress$date, avg_stress$stressed,type = "l",
     xlab = "Date", ylab = "Daily avg", main = "avg stress and depression")

lines(avg_depressed$date, avg_depressed$depressed, col = "blue")
legend("topright", legend = c("Stress", "Depression"),
       col = c("red", "blue"), lty = 1)


# sleep duration vs. stress
plot(jitter(sleep$stressed), sleep$sleep_duration,
     xlab = "Stress score",
     ylab = "Sleep duration",
     main = "Sleep duration vs. stress",
     pch = 16,
     col = rgb(0, 0, 0, 0.25))

abline(lm(sleep_duration ~ stressed, data = sleep),
       col = "blue",
       lwd = 2)


# Daily average sleep duration
daily <- aggregate(sleep_duration ~ date, data = sleep,
                   FUN = mean, na.rm = TRUE)
daily <- daily[order(daily$date), ]

# Complete the daily date sequence
all_dates <- seq(min(daily$date), max(daily$date), by = "day")
y <- rep(NA_real_, length(all_dates))
y[match(daily$date, all_dates)] <- daily$sleep_duration

# daily time series
sleep_ts <- stats::ts(y, frequency = 7)

plot(sleep_ts,
     xlab = "Time (years)",
     ylab = "Mean sleep duration",
     main = "Daily mean sleep duration")

ma7 <- stats::filter(sleep_ts, filter = rep(1 / 7, 7), sides = 2)
lines(ma7, col = "red", lwd = 2)

legend("topright",
       legend = c("Daily mean", "7-day moving average"),
       col = c("black", "red"),
       lty = 1,
       lwd = c(1, 2))


## weird observations --------------------------------------------------------

walk <- grep("^act_walking", names(dat), value = TRUE)

dat[walk] |> colSums()
# act_walking_ep_0 act_walking_ep_1 act_walking_ep_2 act_walking_ep_3
#                0                0                0                0
# act_walking_ep_4
#                0

# There are data points in in these columns?? 

##MİNA


# Select variables for additional descriptive analysis

selected_data <- sleep %>%
  select(
    id,
    date,
    sleep_duration,
    sleeping,
    stressed,
    depressed,
    act_still_ep_0
  ) %>%
  mutate(
    still_hours = act_still_ep_0 / 3600
  )

# Check selected variables
glimpse(selected_data)

# Number of observations and variables
dim(selected_data)


# Continuous variables
continuous_vars <- c(
  "sleep_duration",
  "still_hours"
)

# Ordinal variables
ordinal_vars <- c(
  "sleeping",
  "stressed",
  "depressed"
)


# Calculate descriptive statistics
descriptive_table <- selected_data %>%
  summarise(
    across(
      all_of(c(continuous_vars, ordinal_vars)),
      list(
        N = ~sum(!is.na(.)),
        Missing = ~sum(is.na(.)),
        Mean = ~mean(., na.rm = TRUE),
        SD = ~sd(., na.rm = TRUE),
        Median = ~median(., na.rm = TRUE),
        Min = ~min(., na.rm = TRUE),
        Q1 = ~quantile(., 0.25, na.rm = TRUE),
        Q3 = ~quantile(., 0.75, na.rm = TRUE),
        Max = ~max(., na.rm = TRUE)
      ),
      .names = "{.col}_{.fn}"
    )
  )

# Convert to readable format
descriptive_table <- descriptive_table %>%
  pivot_longer(
    cols = everything(),
    names_to = c("Variable", ".value"),
    names_pattern = "(.+)_(N|Missing|Mean|SD|Median|Min|Q1|Q3|Max)"
  )

# Display descriptive statistics table
kable(
  descriptive_table,
  digits = 2,
  caption = "Table 1. Descriptive Statistics of Selected Variables"
)


## distribution of continuous variables -------------------------------------

continuous_long <- selected_data %>%
  select(
    sleep_duration,
    still_hours
  ) %>%
  pivot_longer(
    cols = everything(),
    names_to = "Variable",
    values_to = "Value"
  ) %>%
  mutate(
    Variable = recode(
      Variable,
      sleep_duration = "Sleep Duration",
      still_hours = "Still Activity"
    )
  ) %>%
  filter(!is.na(Value))

# Histograms
ggplot(continuous_long, aes(x = Value)) +
  geom_histogram(
    bins = 30,
    fill = "steelblue",
    color = "white",
    alpha = 0.85
  ) +
  facet_wrap(
    ~Variable,
    scales = "free",
    ncol = 1
  ) +
  labs(
    title = "Distribution of Sleep Duration and Daily Activity",
    subtitle = "Daily observations across participants",
    x = "Duration (Hours per Day)",
    y = "Frequency (Number of Observations)"
  ) +
  scale_x_continuous(
    breaks = scales::pretty_breaks(n = 6)
  ) +
  theme_minimal(base_size = 12) +
  theme(
    plot.title = element_text(face = "bold", size = 14),
    plot.subtitle = element_text(size = 11),
    strip.text = element_text(face = "bold", size = 12),
    axis.title = element_text(face = "bold"),
    panel.grid.minor = element_blank(),
    panel.spacing = unit(1.5, "lines")
  )


## distribution of ordinal variables ----------------------------------------

ordinal_long <- selected_data %>%
  select(all_of(ordinal_vars)) %>%
  pivot_longer(
    cols = everything(),
    names_to = "Variable",
    values_to = "Score"
  ) %>%
  filter(!is.na(Score)) %>%
  mutate(
    Variable = recode(
      Variable,
      sleeping = "Perceived Sleep Quality",
      stressed = "Perceived Stress",
      depressed = "Depressive Mood"
    ),
    Score = factor(Score, levels = 0:3)
  )

# Bar plots
ggplot(ordinal_long, aes(x = Score)) +
  geom_bar(
    fill = "steelblue",
    color = "white",
    width = 0.7
  ) +
  facet_wrap(
    ~Variable,
    ncol = 1
  ) +
  labs(
    title = "Distribution of Psychological Variables",
    x = "Response Category",
    y = "Frequency"
  ) +
  theme_minimal(base_size = 12) +
  theme(
    plot.title = element_text(face = "bold"),
    strip.text = element_text(face = "bold")
  )


## boxplots of continuous variables -----------------------------------------

ggplot(
  continuous_long,
  aes(x = Variable, y = Value)
) +
  geom_boxplot(
    fill = "lightblue",
    color = "darkblue",
    outlier.color = "red",
    outlier.alpha = 0.4
  ) +
  facet_wrap(
    ~Variable,
    scales = "free",
    ncol = 1
  ) +
  labs(
    title = "Boxplots of Sleep Duration and Daily Activity",
    x = NULL,
    y = "Duration (hours)"
  ) +
  theme_minimal(base_size = 12) +
  theme(
    plot.title = element_text(face = "bold"),
    axis.text.x = element_blank()
  )



