# =============================================================================
# Analysis 2: multilevel model for an observed composite (rest_sleep)
#
# Top-down model building:
#   0  data preparation and unconditional means model
#   1  elaborate mean structure
#   2  random effects        (REML, likelihood ratio tests, mixture p-values)
#   3  residual correlation  (REML, likelihood ratio test)
#   4  reduce mean structure (ML, backward elimination)
#   5  final model           (REML) and diagnostics
#   6  predictive check and sensitivity to the composite weights
# =============================================================================

library(nlme)

setwd("/home/hannes/nc/qds/ps05-longitudinal-data-analysis/project")
dir.create("results", showWarnings = FALSE)

## Settings: these are assumptions, check them against your data ---------------
ACT_UNITS_PER_HOUR <- 3600  # 3600 if activity is in seconds, 60 if in minutes
MIN_SENSOR_HOURS   <- 10    # still + walking below this = unusable sensor day
MIN_DAYS           <- 14    # minimum complete days per person
W_QUALITY          <- 0.5   # weight of subjective quality in rest_sleep
ALPHA              <- 0.05

## 0. Data preparation ---------------------------------------------------------
dat <- read.delim("data/0005_wang_ts.tsv", header = TRUE, sep = "\t")
dat$date <- as.Date(dat$date, format = "%Y-%m-%d")

sel_var <- c("id", "date", "sleep_duration", "stressed", "depressed",
             "sleeping", "act_walking_ep_0", "act_still_ep_0")
dat <- dat[, sel_var]

dup <- duplicated(dat[, c("id", "date")])
cat("Duplicate id-date rows removed:", sum(dup), "\n")
dat <- dat[!dup & !is.na(dat$date), ]

# Implausible values -> NA
dat$sleeping[which(dat$sleeping < 0 | dat$sleeping > 3)] <- NA
dat$sleep_duration[which(dat$sleep_duration <= 0 |
                         dat$sleep_duration > 24)] <- NA

# Activity in hours
dat$walk_h  <- dat$act_walking_ep_0 / ACT_UNITS_PER_HOUR
dat$still_h <- dat$act_still_ep_0 / ACT_UNITS_PER_HOUR
tracked <- dat$walk_h + dat$still_h
cat("\nStill + walking in hours, before filtering:\n")
print(summary(tracked))
if (median(tracked, na.rm = TRUE) < 1 || median(tracked, na.rm = TRUE) > 24.5)
  stop("Implausible activity hours: check ACT_UNITS_PER_HOUR")
bad <- which(tracked < MIN_SENSOR_HOURS | tracked > 24.5)
cat("Days with unusable sensor data set to NA:", length(bad), "\n")
dat$walk_h[bad]  <- NA
dat$still_h[bad] <- NA

# Composite outcome
dat$quality <- dat$sleeping / 3
dat$duration_score <- with(dat,
  pmax(0, pmin(1, (sleep_duration - 4) / 3, (12 - sleep_duration) / 3)))
dat$rest_sleep <- W_QUALITY * dat$quality +
  (1 - W_QUALITY) * dat$duration_score

# Time (30-day months since the person's first day) and weekend
dat$day     <- as.numeric(dat$date) - ave(as.numeric(dat$date), dat$id, FUN = min)
dat$month   <- dat$day / 30
dat$month2  <- dat$month^2
dat$weekend <- as.integer(format(dat$date, "%u") %in% c("6", "7"))

# One common analysis sample, so that all models are comparable
vars <- c("stressed", "depressed", "walk_h", "still_h")
keep <- c("id", "day", "month", "month2", "weekend",
          "quality", "duration_score", "rest_sleep", vars)
d <- na.omit(dat[, keep])
d <- d[ave(d$day, d$id, FUN = length) >= MIN_DAYS, ]
d$id <- factor(d$id)
d <- d[order(d$id, d$day), ]

cat("\nAnalysis sample:", nrow(d), "of", nrow(dat), "days,",
    nlevels(d$id), "persons\n")
cat("Days per person:\n"); print(summary(as.vector(table(d$id))))
cat("\nComposite parts (SD and correlation):\n")
print(sapply(d[, c("quality", "duration_score", "rest_sleep")], sd))
print(cor(d$quality, d$duration_score))

