# Show how to improve species identification

Create text with the species that were not correctly identified by a
group.

## Usage

``` r
show_sppimp(evalgrp, spp = c("seagrass", "non-sav"))
```

## Arguments

- evalgrp:

  data frame from
  [`anlz_evalgrp`](https://tbep-tech.github.io/seagrade/reference/anlz_evalgrp.md)
  for the group

- spp:

  character, type of species to show as `"seagrass"` or `"non-sav"` for
  macroalgae

## Value

Html text from [`html`](https://gt.rstudio.com/reference/html.html)

## Details

This creates the "Seagrass identification" and "Non-SAV identification"
sections on the How to improve page of the report card. The function is
used once for each.

Two types of errors are described. A missed species was reported by at
least two other groups at a transect but not by the selected group. A
false positive was reported by the selected group but not by any others.
Both include a link to the species guide. Each species is listed once
even if the error occurred at more than one transect.

## See also

[`anlz_evalgrp`](https://tbep-tech.github.io/seagrade/reference/anlz_evalgrp.md),
[`show_scrimp`](https://tbep-tech.github.io/seagrade/reference/show_scrimp.md),
[`render_report`](https://tbep-tech.github.io/seagrade/reference/render_report.md)

## Examples

``` r
consvar <- anlz_consvar(trndat, 2025)
grp <- unique(trndat$grpact[trndat$yr == 2025 & trndat$grp == '8'])
evalgrp <- anlz_evalgrp(trndat, 2025, grp, consvar)

show_sppimp(evalgrp, 'seagrass')
#> <span><h4>All species found, good job!</h4></span>
show_sppimp(evalgrp, 'non-sav')
#> <span><h4>Missed a few (DR: Acanthophora, DR: Chondria, DR: Hypnea)! Check out the species guide at the link <a target="_blank" href="https://drive.google.com/file/d/1naZpND_Ur90abqND-ZhZ_fJtBBiuetjt/view">here</a>. Reported one species not confirmed by any other group (DR: Laurencia)! Check out the species guide at the link <a target="_blank" href="https://drive.google.com/file/d/1naZpND_Ur90abqND-ZhZ_fJtBBiuetjt/view">here</a>.</h4></span>
```
