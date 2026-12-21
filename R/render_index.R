#' Create an index page for the report cards
#'
#' Create a web page with links to all report cards in a folder.
#'
#' @param trndat data frame of training data for all years and groups, see
#'   \code{\link{trndat}}
#' @param outdir character, path to the folder with report cards from
#'   \code{\link{render_report}}
#'
#' @details The page is saved as \code{index.html} in \code{outdir} and replaces an
#'   existing file with the same name. Links are grouped by year with the most
#'   recent first, arranged sequentially within each year by the anonymized
#'   group code, and labeled "Group N" -- the real agency and crew in
#'   \code{trndat} are not shown, see \code{\link{grpkey}} to look them up.
#'   Only files named by \code{\link{render_report}}, e.g., \code{8_2025.html},
#'   are included.
#'
#'   The page also has links to the multi-year dashboard and the scoring vignette.
#'   A note with a contact email is shown above the most recent year's groups
#'   for anyone who needs to look up their anonymized group number.
#'
#' @return The path to the index page, invisibly
#'
#' @export
#'
#' @concept render
#'
#' @seealso \code{\link{render_report}}
#'
#' @examples
#' \dontrun{
#' render_report(trndat, 2025, outdir = tempdir())
#' render_index(trndat, outdir = tempdir())
#' }
render_index <- function(trndat, outdir){

  if(!dir.exists(outdir))
    stop('Output folder does not exist: ', outdir)

  fls <- list.files(outdir, pattern = '^[A-Za-z0-9]+_\\d{4}\\.html$')
  if(length(fls) == 0)
    stop('No report cards found in ', outdir)

  rpts <- tibble::tibble(
      fl = fls,
      grp = gsub('_.*$', '', fls),
      yr = as.numeric(gsub('^.*_(\\d{4})\\.html$', '\\1', fls))
    ) |>
    dplyr::left_join(
      dplyr::distinct(trndat, yr, grp, grpact),
      by = c('yr', 'grp')
    ) |>
    dplyr::arrange(yr, suppressWarnings(as.numeric(gsub('[a-z]$', '', grp))), grp)

  if(anyNA(rpts$grpact))
    stop('Report cards not found in trndat: ', paste(rpts$fl[is.na(rpts$grpact)], collapse = ', '))

  # links for each year, most recent first, with a group lookup notice just
  # above the most recent year's groups
  yrs <- sort(unique(rpts$yr), decreasing = TRUE)
  notice <- '<div class="group-lookup-notice">Need your group number? Email <a href="mailto:mbeck@tbep.org">mbeck@tbep.org</a>.</div>'
  content <- sapply(seq_along(yrs), function(i){
    yr <- yrs[i]
    rpt <- rpts[rpts$yr == yr, ]
    lnks <- paste0('<div class="group-card"><a href="', rpt$fl, '" target="_blank">Group ', rpt$grp, '</a></div>')
    paste0(
      if(i == 1) paste0(notice, '\n') else '',
      '<div class="year-section">\n',
      '<div class="year-heading">', yr, '</div>\n',
      '<div class="group-grid">\n', paste(lnks, collapse = '\n'), '\n</div>\n',
      '</div>'
    )
  }) |>
    paste(collapse = '\n')

  # logo is included in the file
  rptdir <- system.file('report', package = 'seagrade')
  logo <- paste0('data:image/png;base64,', base64enc::base64encode(file.path(rptdir, 'images', 'tarponlogo.png')))

  html <- readLines(file.path(rptdir, 'index_template.html'), encoding = 'UTF-8') |>
    paste(collapse = '\n')
  html <- gsub('__LOGO_SRC__', logo, html, fixed = TRUE)
  html <- gsub('<!-- REPORT_CONTENT -->', content, html, fixed = TRUE)

  out <- file.path(outdir, 'index.html')
  writeLines(enc2utf8(html), out, useBytes = TRUE)

  return(invisible(out))

}
