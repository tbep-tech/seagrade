#' Show how to improve species identification
#'
#' Create text with the species that were not correctly identified by a group.
#'
#' @param evalgrp data frame from \code{\link{anlz_evalgrp}} for the group
#' @param spp character, type of species to show as \code{"seagrass"} or
#'   \code{"non-sav"} for macroalgae
#'
#' @details This creates the "Seagrass identification" and "Non-SAV
#'   identification" sections on the How to improve page of the report card. The
#'   function is used once for each.
#'
#'   Two types of errors are described. A missed species was reported by at least
#'   two other groups at a transect but not by the selected group. A false positive
#'   was reported by the selected group but not by any others. Both include a link
#'   to the species guide. Each species is listed once even if the error occurred at
#'   more than one transect.
#'
#' @return Html text from \code{\link[gt]{html}}
#'
#' @export
#'
#' @concept show
#'
#' @seealso \code{\link{anlz_evalgrp}}, \code{\link{show_scrimp}},
#'   \code{\link{render_report}}
#'
#' @examples
#' consvar <- anlz_consvar(trndat, 2025)
#' grp <- unique(trndat$grpact[trndat$yr == 2025 & trndat$grp == 'C'])
#' evalgrp <- anlz_evalgrp(trndat, 2025, grp, consvar)
#'
#' show_sppimp(evalgrp, 'seagrass')
#' show_sppimp(evalgrp, 'non-sav')
show_sppimp <- function(evalgrp, spp = c('seagrass', 'non-sav')){

  spp <- match.arg(spp)

  lnk <- 'Check out the species guide at the link <a target="_blank" href="https://drive.google.com/file/d/1naZpND_Ur90abqND-ZhZ_fJtBBiuetjt/view">here</a>.'

  issav <- evalgrp$Species %in% util_savspecies()
  sppid <- evalgrp[if(spp == 'seagrass') issav else !issav, ]

  norpt <- is.na(sppid$`Abundance aveval`)
  nocons <- is.na(sppid$`Abundance consval`)

  sppmiss <- sort(unique(sppid$Species[norpt & !nocons]))
  sppfp <- sort(unique(sppid$Species[!norpt & nocons]))

  cnttxt <- function(x) ifelse(length(x) == 1, 'one', 'a few')
  ssptxt <- function(x) paste0(' (', paste(x, collapse = ', '), ')! ')

  txt <- NULL
  if(length(sppmiss) > 0)
    txt <- c(txt, paste0('Missed ', cnttxt(sppmiss), ssptxt(sppmiss), lnk))
  if(length(sppfp) > 0)
    txt <- c(txt, paste0('Reported ', cnttxt(sppfp), ' species not confirmed by any other group', ssptxt(sppfp), lnk))
  if(is.null(txt))
    txt <- 'All species found, good job!'

  out <- paste0('<span><h4>', paste(txt, collapse = ' '), '</h4></span>')
  out <- gt::html(out)

  return(out)

}
