test_that("species need at least two groups", {
  result <- anlz_truespp(toydat, 2020)
  expect_equal(
    paste(result$Site, result$Species),
    c('1 Halodule', '1 Thalassia', '2 Halodule')
  )
})

test_that("zero abundance does not count as present", {
  dat <- toydat
  dat$aveval[dat$Species == 'Thalassia' & dat$grp == 'B' & dat$var == 'Abundance'] <- 0
  result <- anlz_truespp(dat, 2020)
  expect_false('Thalassia' %in% result$Species)
})

test_that("only the selected year is used", {
  expect_equal(nrow(anlz_truespp(toydat, 2021)), 0)
})
