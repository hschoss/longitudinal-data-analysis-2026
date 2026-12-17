# 07-latent-variable-analysis.R
# author: hannes
# date: 2026-12-07 15:26


source("06-observed-variables-analysis.R")

# subjective quality: 0-3 -> 0-1
sleep$quality <- dat$sleeping / 3

# Duration adequacy: 1 at 7-9 h, falling linearly to 0 at 4 h and 12 h
sleep$duration_score <- with(sleep,
  pmax(0, pmin(1, (sleep_duration - 4) / 3, (12 - sleep_duration) / 3)))

# restorative sleep is equally weighted, NA if either part is missing
sleep$rest_sleep <- 0.5 * sleep$quality + 0.5 * sleep$duration_score


## latent variable model -----------------------------------------------------

Extending the analysis from before, now create a latent variable model with a
factor and at least two variables loading on this factor. 


DSEM (Asparouhov, Hamaker, & Muth´en, 2018) = time-series models + multilevel
models + SEM

DLCSEM

## dynamic model -------------------------------------------------------------

Try to specify a dynamic model that
can but does not necessarily include dynamic shifts (cf. regime switching models).


## factor invariance ---------------------------------------------------------

As an important part, explore if the factor is invariant over time.


