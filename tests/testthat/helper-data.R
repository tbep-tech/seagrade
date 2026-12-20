# Small dataset with one year, three groups, and two transects. Expected values in
# the tests are calculated by hand.
#
# Transect 1: Halodule by all groups, Thalassia missed by CCC
# Transect 2: Halodule by all groups, Gracilaria only by CCC (false positive)
toydat <- tibble::tribble(
  ~grpact,            ~Site, ~Species,         ~Abundance, ~`Blade Length`, ~`Short Shoot Density`,
  '2020: AAA (x)',    '1',   'Halodule',       2,          10,              100,
  '2020: BBB (y)',    '1',   'Halodule',       2,          12,              200,
  '2020: CCC (z)',    '1',   'Halodule',       3,          14,              300,
  '2020: AAA (x)',    '1',   'Thalassia',      3,          20,              50,
  '2020: BBB (y)',    '1',   'Thalassia',      3,          20,              50,
  '2020: AAA (x)',    '2',   'Halodule',       1,          10,              100,
  '2020: BBB (y)',    '2',   'Halodule',       1,          10,              100,
  '2020: CCC (z)',    '2',   'Halodule',       1,          16,              100,
  '2020: CCC (z)',    '2',   'DR: Gracilaria', 4,          0,               0
) |>
  tidyr::pivot_longer(
    c('Abundance', 'Blade Length', 'Short Shoot Density'),
    names_to = 'var', values_to = 'aveval'
  ) |>
  dplyr::mutate(yr = 2020, grp = substr(grpact, 7, 7))

toycons <- anlz_consvar(toydat, 2020)
toyevl <- anlz_evalgrp(toydat, 2020, '2020: CCC (z)', toycons)

# grades for text, CCC is the lowest and BBB is the highest
toyscr <- anlz_allgrpscr(toydat, 2020, toycons)

# package data, group C in 2025 is the example used in the vignettes
exgrp <- unique(trndat$grpact[trndat$yr == 2025 & trndat$grp == 'C'])
excons <- anlz_consvar(trndat, 2025)
excal <- anlz_calibrate(trndat)
exscr <- anlz_allgrpscr(trndat, 2025, excons, cal = excal)
exevl <- anlz_evalgrp(trndat, 2025, exgrp, excons)

# data frame of grades for any set of total scores
mkscr <- function(grds){
  tibble::tibble(
    grpact = letters[seq_along(grds)],
    Abundance = grds, `Blade Length` = grds, `Short Shoot Density` = grds, Total = grds
  )
}
