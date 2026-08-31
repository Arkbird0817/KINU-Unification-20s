# ===================================================================
# 01_data_prep.R -- Load CSV, subset to respondents in their 20s,
#                   recode missing values (9 → NA).
#
# Produces `mz_kinu` in the global environment: the analytic sample
# used by 02_analysis.R.
# ===================================================================

if (!exists("DATA_PATH")) source("R/00_setup.R")

# -------------------------------------------------------------------
# Load
# -------------------------------------------------------------------
cat("\n=== Load ===\n")
kinu <- read.csv(DATA_PATH)
cat("Raw rows:", nrow(kinu), "\n")

# -------------------------------------------------------------------
# Subset to 20s
# -------------------------------------------------------------------
# age_rge == 1 corresponds to respondents in their 20s in the KINU codebook.
mz_kinu <- subset(kinu, age_rge == 1)
cat("Rows aged 20-29:", nrow(mz_kinu), "\n")

# -------------------------------------------------------------------
# Recode missing values (code 9 → NA) for every variable used
# -------------------------------------------------------------------
# The KINU codebook records non-response as 9 for the ordinal items
# used in this study. Applying the recode across all relevant variables
# guarantees that polr's listwise deletion removes only true missings.

mz_kinu <- mz_kinu %>%
  mutate(across(
    all_of(c(DV, DEFECTOR_VARS, POST_UNIF_VARS, SOUTH_CONFLICT_VARS,
             "edu", "income", "gender", "region")),
    ~ replace(., . == MISSING_CODE, NA)
  ))

# pt1801 (political ideology) uses a 0-10 scale in the KINU codebook;
# non-response is coded 99 rather than 9. Guard against both to be safe.
if ("pt1801" %in% names(mz_kinu)) {
  mz_kinu <- mz_kinu %>%
    mutate(pt1801 = replace(pt1801, pt1801 %in% c(99, 999), NA))
}

# -------------------------------------------------------------------
# Analytic sample after listwise deletion on all model variables
# -------------------------------------------------------------------
analytic_vars <- c(DV, ALL_IVS)
complete_rows <- complete.cases(mz_kinu[, analytic_vars, drop = FALSE])
cat("Complete cases across all model variables:", sum(complete_rows), "\n")
cat("  (Paper reports N = 669.)\n")

# We do NOT filter mz_kinu here; polr's na.action = na.exclude handles it.
# Reporting the count is enough for transparency.
