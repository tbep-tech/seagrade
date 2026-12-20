# create grpkey, the lookup between real group identity (agency and crew) and
# the anonymized group code shown on report cards, the index page, and the
# multi-year dashboard.
#
# Run this after data-raw/trndat.R rebuilds trndat with real identity intact
# (trndat's grp column has not yet been overwritten with anonymized codes when
# this script runs -- it still holds the original per-year letter).
#
# Codes must stay stable across future reruns: a previously-assigned agency's
# base code, and any previously-assigned per-row code, must never change once
# published. This script extends an existing data/grpkey.rda if present,
# assigning new codes only to agencies/rows not already covered.

library(dplyr)

old_grpkey <- NULL
if (file.exists('data/grpkey.rda')) {
  e <- new.env()
  load('data/grpkey.rda', envir = e)
  old_grpkey <- e$grpkey
}

rows <- trndat |>
  distinct(yr, grp, grpact, MonitoringAgency, Crew) |>
  # trndat stores unidentified agencies as the literal string 'NA' (see
  # data-raw/trndat.R), not a true missing value; convert so the usual
  # is.na() checks below work as intended
  mutate(MonitoringAgency = dplyr::na_if(MonitoringAgency, 'NA')) |>
  arrange(yr, grp)

# base codes: one stable integer per real agency, ordered by first appearance
# (ties within the same first year broken alphabetically), extended from any
# codes already assigned in a prior grpkey
agency_first_yr <- rows |>
  filter(!is.na(MonitoringAgency)) |>
  summarise(first_yr = min(yr), .by = MonitoringAgency) |>
  arrange(first_yr, MonitoringAgency)

if (!is.null(old_grpkey)) {
  prior_base <- old_grpkey |>
    filter(!is.na(MonitoringAgency)) |>
    distinct(MonitoringAgency, grpbase)
  next_code <- max(as.integer(prior_base$grpbase), 0) + 1
} else {
  prior_base <- tibble(MonitoringAgency = character(0), grpbase = character(0))
  next_code <- 1
}

new_agencies <- agency_first_yr |>
  filter(!MonitoringAgency %in% prior_base$MonitoringAgency) |>
  pull(MonitoringAgency)

new_base <- tibble(
  MonitoringAgency = new_agencies,
  grpbase = as.character(seq(next_code, length.out = length(new_agencies)))
)

base_lkp <- bind_rows(prior_base, new_base)

# per-row codes: bare base code for a single-crew agency-year, a/b/... suffix
# in order of the original letter code when an agency fielded more than one
# crew that year
rows <- rows |>
  left_join(base_lkp, by = 'MonitoringAgency') |>
  mutate(.orig_order = row_number()) |>
  arrange(yr, grpbase, .orig_order) |>
  mutate(
    n_crews = dplyr::n(),
    .suffix_idx = row_number(),
    .by = c(yr, grpbase)
  ) |>
  mutate(
    grp = dplyr::if_else(
      !is.na(grpbase) & n_crews > 1,
      paste0(grpbase, letters[.suffix_idx]),
      grpbase
    )
  )

# unidentified (NA-agency) rows: fresh, never-reused codes, continuing the
# overall sequence, carried forward from any prior grpkey
if (!is.null(old_grpkey)) {
  prior_na <- old_grpkey |> filter(is.na(MonitoringAgency))
  na_next_code <- max(c(as.integer(base_lkp$grpbase), suppressWarnings(as.integer(prior_na$grp))), 0) + 1
} else {
  prior_na <- tibble(yr = integer(0), grpact = character(0), grp = character(0))
  na_next_code <- max(as.integer(base_lkp$grpbase), 0) + 1
}

na_rows <- rows |>
  filter(is.na(MonitoringAgency)) |>
  select(-grp) |>
  left_join(
    prior_na |> select(yr, grpact, grp),
    by = c('yr', 'grpact')
  )

n_new_na <- sum(is.na(na_rows$grp))
if (n_new_na > 0) {
  na_rows$grp[is.na(na_rows$grp)] <- as.character(seq(na_next_code, length.out = n_new_na))
}
na_rows$grpbase <- na_rows$grp

grpkey <- rows |>
  filter(!is.na(MonitoringAgency)) |>
  bind_rows(na_rows) |>
  arrange(yr, grpbase) |>
  select(yr, grp, grpbase, grpact, MonitoringAgency, Crew)

usethis::use_data(grpkey, overwrite = TRUE, compress = 'xz')
