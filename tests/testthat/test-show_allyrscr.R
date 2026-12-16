test_that("plot has a panel for each score", {
  result <- show_allyrscr(allyrscrs, 'TBEP')
  expect_s3_class(result, 'plotly')
  ttls <- unlist(lapply(result$x$layout[grepl('^yaxis', names(result$x$layout))], function(x) x$title))
  expect_length(grep('Score', ttls), 4)
})

test_that("an agency with one year can be plotted", {
  expect_s3_class(show_allyrscr(allyrscrs, 'SWK'), 'plotly')
})

test_that("agency must be in the data", {
  expect_error(show_allyrscr(allyrscrs, 'XYZ'), 'No scores for XYZ')
})
