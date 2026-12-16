cardhtml <- function(x) as.character(htmltools::renderTags(x)$html)

test_that("a card is created for each metric", {
  for(vr in c('Abundance', 'Blade Length', 'Short Shoot Density')){
    result <- show_card(exevl, exgrp, exscr, vr)
    expect_s3_class(result, 'shiny.tag')
    html <- cardhtml(result)
    expect_match(html, paste(vr, 'summary'))
    expect_match(html, paste0('<b>', exscr[[vr]][exscr$grpact == exgrp], '&nbsp;'), fixed = TRUE)
  }
})

test_that("identification errors are described for abundance", {
  html <- cardhtml(show_card(toyevl, '2020: CCC (z)', toyscr, 'Abundance'))
  expect_match(html, '<i><b>Thalassia</b></i> missed, true cover was 26-50%', fixed = TRUE)
  expect_match(html, '<i><b>DR: Gracilaria</b></i> recorded but not confirmed', fixed = TRUE)
  expect_match(html, '<i><b>Halodule</b></i> +0.4 mean BB categories away', fixed = TRUE)
  # false positives are not in the plot, missed species are
  expect_no_match(html, 'DR: Gracilaria: ')
  expect_match(html, '(missed species)', fixed = TRUE)
  # direction does not use identification errors
  expect_match(html, 'typically much higher')
})

test_that("units are correct", {
  html <- cardhtml(show_card(toyevl, '2020: CCC (z)', toyscr, 'Blade Length'))
  expect_match(html, '+2.8 cm difference on average', fixed = TRUE)
  expect_match(html, '<b>Thalassia</b></i> not recorded', fixed = TRUE)

  html <- cardhtml(show_card(toyevl, '2020: CCC (z)', toyscr, 'Short Shoot Density'))
  expect_match(html, '+16% difference on average', fixed = TRUE)
})

test_that("text depends on the grade", {
  evl <- anlz_evalgrp(toydat, 2020, '2020: AAA (x)', toytru)
  scr <- toyscr
  txt <- list(
    A = 'more consistent than other groups, good job!',
    B = 'about as consistent as other groups, typically slightly lower',
    C = 'less consistent than other groups, typically much lower'
  )
  # only Halodule so that all differences are negative
  evl <- evl[evl$Species == 'Halodule', ]
  for(i in names(txt)){
    scr$`Blade Length`[scr$grpact == '2020: AAA (x)'] <- i
    html <- cardhtml(show_card(evl, '2020: AAA (x)', scr, 'Blade Length'))
    expect_match(html, txt[[i]], fixed = TRUE)
  }
})

test_that("all species with identification errors can be shown", {
  evl <- toyevl[toyevl$Species != 'Halodule', ]
  expect_s3_class(show_card(evl, '2020: CCC (z)', toyscr, 'Abundance'), 'shiny.tag')
})
