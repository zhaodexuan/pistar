# =====================================================================
# pistar_v5_core.R — shared engine for the v5 revision runs
# Extracts the verbatim Part-1 functions from pistar_analysis.R, then adds:
#   (a) twin_fun patched for constant response vectors (correlation is
#       undefined there; identical constant vectors count as perfect
#       similarity, otherwise 0);
#   (b) battery_v5 returning per-person SCORE VECTORS (for AUC and
#       matched-flag-rate F1) as well as flags and MLE thetas;
#   (c) extras_cell(): per-index AUC (oriented to the a-priori flag
#       direction) and F1 at clean-flag-rate budgets {.05, .10, .20};
#   (d) e2e_cell(): END-TO-END workflow Psi — apply deletion rules
#       (any-of-13; classic-5) to the contaminated sample, recompute
#       alpha and mean-theta on survivors, benchmark against the clean
#       sample's Psi (from the psi_*_results.csv files);
#   (e) alpha_fun and a sum-score location check helper.
# Runner scripts (pistar_v5_s1.R, pistar_v5_s2.R, pistar_s2_240_param.R)
# source this file and drive their own calibration + grids.
# Detection rows reproduce v4 exactly except twin_high (patched).
# =====================================================================

## ---- setup ----
.libPaths(c('C:/Users/zhaod/AppData/Local/R/win-library/4.6', 'C:/Program Files/R/R-4.6.1/library', 'C:/Users/zhaod/AppData/Local/R/win-library/4.3'))
suppressPackageStartupMessages(library(ltm))
suppressPackageStartupMessages(library(PerFit))
suppressPackageStartupMessages(library(careless))
BASE <- 'C:/Users/zhaod/OneDrive/Desktop/temp/20261223_pi_tau'
dir.create(file.path(BASE, 'pistar', 'results'), recursive = TRUE, showWarnings = FALSE)
setwd(file.path(BASE, 'pistar', 'results'))
V5_METHODS <- c('lz_std', 'lz_high', 'lz_cv', 'u3poly', 'gnormedpg', 'md', 'ls', 'irv', 'psychsyn', 'ent_low', 'vr_low', 'mapdev_low', 'twin_high')
V5_DIR_UP <- c(lz_std = FALSE, lz_high = TRUE, lz_cv = FALSE, u3poly = FALSE, gnormedpg = FALSE, md = TRUE, ls = TRUE, irv = FALSE, psychsyn = FALSE, ent_low = FALSE, vr_low = FALSE, mapdev_low = FALSE, twin_high = TRUE)

## ---- verbatim Part-1 functions from pistar_analysis.R (v4) ----
.v4 <- readLines(file.path(BASE, 'pistar', 'pistar_analysis.R'), warn = FALSE)
.s <- grep('^## ---------------- Part 1', .v4); .e <- grep('^## ---------------- Part 2', .v4)
eval(parse(text = paste(.v4[(.s):(.e - 1)], collapse = '\n')))

## ---- overrides ----
twin_fun <- function(X) {
  X <- as.matrix(X)
  R <- suppressWarnings(cor(t(X))); diag(R) <- 0
  tw <- apply(abs(R), 1, max, na.rm = TRUE)
  tw[tw < 0] <- 0   # all-NA rows (constant vectors) -> 0
  vals <- do.call(paste, c(as.data.frame(X), sep = '|'))
  cnst <- apply(X, 1, function(r) length(unique(r)) == 1)
  if (any(cnst)) for (i in which(cnst)) tw[i] <- if (sum(vals == vals[i]) > 1) 1 else tw[i]
  tw
}
alpha_fun <- function(X) { Xc <- cov(X); k <- ncol(X)
  if (k < 2) return(NA_real_); tv <- sum(Xc); if (tv <= 0) return(NA_real_)
  (k / (k - 1)) * (1 - sum(diag(Xc)) / tv) }

