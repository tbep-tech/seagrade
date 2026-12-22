# Get the consensus species list

Get the species considered present at each transect for a training year.

## Usage

``` r
anlz_consspp(trndat, yr, min_grps = 2)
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

A data frame with one row for each transect (`Site`) and `Species` on
the consensus list

## Details

A species is considered present at a transect if at least `min_grps`
groups reported it with an abundance greater than zero. This removes
likely misidentifications without requiring that all groups agree. The
list is specific to each transect, so a species can be present at one
transect and not at another.

The default of two is the minimum that still requires agreement between
groups. Higher values are stricter and were used to evaluate sensitivity
of the scores to this choice.

If `min_grps` is greater than the number of groups that reported in
`yr`, it's lowered to that number instead and a warning is issued. This
keeps the consensus list from being empty just because a stricter
threshold was requested than a year's participation can support.

This is step 1 of the scoring workflow.

## See also

[`anlz_consvar`](https://tbep-tech.github.io/seagrade/reference/anlz_consvar.md)

## Examples

``` r
anlz_consspp(trndat, 2025)
#> # A tibble: 17 × 2
#>    Site  Species         
#>    <chr> <chr>           
#>  1 10    Halodule        
#>  2 3     Halodule        
#>  3 3     Thalassia       
#>  4 6     Thalassia       
#>  5 7     DR: Acanthophora
#>  6 7     Halodule        
#>  7 7     Syringodium     
#>  8 7     Thalassia       
#>  9 8     DR: Acanthophora
#> 10 8     Halodule        
#> 11 8     Thalassia       
#> 12 9     Syringodium     
#> 13 9     Thalassia       
#> 14 7     DR: Chondria    
#> 15 9     DR: Chondria    
#> 16 6     DR: Chondria    
#> 17 9     DR: Hypnea      
```
