# Package index

## Calculate scores

Functions for scoring the training data, in the order they are used.

- [`anlz_consspp()`](https://tbep-tech.github.io/seagrade/reference/anlz_consspp.md)
  : Get the consensus species list
- [`anlz_consvar()`](https://tbep-tech.github.io/seagrade/reference/anlz_consvar.md)
  : Get the consensus values
- [`anlz_evalgrp()`](https://tbep-tech.github.io/seagrade/reference/anlz_evalgrp.md)
  : Compare values from one group to the consensus values
- [`anlz_sppdiff()`](https://tbep-tech.github.io/seagrade/reference/anlz_sppdiff.md)
  : Summarize differences from the consensus values by species
- [`anlz_calibrate()`](https://tbep-tech.github.io/seagrade/reference/anlz_calibrate.md)
  : Get calibration values from a baseline period
- [`anlz_allgrpscr()`](https://tbep-tech.github.io/seagrade/reference/anlz_allgrpscr.md)
  : Get scores for all groups in a year
- [`anlz_allyrscr()`](https://tbep-tech.github.io/seagrade/reference/anlz_allyrscr.md)
  : Get scores for all groups and years

## Show results

Functions for creating each section of a report card and the plot for
the multi-year dashboard.

- [`show_scrsum()`](https://tbep-tech.github.io/seagrade/reference/show_scrsum.md)
  : Show the overall score for a group
- [`show_evaltrntab()`](https://tbep-tech.github.io/seagrade/reference/show_evaltrntab.md)
  : Show a table of reported and consensus values by transect
- [`show_card()`](https://tbep-tech.github.io/seagrade/reference/show_card.md)
  : Show a summary card for one metric
- [`show_scrimp()`](https://tbep-tech.github.io/seagrade/reference/show_scrimp.md)
  : Show how to improve the score for a metric
- [`show_sppimp()`](https://tbep-tech.github.io/seagrade/reference/show_sppimp.md)
  : Show how to improve species identification
- [`show_allyrscr()`](https://tbep-tech.github.io/seagrade/reference/show_allyrscr.md)
  : Show scores over time for an agency

## Create report cards

Functions for creating complete report cards.

- [`render_index()`](https://tbep-tech.github.io/seagrade/reference/render_index.md)
  : Create an index page for the report cards
- [`render_report()`](https://tbep-tech.github.io/seagrade/reference/render_report.md)
  : Create report cards for a training year

## Datasets

Training data and supporting datasets.

- [`trndat`](https://tbep-tech.github.io/seagrade/reference/trndat.md) :
  Seagrass transect training data
- [`trnagency`](https://tbep-tech.github.io/seagrade/reference/trnagency.md)
  : Seagrass monitoring agencies
- [`allyrscrs`](https://tbep-tech.github.io/seagrade/reference/allyrscrs.md)
  : Training scores for all years
- [`grpkey`](https://tbep-tech.github.io/seagrade/reference/grpkey.md) :
  Group identity key

## Utility functions

Functions used by other functions.

- [`util_savspecies()`](https://tbep-tech.github.io/seagrade/reference/util_savspecies.md)
  : Seagrass species used for scoring
- [`util_troph()`](https://tbep-tech.github.io/seagrade/reference/util_troph.md)
  : Trophy icon for high grades
