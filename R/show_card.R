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
#'   consensus values from \code{\link{anlz_sppdiff}}. Bars above zero are higher
#'   than the consensus values and bars below zero are lower. Differences are
#'   categories for abundance, cm for blade length, and percent for short shoot
#'   density.
#'
#'   The text has the grade, a comparison to the other groups, and the difference
#'   for each species. Grades are relative to the other groups in the same year, so
#'   an A does not mean that all differences were zero.
#'
#'   The text also describes if the group was typically higher or lower than the
#'   consensus values or if this varied by species. This is based on the bars in
#'   the plot:
#'
#'   * Species that match the consensus values are not used. For example, a group is
#'     typically lower if one species matches and all others are lower.
#'   * Missed species for abundance count as lower because they are scored as no
#'     cover. These are orange in the plot.
#'   * Species with no measurements from the group for blade length or short shoot
#'     density are not used because there is no difference to score. These are
#'     described as not recorded.
#'   * False positives for abundance are not used because the difference is always
#'     one category. These are described in the text and not included in the plot.
#'
#'   The direction is not described for a grade of A or if all species match.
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
#' consvar <- anlz_consvar(trndat, 2025)
#' cal <- anlz_calibrate(trndat)
#' allgrpscr <- anlz_allgrpscr(trndat, 2025, consvar, cal = cal)
#' grp <- unique(trndat$grpact[trndat$yr == 2025 & trndat$grp == '8'])
#' evalgrp <- anlz_evalgrp(trndat, 2025, grp, consvar)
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

  # species used to describe the overall direction, same as the bars in the plot.
  # Those that match the consensus value, using the same precision as the card,
  # have no direction. Missed species for abundance are lower because they are scored as no
  # cover. Blade length and short shoot density are missing if there were no
  # measurements. False positives are not in the plot and are not used.
  sppdir <- sppdiff |>
    dplyr::mutate(dirspp = sign(round(.data[[devcol]], if(ispct) 2 else 1))) |>
    dplyr::filter(!is.na(dirspp), dirspp != 0)
  if(isabu)
    sppdir <- dplyr::filter(sppdir, !any_fp)

  scr <- allgrpscr |>
    dplyr::filter(grpact == !!grp) |>
    dplyr::pull(dplyr::all_of(vr)) |>
    as.character()

  # card heading
  hiscr <- scr %in% c('A-', 'B+', 'B')
  ishi <- any(sppdir$dirspp == 1)
  islo <- any(sppdir$dirspp == -1)

  txtdev <- dplyr::case_when(
    scr == 'A' ~ 'reported values are more consistent than other groups',
    hiscr ~ 'reported values are about as consistent as other groups',
    !hiscr ~ 'reported values are less consistent than other groups'
  )

  txtdir <- dplyr::case_when(
    scr == 'A' ~ ', good job!',
    ishi & islo ~ ', direction varies by species',
    ishi & hiscr ~ ', typically slightly higher',
    islo & hiscr ~ ', typically slightly lower',
    ishi & !hiscr ~ ', typically much higher',
    islo & !hiscr ~ ', typically much lower',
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
          any_missed ~ paste0('missed, consensus cover was ', names(util_bblev())[consval]),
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
    ttl <- 'Avg. diff. from consensus<br>(+/- categories)'
    hovtxt <- paste0(toplo$Species, ': ', pls, toplo$plotval, ' categories', ifelse(toplo$any_missed, ' (missed species)', ''))
  } else if(ispct){
    ttl <- 'Avg. diff. from consensus (%)'
    hovtxt <- paste0(toplo$Species, ': ', pls, round(toplo$plotval, 0), '%')
  } else {
    ttl <- paste0('Avg. diff. from consensus<br>(', unit_lab, ')')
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
