# Seagrass transect training data

Seagrass transect training data for all years and groups.

## Usage

``` r
trndat
```

## Format

A data frame with one row for each year, group, transect, species, and
metric:

- yr:

  integer, training year

- grp:

  character, anonymized code for the group, stable for the same agency
  across years, see
  [`grpkey`](https://tbep-tech.github.io/seagrade/reference/grpkey.md)

- grpact:

  character, full group name as the year, agency, and crew

- Crew:

  character, names or initials of the crew members

- MonitoringAgency:

  character, agency of the group

- Site:

  character, number of the transect (training location)

- Depth:

  integer, depth at the transect in cm

- Species:

  character, seagrass or macroalgae species

- var:

  character, metric as Abundance, Blade Length, or Short Shoot Density

- aveval:

  numeric, reported value. Abundance is a Braun-Blanquet value, blade
  length is in cm, and short shoot density is shoots per square meter

- sdval:

  numeric, standard deviation of the measurements used for the reported
  value, not available for abundance

## Details

Abundance uses these Braun-Blanquet categories: 0 is no cover, 0.1 is
solitary, 0.5 is few shoots, 1 is 1-5% cover, 2 is 6-25% cover, 3 is
26-50% cover, 4 is 51-75% cover, and 5 is 76-100% cover.

The data are imported from the Water Atlas with `read_transect` from the
tbeptools package. Entries with no cover or with missing values are
removed. Blade length and short shoot density for the MCNRD group in
2026 are set to zero at all transects except 2, 7, and 8. The script
used to create this dataset is in `data-raw/trndat.R`.

`grpact`, `Crew`, and `MonitoringAgency` keep the real agency and crew
identity and are not anonymized. Only `grp` is replaced with the
anonymized code from
[`grpkey`](https://tbep-tech.github.io/seagrade/reference/grpkey.md),
which is what report cards, the report card index, and the multi-year
dashboard display.

## See also

Other datasets:
[`allyrscrs`](https://tbep-tech.github.io/seagrade/reference/allyrscrs.md),
[`grpkey`](https://tbep-tech.github.io/seagrade/reference/grpkey.md),
[`trnagency`](https://tbep-tech.github.io/seagrade/reference/trnagency.md)

## Examples

``` r
head(trndat)
#> # A tibble: 6 × 11
#>      yr grp   grpact     Crew  MonitoringAgency Site  Depth Species var   aveval
#>   <int> <chr> <chr>      <chr> <chr>            <chr> <int> <chr>   <chr>  <dbl>
#> 1  2020 1     2020: MCN… K. H… MCNRD            1       -50 Halodu… Abun…    3  
#> 2  2020 1     2020: MCN… K. H… MCNRD            1       -50 Halodu… Blad…    0  
#> 3  2020 1     2020: MCN… K. H… MCNRD            1       -50 Halodu… Shor…    0  
#> 4  2020 1     2020: MCN… K. H… MCNRD            3       -60 Halodu… Abun…    5  
#> 5  2020 1     2020: MCN… K. H… MCNRD            3       -60 Halodu… Blad…   22  
#> 6  2020 1     2020: MCN… K. H… MCNRD            3       -60 Halodu… Shor…   27.3
#> # ℹ 1 more variable: sdval <dbl>
```
