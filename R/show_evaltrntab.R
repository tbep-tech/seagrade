#' Show a table of reported and "true" values by transect
#'
#' Create a table that compares the values reported by one group to the "true"
#' values for each species and transect.
#'
#' @param evalgrp data frame from \code{\link{anlz_evalgrp}}
#'
#' @details This creates the "Transect summary" tab on the Scores page of the
#'   report card.
#'
#'   Reported values are in blue and "true" values are in gray parentheses. The
#'   bullet graphs show the same comparison, where the bar is the "true" value and
#'   the vertical line is the reported value. A single dash is shown for a species
#'   that was not reported by the group. A double dash is shown if there is no
#'   "true" value because no other group reported the species.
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
#' truvar <- anlz_truvar(trndat, 2025)
#' grp <- unique(trndat$grpact[trndat$yr == 2025 & trndat$grp == 'C'])
#' evalgrp <- anlz_evalgrp(trndat, 2025, grp, truvar)
#'
#' show_evaltrntab(evalgrp)
show_evaltrntab <- function(evalgrp){

  rptcol <- '#004F7E'
  trucol <- '#958984'

  txtcols <- c('Abundance reported (most common)', 'Blade Length reported (average)',
               'Short Shoot Density reported (average)')

  totab <- evalgrp |>
    dplyr::select(Site, Species,
      abuaveval = `Abundance aveval`,
      abutruval = `Abundance truval`,
      blavenum = `Blade Length aveval`,
      bltrunum = `Blade Length truval`,
      ssavenum = `Short Shoot Density aveval`,
      sstrunum = `Short Shoot Density truval`
    ) |>
    dplyr::mutate(
      Site = as.numeric(Site),
      abuavenum = as.numeric(abuaveval) - 1,
      abutrunum = as.numeric(abutruval) - 1,
      blavenum = as.numeric(blavenum),
      bltrunum = as.numeric(bltrunum),
      ssavenum = as.numeric(ssavenum),
      sstrunum = as.numeric(sstrunum),
      `Abundance truval` = paste0('(', abutruval, ')'),
      `Blade Length truval` = paste0('(', bltrunum, ')'),
      `Short Shoot Density truval` = paste0('(', sstrunum, ')')
    ) |>
    tidyr::unite('Abundance reported (most common)', abuaveval, `Abundance truval`, sep = ' ', remove = FALSE) |>
    tidyr::unite('Blade Length reported (average)', blavenum, `Blade Length truval`, sep = ' ', remove = FALSE) |>
    tidyr::unite('Short Shoot Density reported (average)', ssavenum, `Short Shoot Density truval`, sep = ' ', remove = FALSE) |>
    dplyr::select(-abuaveval, -abutruval, -`Abundance truval`, -`Blade Length truval`, -`Short Shoot Density truval`) |>
    dplyr::mutate_all(~ ifelse(. == 'NA (NA)', '', .)) |>
    dplyr::mutate_at(txtcols, ~ gsub('^NA', '-', .)) |>
    dplyr::mutate_at(txtcols, ~ gsub('\\(NA\\)', '(--)', .)) |>
    # bullet graphs are not created if a value is missing
    dplyr::mutate_at(c('abuavenum', 'abutrunum', 'blavenum', 'bltrunum', 'ssavenum', 'sstrunum'), ~ ifelse(is.na(.x), 0, .x)) |>
    dplyr::mutate(is_sav = Species %in% util_savspecies()) |>
    dplyr::arrange(dplyr::desc(is_sav), Species, Site) |>
    dplyr::mutate(Transect = paste('Transect', Site)) |>
    dplyr::select(-Site) |>
    dplyr::group_by(Species)

  nonsav_spp <- unique(totab$Species[!totab$is_sav])

  # column headers
  abubultxt <- paste0('<span style="color:', rptcol, ';display:inline;"><b>Abundance reported</b></span> <span style="color:', trucol, ';display:inline;"><b>(most common)</b></span>')
  blbultxt <- gsub('Abundance reported', 'Blade length reported cm', abubultxt)
  ssbultxt <- gsub('Abundance reported', 'Short shoot density reported per m <sup>2</sup>', abubultxt)

  out <- gt::gt(totab) |>
    gtExtras::gt_plt_bullet(column = abutrunum, target = abuavenum,
                            palette = c(trucol, rptcol)) |>
    gtExtras::gt_plt_bullet(column = bltrunum, target = blavenum,
                            palette = c(trucol, rptcol)) |>
    gtExtras::gt_plt_bullet(column = sstrunum, target = ssavenum,
                            palette = c(trucol, rptcol)) |>
    gt::cols_label(
      Transect = '',
      `Abundance reported (most common)` = gt::html(abubultxt),
      `Blade Length reported (average)` = gt::html(blbultxt),
      `Short Shoot Density reported (average)` = gt::html(ssbultxt),
      abutrunum = '',
      bltrunum = '',
      sstrunum = ''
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
        # the "true" value starts at the parenthesis, labels can have spaces
        gsub('^(.*)\\s(\\(.*\\))$', paste0('<span style="color:', rptcol, ';display:inline;"><b>\\1</b></span> <span style="color:', trucol, ';display:inline;"><b>\\2</b></span>'), x)
      }
    ) |>
    gt::cols_move(
      columns = abutrunum,
      after = `Abundance reported (most common)`
    ) |>
    gt::cols_move(
      columns = bltrunum,
      after = `Blade Length reported (average)`
    ) |>
    gt::cols_move(
      columns = sstrunum,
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
