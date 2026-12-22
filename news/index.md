# Changelog

## seagrade 1.1.0

- `anlz_truvar()` and `anlz_truespp()` are now
  [`anlz_consvar()`](https://tbep-tech.github.io/seagrade/reference/anlz_consvar.md)
  and
  [`anlz_consspp()`](https://tbep-tech.github.io/seagrade/reference/anlz_consspp.md),
  the `truvar` argument and `truval` column are now `consvar`/`consval`,
  and related internal names (`sdtruv`/`cvtruv`, `trucol`, etc.) follow
  the same “cons” convention, to avoid implying the cross-group average
  is an absolute ground truth.
- Added `grpkey`, a lookup between the real identity of a training group
  (agency and crew) and an anonymized code. `grp` in `trndat` and
  `allyrscrs`, and `trnagency`, now use this anonymized code instead of
  a per-year letter or the real agency name. Report cards, the report
  card index, and the multi-year dashboard now show “Group N” instead of
  the real agency and crew.
- [`anlz_consspp()`](https://tbep-tech.github.io/seagrade/reference/anlz_consspp.md)
  has a new `min_grps` argument (default 2, matching prior behavior) for
  the minimum number of groups that must report a species before it’s
  added to the consensus list.
  [`anlz_consvar()`](https://tbep-tech.github.io/seagrade/reference/anlz_consvar.md)
  and
  [`anlz_calibrate()`](https://tbep-tech.github.io/seagrade/reference/anlz_calibrate.md)
  pass this argument through to
  [`anlz_consspp()`](https://tbep-tech.github.io/seagrade/reference/anlz_consspp.md)/[`anlz_consvar()`](https://tbep-tech.github.io/seagrade/reference/anlz_consvar.md)
  so the whole scoring pipeline can be rerun under a different
  threshold.
- `min_grps`’s default is now 3 (was 2), the result of a sensitivity
  analysis showing scores and letter grades were more consistent with
  three groups required. This changes the consensus species list and, as
  a result, consensus values, scores, and grades, for every year.
  `allyrscrs` was rebuilt with the new default.

## seagrade 1.0.0

- First version of the package. Functions were moved from the
  [seagrasstransect-training-reports](https://github.com/tbep-tech/seagrasstransect-training-reports)
  repository and renamed. Scores are unchanged.
- Labels for the Braun-Blanquet categories are now no cover, solitary,
  few shoots, 1-5%, 6-25%, 26-50%, 51-75%, and 76-100%.
- Multi-year scores from
  [`anlz_allyrscr()`](https://tbep-tech.github.io/seagrade/reference/anlz_allyrscr.md)
  now include the TBW and SWK agencies by default.
- Report cards no longer describe the direction as varying by species
  only because a species matched the consensus value or had no
  measurements for blade length or short shoot density. Missed species
  for abundance now count as lower so that the text agrees with the
  plot.
