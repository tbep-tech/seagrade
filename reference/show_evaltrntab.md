# Show a table of reported and consensus values by transect

Create a table that compares the values reported by one group to the
consensus values for each species and transect.

## Usage

``` r
show_evaltrntab(evalgrp)
```

## Arguments

- evalgrp:

  data frame from
  [`anlz_evalgrp`](https://tbep-tech.github.io/seagrade/reference/anlz_evalgrp.md)

## Value

A [`gt`](https://gt.rstudio.com/reference/gt.html) table

## Details

This creates the "Transect summary" tab on the Scores page of the report
card.

Reported values are in blue and consensus values are in gray
parentheses. The bullet graphs show the same comparison, where the bar
is the consensus value and the vertical line is the reported value. A
single dash is shown for a species that was not reported by the group. A
double dash is shown if there is no consensus value because no other
group reported the species.

Rows are grouped by species because scores are based on the average
across transects for each species. Seagrasses are listed first, followed
by macroalgae with gray shading. Macroalgae are scored only on
abundance.

## See also

[`anlz_evalgrp`](https://tbep-tech.github.io/seagrade/reference/anlz_evalgrp.md),
[`render_report`](https://tbep-tech.github.io/seagrade/reference/render_report.md)

## Examples

``` r
consvar <- anlz_consvar(trndat, 2025)
grp <- unique(trndat$grpact[trndat$yr == 2025 & trndat$grp == 'C'])
evalgrp <- anlz_evalgrp(trndat, 2025, grp, consvar)

show_evaltrntab(evalgrp)


  
```
