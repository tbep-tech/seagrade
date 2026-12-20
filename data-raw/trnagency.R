# create trnagency, agencies that conduct seagrass monitoring in Tampa Bay
#
# Agencies are from the assigned transects in tbeptools. Two of the codes differ
# from those used in the training data and are changed to match. Run this
# after data-raw/grpkey.R so the real agency abbreviations can be mapped to
# their anonymized base code (see data-raw/grpkey.R, R/anlz_allyrscr.R).

trnagency <- sort(unique(tbeptools::trnlns$MonAgency))
trnagency[trnagency == 'TBWI'] <- 'TBW'
trnagency[trnagency == 'SCWK'] <- 'SWK'
trnagency <- sort(trnagency)

trnagency <- unique(grpkey$grpbase[grpkey$MonitoringAgency %in% trnagency])
trnagency <- trnagency[order(as.integer(trnagency))]

usethis::use_data(trnagency, overwrite = TRUE, compress = 'xz')
