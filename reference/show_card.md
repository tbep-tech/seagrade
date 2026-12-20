# Show a summary card for one metric

Create a card with the grade, a plot, and text that summarize how one
group performed for a metric.

## Usage

``` r
show_card(
  evalgrp,
  grp,
  allgrpscr,
  vr = c("Abundance", "Blade Length", "Short Shoot Density"),
  metric = c(Abundance = "abs", `Blade Length` = "abs", `Short Shoot Density` = "pct")
)
```

## Arguments

- evalgrp:

  data frame from
  [`anlz_evalgrp`](https://tbep-tech.github.io/seagrade/reference/anlz_evalgrp.md)
  for the group

- grp:

  character, full name of the group as in the `grpact` column of
  [`trndat`](https://tbep-tech.github.io/seagrade/reference/trndat.md)

- allgrpscr:

  data frame of letter grades from
  [`anlz_allgrpscr`](https://tbep-tech.github.io/seagrade/reference/anlz_allgrpscr.md)

- vr:

  character, metric to show as `"Abundance"`, `"Blade Length"`, or
  `"Short Shoot Density"`

- metric:

  named character vector for the type of difference to show for each
  metric, see
  [`anlz_calibrate`](https://tbep-tech.github.io/seagrade/reference/anlz_calibrate.md).
  This should be the same as the value used for `allgrpscr` so that the
  card shows the differences used for the grade.

## Value

A
[`value_box`](https://rstudio.github.io/bslib/reference/value_box.html)
with a plotly graph

## Details

This creates one of the three metric cards at the bottom of the Scores
page of the report card. The function is used once for each metric.

The plot has one bar for each species to show the average difference
from the consensus values from
[`anlz_sppdiff`](https://tbep-tech.github.io/seagrade/reference/anlz_sppdiff.md).
Bars above zero are higher than the consensus values and bars below zero
are lower. Differences are categories for abundance, cm for blade
length, and percent for short shoot density.

The text has the grade, a comparison to the other groups, and the
difference for each species. Grades are relative to the other groups in
the same year, so an A does not mean that all differences were zero.

The text also describes if the group was typically higher or lower than
the consensus values or if this varied by species. This is based on the
bars in the plot:

- Species that match the consensus values are not used. For example, a
  group is typically lower if one species matches and all others are
  lower.

- Missed species for abundance count as lower because they are scored as
  no cover. These are orange in the plot.

- Species with no measurements from the group for blade length or short
  shoot density are not used because there is no difference to score.
  These are described as not recorded.

- False positives for abundance are not used because the difference is
  always one category. These are described in the text and not included
  in the plot.

The direction is not described for a grade of A or if all species match.

## See also

[`anlz_sppdiff`](https://tbep-tech.github.io/seagrade/reference/anlz_sppdiff.md),
[`anlz_allgrpscr`](https://tbep-tech.github.io/seagrade/reference/anlz_allgrpscr.md),
[`render_report`](https://tbep-tech.github.io/seagrade/reference/render_report.md)

## Examples

``` r
consvar <- anlz_consvar(trndat, 2025)
cal <- anlz_calibrate(trndat)
allgrpscr <- anlz_allgrpscr(trndat, 2025, consvar, cal = cal)
grp <- unique(trndat$grpact[trndat$yr == 2025 & trndat$grp == 'C'])
evalgrp <- anlz_evalgrp(trndat, 2025, grp, consvar)

crd <- show_card(evalgrp, grp, allgrpscr, 'Abundance')

# view in a browser
if(interactive())
  bslib::page_fluid(crd)
```
