# analysis-02.R
# author: mina, hannes
# last edited: 2026-12-17 15:48

setwd("/home/hannes/nc/qds/ps05-longitudinal-data-analysis/project")
dat <- read.delim("data/0005_wang_ts.tsv", header = TRUE, sep = "\t")
dat$date <- as.Date(dat$date, format = "%Y-%m-%d")

sleep <- subset(x = dat, select = c("id", "date", "sleep_duration",
                                    "act_on_foot_ep_0", "light_mean_ep_0",
                                    "stressed", "depressed"))

## multi-level model ---------------------------------------------------------

# You should specify a multilevel model either with a single outcome variable
# you choose or by creating a new variable from a subset of items (e.g., a sum
# score of three variables).

## model 1 + 2 
sleep_duration ~ foot + light + stressed + depressed


# The analysis should not be limited to a single model: it should compare
# models with different mean and random effects structure to obtain an optimal
# model for prediction.


# FIXME:

Package lme4 (with lmerTest)
Package nlme


# Level 1 (within level): time points 
nrow(sleep)
# [1] 5853

# Level 2 (between level): individuals
length(unique(sleep$id))
# [1] 60




## suitability check ---------------------------------------------------------

# assumed model: Y_it = mu + u_i + e_it
# observed_score = average + person_specific + timepoint_person_specific

# evaluate with ICC 

library(lme4)
m0 <- lmer(sleep_duration ~ 1 + (1|id), sleep, REML = TRUE)
summary(m0)
v0 <- as.data.frame(VarCorr(m0))$vcov
icc0 <- v0[1]/sum(v0)



## level-1 model -------------------------------------------------------------



## level-2 model -------------------------------------------------------------



You should try to use the strategy discussed during the lecture to identify a
model with an appropriate fixed and random effects structure.


## fixed effects model -------------------------------------------------------



## random effects model ------------------------------------------------------




# You should document how you proceeded and present tests you used, as well as
# an interpretation of the results.
