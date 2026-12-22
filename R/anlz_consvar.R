#' Get the consensus values
#'
#' Get the consensus value of each metric by transect and species for a training
#' year, as the average across groups.
#'
#' @inheritParams anlz_consspp
#'
#' @details There is no independent measure of the correct values, so the average
#'   across all groups is used as the consensus value. Only species on the
#'   consensus list from \code{\link{anlz_consspp}} are included. This prevents a
#'   species that was misidentified by one group from affecting the values for
#'   all others.
#'
#'   Blade length and short shoot density are simple averages. Abundance is the
#'   average of the Braun-Blanquet values, which is then assigned to the nearest
#'   valid value (0, 0.1, 0.5, 1, 2, 3, 4, or 5). The lower value is used if the
#'   average is exactly between two values.
#'
#'   This is step 2 of the scoring workflow.
#'
#' @return A data frame in long format with one row for each transect
#'   (\code{Site}), \code{Species}, and metric (\code{var}). The consensus value
#'   is in the \code{consval} column.
#'
#' @export
#'
#' @concept anlz
#'
#' @seealso \code{\link{anlz_consspp}}, \code{\link{anlz_evalgrp}}
#'
#' @examples
#' anlz_consvar(trndat, 2025)
anlz_consvar <- function(trndat, yr, min_grps = 2){

  consspp <- anlz_consspp(trndat, yr, min_grps = min_grps)

  bblev <- unname(util_bblev())

  out <- trndat |>
    dplyr::filter(yr == !!yr) |>
    dplyr::semi_join(consspp, by = c('Site', 'Species')) |>
    tidyr::pivot_wider(names_from = var, values_from = aveval) |>
    dplyr::mutate(
      Abundance = as.numeric(Abundance)
    ) |>
    dplyr::summarise(
      Abundance = mean(Abundance, na.rm = TRUE),
      `Blade Length` = mean(`Blade Length`, na.rm = TRUE),
      `Short Shoot Density` = mean(`Short Shoot Density`, na.rm = TRUE),
      .by = c(Site, Species)
    ) |>
    dplyr::mutate(
      Abundance = sapply(Abundance, function(x) {
        if (is.na(x)) NA_real_ else bblev[which.min(abs(x - bblev))]
      })
    ) |>
    tidyr::pivot_longer(
      cols = -c(Site, Species),
      names_to = 'var',
      values_to = 'consval'
    )

  return(out)

}
