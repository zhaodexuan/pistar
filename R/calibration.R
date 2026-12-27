# calibration.R — reference-sample threshold calibration

#' Calibrate thresholds and items on a clean reference sample
#'
#' Computes the 13 index thresholds at the nominal percentiles on a clean
#' reference sample (5th percentile lower tail for lz_std, lz_cv, U3poly,
#' Gnormed, MAPdev, VR, ent_ratio, IRV, psychsyn; 95th percentile upper tail
#' for lz_high, twin; 95th percentile for MD; 99th percentile for LS), and
#' returns the reference item fits for fixed-reference scoring.
#' @param data0 Clean reference responses, 0-based matrix/data frame.
#' @param data1 Clean reference responses, 1-based (for MD/LS/IRV/psychsyn).
#' @param ncat Integer number of categories for the PerFit indices.
#' @return A list with \code{thr} (named threshold list) and \code{items}
#'   (per-item fits for fixed-reference scoring).
#' @export
calibrate_reference <- function(data0, data1, ncat) {
  data0 <- as.matrix(data0); data1 <- as.matrix(data1)
  n <- nrow(data0)
  items <- tryCatch(grm_fit_items(data0), error = function(e) NULL)
  th <- sapply(seq_len(n), function(i) tryCatch(theta_mle(data0[i, ], items), error = function(e) NA))
  lz <- sapply(seq_len(n), function(i) if (is.na(th[i])) NA else tryCatch(calc_lz(data0[i, ], items, th[i]), error = function(e) NA))
  Er <- if (is.null(items)) matrix(NA, n, ncol(data0)) else t(sapply(seq_len(n), function(i) if (is.na(th[i])) rep(NA, ncol(data0)) else item_E(th[i], items)))
  u3 <- tryCatch(PerFit::U3poly(as.data.frame(data0), Ncat = ncat, IRT.PModel = 'GRM', Ability.PModel = 'EAP')$PFscores[, 1], error = function(e) rep(NA, n))
  gn <- tryCatch(PerFit::Gnormed.poly(as.data.frame(data0), Ncat = ncat, IRT.PModel = 'GRM', Ability.PModel = 'EAP')$PFscores[, 1], error = function(e) rep(NA, n))
  md <- tryCatch(mahalanobis(as.data.frame(data1), colMeans(data1), cov(data1) + diag(1e-6, ncol(data1))), error = function(e) rep(NA, n))
  ls <- apply(data1, 1, longstring)
  iv <- apply(data1, 1, function(r) stats::sd(r, na.rm = TRUE))
  ps <- tryCatch({ q <- careless::psychsyn(as.data.frame(data1), critval = 0.50); if (is.data.frame(q)) q[[1]] else as.numeric(q) }, error = function(e) rep(NA, n))
  tw <- twin_fun(data1)
  ent <- sapply(seq_len(n), function(i) if (is.na(th[i])) NA else tryCatch(ent_ratio(data0[i, ], items, th[i]), error = function(e) NA))
  vr <- sapply(seq_len(n), function(i) if (is.na(Er[i, 1])) NA else tryCatch(vr_fun(data0[i, ], Er[i, ]), error = function(e) NA))
  mdd <- sapply(seq_len(n), function(i) if (is.na(Er[i, 1])) NA else tryCatch(mapdev_fun(data0[i, ], Er[i, ]), error = function(e) NA))
  lzcv <- calc_lzcv(data0)
  list(thr = list(lz = quantile(lz, .05, na.rm = TRUE), lz_high = quantile(lz, .95, na.rm = TRUE),
    lzcv = quantile(lzcv, .05, na.rm = TRUE), u3 = quantile(u3, .05, na.rm = TRUE),
    gnormed = quantile(gn, .05, na.rm = TRUE), md = quantile(md, .95, na.rm = TRUE),
    ls = quantile(ls, .99, na.rm = TRUE), irv = quantile(iv, .05, na.rm = TRUE),
    psychsyn = quantile(ps, .05, na.rm = TRUE), ent = quantile(ent, .05, na.rm = TRUE),
    vr = quantile(vr, .05, na.rm = TRUE), mapdev = quantile(mdd, .05, na.rm = TRUE),
    twin = quantile(tw, .95, na.rm = TRUE)), items = items)
}
