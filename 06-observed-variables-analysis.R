# 06-observed-variables-analysis.R
# author: mina, hannes
# last edited: 2026-12-17 15:48

# install.packages("lme4")
library(lme4)
setwd("/home/hannes/nc/qds/ps05-longitudinal-data-analysis/project")
dat <- read.delim("data/0005_wang_ts.tsv", header = TRUE, sep = "\t")
dat$date <- as.Date(dat$date, format = "%Y-%m-%d")

sleep <- setNames(
  subset(dat, select = c("id", "date", "sleep_duration",
                         "act_on_foot_ep_0", "light_mean_ep_0",
                         "stressed", "depressed")),
  c("id", "date", "sleep_duration", "foot", "light", "stressed", "depressed")
)

sleep <- subset(dat, select = c("id", "date", "sleep_duration",
                                "act_on_foot_ep_0", "light_mean_ep_0",
                                "stressed", "depressed"))

names(sleep) <- c("id", "date", "sleep_duration", 
                  "foot", "light", "stressed", "depressed")

dat <- sleep
dat[c("sleep_duration", "foot", "light", "stressed", "depressed")] <- lapply(
  sleep[c("sleep_duration", "foot", "light", "stressed", "depressed")],
  function(x) as.numeric(scale(x))
)


# We aim to predict sleep duration from activity while on foot, mean light
# exposure during sleep, and self-reported stress and depression scores (each
# rated from 0 to 3).
# sleep_duration ~ foot + light + stressed + depressed


## hierarchical data structure -----------------------------------------------

# the following levels can be distinguished:
# level 1 (within level): time points 
nrow(sleep)
# [1] 5853

# level 2 (between level): individuals
length(unique(sleep$id))
# [1] 60


## suitability check ---------------------------------------------------------

# evaluation with the intraclass correlation (ICC)
# assumed model: Y_it = mu + u_i + e_it
# observed_score = average + person_specific + timepoint_person_specific

m0 <- lmer(sleep_duration ~ 1 + (1|id), dat, REML = TRUE)
summary(m0)
v0 <- as.data.frame(VarCorr(m0))$vcov
icc0 <- v0[1]/sum(v0)
# [1] 0.3876811

# There is 38.8%  of the observed variance is due to stable differences
# between persons. That is why the observations are not independent and an MLM
# should be used for data analysis.


## random intercept model ----------------------------------------------------

# Level 1: Within-person model
# Level 2: Random intercept (subject-specific baseline)
#
# Y_it = beta_0i + beta_1*stress_WP + beta_2*depression_WP +
#        beta_3*foot_WP + beta_4*light_WP + epsilon_it
#
# beta_0i = gamma_00 + u_0i
# u_0i ~ N(0, sigma^2_u0)
# epsilon_it ~ N(0, sigma^2_epsilon)
#
# Fixed effects: gamma_00, gamma_10, gamma_20, gamma_30, gamma_40
# Random effect: Var(u_0i)
# Residual variance: Var(epsilon_it)
#
# All predictor slopes are fixed across subjects.

m1 <- lmer(sleep_duration ~ stressed + depressed + foot + light + (1 | id),
  data = dat, REML = TRUE)

summary(m1)
VarCorr(m1)


## random intercept and random slope model -----------------------------------




You should try to use the strategy discussed during the lecture to identify a
model with an appropriate fixed and random effects structure.


## fixed effects model -------------------------------------------------------



## random effects model ------------------------------------------------------

# y_it = b0_i + eps_it
# b0_i = ga00 + u0_i
# -> y_it = ga00 + u0_i + eps_it



## optimal model -------------------------------------------------------------


# The analysis should not be limited to a single model: it should compare
# models with different mean and random effects structure to obtain an optimal
# model for prediction.


# You should document how you proceeded and present tests you used, as well as
# an interpretation of the results.
