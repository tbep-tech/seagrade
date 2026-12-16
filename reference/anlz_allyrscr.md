# Get scores for all groups and years

Get the score and letter grade for each metric and the total score for
all agencies and training years.

## Usage

``` r
anlz_allyrscr(
  trndat,
  na.rm = TRUE,
  usemon = TRUE,
  cal = NULL,
  metric = c(Abundance = "abs", `Blade Length` = "abs", `Short Shoot Density` = "pct")
)
```

## Arguments

- trndat:

  data frame of training data for all years, see
  [`trndat`](https://tbep-tech.github.io/seagrade/reference/trndat.md)

- na.rm:

  logical, remove groups that have no agency

- usemon:

  logical, return only agencies in
  [`trnagency`](https://tbep-tech.github.io/seagrade/reference/trnagency.md)
  that conduct annual seagrass monitoring

- cal:

  list of calibration values from
  [`anlz_calibrate`](https://tbep-tech.github.io/seagrade/reference/anlz_calibrate.md).
  If `NULL`, these are calculated from `trndat`.

- metric:

  named character vector for the type of difference used to score each
  metric, see
  [`anlz_calibrate`](https://tbep-tech.github.io/seagrade/reference/anlz_calibrate.md)

## Value

A data frame with one row for each year (`yr`), agency (`grp`), and
metric (`var`). Columns for `scr` and `grd` show the numeric score from
0 to 100 and the letter grade.

## Details

Some agencies had more than one group in a year. Numeric scores are
averaged in these cases, then converted to a letter grade.

## See also

[`allyrscrs`](https://tbep-tech.github.io/seagrade/reference/allyrscrs.md)
for the results in the package data,
[`anlz_allgrpscr`](https://tbep-tech.github.io/seagrade/reference/anlz_allgrpscr.md),
[`show_allyrscr`](https://tbep-tech.github.io/seagrade/reference/show_allyrscr.md)

## Examples

``` r
# \donttest{
anlz_allyrscr(trndat)
#> # A tibble: 200 × 5
#>       yr grp    var                   scr grd  
#>    <int> <chr>  <chr>               <dbl> <chr>
#>  1  2020 MCNRD  Abundance           100   A    
#>  2  2020 MCNRD  Blade Length        100   A    
#>  3  2020 MCNRD  Short Shoot Density  69.6 C    
#>  4  2020 MCNRD  Total                89.9 B+   
#>  5  2020 PCDEM  Abundance            81.7 B    
#>  6  2020 PCDEM  Blade Length         81.2 B    
#>  7  2020 PCDEM  Short Shoot Density  89.1 B+   
#>  8  2020 PCDEM  Total                84.0 B    
#>  9  2020 SWFWMD Abundance            50   D    
#> 10  2020 SWFWMD Blade Length         87.8 B+   
#> # ℹ 190 more rows
# }
```
