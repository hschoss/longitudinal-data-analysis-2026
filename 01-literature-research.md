hier schriebe ich was zur Literatur, 
hab gerade aber keinen Bock.


Longitudinal Analyses of the CrossCheck Schizophrenia Dataset

The dataset you linked is the CrossCheck study: 21 outpatients with
schizophrenia recently discharged from hospital, monitored with passive
smartphone sensing for 2–8.5 months in an ongoing randomized controlled trial
Wang2016 . It was the first system to combine continuous passive sensing with
periodic self-reports to track mental health changes in schizophrenia Wang2016
Adler2020 . The papers below are the main follow-on longitudinal analyses
built on this cohort. What the Original Study Found

Passively tracked sleep, mobility, conversation and smartphone-use features
showed statistically significant associations with self-reported mental health
indicators Wang2016 Bufano2023 . Inference models predicted aggregated EMA
scores with a mean error of 7.6% of the score range Wang2016 . Critically,
models without personalization did not work; performance improved as more
subject-specific data entered training Wang2016 Wang2016.


## **Sleep Duration** in Schizophrenia: Modeling It in the CrossCheck Dataset

Your design has three separable questions: what the literature says about
sleep duration in schizophrenia, how well passive-sensing sleep estimates
track self-report, and how to structure a longitudinal model with your six
variables. The CrossCheck cohort itself established that passively tracked
sleep features are significantly associated with self-reported mental health
indicators (Wang et al., 2016), and that inference models reached a mean error
of 7.6% of the score range (Wang et al., 2016).

## Sleep Duration in Schizophrenia

Meta-analytic actigraphy shows schizophrenia patients sleep substantially
longer than controls, with a mean difference of 99.9 minutes in total sleep
time and 77.8 minutes in time in bed, alongside longer sleep latency (Meyer et
al., 2020). A separate meta-analysis of 19 studies found an even larger
increase, 106.13 minutes, in schizophrenia spectrum disorders (Aronica et al.,
2025), with antipsychotic medication, age and gender partially explaining the
heterogeneity (Aronica et al., 2025). The pattern is **longer but more
fragmented** sleep: schizophrenia patients spent 566 minutes in bed versus 444
in controls, with more awakenings and lower sleep efficiency (Thelagathoti et
al., 2026). In a large cross-sectional survey of 6,024 patients, 47.2%
reported long sleep duration versus 8.6% with short duration (Dong et al.,
2025), and first-generation antipsychotics and side effects were positively
associated with long sleep (Dong et al., 2025). Genetic evidence points the
same way: genetically predicted schizophrenia was associated with increased
sleep duration (OR 1.026) (Wang et al., 2022), and long sleep duration was
associated with higher schizophrenia risk (Wang et al., 2022).

Polysomnography tells a partly different story, with significantly **shorter**
total sleep time, longer sleep onset latency and lower sleep efficiency in
patients (Chan et al., 2016), and no sleep architecture abnormalities in
medication-naïve patients (Chan et al., 2016). This divergence between lab PSG
and naturalistic actigraphy is worth flagging in your write-up, since your
outcome is a home-sensed estimate.

## Validity of Passive Sleep Estimates

Phone accelerometer-derived sleep duration correlated moderately with
self-reported duration (r = 0.69, 95% CI 0.23–0.90) in a 17-patient
schizophrenia cohort (Staples et al., 2017), and passive data required no
participant effort, unlike EMAs where only ~50% were completed (Staples et
al., 2017). Objective and subjective sleep measures generally correlate poorly
and capture different dimensions (Pieters et al., 2024), and actigraphy is
less reliable in schizophrenia than in healthy people (Pieters et al., 2024).
Sleep duration is the single most commonly derived passive feature in this
literature, appearing in 50 of 203 reviewed studies (Bladon et al., 2025),
though reporting of processing methods is inconsistent (Bladon et al., 2025).

Comparison between mean reported sleep duration on the PSQI and inferred mean
sleep duration from the smartphone accelerometer data, scaled using
cross-validated simple linear regression, with inferred mean sleep duration as
the outcome and the reported mean in-clinic sleep duration as the covariate.
The solid line represents the regression line and the dashed line represents
the unity line (Staples et al., 2017)

*How to read: Each point is one participant, plotting mean in-clinic reported
sleep duration on the x-axis against mean smartphone-inferred sleep duration
on the y-axis. The solid line is the fitted regression and the dashed line is
perfect agreement.* **Figure 1:** Agreement between phone-inferred and
self-reported sleep duration

