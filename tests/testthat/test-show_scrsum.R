test_that("number of groups is correct", {
  result <- show_scrsum(mkscr(c('A', 'B', 'B', 'C', 'D', 'D')), 'b')
  expect_match(result, '<b>B</b> overall score', fixed = TRUE)
  expect_match(result, '<b>One</b> group had a higher score', fixed = TRUE)
  expect_match(result, '<b>Three</b> groups had a lower score', fixed = TRUE)
  expect_match(result, '<b>One</b> group had the same score', fixed = TRUE)
})

test_that("zero groups is plural", {
  result <- show_scrsum(mkscr(c('A-', 'B')), 'a')
  expect_match(result, '<b>Zero</b> groups had a higher score', fixed = TRUE)
})

test_that("text is removed for the highest and lowest grades", {
  scr <- mkscr(c('A', 'B', 'D'))
  expect_no_match(show_scrsum(scr, 'a'), 'a higher score')
  expect_match(show_scrsum(scr, 'a'), 'a lower score')
  expect_no_match(show_scrsum(scr, 'c'), 'a lower score')
  expect_match(show_scrsum(scr, 'c'), 'a higher score')
})

test_that("trophy is included for an A", {
  scr <- mkscr(c('A', 'B'))
  expect_match(show_scrsum(scr, 'a'), '<svg')
  expect_no_match(show_scrsum(scr, 'b'), '<svg')
})
