# Seagrass species used for scoring

Get the names of the submerged aquatic vegetation (SAV) species.

## Usage

``` r
util_savspecies()
```

## Value

Character vector of genus names as they appear in the `Species` column
of [`trndat`](https://tbep-tech.github.io/seagrade/reference/trndat.md)

## Details

Seagrasses are scored on abundance, blade length, and short shoot
density. All other species in the training data are macroalgae, which
are scored only on abundance. This function is used to separate the two.

## See also

[`anlz_sppdiff`](https://tbep-tech.github.io/seagrade/reference/anlz_sppdiff.md),
[`show_sppimp`](https://tbep-tech.github.io/seagrade/reference/show_sppimp.md)

## Examples

``` r
util_savspecies()
#> [1] "Halodule"    "Syringodium" "Thalassia"   "Halophila"   "Ruppia"     
```
