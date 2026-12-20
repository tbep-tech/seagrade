# Get scores for all groups in a year

Get the score for each metric and the total score for all groups in a
training year.

## Usage

``` r
anlz_allgrpscr(
  trndat,
  yr,
  consvar,
  raw = FALSE,
  raw_diff = FALSE,
  spp_diff = FALSE,
  cal = NULL,
  k = 50,
  metric = c(Abundance = "abs", `Blade Length` = "abs", `Short Shoot Density` = "pct")
)
```

## Arguments

- trndat:

  data frame of training data, see
  [`trndat`](https://tbep-tech.github.io/seagrade/reference/trndat.md)

- yr:

  integer, training year

- consvar:

  data frame of consensus values from
  [`anlz_consvar`](https://tbep-tech.github.io/seagrade/reference/anlz_consvar.md)
  for the same year

- raw:

  logical, return numeric scores from 0 to 100 instead of letter grades

- raw_diff:

  logical, return the raw metric scores before they are converted to a
  scale of 0 to 100

- spp_diff:

  logical, return the differences for each species that are used for the
  raw metric scores. If `TRUE`, the `raw`, `raw_diff`, and `cal`
  arguments are not used.

- cal:

  list of calibration values from
  [`anlz_calibrate`](https://tbep-tech.github.io/seagrade/reference/anlz_calibrate.md).
  If `NULL`, the lowest possible score is 50 for all metrics.

- k:

  numeric, maximum number of points that can be added to the lowest
  possible score. The default of 50 gives a lowest possible score of 100
  if all groups have the same raw score.

- metric:

  named character vector for the type of difference used to score each
  metric, see
  [`anlz_calibrate`](https://tbep-tech.github.io/seagrade/reference/anlz_calibrate.md).
  This should be the same as the value used for `cal`.

## Value

A data frame with one row for each group (`grpact`) and columns for
`Abundance`, `Blade Length`, `Short Shoot Density`, and `Total`. Values
are letter grades by default or numeric if `raw` is `TRUE`. The `Total`
column is not included if `raw_diff` is `TRUE`.

If `spp_diff` is `TRUE`, a data frame with one row for each group,
metric (`var`), and `Species`. The `aveval`, `consval`, `avediff`, and
`aveperc` columns are from
[`anlz_sppdiff`](https://tbep-tech.github.io/seagrade/reference/anlz_sppdiff.md).
The `devval` column is the difference used for scoring, based on
`metric`.

## Details

Scores are calculated as follows:

1.  The raw metric score is the average across species of the absolute
    differences from
    [`anlz_sppdiff`](https://tbep-tech.github.io/seagrade/reference/anlz_sppdiff.md).
    Species are not weighted because the weights are already applied to
    the transects. A lower raw score is better (step 7).

2.  Raw scores are converted to a linear scale where the group with the
    lowest raw score receives 100 and the group with the highest
    receives the lowest possible score for the year (step 9).

3.  The total score is the average of the three metric scores (step 10).

4.  Scores are converted to letter grades (step 10). The lower limits
    are 95 for A, 90 for A-, 85 for B+, 80 for B, 75 for B-, 70 for C+,
    65 for C, 60 for C-, and 55 for D+. Scores below 55 are a D.

The lowest possible score is at least 50. It is higher in years when
groups were more similar to each other than during the baseline period,
so that small differences do not cause low grades. It is calculated as
`50 + (1 - sd / mean_sd) * k`, where `sd` is the standard deviation
between groups for the year and `mean_sd` is the average from
[`anlz_calibrate`](https://tbep-tech.github.io/seagrade/reference/anlz_calibrate.md).

## See also

[`anlz_calibrate`](https://tbep-tech.github.io/seagrade/reference/anlz_calibrate.md),
[`anlz_allyrscr`](https://tbep-tech.github.io/seagrade/reference/anlz_allyrscr.md),
[`show_scrsum`](https://tbep-tech.github.io/seagrade/reference/show_scrsum.md)

## Examples

``` r
consvar <- anlz_consvar(trndat, 2025)
cal <- anlz_calibrate(trndat)

# letter grades
anlz_allgrpscr(trndat, 2025, consvar, cal = cal)
#> # A tibble: 9 × 5
#>   grpact                    Abundance `Blade Length` `Short Shoot Density` Total
#>   <chr>                     <chr>     <chr>          <chr>                 <chr>
#> 1 2025: EPCHC (Kevin Campb… B+        A              A-                    A-   
#> 2 2025: FDEP (FDEP DEAR)    B-        D+             B-                    C+   
#> 3 2025: FWRI (Allison Patr… C         A              B-                    B-   
#> 4 2025: HC-ES (Troy Green,… A         B+             A                     A-   
#> 5 2025: MCNRD (K Harkinson) C-        B+             A-                    B    
#> 6 2025: PCDEM (Sarah Nappi… B         B+             B-                    B    
#> 7 2025: SWFWMD (T. Harter,… A         B-             A-                    A-   
#> 8 2025: TBEP (SS, KFW, MB)  B         A              B                     B+   
#> 9 2025: TBW (RR, SB, BW, L… C+        B+             B                     B    

# numeric scores
anlz_allgrpscr(trndat, 2025, consvar, cal = cal, raw = TRUE)
#> # A tibble: 9 × 5
#>   grpact                    Abundance `Blade Length` `Short Shoot Density` Total
#>   <chr>                         <dbl>          <dbl>                 <dbl> <dbl>
#> 1 2025: EPCHC (Kevin Campb…      88.0           96.9                  93.8  92.9
#> 2 2025: FDEP (FDEP DEAR)         79.6           55.2                  77.9  70.9
#> 3 2025: FWRI (Allison Patr…      66.6           95.5                  77.6  79.9
#> 4 2025: HC-ES (Troy Green,…      95.7           88.1                 100    94.6
#> 5 2025: MCNRD (K Harkinson)      60.7           89.9                  94.4  81.7
#> 6 2025: PCDEM (Sarah Nappi…      84.8           85.5                  75.2  81.9
#> 7 2025: SWFWMD (T. Harter,…     100             79.0                  92.5  90.5
#> 8 2025: TBEP (SS, KFW, MB)       80.4          100                    84.2  88.2
#> 9 2025: TBW (RR, SB, BW, L…      72.3           87.5                  81.0  80.3

# raw metric scores
anlz_allgrpscr(trndat, 2025, consvar, raw_diff = TRUE)
#> # A tibble: 9 × 4
#>   grpact                          Abundance `Blade Length` `Short Shoot Density`
#>   <chr>                               <dbl>          <dbl>                 <dbl>
#> 1 2025: EPCHC (Kevin Campbell, K…     0.857          1.23                 0.171 
#> 2 2025: FDEP (FDEP DEAR)              1.01           8.93                 0.420 
#> 3 2025: FWRI (Allison Patranella…     1.26           1.5                  0.425 
#> 4 2025: HC-ES (Troy Green, Sarah…     0.714          2.87                 0.0727
#> 5 2025: MCNRD (K Harkinson)           1.37           2.53                 0.16  
#> 6 2025: PCDEM (Sarah Nappier, Ni…     0.917          3.33                 0.462 
#> 7 2025: SWFWMD (T. Harter, C. An…     0.633          4.53                 0.191 
#> 8 2025: TBEP (SS, KFW, MB)            1              0.667                0.322 
#> 9 2025: TBW (RR, SB, BW, LD, MS,…     1.15           2.97                 0.371 

# differences by species
anlz_allgrpscr(trndat, 2025, consvar, spp_diff = TRUE)
#> # A tibble: 113 × 8
#>    grpact                    var   Species aveval consval avediff aveperc devval
#>    <chr>                     <chr> <chr>    <dbl>   <dbl>   <dbl>   <dbl>  <dbl>
#>  1 2025: EPCHC (Kevin Campb… Abun… DR: Ac…    3       2       0.6   0.544    0.6
#>  2 2025: EPCHC (Kevin Campb… Abun… DR: Ch…    1       3      -1.7  -0.903   -1.7
#>  3 2025: EPCHC (Kevin Campb… Abun… DR: Gr…    4       1       1     1.13     1  
#>  4 2025: EPCHC (Kevin Campb… Abun… DR: Hy…    1       3      -2    -1       -2  
#>  5 2025: EPCHC (Kevin Campb… Abun… Halodu…    6       6       0.2   0.038    0.2
#>  6 2025: EPCHC (Kevin Campb… Abun… Syring…    4       4       0.5   0.141    0.5
#>  7 2025: EPCHC (Kevin Campb… Abun… Thalas…    5       5       0    -0.033    0  
#>  8 2025: EPCHC (Kevin Campb… Blad… Halodu…   12.4    13.2    -0.3  -0.504   -0.3
#>  9 2025: EPCHC (Kevin Campb… Blad… Syring…   10.2    13.9    -2.5  -0.608   -2.5
#> 10 2025: EPCHC (Kevin Campb… Blad… Thalas…   17.2    18       0.9  -0.335    0.9
#> # ℹ 103 more rows
```
