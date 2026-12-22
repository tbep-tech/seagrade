# Training scores for all years

Scores for all years and monitoring agencies, created with
[`anlz_allyrscr`](https://tbep-tech.github.io/seagrade/reference/anlz_allyrscr.md).

## Usage

``` r
allyrscrs
```

## Format

A data frame with one row for each year, agency, and metric:

- yr:

  integer, training year

- grp:

  character, agency, as its anonymized base code, see
  [`grpkey`](https://tbep-tech.github.io/seagrade/reference/grpkey.md)

- var:

  character, metric as Abundance, Blade Length, Short Shoot Density, or
  Total

- scr:

  numeric, score from 0 to 100

- grd:

  character, letter grade

## Details

Scores are averaged if an agency had more than one group in a year. The
script used to create this dataset is in `data-raw/allyrscrs.R`.

## See also

Other datasets:
[`grpkey`](https://tbep-tech.github.io/seagrade/reference/grpkey.md),
[`trnagency`](https://tbep-tech.github.io/seagrade/reference/trnagency.md),
[`trndat`](https://tbep-tech.github.io/seagrade/reference/trndat.md)

## Examples

``` r
head(allyrscrs)
#> # A tibble: 6 × 5
#>      yr grp   var                   scr grd  
#>   <int> <chr> <chr>               <dbl> <chr>
#> 1  2020 1     Abundance            92.1 A-   
#> 2  2020 1     Blade Length        100   A    
#> 3  2020 1     Short Shoot Density  69.6 C    
#> 4  2020 1     Total                87.3 B+   
#> 5  2020 2     Abundance            76.4 B-   
#> 6  2020 2     Blade Length         81.2 B    
```
