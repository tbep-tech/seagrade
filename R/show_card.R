#' Show a summary card for one metric
#'
#' Create a card with the grade, a plot, and text that summarize how one group
#' performed for a metric.
#'
#' @param evalgrp data frame from \code{\link{anlz_evalgrp}} for the group
#' @param grp character, full name of the group as in the \code{grpact} column of
#'   \code{\link{trndat}}
#' @param allgrpscr data frame of letter grades from \code{\link{anlz_allgrpscr}}
#' @param vr character, metric to show as \code{"Abundance"},
#'   \code{"Blade Length"}, or \code{"Short Shoot Density"}
#' @param metric named character vector for the type of difference to show for
#'   each metric, see \code{\link{anlz_calibrate}}. This should be the same as the
#'   value used for \code{allgrpscr} so that the card shows the differences used
#'   for the grade.
#'
#' @details This creates one of the three metric cards at the bottom of the Scores
#'   page of the report card. The function is used once for each metric.
#'
#'   The plot has one bar for each species to show the average difference from the
#'   "true" values from \code{\link{anlz_sppdiff}}. Bars above zero are higher than
#'   the "true" values and bars below zero are lower. Differences are categories
#'   for abundance, cm for blade length, and percent for short shoot density.
#'
#'   The text has the grade, a comparison to the other groups, and the difference
#'   for each species. Grades are relative to the other groups in the same year, so
#'   an A does not mean that all differences were zero.
#'
#'   Species identification errors are shown only for abundance. Missed species
#'   are orange in the plot. False positives are described in the text and not
#'   included in the plot because the difference is always one category. Neither is
#'   used to describe if a group was typically higher or lower than the "true"
#'   values, unless there are no other species.
#'
#' @return A \code{\link[bslib]{value_box}} with a plotly graph
#'
#' @export
#'
#' @concept show
#'
#' @seealso \code{\link{anlz_sppdiff}}, \code{\link{anlz_allgrpscr}},
#'   \code{\link{render_report}}
#'
#' @examples
#' truvar <- anlz_truvar(trndat, 2025)
#' cal <- anlz_calibrate(trndat)
#' allgrpscr <- anlz_allgrpscr(trndat, 2025, truvar, cal = cal)
#' grp <- unique(trndat$grpact[trndat$yr == 2025 & trndat$grp == 'C'])
#' evalgrp <- anlz_evalgrp(trndat, 2025, grp, truvar)
#'
#' crd <- show_card(evalgrp, grp, allgrpscr, 'Abundance')
#'
#' # view in a browser
#' if(interactive())
#'   bslib::page_fluid(crd)
show_card <- function(evalgrp, grp, allgrpscr, vr = c('Abundance', 'Blade Length', 'Short Shoot Density'),
                      metric = c(Abundance = 'abs', `Blade Length` = 'abs', `Short Shoot Density` = 'pct')){

  vr <- match.arg(vr)

  isabu <- vr == 'Abundance'
  ispct <- metric[[vr]] == 'pct'

  rptcol  <- '#004F7E'
  misscol <- '#E08214'

  vruni <- if(isabu) 'mean BB categories away' else 'difference on average'
  unit_lab <- switch(vr, 'Blade Length' = 'cm', 'Short Shoot Density' = 'shoots/m2', '')

  # column with the differences used for scoring
  devcol <- if(ispct) 'aveperc' else 'avediff'

  # seagrass first, then macroalgae
  sppdiff <- anlz_sppdiff(evalgrp, vr) |>
    dplyr::arrange(dplyr::desc(Species %in% util_savspecies()), Species)

  # species used to describe the overall direction. Those with identification
  # errors for abundance have a direction that is set by the scoring method, so
  # these are not used unless there are no others.
  sppdir <- sppdiff
  if(isabu){
    noerr <- sppdiff |>
      dplyr::filter(!any_fp, !any_missed, !is.na(avediff))
    if(nrow(noerr) > 0)
      sppdir <- noerr
  }

  scr <- allgrpscr |>
    dplyr::filter(grpact == !!grp) |>
    dplyr::pull(dplyr::all_of(vr)) |>
    as.character()

  # card heading
  hiscr <- scr %in% c('A-', 'B+', 'B')
  dirave <- sign(round(mean(sppdir[[devcol]], na.rm = TRUE), 1))
  dirspp <- unique(sign(sppdir[[devcol]]))

  txtdev <- dplyr::case_when(
    scr == 'A' ~ 'reported values are more consistent than other groups',
    hiscr ~ 'reported values are about as consistent as other groups',
    !hiscr ~ 'reported values are less consistent than other groups'
  )

  txtdir <- dplyr::case_when(
    scr == 'A' ~ ', good job!',
    length(dirspp) > 1 ~ ', direction varies by species',
    dirave == 1 & hiscr ~ ', typically slightly higher',
    dirave == -1 & hiscr ~ ', typically slightly lower',
    dirave == 1 & !hiscr ~ ', typically much higher',
    dirave == -1 & !hiscr ~ ', typically much lower',
    TRUE ~ ''
  )

  txtdsc <- paste0('<span><h3><b>', scr, '&nbsp;', util_troph(scr), '</b></h3><h4> ', txtdev, txtdir, '</h4></span>')

  # text for each species, negative values already have a sign
  val <- sppdiff[[devcol]]
  dispval <- if(isabu)
      as.character(val)
    else if(ispct)
      paste0(round(val * 100, 0), '%')
    else
      paste0(sprintf('%.1f', val), ' ', unit_lab)
  dispval <- ifelse(
    is.na(val),
    'not recorded',
    paste0(ifelse(val > 0, '+', ''), dispval, ' ', vruni, ' across transects')
  )
  spptxt <- dplyr::mutate(sppdiff, dispval = dispval)

  if(isabu)
    spptxt <- spptxt |>
      dplyr::mutate(
        dispval = dplyr::case_when(
          any_fp ~ 'recorded but not confirmed by any other group',
          any_missed ~ paste0('missed, true cover was ', names(util_bblev())[truval]),
          TRUE ~ dispval
        )
      )

  spptxt <- paste0('<span><i><b>', spptxt$Species, '</b></i> ', spptxt$dispval, '</span>') |>
    paste0(collapse = '</p><p>')

  # text fills the remaining space in the card and scrolls if the list is long
  spptxt <- paste0('<div style="flex: 1 1 auto; min-height: 0; max-height: 200px; overflow-y: auto;"><p>', spptxt, '</p></div>')

  # plot data
  toplo <- sppdiff |>
    dplyr::filter(!is.na(.data[[devcol]]))

  if(isabu)
    toplo <- toplo |>
      dplyr::filter(!any_fp)

  toplo <- toplo |>
    dplyr::mutate(
      Species = factor(Species, levels = unique(Species)),
      Savnum = as.numeric(Species),
      plotval = .data[[devcol]] * if(ispct) 100 else 1,
      barcol = if(isabu) ifelse(any_missed, misscol, rptcol) else rptcol
    )

  # hover text and axis title
  pls <- ifelse(toplo$plotval > 0, '+', '')
  if(isabu){
    ttl <- 'Avg. diff. from true<br>(+/- categories)'
    hovtxt <- paste0(toplo$Species, ': ', pls, toplo$plotval, ' categories', ifelse(toplo$any_missed, ' (missed species)', ''))
  } else if(ispct){
    ttl <- 'Avg. diff. from true (%)'
    hovtxt <- paste0(toplo$Species, ': ', pls, round(toplo$plotval, 0), '%')
  } else {
    ttl <- paste0('Avg. diff. from true<br>(', unit_lab, ')')
    hovtxt <- paste0(toplo$Species, ': ', pls, round(toplo$plotval, 1), ' ', unit_lab)
  }

  # zero is in the middle of the axis
  rngmax <- max(c(0, abs(toplo$plotval)))
  rngmax <- if(rngmax == 0) 1 else rngmax * 1.1

  p <- plotly::plot_ly(
      toplo,
      x = ~ Savnum,
      y = ~ plotval,
      type = 'bar',
      marker = list(color = ~ barcol),
      text = hovtxt,
      hoverinfo = 'text',
      textposition = 'none'
    ) |>
    plotly::layout(
      xaxis = list(title = '', ticktext = levels(toplo$Species), tickvals = toplo$Savnum),
      yaxis = list(title = ttl, range = c(-rngmax, rngmax), zeroline = TRUE, zerolinewidth = 2, zerolinecolor = '#444444'),
      showlegend = FALSE
    ) |>
    plotly::config(displayModeBar = FALSE)

  out <- bslib::value_box(
    title = gt::html(paste0('<b>', vr, ' summary</b>')),
    value = gt::html(txtdsc),
    gt::html(spptxt),
    showcase = p,
    showcase_layout = bslib::showcase_left_center(max_height = "300px", width = 0.4)
  )

  return(out)

}
