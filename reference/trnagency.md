# Seagrass monitoring agencies

Agencies that are assigned transects for annual seagrass monitoring in
Tampa Bay.

## Usage

``` r
trnagency
```

## Format

A character vector of agency codes

## Details

Used by
[`anlz_allyrscr`](https://tbep-tech.github.io/seagrade/reference/anlz_allyrscr.md)
to select groups that conduct annual monitoring. The agencies are from
the `trnlns` dataset in the tbeptools package. The codes TBWI and SCWK
in that dataset are changed to TBW and SWK to match those used in
[`trndat`](https://tbep-tech.github.io/seagrade/reference/trndat.md).
The script used to create this dataset is in `data-raw/trnagency.R`.

## See also

Other datasets:
[`allyrscrs`](https://tbep-tech.github.io/seagrade/reference/allyrscrs.md),
[`trndat`](https://tbep-tech.github.io/seagrade/reference/trndat.md)

## Examples

``` r
trnagency
#>  [1] "EPCHC"  "FDEP"   "FWRI"   "HC-ES"  "MCNRD"  "PCDEM"  "SWFWMD" "SWK"   
#>  [9] "TBEP"   "TBW"   
```
