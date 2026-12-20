test_that("missed species are described", {
  result <- show_sppimp(toyevl, 'seagrass')
  expect_s3_class(result, 'html')
  expect_match(result, 'Missed one (Thalassia)!', fixed = TRUE)
  expect_no_match(result, 'Gracilaria')
})

test_that("false positives are described", {
  result <- show_sppimp(toyevl, 'non-sav')
  expect_match(result, 'Reported one species not confirmed by any other group (DR: Gracilaria)!', fixed = TRUE)
  expect_no_match(result, 'Missed')
})

test_that("more than one species is described", {
  evl <- toyevl
  evl$`Abundance aveval` <- NA
  evl$`Abundance consval`[] <- '1-5%'
  result <- show_sppimp(evl, 'seagrass')
  # one entry for a species missed at two transects
  expect_match(result, 'Missed a few (Halodule, Thalassia)!', fixed = TRUE)
})

test_that("both types of errors are combined", {
  evl <- toyevl
  evl$Species[evl$Species == 'DR: Gracilaria'] <- 'Ruppia'
  result <- show_sppimp(evl, 'seagrass')
  expect_match(result, 'Missed one \\(Thalassia\\).*Reported one species.*\\(Ruppia\\)')
  expect_match(show_sppimp(evl, 'non-sav'), 'All species found, good job!')
})
