test_that("input is checked", {
  expect_error(render_report(trndat, 2025, 'notafolder'), 'does not exist')
  expect_error(render_report(trndat, 1999, tempdir()), 'yr must be one of')
  expect_error(render_report(trndat, 2025, tempdir(), grp = c('8', 'Z')), 'Groups not found for 2025: Z')
})

test_that("a report card is created", {
  skip_on_cran()
  skip_if(is.null(quarto::quarto_path()), 'Quarto not available')
  # the template loads the package in a new session
  skip_if_not('seagrade' %in% rownames(utils::installed.packages()), 'seagrade not installed')

  outdir <- tempfile('report')
  dir.create(outdir)
  wd <- getwd()
  result <- render_report(trndat, 2025, outdir, grp = '8', quiet = TRUE)

  expect_equal(list.files(outdir), '8_2025.html')
  expect_equal(result, file.path(outdir, '8_2025.html'))
  expect_equal(getwd(), wd)

  # readLines stops early on Windows because of characters in the embedded scripts
  html <- readBin(result, 'raw', file.size(result))
  html <- rawToChar(html[html != 0])
  has <- function(txt) grepl(txt, html, fixed = TRUE, useBytes = TRUE)
  # anonymized label is shown, not the real agency identity
  expect_true(has('2025 transect training report: Group 8'))
  expect_false(has('FWRI'))
  expect_true(has(paste0('<strong>', exscr$Total[exscr$grpact == exgrp], '</strong> overall score')))
  for(vr in c('Abundance', 'Blade Length', 'Short Shoot Density'))
    expect_true(has(paste(vr, 'summary')))
  # link to the repository
  expect_true(has('href="https://github.com/tbep-tech/seagrasstransect-training-reports"'))
})
