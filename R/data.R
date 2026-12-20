#' Seagrass transect training data
#'
#' Seagrass transect training data for all years and groups.
#'
#' @format A data frame with one row for each year, group, transect, species, and
#' metric:
#' \describe{
#'   \item{yr}{integer, training year}
#'   \item{grp}{character, anonymized code for the group, stable for the same
#'   agency across years, see \code{\link{grpkey}}}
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
#' \code{grpact}, \code{Crew}, and \code{MonitoringAgency} keep the real
#' agency and crew identity and are not anonymized. Only \code{grp} is
#' replaced with the anonymized code from \code{\link{grpkey}}, which is what
#' report cards, the report card index, and the multi-year dashboard display.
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
#' Bay, as anonymized codes.
#'
#' @format A character vector of anonymized agency codes (\code{grpbase} in
#' \code{\link{grpkey}})
#'
#' @details Used by \code{\link{anlz_allyrscr}} to select groups that conduct
#' annual monitoring. The agencies are from the \code{trnlns} dataset in the
#' tbeptools package. The codes TBWI and SCWK in that dataset are changed to TBW
#' and SWK to match those used in \code{\link{trndat}}, then mapped to their
#' anonymized code with \code{\link{grpkey}}. The script used to create this
#' dataset is in \code{data-raw/trnagency.R}.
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
#'   \item{grp}{character, agency, as its anonymized base code, see
#'   \code{\link{grpkey}}}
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

#' Group identity key
#'
#' Lookup between the real identity of a training group (agency and crew) and
#' the anonymized code shown on report cards, the report card index, and the
#' multi-year dashboard.
#'
#' @format A data frame with one row for each year and group:
#' \describe{
#'   \item{yr}{integer, training year}
#'   \item{grp}{character, anonymized code for the group that year, matches
#'   \code{grp} in \code{\link{trndat}}}
#'   \item{grpbase}{character, stable anonymized code for the agency, the same
#'   across every year the agency appears. Equal to \code{grp} except when an
#'   agency fielded more than one group in a year (see details)}
#'   \item{grpact}{character, full group name as the year, agency, and crew,
#'   matches \code{grpact} in \code{\link{trndat}}}
#'   \item{MonitoringAgency}{character, real agency of the group, \code{NA} if
#'   not identified}
#'   \item{Crew}{character, real names or initials of the crew members}
#' }
#'
#' @details \code{grpbase} is a stable integer code assigned once per agency,
#' in the order the agency first appeared in the training data, and never
#' changes in later years. When an agency fielded more than one group in the
#' same year, each group's \code{grp} is \code{grpbase} with a letter suffix
#' (e.g., \code{"2a"}, \code{"2b"}); \code{\link{anlz_allyrscr}} aggregates
#' these back to \code{grpbase} since the agency's score is averaged across its
#' groups that year (see \code{\link{allyrscrs}}). Rows with no identified
#' agency (\code{MonitoringAgency} is \code{NA}) each get a fresh code that is
#' never reused and never matched to any other year.
#'
#' This is the only place the real identity behind an anonymized group code
#' can be found. The script used to create this dataset is in
#' \code{data-raw/grpkey.R}.
#'
#' @family datasets
#' @concept data
#'
#' @examples
#' head(grpkey)
"grpkey"