battery_v5 <- function(data0, data1, thr, ncat) {
  data0 <- as.matrix(data0); data1 <- as.matrix(data1)
  n <- nrow(data0)
  items <- tryCatch(grm_fit_items(data0), error = function(e) NULL)
  thetas <- if (is.null(items)) rep(NA, n) else sapply(seq_len(n), function(i) tryCatch(theta_mle(data0[i, ], items), error = function(e) NA))
  lz <- sapply(seq_len(n), function(i) if (is.na(thetas[i])) NA else tryCatch(calc_lz(data0[i, ], items, thetas[i]), error = function(e) NA))
  Er <- if (is.null(items)) matrix(NA, n, ncol(data0)) else t(sapply(seq_len(n), function(i) if (is.na(thetas[i])) rep(NA, ncol(data0)) else item_E(thetas[i], items)))
  u3 <- tryCatch(PerFit::U3poly(as.data.frame(data0), Ncat = ncat, IRT.PModel = 'GRM', Ability.PModel = 'EAP')$PFscores[, 1], error = function(e) rep(NA, n))
  gn <- tryCatch(PerFit::Gnormed.poly(as.data.frame(data0), Ncat = ncat, IRT.PModel = 'GRM', Ability.PModel = 'EAP')$PFscores[, 1], error = function(e) rep(NA, n))
  md <- tryCatch(mahalanobis(as.data.frame(data1), colMeans(data1), cov(data1) + diag(1e-6, ncol(data1))), error = function(e) rep(NA, n))
  ls <- apply(data1, 1, longstring)
  iv <- apply(data1, 1, function(r) stats::sd(r, na.rm = TRUE))
  ps <- tryCatch({ q <- careless::psychsyn(as.data.frame(data1), critval = 0.50); if (is.data.frame(q)) q[[1]] else as.numeric(q) }, error = function(e) rep(NA, n))
  tw <- twin_fun(data1)
  lzcv <- if (is.null(items)) rep(NA_real_, n) else tryCatch(calc_lzcv(data0), error = function(e) rep(NA_real_, n))
  ent <- sapply(seq_len(n), function(i) if (is.na(thetas[i])) NA else tryCatch(ent_ratio(data0[i, ], items, thetas[i]), error = function(e) NA))
  vr <- sapply(seq_len(n), function(i) if (is.na(Er[i, 1])) NA else tryCatch(vr_fun(data0[i, ], Er[i, ]), error = function(e) NA))
  mdd <- sapply(seq_len(n), function(i) if (is.na(Er[i, 1])) NA else tryCatch(mapdev_fun(data0[i, ], Er[i, ]), error = function(e) NA))
  scores <- list(lz_std = lz, lz_high = lz, lz_cv = lzcv, u3poly = u3, gnormedpg = gn, md = md, ls = ls, irv = iv, psychsyn = ps, ent_low = ent, vr_low = vr, mapdev_low = mdd, twin_high = tw)
  f <- list()
  f$lz_std <- as.numeric(!is.na(lz) & lz < thr$lz)
  f$lz_high <- as.numeric(!is.na(lz) & lz > thr$lz_high)
  f$lz_cv <- ifelse(is.na(lzcv), NA_real_, as.numeric(lzcv < thr$lzcv))
  f$u3poly <- as.numeric(!is.na(u3) & u3 < thr$u3)
  f$gnormedpg <- as.numeric(!is.na(gn) & gn < thr$gnormed)
  f$md <- as.numeric(!is.na(md) & md > thr$md)
  f$ls <- as.numeric(!is.na(ls) & ls > thr$ls)
  f$irv <- as.numeric(!is.na(iv) & iv < thr$irv)
  f$psychsyn <- ifelse(is.na(ps), NA_real_, as.numeric(ps < thr$psychsyn))
  f$ent_low <- ifelse(is.na(ent), NA_real_, as.numeric(ent < thr$ent))
  f$vr_low <- ifelse(is.na(vr), NA_real_, as.numeric(vr < thr$vr))
  f$mapdev_low <- ifelse(is.na(mdd), NA_real_, as.numeric(mdd < thr$mapdev))
  f$twin_high <- as.numeric(!is.na(tw) & tw > thr$twin)
  list(flags = f, scores = scores, thetas = thetas, n = n)
}

## per-index AUC (oriented to the a-priori flag direction) + F1 at clean-budget b
extras_cell <- function(bt, truth) {
  do.call(rbind, lapply(V5_METHODS, function(mn) {
    s <- bt$scores[[mn]]; ok <- !is.na(s)
    t_ <- truth[ok]; s_ <- s[ok]
    n1 <- sum(t_ == 1); n0 <- sum(t_ == 0)
    auc <- NA_real_
    if (n1 > 0 && n0 > 0) {
      auc <- (sum(rank(s_)[t_ == 1]) - n1 * (n1 + 1) / 2) / (n0 * n1)
      if (!isTRUE(V5_DIR_UP[[mn]])) auc <- 1 - auc
    }
    f1b <- vapply(c(.05, .10, .20), function(b) {
      if (n1 == 0 || n0 == 0) return(NA_real_)
      up <- isTRUE(V5_DIR_UP[[mn]])
      th_ <- if (up) quantile(s_[t_ == 0], 1 - b, na.rm = TRUE) else quantile(s_[t_ == 0], b, na.rm = TRUE)
      pred <- as.numeric(if (up) s_ > th_ else s_ < th_)
      tp <- sum(pred == 1 & t_ == 1); fp <- sum(pred == 1 & t_ == 0)
      sens <- if (n1 > 0) tp / n1 else NA
      prec <- if (tp + fp > 0) tp / (tp + fp) else NA
      if (!is.na(prec) && !is.na(sens) && prec + sens > 0) 2 * prec * sens / (prec + sens) else 0
    }, numeric(1))
    data.frame(method = mn, auc = auc, f1_05 = f1b[1], f1_10 = f1b[2], f1_20 = f1b[3], stringsAsFactors = FALSE)
  }))
}

