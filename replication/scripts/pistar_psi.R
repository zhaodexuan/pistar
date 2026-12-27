# =====================================================================
# pistar_psi.R — validity-functional (Psi) degradation curves
# Companion to pistar_analysis.R: SAME data construction (same seeds ->
# same cells), but instead of the detection battery it computes, per cell:
#   alpha_c / alpha_0 : Cronbach's alpha of contaminated / clean sample
#   mtheta_c / mtheta_0 : mean MLE theta under the CLEAN-REFERENCE
#       calibration (fixed-reference scoring; normative-use distortion)
#   d_alpha / d_mtheta : Psi degradation (contaminated minus clean)
# Output: psi_s1_partial/results/summary.csv, psi_s2_partial/results/summary.csv
# Deterministic; resume-capable; one row per cell (pattern x rate x rep).
# =====================================================================

## ---------------- Part 0: setup ----------------
.libPaths(c('C:/Users/zhaod/AppData/Local/R/win-library/4.6', 'C:/Program Files/R/R-4.6.1/library', 'C:/Users/zhaod/AppData/Local/R/win-library/4.3'))
suppressPackageStartupMessages(library(ltm))
suppressPackageStartupMessages(library(PerFit))
suppressPackageStartupMessages(library(careless))
BASE <- 'C:/Users/zhaod/OneDrive/Desktop/temp/20261223_pi_tau'
dir.create(file.path(BASE, 'pistar', 'results'), recursive = TRUE, showWarnings = FALSE)
setwd(file.path(BASE, 'pistar', 'results'))
t_start <- Sys.time()
cat('PSI START', format(t_start), '\n'); flush.console()

## ---------------- Part 1: functions (extracted from pistar_analysis.R) ----------------
txt <- readLines(file.path(BASE, 'pistar', 'pistar_analysis.R'), warn = FALSE)
start <- grep('^## ---------------- Part 1', txt)
end <- grep('^## ---------------- Part 2', txt)
eval(parse(text = paste(txt[(start):(end - 1)], collapse = '\n')))
cat('functions extracted:', length(ls()), 'objects\n'); flush.console()

alpha_fun <- function(X) { Xc <- cov(X); k <- ncol(X)
  if (k < 2) return(NA_real_); tv <- sum(Xc); if (tv <= 0) return(NA_real_)
  (k / (k - 1)) * (1 - sum(diag(Xc)) / tv) }
mean_theta <- function(X0, items) {
  th <- sapply(seq_len(nrow(X0)), function(i) tryCatch(theta_mle(X0[i, ], items), error = function(e) NA))
  mean(th, na.rm = TRUE) }

## ---------------- Part 2: STUDY 1 Psi ----------------
pats1 <- c('ai_coherent', 'ai_coherent_k15', 'ai_persona', 'ai_persona_k1', 'ai_blur', 'ai_mix', 'random', 'straightline')
rates <- c(0.10, 0.20, 0.30)
nRep1 <- 30; n1 <- 500; J1 <- 20; K1 <- 5
cat('== Study 1: reference scoring items ==\n'); flush.console()
ref1 <- dgp(500, J1, K1, seed = 999)
items1ref <- grm_fit_items(ref1$X)
cat('Study 1 reference ready\n'); flush.console()

pf <- 'psi_s1_partial.csv'
rows <- list(); r <- 0; done <- character(0)
if (file.exists(pf)) { pv <- read.csv(pf, stringsAsFactors = FALSE); if (nrow(pv) > 0) {
  rows <- lapply(seq_len(nrow(pv)), function(i) pv[i, , drop = FALSE]); r <- nrow(pv)
  done <- paste(pv$pattern, pv$rate, pv$rep, sep = '|'); cat('resume S1-psi:', r, 'rows\n') } }
clean_cache <- list()
for (pi_ in seq_along(pats1)) for (ri_ in seq_along(rates)) for (rep in 1:nRep1) {
  bs <- ri_ * 100000 + rep * 100
  dgp1 <- dgp(n1, J1, K1, seed = bs)
  set.seed(bs + 1)
  ierIdx <- sort(sample(1:n1, round(rates[ri_] * n1)))
  aiP2 <- array(0, dim = c(n1, J1, K1)); aiP15 <- array(0, dim = c(n1, J1, K1))
  for (k_ in seq_along(ierIdx)) for (j in 1:J1) {
    cum2 <- plogis(2 * dgp1$a[j] * (dgp1$theta[ierIdx[k_]] - dgp1$b[j, ]))
    aiP2[ierIdx[k_], j, ] <- cum2cat(cum2)
    cum15 <- plogis(1.5 * dgp1$a[j] * (dgp1$theta[ierIdx[k_]] - dgp1$b[j, ]))
    aiP15[ierIdx[k_], j, ] <- cum2cat(cum15)
  }
  Xc <- overwrite(dgp1$X, ierIdx, pats1[pi_], bs + pi_ * 7, K1, aiP2 = aiP2, aiP15 = aiP15, a = dgp1$a, b = dgp1$b)
  key <- paste(pats1[pi_], rates[ri_], rep, sep = '|')
  if (!(key %in% done)) {
    ck <- paste(rates[ri_], rep, sep = '|')
    if (is.null(clean_cache[[ck]])) clean_cache[[ck]] <- c(alpha_fun(dgp1$X), mean_theta(dgp1$X, items1ref))
    r <- r + 1
    rows[[r]] <- data.frame(pattern = pats1[pi_], rate = rates[ri_], rep = rep,
      alpha_c = alpha_fun(Xc), alpha_0 = clean_cache[[ck]][1],
      mtheta_c = mean_theta(Xc, items1ref), mtheta_0 = clean_cache[[ck]][2])
    rows[[r]]$d_alpha <- rows[[r]]$alpha_c - rows[[r]]$alpha_0
    rows[[r]]$d_mtheta <- rows[[r]]$mtheta_c - rows[[r]]$mtheta_0
  }
  write.csv(do.call(rbind, rows), pf, row.names = FALSE)
  if (pi_ == length(pats1) && ri_ == length(rates)) cat('S1-psi:', pi_, pats1[pi_], 'rate', ri_, 'rep', rep, '|', format(Sys.time()), '\n'); flush.console()
}
psires <- do.call(rbind, rows)
write.csv(psires, 'psi_s1_results.csv', row.names = FALSE)
psiagg <- aggregate(cbind(alpha_c, alpha_0, d_alpha, mtheta_c, mtheta_0, d_mtheta) ~ pattern + rate, data = psires, FUN = mean)
write.csv(psiagg, 'psi_s1_summary.csv', row.names = FALSE)
cat('S1-psi rows:', nrow(psires), '| done', format(Sys.time()), '| elapsed', round(as.numeric(difftime(Sys.time(), t_start, units = 'mins')), 1), 'min\n'); flush.console()

