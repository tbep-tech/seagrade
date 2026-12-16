test_that("text depends on the grade", {
  scr <- mkscr(c('A', 'A-', 'B+'))
  expect_s3_class(show_scrimp(scr, 'a', 'Abundance'), 'html')
  expect_match(show_scrimp(scr, 'a', 'Abundance'), 'Looks good')
  expect_match(show_scrimp(scr, 'b', 'Abundance'), 'Looks good')
  expect_match(show_scrimp(scr, 'c', 'Abundance'), 'Room for improvement')
})

test_that("link is for the metric", {
  scr <- mkscr('C')
  expect_match(show_scrimp(scr, 'a', 'Abundance'), 't=320')
  expect_match(show_scrimp(scr, 'a', 'Blade Length'), 'blade length.*t=515')
  expect_match(show_scrimp(scr, 'a', 'Short Shoot Density'), 'short shoot density.*t=555')
})
