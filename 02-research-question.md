---
title:  "02-research-question.md"
author: "Hannes, Mina"
date:   2026-12-07 15:08
---

Schizophrenia is a mental disorder that involves hallucinations, delusions,
disorganized thinking or behavior, and changes in emotional expression. It
often co-occurs with other mental health conditions, including mood, anxiety,
and substance use disorders, as well as obsessive-compulsive disorder.
Although schizophrenia affects a relatively small proportion of the
population, it represents an important group with severe health and
support needs. The diagnosis is based on a clinical assessment of behavioural
symptoms and functioning over time and there is no single test that can
diagnose schizophrenia. The illness is also associated with poorer overall
health and a shorter life expectancy.

This project will use the available dataset to investigate factors associated
with better or poorer sleep among people with schizophrenia. By identifying
patterns in the data, we hope to better understand sleep-related needs and
inform ways to support wellbeing. 

source: https://www.nimh.nih.gov/health/statistics/schizophrenia?concern=%2F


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

| Variable | Role | Construct | Description |
|---|---|---|---|
| `sleep_duration` | Outcome | Objective sleep quantity | X
| `sleeping` | maybe 2nd outcome | Subjective sleep quality | X
| `voices` | Predictor | Hallucinations could disturb sleep and rest |
| `harm` | Predictor | Paranoia, Fear and hypervigilance delay sleep |
| `stressed` | Predictor | Distress  Arousal before bed |
| `depressed` | Predictor | depression and bad sleep is also correlated |
| `act_walking_ep_0` | Predictor | physical activity supports sleep |
| `light_mean_ep_0` | Predictor | light exposure sets circadian rhythm |


I think it is interesting to pair latent psychological constructs (psychotic
symptoms, distress), which describe how patients feel with discrete sensor
variables (walking, light exposure), that capture what they do and are exposed
to.

restorative sleep
we are trying to model the time component primarily
the main goal is not to model the relation with the regressors, but the idea
is to focus on the time coefficents.


## research question ---------------------------------------------------------

We want to understand how psychological and behavioral factors relate to
everyday sleep duration and sleep quality among people with schizophrenia. 

Sleep disturbances are common in this population and have been associated with
clinical symptoms and poorer functioning, making sleep important to study. 

Our primary question is: Within
individuals, how are sleep duration and sleep quality associated
over time with psychotic symptoms—particularly paranoia and hallucinations—and
other psychological or behavioral measures?

How can sleep quality and sleep duration be predicted over time
(longitudinally) from the following factors:
- 
- 
- 

We want to understand how psychological and behavioural factors relate to
sleep duration. 

Because passively measured sleep duration is available daily, it offers a
relatively dense outcome for examining changes over time. The project can
investigate which measured factors predict better or worse sleep, while also
testing whether sleep predicts subsequent changes in symptoms or mood. These
relationships should be described as associations, not assumed to be causal.

The broader motivation is that improving sleep may support well-being and
daily functioning. But unless the dataset includes measures of happiness,
quality of life, or mortality, it cannot directly test whether better sleep
makes participants happier or helps them live longer. Those ideas are best
presented as motivation for the research, rather than as outcomes this
analysis can establish.

**How do psychotic symptoms and other psychological or behavioral measures
relate to daily sleep duration and subjective sleep quality within individuals
over time?**

