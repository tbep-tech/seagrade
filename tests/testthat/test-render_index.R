mkdir <- function(fls = NULL){
  out <- tempfile('index')
  dir.create(out)
  if(!is.null(fls))
    file.create(file.path(out, fls))
  out
}

test_that("index has links to all report cards", {
  outdir <- mkdir(c('9_2024.html', '8_2025.html', '9_2025.html', 'scoring.html'))
  result <- render_index(trndat, outdir)
  expect_equal(basename(result), 'index.html')

  html <- paste(readLines(result, encoding = 'UTF-8'), collapse = '\n')
  expect_match(html, 'href="9_2024.html"', fixed = TRUE)
  # anonymized label is shown, not the real agency/crew identity
  expect_match(html, 'Group 8', fixed = TRUE)
  expect_no_match(html, 'FWRI', fixed = TRUE)
  # other files are not report cards
  expect_no_match(html, 'href="scoring.html"', fixed = TRUE)
  # placeholders are replaced
  expect_no_match(html, '__LOGO_SRC__|REPORT_CONTENT')

  # recent years first, then in order by group
  pos <- sapply(c('8_2025', '9_2025', '9_2024'), function(x) regexpr(x, html))
  expect_false(is.unsorted(pos))

  # group lookup notice appears once, above the most recent year's section
  expect_equal(lengths(regmatches(html, gregexpr('<div class="group-lookup-notice">', html, fixed = TRUE))), 1)
  expect_true(
    regexpr('<div class="group-lookup-notice">', html, fixed = TRUE) <
      regexpr('<div class="year-heading">2025</div>', html, fixed = TRUE)
  )
  expect_match(html, 'mbeck@tbep.org', fixed = TRUE)

  # can be repeated
  expect_equal(render_index(trndat, outdir), result)
})

test_that("input is checked", {
  expect_error(render_index(trndat, 'notafolder'), 'does not exist')
  expect_error(render_index(trndat, mkdir()), 'No report cards')
  expect_error(render_index(trndat, mkdir('Z_2025.html')), 'not found in trndat: Z_2025.html')
})
