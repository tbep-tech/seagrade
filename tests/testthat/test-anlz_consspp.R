test_that("the default requires three groups", {
  # Thalassia at Site 1 is reported by exactly three of the four groups
  # (AAA, BBB, DDD; CCC misses it), meeting the default min_grps exactly
  result <- anlz_consspp(toydat, 2020)
  expect_equal(
    paste(result$Site, result$Species),
    c('1 Halodule', '1 Thalassia', '2 Halodule')
  )
})

test_that("min_grps raises the threshold, dropping a species at the boundary", {
  # Thalassia's three reporters clear min_grps = 3 but not min_grps = 4
  result <- anlz_consspp(toydat, 2020, min_grps = 4)
  expect_equal(
    paste(result$Site, result$Species),
    c('1 Halodule', '2 Halodule')
  )
})

test_that("min_grps lowers the threshold, including a single-group false positive", {
  # at min_grps = 1, a single group reporting is enough, so the Site 2
  # false positive (Gracilaria, CCC only) is included
  result <- anlz_consspp(toydat, 2020, min_grps = 1)
  expect_true('DR: Gracilaria' %in% result$Species)
})

test_that("zero abundance does not count as present", {
  # zeroing BBB leaves only two non-zero reporters (AAA, DDD) for Thalassia,
  # below the default of three, even though three groups have a row for it
  dat <- toydat
  dat$aveval[dat$Species == 'Thalassia' & dat$grp == 'B' & dat$var == 'Abundance'] <- 0
  result <- anlz_consspp(dat, 2020)
  expect_false('Thalassia' %in% result$Species)
})

test_that("only the selected year is used", {
  # 2021 has no groups at all, so min_grps (3) exceeds the year's maximum (0)
  # and a warning is issued, same as any other year with too few groups
  expect_warning(result <- anlz_consspp(toydat, 2021), 'min_grps')
  expect_equal(nrow(result), 0)
})

test_that("min_grps greater than the year's groups is lowered, with a warning", {
  # toydat 2020 has four groups (AAA, BBB, CCC, DDD), so min_grps = 5 can
  # never be met and should fall back to min_grps = 4 (same result as
  # requesting min_grps = 4 directly, see above)
  expect_warning(
    result <- anlz_consspp(toydat, 2020, min_grps = 5),
    'min_grps \\(5\\).*2020.*using min_grps = 4'
  )
  expect_equal(
    paste(result$Site, result$Species),
    c('1 Halodule', '2 Halodule')
  )
})
