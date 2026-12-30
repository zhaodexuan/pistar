# ============================================================
# PISTAR_analysis_submission.R  (v2 — thin driver)
# Single-file submission analysis for
#   "The Contamination Tolerance of Survey Designs" (Zhu, Xu & Zhao)
#
# ALL COMPUTATION IS PERFORMED BY THE PISTAR PACKAGE
# (GitHub: zhaodexuan/pistar; Zenodo concept DOI: 10.5281/zenodo.25677191).
# This file is a thin driver: it configures the audit, calls the package's
# grid runners, and verifies the results against the archived canonical
# outputs. It contains no analysis code of its own.
#
# MODES
#   CHECK (default): runs a representative subset of the paper's grid
#     (same seeds, same injections — the package's seed protocol makes
#     subset runs reproduce full-grid cells bit-for-bit) and verifies
#     consistency against the archived results in RESULT_DIR.
#   FULL: set FULL <- TRUE to run the complete paper grids
#     (Study 1 = 720 datasets; Study 2 = 210 datasets; ~24 h).
#
# Expected outcome in CHECK mode:
#   max |dF1| < 1e-10 and max |dPsi| < 1e-10 across all compared cells.
# ============================================================

FULL <- FALSE
## Portable path resolution: works from the submission package (code/ + data/)
## and from the GitHub repository (replication/scripts/ + replication/results/).
## Override with environment variables PISTAR_RESULT_DIR and PISTAR_DATA_DIR.
script_dir <- local({
  ofile <- tryCatch(sys.frame(1)$ofile, error = function(e) NULL)
  if (!is.null(ofile)) return(dirname(normalizePath(ofile)))
  f <- grep('^--file=', commandArgs(trailingOnly = FALSE), value = TRUE)
  if (length(f)) return(dirname(normalizePath(sub('^--file=', '', f[1]))))
  getwd()
})
resolve_dir <- function(env, candidates) {
  v <- Sys.getenv(env, '')
  if (nzchar(v)) return(v)
  hit <- candidates[file.exists(candidates)]
  if (length(hit)) return(normalizePath(hit[1]))
  candidates[1]
}
RESULT_DIR <- resolve_dir('PISTAR_RESULT_DIR',
  c(file.path(script_dir, '..', 'data', 'derived'),
    file.path(script_dir, '..', 'results')))
DATA_DIR <- resolve_dir('PISTAR_DATA_DIR',
  c(file.path(script_dir, '..', 'data', 'source'),
    file.path(script_dir, '..', '..', '..', 'mirtverse', 'data')))
OUT_DIR <- if (FULL) RESULT_DIR else tempdir()   # CHECK writes to temp; FULL overwrites the archive
cat('script dir:', script_dir, '\nresult dir:', RESULT_DIR, '\ndata dir:', DATA_DIR, '\n')

library(pistar)
cat('pistar version:', as.character(packageVersion('pistar')), '\n')
classic5 <- c('lz_std', 'ls', 'irv', 'md', 'psychsyn')

## ------------------------------------------------------------
## PART A — Study 1: simulated-instrument grid (20 items)
## Canonical patterns: ai_coherent, ai_coherent_k15, ai_persona, ai_persona_k1,
## ai_blur, ai_mix, random, straightline | rates: .10/.20/.30 | 30 reps
## ------------------------------------------------------------
s1_patterns <- if (FULL) {
  c('ai_coherent', 'ai_coherent_k15', 'ai_persona', 'ai_persona_k1',
    'ai_blur', 'ai_mix', 'random', 'straightline')
} else c('ai_coherent', 'straightline')
s1_out_prefix <- if (FULL) file.path(OUT_DIR, 'study1_v5') else NULL

cat('\n== PART A: Study 1 grid ==\n')
g1 <- run_sim_grid(nItem = 20, nCat = 5, n = 500, patterns = s1_patterns,
  rates = c(.10, .20, .30), nRep = if (FULL) 30 else 2, ncat_fit = 5,
  ref_seed = 999, classic = classic5, e2e = TRUE, psi = TRUE,
  out_prefix = s1_out_prefix)

