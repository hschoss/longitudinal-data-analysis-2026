# 05-descriptive-analysis.R
# author: hannes
# date: 2026-11-30 14:29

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
