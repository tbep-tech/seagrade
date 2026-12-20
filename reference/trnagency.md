# Seagrass monitoring agencies

Agencies that are assigned transects for annual seagrass monitoring in
Tampa Bay, as anonymized codes.

## Usage

``` r
trnagency
```

## Format

A character vector of anonymized agency codes (`grpbase` in
[`grpkey`](https://tbep-tech.github.io/seagrade/reference/grpkey.md))

## Details

Used by
[`anlz_allyrscr`](https://tbep-tech.github.io/seagrade/reference/anlz_allyrscr.md)
to select groups that conduct annual monitoring. The agencies are from
the `trnlns` dataset in the tbeptools package. The codes TBWI and SCWK
in that dataset are changed to TBW and SWK to match those used in
[`trndat`](https://tbep-tech.github.io/seagrade/reference/trndat.md),
then mapped to their anonymized code with
[`grpkey`](https://tbep-tech.github.io/seagrade/reference/grpkey.md).
The script used to create this dataset is in `data-raw/trnagency.R`.

## See also

Other datasets:
[`allyrscrs`](https://tbep-tech.github.io/seagrade/reference/allyrscrs.md),
[`grpkey`](https://tbep-tech.github.io/seagrade/reference/grpkey.md),
[`trndat`](https://tbep-tech.github.io/seagrade/reference/trndat.md)

## Examples

``` r
trnagency
#>  [1] "1"  "2"  "3"  "4"  "5"  "7"  "8"  "9"  "10" "11"
```
