# create trnagency, agencies that conduct seagrass monitoring in Tampa Bay
#
# Agencies are from the assigned transects in tbeptools. Two of the codes differ
# from those used in the training data and are changed to match.

trnagency <- sort(unique(tbeptools::trnlns$MonAgency))
trnagency[trnagency == 'TBWI'] <- 'TBW'
trnagency[trnagency == 'SCWK'] <- 'SWK'
trnagency <- sort(trnagency)

usethis::use_data(trnagency, overwrite = TRUE, compress = 'xz')