## ---------------- Part 3: STUDY 2 (40-item) Psi ----------------
load(file.path(BASE, 'mirtverse', 'data', 'hexaco_items.rda'))
load(file.path(BASE, 'mirtverse', 'data', 'hexaco_real.rda'))
load(file.path(BASE, 'mirtverse', 'data', 'hexaco_llm.rda'))
ids <- hexaco_items$item[seq(1, 240, by = 6)]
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
refd0 <- hum0[ridx, ]
items2ref <- grm_fit_items(refd0)
cat('Study 2 reference ready\n'); flush.console()

pats2 <- c('llm_gemma', 'llm_gptoss', 'llm_qwen38', 'llm_qwen35', 'random', 'straightline', 'none')
rates2 <- c(0.10, 0.20, 0.30); nRep2 <- 10; n2 <- 500
pf <- 'psi_s2_partial.csv'
rows <- list(); r <- 0; done <- character(0)
if (file.exists(pf)) { pv <- read.csv(pf, stringsAsFactors = FALSE); if (nrow(pv) > 0) {
  rows <- lapply(seq_len(nrow(pv)), function(i) pv[i, , drop = FALSE]); r <- nrow(pv)
  done <- paste(pv$pattern, pv$rate, pv$rep, sep = '|'); cat('resume S2-psi:', r, 'rows\n') } }
clean_cache <- list()
for (pi_ in seq_along(pats2)) for (ri_ in seq_along(rates2)) for (rep in 1:nRep2) {
  bs <- ri_ * 100000 + rep * 100
  set.seed(bs); bidx <- sort(sample(1:nrow(hum0), n2))
  b0 <- hum0[bidx, ]
  if (pats2[pi_] == 'none') { c0 <- b0 }
  else {
    set.seed(bs + 1); ierIdx <- sort(sample(1:n2, round(rates2[ri_] * n2)))
    c0 <- b0
    if (pats2[pi_] %in% c('random', 'straightline')) {
      set.seed(bs + pi_ * 7)
      for (i in ierIdx) { if (pats2[pi_] == 'random') c0[i, ] <- sample(0:6, ncol(c0), replace = TRUE) else c0[i, ] <- sample(0:6, 1) }
    } else {
      set.seed(bs + pi_ * 7); ai_rows <- sample(1:nrow(llm0[[pats2[pi_]]]), length(ierIdx), replace = FALSE)
      for (k in seq_along(ierIdx)) { c0[ierIdx[k], ] <- llm0[[pats2[pi_]]][ai_rows[k], ] }
    }
  }
  key <- paste(pats2[pi_], rates2[ri_], rep, sep = '|')
  if (!(key %in% done)) {
    ck <- paste(rates2[ri_], rep, sep = '|')
    if (is.null(clean_cache[[ck]])) clean_cache[[ck]] <- c(alpha_fun(b0), mean_theta(b0, items2ref))
    r <- r + 1
    rows[[r]] <- data.frame(pattern = pats2[pi_], rate = rates2[ri_], rep = rep,
      alpha_c = alpha_fun(c0), alpha_0 = clean_cache[[ck]][1],
      mtheta_c = mean_theta(c0, items2ref), mtheta_0 = clean_cache[[ck]][2])
    rows[[r]]$d_alpha <- rows[[r]]$alpha_c - rows[[r]]$alpha_0
    rows[[r]]$d_mtheta <- rows[[r]]$mtheta_c - rows[[r]]$mtheta_0
  }
  write.csv(do.call(rbind, rows), pf, row.names = FALSE)
  if (pi_ == length(pats2) && ri_ == length(rates2)) cat('S2-psi:', pi_, pats2[pi_], 'rate', ri_, 'rep', rep, '|', format(Sys.time()), '\n'); flush.console()
}
psires <- do.call(rbind, rows)
write.csv(psires, 'psi_s2_results.csv', row.names = FALSE)
psiagg <- aggregate(cbind(alpha_c, alpha_0, d_alpha, mtheta_c, mtheta_0, d_mtheta) ~ pattern + rate, data = psires, FUN = mean)
write.csv(psiagg, 'psi_s2_summary.csv', row.names = FALSE)
cat('S2-psi rows:', nrow(psires), '\n'); flush.console()
cat('\n--- S2 psi key reading (mean d_alpha / d_mtheta by pattern x rate) ---\n')
print(round(psiagg[, c('pattern', 'rate', 'd_alpha', 'd_mtheta')], 4))
cat('\nPSI END', format(Sys.time()), '| elapsed:', round(as.numeric(difftime(Sys.time(), t_start, units = 'mins')), 1), 'min\n')
