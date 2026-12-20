#' @keywords internal
"_PACKAGE"

# svglite is required by gtExtras for the graphs in show_evaltrntab

## usethis namespace: start
#' @importFrom dplyr .data
#' @importFrom svglite svglite
## usethis namespace: end
NULL

# column names used in dplyr, tidyr, and gt functions
utils::globalVariables(c(
  'Abundance', 'Abundance aveval', 'Abundance reported (most common)',
  'Abundance consval', 'Blade Length', 'Blade Length aveval',
  'Blade Length reported (average)', 'Blade Length consval',
  'Short Shoot Density', 'Short Shoot Density aveval',
  'Short Shoot Density reported (average)', 'Short Shoot Density consval',
  'Site', 'Species', 'Total', 'Transect', 'abuaveval', 'abuavenum',
  'abuconsnum', 'abuconsval', 'any_fp', 'any_missed', 'aveval', 'avediff',
  'aveperc', 'blavenum', 'blconsnum', 'cvgrp', 'dif', 'dirspp', 'dispval', 'evalgrp',
  'grp', 'grpact', 'is_fp', 'is_missed', 'is_sav', 'n_grps', 'pct', 'plotval',
  'scr', 'sdgrp', 'sppdat', 'ssavenum', 'ssconsnum', 'consval', 'val',
  'valtype', 'var', 'wt_abs', 'wt_pct', 'yr'
))
