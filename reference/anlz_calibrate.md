# Get calibration values from a baseline period

Get the typical spread of scores between groups for each metric, using a
fixed baseline period.

## Usage

``` r
anlz_calibrate(
  trndat,
  metric = c(Abundance = "abs", `Blade Length` = "abs", `Short Shoot Density` = "pct"),
  n_cal_yrs = 5,
  min_grps = 2
)
```

## Arguments

- trndat:

  data frame of training data for all years, see
  [`trndat`](https://tbep-tech.github.io/seagrade/reference/trndat.md)

- metric:

  named character vector for the type of difference used to score each
  metric, see details. One unnamed value can be used for all metrics.

- n_cal_yrs:

  integer, number of years in the baseline period, starting with the
  earliest year in `trndat`

- min_grps:

  integer, minimum number of groups that must report a species with an
  abundance greater than zero for it to be considered present, see
  details

## Value

A list with two elements:

- `mean_sd`: named list with the average standard deviation for each
  metric

- `cal_yrs`: years in the baseline period

## Details

The spread is the standard deviation between groups of the raw metric
scores for one year. The spread is calculated for each year in the
baseline period and then averaged. Any year can then be compared to this
average to determine if groups were more or less similar than usual. The
comparison is used by
[`anlz_allgrpscr`](https://tbep-tech.github.io/seagrade/reference/anlz_allgrpscr.md)
to set the lowest possible score for the year. This is step 8 of the
scoring workflow.

`min_grps` is passed to
[`anlz_consvar`](https://tbep-tech.github.io/seagrade/reference/anlz_consvar.md)
for each year in the baseline period, so the calibration baseline
reflects the same consensus species threshold used to score the data.

**Baseline period.** The baseline is the earliest years in the data and
not all years. Scores from previous years would otherwise change each
time a new year was added. The data must include all baseline years even
if only one year is scored.

**Type of difference.** Values for `metric` are `"abs"` for the
difference in the units of the metric or `"pct"` for the percent
difference. The defaults are:

- Abundance uses `"abs"` because the categories have no units and have
  the same meaning for all species.

- Blade length uses `"abs"` because disagreement between groups does not
  increase for longer blades.

- Short shoot density uses `"pct"` because disagreement between groups
  increases with density. The percent difference prevents lower scores
  for species or years with dense seagrass.

The supporting analysis is in the scoring vignette.

## See also

[`anlz_allgrpscr`](https://tbep-tech.github.io/seagrade/reference/anlz_allgrpscr.md),
[`anlz_allyrscr`](https://tbep-tech.github.io/seagrade/reference/anlz_allyrscr.md)

## Examples

``` r
anlz_calibrate(trndat)
#> $mean_sd
#> $mean_sd$Abundance
#> [1] 0.3072699
#> 
#> $mean_sd$`Blade Length`
#> [1] 2.744026
#> 
#> $mean_sd$`Short Shoot Density`
#> [1] 0.2858295
#> 
#> 
#> $cal_yrs
#> [1] 2020 2021 2022 2023 2024
#> 
```
