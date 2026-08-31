# ===================================================================
# 02_analysis.R -- Ordered logit, multicollinearity, pseudo R²,
#                  and marginal effects.
#
# Reproduces Table 2 of the paper plus the diagnostics reported in
# footnotes 34-35 (eigenvalue check, McFadden's pseudo R²).
# ===================================================================

if (!exists("DATA_PATH")) source("R/00_setup.R")
if (!exists("mz_kinu"))   source("R/01_data_prep.R")

# -------------------------------------------------------------------
# 1. Ordered logistic regression
# -------------------------------------------------------------------
cat("\n===== Ordered logistic regression =====\n")

formula_full <- as.formula(paste0(
  "as.ordered(", DV, ") ~ ",
  paste(c(DEFECTOR_VARS, POST_UNIF_VARS, SOUTH_CONFLICT_VARS, CONTROLS),
        collapse = " + ")
))

model <- polr(
  formula_full,
  data      = mz_kinu,
  Hess      = TRUE,
  na.action = na.exclude
)

# Coefficient table with z, p-values, odds ratios, and 95% CIs
coef_tab <- coef(summary(model))
p_vals   <- 2 * pnorm(-abs(coef_tab[, "t value"]))
ci       <- suppressMessages(confint(model))   # profile-likelihood CI

# Bind for coefficient rows (drop intercept cutpoints for the OR block)
slope_rows <- rownames(coef_tab)[!grepl("\\|", rownames(coef_tab))]
or_tab <- data.frame(
  variable = slope_rows,
  B        = round(coef_tab[slope_rows, "Value"],      4),
  SE       = round(coef_tab[slope_rows, "Std. Error"], 4),
  z        = round(coef_tab[slope_rows, "t value"],    2),
  p        = round(p_vals[slope_rows],                 4),
  OR       = round(exp(coef_tab[slope_rows, "Value"]), 4),
  OR_lo    = round(exp(ci[slope_rows, 1]),             4),
  OR_hi    = round(exp(ci[slope_rows, 2]),             4),
  row.names = NULL
)
print(or_tab)

# -------------------------------------------------------------------
# 2. Multicollinearity diagnostic (footnote 34)
# -------------------------------------------------------------------
cat("\n===== Multicollinearity: eigenvalues of IV correlation matrix =====\n")

iv_df <- mz_kinu[, c(DEFECTOR_VARS, POST_UNIF_VARS,
                     SOUTH_CONFLICT_VARS, CONTROLS)]
iv_df <- iv_df[complete.cases(iv_df), ]

cor_matrix <- cor(iv_df)
eig_values <- eigen(cor_matrix)$values

cat("Minimum eigenvalue:", round(min(eig_values), 4), "\n")
cat("Condition number:  ", round(max(eig_values) / min(eig_values), 2), "\n")
cat("(Paper reports minimum eigenvalue ~ 0.308; values close to 0",
    "indicate multicollinearity.)\n")
print(round(eig_values, 4))

# -------------------------------------------------------------------
# 3. McFadden's pseudo R² (footnote references)
# -------------------------------------------------------------------
cat("\n===== McFadden's pseudo R² =====\n")

null_model <- polr(
  as.formula(paste0("as.ordered(", DV, ") ~ 1")),
  data      = mz_kinu,
  Hess      = TRUE,
  na.action = na.exclude
)

logLik_full <- as.numeric(logLik(model))
logLik_null <- as.numeric(logLik(null_model))
pseudo_r2   <- 1 - (logLik_full / logLik_null)

cat("logLik (full):", round(logLik_full, 3), "\n")
cat("logLik (null):", round(logLik_null, 3), "\n")
cat(sprintf("McFadden's pseudo R\u00b2: %.4f\n", pseudo_r2))

# -------------------------------------------------------------------
# 4. Average marginal effects (probability scale)
# -------------------------------------------------------------------
cat("\n===== Average marginal effects (probability scale) =====\n")

marginal_effects <- slopes(model, type = "probs")
me_summary <- summary(marginal_effects)
print(me_summary)

# -------------------------------------------------------------------
# 5. Save outputs
# -------------------------------------------------------------------
write.csv(or_tab, file.path(TABLE_DIR, "table2_polr_coefficients.csv"),
          row.names = FALSE)

eig_out <- data.frame(component = seq_along(eig_values),
                      eigenvalue = round(eig_values, 4))
write.csv(eig_out, file.path(TABLE_DIR, "multicollinearity_eigenvalues.csv"),
          row.names = FALSE)

fit_out <- data.frame(
  metric = c("logLik_full", "logLik_null", "McFadden_pseudo_R2", "n"),
  value  = c(round(logLik_full, 3), round(logLik_null, 3),
             round(pseudo_r2, 4), nobs(model))
)
write.csv(fit_out, file.path(TABLE_DIR, "model_fit.csv"), row.names = FALSE)

# marginaleffects summary is a tidy data.frame subclass; write directly.
write.csv(as.data.frame(me_summary),
          file.path(TABLE_DIR, "marginal_effects_probs.csv"),
          row.names = FALSE)

cat("\nSaved tables to output/tables/.\n")