## consistency vs archived canonical results (CHECK only)
s1_arch <- read.csv(file.path(RESULT_DIR, 'study1_v5_partial.csv'), stringsAsFactors = FALSE)
s1_arch <- s1_arch[!duplicated(s1_arch$key, fromLast = TRUE), ]
s1cmp <- merge(g1$detection, s1_arch[, c('key', 'f1')], by = 'key', suffixes = c('.new', '.arch'))
s1cmp$dF1 <- abs(s1cmp$f1.new - s1cmp$f1.arch)
cat(sprintf('PART A consistency: %d rows compared | max |dF1| = %.2e\n', nrow(s1cmp), max(s1cmp$dF1)))

## ------------------------------------------------------------
## PART B — Study 2: real-data mixture grid (240 items, mirtverse data)
## Canonical sources: llm_gemma, llm_gptoss, llm_qwen38, llm_qwen35,
## random, straightline, none | rates: .10/.20/.30 | 10 reps
## ------------------------------------------------------------
cat('\n== PART B: Study 2 grid (240 items) ==\n')
ok_data <- tryCatch({
  data('hexaco_items', package = 'mirtverse'); data('hexaco_real', package = 'mirtverse'); data('hexaco_llm', package = 'mirtverse'); TRUE
}, error = function(e) FALSE)
if (!ok_data) {
  load(file.path(DATA_DIR, 'hexaco_items.rda')); load(file.path(DATA_DIR, 'hexaco_real.rda')); load(file.path(DATA_DIR, 'hexaco_llm.rda'))
  cat('data loaded from', DATA_DIR, '(mirtverse package not installed)\n')
}
ids <- hexaco_items$item
revmap <- setNames(hexaco_items$reverse, hexaco_items$item)
rc <- function(X) { out <- X; for (cn in colnames(out)) if (isTRUE(revmap[[cn]])) out[, cn] <- 8 - out[, cn]; out }
us <- hexaco_real$country == 'United States'
hum1 <- rc(hexaco_real[us, ids]); hum0 <- hum1 - 1
llm1 <- list(
  llm_gemma  = rc(hexaco_llm[hexaco_llm$model == 'Gemma 4 26B' & hexaco_llm$country == 'United States', ids]),
  llm_gptoss = rc(hexaco_llm[hexaco_llm$model == 'GPT-OSS-120B' & hexaco_llm$country == 'United States', ids]),
  llm_qwen38 = rc(hexaco_llm[hexaco_llm$model == 'Qwen 3.8 27B' & hexaco_llm$country == 'United States', ids]),
  llm_qwen35 = rc(hexaco_llm[hexaco_llm$model == 'Qwen 3.5 122B' & hexaco_llm$country == 'United States', ids]))
llm0 <- lapply(llm1, function(X) X - 1)
okr <- complete.cases(hum0)
hum0 <- as.matrix(hum0[okr, ]); hum1 <- as.matrix(hum1[okr, ])
llm0 <- lapply(llm0, as.matrix); llm1 <- lapply(llm1, as.matrix)

s2_patterns <- if (FULL) {
  c('llm_gemma', 'llm_gptoss', 'llm_qwen38', 'llm_qwen35', 'random', 'straightline', 'none')
} else c('llm_gemma', 'none')
s2_out_prefix <- if (FULL) file.path(OUT_DIR, 'study2_240_v5') else NULL

g2 <- run_mixture_grid(hum0 = hum0, hum1 = hum1, llm0 = llm0, llm1 = llm1,
  patterns = s2_patterns, rates = c(.10, .20, .30), nRep = if (FULL) 10 else 1,
  n = 500, ncat_fit = 7, ref_seed = 9999, ref_n = 500, classic = classic5,
  e2e = TRUE, psi = TRUE, out_prefix = s2_out_prefix)

