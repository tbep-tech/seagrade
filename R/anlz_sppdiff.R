#' Summarize differences from the consensus values by species
#'
#' Summarize how much a group differed from the consensus values for each species, as
#' a weighted average across transects.
#'
#' @param evalgrp data frame from \code{\link{anlz_evalgrp}}
#' @param vr character, metric to summarize as \code{"Abundance"},
#'   \code{"Blade Length"}, or \code{"Short Shoot Density"}
#'
#' @details The difference and its weight are calculated at each transect, then
#'   combined into one value for each species. This function includes steps 4 to 6
#'   of the scoring workflow.
#'
#'   **Differences.** Two types of differences are calculated at each transect.
#'   The first is the reported minus the consensus value in the units of the metric.
#'   The second is the symmetric percent difference, which is the same difference
#'   divided by the average of the reported and consensus values. Abundance is
#'   evaluated as the position of each Braun-Blanquet category from 1 (no cover)
#'   to 8 (76-100% cover), so a difference of 1 is one category.
#'
#'   **Weights.** Differences count for less at transects where the groups
#'   disagreed with each other. The weight for the difference in units is
#'   \code{1 / (1 + sdgrp)}, where \code{sdgrp} is the standard deviation across
#'   groups from \code{\link{anlz_evalgrp}}. The weight for the percent difference
#'   is \code{1 / (1 + sdgrp / consval)}, which is based on the coefficient of
#'   variation and does not depend on the units. The weight is 1 if fewer than two
#'   groups reported a value. The weights do not consider how the consensus
#'   values vary between transects.
#'
#'   **Weighted average.** Differences are combined as the sum of the weights
#'   times the differences, divided by the sum of the weights. The influence of
#'   each transect is then proportional to its weight.
#'
#'   **Species identification errors.** These affect only abundance. A missed
#'   species is given a reported value of no cover, so the difference is larger if
#'   the species was more abundant. A false positive is given a fixed difference of
#'   one category. The reported category is not used because it is not evidence of
#'   whether the species was present.
#'
#'   **Blade length and short shoot density.** These include only the seagrass
#'   species in \code{\link{util_savspecies}} because they are not measured for
#'   macroalgae. A transect is not used if either the reported or consensus value
#'   is missing.
#'
#'   The results do not include a measure of how consistent the differences were
#'   across transects. Most species are found at only two to four transects, which
#'   is too few for a reliable estimate.
#'
#' @return A data frame with one row for each species and these columns:
#'
#'   * \code{Species}: species name
#'   * \code{aveval}, \code{consval}: average reported and consensus values across
#'     transects. Abundance is rounded to the nearest category position. These
#'     are for display and are not used to calculate the differences.
#'   * \code{avediff}: weighted average difference in the units of the metric
#'   * \code{aveperc}: weighted average percent difference as a proportion
#'   * \code{sdconsv}, \code{cvconsv}: average across transects of the standard
#'     deviation and coefficient of variation between groups, for reference
#'   * \code{any_fp}, \code{any_missed}: logical, if the species was a false
#'     positive or was missed at any transect. These are included only for
#'     abundance and are for display.
#'
#' @export
#'
#' @concept anlz
#'
#' @seealso \code{\link{anlz_evalgrp}}, \code{\link{anlz_allgrpscr}},
#'   \code{\link{show_card}}
#'
#' @examples
#' consvar <- anlz_consvar(trndat, 2025)
#' grp <- unique(trndat$grpact[trndat$yr == 2025 & trndat$grp == 'C'])
#' evalgrp <- anlz_evalgrp(trndat, 2025, grp, consvar)
#'
#' anlz_sppdiff(evalgrp, 'Abundance')
#' anlz_sppdiff(evalgrp, 'Short Shoot Density')
anlz_sppdiff <- function(evalgrp, vr = c('Abundance', 'Blade Length', 'Short Shoot Density')){

  vr <- match.arg(vr)

  out <- evalgrp |>
    dplyr::rename(
      aveval = paste(vr, 'aveval'),
      consval = paste(vr, 'consval'),
      sdgrp  = paste(vr, 'sdgrp')
    )

  if(vr == 'Abundance'){

    out <- out |>
      dplyr::select(Species, aveval, consval, sdgrp) |>
      dplyr::mutate(dplyr::across(-Species, as.numeric)) |>
      dplyr::mutate(
        # identify errors before missing values are replaced with no cover
        is_fp     = is.na(consval) & !is.na(aveval),
        is_missed = is.na(aveval) & !is.na(consval),
        aveval = dplyr::if_else(is_missed, 1, aveval),
        consval = dplyr::if_else(is_fp, 1, consval),
        # a false positive is always one category
        dif    = dplyr::if_else(is_fp, 1, aveval - consval),
        pct    = ifelse(consval == 0, NA, (aveval - consval) / ((aveval + consval) / 2)),
        cvgrp  = ifelse(is.na(sdgrp) | consval == 0, NA, sdgrp / consval),
        wt_abs = 1 / (1 + dplyr::coalesce(sdgrp, 0)),
        wt_pct = 1 / (1 + dplyr::coalesce(cvgrp, 0))
      ) |>
      dplyr::summarise(
        avediff = stats::weighted.mean(dif, wt_abs, na.rm = TRUE),
        aveperc = ifelse(all(is.na(pct)), NA, stats::weighted.mean(pct, wt_pct, na.rm = TRUE)),
        sdconsv  = ifelse(all(is.na(sdgrp)), NA, mean(sdgrp, na.rm = TRUE)),
        cvconsv  = ifelse(all(is.na(cvgrp)), NA, mean(cvgrp, na.rm = TRUE)),
        aveval  = round(mean(aveval, na.rm = TRUE), 0),
        consval  = round(mean(consval, na.rm = TRUE), 0),
        any_fp     = any(is_fp, na.rm = TRUE),
        any_missed = any(is_missed, na.rm = TRUE),
        .by = 'Species'
      )

  } else {

    out <- out |>
      dplyr::filter(Species %in% util_savspecies()) |>
      # remove species where blade length or short shoot density is not measured
      dplyr::filter(
        sum(!is.na(consval)) > 0,
        .by = Species
      ) |>
      dplyr::select(Species, aveval, consval, sdgrp) |>
      dplyr::mutate(dplyr::across(-Species, as.numeric)) |>
      dplyr::mutate(
        # missing if either value is missing, so that only paired values are used
        dif    = ifelse(is.na(aveval) | is.na(consval), NA, aveval - consval),
        pct    = ifelse(is.na(aveval) | is.na(consval) | consval == 0, NA, (aveval - consval) / ((aveval + consval) / 2)),
        cvgrp  = ifelse(is.na(sdgrp) | is.na(consval) | consval == 0, NA, sdgrp / consval),
        wt_abs = 1 / (1 + dplyr::coalesce(sdgrp, 0)),
        wt_pct = 1 / (1 + dplyr::coalesce(cvgrp, 0))
      ) |>
      dplyr::summarise(
        aveval  = ifelse(all(aveval == 0 | is.na(aveval)), NA, mean(aveval, na.rm = TRUE)),
        consval  = ifelse(all(consval == 0 | is.na(consval)), NA, mean(consval, na.rm = TRUE)),
        avediff = ifelse(all(is.na(dif)), NA, stats::weighted.mean(dif, wt_abs, na.rm = TRUE)),
        aveperc = ifelse(all(is.na(pct)), NA, stats::weighted.mean(pct, wt_pct, na.rm = TRUE)),
        sdconsv  = ifelse(all(is.na(sdgrp)), NA, mean(sdgrp, na.rm = TRUE)),
        cvconsv  = ifelse(all(is.na(cvgrp)), NA, mean(cvgrp, na.rm = TRUE)),
        .by = 'Species'
      )

  }

  out <- out |>
    dplyr::mutate(
      dplyr::across(dplyr::any_of(c('aveval', 'sdconsv', 'consval', 'avediff')), \(x) round(x, 1)),
      # proportions need more decimals than values in the units of the metric
      dplyr::across(dplyr::any_of(c('aveperc', 'cvconsv')), \(x) round(x, 3))
    ) |>
    dplyr::arrange(Species)

  return(out)

}
