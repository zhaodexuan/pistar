# audit.R — threshold-free discrimination and end-to-end workflow analysis

.flag_direction <- c(lz_std = FALSE, lz_high = TRUE, lz_cv = FALSE, u3poly = FALSE,
  gnormedpg = FALSE, md = TRUE, ls = TRUE, irv = FALSE, psychsyn = FALSE,
  ent_low = FALSE, vr_low = FALSE, mapdev_low = FALSE, twin_high = TRUE)

#' Threshold-free discrimination and matched-budget F1
#'
#' For every index: the oriented AUC (probability that a contaminated
#' respondent's score falls in the flag direction relative to a clean one) and
#' F1 when the flag threshold is set so that the CLEAN flag rate equals a
#' budget b in \code{budgets}. Threshold-free diagnostics are immune to
#' flag-budget differences across indices and to calibration-transfer
#' failures at long scale lengths.
#' @param bt A battery result (from \code{\link{battery}}).
#' @param truth Truth vector (1 = contaminated).
#' @param budgets Numeric vector of clean flag-rate budgets.
#' @return Data frame: method, auc, f1_<b> columns.
#' @export
extras_cell <- function(bt, truth, budgets = c(.05, .10, .20)) {
  do.call(rbind, lapply(names(bt$flags), function(mn) {
    s <- bt$scores[[mn]]; ok <- !is.na(s)
    t_ <- truth[ok]; s_ <- s[ok]
    n1 <- sum(t_ == 1); n0 <- sum(t_ == 0)
    auc <- NA_real_
    if (n1 > 0 && n0 > 0) {
      auc <- (sum(rank(s_)[t_ == 1]) - n1 * (n1 + 1) / 2) / (n0 * n1)
      if (!isTRUE(.flag_direction[[mn]])) auc <- 1 - auc
    }
    f1b <- vapply(budgets, function(b) {
      if (n1 == 0 || n0 == 0) return(NA_real_)
      up <- isTRUE(.flag_direction[[mn]])
      th_ <- if (up) quantile(s_[t_ == 0], 1 - b, na.rm = TRUE) else quantile(s_[t_ == 0], b, na.rm = TRUE)
      pred <- as.numeric(if (up) s_ > th_ else s_ < th_)
      tp <- sum(pred == 1 & t_ == 1); fp <- sum(pred == 1 & t_ == 0)
      sens <- if (n1 > 0) tp / n1 else NA
      prec <- if (tp + fp > 0) tp / (tp + fp) else NA
      if (!is.na(prec) && !is.na(sens) && prec + sens > 0) 2 * prec * sens / (prec + sens) else 0
    }, numeric(1))
    data.frame(method = mn, auc = auc,
      f1_05 = f1b[1], f1_10 = f1b[2], f1_20 = f1b[3], stringsAsFactors = FALSE)
  }))
}

#' End-to-end screening-workflow analysis
#'
#' Applies deletion rules to the contaminated dataset, recomputes Cronbach's
#' alpha on the survivors, and rescores survivor locations under the FIXED
#' REFERENCE calibration (the deployed-workflow convention). Benchmarks:
#' compare \code{mtheta_surv} against the clean sample's mean location scored
#' under the same reference calibration.
#' @param bt A battery result (from \code{\link{battery}}), computed on the
#'   contaminated data.
#' @param data0 Contaminated response matrix (0-based).
#' @param truth Truth vector (1 = contaminated).
#' @param classic Character vector of the conventional indices forming the
#'   classic deletion rule (default: lz_std, ls, irv, md, psychsyn).
#' @param items_ref Reference-calibration item list (from
#'   \code{\link{calibrate_reference}}).
#' @return Data frame with one row per rule: del_rate, resid_contam
#'   (contaminated share among survivors), human_loss (share of true-clean
#'   respondents deleted), alpha_surv, mtheta_surv.
#' @export
e2e_cell <- function(bt, data0, truth, classic = c('lz_std', 'ls', 'irv', 'md', 'psychsyn'), items_ref) {
  data0 <- as.matrix(data0)
  F_ <- as.data.frame(bt$flags)
  rules <- list(any13 = rowSums(F_, na.rm = TRUE) > 0,
                classic5 = rowSums(F_[, intersect(classic, names(F_)), drop = FALSE], na.rm = TRUE) > 0)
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