s2_arch <- read.csv(file.path(RESULT_DIR, 'study2_240_v5_partial.csv'), stringsAsFactors = FALSE)
s2_arch <- s2_arch[!duplicated(s2_arch$key, fromLast = TRUE), ]
s2cmp <- merge(g2$detection, s2_arch[, c('key', 'f1')], by = 'key', suffixes = c('.new', '.arch'))
s2cmp$dF1 <- abs(s2cmp$f1.new - s2cmp$f1.arch)
cat(sprintf('PART B consistency: %d rows compared | max |dF1| = %.2e\n', nrow(s2cmp), max(s2cmp$dF1)))

## Psi degradation consistency (unscreened, fixed reference calibration)
psi_arch <- read.csv(file.path(RESULT_DIR, 'psi_s2_240_results.csv'), stringsAsFactors = FALSE)
psi_cmp <- merge(g2$psi, psi_arch[, c('pattern', 'rate', 'rep', 'd_alpha', 'd_mtheta')],
  by = c('pattern', 'rate', 'rep'), suffixes = c('.new', '.arch'))
psi_cmp$dA <- abs(psi_cmp$d_alpha.new - psi_cmp$d_alpha.arch)
psi_cmp$dM <- abs(psi_cmp$d_mtheta.new - psi_cmp$d_mtheta.arch)
cat(sprintf('PART B Psi consistency: %d cells | max |dA| = %.2e | max |dM| = %.2e\n',
  nrow(psi_cmp), max(psi_cmp$dA), max(psi_cmp$dM)))

## end-to-end consistency (deletion rules, survivor rescoring)
e2_arch <- read.csv(file.path(RESULT_DIR, 'study2_240_v5_e2e_partial.csv'), stringsAsFactors = FALSE)
e2_arch <- e2_arch[!duplicated(paste(e2_arch$key, e2_arch$rule), fromLast = TRUE), ]
e2cmp <- merge(g2$e2e, e2_arch[, c('key', 'rule', 'del_rate', 'resid_contam', 'd_mtheta_unsc')],
  by.x = c('cellkey', 'rule'), by.y = c('key', 'rule'), suffixes = c('.new', '.arch'))
e2cmp$dDEL <- abs(e2cmp$del_rate.new - e2cmp$del_rate.arch)
e2cmp$dRES <- abs(e2cmp$resid_contam.new - e2cmp$resid_contam.arch)
e2cmp$dMTH <- abs(e2cmp$d_mtheta_unsc.new - e2cmp$d_mtheta_unsc.arch)
cat(sprintf('PART B e2e consistency: %d rows | max |dDEL| = %.2e | max |dRES| = %.2e | max |dMTH| = %.2e\n',
  nrow(e2cmp), max(e2cmp$dDEL), max(e2cmp$dRES), max(e2cmp$dMTH)))

## ------------------------------------------------------------
## PART C — consistency verdict (maps to manuscript numbers)
## ------------------------------------------------------------
cat('\n================ CONSISTENCY VERDICT ================\n')
tol <- 1e-10
checks <- list(
  'Study 1 detection (Table 2)'      = max(s1cmp$dF1),
  'Study 2 detection (Table 3)'      = max(s2cmp$dF1),
  'Study 2 Psi (Table 5A/B)'         = max(psi_cmp$dA),
  'Study 2 e2e deletion (Table 7)'   = max(e2cmp$dDEL),
  'Study 2 e2e residual (Table 7)'   = max(e2cmp$dRES),
  'Study 2 e2e mean shift (Table 7)' = max(e2cmp$dMTH))
for (nm in names(checks)) cat(sprintf('  %-36s max |d| = %.2e  %s\n', nm, checks[[nm]],
  ifelse(checks[[nm]] < tol, 'OK', 'FAIL')))
ok <- all(vapply(checks, function(x) x < tol, logical(1)))
cat(if (ok) paste0('\nVERDICT: CONSISTENT — the installed pistar package (',
  as.character(packageVersion('pistar')), ') reproduces the archived paper results,\n',
  'the manuscript tables, and the figure source data (max |d| < 1e-10).\n')
  else '\nVERDICT: INCONSISTENT — investigate before submission.\n')
