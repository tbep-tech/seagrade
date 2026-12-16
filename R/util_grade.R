#' Convert numeric scores to letter grades
#'
#' @param scr numeric vector of scores from 0 to 100
#'
#' @details Grades use fixed thresholds. The lower limit of each grade is
#'   inclusive, e.g., a score of 95 is an A and a score of 94.9 is an A-.
#'
#' @return Character vector of letter grades the same length as \code{scr}
#'
#' @noRd
util_grade <- function(scr){

  grdbrk <- c(101, 95, 90, 85, 80, 75, 70, 65, 60, 55, 0)

  # values are negated so that the lower limit of each grade is inclusive
  out <- as.character(cut(-scr, breaks = -grdbrk, labels = util_grdlev()))

  return(out)

}

#' Letter grades in order from highest to lowest
#'
#' @return Character vector
#'
#' @noRd
util_grdlev <- function(){

  c('A', 'A-', 'B+', 'B', 'B-', 'C+', 'C', 'C-', 'D+', 'D')

}
