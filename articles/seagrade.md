# Get started with seagrade

## Background

Seagrass transects in Tampa Bay are monitored each year by several
agencies. The Tampa Bay Estuary Program coordinates a training event
before each field season so that all groups collect data in the same
way. Each group independently assesses the same locations and the
results are compared using report cards.

The seagrade package scores the training data and creates the report
cards. Each group is graded on how closely its values match the average
across all groups for species abundance, blade length, and short shoot
density.

Other vignettes describe the details:

- [Report
  cards](https://tbep-tech.github.io/seagrade/articles/reportcard.md):
  how the report cards are created and what each section shows
- [Scoring
  method](https://tbep-tech.github.io/seagrade/articles/scoring.md): how
  scores are calculated
- [Worked
  example](https://tbep-tech.github.io/seagrade/articles/example.md):
  all calculations for one group

## Installation

Install the package from
[r-universe](https://tbep-tech.r-universe.dev/seagrade):

``` r

install.packages('seagrade', repos = c('https://tbep-tech.r-universe.dev', 'https://cloud.r-project.org'))
```

Then load the package:

``` r

library(seagrade)
```

## Functions

Functions are named with a prefix for what they do:

- `anlz`: calculate scores from the training data
- `show`: create one section of a report card
- `render`: create complete report cards as html files
- `util`: utility functions used by the others

## Training data

The `trndat` dataset has results for all years. There is one row for
each group, transect, species, and metric.

``` r

head(trndat)
#> # A tibble: 6 × 11
#>      yr grp   grpact     Crew  MonitoringAgency Site  Depth Species var   aveval
#>   <int> <chr> <chr>      <chr> <chr>            <chr> <int> <chr>   <chr>  <dbl>
#> 1  2020 A     2020: MCN… K. H… MCNRD            1       -50 Halodu… Abun…    3  
#> 2  2020 A     2020: MCN… K. H… MCNRD            1       -50 Halodu… Blad…    0  
#> 3  2020 A     2020: MCN… K. H… MCNRD            1       -50 Halodu… Shor…    0  
#> 4  2020 A     2020: MCN… K. H… MCNRD            3       -60 Halodu… Abun…    5  
#> 5  2020 A     2020: MCN… K. H… MCNRD            3       -60 Halodu… Blad…   22  
#> 6  2020 A     2020: MCN… K. H… MCNRD            3       -60 Halodu… Shor…   27.3
#> # ℹ 1 more variable: sdval <dbl>
```

Groups are assigned a letter each year in the `grp` column. The full
name in the `grpact` column is used to identify a group in most
functions.

``` r

unique(trndat[trndat$yr == 2025, c('grp', 'grpact')])
#> # A tibble: 9 × 2
#>   grp   grpact                                                                  
#>   <chr> <chr>                                                                   
#> 1 A     2025: EPCHC (Kevin Campbell, Kirsti Martinez, Anthony Chacour)          
#> 2 B     2025: FDEP (FDEP DEAR)                                                  
#> 3 C     2025: FWRI (Allison Patranella, Diana Daniels, Mike Wheeler, Lauren Che…
#> 4 D     2025: HC-ES (Troy Green, Sarah Sacco)                                   
#> 5 E     2025: MCNRD (K Harkinson)                                               
#> 6 F     2025: PCDEM (Sarah Nappier, Nicole Maloney, Christine Davies, Alex Mano…
#> 7 G     2025: SWFWMD (T. Harter, C. Anastasiou, W. VanGelder, M. Walton, E. Wal…
#> 8 H     2025: TBEP (SS, KFW, MB)                                                
#> 9 I     2025: TBW (RR, SB, BW, LD, MS, ER)
```

## Grades for one year

Scores are calculated in three steps. First, get the consensus values
for the year as the average across groups.

``` r

consvar <- anlz_consvar(trndat, 2025)
consvar
#> # A tibble: 51 × 4
#>    Site  Species   var                 consval
#>    <chr> <chr>     <chr>                 <dbl>
#>  1 10    Halodule  Abundance              3   
#>  2 10    Halodule  Blade Length           1.73
#>  3 10    Halodule  Short Shoot Density    0   
#>  4 3     Halodule  Abundance              4   
#>  5 3     Halodule  Blade Length          24.6 
#>  6 3     Halodule  Short Shoot Density    9   
#>  7 3     Thalassia Abundance              0.5 
#>  8 3     Thalassia Blade Length          23.0 
#>  9 3     Thalassia Short Shoot Density    1.04
#> 10 6     Thalassia Abundance              2   
#> # ℹ 41 more rows
```

Second, get the calibration values. These describe the typical spread
between groups during a baseline period and require data from all years.

``` r

cal <- anlz_calibrate(trndat)
cal$cal_yrs
#> [1] 2020 2021 2022 2023 2024
```

Third, get the grades for all groups.

``` r

allgrpscr <- anlz_allgrpscr(trndat, 2025, consvar, cal = cal)
allgrpscr
#> # A tibble: 9 × 5
#>   grpact                    Abundance `Blade Length` `Short Shoot Density` Total
#>   <chr>                     <chr>     <chr>          <chr>                 <chr>
#> 1 2025: EPCHC (Kevin Campb… B+        A              A-                    A-   
#> 2 2025: FDEP (FDEP DEAR)    B-        D+             B-                    C+   
#> 3 2025: FWRI (Allison Patr… C         A              B-                    B-   
#> 4 2025: HC-ES (Troy Green,… A         B+             A                     A-   
#> 5 2025: MCNRD (K Harkinson) C-        B+             A-                    B    
#> 6 2025: PCDEM (Sarah Nappi… B         B+             B-                    B    
#> 7 2025: SWFWMD (T. Harter,… A         B-             A-                    A-   
#> 8 2025: TBEP (SS, KFW, MB)  B         A              B                     B+   
#> 9 2025: TBW (RR, SB, BW, L… C+        B+             B                     B
```

Use `raw = TRUE` to get numeric scores from 0 to 100.

``` r

anlz_allgrpscr(trndat, 2025, consvar, cal = cal, raw = TRUE)
#> # A tibble: 9 × 5
#>   grpact                    Abundance `Blade Length` `Short Shoot Density` Total
#>   <chr>                         <dbl>          <dbl>                 <dbl> <dbl>
#> 1 2025: EPCHC (Kevin Campb…      88.0           96.9                  93.8  92.9
#> 2 2025: FDEP (FDEP DEAR)         79.6           55.2                  77.9  70.9
#> 3 2025: FWRI (Allison Patr…      66.6           95.5                  77.6  79.9
#> 4 2025: HC-ES (Troy Green,…      95.7           88.1                 100    94.6
#> 5 2025: MCNRD (K Harkinson)      60.7           89.9                  94.4  81.7
#> 6 2025: PCDEM (Sarah Nappi…      84.8           85.5                  75.2  81.9
#> 7 2025: SWFWMD (T. Harter,…     100             79.0                  92.5  90.5
#> 8 2025: TBEP (SS, KFW, MB)       80.4          100                    84.2  88.2
#> 9 2025: TBW (RR, SB, BW, L…      72.3           87.5                  81.0  80.3
```

## Results for one group

Use
[`anlz_evalgrp()`](https://tbep-tech.github.io/seagrade/reference/anlz_evalgrp.md)
to compare values from one group to the consensus values.

``` r

grp <- unique(trndat$grpact[trndat$yr == 2025 & trndat$grp == 'C'])
evalgrp <- anlz_evalgrp(trndat, 2025, grp, consvar)
```

Then use
[`anlz_sppdiff()`](https://tbep-tech.github.io/seagrade/reference/anlz_sppdiff.md)
to get the average difference for each species. The `avediff` column
shows that differences are typically less than one category for species
that the group correctly identified.

``` r

anlz_sppdiff(evalgrp, 'Abundance')[, c('Species', 'avediff', 'any_fp', 'any_missed')]
#> # A tibble: 7 × 4
#>   Species          avediff any_fp any_missed
#>   <chr>              <dbl> <lgl>  <lgl>     
#> 1 DR: Acanthophora    -1.8 FALSE  TRUE      
#> 2 DR: Chondria        -1.7 FALSE  TRUE      
#> 3 DR: Hypnea          -2   FALSE  TRUE      
#> 4 DR: Laurencia        1   TRUE   FALSE     
#> 5 Halodule            -1.2 FALSE  FALSE     
#> 6 Syringodium         -0.5 FALSE  FALSE     
#> 7 Thalassia           -0.6 FALSE  FALSE
```

## Create a report card

Use
[`render_report()`](https://tbep-tech.github.io/seagrade/reference/render_report.md)
to create a report card for one group or for all groups in a year. This
requires [Quarto](https://quarto.org/), which is included with recent
versions of RStudio.

``` r

# one group, creates C_2025.html
render_report(trndat, 2025, outdir = 'docs', grp = 'C')

# all groups
render_report(trndat, 2025, outdir = 'docs')
```

See the [report
card](https://tbep-tech.github.io/seagrade/articles/reportcard.md)
vignette for a description of each section.

## Scores over time

The `allyrscrs` dataset has scores for all years for each agency. It is
created with
[`anlz_allyrscr()`](https://tbep-tech.github.io/seagrade/reference/anlz_allyrscr.md).

``` r

head(allyrscrs)
#> # A tibble: 6 × 5
#>      yr grp   var                   scr grd  
#>   <int> <chr> <chr>               <dbl> <chr>
#> 1  2020 MCNRD Abundance           100   A    
#> 2  2020 MCNRD Blade Length        100   A    
#> 3  2020 MCNRD Short Shoot Density  69.6 C    
#> 4  2020 MCNRD Total                89.9 B+   
#> 5  2020 PCDEM Abundance            81.7 B    
#> 6  2020 PCDEM Blade Length         81.2 B
```
