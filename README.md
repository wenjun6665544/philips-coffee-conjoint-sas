# Philips Coffee Maker Product Strategy

**Academic Team Project | R · Excel · Choice-Based Conjoint Analysis · Consumer Segmentation**

## Project Overview

How can consumer preferences inform the design of a new Philips coffee maker? This project used choice-based conjoint analysis to identify consumer segments, evaluate product features, and compare the predicted market share of alternative designs.

## Data and Approach

- 185 respondents each completed eight choice tasks with three alternatives, yielding 1,480 choices and 4,440 rows in long format.
- The study tested five attributes: brand, carafe capacity, price, water filter, and built-in grinder.
- In R, I compared mixture multinomial logit models with one to four consumer segments using the `flexmix` package.
- The team used the selected model's coefficients and segment weights to simulate product scenarios in Excel. Each replacement scenario kept the four competing products fixed.

## Model Selection

| Consumer segments | BIC |
|---:|---:|
| 1 | 2,664.599 |
| **2** | **2,364.029** |
| 3 | 2,365.623 |
| 4 | 2,374.488 |

The two-segment model had the lowest BIC. The three-segment model was close, with a BIC 1.594 points higher. We used the two-segment model for the remaining analysis.

## Consumer Segments

| Segment | Estimated share | Main preferences |
|---|---:|---|
| Price-Sensitive | 71.3% | Capacity and price mattered most. This group preferred larger carafes to 5-cup models and valued both the water filter and grinder. |
| Premium Seekers | 28.7% | Brand and the built-in grinder mattered most. The model showed weaker evidence of price sensitivity within the tested range. |

Neither segment showed a statistically significant preference for a 15-cup carafe over a 10-cup carafe.

## Market Share Simulation

| Philips product configuration | Predicted Philips share |
|---|---:|
| Existing 10-cup model at $79, without filter or grinder | 32.8% |
| 10 cups at $79, with filter only | 54.6% |
| 10 cups at $79, with grinder only | 55.5% |
| **10 cups at $79, with filter and grinder** | **74.6%** |
| 15 cups at $79, with filter and grinder | 75.8% |

## Product Recommendation

Our team recommended replacing the existing Philips model with a **$79, 10-cup coffee maker with a water filter and built-in grinder**. The simulation projected a **41.8 percentage-point increase** in Philips' share, from 32.8% to 74.6%.

The 15-cup version added 1.2 percentage points of predicted share. We recommended 10 cups because the model showed no statistically significant preference for 15 cups in either segment. The 10-cup design's potential production cost advantage would need to be validated.

The share estimates reflect simulated choices among the products in the case, with no competitive response assumed.

## Earlier SAS Analysis

The repository also contains an earlier SAS implementation of this case. See the [SAS results summary](Results_Summary.md) for that version's model comparison and findings.
