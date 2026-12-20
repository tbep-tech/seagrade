test_that("grpkey has the expected format", {
  expect_true(all(c('yr', 'grp', 'grpbase', 'grpact', 'MonitoringAgency', 'Crew') %in% names(grpkey)))
  expect_false(any(duplicated(grpkey[, c('yr', 'grp')])))
  expect_false(any(duplicated(grpkey[, c('yr', 'grpact')])))
})

test_that("an agency's base code is the same across every year it appears", {
  chk <- grpkey[!is.na(grpkey$MonitoringAgency), ] |>
    dplyr::summarise(n = dplyr::n_distinct(grpbase), .by = MonitoringAgency)
  expect_true(all(chk$n == 1))
})

test_that("multi-crew years get a shared base code with a letter suffix", {
  multi <- grpkey[!is.na(grpkey$MonitoringAgency), ] |>
    dplyr::summarise(n = dplyr::n(), .by = c(yr, grpbase)) |>
    dplyr::filter(n > 1)
  expect_true(nrow(multi) > 0)

  sub <- grpkey[grpkey$yr == multi$yr[1] & grpkey$grpbase == multi$grpbase[1], ]
  expect_true(all(grepl(paste0('^', multi$grpbase[1], '[a-z]$'), sub$grp)))
})

test_that("unidentified agencies each get a fresh, unreused code", {
  unid <- grpkey[is.na(grpkey$MonitoringAgency), ]
  expect_true(nrow(unid) > 0)
  expect_false(any(duplicated(unid$grp)))
  expect_false(any(unid$grp %in% grpkey$grpbase[!is.na(grpkey$MonitoringAgency)]))
})
