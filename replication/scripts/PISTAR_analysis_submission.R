# ============================================================
# PISTAR_analysis_submission.R
# Single-file submission analysis for
#   "The Contamination Tolerance of Survey Designs" (Zhao, Xu & Zhu)
# Uses the pistar R package (GitHub: zhaodexuan/pistar,
# Zenodo: 10.5281/zenodo.25677192) — all engine calls go through
# pistar:: functions; no inline re-implementations.
#
# MODES
#   CHECK (default): recomputes a representative subset of cells with
#     the same fixed seeds as the paper and verifies bit-level
#     consistency against the archived canonical results
#     (replication/results/*_v5_partial.csv, psi_s2_240_results.csv).
#   FULL: set FULL <- TRUE to run the complete paper pipeline
#     (Study 1 = 720 datasets; Study 2 = 210 x 2 scales; Psi; e2e;
#     ~20 h wall time on one core).
#
# Expected outcome in CHECK mode: max |dF1| = 0 and max |dPsi| = 0
# across all recomputed cells (the pipeline is fully deterministic).
# ============================================================

FULL <- FALSE
RESULT_DIR <- 'C:/Users/zhaod/OneDrive/Desktop/temp/20261223_pi_tau/pistar-repo/replication/results'

library(pistar)
cat('pistar version:', as.character(packageVersion('pistar')), '\n')

methods <- c('lz_std', 'lz_high', 'lz_cv', 'u3poly', 'gnormedpg', 'md', 'ls',
             'irv', 'psychsyn', 'ent_low', 'vr_low', 'mapdev_low', 'twin_high')
classic5 <- c('lz_std', 'ls', 'irv', 'md', 'psychsyn')

## ------------------------------------------------------------
## PART A — Study 1 subset (parametric adversary spectrum, 20 items)
## Cells: {ai_coherent, straightline} x rate .10 x reps 1:2
## Archived canonical: study1_v5_partial.csv
## ------------------------------------------------------------
s1_patterns <- if (FULL) c('ai_coherent', 'ai_coherent_k15', 'ai_persona', 'ai_persona_k1',
                           'ai_blur', 'ai_mix', 'random', 'straightline') else c('ai_coherent', 'straightline')
s1_rates    <- if (FULL) c(.10, .20, .30) else c(.10)
s1_reps     <- if (FULL) 30 else 2

cat('\n== PART A: Study 1 subset ==\n')
ref <- dgp(500, 20, 5, seed = 999)
cb1 <- calibrate_reference(ref$X, ref$X + 1, ncat = 5)
thr1 <- cb1$thr; items1 <- cb1$items

d1 <- read.csv(file.path(RESULT_DIR, 'study1_v5_partial.csv'), stringsAsFactors = FALSE)
d1 <- d1[!duplicated(d1$key, fromLast = TRUE), ]

s1_out <- list(); k <- 0
for (p_ in s1_patterns) for (r_ in s1_rates) for (rep_ in 1:s1_reps) {
  bs <- match(r_, c(.10, .20, .30)) * 100000 + rep_ * 100
  dgp1 <- dgp(500, 20, 5, seed = bs)
  set.seed(bs + 1)
  ierIdx <- sort(sample(1:500, round(r_ * 500)))
  truth <- rep(0, 500); truth[ierIdx] <- 1
  aiP2 <- array(0, dim = c(500, 20, 5)); aiP15 <- array(0, dim = c(500, 20, 5))
  for (kk in seq_along(ierIdx)) for (j in 1:20) {
    aiP2[ierIdx[kk], j, ] <- cum2cat(plogis(2 * dgp1$a[j] * (dgp1$theta[ierIdx[kk]] - dgp1$b[j, ])))
    aiP15[ierIdx[kk], j, ] <- cum2cat(plogis(1.5 * dgp1$a[j] * (dgp1$theta[ierIdx[kk]] - dgp1$b[j, ])))
  }
  Xc <- overwrite(dgp1$X, ierIdx, p_, bs + match(p_, c('ai_coherent', 'ai_coherent_k15', 'ai_persona',
    'ai_persona_k1', 'ai_blur', 'ai_mix', 'random', 'straightline')) * 7, 5,
    aiP2 = aiP2, aiP15 = aiP15, a = dgp1$a, b = dgp1$b)
  bt <- battery(as.data.frame(Xc), as.data.frame(Xc + 1), thr1, ncat = 5)
  for (mn in methods) {
    m <- metrics(bt$flags[[mn]], truth)
    f1v <- m['f1']; if (is.na(f1v) && !is.na(m['specificity'])) f1v <- 0
    k <- k + 1
    s1_out[[k]] <- data.frame(pattern = p_, rate = r_, rep = rep_, method = mn,
      f1_new = f1v, flagRate_new = mean(bt$flags[[mn]]))
  }
}
s1res <- do.call(rbind, s1_out)
s1res$f1_new[is.na(s1res$f1_new)] <- 0
s1cmp <- merge(s1res, d1[, c('pattern', 'rate', 'rep', 'method', 'f1')],
  by = c('pattern', 'rate', 'rep', 'method'))
