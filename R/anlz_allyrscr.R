#' Get scores for all groups and years
#'
#' Get the score and letter grade for each metric and the total score for all
#' agencies and training years.
#'
#' @inheritParams anlz_calibrate
#' @param na.rm logical, remove groups that have no agency
#' @param usemon logical, return only agencies in \code{\link{trnagency}} that
#'   conduct annual seagrass monitoring
#' @param cal list of calibration values from \code{\link{anlz_calibrate}}. If
#'   \code{NULL}, these are calculated from \code{trndat}.
#' @param metric named character vector for the type of difference used to score
#'   each metric, see \code{\link{anlz_calibrate}}
#'
#' @details Some agencies had more than one group in a year. Numeric scores are
#'   averaged in these cases, then converted to a letter grade.
#'
#' @return A data frame with one row for each year (\code{yr}), agency
#'   (\code{grp}), and metric (\code{var}). Columns for \code{scr} and \code{grd}
#'   show the numeric score from 0 to 100 and the letter grade.
#'
#' @export
#'
#' @concept anlz
#'
#' @seealso \code{\link{allyrscrs}} for the results in the package data,
#'   \code{\link{anlz_allgrpscr}}, \code{\link{show_allyrscr}}
#'
#' @examples
#' \donttest{
#' anlz_allyrscr(trndat)
#' }
anlz_allyrscr <- function(trndat, na.rm = TRUE, usemon = TRUE, cal = NULL,
                          metric = c(Abundance = 'abs', `Blade Length` = 'abs', `Short Shoot Density` = 'pct')){

  if(is.null(cal))
    cal <- anlz_calibrate(trndat, metric = metric)

  out <- purrr::map(unique(trndat$yr), function(yr){

    consvar <- anlz_consvar(trndat, yr)

    anlz_allgrpscr(trndat, yr, consvar, raw = TRUE, cal = cal, metric = metric) |>
      dplyr::mutate(yr = yr, .before = 1)

  }) |>
    dplyr::bind_rows() |>
    tidyr::pivot_longer(
      cols = Abundance:Total,
      names_to = 'var',
      values_to = 'scr'
    ) |>
    dplyr::mutate(
      # agency is between the year and the crew
      grp = gsub('^.*:\\s(.*?)\\s\\(.*$', '\\1', grpact)
    ) |>
    dplyr::summarise(
      scr = mean(scr, na.rm = TRUE),
      .by = c(yr, grp, var)
    ) |>
    dplyr::mutate(
      grd = util_grade(scr)
    )

  if(na.rm)
    out <- out |>
      dplyr::filter(!grp %in% 'NA')

  if(usemon)
    out <- out |>
      dplyr::filter(grp %in% seagrade::trnagency)

  return(out)

}
