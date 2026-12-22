test_that("abundance differences are a weighted average of categories", {
  result <- anlz_sppdiff(toyevl, 'Abundance')
  hal <- result[result$Species == 'Halodule', ]

  # one category higher at transect 1 and equal at transect 2
  wts <- 1 / (1 + c(sd(c(5, 5, 6, 5)), 0))
  expect_equal(hal$avediff, round(sum(wts * c(1, 0)) / sum(wts), 1))
  expect_equal(hal$avediff, 0.4)
  expect_false(hal$any_fp)
  expect_false(hal$any_missed)
})

test_that("a missed species is the full difference from no cover", {
  result <- anlz_sppdiff(toyevl, 'Abundance')
  tha <- result[result$Species == 'Thalassia', ]
  # position 1 for no cover, position 6 for 26-50%
  expect_equal(tha$avediff, -5)
  expect_true(tha$any_missed)
  expect_false(tha$any_fp)
})

test_that("a false positive is one category for any reported value", {
  for(i in c(0.1, 1, 5)){
    dat <- toydat
    dat$aveval[dat$Species == 'DR: Gracilaria' & dat$var == 'Abundance'] <- i
    evl <- anlz_evalgrp(dat, 2020, '2020: CCC (z)', toycons)
    result <- anlz_sppdiff(evl, 'Abundance')
    gra <- result[result$Species == 'DR: Gracilaria', ]
    expect_equal(gra$avediff, 1)
    expect_true(gra$any_fp)
  }
})

test_that("blade length uses the difference in cm", {
  result <- anlz_sppdiff(toyevl, 'Blade Length')
  hal <- result[result$Species == 'Halodule', ]
  wts <- 1 / (1 + c(sd(c(10, 12, 14, 12)), sd(c(10, 10, 16, 12))))
  expect_equal(hal$avediff, round(sum(wts * c(2, 4)) / sum(wts), 1))
  expect_equal(hal$avediff, 2.8)
})

test_that("percent difference is symmetric and weighted by the coefficient of variation", {
  result <- anlz_sppdiff(toyevl, 'Short Shoot Density')
  hal <- result[result$Species == 'Halodule', ]
  # 300 reported and 200 consensus is 100 / 250, with a weight of
  # 1 / (1 + sd(c(100, 200, 300, 200)) / 200); transect 2 is a perfect match
  # for every group, so its weight is 1 and its difference is 0
  wts <- 1 / (1 + c(sd(c(100, 200, 300, 200)) / 200, 0))
  expect_equal(hal$aveperc, round(sum(wts * c(0.4, 0)) / sum(wts), 3))
  expect_equal(hal$aveperc, 0.166)
})

test_that("only seagrass is used for blade length and short shoot density", {
  for(vr in c('Blade Length', 'Short Shoot Density')){
    result <- anlz_sppdiff(toyevl, vr)
    expect_equal(result$Species, c('Halodule', 'Thalassia'))
    # not penalized if missed
    expect_true(is.na(result$avediff[result$Species == 'Thalassia']))
    expect_false(any(c('any_fp', 'any_missed') %in% names(result)))
  }
})

test_that("metric must be valid", {
  expect_error(anlz_sppdiff(toyevl, 'Depth'))
})
