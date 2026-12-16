#' Seagrass transect training data
#'
#' Seagrass transect training data for all years and groups.
#'
#' @format A data frame with one row for each year, group, transect, species, and
#' metric:
#' \describe{
#'   \item{yr}{integer, training year}
#'   \item{grp}{character, letter for the group, assigned separately each year}
#'   \item{grpact}{character, full group name as the year, agency, and crew}
#'   \item{Crew}{character, names or initials of the crew members}
#'   \item{MonitoringAgency}{character, agency of the group}
#'   \item{Site}{character, number of the transect (training location)}
#'   \item{Depth}{integer, depth at the transect in cm}
#'   \item{Species}{character, seagrass or macroalgae species}
#'   \item{var}{character, metric as Abundance, Blade Length, or Short Shoot
#'   Density}
#'   \item{aveval}{numeric, reported value. Abundance is a Braun-Blanquet value,
#'   blade length is in cm, and short shoot density is shoots per square meter}
#'   \item{sdval}{numeric, standard deviation of the measurements used for the
#'   reported value, not available for abundance}
#' }
#'
#' @details Abundance uses these Braun-Blanquet categories: 0 is no cover, 0.1 is
#' solitary, 0.5 is few shoots, 1 is 1-5% cover, 2 is 6-25% cover, 3 is 26-50%
#' cover, 4 is 51-75% cover, and 5 is 76-100% cover.
#'
#' The data are imported from the Water Atlas with \code{read_transect} from the
#' tbeptools package. Entries with no cover or with missing values are removed.
#' Blade length and short shoot density for the MCNRD group in 2026 are set to
#' zero at all transects except 2, 7, and 8. The script used to create this
#' dataset is in \code{data-raw/trndat.R}.
#'
#' @family datasets
#' @concept data
#'
#' @examples
#' head(trndat)
"trndat"

#' Seagrass monitoring agencies
#'
#' Agencies that are assigned transects for annual seagrass monitoring in Tampa
#' Bay.
#'
#' @format A character vector of agency codes
#'
#' @details Used by \code{\link{anlz_allyrscr}} to select groups that conduct
#' annual monitoring. The agencies are from the \code{trnlns} dataset in the
#' tbeptools package. The codes TBWI and SCWK in that dataset are changed to TBW
#' and SWK to match those used in \code{\link{trndat}}. The script used to create
#' this dataset is in \code{data-raw/trnagency.R}.
#'
#' @family datasets
#' @concept data
#'
#' @examples
#' trnagency
"trnagency"

#' Training scores for all years
#'
#' Scores for all years and monitoring agencies, created with
#' \code{\link{anlz_allyrscr}}.
#'
#' @format A data frame with one row for each year, agency, and metric:
#' \describe{
#'   \item{yr}{integer, training year}
#'   \item{grp}{character, agency}
#'   \item{var}{character, metric as Abundance, Blade Length, Short Shoot
#'   Density, or Total}
#'   \item{scr}{numeric, score from 0 to 100}
#'   \item{grd}{character, letter grade}
#' }
#'
#' @details Scores are averaged if an agency had more than one group in a year.
#' The script used to create this dataset is in \code{data-raw/allyrscrs.R}.
#'
#' @family datasets
#' @concept data
#'
#' @examples
#' head(allyrscrs)
"allyrscrs"
