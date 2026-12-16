# create allyrscrs, scores for all groups and years
#
# Run this script after any change to trndat or to the scoring functions.

devtools::load_all()

allyrscrs <- anlz_allyrscr(trndat)

usethis::use_data(allyrscrs, overwrite = TRUE, compress = 'xz')
