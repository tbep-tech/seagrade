test_that("Braun-Blanquet categories are correct", {
  expect_equal(
    util_bblev(),
    c('no cover' = 0, 'solitary' = 0.1, 'few shoots' = 0.5, '1-5%' = 1, '6-25%' = 2,
      '26-50%' = 3, '51-75%' = 4, '76-100%' = 5)
  )
})

test_that("grade limits are inclusive", {
  expect_equal(
    util_grade(c(100, 95, 90, 85, 80, 75, 70, 65, 60, 55, 50)),
    c('A', 'A', 'A-', 'B+', 'B', 'B-', 'C+', 'C', 'C-', 'D+', 'D')
  )
  expect_equal(util_grade(c(94.99, 54.99)), c('A-', 'D'))
  expect_true(is.na(util_grade(NA_real_)))
})

test_that("grades are in order", {
  expect_equal(util_grade(seq(97.5, 52.5, by = -5)), util_grdlev())
})

test_that("seagrass species are in the data", {
  expect_type(util_savspecies(), 'character')
  expect_true(all(c('Halodule', 'Thalassia', 'Syringodium') %in% util_savspecies()))
  # macroalgae have a prefix
  expect_false(any(grepl(':', util_savspecies())))
})

test_that("trophy is only for high grades", {
  expect_match(util_troph('A'), '^<svg')
  expect_match(util_troph('A-'), '^<svg')
  for(i in setdiff(util_grdlev(), c('A', 'A-')))
    expect_null(util_troph(i))
})
