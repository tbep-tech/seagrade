#' Compare values from one group to the "true" values
#'
#' Combine the values reported by one group with the "true" values for each
#' transect and species.
#'
#' @inheritParams anlz_truespp
#' @param grp character, full name of the group as in the \code{grpact} column of
#'   \code{\link{trndat}}
#' @param truvar data frame of "true" values from \code{\link{anlz_truvar}}
#'
#' @details Rows include all species that were reported by the group or that are
#'   on the consensus list. A species identification error has a value on only one
#'   side of the comparison:
#'
#'   * **Missed species**: the reported abundance is \code{NA} and the "true"
#'     abundance is not.
#'   * **False positive**: the "true" abundance is \code{NA} and the reported
#'     abundance is not.
#'
#'   The \code{sdgrp} columns show how much the groups disagreed with each other
#'   at a transect, as the standard deviation of the values reported by all
#'   groups and not only \code{grp}. Large values indicate that a species was
#'   difficult to assess at that transect. The columns are used for the weights
#'   in \code{\link{anlz_sppdiff}}. For abundance, the standard deviation is
#'   calculated from the position of each Braun-Blanquet category (1 to 8) and
#'   not from the Braun-Blanquet values. It is \code{NA} if fewer than two groups
#'   reported a value.
#'
#'   This function includes step 3 of the scoring workflow and the comparison
#'   used for step 4.
#'
#' @return A data frame with one row for each transect (\code{Site}) and
#'   \code{Species}. Each metric has three columns:
#'
#'   * \code{<metric> aveval}: value reported by the group
#'   * \code{<metric> truval}: "true" value
#'   * \code{<metric> sdgrp}: numeric, standard deviation across groups
#'
#'   Values for abundance are factors with labels for the Braun-Blanquet
#'   categories. Values for blade length and short shoot density are character
#'   strings rounded to one decimal.
#'
#' @export
#'
#' @concept anlz
#'
#' @seealso \code{\link{anlz_truvar}}, \code{\link{anlz_sppdiff}},
#'   \code{\link{show_evaltrntab}}
#'
#' @examples
#' truvar <- anlz_truvar(trndat, 2025)
#'
#' # full name for group C
#' grp <- unique(trndat$grpact[trndat$yr == 2025 & trndat$grp == 'C'])
#'
#' anlz_evalgrp(trndat, 2025, grp, truvar)
anlz_evalgrp <- function(trndat, yr, grp, truvar){

  bblev <- util_bblev()
  abulev <- as.character(bblev)
  abulab <- names(bblev)

  datyrgrp <- trndat |>
    dplyr::filter(yr == !!yr) |>
    dplyr::filter(grpact == !!grp) |>
    dplyr::select(Site, Species, var, aveval)

  # standard deviation across all groups at each transect, only for the
  # combinations of site, species, and metric that are in truvar
  sprdgrp <- trndat |>
    dplyr::filter(yr == !!yr) |>
    dplyr::semi_join(truvar, by = c('Site', 'Species', 'var')) |>
    dplyr::mutate(
      val = dplyr::if_else(
        var == 'Abundance',
        as.numeric(factor(as.character(aveval), levels = abulev)),
        as.numeric(aveval)
      )
    ) |>
    dplyr::summarise(
      sdgrp = dplyr::if_else(sum(!is.na(val)) < 2, NA_real_, stats::sd(val, na.rm = TRUE)),
      .by = c(Site, Species, var)
    ) |>
    tidyr::pivot_wider(names_from = var, values_from = sdgrp, names_glue = '{var} sdgrp')

  out <- datyrgrp |>
    dplyr::full_join(truvar, by = c('Site', 'Species', 'var')) |>
    dplyr::filter(!(aveval == 0 & truval == 0)) |>
    tidyr::pivot_longer(
      cols = c(aveval, truval),
      names_to = 'valtype',
      values_to = 'val'
    ) |>
    tidyr::unite('valtype', c(var, valtype), sep = ' ') |>
    tidyr::pivot_wider(
      names_from = valtype,
      values_from = val
    ) |>
    dplyr::mutate(
      `Abundance aveval` = factor(`Abundance aveval`, levels = abulev, labels = abulab),
      `Abundance truval` = factor(`Abundance truval`, levels = abulev, labels = abulab)
    ) |>
    dplyr::mutate_if(is.numeric, ~ sprintf('%0.1f', .)) |>
    dplyr::mutate_if(is.character, ~ ifelse(. == 'NA', NA_character_, .)) |>
    # joined after the values above are rounded so that sdgrp keeps full
    # precision for the weights in anlz_sppdiff
    dplyr::left_join(sprdgrp, by = c('Site', 'Species'))

  return(out)

}
