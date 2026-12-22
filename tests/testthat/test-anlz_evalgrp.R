getrow <- function(site, spp) toyevl[toyevl$Site == site & toyevl$Species == spp, ]

test_that("reported and consensus values are combined", {
  result <- getrow('1', 'Halodule')
  expect_equal(as.character(result$`Abundance aveval`), '26-50%')
  expect_equal(as.character(result$`Abundance consval`), '6-25%')
  expect_equal(result$`Blade Length aveval`, '14.0')
  expect_equal(result$`Blade Length consval`, '12.0')
})

test_that("a missed species has no reported value", {
  result <- getrow('1', 'Thalassia')
  expect_true(is.na(result$`Abundance aveval`))
  expect_equal(as.character(result$`Abundance consval`), '26-50%')
})

test_that("a false positive has no consensus value", {
  result <- getrow('2', 'DR: Gracilaria')
  expect_equal(as.character(result$`Abundance aveval`), '51-75%')
  expect_true(is.na(result$`Abundance consval`))
  expect_true(is.na(result$`Abundance sdgrp`))
})

test_that("spread is across all groups", {
  result <- getrow('1', 'Halodule')
  # categories are in positions 5, 5, 6, and 5 (AAA, BBB, CCC, DDD)
  expect_equal(result$`Abundance sdgrp`, sd(c(5, 5, 6, 5)))
  expect_equal(result$`Blade Length sdgrp`, sd(c(10, 12, 14, 12)))
  expect_equal(result$`Short Shoot Density sdgrp`, sd(c(100, 200, 300, 200)))

  # same for other groups
  oth <- anlz_evalgrp(toydat, 2020, '2020: AAA (x)', toycons)
  expect_equal(oth$`Abundance sdgrp`[oth$Site == '1' & oth$Species == 'Halodule'], sd(c(5, 5, 6, 5)))
})

test_that("categories use the correct labels", {
  expect_equal(
    levels(toyevl$`Abundance aveval`),
    c('no cover', 'solitary', 'few shoots', '1-5%', '6-25%', '26-50%', '51-75%', '76-100%')
  )
})
