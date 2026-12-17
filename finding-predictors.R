# finding-predictors.R
# author: hannes
# date: 2026-11-30 14:29

## data cleaning -------------------------------------------------------------

setwd("/home/hannes/nc/qds/ps05-longitudinal-data-analysis/project")
dat <- read.delim("data/0005_wang_ts.tsv", header = TRUE, sep = "\t")
dat$date <- as.Date(dat$date, format = "%Y-%m-%d")


sel_var <- c("id", "date", "sleep_duration", "stressed", "depressed",
             "sleeping", "act_walking_ep_0", "act_still_ep_0")


# composite index "restorative sleep" Dabei bringst du beide Maße zunächst auf
# eine vergleichbare Skala, etwa durch Standardisierung. Die Gewichte sollten
# theoretisch begründet oder empirisch bestimmt werden. 

dat$rest_sleep

walking hous

dat$sleep_duration |> hist()

dat$sleeping |> hist()

dat


counts <- table(factor(dat$sleeping, levels = 0:3))

barplot(
  counts,
  names.arg = 0:3,
  xlab = "Sleeping",
  ylab = "Häufigkeit",
  main = "Häufigkeit der Sleeping-Werte",
  col = "steelblue",
  border = NA
)

i want to build a third index sleep restorativeness out of two indeces: 


sleeping	Sleeping	rating_scale	4	Have you been SLEEPING well?	0 = not at all
3 = extremely			Daily	sleep quality, sleep	used as symptom of schizophrenia by authors

sleep_duration	Sleep duration	numeric		Sleep duration in hours				Passive	sleep duration, sleep	


i though about doing it with a weithed sum. Is this a good idea?


outlier analysis

# Subjective quality: 0-3 -> 0-1
dat$quality <- dat$sleeping / 3

# Duration adequacy: 1 at 7-9 h, falling linearly to 0 at 4 h and 12 h
dat$duration_score <- with(dat,
  pmax(0, pmin(1, (sleep_duration - 4) / 3, (12 - sleep_duration) / 3)))

# Equal weights; NA if either part is missing
dat$rest_sleep <- 0.5 * dat$quality + 0.5 * dat$duration_score

person sleeps 10 hours -> duratoin_score is 0.7
person gives a 3 rating -> then the score is 3 / 3 = 1 

so restful sleep score is : 0.5 * 0.7 + 0.5 * 1

0.85

0.4 

0.4 

find a good formula for restul sleep in the literature.

z-score 


