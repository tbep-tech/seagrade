#' Braun-Blanquet cover categories
#'
#' Values and labels for the Braun-Blanquet cover categories used to assess
#' species abundance.
#'
#' @details The categories are 0 for no cover, 0.1 for solitary, 0.5 for few
#'   shoots, 1 for 1-5% cover, 2 for 6-25% cover, 3 for 26-50% cover, 4 for
#'   51-75% cover, and 5 for 76-100% cover.
#'
#'   The word "cover" is omitted from the percent labels to keep tables and
#'   report cards compact. This function is the only place in the code where the
#'   categories are defined.
#'
#' @return A named numeric vector in increasing order. Values are the
#'   Braun-Blanquet values and names are the category labels.
#'
#' @noRd
util_bblev <- function(){

  out <- c(
    'no cover' = 0,
    'solitary' = 0.1,
    'few shoots' = 0.5,
    '1-5%' = 1,
    '6-25%' = 2,
    '26-50%' = 3,
    '51-75%' = 4,
    '76-100%' = 5
  )

  return(out)

}
