# Social Factors Influencing Young Adults' Perceptions of the Necessity of Korean Unification

Replication materials for:

> 하준서·황진태 (2025). "20대 청년층의 통일 필요성 인식에 영향을 미치는 사회적 요인 분석: KINU 통일의식조사 데이터를 활용하여." 『북한학연구』 제21권 제2호, pp. 187-226. DOI: [10.23040/kcidoi.2025.21.2.006](https://doi.org/10.23040/kcidoi.2025.21.2.006).

## What this study does

The paper investigates which social factors shape South Koreans in their 20s in perceiving unification as necessary. Three hypotheses are tested using ordered logistic regression on the KINU Unification Consciousness Survey (2014–2021):

1. Negative perceptions of North Korean defectors reduce the perceived necessity of unification.
2. Concerns about post-unification social conflicts (ideological, generational, regional, class) reduce the perceived necessity of unification.
3. Perceptions of severe current social conflicts in South Korea reduce the perceived necessity of unification.

**Dependent variable:** `uni01`, 4-point ordinal, "How necessary do you think unification is?"

**Sample:** N = 669 respondents aged 20–29 (`age_rge == 1`) across five KINU waves (2014–2021), listwise deletion applied.

**Method:** Ordered logistic regression (`MASS::polr`) with eigenvalue-based multicollinearity diagnostics and McFadden's pseudo R² for model fit.

## Data

The analysis uses the **KINU Unification Consciousness Survey**, distributed by the Korea Institute for National Unification (KINU). The specific file the scripts expect is the 2014–2021 CSV distribution:

```
KINU Unification Survey 2014-2021 dataset Korean Comma delimited.csv
```

The KINU dataset is not redistributable through this repository. Researchers can request the file from KINU directly. See `data/README.md` for the expected filename and location.

## Repository structure

```
kci-unification-20s/
├── README.md
├── CITATION.cff              # How to cite this repository and the paper
├── analysis.Rmd              # Narrated walkthrough
├── R/
│   ├── 00_setup.R            # Packages, paths, constants
│   ├── 01_data_prep.R        # Load CSV, subset to 20s, recode missings
│   └── 02_analysis.R         # polr, multicollinearity, pseudo R², marginal effects
├── data/
│   └── README.md
├── output/
│   ├── tables/               # CSV exports (coefficient table, marginal effects)
│   └── figures/              # (reserved for future figures)
└── .gitignore
```

## Reproducing the analysis

Requirements:

- R ≥ 4.2.
- CRAN packages: `MASS`, `dplyr`, `marginaleffects`.

Install once:

```r
install.packages(c("MASS", "dplyr", "marginaleffects"))
```

Place the KINU CSV at `data/kinu_2014_2021.csv` (or set the environment variable `KINU_CSV_PATH` to its absolute path) and run:

```r
source("R/00_setup.R")
source("R/01_data_prep.R")
source("R/02_analysis.R")
```

The coefficient table (matching Table 2 of the paper) and average marginal effects are written to `output/tables/`.

Alternatively, knit `analysis.Rmd` for a single document that interleaves code, output, and short annotations tied to each hypothesis.

## Notes on the code vs. the published paper

- The published Table 2 includes **political ideology** (`pt1801`) as a control with a statistically significant negative coefficient (B = −0.151, p = 0.002). This variable is included in `R/02_analysis.R`.
- `na.action = na.exclude` is preserved from the original code; results are equivalent to `na.omit` for the coefficient estimates.
- The multicollinearity check uses the correlation matrix of the independent variables (constructed explicitly in `R/02_analysis.R` since the original snippet referenced `cor_matrix` without defining it).

## Citation

Please cite both the paper and this repository (see `CITATION.cff`).

## License

Analysis code is released under the MIT License. The KINU survey data are subject to KINU's terms of use.
