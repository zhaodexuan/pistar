# dgp.R — data-generating process and adversary overwrites

#' Category probabilities from cumulative logits
#'
#' Converts a vector of cumulative probabilities (thresholds) into the
#' category-probability vector of a graded-response model with categories
#' \code{0..length(cum)}.
#' @param cum Numeric vector of cumulative probabilities (length = number of
#'   thresholds, K - 1).
#' @return Numeric vector of length \code{length(cum) + 1}.
#' @export
cum2cat <- function(cum) {
  v <- c(1, cum)
  p <- v[1:length(cum)] - v[2:(length(cum) + 1)]
  c(p, cum[length(cum)])
}

#' Simulate a graded-response dataset
#'
#' Generates \code{n} respondents to \code{nItem} items with \code{nCat}
#' ordered categories (scored 0 to nCat - 1). Discriminations are uniform on
#' \code{[a_lo, a_hi]}, thresholds are sorted standard-normal deviates, and
#' person locations are standard normal.
#' @param n Integer number of respondents.
#' @param nItem Integer number of items.
#' @param nCat Integer number of response categories.
#' @param seed Integer random seed.
#' @param a_lo,a_hi Numeric bounds for item discriminations.
#' @return A list with elements \code{X} (n x nItem integer matrix),
#'   \code{a} (item discriminations), \code{b} (threshold matrix),
#'   \code{theta} (person locations).
#' @export
dgp <- function(n, nItem, nCat, seed, a_lo = 1.5, a_hi = 3.5) {
  set.seed(seed)
  a <- runif(nItem, a_lo, a_hi)
  b <- t(apply(matrix(0, nItem, nCat - 1), 1, function(r) sort(rnorm(nCat - 1, 0, 1))))
  theta <- rnorm(n, 0, 1)
  X <- matrix(0, n, nItem)
  for (i in 1:n) for (j in 1:nItem) {
    cum <- plogis(a[j] * (theta[i] - b[j, ]))
    X[i, j] <- sample(0:(nCat - 1), 1, prob = cum2cat(cum))
  }
  list(X = X, a = a, b = b, theta = theta)
}

#' Overwrite respondents with an adversary pattern
#'
#' Replaces the rows of \code{X} listed in \code{idx} by one of eight adversary
#' mechanisms: amplified coherent (\code{ai_coherent}, k = 2), its milder
#' version (\code{ai_coherent_k15}, k = 1.5), persona-coherent
#' (\code{ai_persona}, k = 2; \code{ai_persona_k1}, k = 1), noise-injected
#' hybrids (\code{ai_blur}, 80/20; \code{ai_mix}, 50/50), and the classical
#' anchors \code{random} and \code{straightline}.
#' @param X Response matrix (0-based categories).
#' @param idx Integer vector of respondent rows to overwrite.
#' @param type Character adversary mechanism.
#' @param seed Integer random seed for the overwrite draws.
#' @param nCat Integer number of response categories.
#' @param aiP2,aiP15 Optional response-probability arrays (n x nItem x nCat)
#'   for the coherent mechanisms (amplification k = 2 and k = 1.5).
#' @param a,b Optional item discriminations and thresholds (required by the
#'   \code{ai_persona} mechanisms).
#' @return The overwritten response matrix.
#' @export
overwrite <- function(X, idx, type, seed, nCat, aiP2 = NULL, aiP15 = NULL, a = NULL, b = NULL) {
  set.seed(seed)
  for (i in idx) {
    if (type == 'random') X[i, ] <- sample(0:(nCat - 1), ncol(X), replace = TRUE)
    else if (type == 'straightline') X[i, ] <- sample(0:(nCat - 1), 1)
    else if (type == 'ai_coherent') { for (j in 1:ncol(X)) X[i, j] <- sample(0:(nCat - 1), 1, prob = aiP2[i, j, ]) }
    else if (type == 'ai_coherent_k15') { for (j in 1:ncol(X)) X[i, j] <- sample(0:(nCat - 1), 1, prob = aiP15[i, j, ]) }
    else if (type == 'ai_blur') { for (j in 1:ncol(X)) { if (runif(1) < 0.2) X[i, j] <- sample(0:(nCat - 1), 1) else X[i, j] <- sample(0:(nCat - 1), 1, prob = aiP2[i, j, ]) } }
    else if (type == 'ai_mix') { for (j in 1:ncol(X)) { if (runif(1) < 0.5) X[i, j] <- sample(0:(nCat - 1), 1) else X[i, j] <- sample(0:(nCat - 1), 1, prob = aiP2[i, j, ]) } }
    else if (type %in% c('ai_persona', 'ai_persona_k1')) {
      th_p <- rnorm(1); k_amp <- if (type == 'ai_persona') 2 else 1
      for (j in 1:ncol(X)) { cum <- plogis(k_amp * a[j] * (th_p - b[j, ])); X[i, j] <- sample(0:(nCat - 1), 1, prob = cum2cat(cum)) }
    }
  }
  X
}
