#' Create report cards for a training year
#'
#' Create an html report card for each group in a training year.
#'
#' @param trndat data frame of training data for all years and groups, see
#'   \code{\link{trndat}}
#' @param yr integer, training year
#' @param outdir character, path to an existing folder where the report cards are
#'   saved
#' @param grp character, anonymized codes for the groups to create from the
#'   \code{grp} column of \code{trndat}, see \code{\link{grpkey}}. All groups
#'   are created if \code{NULL}.
#' @param quiet logical, suppress messages
#'
#' @details Each report card is one html file with no other dependencies. Files are
#'   named with the anonymized code for the group and the year, e.g.,
#'   \code{8_2025.html}. An existing file with the same name is replaced. The
#'   report title shows the anonymized code as "Group N" -- the real agency
#'   and crew are not shown, see \code{\link{grpkey}} to look them up.
#'
#'   The report cards are created from a Quarto template in the package. The pages
#'   are assembled from these functions:
#'
#'   * **Scores**: \code{\link{show_scrsum}} for the overall summary,
#'     \code{\link{show_evaltrntab}} for the transect summary, and
#'     \code{\link{show_card}} for each metric
#'   * **How to improve**: \code{\link{show_scrimp}} for each metric and
#'     \code{\link{show_sppimp}} for species identification
#'
#'   The template can be viewed with
#'   \code{file.edit(system.file("report/template.qmd", package = "seagrade"))}.
#'
#'   Scores depend on the results for all groups and on the baseline years used by
#'   \code{\link{anlz_calibrate}}. Use the complete data for \code{trndat} and the
#'   \code{yr} and \code{grp} arguments to select report cards.
#'
#'   The Quarto command line tool is required and can be installed from
#'   \url{https://quarto.org/}. It is included with recent versions of RStudio.
#'
#' @return The paths to the report cards, invisibly
#'
#' @export
#'
#' @concept render
#'
#' @seealso \code{\link{render_index}} to create a web page with links to the
#'   report cards
#'
#' @examples
#' \dontrun{
#' # one group
#' render_report(trndat, 2025, outdir = tempdir(), grp = '8')
#'
#' # all groups
#' render_report(trndat, 2025, outdir = tempdir())
#' }
render_report <- function(trndat, yr, outdir, grp = NULL, quiet = FALSE){

  if(!dir.exists(outdir))
    stop('Output folder does not exist: ', outdir)

  if(length(yr) != 1 || !yr %in% trndat$yr)
    stop('yr must be one of: ', paste(sort(unique(trndat$yr)), collapse = ', '))

  grps <- trndat |>
    dplyr::filter(yr == !!yr) |>
    dplyr::distinct(grp, grpact)

  if(!is.null(grp)){
    chk <- setdiff(grp, grps$grp)
    if(length(chk) > 0)
      stop('Groups not found for ', yr, ': ', paste(chk, collapse = ', '))
    grps <- grps[grps$grp %in% grp, ]
  }

  if(is.null(quarto::quarto_path()))
    stop('Quarto is required to create report cards, see https://quarto.org/')

  # render in a temporary folder so that package files are not changed
  tmpdir <- tempfile('report')
  dir.create(tmpdir)
  on.exit(unlink(tmpdir, recursive = TRUE), add = TRUE)
  file.copy(list.files(system.file('report', package = 'seagrade'), full.names = TRUE), tmpdir, recursive = TRUE)

  # use the current R version and packages
  oldenv <- Sys.getenv(c('QUARTO_R', 'R_LIBS'), unset = NA)
  on.exit({
    Sys.unsetenv(names(oldenv)[is.na(oldenv)])
    if(any(!is.na(oldenv)))
      do.call(Sys.setenv, as.list(oldenv[!is.na(oldenv)]))
  }, add = TRUE)
  Sys.setenv(QUARTO_R = R.home('bin'), R_LIBS = paste(.libPaths(), collapse = .Platform$path.sep))

  # data used by the template for all groups
  consvar <- anlz_consvar(trndat, yr)
  allgrpscr <- anlz_allgrpscr(trndat, yr, consvar, cal = anlz_calibrate(trndat))
  saveRDS(
    list(trndat = trndat, consvar = consvar, allgrpscr = allgrpscr),
    file.path(tmpdir, 'report.rds')
  )

  out <- character(0)
  for(i in seq_len(nrow(grps))){

    if(!quiet)
      message('Processing group: ', grps$grpact[i])

    fl <- paste0(grps$grp[i], '_', yr, '.html')

    quarto::quarto_render(
      input = file.path(tmpdir, 'template.qmd'),
      execute_params = list(
        yr = yr,
        grp = grps$grpact[i],
        grpnoyr = paste0('Group ', grps$grp[i])
      ),
      output_file = fl,
      quiet = quiet
    )

    outfl <- file.path(outdir, fl)
    if(!file.copy(file.path(tmpdir, fl), outfl, overwrite = TRUE))
      stop('Report card could not be saved: ', outfl)

    out <- c(out, outfl)

  }

  return(invisible(out))

}
