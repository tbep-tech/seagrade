test_that("raw metric scores are averages of absolute differences", {
  result <- anlz_allgrpscr(toydat, 2020, toycons, raw_diff = TRUE)
  expect_equal(result$grpact, c('2020: AAA (x)', '2020: BBB (y)', '2020: CCC (z)', '2020: DDD (w)'))
  # CCC is 0.4 for Halodule, -5 for Thalassia, and 1 for Gracilaria; DDD
  # matches the consensus everywhere, so its deviation is 0 for every metric
  expect_equal(result$Abundance, c(0, 0, 6.4 / 3, 0))
  # missing values for Thalassia are not used for CCC
  expect_equal(result$`Blade Length`, c(1, 0.4, 2.8, 0))
  expect_equal(result$`Short Shoot Density`, c(0.277 / 2, 0, 0.166, 0))
})

test_that("scores are from 50 to 100 without calibration", {
  result <- anlz_allgrpscr(toydat, 2020, toycons, raw = TRUE)
  # DDD has the lowest (0) raw difference for every metric, so it's the new
  # 100; CCC still has the highest, so it's still the floor (50)
  expect_equal(result$Abundance, c(100, 100, 50, 100))
  expect_equal(result$`Blade Length`, c(100 - 50 * 1 / 2.8, 100 - 50 * 0.4 / 2.8, 50, 100))
  expect_equal(result$`Short Shoot Density`, c(100 - 50 * (0.277 / 2) / 0.166, 100, 50, 100))
  expect_equal(result$Total, rowMeans(result[, 2:4]))
})

test_that("grades are from the numeric scores", {
  result <- anlz_allgrpscr(toydat, 2020, toycons)
  expect_equal(result$Abundance, c('A', 'A', 'D', 'A'))
  expect_equal(result$`Blade Length`, c('B', 'A-', 'D', 'A'))
  expect_equal(result$Total, c('B', 'A', 'D', 'A'))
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
  # AAA, BBB, and DDD are left, all reporting Halodule and Thalassia, so the
  # default min_grps (3) still finds a consensus list without an override
  result <- anlz_allgrpscr(dat, 2020, anlz_consvar(dat, 2020), cal = cal, raw = TRUE)
  expect_equal(result$Abundance, c(100, 100, 100))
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
  # mean of Halodule's and Thalassia's absolute deviations in units (not
  # percent): Thalassia is always 0, and CCC never reported Thalassia so
  # only Halodule counts for CCC (|1.2|, with Thalassia's 0 averaged in for
  # everyone else)
  expect_equal(one$`Short Shoot Density`, c(1.2 / 2, 0, 1.2, 0))
  expect_error(anlz_allgrpscr(toydat, 2020, toycons, metric = 'cv'), "metric must be 'abs' or 'pct'")
})

test_that("published grades for 2025 do not change", {
  result <- exscr[exscr$grpact == exgrp, ]
  expect_equal(
    unlist(result[, -1]),
    c(Abundance = 'B', `Blade Length` = 'A', `Short Shoot Density` = 'B-', Total = 'B+')
  )
})
