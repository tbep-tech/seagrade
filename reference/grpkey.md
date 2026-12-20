# Group identity key

Lookup between the real identity of a training group (agency and crew)
and the anonymized code shown on report cards, the report card index,
and the multi-year dashboard.

## Usage

``` r
grpkey
```

## Format

A data frame with one row for each year and group:

- yr:

  integer, training year

- grp:

  character, anonymized code for the group that year, matches `grp` in
  [`trndat`](https://tbep-tech.github.io/seagrade/reference/trndat.md)

- grpbase:

  character, stable anonymized code for the agency, the same across
  every year the agency appears. Equal to `grp` except when an agency
  fielded more than one group in a year (see details)

- grpact:

  character, full group name as the year, agency, and crew, matches
  `grpact` in
  [`trndat`](https://tbep-tech.github.io/seagrade/reference/trndat.md)

- MonitoringAgency:

  character, real agency of the group, `NA` if not identified

- Crew:

  character, real names or initials of the crew members

## Details

`grpbase` is a stable integer code assigned once per agency, in the
order the agency first appeared in the training data, and never changes
in later years. When an agency fielded more than one group in the same
year, each group's `grp` is `grpbase` with a letter suffix (e.g.,
`"2a"`, `"2b"`);
[`anlz_allyrscr`](https://tbep-tech.github.io/seagrade/reference/anlz_allyrscr.md)
aggregates these back to `grpbase` since the agency's score is averaged
across its groups that year (see
[`allyrscrs`](https://tbep-tech.github.io/seagrade/reference/allyrscrs.md)).
Rows with no identified agency (`MonitoringAgency` is `NA`) each get a
fresh code that is never reused and never matched to any other year.

This is the only place the real identity behind an anonymized group code
can be found. The script used to create this dataset is in
`data-raw/grpkey.R`.

## See also

Other datasets:
[`allyrscrs`](https://tbep-tech.github.io/seagrade/reference/allyrscrs.md),
[`trnagency`](https://tbep-tech.github.io/seagrade/reference/trnagency.md),
[`trndat`](https://tbep-tech.github.io/seagrade/reference/trndat.md)

## Examples

``` r
head(grpkey)
#> # A tibble: 6 × 6
#>      yr grp   grpbase grpact                              MonitoringAgency Crew 
#>   <int> <chr> <chr>   <chr>                               <chr>            <chr>
#> 1  2020 1     1       2020: MCNRD (K. Harkinson, J. P. N… MCNRD            K. H…
#> 2  2020 2     2       2020: PCDEM (Pinellas (Mauer, Barn… PCDEM            Pine…
#> 3  2020 3     3       2020: SWFWMD (CA BH LH MD MW)       SWFWMD           CA B…
#> 4  2020 4     4       2020: TBEP (Marcus, Sheila, Maya)   TBEP             Marc…
#> 5  2020 5     5       2020: TBW (Serra katie jordan paig… TBW              Serr…
#> 6  2020 6     6       2020: USF (Luis, Erica, Ray)        USF              Luis…
```