names(s1cmp)[names(s1cmp) == 'f1'] <- 'f1_arch'
s1cmp$dF1 <- abs(s1cmp$f1_new - s1cmp$f1_arch)
cat(sprintf('PART A: %d compared rows | max |dF1| = %.6f\n', nrow(s1cmp), max(s1cmp$dF1)))

## ------------------------------------------------------------
## PART B — Study 2 subset (real data, 240 items, mirtverse)
## Cells: {llm_gemma, none} x rate .10 x rep 1
## Archived canonical: study2_240_v5_partial.csv + psi_s2_240_results.csv
## ------------------------------------------------------------
cat('\n== PART B: Study 2 subset (240 items) ==\n')
DATA_DIR <- 'C:/Users/zhaod/OneDrive/Desktop/temp/20261223_pi_tau/mirtverse/data'
ok_data <- tryCatch({ data('hexaco_items', package = 'mirtverse'); data('hexaco_real', package = 'mirtverse'); data('hexaco_llm', package = 'mirtverse'); TRUE },
  error = function(e) FALSE)
if (!ok_data) {
  load(file.path(DATA_DIR, 'hexaco_items.rda')); load(file.path(DATA_DIR, 'hexaco_real.rda')); load(file.path(DATA_DIR, 'hexaco_llm.rda'))
  cat('data loaded from', DATA_DIR, '(mirtverse package not installed — install it for CRAN-compliant data access)\n')
}
ids <- hexaco_items$item
revmap <- setNames(hexaco_items$reverse, hexaco_items$item)
rc <- function(X) { out <- X; for (cn in colnames(out)) if (isTRUE(revmap[[cn]])) out[, cn] <- 8 - out[, cn]; out }
us <- hexaco_real$country == 'United States'
hum1 <- rc(hexaco_real[us, ids]); hum0 <- hum1 - 1
llm1 <- list(
  llm_gemma = rc(hexaco_llm[hexaco_llm$model == 'Gemma 4 26B' & hexaco_llm$country == 'United States', ids]),
  llm_gptoss = rc(hexaco_llm[hexaco_llm$model == 'GPT-OSS-120B' & hexaco_llm$country == 'United States', ids]),
  llm_qwen38 = rc(hexaco_llm[hexaco_llm$model == 'Qwen 3.8 27B' & hexaco_llm$country == 'United States', ids]),
  llm_qwen35 = rc(hexaco_llm[hexaco_llm$model == 'Qwen 3.5 122B' & hexaco_llm$country == 'United States', ids]))
llm0 <- lapply(llm1, function(X) X - 1)
okr <- complete.cases(hum0)
hum0 <- as.matrix(hum0[okr, ]); hum1 <- as.matrix(hum1[okr, ])
llm0 <- lapply(llm0, as.matrix); llm1 <- lapply(llm1, as.matrix)

set.seed(9999)
ridx <- sort(sample(1:nrow(hum0), 500))
refd0 <- hum0[ridx, ]; refd1 <- hum1[ridx, ]
cb2 <- calibrate_reference(refd0, refd1, ncat = 7)
thr2 <- cb2$thr; items2ref <- cb2$items

s2_patterns <- if (FULL) c('llm_gemma', 'llm_gptoss', 'llm_qwen38', 'llm_qwen35',
                           'random', 'straightline', 'none') else c('llm_gemma', 'none')
s2_rates    <- if (FULL) c(.10, .20, .30) else c(.10)
s2_reps     <- if (FULL) 10 else 1

d2 <- read.csv(file.path(RESULT_DIR, 'study2_240_v5_partial.csv'), stringsAsFactors = FALSE)
d2 <- d2[!duplicated(d2$key, fromLast = TRUE), ]
psi2 <- read.csv(file.path(RESULT_DIR, 'psi_s2_240_results.csv'), stringsAsFactors = FALSE)

