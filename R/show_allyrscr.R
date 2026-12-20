#' Show scores over time for an agency
#'
#' Plot the scores for one agency across all training years.
#'
#' @param allyrscrs data frame of scores for all years from
#'   \code{\link{anlz_allyrscr}}, see \code{\link{allyrscrs}}
#' @param grpsel character, agency to plot from the \code{grp} column of
#'   \code{allyrscrs}, the agency's anonymized base code from
#'   \code{\link{grpkey}}
#'
#' @details This plot is used in the multi-year dashboard. It is not part of the
#'   report card.
#'
#'   The total score and the score for each metric are in separate panels. The
#'   background colors show the range of scores for each letter grade and the line
#'   shows the linear trend.
#'
#' @return A plotly graph
#'
#' @export
#'
#' @concept show
#'
#' @seealso \code{\link{anlz_allyrscr}}
#'
#' @examples
#' show_allyrscr(allyrscrs, '4')
show_allyrscr <- function(allyrscrs, grpsel){

  toplo <- allyrscrs |>
    dplyr::filter(grp %in% !!grpsel)

  if(nrow(toplo) == 0)
    stop('No scores for ', grpsel, '. Select one of: ', paste(sort(unique(allyrscrs$grp)), collapse = ', '))

  yrrng <- range(allyrscrs$yr)

  # background for each grade from green to red
  grades <- util_grdlev()
  grdtop <- seq(100, 55, by = -5)
  grdcol <- c('rgba(0,255,0,0.3)', 'rgba(51,255,0,0.3)', 'rgba(102,255,0,0.3)',
              'rgba(153,255,0,0.3)', 'rgba(204,255,0,0.3)', 'rgba(255,255,0,0.3)',
              'rgba(255,204,0,0.3)', 'rgba(255,153,0,0.3)', 'rgba(255,102,0,0.3)',
              'rgba(255,0,0,0.3)')

  # grade labels on the right
  annotations <- lapply(seq_along(grades), function(i) list(
    x = yrrng[2] + 0.1,
    y = grdtop[i] - 2.5,
    text = grades[i],
    xref = 'x',
    yref = 'y',
    xanchor = 'left',
    showarrow = FALSE,
    font = list(size = 10, color = 'black')
  ))

  # plot for one metric
  plofun <- function(vr){

    dat <- toplo[toplo$var == vr, ]
    dat$trend <- unname(stats::predict(stats::lm(scr ~ yr, data = dat)))

    p <- plotly::plot_ly()

    for(i in seq_along(grades))
      p <- p |>
        plotly::add_ribbons(
          x = yrrng + c(-1, 1),
          ymin = grdtop[i] - 5,
          ymax = grdtop[i],
          fillcolor = grdcol[i],
          line = list(color = 'transparent'),
          showlegend = FALSE,
          hoverinfo = 'text',
          text = paste('Grade:', grades[i])
        )

    ylab <- paste(vr, 'Score')
    if(vr == 'Total')
      ylab <- paste0('<b>', ylab, '</b>')

    p |>
      plotly::add_lines(
        data = dat,
        x = ~yr,
        y = ~trend,
        line = list(color = '#1f77b4', dash = 'solid'),
        name = 'Trend',
        showlegend = FALSE,
        hovertemplate = paste0('<b>Trend</b><br>',
                               'Year: %{x}<br>',
                               'Estimate: %{y:.1f}<br>',
                               '<extra></extra>')
      ) |>
      plotly::add_markers(
        data = dat,
        x = ~yr,
        y = ~scr,
        marker = list(color = '#1f77b4', line = list(color = '#1f77b4')),
        size = 4,
        showlegend = FALSE,
        name = 'Score',
        hovertemplate = paste0('<b>Training Score</b><br>',
                               'Year: %{x}<br>',
                               'Score: %{y:.1f}<br>',
                               'Grade: %{customdata}<br>',
                               '<extra></extra>'),
        customdata = ~grd
      ) |>
      plotly::layout(
        xaxis = list(
          title = '',
          range = yrrng + c(-0.1, 0.2),
          dtick = 1,
          tickmode = 'linear',
          fixedrange = TRUE
        ),
        yaxis = list(
          title = ylab,
          side = 'left',
          range = c(48, 102),
          fixedrange = TRUE
        ),
        annotations = annotations
      )

  }

  out <- lapply(c('Total', 'Abundance', 'Blade Length', 'Short Shoot Density'), plofun) |>
    plotly::subplot(
      nrows = 4,
      titleY = TRUE,
      heights = c(0.23, 0.25, 0.25, 0.23)
    ) |>
    plotly::config(
      displaylogo = FALSE,
      modeBarButtonsToRemove = c('sendDataToCloud', 'editInChartStudio', 'zoom2d', 'select2d', 'lasso2d', 'autoScale2d', 'resetScale2d', 'pan2d', 'zoomIn2d', 'zoomOut2d')
    )

  return(out)

}
