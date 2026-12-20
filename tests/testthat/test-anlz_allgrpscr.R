test_that("raw metric scores are averages of absolute differences", {
  result <- anlz_allgrpscr(toydat, 2020, toycons, raw_diff = TRUE)
  expect_equal(result$grpact, c('2020: AAA (x)', '2020: BBB (y)', '2020: CCC (z)'))
  # CCC is 0.4 for Halodule, -5 for Thalassia, and 1 for Gracilaria
  expect_equal(result$Abundance, c(0, 0, 6.4 / 3))
  # missing values for Thalassia are not used for CCC
  expect_equal(result$`Blade Length`, c(1, 0.4, 2.8))
  expect_equal(result$`Short Shoot Density`, c(0.267 / 2, 0, 0.16))
})

test_that("scores are from 50 to 100 without calibration", {
  result <- anlz_allgrpscr(toydat, 2020, toycons, raw = TRUE)
  expect_equal(result$Abundance, c(100, 100, 50))
  expect_equal(result$`Blade Length`, c(87.5, 100, 50))
  expect_equal(result$`Short Shoot Density`, c(100 - 50 * 0.1335 / 0.16, 100, 50))
  expect_equal(result$Total, rowMeans(result[, 2:4]))
})

test_that("grades are from the numeric scores", {
  result <- anlz_allgrpscr(toydat, 2020, toycons)
  expect_equal(result$Abundance, c('A', 'A', 'D'))
  expect_equal(result$`Blade Length`, c('B+', 'A', 'D'))
  expect_equal(result$Total, c('B', 'A', 'D'))
})

test_that("calibration changes the lowest possible score", {
  raw <- anlz_allgrpscr(toydat, 2020, toycons, raw_diff = TRUE)
  mkcal <- function(mult) list(mean_sd = lapply(raw[, -1], function(x) sd(x) * mult))
  lowest <- function(...) min(anlz_allgrpscr(toydat, 2020, toycons, raw = TRUE, ...)$Abundance)

  # half of the baseline
  expect_equal(lowest(cal = mkcal(2)), 75)
  # same as the baseline
  expect_equal(lowest(cal = mkcal(1)), 50)
  # more than the baseline is not below 50
  expect_equal(lowest(cal = mkcal(0.1)), 50)
  # much less than the baseline is near 100
  expect_equal(lowest(cal = mkcal(1e9)), 100)
  # maximum number of points added
  expect_equal(lowest(cal = mkcal(2), k = 20), 60)
  # no baseline spread
  expect_equal(lowest(cal = mkcal(0)), 50)
})

test_that("all groups receive 100 if they have the same raw score", {
  dat <- toydat[toydat$grp != 'C', ]
  dat$aveval[dat$var == 'Abundance'] <- 3
  cal <- list(mean_sd = list(Abundance = 1, `Blade Length` = 1, `Short Shoot Density` = 1))
  result <- anlz_allgrpscr(dat, 2020, anlz_consvar(dat, 2020), cal = cal, raw = TRUE)
  expect_equal(result$Abundance, c(100, 100))
})

test_that("differences by species use the correct type", {
  result <- anlz_allgrpscr(toydat, 2020, toycons, spp_diff = TRUE)
  abu <- result[result$var == 'Abundance', ]
  ssd <- result[result$var == 'Short Shoot Density', ]
  expect_equal(abu$devval, abu$avediff)
  expect_equal(ssd$devval, ssd$aveperc)
})

test_that("type of difference can be changed", {
  one <- anlz_allgrpscr(toydat, 2020, toycons, raw_diff = TRUE, metric = 'abs')
  all <- anlz_allgrpscr(toydat, 2020, toycons, raw_diff = TRUE,
    metric = c(`Short Shoot Density` = 'abs', Abundance = 'abs', `Blade Length` = 'abs'))
  expect_equal(one, all)
  # 100 higher at transect 1 with a weight of 1 / 101, equal at transect 2
  expect_equal(one$`Short Shoot Density`, c(0.5, 0, 1))
  expect_error(anlz_allgrpscr(toydat, 2020, toycons, metric = 'cv'), "metric must be 'abs' or 'pct'")
})

test_that("published grades for 2025 do not change", {
  result <- exscr[exscr$grpact == exgrp, ]
  expect_equal(
    unlist(result[, -1]),
    c(Abundance = 'C', `Blade Length` = 'A', `Short Shoot Density` = 'B-', Total = 'B-')
  )
})
