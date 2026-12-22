# Show the overall score for a group

Create text with the total score for one group and how it compares to
all other groups.

## Usage

``` r
show_scrsum(allgrpscr, grp)
```

## Arguments

- allgrpscr:

  data frame of letter grades from
  [`anlz_allgrpscr`](https://tbep-tech.github.io/seagrade/reference/anlz_allgrpscr.md)

- grp:

  character, full name of the group as in the `grpact` column of
  [`trndat`](https://tbep-tech.github.io/seagrade/reference/trndat.md)

## Value

Character string of html text. Use
[`html`](https://gt.rstudio.com/reference/html.html) to show the results
in a document.

## Details

This creates the "Overall summary" tab on the Scores page of the report
card.

The left side has the letter grade and the number of groups with a
higher, lower, or the same grade. The number with a higher grade is not
shown if the group received an A and the number with a lower grade is
not shown if the group received a D. The right side explains how scores
are calculated, with a link to the scoring vignette.

## See also

[`anlz_allgrpscr`](https://tbep-tech.github.io/seagrade/reference/anlz_allgrpscr.md),
[`render_report`](https://tbep-tech.github.io/seagrade/reference/render_report.md)

## Examples

``` r
consvar <- anlz_consvar(trndat, 2025)
cal <- anlz_calibrate(trndat)
allgrpscr <- anlz_allgrpscr(trndat, 2025, consvar, cal = cal)
grp <- unique(trndat$grpact[trndat$yr == 2025 & trndat$grp == '8'])

gt::html(show_scrsum(allgrpscr, grp))
#> 
#>     <table>
#>       <tr>
#>         <td><h1>&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;<b>B+</b> overall score</h1><h3>&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;<b>Three</b> groups had a higher score</h3><h3>&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;<b>Three</b> groups had a lower score</h3><h3>&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;<b>Two</b> groups had the same score</h3></td><td><h2><b>How are scores calculated?</b></h2><h4>Your group's overall score reflects how closely your reported values match the group averages, calibrated against typical performance from a fixed baseline period of past training years. The overall score is based on the average of the scores below for species abundance, blade length, and short shoot density. To learn more about how scores are calculated, check out the <a target="_blank" href="https://tbep-tech.github.io/seagrade/articles/scoring.html">scoring document</a>.</h4></td></tr>
#>     </table>
```