# Split predictors into within-person (_w) and between-person (_b) parts.
# 'ref' holds the rows from which the person means are computed.
centre <- function(data, ref = data) {
  pm <- aggregate(ref[vars], by = list(id = ref$id), FUN = mean)
  for (v in vars) {
    m <- pm[[v]][match(data$id, pm$id)]
    data[[paste0(v, "_w")]] <- data[[v]] - m
    data[[paste0(v, "_b")]] <- m - mean(pm[[v]])
  }
  data
}
d <- centre(d)

## Helpers ---------------------------------------------------------------------
ctrl <- lmeControl(opt = "optim", maxIter = 200, msMaxIter = 200)

# ri = FALSE gives a model without random effects (gls)
fit <- function(terms, slopes = character(), car = FALSE, method = "REML",
                data = d, ri = TRUE) {
  f  <- reformulate(if (length(terms)) terms else "1", "rest_sleep")
  cs <- if (car) corCAR1(form = ~ day | id) else NULL
  tryCatch({
    if (ri) {
      m <- lme(f, data = data,
               random = list(id = reformulate(c("1", slopes))),
               correlation = cs, method = method, control = ctrl)
      m$call$fixed <- f   # needed so that predict() works
    } else {
      m <- gls(f, data = data, correlation = cs, method = method)
      m$call$model <- f
    }
    m
  }, error = function(e) {
    message("Fit failed (slopes: ", paste(slopes, collapse = ", "), "): ",
            conditionMessage(e))
    NULL
  })
}

# Likelihood ratio test that records every comparison.
# q = number of random effects in the smaller model (mixture of chi-squares)
tests <- data.frame()
lrt <- function(step, label, small, big, q = NULL) {
  LR <- max(0, 2 * (as.numeric(logLik(big)) - as.numeric(logLik(small))))
  df <- attr(logLik(big), "df") - attr(logLik(small), "df")
  p  <- if (is.null(q)) {
    pchisq(LR, df, lower.tail = FALSE)
  } else {
    0.5 * pchisq(LR, q, lower.tail = FALSE) +
      0.5 * pchisq(LR, q + 1, lower.tail = FALSE)
  }
  tests <<- rbind(tests, data.frame(
    step = step, test = label, LR = round(LR, 2), df = df,
    p = signif(p, 3), delta_AIC = round(AIC(big) - AIC(small), 1)))
  invisible(p)
}

## Unconditional means model ---------------------------------------------------
m0 <- fit(character())
vc <- as.numeric(VarCorr(m0)[, "Variance"])
cat("\nICC of rest_sleep:", round(vc[1] / sum(vc), 3), "\n")

## 1. Elaborate mean structure -------------------------------------------------
full <- c("month", "month2", "weekend",
          paste0(vars, "_w"), paste0(vars, "_b"))

## 2. Random effects: forward selection (REML, same fixed effects) -------------
cat("\nStep 2: random effects ...\n")
m <- fit(full)
lrt("2 random", "add random intercept", fit(full, ri = FALSE), m, q = 0)

slopes <- character()
candidates <- c("month", "weekend", paste0(vars, "_w"))
repeat {
  left <- setdiff(candidates, slopes)
  if (!length(left)) break
  q <- length(slopes) + 1
  trials <- setNames(lapply(left, function(s) fit(full, c(slopes, s))), left)
  trials <- Filter(Negate(is.null), trials)
  if (!length(trials)) break
  ps <- sapply(names(trials), function(s)
    lrt(paste("2 random, round", q),
        paste0("add slope ", s, " (current: ",
               paste(c("intercept", slopes), collapse = " + "), ")"),
        m, trials[[s]], q = q))
  ok <- names(ps)[ps < ALPHA]
  if (!length(ok)) break
  best <- ok[which.max(sapply(trials[ok], function(x) as.numeric(logLik(x))))]
  cat("  added random slope:", best, "\n")
  slopes <- c(slopes, best)
  m <- trials[[best]]
}
cat("\nSelected random slopes:", paste(slopes, collapse = ", "), "\n")

## 3. Residual correlation: continuous-time AR(1) ------------------------------
cat("Step 3: residual correlation (can be slow) ...\n")
m_car <- fit(full, slopes, car = TRUE)
use_car <- !is.null(m_car) &&
  lrt("3 residual", "add CAR(1)", m, m_car) < ALPHA
cat("Use CAR(1):", use_car, "\n")

