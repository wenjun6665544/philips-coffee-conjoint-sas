# Philips coffee maker conjoint analysis — academic project

SAS execution completed on the course dataset using PROC NLMIXED. The analysis contains 185 independent respondent panels, each with eight three-alternative choice tasks (1,480 observations). No missing cells or duplicated respondent/task keys were found.

## Model comparison

Twelve deterministic starting points were fitted for each class count. All 48 fits returned SAS convergence status 0, although different local maxima occurred for the mixture models.

| Classes | Parameters | Best log likelihood | AIC | BIC |
|---|---:|---:|---:|---:|
| 1 | 8 | -1298.71 | 2613.41 | 2639.17 |
| 2 | 17 | -1110.63 | 2255.25 | 2310.00 |
| 3 | 26 | -1073.63 | 2199.26 | 2282.98 |
| 4 | 35 | -1043.82 | 2157.64 | 2270.35 |

The four-class model has the lowest BIC among the tested 1–4 classes. BIC uses 185 independent respondents, not 1,480 repeated tasks. The class is held constant across each respondent's eight choices. The likelihood uses effect-coded attributes and no alternative-specific intercepts.

The best four-class solution occurred once in the twelve broad starts. Three additional high-precision fits, including two small perturbations of that solution, all returned status 0 and log likelihood -1043.8207521 (agreement within 0.00000001). This verifies local numerical stability; it does not prove a global optimum. The segment and scenario tables below retain the original selected fit.

## Segment interpretation

| Segment | Estimated share | Main preference pattern |
|---|---:|---|
| 1 | 58.87% | Capacity is most important (40.15%); strongly disfavors 5 cups, with a slight preference for 10 over 15 cups. |
| 2 | 16.78% | Brand is most important (35.07%); prefers Cuisinart and Philips over Krups and values a grinder. Price preferences are nonmonotonic and should not be treated as a causal demand curve. |
| 3 | 10.16% | Brand is most important (44.25%); strongly prefers Philips. The negative grinder coefficient has uncertainty and should not be overstated. |
| 4 | 14.20% | Filter (33.00%) and price (32.87%) dominate; prefers a filter and the lowest tested price. |

Segment labels are interpretations of estimated preferences, not known demographic groups. Importance is computed from part-worth ranges and depends on the tested attribute levels.

## Product recommendation

Simulated 35 distinct new Philips designs: three capacities × three prices × two filter levels × two grinder levels, excluding the existing Philips design. Each is evaluated as an addition and as a replacement, for 70 scenarios.

The share-maximizing addition is a **10-cup, $59 Philips coffee maker with filter and grinder**. In the case's closed choice set, baseline Philips share is 26.97%; the new option receives 61.52% and the existing Philips product retains 11.47%, for total Philips share of 72.99%. The unrounded calculation gives a 46.01 percentage-point net increase and 15.50 percentage-point existing-product loss. Rounding may cause visible totals to differ by 0.01 point.

A $79 version with the same features yields 71.70% total simulated Philips share. It is a useful alternative to investigate once product costs are available. These results rank **choice share**, not profit. No cost data support a profit-optimal price or configuration.

## Limits and source

The assignment attributes the course dataset to a commercial conjoint study for Philips. The underlying study report, sampling frame, date and external provenance have not been independently verified. This is stated-choice data supplied for a course, not observed sales or current market research.

The simulation assumes the five case products and the proposed design, with no outside/no-purchase option. Shares are conditional on that assortment. No holdout validation, bootstrap confidence intervals, implementation or realized sales uplift is claimed. Four classes were best among those tested, not proven globally optimal across all class counts.

Local CSV files ending in `_display.csv` reproduce rounded SAS tables extracted from the browser; full-precision exports are in the SAS server project folder. 

## AI use and student review

AI assisted data checks, SAS likelihood implementation, execution, interpretation and resume drafting. Preserve the conversation and revisions for the course's AI-use appendix. The student should review the code, model assumptions and results and be prepared to explain them. This summary is not represented as a student-authored final assignment submission.