## end-to-end workflow Psi: deletion rules applied to the contaminated sample;
## survivor locations are scored under the FIXED REFERENCE calibration
## (the deployed-workflow convention), not the contaminated-sample fit
e2e_cell <- function(bt, data0, truth, classic, items_ref) {
  F <- as.data.frame(bt$flags)
  rules <- list(any13 = rowSums(F, na.rm = TRUE) > 0,
                classic5 = rowSums(F[, intersect(classic, names(F)), drop = FALSE], na.rm = TRUE) > 0)
  do.call(rbind, lapply(names(rules), function(rn) {
    keep <- !rules[[rn]]
    del_rate <- mean(rules[[rn]], na.rm = TRUE)
    resid_cont <- if (sum(keep) > 0) mean(truth[keep] == 1) else NA
    human_loss <- if (sum(truth == 0) > 0) mean(truth == 0 & rules[[rn]], na.rm = TRUE) else NA
    alpha_s <- if (sum(keep) >= ncol(data0) + 2) alpha_fun(data0[keep, , drop = FALSE]) else NA
    ki <- which(keep)
    theta_s <- if (length(ki) > 0) mean(sapply(ki, function(i) tryCatch(theta_mle(data0[i, ], items_ref), error = function(e) NA)), na.rm = TRUE) else NA
    data.frame(rule = rn, del_rate = del_rate, resid_contam = resid_cont,
               human_loss = human_loss, alpha_surv = alpha_s, mtheta_surv = theta_s,
               stringsAsFactors = FALSE)
  }))
}

## calibrations
calib_s1 <- function() {
  ref1 <- dgp(500, 20, 5, seed = 999)
  items1 <- grm_fit_items(ref1$X)
  th1 <- sapply(seq_len(500), function(i) theta_mle(ref1$X[i, ], items1))
  lz1 <- sapply(seq_len(500), function(i) calc_lz(ref1$X[i, ], items1, th1[i]))
  Er1 <- t(sapply(seq_len(500), function(i) item_E(th1[i], items1)))
  u3 <- tryCatch(PerFit::U3poly(as.data.frame(ref1$X), Ncat = 5, IRT.PModel = 'GRM', Ability.PModel = 'EAP')$PFscores[, 1], error = function(e) rep(NA, 500))
  gn <- tryCatch(PerFit::Gnormed.poly(as.data.frame(ref1$X), Ncat = 5, IRT.PModel = 'GRM', Ability.PModel = 'EAP')$PFscores[, 1], error = function(e) rep(NA, 500))
  md <- tryCatch(mahalanobis(as.data.frame(ref1$X + 1), colMeans(ref1$X + 1), cov(ref1$X + 1) + diag(1e-6, 20)), error = function(e) rep(NA, 500))
  ls <- apply(ref1$X + 1, 1, longstring)
  iv <- apply(ref1$X + 1, 1, function(r) stats::sd(r, na.rm = TRUE))
  ps <- tryCatch({ q <- careless::psychsyn(as.data.frame(ref1$X + 1), critval = 0.50); if (is.data.frame(q)) q[[1]] else as.numeric(q) }, error = function(e) rep(NA, 500))
  tw <- twin_fun(ref1$X + 1)
  ent <- sapply(seq_len(500), function(i) if (is.na(th1[i])) NA else ent_ratio(ref1$X[i, ], items1, th1[i]))
  vr <- sapply(seq_len(500), function(i) vr_fun(ref1$X[i, ], Er1[i, ]))
  mdd <- sapply(seq_len(500), function(i) mapdev_fun(ref1$X[i, ], Er1[i, ]))
  lzcv <- calc_lzcv(ref1$X)
  list(thr = list(lz = quantile(lz1, .05, na.rm = TRUE), lz_high = quantile(lz1, .95, na.rm = TRUE),
    lzcv = quantile(lzcv, .05, na.rm = TRUE), u3 = quantile(u3, .05, na.rm = TRUE), gnormed = quantile(gn, .05, na.rm = TRUE),
    md = quantile(md, .95, na.rm = TRUE), ls = quantile(ls, .99, na.rm = TRUE), irv = quantile(iv, .05, na.rm = TRUE),
    psychsyn = quantile(ps, .05, na.rm = TRUE), ent = quantile(ent, .05, na.rm = TRUE), vr = quantile(vr, .05, na.rm = TRUE),
    mapdev = quantile(mdd, .05, na.rm = TRUE), twin = quantile(tw, .95, na.rm = TRUE)),
    items = items1)
}

