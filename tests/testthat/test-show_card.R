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
  expect_match(html, '<i><b>Thalassia</b></i> missed, consensus cover was 26-50%', fixed = TRUE)
  expect_match(html, '<i><b>DR: Gracilaria</b></i> recorded but not confirmed', fixed = TRUE)
  expect_match(html, '<i><b>Halodule</b></i> +0.4 mean BB categories away', fixed = TRUE)
  # false positives are not in the plot, missed species are
  expect_no_match(html, 'DR: Gracilaria: ')
  expect_match(html, '(missed species)', fixed = TRUE)
  # Halodule is higher, the missed species is lower, the false positive is not used
  expect_match(html, 'direction varies by species')
})

test_that("units are correct", {
  html <- cardhtml(show_card(toyevl, '2020: CCC (z)', toyscr, 'Blade Length'))
  expect_match(html, '+2.8 cm difference on average', fixed = TRUE)
  expect_match(html, '<b>Thalassia</b></i> not recorded', fixed = TRUE)

  html <- cardhtml(show_card(toyevl, '2020: CCC (z)', toyscr, 'Short Shoot Density'))
  expect_match(html, '+17% difference on average', fixed = TRUE)
})

test_that("species that were not recorded do not affect the direction", {
  # Halodule is higher and Thalassia was not recorded
  html <- cardhtml(show_card(toyevl, '2020: CCC (z)', toyscr, 'Blade Length'))
  expect_match(html, '<b>Thalassia</b></i> not recorded', fixed = TRUE)
  expect_no_match(html, 'direction varies by species')
  expect_match(html, 'typically (slightly|much) higher')

  # Halodule and Thalassia were lower and Syringodium was not recorded
  grp <- unique(trndat$grpact[trndat$yr == 2026 & trndat$grp == '7'])
  consvar <- anlz_consvar(trndat, 2026)
  evl <- anlz_evalgrp(trndat, 2026, grp, consvar)
  scr <- anlz_allgrpscr(trndat, 2026, consvar, cal = anlz_calibrate(trndat))
  html <- cardhtml(show_card(evl, grp, scr, 'Short Shoot Density'))
  expect_match(html, 'typically slightly lower')
})

test_that("species that match do not affect the direction", {
  # change the abundance reported for each species, all consensus values are 1-5%
  lev <- levels(toyevl$`Abundance consval`)
  dirtxt <- function(rep, scr = 'B', cons = rep('1-5%', length(rep))){
    evl <- toyevl[rep(which(toyevl$Species == 'Halodule')[1], length(rep)), ]
    evl$Species <- c('Halodule', 'Syringodium', 'Thalassia')[seq_along(rep)]
    evl$`Abundance aveval` <- factor(rep, levels = lev, ordered = is.ordered(toyevl$`Abundance aveval`))
    evl$`Abundance consval` <- factor(cons, levels = lev, ordered = is.ordered(toyevl$`Abundance consval`))
    allscr <- toyscr
    allscr$Abundance <- scr
    html <- cardhtml(show_card(evl, '2020: CCC (z)', allscr, 'Abundance'))
    gsub('^.*than other groups|^.*as other groups|</h4>.*$', '', gsub('\n', ' ', html))
  }

  # one match, others in the same direction
  expect_equal(dirtxt(c('1-5%', 'solitary', 'few shoots')), ', typically slightly lower')
  expect_equal(dirtxt(c('1-5%', '6-25%', '6-25%')), ', typically slightly higher')
  expect_equal(dirtxt(c('1-5%', '1-5%', 'few shoots'), 'C'), ', typically much lower')
  # one match, one higher, one lower
  expect_equal(dirtxt(c('1-5%', '6-25%', 'few shoots')), ', direction varies by species')
  # all match
  expect_equal(dirtxt(c('1-5%', '1-5%', '1-5%')), '')
  expect_equal(dirtxt(c('1-5%', '1-5%', '1-5%'), 'A'), ', good job!')
  # one match, others missed
  expect_equal(dirtxt(c('1-5%', NA, NA)), ', typically slightly lower')
  # all missed
  expect_equal(dirtxt(c(NA, NA, NA), 'D'), ', typically much lower')
  # one missed, others higher
  expect_equal(dirtxt(c(NA, '6-25%', '6-25%')), ', direction varies by species')
  # false positives are not used
  expect_equal(dirtxt(c('few shoots', '6-25%'), cons = c('1-5%', NA)), ', typically slightly lower')
})

test_that("text depends on the grade", {
  evl <- anlz_evalgrp(toydat, 2020, '2020: AAA (x)', toycons)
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
