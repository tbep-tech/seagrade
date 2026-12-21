# Create an index page for the report cards

Create a web page with links to all report cards in a folder.

## Usage

``` r
render_index(trndat, outdir)
```

## Arguments

- trndat:

  data frame of training data for all years and groups, see
  [`trndat`](https://tbep-tech.github.io/seagrade/reference/trndat.md)

- outdir:

  character, path to the folder with report cards from
  [`render_report`](https://tbep-tech.github.io/seagrade/reference/render_report.md)

## Value

The path to the index page, invisibly

## Details

The page is saved as `index.html` in `outdir` and replaces an existing
file with the same name. Links are grouped by year with the most recent
first, arranged sequentially within each year by the anonymized group
code, and labeled "Group N" – the real agency and crew in `trndat` are
not shown, see
[`grpkey`](https://tbep-tech.github.io/seagrade/reference/grpkey.md) to
look them up. Only files named by
[`render_report`](https://tbep-tech.github.io/seagrade/reference/render_report.md),
e.g., `8_2025.html`, are included.

The page also has links to the multi-year dashboard and the scoring
vignette. A note with a contact email is shown above the most recent
year's groups for anyone who needs to look up their anonymized group
number.

## See also

[`render_report`](https://tbep-tech.github.io/seagrade/reference/render_report.md)

## Examples

``` r
if (FALSE) { # \dontrun{
render_report(trndat, 2025, outdir = tempdir())
render_index(trndat, outdir = tempdir())
} # }
```
