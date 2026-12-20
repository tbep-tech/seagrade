# create trndat, seagrass transect training data for all years
#
# Run this script each year after the training data are entered in the Water
# Atlas portal, then run data-raw/allyrscrs.R to update the scores.

library(tbeptools)

trndat <- read_transect(training = TRUE) |>
  dplyr::filter(!Species %in% 'No Cover') |>
  # missing aveval entries break report generation. This also removes blade
  # length and short shoot density for a species where abundance is missing.
  dplyr::filter(!anyNA(aveval), .by = c(yr, grp, Site, Species))

# set 2026 MCNRD blade length and short shoot density to zero at all transects
# except 2, 7, and 8
trndat <- trndat |>
  dplyr::mutate(
    dplyr::across(
      c(aveval, sdval),
      ~ dplyr::if_else(
        yr == 2026 & MonitoringAgency == 'MCNRD' & !Site %in% c('2', '7', '8') &
          var %in% c('Blade Length', 'Short Shoot Density'),
        0, .x
      )
    )
  )

# build/extend grpkey (the real-identity lookup, see data-raw/grpkey.R) from
# this version of trndat, which still has the raw per-year letter grp code,
# then overwrite grp with the stable anonymized code from the key
source('data-raw/grpkey.R')

trndat <- trndat |>
  dplyr::select(-grp) |>
  dplyr::left_join(dplyr::select(grpkey, yr, grpact, grp), by = c('yr', 'grpact')) |>
  dplyr::relocate(grp, .after = yr)

usethis::use_data(trndat, overwrite = TRUE, compress = 'xz')
