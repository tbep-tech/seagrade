test_that("baseline is the earliest years", {
  expect_equal(excal$cal_yrs, 2020:2024)
  expect_equal(anlz_calibrate(trndat, n_cal_yrs = 2)$cal_yrs, 2020:2021)
})

test_that("all years are used if fewer than the baseline", {
  expect_equal(anlz_calibrate(toydat)$cal_yrs, 2020)
})

test_that("adding years after the baseline has no effect", {
  expect_equal(anlz_calibrate(trndat[trndat$yr <= 2024, ]), excal)
})

test_that("spread is the standard deviation of raw scores", {
  result <- anlz_calibrate(toydat)$mean_sd
  raw <- anlz_allgrpscr(toydat, 2020, toycons, raw_diff = TRUE)
  expect_named(result, c('Abundance', 'Blade Length', 'Short Shoot Density'))
  expect_equal(result$Abundance, sd(raw$Abundance))
})

test_that("spread is averaged across years", {
  dat <- trndat[trndat$yr %in% 2020:2021, ]
  sds <- sapply(2020:2021, function(x){
    sd(anlz_allgrpscr(dat, x, anlz_consvar(dat, x), raw_diff = TRUE)$`Blade Length`)
  })
  expect_equal(anlz_calibrate(dat)$mean_sd$`Blade Length`, mean(sds))
})

test_that("min_grps is passed to anlz_consvar for every baseline year", {
  result <- anlz_calibrate(toydat, min_grps = 4)$mean_sd
  raw <- anlz_allgrpscr(toydat, 2020, anlz_consvar(toydat, 2020, min_grps = 4), raw_diff = TRUE)
  expect_equal(result$Abundance, sd(raw$Abundance))
  # Thalassia drops out of the consensus list at min_grps = 4 (see
  # test-anlz_consvar.R), which changes the Abundance spread since it's
  # calculated over a different set of species than at the default (3)
  expect_false(isTRUE(all.equal(result$Abundance, anlz_calibrate(toydat)$mean_sd$Abundance)))
})
