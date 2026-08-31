# ===================================================================
# 00_setup.R -- Packages, paths, constants
# ===================================================================

pkgs <- c("MASS", "dplyr", "marginaleffects")
missing <- setdiff(pkgs, rownames(installed.packages()))
if (length(missing) > 0) install.packages(missing)
invisible(lapply(pkgs, library, character.only = TRUE))

select <- dplyr::select

# ---- Paths ----
DATA_PATH <- Sys.getenv(
  "KINU_CSV_PATH",
  unset = "data/kinu_2014_2021.csv"
)

TABLE_DIR  <- "output/tables"
FIGURE_DIR <- "output/figures"
for (d in c(TABLE_DIR, FIGURE_DIR)) {
  if (!dir.exists(d)) dir.create(d, recursive = TRUE)
}

# ---- Variable groups (as defined in Table 1 of the paper) ----
DEFECTOR_VARS <- paste0("nk080", 1:7)          # nk0801 .. nk0807
POST_UNIF_VARS <- paste0("uni060", 1:4)        # uni0601 .. uni0604
SOUTH_CONFLICT_VARS <- paste0("int050", 1:6)   # int0501 .. int0506
CONTROLS <- c("pt1801", "edu", "income", "gender", "region")
DV <- "uni01"

ALL_IVS <- c(DEFECTOR_VARS, POST_UNIF_VARS, SOUTH_CONFLICT_VARS, CONTROLS)

# ---- Missing-code marker used throughout the KINU codebook ----
MISSING_CODE <- 9

cat("Setup complete. Data path:", DATA_PATH, "\n")
