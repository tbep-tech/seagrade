#' Get calibration values from a baseline period
#'
#' Get the typical spread of scores between groups for each metric, using a fixed
#' baseline period.
#'
#' @param trndat data frame of training data for all years, see
#'   \code{\link{trndat}}
#' @param metric named character vector for the type of difference used to score
#'   each metric, see details. One unnamed value can be used for all metrics.
#' @param n_cal_yrs integer, number of years in the baseline period, starting with
#'   the earliest year in \code{trndat}
#' @inheritParams anlz_consspp
#'
#' @details The spread is the standard deviation between groups of the raw metric
#'   scores for one year. The spread is calculated for each year in the baseline
#'   period and then averaged. Any year can then be compared to this average to
#'   determine if groups were more or less similar than usual. The comparison is
#'   used by \code{\link{anlz_allgrpscr}} to set the lowest possible score for the
#'   year. This is step 8 of the scoring workflow.
#'
#'   \code{min_grps} is passed to \code{\link{anlz_consvar}} for each year in the
#'   baseline period, so the calibration baseline reflects the same consensus
#'   species threshold used to score the data.
#'
#'   **Baseline period.** The baseline is the earliest years in the data and not
#'   all years. Scores from previous years would otherwise change each time a new
#'   year was added. The data must include all baseline years even if only one year
#'   is scored.
#'
#'   **Type of difference.** Values for \code{metric} are \code{"abs"} for the
#'   difference in the units of the metric or \code{"pct"} for the percent
#'   difference. The defaults are:
#'
#'   * Abundance uses \code{"abs"} because the categories have no units and have
#'     the same meaning for all species.
#'   * Blade length uses \code{"abs"} because disagreement between groups does not
#'     increase for longer blades.
#'   * Short shoot density uses \code{"pct"} because disagreement between groups
#'     increases with density. The percent difference prevents lower scores for
#'     species or years with dense seagrass.
#'
#'   The supporting analysis is in the scoring vignette.
#'
#' @return A list with two elements:
#'
#'   * \code{mean_sd}: named list with the average standard deviation for each
#'     metric
#'   * \code{cal_yrs}: years in the baseline period
#'
#' @export
#'
#' @concept anlz
#'
#' @seealso \code{\link{anlz_allgrpscr}}, \code{\link{anlz_allyrscr}}
#'
#' @examples
#' anlz_calibrate(trndat)
anlz_calibrate <- function(trndat, metric = c(Abundance = 'abs', `Blade Length` = 'abs', `Short Shoot Density` = 'pct'),
                           n_cal_yrs = 5, min_grps = 3){

  cal_yrs <- sort(unique(trndat$yr))
  cal_yrs <- cal_yrs[seq_len(min(n_cal_yrs, length(cal_yrs)))]

  yr_spreads <- purrr::map(cal_yrs, function(yr){
    consvar <- anlz_consvar(trndat, yr, min_grps = min_grps)
    anlz_allgrpscr(trndat, yr, consvar, raw_diff = TRUE, metric = metric) |>
      dplyr::summarise(
        dplyr::across(Abundance:`Short Shoot Density`, ~ stats::sd(.x, na.rm = TRUE))
      )
  }) |>
    dplyr::bind_rows()

  mean_sd <- yr_spreads |>
    dplyr::summarise(
      dplyr::across(Abundance:`Short Shoot Density`, ~ mean(.x, na.rm = TRUE))
    ) |>
    as.list()

  out <- list(
    mean_sd = mean_sd,
    cal_yrs = cal_yrs
  )

  return(out)

}
