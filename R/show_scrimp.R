#' Show how to improve the score for a metric
#'
#' Create text with the grade for one metric and a link to training material if the
#' grade could be improved.
#'
#' @inheritParams show_scrsum
#' @param vr character, metric to show as \code{"Abundance"},
#'   \code{"Blade Length"}, or \code{"Short Shoot Density"}
#'
#' @details This creates one of the three metric sections at the top of the How to
#'   improve page of the report card. The function is used once for each metric.
#'
#'   Groups with an A or A- are told to keep up the good work. All other groups
#'   receive a link to the part of the training video for the metric.
#'
#' @return Html text from \code{\link[gt]{html}}
#'
#' @export
#'
#' @concept show
#'
#' @seealso \code{\link{show_sppimp}}, \code{\link{render_report}}
#'
#' @examples
#' consvar <- anlz_consvar(trndat, 2025)
#' cal <- anlz_calibrate(trndat)
#' allgrpscr <- anlz_allgrpscr(trndat, 2025, consvar, cal = cal)
#' grp <- unique(trndat$grpact[trndat$yr == 2025 & trndat$grp == 'C'])
#'
#' show_scrimp(allgrpscr, grp, 'Blade Length')
show_scrimp <- function(allgrpscr, grp, vr = c('Abundance', 'Blade Length', 'Short Shoot Density')){

  vr <- match.arg(vr)

  # start time in the training video
  vdtim <- c(Abundance = 320, `Blade Length` = 515, `Short Shoot Density` = 555)
  vdlnk <- paste0('https://youtu.be/jfnVlIjJ-o4?list=PLfJ6-D-exF9RKU6i3A7z0uwfeiyayULqk&t=', vdtim[[vr]])

  scr <- allgrpscr[[vr]][allgrpscr$grpact == grp]

  if(scr %in% c('A', 'A-'))
    txt <- "Looks good, keep doing what you're doing!"
  else
    txt <- paste0('Room for improvement! Learn how to brush up on ', tolower(vr), ' by viewing the link <a target="_blank" href="', vdlnk, '">here</a>.')

  out <- paste0('<span><h3><b>', scr, '&nbsp;', util_troph(scr), '</b></h3><h4>', txt, '</h4></span>')
  out <- gt::html(out)

  return(out)

}