## 4. Mean structure: backward elimination (ML) --------------------------------
cat("Step 4: mean structure (can be slow) ...\n")
terms <- full
ml <- fit(terms, slopes, use_car, "ML")
k  <- 0
repeat {
  # keep fixed effects that have a random slope; keep month if month2 is in
  droppable <- setdiff(terms, slopes)
  if ("month2" %in% terms) droppable <- setdiff(droppable, "month")
  if (!length(droppable)) break
  k <- k + 1
  trials <- setNames(lapply(droppable, function(x)
    fit(setdiff(terms, x), slopes, use_car, "ML")), droppable)
  trials <- Filter(Negate(is.null), trials)
  if (!length(trials)) break
  ps <- sapply(names(trials), function(x)
    lrt(paste("4 fixed, round", k), paste("drop", x), trials[[x]], ml))
  if (max(ps) <= ALPHA) break
  drop <- names(which.max(ps))
  cat("  dropped:", drop, "\n")
  terms <- setdiff(terms, drop)
  ml <- trials[[drop]]
}

## 5. Final model --------------------------------------------------------------
final <- fit(terms, slopes, use_car)
cat("\n===== FINAL MODEL (REML) =====\n")
print(summary(final))
print(intervals(final, which = "fixed"))
print(VarCorr(final))

candidates_ml <- Filter(Negate(is.null), list(
  M0_null  = fit(character(), method = "ML"),
  M1_time  = fit(c("month", "month2"), method = "ML"),
  M2_full  = fit(full, slopes, use_car, "ML"),
  M3_final = ml))
comparison <- data.frame(
  model = names(candidates_ml),
  df    = sapply(candidates_ml, function(x) attr(logLik(x), "df")),
  AIC   = sapply(candidates_ml, AIC),
  BIC   = sapply(candidates_ml, BIC))

pdf("results/diagnostics.pdf")
r <- resid(final, type = "normalized")
plot(fitted(final), r, pch = 16, cex = 0.3,
     xlab = "Fitted", ylab = "Normalized residual"); abline(h = 0, lty = 2)
qqnorm(r, main = "Residuals"); qqline(r)
re <- ranef(final)
for (n in names(re)) {
  qqnorm(re[[n]], main = paste("Random effect:", n)); qqline(re[[n]])
}
print(plot(ACF(final, resType = "normalized", maxLag = 14), alpha = 0.05))
invisible(dev.off())

## 6a. Predictive check: last 20 % of each person's days held out --------------
# Model terms were selected on all data, so this is slightly optimistic.
test_row <- ave(d$day, d$id, FUN = function(x) rank(x) / length(x)) > 0.8
train <- centre(d[!test_row, ])
test  <- centre(d[test_row, ], ref = d[!test_row, ])

evaluate <- function(mod) {
  if (is.null(mod)) return(c(RMSE = NA, MAE = NA))
  e <- test$rest_sleep - as.numeric(predict(mod, newdata = test, level = 1))
  c(RMSE = sqrt(mean(e^2)), MAE = mean(abs(e)))
}
holdout <- t(sapply(list(
  null  = fit(character(), data = train),
  full  = fit(full, slopes, use_car, data = train),
  final = fit(terms, slopes, use_car, data = train)), evaluate))

## 6b. Sensitivity of fixed effects to the composite weights -------------------
sensitivity <- sapply(c(w0.3 = 0.3, w0.5 = 0.5, w0.7 = 0.7), function(w) {
  dd <- d
  dd$rest_sleep <- w * dd$quality + (1 - w) * dd$duration_score
  mod <- fit(terms, slopes, use_car, data = dd)
  if (is.null(mod)) rep(NA_real_, length(fixef(final))) else fixef(mod)
})

## Output ----------------------------------------------------------------------
cat("\n===== All likelihood ratio tests =====\n");  print(tests, row.names = FALSE)
cat("\n===== Model comparison (ML) =====\n");       print(comparison, row.names = FALSE)
cat("\n===== Hold-out prediction error =====\n");   print(round(holdout, 4))
cat("\n===== Weight sensitivity =====\n");          print(round(sensitivity, 4))

write.csv(tests, "results/model_tests.csv", row.names = FALSE)
write.csv(comparison, "results/model_comparison.csv", row.names = FALSE)
write.csv(holdout, "results/holdout.csv")
