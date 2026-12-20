# Compare values from one group to the consensus values

Combine the values reported by one group with the consensus values for
each transect and species.

## Usage

``` r
anlz_evalgrp(trndat, yr, grp, consvar)
```

## Arguments

- trndat:

  data frame of training data, see
  [`trndat`](https://tbep-tech.github.io/seagrade/reference/trndat.md)

- yr:

  integer, training year

- grp:

  character, full name of the group as in the `grpact` column of
  [`trndat`](https://tbep-tech.github.io/seagrade/reference/trndat.md)

- consvar:

  data frame of consensus values from
  [`anlz_consvar`](https://tbep-tech.github.io/seagrade/reference/anlz_consvar.md)

## Value

A data frame with one row for each transect (`Site`) and `Species`. Each
metric has three columns:

- `<metric> aveval`: value reported by the group

- `<metric> consval`: consensus value

- `<metric> sdgrp`: numeric, standard deviation across groups

Values for abundance are factors with labels for the Braun-Blanquet
categories. Values for blade length and short shoot density are
character strings rounded to one decimal.

## Details

Rows include all species that were reported by the group or that are on
the consensus list. A species identification error has a value on only
one side of the comparison:

- **Missed species**: the reported abundance is `NA` and the consensus
  abundance is not.

- **False positive**: the consensus abundance is `NA` and the reported
  abundance is not.

The `sdgrp` columns show how much the groups disagreed with each other
at a transect, as the standard deviation of the values reported by all
groups and not only `grp`. Large values indicate that a species was
difficult to assess at that transect. The columns are used for the
weights in
[`anlz_sppdiff`](https://tbep-tech.github.io/seagrade/reference/anlz_sppdiff.md).
For abundance, the standard deviation is calculated from the position of
each Braun-Blanquet category (1 to 8) and not from the Braun-Blanquet
values. It is `NA` if fewer than two groups reported a value.

This function includes step 3 of the scoring workflow and the comparison
used for step 4.

## See also

[`anlz_consvar`](https://tbep-tech.github.io/seagrade/reference/anlz_consvar.md),
[`anlz_sppdiff`](https://tbep-tech.github.io/seagrade/reference/anlz_sppdiff.md),
[`show_evaltrntab`](https://tbep-tech.github.io/seagrade/reference/show_evaltrntab.md)

## Examples

``` r
consvar <- anlz_consvar(trndat, 2025)

# full name for group C
grp <- unique(trndat$grpact[trndat$yr == 2025 & trndat$grp == 'C'])

anlz_evalgrp(trndat, 2025, grp, consvar)
#> # A tibble: 19 × 11
#>    Site  Species    `Abundance aveval` `Abundance consval` `Blade Length aveval`
#>    <chr> <chr>      <fct>              <fct>               <chr>                
#>  1 10    Halodule   6-25%              26-50%              5.6                  
#>  2 3     Halodule   6-25%              51-75%              20.6                 
#>  3 3     Thalassia  solitary           few shoots          6.2                  
#>  4 6     Thalassia  6-25%              6-25%               17.4                 
#>  5 7     DR: Acant… 1-5%               1-5%                NA                   
#>  6 7     Halodule   6-25%              26-50%              20.8                 
#>  7 7     Syringodi… 1-5%               6-25%               23.8                 
#>  8 7     Thalassia  6-25%              26-50%              33.8                 
#>  9 8     DR: Laure… few shoots         NA                  NA                   
#> 10 8     Halodule   6-25%              26-50%              15.2                 
#> 11 8     Thalassia  6-25%              6-25%               21.8                 
#> 12 9     Thalassia  6-25%              26-50%              22.6                 
#> 13 9     DR: Laure… 1-5%               NA                  NA                   
#> 14 9     Syringodi… few shoots         few shoots          18.4                 
#> 15 8     DR: Acant… NA                 1-5%                NA                   
#> 16 7     DR: Chond… NA                 few shoots          NA                   
#> 17 9     DR: Chond… NA                 few shoots          NA                   
#> 18 6     DR: Chond… NA                 solitary            NA                   
#> 19 9     DR: Hypnea NA                 few shoots          NA                   
#> # ℹ 6 more variables: `Blade Length consval` <chr>,
#> #   `Short Shoot Density aveval` <chr>, `Short Shoot Density consval` <chr>,
#> #   `Abundance sdgrp` <dbl>, `Blade Length sdgrp` <dbl>,
#> #   `Short Shoot Density sdgrp` <dbl>
```
