# seagrade

<!-- badges: start -->
[![R-CMD-check](https://github.com/tbep-tech/seagrade/actions/workflows/R-CMD-check.yaml/badge.svg)](https://github.com/tbep-tech/seagrade/actions/workflows/R-CMD-check.yaml)
[![pkgdown](https://github.com/tbep-tech/seagrade/actions/workflows/pkgdown.yaml/badge.svg)](https://github.com/tbep-tech/seagrade/actions/workflows/pkgdown.yaml)
[![Codecov test coverage](https://codecov.io/gh/tbep-tech/seagrade/branch/main/graph/badge.svg)](https://codecov.io/gh/tbep-tech/seagrade?branch=main)
[![seagrade status badge](https://tbep-tech.r-universe.dev/seagrade/badges/version)](https://tbep-tech.r-universe.dev/seagrade)
<!-- badges: end -->

R package for grading the annual seagrass transect training conducted by the [Tampa Bay Estuary Program](https://tbep.org).

Field crews from several agencies assess the same locations at each training event. The package scores each group on how closely its values match the average across all groups for species abundance, blade length, and short shoot density. Report cards are created for each group to show areas of good performance and areas for improvement. The published report cards are available [here](https://tbep-tech.github.io/seagrasstransect-training-reports/).

Each report card has two pages. The first page shows the group's overall score and its scores for each metric, with the differences from the average for each species.

![](man/figures/reportcard_scores.png)

The second page shows where the group can improve, with links to resources for each metric and for species identification.

![](man/figures/reportcard_improve.png)

## Installation

Install the package from [r-universe](https://tbep-tech.r-universe.dev/seagrade):

```r
install.packages('seagrade', repos = c('https://tbep-tech.r-universe.dev', 'https://cloud.r-project.org'))
```

The development version can be installed from [GitHub](https://github.com/tbep-tech/seagrade):

```r
# install.packages('remotes')
remotes::install_github('tbep-tech/seagrade')
```

[Quarto](https://quarto.org/) is also required to create report cards. It is included with recent versions of RStudio.

## Usage

The training data for all years are included with the package. Get the grades for all groups in one year as follows:

```r
library(seagrade)

# consensus values for the year and calibration values from the baseline period
consvar <- anlz_consvar(trndat, 2025)
cal <- anlz_calibrate(trndat)

# grades for all groups
anlz_allgrpscr(trndat, 2025, consvar, cal = cal)
```

Create the report cards and a web page with links to each:

```r
render_report(trndat, 2025, outdir = 'docs')
render_index(trndat, outdir = 'docs')
```

## Vignettes

* [Get started](https://tbep-tech.github.io/seagrade/articles/seagrade.html): overview of the package
* [Report cards](https://tbep-tech.github.io/seagrade/articles/reportcard.html): how the report cards are created and what each section shows
* [Scoring method](https://tbep-tech.github.io/seagrade/articles/scoring.html): how scores are calculated
* [Worked example](https://tbep-tech.github.io/seagrade/articles/example.html): all calculations for one group

The [reference page](https://tbep-tech.github.io/seagrade/reference/index.html) has a list of all functions and datasets.

## Issues and suggestions

Please report any issues and suggestions on the [issues link](https://github.com/tbep-tech/seagrade/issues) for the repository.

## Contributing

Please view our [contributing](https://github.com/tbep-tech/seagrade/blob/main/.github/CONTRIBUTING.md) guidelines for any changes or pull requests.

## Code of Conduct

Please note that the seagrade project is released with a [Contributor Code of Conduct](https://tbep-tech.github.io/seagrade/CODE_OF_CONDUCT.html). By contributing to this project, you agree to abide by its terms.
