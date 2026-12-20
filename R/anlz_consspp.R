#' Get the consensus species list
#'
#' Get the species considered present at each transect for a training year.
#'
#' @param trndat data frame of training data, see \code{\link{trndat}}
#' @param yr integer, training year
#'
#' @details A species is considered present at a transect if at least two groups
#'   reported it with an abundance greater than zero. This removes likely
#'   misidentifications without requiring that all groups agree. The list is
#'   specific to each transect, so a species can be present at one transect and
#'   not at another.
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
anlz_consspp <- function(trndat, yr){

  out <- trndat |>
    dplyr::filter(yr == !!yr, var == 'Abundance') |>
    dplyr::filter(aveval != 0) |>
    dplyr::distinct(Site, Species, grpact) |>
    dplyr::summarise(n_grps = dplyr::n_distinct(grpact), .by = c(Site, Species)) |>
    dplyr::filter(n_grps >= 2) |>
    dplyr::select(Site, Species)

  return(out)

}
