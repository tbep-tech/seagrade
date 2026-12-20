tabhtml <- function(x) as.character(gt::as_raw_html(x, inline_css = FALSE))

test_that("table has reported and consensus values", {
  result <- show_evaltrntab(exevl)
  expect_s3_class(result, 'gt_tbl')
  expect_match(tabhtml(result), 'non-SAV')
})

test_that("labels with two words are separated correctly", {
  evl <- toyevl
  evl$`Abundance aveval`[evl$Site == '1' & evl$Species == 'Halodule'] <- 'few shoots'
  evl$`Abundance consval`[evl$Site == '1' & evl$Species == 'Halodule'] <- 'few shoots'
  result <- tabhtml(show_evaltrntab(evl))
  expect_match(result, '<b>few shoots</b></span>', fixed = TRUE)
  expect_match(result, '<b>(few shoots)</b></span>', fixed = TRUE)
})

test_that("missing values are dashes", {
  result <- tabhtml(show_evaltrntab(toyevl))
  # missed species
  expect_match(result, '<b>-</b></span> <span style="color:#958984;display:inline;"><b>(26-50%)', fixed = TRUE)
  # false positive
  expect_match(result, '<b>51-75%</b></span> <span style="color:#958984;display:inline;"><b>(--)', fixed = TRUE)
})

test_that("seagrass is first", {
  result <- show_evaltrntab(toyevl)[['_data']]
  expect_equal(unique(result$Species), c('Halodule', 'Thalassia', 'DR: Gracilaria'))
})

test_that("macroalgae note is only included if needed", {
  result <- tabhtml(show_evaltrntab(toyevl[toyevl$Species != 'DR: Gracilaria', ]))
  expect_no_match(result, 'non-SAV')
})
