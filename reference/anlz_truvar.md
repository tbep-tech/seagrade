# Get the "true" values

Get the "true" value of each metric by transect and species for a
training year, as the average across groups.

## Usage

``` r
anlz_truvar(trndat, yr)
```

## Arguments

- trndat:

  data frame of training data, see
  [`trndat`](https://tbep-tech.github.io/seagrade/reference/trndat.md)

- yr:

  integer, training year

## Value

A data frame in long format with one row for each transect (`Site`),
`Species`, and metric (`var`). The "true" value is in the `truval`
column.

## Details

There is no independent measure of the correct values, so the average
across all groups is used as the "true" value. Only species on the
consensus list from
[`anlz_truespp`](https://tbep-tech.github.io/seagrade/reference/anlz_truespp.md)
are included. This prevents a species that was misidentified by one
group from affecting the values for all others.

Blade length and short shoot density are simple averages. Abundance is
the average of the Braun-Blanquet values, which is then assigned to the
nearest valid value (0, 0.1, 0.5, 1, 2, 3, 4, or 5). The lower value is
used if the average is exactly between two values.

This is step 2 of the scoring workflow.

## See also

[`anlz_truespp`](https://tbep-tech.github.io/seagrade/reference/anlz_truespp.md),
[`anlz_evalgrp`](https://tbep-tech.github.io/seagrade/reference/anlz_evalgrp.md)

## Examples

``` r
anlz_truvar(trndat, 2025)
#> # A tibble: 51 × 4
#>    Site  Species   var                 truval
#>    <chr> <chr>     <chr>                <dbl>
#>  1 10    Halodule  Abundance             3   
#>  2 10    Halodule  Blade Length          1.73
#>  3 10    Halodule  Short Shoot Density   0   
#>  4 3     Halodule  Abundance             4   
#>  5 3     Halodule  Blade Length         24.6 
#>  6 3     Halodule  Short Shoot Density   9   
#>  7 3     Thalassia Abundance             0.5 
#>  8 3     Thalassia Blade Length         23.0 
#>  9 3     Thalassia Short Shoot Density   1.04
#> 10 6     Thalassia Abundance             2   
#> # ℹ 41 more rows
```
