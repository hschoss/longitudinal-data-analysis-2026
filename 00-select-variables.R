# 00-select-variables.R
# author: hannes
# date: 2026-11-30 14:29

## Mina's selection ----------------------------------------------------------

| Variable | Role | Construct |
|---|---|---|
| `sleep_duration` | Outcome | Objective sleep duration |
| `stressed` | Predictor | Psychological state |
| `depressed` | Predictor | Psychological state |
| `sleeping` | Predictor | Subjective sleep quality |
| `act_walking_ep_0` | Predictor | Physical activity |
| `act_still_ep_0` | Predictor | Still activity |


## Hannes's selection --------------------------------------------------------

Schizophrenia is a mental disorder characterized variously by hallucinations
(typically, hearing voices), delusions, disorganized thinking or behavior, and
flat or inappropriate affect. Many people with schizophrenia have other mental
disorders, especially mood, anxiety, and substance use disorders, as well as
obsessive–compulsive disorder (OCD).

Within persons, how are sleep (objective duration, subjective quality) and
psychotic symptoms (paranoia, hallucinations) related over time?


How it fits the later analyses Multilevel models: within-person
(person-mean-centered) sleep -> symptoms, random slopes for that effect, a
between-person component (chronically short sleepers vs. others), and a time
trend via day. DSEM: AR(1) and cross-lagged effects with random coefficients,
plus a latent within-person symptom factor.


## research question ---------------------------------------------------------

We are interested in how sleep can be predicted in schizhophrenic pateints.
This makes sense or is valuable research, because sleep is the best ressource
for people with this illness.

