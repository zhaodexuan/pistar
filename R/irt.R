# irt.R — IRT path: per-item observed-category relabeling, MLE theta, lz

#' Fit a graded response model with per-item observed-category relabeling
#'
#' Fits \code{ltm::grm} to the data after relabeling each item's responses to
#' its observed category support, making the fit robust to category loss under
#' contamination. Returns, per item, the observed support and the fitted
#' slope and thresholds.
#' @param data0 Response matrix or data frame (0-based categories).
#' @return A list of per-item lists with elements \code{ov} (observed values)
#'   and \code{a}, \code{b} (slope, thresholds on the relabeled scale).
#' @export
grm_fit_items <- function(data0) {
  J <- ncol(data0)
  obs <- lapply(seq_len(J), function(j) sort(unique(data0[, j])))
  rel <- data0
  for (j in seq_len(J)) rel[, j] <- match(data0[, j], obs[[j]]) - 1
  fit <- suppressWarnings(ltm::grm(as.data.frame(rel)))
  S <- summary(fit)
  theC <- apply(rel, 2, max, na.rm = TRUE)
  items <- vector('list', J)
  for (j in 1:J) {
    cfj <- S$coefficients[[j]]
    items[[j]] <- list(ov = obs[[j]], a = cfj[length(cfj)], b = cfj[1:(length(cfj) - 1)])
  }
  items
}

#' Maximum-likelihood person location under fitted items
#'
#' Scores one respondent by maximum likelihood over \code{[-4, 4]} under the
#' fitted items (observed-category support).
#' @param xrow Numeric response vector (0-based, original support).
#' @param items Per-item list as returned by \code{\link{grm_fit_items}}.
#' @return Scalar theta estimate.
#' @export
theta_mle <- function(xrow, items) {
  f <- function(th) { s <- 0
    for (j in seq_along(items)) {
      it <- items[[j]]
      k <- match(xrow[j], it$ov)
      if (is.na(k)) next
      cum <- plogis(it$a * (th - it$b)); p <- cum2cat(cum); p <- pmax(p, 1e-10)
      s <- s + log(p[k])
    }
    -s }
  optimize(f, c(-4, 4))$minimum
}

#' Model-implied expected response vector
#'
#' Computes, for one respondent at location \code{th}, the expected response
#' per item on the ORIGINAL response scale (the observed support values).
#' @param th Numeric person location.
#' @param items Per-item list from \code{\link{grm_fit_items}}.
#' @return Numeric vector of expected responses, one per item.
#' @export
item_E <- function(th, items) sapply(items, function(it) {
  cum <- plogis(it$a * (th - it$b)); p <- cum2cat(cum); p <- pmax(p, 1e-12); p <- p / sum(p)
  sum(it$ov * p)
})

#' Standardized person log-likelihood (lz)
#'
#' Drasgow-style standardized log-likelihood of the observed response vector
#' under the fitted items at location \code{th}. Low values flag responses
#' that are too unlikely given the estimated location; the SAME statistic's
#' upper tail flags responses that are too consistent for it.
#' @param xrow Numeric response vector (0-based).
#' @param items Per-item list from \code{\link{grm_fit_items}}.
#' @param th Numeric person location.
#' @return Scalar lz statistic.
#' @export
calc_lz <- function(xrow, items, th) {
  s1 <- 0; s2 <- 0; s3 <- 0
  for (j in seq_along(items)) {
    it <- items[[j]]
    k <- match(xrow[j], it$ov); if (is.na(k)) next
    cum <- plogis(it$a * (th - it$b)); p <- cum2cat(cum); p <- pmax(p, 1e-12); p <- p / sum(p)
    lp <- log(p[k])
    s1 <- s1 + lp; s2 <- s2 + sum(p * log(p)); s3 <- s3 + sum(p * log(p)^2) - sum(p * log(p))^2
  }
  if (s3 > 0) (s1 - s2) / sqrt(s3) else NA
}

#' Cross-validated lz
#'
#' lz computed against fold-specific fits: 3-fold splits, each fold's item
#' parameters estimated on the training rows, test-person locations scored by
#' MLE under the fold fit. Guards against in-sample overfitting of the
#' person-fit statistic.
#' @param data0 Response matrix or data frame (0-based).
#' @param seed Integer fold-assignment seed (default 125, as in the source
#'   study).
#' @param nFolds Integer number of folds.
#' @return Numeric vector of cross-validated lz values (one per respondent).
#' @export
calc_lzcv <- function(data0, seed = 125, nFolds = 3) {
  data0 <- as.matrix(data0)
  n <- nrow(data0)
  out <- rep(NA_real_, n)
  set.seed(seed)
  fold <- sample(rep(1:nFolds, length.out = n))
  for (fd in 1:nFolds) {
    tr <- data0[fold != fd, , drop = FALSE]
    itf <- tryCatch(grm_fit_items(tr), error = function(e) NULL)
    if (is.null(itf)) next
    for (i in which(fold == fd)) {
      th <- tryCatch(theta_mle(data0[i, ], itf), error = function(e) NA)
      out[i] <- if (is.na(th)) NA else tryCatch(calc_lz(data0[i, ], itf, th), error = function(e) NA)
    }
  }
  out
}
