# Summarize differences from the consensus values by species

Summarize how much a group differed from the consensus values for each
species, as a weighted average across transects.

## Usage

``` r
anlz_sppdiff(
  evalgrp,
  vr = c("Abundance", "Blade Length", "Short Shoot Density")
)
```

## Arguments

- evalgrp:

  data frame from
  [`anlz_evalgrp`](https://tbep-tech.github.io/seagrade/reference/anlz_evalgrp.md)

- vr:

  character, metric to summarize as `"Abundance"`, `"Blade Length"`, or
  `"Short Shoot Density"`

## Value

A data frame with one row for each species and these columns:

- `Species`: species name

- `aveval`, `consval`: average reported and consensus values across
  transects. Abundance is rounded to the nearest category position.
  These are for display and are not used to calculate the differences.

- `avediff`: weighted average difference in the units of the metric

- `aveperc`: weighted average percent difference as a proportion

- `sdconsv`, `cvconsv`: average across transects of the standard
  deviation and coefficient of variation between groups, for reference

- `any_fp`, `any_missed`: logical, if the species was a false positive
  or was missed at any transect. These are included only for abundance
  and are for display.

## Details

The difference and its weight are calculated at each transect, then
combined into one value for each species. This function includes steps 4
to 6 of the scoring workflow.

**Differences.** Two types of differences are calculated at each
transect. The first is the reported minus the consensus value in the
units of the metric. The second is the symmetric percent difference,
which is the same difference divided by the average of the reported and
consensus values. Abundance is evaluated as the position of each
Braun-Blanquet category from 1 (no cover) to 8 (76-100% cover), so a
difference of 1 is one category.

**Weights.** Differences count for less at transects where the groups
disagreed with each other. The weight for the difference in units is
`1 / (1 + sdgrp)`, where `sdgrp` is the standard deviation across groups
from
[`anlz_evalgrp`](https://tbep-tech.github.io/seagrade/reference/anlz_evalgrp.md).
The weight for the percent difference is `1 / (1 + sdgrp / consval)`,
which is based on the coefficient of variation and does not depend on
the units. The weight is 1 if fewer than two groups reported a value.
The weights do not consider how the consensus values vary between
transects.

**Weighted average.** Differences are combined as the sum of the weights
times the differences, divided by the sum of the weights. The influence
of each transect is then proportional to its weight.

**Species identification errors.** These affect only abundance. A missed
species is given a reported value of no cover, so the difference is
larger if the species was more abundant. A false positive is given a
fixed difference of one category. The reported category is not used
because it is not evidence of whether the species was present.

**Blade length and short shoot density.** These include only the
seagrass species in
[`util_savspecies`](https://tbep-tech.github.io/seagrade/reference/util_savspecies.md)
because they are not measured for macroalgae. A transect is not used if
either the reported or consensus value is missing.

The results do not include a measure of how consistent the differences
were across transects. Most species are found at only two to four
transects, which is too few for a reliable estimate.

## See also

[`anlz_evalgrp`](https://tbep-tech.github.io/seagrade/reference/anlz_evalgrp.md),
[`anlz_allgrpscr`](https://tbep-tech.github.io/seagrade/reference/anlz_allgrpscr.md),
[`show_card`](https://tbep-tech.github.io/seagrade/reference/show_card.md)

## Examples

``` r
consvar <- anlz_consvar(trndat, 2025)
grp <- unique(trndat$grpact[trndat$yr == 2025 & trndat$grp == '8'])
evalgrp <- anlz_evalgrp(trndat, 2025, grp, consvar)

anlz_sppdiff(evalgrp, 'Abundance')
#> # A tibble: 7 × 9
#>   Species       avediff aveperc sdconsv cvconsv aveval consval any_fp any_missed
#>   <chr>           <dbl>   <dbl>   <dbl>   <dbl>  <dbl>   <dbl> <lgl>  <lgl>     
#> 1 DR: Acanthop…    -1.8  -0.632     0.2   0.056      2       4 FALSE  TRUE      
#> 2 DR: Chondria     -1.7  -0.903     0.5   0.196      1       3 FALSE  TRUE      
#> 3 DR: Hypnea       -2    -1         0.6   0.192      1       3 FALSE  TRUE      
#> 4 DR: Laurencia     1     1.1      NA    NA          4       1 TRUE   FALSE     
#> 5 Halodule         -1.2  -0.22      0.7   0.106      5       6 FALSE  FALSE     
#> 6 Syringodium      -0.5  -0.113     0.6   0.16       4       4 FALSE  FALSE     
#> 7 Thalassia        -0.6  -0.145     0.7   0.147      4       5 FALSE  FALSE     
anlz_sppdiff(evalgrp, 'Short Shoot Density')
#> # A tibble: 3 × 7
#>   Species     aveval consval avediff aveperc sdconsv cvconsv
#>   <chr>        <dbl>   <dbl>   <dbl>   <dbl>   <dbl>   <dbl>
#> 1 Halodule       8.3     7.2     1     0.07      1     0.271
#> 2 Syringodium    0.3     0.7    -0.4  -0.8       0.2   0.52 
#> 3 Thalassia      1.3     1.6    -0.3  -0.404     0.4   0.94 
```
