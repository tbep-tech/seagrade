# Worked example for one group

This vignette applies the workflow from the [scoring
vignette](https://tbep-tech.github.io/seagrade/articles/scoring.md) to
group 8 in 2025, starting from the raw per-transect data.

## Raw differences

The table below shows the raw data used for scoring. Each row is one
transect (site) and species (macroalgae or seagrass), with the group’s
reported value, the cross-group consensus value, and the weighted
difference between them for each metric (a percent difference for short
shoot density, a cm difference for blade length, a category-position
difference for abundance). The weighted difference column is already
discounted by the transect-level weight \\w\_{s,t}\\ and not simply the
difference between reported and consensus (unless the weight is 1).
Likewise, the “Average” row below each species is a true weighted
average of the transect-level values above it (the sum of the weighted
differences divided by the weights). An example for one species using
the weights follows this table.

[TABLE]

Table 1: Raw data and initial calculations for group 8 in 2025.
Macroalgae are shown first (no blade lengths or short shoot density)
followed by seagrass. The differences between reported and consensus are
weighted. Similarly, the Average row per species is a true weighted
average of the difference values (not a plain average).

To demonstrate how the weights are factored into the weighted
differences and the species averages, the table below shows the full
example for group 8’s short shoot density for *Thalassia*:

| Transect | Reported | Consensus | Percent difference | Cross-group CV (σ_(s,t)) | Weight (w_(s,t)) | Weighted % difference |
|----|----|----|----|----|----|----|
| 3 | 0.7 | 1.0 | -35% | 0.45 | 0.69 | -24% |
| 6 | 0.0 | 0.2 | -200% | 2.78 | 0.26 | -53% |
| 8 | 1.3 | 1.9 | -37% | 0.43 | 0.70 | -26% |
| 9 | 3.3 | 3.3 | 0% | 0.10 | 0.91 | 0% |

Table 2: Per-transect reported vs. consensus short shoot density for
*Thalassia*, group 8, 2025. The percent difference is computed
separately at each transect, then discounted by that transect’s
cross-group weight, before averaging.

Averaging the raw “Percent difference” column above gives -68%, which is
not what is used for the species average metric difference
(\\\bar{d}\_s\\). The average difference is based on the weighted
differences and the weights, estimated as a true weighted average. This
is done by summing the weighted differences (-1.03) and then dividing by
the weights (2.56), yielding -40%, matching the Average row for
*Thalassia*’s short shoot density in [Table 1](#tbl-example-evalgrp)
above.

## Scores

For each metric, the mean absolute difference per species
(\\\|\bar{d}\_s\|\\) is listed in a single comma-separated cell. The
“Raw score” row below it shows the plain average of those values, the
calibrated score floor, the rescaled numeric score, and the letter
grade. The raw score is a plain average since the differences per
species are already weighted.

[TABLE]

Table 3: Score derivation for group 8 in 2025. The ‘Species \|d̅s\|’ row
lists each species’ mean absolute difference from Steps 3-7 in one
comma-separated cell. The ‘Raw score’ row shows the average of those
values and its conversion to a calibrated numeric score and letter grade
via the score floor. \|d̅s\| is a percent difference (fraction) for short
shoot density, a cm difference for blade length, and a category-position
difference for abundance.

The figure below shows how raw scores map to numeric scores across all
groups for each metric. The gray line is the linear rescaling anchored
at 100 for the best group and at the score floor for the worst. Group 8
is highlighted in blue.

![](example_files/figure-html/fig-rescale-1.png)

Figure 1: Raw score to numeric score rescaling for all groups in 2025 by
metric. Each dot is one group and group 8 (blue) is highlighted with
drop lines to both axes. The gray line is the linear mapping from the
best group (lowest raw difference, numeric score 100) to the worst
(highest raw difference, score floor). The red dashed line shows the
calibrated score floor.

Finally, the table below shows the group’s scores with and without score
calibration. Because groups performed more similarly for all metrics
(short shoot density in particular) compared to the baseline period, the
floor raises all scores.

| Metric | Score without calibration | Score with calibration | Ratio (within-year spread / baseline mean) | Score floor |
|----|----|----|----|----|
| Abundance | 57.5 | 66.6 | 0.79 | 60 |
| Blade Length | 95.0 | 95.5 | 0.90 | 55 |
| Short Shoot Density | 54.8 | 77.6 | 0.50 | 75 |
| Average | 69.1 | 79.9 | \- | \- |

Table 4: Effect of calibration on scores for group 8 in 2025. The floor
is the lowest possible score any group could receive in this year for
each metric. Ratios less than one raise the floor above 50. The Average
row is the mean of the two score columns across the three metrics.
