# Get the consensus values

Get the consensus value of each metric by transect and species for a
training year, as the average across groups.

## Usage

``` r
anlz_consvar(trndat, yr, min_grps = 3)
```

## Arguments

- trndat:

  data frame of training data, see
  [`trndat`](https://tbep-tech.github.io/seagrade/reference/trndat.md)

- yr:

  integer, training year

- min_grps:

  integer, minimum number of groups that must report a species with an
  abundance greater than zero for it to be considered present, see
  details

## Value

A data frame in long format with one row for each transect (`Site`),
`Species`, and metric (`var`). The consensus value is in the `consval`
column.

## Details

There is no independent measure of the correct values, so the average
across all groups is used as the consensus value. Only species on the
consensus list from
[`anlz_consspp`](https://tbep-tech.github.io/seagrade/reference/anlz_consspp.md)
are included. This prevents a species that was misidentified by one
group from affecting the values for all others.

Blade length and short shoot density are simple averages. Abundance is
the average of the Braun-Blanquet values, which is then assigned to the
nearest valid value (0, 0.1, 0.5, 1, 2, 3, 4, or 5). The lower value is
used if the average is exactly between two values.

This is step 2 of the scoring workflow.

## See also

[`anlz_consspp`](https://tbep-tech.github.io/seagrade/reference/anlz_consspp.md),
[`anlz_evalgrp`](https://tbep-tech.github.io/seagrade/reference/anlz_evalgrp.md)

## Examples

``` r
anlz_consvar(trndat, 2025)
#> # A tibble: 39 × 4
#>    Site  Species   var                 consval
#>    <chr> <chr>     <chr>                 <dbl>
#>  1 10    Halodule  Abundance              3   
#>  2 10    Halodule  Blade Length           1.73
#>  3 10    Halodule  Short Shoot Density    0   
#>  4 3     Halodule  Abundance              4   
#>  5 3     Halodule  Blade Length          24.6 
#>  6 3     Halodule  Short Shoot Density    9   
#>  7 3     Thalassia Abundance              0.5 
#>  8 3     Thalassia Blade Length          23.0 
#>  9 3     Thalassia Short Shoot Density    1.04
#> 10 6     Thalassia Abundance              2   
#> # ℹ 29 more rows
```
