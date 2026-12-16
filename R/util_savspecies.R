#' Seagrass species used for scoring
#'
#' Get the names of the submerged aquatic vegetation (SAV) species.
#'
#' @details Seagrasses are scored on abundance, blade length, and short shoot
#'   density. All other species in the training data are macroalgae, which are
#'   scored only on abundance. This function is used to separate the two.
#'
#' @return Character vector of genus names as they appear in the \code{Species}
#'   column of \code{\link{trndat}}
#'
#' @export
#'
#' @concept util
#'
#' @seealso \code{\link{anlz_sppdiff}}, \code{\link{show_sppimp}}
#'
#' @examples
#' util_savspecies()
util_savspecies <- function(){

  out <- c('Halodule', 'Syringodium', 'Thalassia', 'Halophila', 'Ruppia')

  return(out)

}
