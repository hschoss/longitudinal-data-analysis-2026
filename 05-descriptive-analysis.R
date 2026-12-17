# 05-descriptive-analysis.R
# author: hannes
# date: 2026-11-30 14:29

## data cleaning -------------------------------------------------------------

setwd("/home/hannes/nc/qds/ps05-longitudinal-data-analysis/project")
dat <- read.delim("data/0005_wang_ts.tsv", header = TRUE, sep = "\t")
dat$date <- as.Date(dat$date, format = "%Y-%m-%d")

# mina's selection
sel_var <- c("id", "date", "sleep_duration", "stressed", "depressed",
             "sleeping", "act_walking_ep_0", "light_mean_ep_0",
             "act_still_ep_0", 
             "act_still_ep_1", 
             "act_still_ep_2", 
             "act_still_ep_3", 
             "act_still_ep_4",
             "act_on_foot_ep_0",
             "act_on_foot_ep_1",
             "act_on_foot_ep_2",
             "act_on_foot_ep_3",
             "act_on_foot_ep_4"
)

sleep <- subset(x = dat, select = sel_var)


## sleep_duration cleaning

# is sleeping more than 20 hours per day a statistical outlier? 
# should we exclude this data to improve our model?

hist(sleep$sleep_duration, breaks = 100)

# we are sticking with this, because we think this follows a distribution


## light_mean_ep_0 cleaning

# are they in a hospitable or in a psychiatry?
# how is it measured? 

hist(sleep$light_mean_ep_0, xlim = c(0, 1000), breaks = 1000)

# lux 100   ~ Homes, Theatres       ~ 0.74% of the data
# lux 50    ~ Family Living Room    ~ 0.50% of the data
# lux 0     ~ dark


## activity measurement

# how is it measured?  myogrphy 

# measured in seconds


# running variables are empty!

# how did they measure the still activity?

sum(sleep$act_still_ep_0) / length(unique(sleep$id)) / 60 / 60
[1] 2084.532
>

a <- aggregate(act_still_ep_0 ~ id, sleep, mean)
b <- aggregate(act_on_foot_ep_0 ~ id, sleep, mean)
c <- merge(a, b, by = "id")

c$index <- 1:nrow(c)

plot(act_still_ep_0 ~ index, c, type = "l", ylim = c(0, 100000), col = "blue")
points(act_on_foot_ep_0 ~ index, c, type = "l", col = "red")


cor(c$act_still_ep_0, c$act_on_foot_ep_0, method = "spearman")
# -0.8592387

# we are using on foot for our model, as a measure of physical activity 

hist(a$act_still_ep_0, breaks = 100)


# what is the difference between on foot and walking?
# foot includes both walking and running, but both of them are zero.

hist(sleep$act_on_foot_ep_0, breaks = 100)(, xlim = c(0, 10000))


a <- aggregate(act_on_foot_ep_0 ~ id, sleep, mean)
b <- aggregate(act_on_foot_ep_0 ~ id, sleep, mean)
c <- merge(a, b, by = "id")

points(act_on_foot_ep_0 ~ index, c, type = "l", col = "red")


# are we loosing information if we take the *ep_0 format instead of taking the
# different times of the day into account?


## variables for the model ---------------------------------------------------

# f(sleep_duration, sleeping) -> restorative_sleep

## model 1 + 2 
# sleep_duration
# act_on_foot_ep_0  -> foot     (in hours)
# light_mean_ep_0   -> light    (in lux)
# stressed
# depressed


## model 3 
# act_on_foot_ep_0  -> foot     (in hours)
# light_mean_ep_0   -> light    (in lux)
# stressed
# depressed


sleep <- subset(x = dat, select = c("id", "date", "sleep_duration",
                                    "act_on_foot_ep_0", "light_mean_ep_0",
                                    "stressed", "depressed"))

"sleeping", "act_walking_ep_0",

)

sleep <- c(                           "act_still_ep_0", 
             "act_still_ep_1", 
             "act_still_ep_2", 
             "act_still_ep_3", 
             "act_still_ep_4",
             "act_on_foot_ep_1",
             "act_on_foot_ep_2",
             "act_on_foot_ep_3",
             "act_on_foot_ep_4"
)



# if we use the same predictors in multiple models it can lead to
# multicollinearity! But we are doing multiple and separate analyses and not a
# model difference test...




 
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