## Modeling Sleep Duration Longitudinally

| Design Element | Evidence-Based Recommendation |
|---|---|
| Outcome choice | Use `sleep_duration` as continuous; treat long sleep as dysfunctional, not protective (Warner et al., 2025) |
| Predictor timing | Sleep predicts symptoms over 1–12 day lags; reciprocal effects are smaller and shorter (Meyer et al., 2021) |
| Activity features | Shorter sleep and longer sleep bouts relate to higher next-day physical activity (Pieters et al., 2024) |
| Personalization | Non-personalized models fail; performance improves with subject-specific training data (Wang et al., 2016) |
| Cross-study pooling | Combined-study training generalizes better than single-study training (Adler et al., 2022) |

**Figure 2:** Design choices for a longitudinal sleep-duration model

Your `stressed` and `depressed` predictors are well-motivated: negative affect
mediates the sleep-to-symptom pathway (Meyer et al., 2021), and higher
negative affect severity predicts worse sleep quality (β = .335) (Warner et
al., 2025). Note the counterintuitive finding that higher actigraphic sleep
continuity predicted worse next-day negative affect and psychotic symptoms,
with small but consistent effects (β < 0.2) (Pieters et al., 2024), and that
more positive affect was reported on more physically active days (Pieters et
al., 2024). With 165 time points across 60 participants and tri-weekly
sampling, expect substantial implicit missingness; oversampling severe symptom
classes improved sensitivity but reduced specificity in pooled CrossCheck
models (Adler et al., 2022), and personalization only improved stress
prediction, not sleep quality (Adler et al., 2022).

## Caveats for Your Analysis

Sleep disturbance is bidirectionally linked to psychotic symptoms (Rogers et
al., 2023), so a purely predictive framing will not identify direction.
Consumer-grade wearables show promise for detecting digital markers of
psychiatric symptoms, but heterogeneity in devices, measures and statistical
approaches complicates interpretation (Hassan et al., 2025), and the field
still lacks agreed standards for data descriptions and outcome measures
(Hassan et al., 2025). Sleep quality impairments persist even during remission
(Hacımusalar et al., 2022), and worse sleep quality tracks longer disease
duration (Hacımusalar et al., 2022), so illness chronicity belongs in your
covariates. Finally, sleep disturbance is associated with higher
cardiovascular risk in this population (insomnia OR = 1.88) (Wu et al., 2025),
which is a clinically meaningful reason to model long sleep carefully rather
than as a benign finding.
 
_These search results were found and analyzed using Consensus, an AI-powered
search engine for research. Try it at https://consensus.app. © 2026 Consensus
NLP, Inc. Personal, non-commercial use only; redistribution requires copyright
holders’ consent._
 
## References
 
Adler, D. A., Wang, F., Mohr, D. C., & Choudhury, T. (2022). Machine learning
for passive mental health symptom prediction: Generalization across different
longitudinal mobile sensing studies. *PLoS ONE, 17*, e0266516-e0266516.
https://doi.org/10.1371/journal.pone.0266516
 
Aronica, R., Ostinelli, E. G., Austin, C., Oliver, D., McGuire, P. K.,
Brambilla, P., Torous, J. B., & Cipriani, A. (2025). Digital sleep phenotype
and wrist actigraphy in individuals at clinical high risk for psychosis and
people with schizophrenia spectrum disorders: a systematic review and
meta-analysis. *BMJ Mental Health, 28*, e301337-e301337.
https://doi.org/10.1136/bmjment-2024-301337
 
Bladon, S., Eisner, E., Bucci, S., Oluwatayo, A., Martin, G. P., Sperrin, M.,
Ainsworth, J. D., & Faulkner, S. (2025). A systematic review of passive data
for remote monitoring in psychosis and schizophrenia. *npj Digital Medicine,
8*, 62-62. https://doi.org/10.1038/s41746-025-01451-2
 
Chan, M., Chung, K., Yung, K.-P., & Yeung, W. (2016). Sleep in schizophrenia:
A systematic review and meta-analysis of polysomnographic findings in
case-control studies. *Sleep Medicine Reviews, 32*, 69-84.
https://doi.org/10.1016/j.smrv.2016.03.001
 
Dong, M., Liao, D.-D., Tan, W., Lin, H.-C., & Wang, S. (2025). Sleep duration
and its associated factors in schizophrenia patients: a large-scale
cross-sectional survey. *BMC Psychiatry, 25*, 123-123.
https://doi.org/10.1186/s12888-025-06581-1
 
