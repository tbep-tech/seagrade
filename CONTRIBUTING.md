# Contributing to seagrade

This document describes how to propose a change to seagrade.

## Fixing typos

You can fix typos, spelling mistakes, or grammatical errors in the
documentation directly using the GitHub web interface, as long as the
changes are made in the source file. Edit the roxygen comments in a `.R`
file in the `R` folder and not the `.Rd` files in the `man` folder.

## Larger changes

Please file an [issue](https://github.com/tbep-tech/seagrade/issues)
before making a larger change so that it can be discussed with the
package maintainers. If you found a bug, please include a minimal
[reprex](https://www.tidyverse.org/help/#reprex).

Changes to the scoring functions can affect grades that are already
published. Please describe any expected effect on scores in the issue.

### Pull request process

- Create a Git branch for each pull request.
- Run `devtools::document()` if you change any roxygen comments. We use
  [roxygen2](https://roxygen2.r-lib.org/) with Markdown syntax for
  documentation.
- Add or update tests for your change. We use
  [testthat](https://testthat.r-lib.org/) for unit tests.
- Run `devtools::check()` and confirm that there are no errors or
  warnings.
- Add a bullet to the top of `NEWS.md` that describes the change.

### Updating the training data

1.  Run `data-raw/trndat.R` to import the current data from the Water
    Atlas.
2.  Run `data-raw/allyrscrs.R` to update the scores for all years.
3.  Run `devtools::test()` to check the results.

## Code of Conduct

Please note that the seagrade project is released with a [Contributor
Code of
Conduct](https://tbep-tech.github.io/seagrade/CODE_OF_CONDUCT.html). By
contributing to this project you agree to abide by its terms.
