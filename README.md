# Diagnostic Test Performance Explorer

**▶ Live app:** https://gabrielleantonova.shinyapps.io/diagnostic-test-explorer/

An interactive R Shiny app that shows how the same diagnostic test can give very different
predictive values depending on where it is used.

![App screenshot](screenshot.png)

## The problem

Sensitivity and specificity describe a test. But a clinician or patient holding a result
wants to know something else: *given this result, how likely is it to be right?* That is the
positive and negative predictive value (PPV and NPV), and it depends heavily on how common
the disease is in the population being tested.

A test that is 90% sensitive and 95% specific sounds excellent. Used to screen a population
where 2% have the disease, only about 27% of positive results are true positives. This is
often misunderstood, including by health professionals.

## What the tool does

**Inputs:** sensitivity, specificity, prevalence, and number of people screened (default 1,000)

**Outputs**, all updating live as the inputs change:
- An expected 2×2 table (true/false positives and negatives, with totals)
- PPV and NPV as percentages
- A plain-language explanation ("of every 100 people who test positive, about 27 actually
  have the disease"), with messages that change depending on the results
- A chart of PPV and NPV across prevalence from 0.1% to 50%, marking the current inputs

## Method

Expected counts for a screened population of size *N*:

| | Disease present | Disease absent |
|---|---|---|
| **Test positive** | TP = N × p × Se | FP = N × (1 − p) × (1 − Sp) |
| **Test negative** | FN = N × p × (1 − Se) | TN = N × (1 − p) × Sp |

where *Se* = sensitivity, *Sp* = specificity and *p* = prevalence.

- **PPV** = TP / (TP + FP) = (Se × p) / [ Se × p + (1 − Sp)(1 − p) ]
- **NPV** = TN / (TN + FN) = Sp(1 − p) / [ Sp(1 − p) + (1 − Se) × p ]

This is Bayes' theorem with prevalence as the pre-test probability. *N* cancels out, so
PPV and NPV depend only on Se, Sp and p; *N* only scales the counts in the table.

## Limitations

- **Expected values, not a simulation.** Counts are averages and can be fractional (e.g.
  15.2 people); the table rounds them for display. There is no random variation and no
  confidence intervals.
- **Sensitivity and specificity are treated as fixed.** In practice they can vary between
  populations and settings (spectrum effects), and estimates from studies carry uncertainty.
- **Assumes a perfect reference standard** and a simple diseased/not-diseased split.
- **Single test only.** It does not model confirmatory or sequential testing strategies.
- **Prevalence is limited to 0.1%–50%**, which covers most screening scenarios.
- **Educational tool,** not for clinical decision-making.

## Built with

R and [Shiny](https://shiny.posit.co/), using base R graphics. Deployed on
[shinyapps.io](https://www.shinyapps.io/).

To run it locally: install R and the `shiny` package, download `app.R`, and run
`shiny::runApp()` from the same folder.

## Why I built this

As a medical laboratory scientist in a hospital lab, I saw that some test reports came
with basic interpretive comments for clinicians, but nothing that explained why the same
result can mean something very different depending on who is being tested. After studying
this in more depth during my Master of Global Health, I built this tool to make the
relationship between prevalence and predictive value visible and easy to explore.

## About

Built by Gabrielle Antonova, a medical laboratory scientist (ASCP) completing a Master of
Global Health at ISGlobal–University of Barcelona, as a first project in R.