Hacımusalar, Y., Karaaslan, Ö., Mısır, E., Amuk, Ö. C., & Hacimusalar, G.
(2022). Sleep quality impairments in schizophrenia and bipolar affective
disorder patients continue during periods of remission: a case-controlled
study. *Sleep Science, 15*, 47-54. https://doi.org/10.5935/1984-0063.20210036
 
Hassan, L., Milton, A. C., Sawyer, C. S., Casson, A. J., Torous, J. B.,
Davies, A., Ruiz‐Yu, B., & Firth, J. (2025). Utility of Consumer-Grade
Wearable Devices for Inferring Physical and Mental Health Outcomes in Severe
Mental Illness: Systematic Review. *JMIR Mental Health, 12*, e65143-e65143.
https://doi.org/10.2196/65143
 
Meyer, N., Faulkner, S., McCutcheon, R. A., Pillinger, T., Dijk, D., &
MacCabe, J. H. (2020). Sleep and Circadian Rhythm Disturbance in Remitted
Schizophrenia and Bipolar Disorder: A Systematic Review and Meta-analysis.
*Schizophrenia Bulletin, 46*, 1126-1143.
https://doi.org/10.1093/schbul/sbaa024
 
Meyer, N., Joyce, D. W., Karr, C. J., De Vos, M., Dijk, D., Jacobson, N. C., &
MacCabe, J. H. (2021). The temporal dynamics of sleep disturbance and
psychopathology in psychosis: a digital sampling study. *Psychological
Medicine, 52*, 2741-2750. https://doi.org/10.1017/s0033291720004857
 
Pieters, L. E., Deenik, J., Hoogendoorn, A. W., Van Someren, E. J. W., & Van
Harten, P. N. (2024). Sleep and physical activity patterns in relation to
daily-life symptoms in psychosis: An actigraphy and experience sampling study.
*Psychiatry Research, 344*, 116320-116320.
https://doi.org/10.1016/j.psychres.2024.116320
 
Rogers, E. N., Gresswell, D. M., & Durrant, S. J. (2023). The relationship
between sleep and suicidality in schizophrenia spectrum and other psychotic
disorders: A systematic review. *Schizophrenia Research, 261*, 291-303.
https://doi.org/10.1016/j.schres.2023.10.010
 
Staples, P. C., Torous, J. B., Barnett, I., Carlson, K. W., Sandoval, L. R.,
Keshavan, M. S., & Onnela, J.-P. “. (2017). A comparison of passive and active
estimates of sleep in a cohort with schizophrenia. *Schizophrenia, 3*, 37-37.
https://doi.org/10.1038/s41537-017-0038-0
 
Thelagathoti, R. K., Siu, K., Ali, H., & Fernando, R. M. (2026). Integrated
Analysis of Circadian and Sleep Signatures in Depression and Schizophrenia
Using Multi-Day Actigraphy. *Bioengineering, 13*, 383-383.
https://doi.org/10.3390/bioengineering13040383
 
Wang, R., Aung, M. H., Abdullah, S., Brian, R., Campbell, A. T., Choudhury,
T., Hauser, M., Kane, J. M., Merrill, M., Scherer, E. A., Tseng, V. W. S., &
Ben‐Zeev, D. (2016). CrossCheck: toward passive sensing and detection of
mental health changes in people with schizophrenia. *ACM International Joint
Conference on Pervasive and Ubiquitous Computing (UbiComp)*, 886-897.
https://doi.org/10.1145/2971648.2971740
 
Wang, Z., Chen, M., Wei, Y., Zhuo, C., Xu, H., Li, W., & L. (2022). The causal
relationship between sleep traits and the risk of schizophrenia: a two-sample
bidirectional Mendelian randomization study. *BMC Psychiatry, 22*, 399-399.
https://doi.org/10.1186/s12888-022-03946-8
 
Warner, A. R., Du, X. M., Y., Noll, K. R., Gao, S., Adhikari, B. M.,
Kluwe‐Schiavon, B., Siatka, A., Savransky, A., Kochunov, P., & Hong, L. E.
(2025). Striatum volume and affective symptomatology are associated with sleep
in schizophrenia. *Journal of Psychiatric Research, 193*, 104-111.
https://doi.org/10.1016/j.jpsychires.2025.11.011
 
Wu, J., Wang, T., & Jiang, X. (2025). Sleep disorder is associated with
increased risk of major adverse cardiovascular events in patients with
schizophrenia. *Frontiers in Neurology, 16*, 1601319-1601319.
https://doi.org/10.3389/fneur.2025.1601319
 

