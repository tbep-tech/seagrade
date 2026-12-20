#' Show the overall score for a group
#'
#' Create text with the total score for one group and how it compares to all other
#' groups.
#'
#' @param allgrpscr data frame of letter grades from \code{\link{anlz_allgrpscr}}
#' @param grp character, full name of the group as in the \code{grpact} column of
#'   \code{\link{trndat}}
#'
#' @details This creates the "Overall summary" tab on the Scores page of the report
#'   card.
#'
#'   The left side has the letter grade and the number of groups with a higher,
#'   lower, or the same grade. The number with a higher grade is not shown if the
#'   group received an A and the number with a lower grade is not shown if the
#'   group received a D. The right side explains how scores are calculated, with a
#'   link to the scoring vignette.
#'
#' @return Character string of html text. Use \code{\link[gt]{html}} to show the
#'   results in a document.
#'
#' @export
#'
#' @concept show
#'
#' @seealso \code{\link{anlz_allgrpscr}}, \code{\link{render_report}}
#'
#' @examples
#' consvar <- anlz_consvar(trndat, 2025)
#' cal <- anlz_calibrate(trndat)
#' allgrpscr <- anlz_allgrpscr(trndat, 2025, consvar, cal = cal)
#' grp <- unique(trndat$grpact[trndat$yr == 2025 & trndat$grp == 'C'])
#'
#' gt::html(show_scrsum(allgrpscr, grp))
show_scrsum <- function(allgrpscr, grp){

  grdlvs <- util_grdlev()

  totscr <- allgrpscr$Total[allgrpscr$grpact == grp]

  # position of each grade, higher numbers are lower grades
  totnum <- match(totscr, grdlvs)
  allnum <- match(allgrpscr$Total, grdlvs)

  # sentence for the number of groups
  cnttxt <- function(n, txt){
    num <- as.character(english::english(n))
    num <- paste0(toupper(substring(num, 1, 1)), substring(num, 2))
    paste0('<h3>', strrep('&nbsp;', 20), '<b>', num, '</b> ', ifelse(n == 1, 'group', 'groups'), ' had ', txt, '</h3>')
  }

  higher <- if(totscr != grdlvs[1])
    cnttxt(sum(totnum > allnum), 'a higher score')
  lower <- if(totscr != grdlvs[length(grdlvs)])
    cnttxt(sum(totnum < allnum), 'a lower score')
  # do not count the selected group
  equal <- cnttxt(sum(totnum == allnum) - 1, 'the same score')

  tottxt <- paste0('<h1>', strrep('&nbsp;', 12), '<b>', totscr, '</b>', ' overall score', util_troph(totscr), '</h1>')

  screxp <- 'Your group\'s overall score reflects how closely your reported values match the group averages, calibrated against typical performance from a fixed baseline period of past training years. The overall score is based on the average of the scores below for species abundance, blade length, and short shoot density. To learn more about how scores are calculated, check out the <a target="_blank" href="https://tbep-tech.github.io/seagrade/articles/scoring.html">scoring document</a>.'

  out <- paste0('
    <table>
      <tr>
        <td>', tottxt, higher, lower, equal, '</td>',
        '<td><h2><b>How are scores calculated?</b></h2><h4>', screxp, '</h4></td>',
      '</tr>
    </table>'
  )

  return(out)

}
