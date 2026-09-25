# Philips Coffee Maker Product Strategy

**Academic project | SAS | Choice-based conjoint analysis | Consumer segmentation**

How can consumer preferences inform the design of a new coffee maker? This project analyzes course-provided choice data and compares product configurations using a panel latent-class multinomial logit model.

This is an academic case study, not employment, consulting work or an implemented launch for Philips.

## Data and approach

- 185 respondents, each completing eight three-alternative choice tasks: 1,480 choice observations.
- Five attributes: brand, capacity, price, filter and grinder.
- Custom SAS PROC NLMIXED likelihood, with class membership fixed across each respondent's tasks.
- Compared 1–4 classes with 12 starts each (48 fits); selected four classes by BIC.
- Evaluated 35 new product configurations under addition and replacement strategies (70 scenarios).

## Findings

| Classes | Best log likelihood | BIC |
|---|---:|---:|
| 1 | -1298.71 | 2639.17 |
| 2 | -1110.63 | 2310.00 |
| 3 | -1073.63 | 2282.98 |
| 4 | -1043.82 | **2270.35** |

The largest segment (58.87%) places most importance on capacity. Other segments emphasize brand, or price and filter features. A 10-cup model with a filter and grinder at $59 maximizes simulated Philips choice share among the candidate additions. A $79 version merits consideration when cost and margin data become available.

All initial fits returned convergence status 0. Three additional precision checks, including two local starting-value perturbations, reproduced the selected log likelihood within approximately 1e-8. This supports local numerical stability, not proof of a global optimum.

**These are simulated stated-choice results, not actual sales gains.** Profitability, uncertainty intervals and out-of-sample predictive performance were not evaluated. Predictions assume the case's competitive assortment and no outside/no-purchase option.

## Files

- [Full analysis](philips_analysis.sas): data preparation, model comparison, segmentation and scenario simulation.
- [Numerical validation](philips_validation.sas): precision checks for the selected fit.
- [Results and limitations](Results_Summary.md): detailed interpretation.
- `*_display.csv`: rounded tables extracted from actual SAS output. Percentage fields retain their displayed percent signs.

## Reproduction

Requires SAS 9.4 with SAS/STAT or a suitable SAS Studio environment.

1. Obtain the authorized course dataset `coffeemakers.csv` separately; raw respondent data and instructor materials are not included here.
2. Upload the data and SAS scripts to your SAS server folder.
3. Edit `%let root=...;` in `philips_analysis.sas` to that folder's absolute server path.
4. Run `philips_analysis.sas`, then run `philips_validation.sas` in the same session. Validation references the four-class, third-start solution selected in the recorded run; if a different run selects another start, adjust that reference.
5. Review the SAS log and convergence output. The main analysis writes HTML and CSV reports to the configured folder.

The dataset has respondent and choice-set identifiers, a chosen-alternative index, and eight effect-coded attribute columns for each of three alternatives. The exact schema is specified in the analysis script. Without access to the source data, this repository supports code and results review but cannot be fully rerun.

## Attribution

The assignment describes the course data as originating from a commercial conjoint study for Philips. Original provenance has not been independently verified. AI assisted data checks, SAS implementation, troubleshooting and interpretation. Findings and assumptions should be reviewed before reuse.