calib_s2 <- function() {
  load(file.path(BASE, 'mirtverse', 'data', 'hexaco_items.rda'))
  load(file.path(BASE, 'mirtverse', 'data', 'hexaco_real.rda'))
  load(file.path(BASE, 'mirtverse', 'data', 'hexaco_llm.rda'))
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
  refd0 <- hum0[ridx, ]
  items2 <- grm_fit_items(refd0)
  th2 <- sapply(seq_len(500), function(i) theta_mle(refd0[i, ], items2))
  lz2 <- sapply(seq_len(500), function(i) calc_lz(refd0[i, ], items2, th2[i]))
  Er2 <- t(sapply(seq_len(500), function(i) item_E(th2[i], items2)))
  u3 <- tryCatch(PerFit::U3poly(as.data.frame(refd0), Ncat = 7, IRT.PModel = 'GRM', Ability.PModel = 'EAP')$PFscores[, 1], error = function(e) rep(NA, 500))
  gn <- tryCatch(PerFit::Gnormed.poly(as.data.frame(refd0), Ncat = 7, IRT.PModel = 'GRM', Ability.PModel = 'EAP')$PFscores[, 1], error = function(e) rep(NA, 500))
  md <- tryCatch(mahalanobis(as.data.frame(hum1[ridx, ]), colMeans(hum1[ridx, ]), cov(hum1[ridx, ]) + diag(1e-6, ncol(hum1))), error = function(e) rep(NA, 500))
  ls <- apply(hum1[ridx, ], 1, longstring)
  iv <- apply(hum1[ridx, ], 1, function(r) stats::sd(r, na.rm = TRUE))
  ps <- tryCatch({ q <- careless::psychsyn(as.data.frame(hum1[ridx, ]), critval = 0.50); if (is.data.frame(q)) q[[1]] else as.numeric(q) }, error = function(e) rep(NA, 500))
  tw <- twin_fun(hum1[ridx, ])
  ent <- sapply(seq_len(500), function(i) if (is.na(th2[i])) NA else ent_ratio(refd0[i, ], items2, th2[i]))
  vr <- sapply(seq_len(500), function(i) vr_fun(refd0[i, ], Er2[i, ]))
  mdd <- sapply(seq_len(500), function(i) mapdev_fun(refd0[i, ], Er2[i, ]))
  lzcv <- calc_lzcv(refd0)
  list(thr = list(lz = quantile(lz2, .05, na.rm = TRUE), lz_high = quantile(lz2, .95, na.rm = TRUE),
    lzcv = quantile(lzcv, .05, na.rm = TRUE), u3 = quantile(u3, .05, na.rm = TRUE), gnormed = quantile(gn, .05, na.rm = TRUE),
    md = quantile(md, .95, na.rm = TRUE), ls = quantile(ls, .99, na.rm = TRUE), irv = quantile(iv, .05, na.rm = TRUE),
    psychsyn = quantile(ps, .05, na.rm = TRUE), ent = quantile(ent, .05, na.rm = TRUE), vr = quantile(vr, .05, na.rm = TRUE),
    mapdev = quantile(mdd, .05, na.rm = TRUE), twin = quantile(tw, .95, na.rm = TRUE)),
    items = items2, hum0 = hum0, hum1 = hum1, llm0 = llm0, llm1 = llm1)
}

## cell writer (detection rows + extras + e2e)
v5_cell_out <- function(bt, truth, data0, pf, pfx, rows, r, done, key, extra_rows, e2e_rows, e2e_bench, classic) {
  if (!(key %in% done)) {
    for (mn in V5_METHODS) {
      m <- metrics(bt$flags[[mn]], truth)
      f1v <- m['f1']; if (is.na(f1v) && !is.na(m['specificity'])) f1v <- 0
      rows[[length(rows) + 1]] <<- data.frame(method = mn, sensitivity = m['sensitivity'], specificity = m['specificity'],
        f1 = f1v, flagRate = if (all(is.na(bt$flags[[mn]]))) NA else mean(bt$flags[[mn]], na.rm = TRUE))
    }
    ex <- extras_cell(bt, truth); ex$key <- key
    extra_rows <<- c(extra_rows, list(ex))
    e2 <- e2e_cell(bt, data0, truth, classic)
    if (!is.null(e2e_bench)) { e2$alpha_0 <- e2e_bench$alpha_0; e2$mtheta_0 <- e2e_bench$mtheta_0
      e2$d_alpha_e2e <- e2$alpha_surv - e2$alpha_0; e2$d_mtheta_e2e <- e2$mtheta_surv - e2$mtheta_0 }
    e2$key <- key
    e2e_rows <<- c(e2e_rows, list(e2))
  }
  list(rows = rows, extra_rows = extra_rows, e2e_rows = e2e_rows)
}
