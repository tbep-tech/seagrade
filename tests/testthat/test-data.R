test_that("trndat has the expected format", {
  expect_true(all(c('yr', 'grp', 'grpact', 'Site', 'Species', 'var', 'aveval') %in% names(trndat)))
  expect_setequal(trndat$var, c('Abundance', 'Blade Length', 'Short Shoot Density'))
  expect_false(anyNA(trndat$aveval))
  expect_true(all(trndat$aveval[trndat$var == 'Abundance'] %in% util_bblev()))
  expect_false(any(duplicated(trndat[, c('yr', 'grpact', 'Site', 'Species', 'var')])))
})

test_that("trnagency uses codes in the training data", {
  expect_true(all(c('TBW', 'SWK') %in% trnagency))
  expect_false(any(c('TBWI', 'SCWK') %in% trnagency))
  expect_true(all(trnagency %in% trndat$MonitoringAgency))
})

test_that("allyrscrs is current", {
  expect_equal(allyrscrs, anlz_allyrscr(trndat))
})
