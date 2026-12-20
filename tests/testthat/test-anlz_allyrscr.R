result <- anlz_allyrscr(trndat, usemon = FALSE, na.rm = FALSE, cal = excal)

test_that("columns and grades are correct", {
  expect_named(result, c('yr', 'grp', 'var', 'scr', 'grd'))
  expect_setequal(result$yr, 2020:2026)
  expect_equal(result$grd, util_grade(result$scr))
  expect_false(any(duplicated(result[, c('yr', 'grp', 'var')])))
})

test_that("agencies with more than one group are averaged", {
  scr <- anlz_allgrpscr(trndat, 2024, anlz_consvar(trndat, 2024), cal = excal, raw = TRUE)
  scr <- mean(scr$Total[grepl('PCDEM', scr$grpact)])
  expect_equal(result$scr[result$yr == 2024 & result$grp == 'PCDEM' & result$var == 'Total'], scr)
})

test_that("agencies are filtered", {
  expect_true(all(c('NA', 'USF') %in% result$grp))

  dat <- trndat[trndat$yr %in% 2020:2021, ]
  mon <- anlz_allyrscr(dat)
  expect_true(all(mon$grp %in% trnagency))
  expect_true('TBW' %in% mon$grp)

  nona <- anlz_allyrscr(dat, usemon = FALSE)
  expect_false('NA' %in% nona$grp)
  expect_true('USF' %in% nona$grp)
})
