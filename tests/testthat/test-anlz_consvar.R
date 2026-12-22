getcons <- function(dat, site, spp, vr)
  dat$consval[dat$Site == site & dat$Species == spp & dat$var == vr]

test_that("blade length and short shoot density are averages", {
  expect_equal(getcons(toycons, '1', 'Halodule', 'Blade Length'), 12)
  expect_equal(getcons(toycons, '2', 'Halodule', 'Blade Length'), 12)
  expect_equal(getcons(toycons, '1', 'Halodule', 'Short Shoot Density'), 200)
})

test_that("abundance is the nearest Braun-Blanquet value", {
  # average of 2, 2, 3
  expect_equal(getcons(toycons, '1', 'Halodule', 'Abundance'), 2)

  # average of 0.1, 0.1, 0.5 is 0.23
  dat <- toydat
  dat$aveval[dat$Site == '1' & dat$Species == 'Halodule' & dat$var == 'Abundance'] <- c(0.1, 0.1, 0.5)
  expect_equal(getcons(anlz_consvar(dat, 2020), '1', 'Halodule', 'Abundance'), 0.1)

  # lower value is used for ties, average of 2, 3
  dat$aveval[dat$Species == 'Thalassia' & dat$var == 'Abundance'] <- c(2, 3)
  expect_equal(getcons(anlz_consvar(dat, 2020), '1', 'Thalassia', 'Abundance'), 2)
})

test_that("species not on the consensus list are excluded", {
  expect_false('DR: Gracilaria' %in% toycons$Species)
})

test_that("all values are valid for the package data", {
  abu <- excons$consval[excons$var == 'Abundance']
  expect_true(all(abu %in% util_bblev()))
})

test_that("min_grps is passed to anlz_consspp", {
  # Thalassia at Site 1 only has two groups reporting it, so it drops out of
  # the consensus list (and thus consval) once three are required
  result <- anlz_consvar(toydat, 2020, min_grps = 3)
  expect_false('Thalassia' %in% result$Species)
  expect_true('Thalassia' %in% toycons$Species)
})
