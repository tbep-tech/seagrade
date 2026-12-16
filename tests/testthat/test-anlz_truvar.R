gettru <- function(dat, site, spp, vr)
  dat$truval[dat$Site == site & dat$Species == spp & dat$var == vr]

test_that("blade length and short shoot density are averages", {
  expect_equal(gettru(toytru, '1', 'Halodule', 'Blade Length'), 12)
  expect_equal(gettru(toytru, '2', 'Halodule', 'Blade Length'), 12)
  expect_equal(gettru(toytru, '1', 'Halodule', 'Short Shoot Density'), 200)
})

test_that("abundance is the nearest Braun-Blanquet value", {
  # average of 2, 2, 3
  expect_equal(gettru(toytru, '1', 'Halodule', 'Abundance'), 2)

  # average of 0.1, 0.1, 0.5 is 0.23
  dat <- toydat
  dat$aveval[dat$Site == '1' & dat$Species == 'Halodule' & dat$var == 'Abundance'] <- c(0.1, 0.1, 0.5)
  expect_equal(gettru(anlz_truvar(dat, 2020), '1', 'Halodule', 'Abundance'), 0.1)

  # lower value is used for ties, average of 2, 3
  dat$aveval[dat$Species == 'Thalassia' & dat$var == 'Abundance'] <- c(2, 3)
  expect_equal(gettru(anlz_truvar(dat, 2020), '1', 'Thalassia', 'Abundance'), 2)
})

test_that("species not on the consensus list are excluded", {
  expect_false('DR: Gracilaria' %in% toytru$Species)
})

test_that("all values are valid for the package data", {
  abu <- extru$truval[extru$var == 'Abundance']
  expect_true(all(abu %in% util_bblev()))
})
