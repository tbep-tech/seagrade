# Show how to improve the score for a metric

Create text with the grade for one metric and a link to training
material if the grade could be improved.

## Usage

``` r
show_scrimp(
  allgrpscr,
  grp,
  vr = c("Abundance", "Blade Length", "Short Shoot Density")
)
```

## Arguments

- allgrpscr:

  data frame of letter grades from
  [`anlz_allgrpscr`](https://tbep-tech.github.io/seagrade/reference/anlz_allgrpscr.md)

- grp:

  character, full name of the group as in the `grpact` column of
  [`trndat`](https://tbep-tech.github.io/seagrade/reference/trndat.md)

- vr:

  character, metric to show as `"Abundance"`, `"Blade Length"`, or
  `"Short Shoot Density"`

## Value

Html text from [`html`](https://gt.rstudio.com/reference/html.html)

## Details

This creates one of the three metric sections at the top of the How to
improve page of the report card. The function is used once for each
metric.

Groups with an A or A- are told to keep up the good work. All other
groups receive a link to the part of the training video for the metric.

## See also

[`show_sppimp`](https://tbep-tech.github.io/seagrade/reference/show_sppimp.md),
[`render_report`](https://tbep-tech.github.io/seagrade/reference/render_report.md)

## Examples

``` r
consvar <- anlz_consvar(trndat, 2025)
cal <- anlz_calibrate(trndat)
allgrpscr <- anlz_allgrpscr(trndat, 2025, consvar, cal = cal)
grp <- unique(trndat$grpact[trndat$yr == 2025 & trndat$grp == 'C'])

show_scrimp(allgrpscr, grp, 'Blade Length')
#> <span><h3><b>A&nbsp;<svg aria-hidden="true" role="img" viewBox="0 0 576 512" style="height:1em;width:1.12em;vertical-align:-0.125em;margin-left:auto;margin-right:auto;font-size:inherit;fill:gold;overflow:visible;position:relative;"><path d="M400 0H176c-26.5 0-48.1 21.8-47.1 48.2c.2 5.3 .4 10.6 .7 15.8H24C10.7 64 0 74.7 0 88c0 92.6 33.5 157 78.5 200.7c44.3 43.1 98.3 64.8 138.1 75.8c23.4 6.5 39.4 26 39.4 45.6c0 20.9-17 37.9-37.9 37.9H192c-17.7 0-32 14.3-32 32s14.3 32 32 32H384c17.7 0 32-14.3 32-32s-14.3-32-32-32H357.9C337 448 320 431 320 410.1c0-19.6 15.9-39.2 39.4-45.6c39.9-11 93.9-32.7 138.2-75.8C542.5 245 576 180.6 576 88c0-13.3-10.7-24-24-24H446.4c.3-5.2 .5-10.4 .7-15.8C448.1 21.8 426.5 0 400 0zM48.9 112h84.4c9.1 90.1 29.2 150.3 51.9 190.6c-24.9-11-50.8-26.5-73.2-48.3c-32-31.1-58-76-63-142.3zM464.1 254.3c-22.4 21.8-48.3 37.3-73.2 48.3c22.7-40.3 42.8-100.5 51.9-190.6h84.4c-5.1 66.3-31.1 111.2-63 142.3z"/></svg></b></h3><h4>Looks good, keep doing what you're doing!</h4></span>
```
