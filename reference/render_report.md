# Create report cards for a training year

Create an html report card for each group in a training year.

## Usage

``` r
render_report(trndat, yr, outdir, grp = NULL, quiet = FALSE)
```

## Arguments

- trndat:

  data frame of training data for all years and groups, see
  [`trndat`](https://tbep-tech.github.io/seagrade/reference/trndat.md)

- yr:

  integer, training year

- outdir:

  character, path to an existing folder where the report cards are saved

- grp:

  character, anonymized codes for the groups to create from the `grp`
  column of `trndat`, see
  [`grpkey`](https://tbep-tech.github.io/seagrade/reference/grpkey.md).
  All groups are created if `NULL`.

- quiet:

  logical, suppress messages

## Value

The paths to the report cards, invisibly

## Details

Each report card is one html file with no other dependencies. Files are
named with the anonymized code for the group and the year, e.g.,
`8_2025.html`. An existing file with the same name is replaced. The
report title shows the anonymized code as "Group N" – the real agency
and crew are not shown, see
[`grpkey`](https://tbep-tech.github.io/seagrade/reference/grpkey.md) to
look them up.

The report cards are created from a Quarto template in the package. The
pages are assembled from these functions:

- **Scores**:
  [`show_scrsum`](https://tbep-tech.github.io/seagrade/reference/show_scrsum.md)
  for the overall summary,
  [`show_evaltrntab`](https://tbep-tech.github.io/seagrade/reference/show_evaltrntab.md)
  for the transect summary, and
  [`show_card`](https://tbep-tech.github.io/seagrade/reference/show_card.md)
  for each metric

- **How to improve**:
  [`show_scrimp`](https://tbep-tech.github.io/seagrade/reference/show_scrimp.md)
  for each metric and
  [`show_sppimp`](https://tbep-tech.github.io/seagrade/reference/show_sppimp.md)
  for species identification

The template can be viewed with
`file.edit(system.file("report/template.qmd", package = "seagrade"))`.

Scores depend on the results for all groups and on the baseline years
used by
[`anlz_calibrate`](https://tbep-tech.github.io/seagrade/reference/anlz_calibrate.md).
Use the complete data for `trndat` and the `yr` and `grp` arguments to
select report cards.

The Quarto command line tool is required and can be installed from
<https://quarto.org/>. It is included with recent versions of RStudio.

## See also

[`render_index`](https://tbep-tech.github.io/seagrade/reference/render_index.md)
to create a web page with links to the report cards

## Examples

``` r
if (FALSE) { # \dontrun{
# one group
render_report(trndat, 2025, outdir = tempdir(), grp = '8')

# all groups
render_report(trndat, 2025, outdir = tempdir())
} # }
```
