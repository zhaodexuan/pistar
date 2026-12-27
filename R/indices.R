# indices.R — distribution-referenced indices and reliability

#' Longest run of identical consecutive responses
#'
#' @param row Numeric response vector.
#' @return Scalar length of the longest identical consecutive run.
#' @export
longstring <- function(row) { row <- row[!is.na(row)]; if (length(row) == 0) return(0); max(rle(row)$lengths) }

#' Between-respondent similarity index (twin)
#'
#' Maximum absolute correlation of a respondent's item-score vector with any
#' other respondent's. Constant response vectors have undefined correlations;
#' the patched definition scores identical constant vectors as perfect
#' similarity (1) and otherwise 0.
#' @param X Response matrix or data frame (n respondents x items).
#' @return Numeric vector of length n.
#' @export
twin_fun <- function(X) {
  X <- as.matrix(X)
  R <- suppressWarnings(cor(t(X))); diag(R) <- 0
  tw <- apply(abs(R), 1, max, na.rm = TRUE)
  tw[tw < 0] <- 0
  vals <- do.call(paste, c(as.data.frame(X), sep = '|'))
  cnst <- apply(X, 1, function(r) length(unique(r)) == 1)
  if (any(cnst)) for (i in which(cnst)) tw[i] <- if (sum(vals == vals[i]) > 1) 1 else tw[i]
  tw
}

#' Ratio of observed to model-implied response entropy
#'
#' @param xrow Numeric response vector (0-based).
#' @param items Per-item list from \code{\link{grm_fit_items}}.
#' @param th Numeric person location.
#' @return Scalar entropy ratio.
#' @export
ent_ratio <- function(xrow, items, th) {
  itp <- lapply(items, function(it) { cum <- plogis(it$a * (th - it$b)); cum2cat(cum) })
  fx <- tabulate(xrow + 1, nbins = max(xrow, na.rm = TRUE) + 1); fx <- fx / sum(fx)
  hx <- -sum(fx[fx > 0] * log(fx[fx > 0]))
  hm <- mean(sapply(itp, function(p) { p <- pmax(p, 1e-12); p <- p / sum(p); -sum(p[p > 0] * log(p[p > 0])) }))
  if (hm > 0) hx / hm else NA
}

#' Ratio of observed to model-implied within-person variance
#'
#' @param xrow Numeric response vector (0-based).
#' @param E_row Numeric vector of model-implied expected responses.
#' @return Scalar variance ratio.
#' @export
vr_fun <- function(xrow, E_row) { vx <- var(xrow, na.rm = TRUE); vE <- var(round(E_row), na.rm = TRUE); ifelse(vE > 0, vx / vE, NA) }

#' Mean absolute deviation from model-implied expected responses
#'
#' @param xrow Numeric response vector (0-based).
#' @param E_row Numeric vector of model-implied expected responses.
#' @return Scalar mean absolute deviation.
#' @export
mapdev_fun <- function(xrow, E_row) mean(abs(xrow - round(E_row)), na.rm = TRUE)

#' Cronbach's alpha
#'
#' @param X Numeric response matrix (respondents x items).
#' @return Scalar alpha.
#' @export
alpha_fun <- function(X) { Xc <- cov(X); k <- ncol(X)
  if (k < 2) return(NA_real_); tv <- sum(Xc); if (tv <= 0) return(NA_real_)
  (k / (k - 1)) * (1 - sum(diag(Xc)) / tv) }