s2_out <- list(); k <- 0
for (p_ in s2_patterns) for (r_ in s2_rates) for (rep_ in 1:s2_reps) {
  bs <- match(r_, c(.10, .20, .30)) * 100000 + rep_ * 100
  set.seed(bs); bidx <- sort(sample(1:nrow(hum0), 500))
  b0 <- hum0[bidx, ]; b1 <- hum1[bidx, ]
  if (p_ == 'none') { truth <- rep(0, 500); c0 <- b0; c1 <- b1 }
  else {
    set.seed(bs + 1)
    ierIdx <- sort(sample(1:500, round(r_ * 500)))
    truth <- rep(0, 500); truth[ierIdx] <- 1
    c0 <- b0; c1 <- b1
    if (p_ %in% c('random', 'straightline')) {
      set.seed(bs + match(p_, c('llm_gemma','llm_gptoss','llm_qwen38','llm_qwen35','random','straightline','none')) * 7)
      for (i in ierIdx) {
        if (p_ == 'random') c0[i, ] <- sample(0:6, ncol(c0), replace = TRUE) else c0[i, ] <- sample(0:6, 1)
        c1[i, ] <- c0[i, ] + 1
      }
    } else {
      set.seed(bs + match(p_, c('llm_gemma','llm_gptoss','llm_qwen38','llm_qwen35','random','straightline','none')) * 7)
      ai_rows <- sample(1:nrow(llm0[[p_]]), length(ierIdx), replace = FALSE)
      for (kk in seq_along(ierIdx)) {
        c0[ierIdx[kk], ] <- llm0[[p_]][ai_rows[kk], ]; c1[ierIdx[kk], ] <- llm1[[p_]][ai_rows[kk], ]
      }
    }
  }
  bt <- battery(as.data.frame(c0), as.data.frame(c1), thr2, ncat = 7)
  for (mn in methods) {
    m <- metrics(bt$flags[[mn]], truth)
    f1v <- m['f1']; if (is.na(f1v) && !is.na(m['specificity'])) f1v <- 0
    k <- k + 1
    s2_out[[k]] <- data.frame(pattern = p_, rate = r_, rep = rep_, method = mn,
      f1_new = f1v, flagRate_new = mean(bt$flags[[mn]]))
  }
  # end-to-end + Psi degradation for this cell (fixed reference calibration)
  e2 <- e2e_cell(bt, c0, truth, classic5, items2ref)
  ac <- alpha_fun(c0)
  thc <- mean(sapply(seq_len(nrow(c0)), function(i) tryCatch(theta_mle(c0[i, ], items2ref), error = function(e) NA)), na.rm = TRUE)
  a0 <- alpha_fun(b0); th0 <- mean(sapply(seq_len(nrow(b0)), function(i) tryCatch(theta_mle(b0[i, ], items2ref), error = function(e) NA)), na.rm = TRUE)
  idx0 <- k - (length(methods) - 1)
  for (kk2 in idx0:k) {
    s2_out[[kk2]]$alpha_unsc <- ac; s2_out[[kk2]]$mtheta_unsc <- thc
    s2_out[[kk2]]$alpha_0 <- a0; s2_out[[kk2]]$mtheta_0 <- th0
    s2_out[[kk2]]$d_alpha_unsc <- ac - a0; s2_out[[kk2]]$d_mtheta_unsc <- thc - th0
  }
}
s2res <- do.call(rbind, s2_out)
s2res$f1_new[is.na(s2res$f1_new)] <- 0
s2cmp <- merge(s2res, d2[, c('pattern', 'rate', 'rep', 'method', 'f1')],
  by = c('pattern', 'rate', 'rep', 'method'))
names(s2cmp)[ncol(s2cmp)] <- 'f1_arch'
s2cmp$dF1 <- abs(s2cmp$f1_new - s2cmp$f1_arch)
cat(sprintf('PART B: %d compared rows | max |dF1| = %.6f\n', nrow(s2cmp), max(s2cmp$dF1)))

# Psi consistency (unscreened degradation vs archived psi_s2_240_results)
psi_cmp <- merge(s2res[!is.na(s2res$d_mtheta_unsc), ],
  psi2[, c('pattern', 'rate', 'rep', 'd_alpha', 'd_mtheta')],
  by.x = c('pattern', 'rate', 'rep'), by.y = c('pattern', 'rate', 'rep'))
psi_cmp$dA <- abs(psi_cmp$d_alpha_unsc - psi_cmp$d_alpha)
psi_cmp$dM <- abs(psi_cmp$d_mtheta_unsc - psi_cmp$d_mtheta)
cat(sprintf('PART B Psi: %d compared cells | max |d_alpha| = %.6f | max |d_mtheta| = %.6f\n',
  nrow(psi_cmp), max(psi_cmp$dA), max(psi_cmp$dM)))

## ------------------------------------------------------------
## PART C — consistency verdict
## ------------------------------------------------------------
cat('\n================ CONSISTENCY VERDICT ================\n')
cat(sprintf('Study 1   : max |dF1| = %.6f over %d rows\n', max(s1cmp$dF1), nrow(s1cmp)))
cat(sprintf('Study 2   : max |dF1| = %.6f over %d rows\n', max(s2cmp$dF1), nrow(s2cmp)))
cat(sprintf('Study 2 Ψ : max |dα| = %.6f, max |dθ̂| = %.6f over %d cells\n',
  max(psi_cmp$dA), max(psi_cmp$dM), nrow(psi_cmp)))
ok <- max(s1cmp$dF1) < 1e-10 && max(s2cmp$dF1) < 1e-10 && max(psi_cmp$dA) < 1e-10 && max(psi_cmp$dM) < 1e-10
cat(if (ok) 'VERDICT: CONSISTENT — the pistar package reproduces the archived paper results (max |d| < 1e-10).\n'
  else 'VERDICT: INCONSISTENT — investigate.\n')
