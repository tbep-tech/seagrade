#' Show a table of reported and consensus values by transect
#'
#' Create a table that compares the values reported by one group to the consensus
#' values for each species and transect.
#'
#' @param evalgrp data frame from \code{\link{anlz_evalgrp}}
#'
#' @details This creates the "Transect summary" tab on the Scores page of the
#'   report card.
#'
#'   Reported values are in blue and consensus values are in gray parentheses. The
#'   bullet graphs show the same comparison, where the bar is the consensus value
#'   and the vertical line is the reported value. A single dash is shown for a
#'   species that was not reported by the group. A double dash is shown if there
#'   is no consensus value because no other group reported the species.
#'
#'   Rows are grouped by species because scores are based on the average across
#'   transects for each species. Seagrasses are listed first, followed by
#'   macroalgae with gray shading. Macroalgae are scored only on abundance.
#'
#' @return A \code{\link[gt]{gt}} table
#'
#' @export
#'
#' @concept show
#'
#' @seealso \code{\link{anlz_evalgrp}}, \code{\link{render_report}}
#'
#' @examples
#' consvar <- anlz_consvar(trndat, 2025)
#' grp <- unique(trndat$grpact[trndat$yr == 2025 & trndat$grp == 'C'])
#' evalgrp <- anlz_evalgrp(trndat, 2025, grp, consvar)
#'
#' show_evaltrntab(evalgrp)
show_evaltrntab <- function(evalgrp){

  rptcol <- '#004F7E'
  conscol <- '#958984'

  txtcols <- c('Abundance reported (most common)', 'Blade Length reported (average)',
               'Short Shoot Density reported (average)')

  totab <- evalgrp |>
    dplyr::select(Site, Species,
      abuaveval = `Abundance aveval`,
      abuconsval = `Abundance consval`,
      blavenum = `Blade Length aveval`,
      blconsnum = `Blade Length consval`,
      ssavenum = `Short Shoot Density aveval`,
      ssconsnum = `Short Shoot Density consval`
    ) |>
    dplyr::mutate(
      Site = as.numeric(Site),
      abuavenum = as.numeric(abuaveval) - 1,
      abuconsnum = as.numeric(abuconsval) - 1,
      blavenum = as.numeric(blavenum),
      blconsnum = as.numeric(blconsnum),
      ssavenum = as.numeric(ssavenum),
      ssconsnum = as.numeric(ssconsnum),
      `Abundance consval` = paste0('(', abuconsval, ')'),
      `Blade Length consval` = paste0('(', blconsnum, ')'),
      `Short Shoot Density consval` = paste0('(', ssconsnum, ')')
    ) |>
    tidyr::unite('Abundance reported (most common)', abuaveval, `Abundance consval`, sep = ' ', remove = FALSE) |>
    tidyr::unite('Blade Length reported (average)', blavenum, `Blade Length consval`, sep = ' ', remove = FALSE) |>
    tidyr::unite('Short Shoot Density reported (average)', ssavenum, `Short Shoot Density consval`, sep = ' ', remove = FALSE) |>
    dplyr::select(-abuaveval, -abuconsval, -`Abundance consval`, -`Blade Length consval`, -`Short Shoot Density consval`) |>
    dplyr::mutate_all(~ ifelse(. == 'NA (NA)', '', .)) |>
    dplyr::mutate_at(txtcols, ~ gsub('^NA', '-', .)) |>
    dplyr::mutate_at(txtcols, ~ gsub('\\(NA\\)', '(--)', .)) |>
    # bullet graphs are not created if a value is missing
    dplyr::mutate_at(c('abuavenum', 'abuconsnum', 'blavenum', 'blconsnum', 'ssavenum', 'ssconsnum'), ~ ifelse(is.na(.x), 0, .x)) |>
    dplyr::mutate(is_sav = Species %in% util_savspecies()) |>
    dplyr::arrange(dplyr::desc(is_sav), Species, Site) |>
    dplyr::mutate(Transect = paste('Transect', Site)) |>
    dplyr::select(-Site) |>
    dplyr::group_by(Species)

  nonsav_spp <- unique(totab$Species[!totab$is_sav])

  # column headers
  abubultxt <- paste0('<span style="color:', rptcol, ';display:inline;"><b>Abundance reported</b></span> <span style="color:', conscol, ';display:inline;"><b>(most common)</b></span>')
  blbultxt <- gsub('Abundance reported', 'Blade length reported cm', abubultxt)
  ssbultxt <- gsub('Abundance reported', 'Short shoot density reported per m <sup>2</sup>', abubultxt)

  out <- gt::gt(totab) |>
    gtExtras::gt_plt_bullet(column = abuconsnum, target = abuavenum,
                            palette = c(conscol, rptcol)) |>
    gtExtras::gt_plt_bullet(column = blconsnum, target = blavenum,
                            palette = c(conscol, rptcol)) |>
    gtExtras::gt_plt_bullet(column = ssconsnum, target = ssavenum,
                            palette = c(conscol, rptcol)) |>
    gt::cols_label(
      Transect = '',
      `Abundance reported (most common)` = gt::html(abubultxt),
      `Blade Length reported (average)` = gt::html(blbultxt),
      `Short Shoot Density reported (average)` = gt::html(ssbultxt),
      abuconsnum = '',
      blconsnum = '',
      ssconsnum = ''
    ) |>
    gt::cols_hide(columns = is_sav) |>
    gt::cols_move_to_start(columns = Transect) |>
    gt::tab_style(
      style = gt::cell_text(style = "italic"),
      locations = gt::cells_row_groups()
    ) |>
    gt::tab_options(row_group.as_column = TRUE) |>
    gt::text_transform(
      locations = gt::cells_body(
        columns = dplyr::all_of(txtcols)
      ),
      fn = function(x) {
        # the consensus value starts at the parenthesis, labels can have spaces
        gsub('^(.*)\\s(\\(.*\\))$', paste0('<span style="color:', rptcol, ';display:inline;"><b>\\1</b></span> <span style="color:', conscol, ';display:inline;"><b>\\2</b></span>'), x)
      }
    ) |>
    gt::cols_move(
      columns = abuconsnum,
      after = `Abundance reported (most common)`
    ) |>
    gt::cols_move(
      columns = blconsnum,
      after = `Blade Length reported (average)`
    ) |>
    gt::cols_move(
      columns = ssconsnum,
      after = `Short Shoot Density reported (average)`
    ) |>
    gt::cols_align('left')

  if(length(nonsav_spp) > 0)
    out <- out |>
      gt::tab_style(
        style = list(gt::cell_fill(color = '#f0f0f0'), gt::cell_text(color = '#767676', style = 'italic')),
        locations = gt::cells_row_groups(groups = nonsav_spp)
      ) |>
      gt::tab_source_note(
        source_note = 'Species shaded grey (non-SAV) are only scored on abundance.'
      )

  return(out)

}
