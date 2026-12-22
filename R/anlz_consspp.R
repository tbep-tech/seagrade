#' Get the consensus species list
#'
#' Get the species considered present at each transect for a training year.
#'
#' @param trndat data frame of training data, see \code{\link{trndat}}
#' @param yr integer, training year
#' @param min_grps integer, minimum number of groups that must report a species
#'   with an abundance greater than zero for it to be considered present, see
#'   details
#'
#' @details A species is considered present at a transect if at least
#'   \code{min_grps} groups reported it with an abundance greater than zero.
#'   This removes likely misidentifications without requiring that all groups
#'   agree. The list is specific to each transect, so a species can be present
#'   at one transect and not at another.
#'
#'   The default of two is the minimum that still requires agreement between
#'   groups. Higher values are stricter and were used to evaluate sensitivity
#'   of the scores to this choice.
#'
#'   If \code{min_grps} is greater than the number of groups that reported in
#'   \code{yr}, it's lowered to that number instead and a warning is issued.
#'   This keeps the consensus list from being empty just because a stricter
#'   threshold was requested than a year's participation can support.
#'
#'   This is step 1 of the scoring workflow.
#'
#' @return A data frame with one row for each transect (\code{Site}) and
#'   \code{Species} on the consensus list
#'
#' @export
#'
#' @concept anlz
#'
#' @seealso \code{\link{anlz_consvar}}
#'
#' @examples
#' anlz_consspp(trndat, 2025)
anlz_consspp <- function(trndat, yr, min_grps = 2){

  yrdat <- trndat |>
    dplyr::filter(yr == !!yr, var == 'Abundance')

  max_grps <- dplyr::n_distinct(yrdat$grpact)
  if(min_grps > max_grps){
    warning('min_grps (', min_grps, ') is greater than the number of groups reporting in ',
            yr, ' (', max_grps, '); using min_grps = ', max_grps, ' instead')
    min_grps <- max_grps
  }

  out <- yrdat |>
    dplyr::filter(aveval != 0) |>
    dplyr::distinct(Site, Species, grpact) |>
    dplyr::summarise(n_grps = dplyr::n_distinct(grpact), .by = c(Site, Species)) |>
    dplyr::filter(n_grps >= min_grps) |>
    dplyr::select(Site, Species)

  return(out)

}
