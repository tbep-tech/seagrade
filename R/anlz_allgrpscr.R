#' Get scores for all groups in a year
#'
#' Get the score for each metric and the total score for all groups in a training
#' year.
#'
#' @inheritParams anlz_consspp
#' @param consvar data frame of consensus values from \code{\link{anlz_consvar}}
#'   for the same year
#' @param raw logical, return numeric scores from 0 to 100 instead of letter
#'   grades
#' @param raw_diff logical, return the raw metric scores before they are converted
#'   to a scale of 0 to 100
#' @param spp_diff logical, return the differences for each species that are used
#'   for the raw metric scores. If \code{TRUE}, the \code{raw}, \code{raw_diff},
#'   and \code{cal} arguments are not used.
#' @param cal list of calibration values from \code{\link{anlz_calibrate}}. If
#'   \code{NULL}, the lowest possible score is 50 for all metrics.
#' @param k numeric, maximum number of points that can be added to the lowest
#'   possible score. The default of 50 gives a lowest possible score of 100 if all
#'   groups have the same raw score.
#' @param metric named character vector for the type of difference used to score
#'   each metric, see \code{\link{anlz_calibrate}}. This should be the same as the
#'   value used for \code{cal}.
#'
#' @details Scores are calculated as follows:
#'
#'   1. The raw metric score is the average across species of the absolute
#'      differences from \code{\link{anlz_sppdiff}}. Species are not weighted
#'      because the weights are already applied to the transects. A lower raw score
#'      is better (step 7).
#'   2. Raw scores are converted to a linear scale where the group with the lowest
#'      raw score receives 100 and the group with the highest receives the lowest
#'      possible score for the year (step 9).
#'   3. The total score is the average of the three metric scores (step 10).
#'   4. Scores are converted to letter grades (step 10). The lower limits are 95
#'      for A, 90 for A-, 85 for B+, 80 for B, 75 for B-, 70 for C+, 65 for C, 60
#'      for C-, and 55 for D+. Scores below 55 are a D.
#'
#'   The lowest possible score is at least 50. It is higher in years when groups
#'   were more similar to each other than during the baseline period, so that small
#'   differences do not cause low grades. It is calculated as
#'   \code{50 + (1 - sd / mean_sd) * k}, where \code{sd} is the standard deviation
#'   between groups for the year and \code{mean_sd} is the average from
#'   \code{\link{anlz_calibrate}}.
#'
#' @return A data frame with one row for each group (\code{grpact}) and columns for
#'   \code{Abundance}, \code{Blade Length}, \code{Short Shoot Density}, and
#'   \code{Total}. Values are letter grades by default or numeric if \code{raw} is
#'   \code{TRUE}. The \code{Total} column is not included if \code{raw_diff} is
#'   \code{TRUE}.
#'
#'   If \code{spp_diff} is \code{TRUE}, a data frame with one row for each group,
#'   metric (\code{var}), and \code{Species}. The \code{aveval}, \code{consval},
#'   \code{avediff}, and \code{aveperc} columns are from
#'   \code{\link{anlz_sppdiff}}. The \code{devval} column is the difference used
#'   for scoring, based on \code{metric}.
#'
#' @export
#'
#' @concept anlz
#'
#' @seealso \code{\link{anlz_calibrate}}, \code{\link{anlz_allyrscr}},
#'   \code{\link{show_scrsum}}
#'
#' @examples
#' consvar <- anlz_consvar(trndat, 2025)
#' cal <- anlz_calibrate(trndat)
#'
#' # letter grades
#' anlz_allgrpscr(trndat, 2025, consvar, cal = cal)
#'
#' # numeric scores
#' anlz_allgrpscr(trndat, 2025, consvar, cal = cal, raw = TRUE)
#'
#' # raw metric scores
#' anlz_allgrpscr(trndat, 2025, consvar, raw_diff = TRUE)
#'
#' # differences by species
#' anlz_allgrpscr(trndat, 2025, consvar, spp_diff = TRUE)
anlz_allgrpscr <- function(trndat, yr, consvar, raw = FALSE, raw_diff = FALSE, spp_diff = FALSE, cal = NULL, k = 50,
                           metric = c(Abundance = 'abs', `Blade Length` = 'abs', `Short Shoot Density` = 'pct')){

  varnms <- c('Abundance', 'Blade Length', 'Short Shoot Density')
  if(is.null(names(metric)))
    metric <- stats::setNames(rep_len(metric, length(varnms)), varnms)
  metric <- metric[varnms]
  if(!all(metric %in% c('abs', 'pct')))
    stop("metric must be 'abs' or 'pct' for each of Abundance, Blade Length, Short Shoot Density")

  # differences by species for each group and metric
  sppdiffs <- trndat |>
    dplyr::filter(yr == !!yr) |>
    dplyr::distinct(grpact) |>
    dplyr::mutate(
      evalgrp = purrr::map(grpact, ~ anlz_evalgrp(trndat, yr, .x, consvar))
    ) |>
    tidyr::crossing(var = varnms) |>
    dplyr::mutate(
      sppdat = purrr::map2(evalgrp, var, function(evalgrp, var){
        anlz_sppdiff(evalgrp, var) |>
          dplyr::mutate(devval = if(metric[[var]] == 'pct') aveperc else avediff) |>
          dplyr::select('Species', 'aveval', 'consval', 'avediff', 'aveperc', 'devval')
      })
    ) |>
    dplyr::select(-evalgrp)

  if(spp_diff)
    return(tidyr::unnest(sppdiffs, sppdat))

  scrs <- sppdiffs |>
    dplyr::mutate(
      scr = purrr::map_dbl(sppdat, ~ mean(abs(.x$devval), na.rm = TRUE))
    ) |>
    dplyr::select(-sppdat) |>
    tidyr::pivot_wider(names_from = var, values_from = scr)

  if(raw_diff)
    return(scrs)

  for(v in varnms){

    # lowest possible score, raised if groups were more similar than the baseline
    floor <- 50
    if(!is.null(cal)){
      mean_sd <- cal$mean_sd[[v]]
      ratio <- if(is.na(mean_sd) || mean_sd == 0) 1 else stats::sd(scrs[[v]], na.rm = TRUE) / mean_sd
      floor <- max(50, 50 + (1 - ratio) * k)
    }

    scrs[[v]] <- scales::rescale(scrs[[v]], to = c(100, floor))

  }

  scrs <- scrs |>
    dplyr::mutate(
      Total = (`Blade Length` + `Short Shoot Density` + Abundance) / 3
    )

  if(raw)
    return(scrs)

  out <- scrs |>
    dplyr::mutate(
      dplyr::across(Abundance:Total, util_grade)
    )

  return(out)

}
