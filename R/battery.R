# battery.R — detection metrics and the 13-index battery

#' Classification metrics from a flag vector
#'
#' @param pred Numeric/integer flag vector (1 = flagged; NA = not scorable,
#'   excluded from the denominators).
#' @param truth Numeric/integer truth vector (1 = contaminated).
#' @return Named vector: sensitivity, specificity, f1. The F1 convention: if
#'   sensitivity and specificity are defined, a cell with no true positives
#'   available scores F1 = 0; if neither is defined the value is NA.
#' @export
metrics <- function(pred, truth) {
  tp <- sum(pred == 1 & truth == 1, na.rm = TRUE); fp <- sum(pred == 1 & truth == 0, na.rm = TRUE)
  tn <- sum(pred == 0 & truth == 0, na.rm = TRUE); fn <- sum(pred == 0 & truth == 1, na.rm = TRUE)
  sens <- if (tp + fn > 0) tp / (tp + fn) else NA
  spec <- if (tn + fp > 0) tn / (tn + fp) else NA
  prec <- if (tp + fp > 0) tp / (tp + fp) else NA
  f1 <- if (!is.na(prec) && !is.na(sens) && prec + sens > 0) 2 * prec * sens / (prec + sens) else if (!is.na(sens) && !is.na(spec)) 0 else NA
  c(sensitivity = sens, specificity = spec, f1 = f1)
}

#' The 13-index detection battery
#'
#' Computes the full battery on one dataset: model-referenced indices
#' (lz lower/upper tail, cross-validated lz, U3poly, Gnormed.poly, mean
#' absolute deviation, variance ratio, entropy ratio), distribution-referenced
#' indices (Mahalanobis distance, within-person SD, longest string,
#' psychometric synonyms, between-respondent similarity), returning FLAGS
#' (thresholded at the calibrated percentiles in \code{thr}), per-person SCORE
#' vectors (for AUC and matched-budget F1), and MLE person locations.
#'
#' Flag directions are fixed a priori: lower tail for lz_std, lz_cv, U3poly,
#' Gnormed, MAPdev, VR, ent_ratio, IRV, psychsyn; upper tail for lz_high,
#' twin, MD.
#'
#' @param data0 Response matrix/data frame, 0-based categories.
#' @param data1 Response matrix/data frame, 1-based categories (for indices
#'   that are scale-invariant but computed on the coded scale).
#' @param thr Named list of calibrated thresholds with elements lz, lz_high,
#'   lzcv, u3, gnormed, md, ls, irv, psychsyn, ent, vr, mapdev, twin.
#' @param ncat Integer number of categories for the PerFit indices.
#' @return A list with \code{flags} (13 named flag vectors), \code{scores}
#'   (13 named score vectors), \code{thetas} (MLE locations), \code{n}.
#' @export
battery <- function(data0, data1, thr, ncat) {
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
