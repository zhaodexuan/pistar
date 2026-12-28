# grids.R — unified grid runners: simulated and real-data mixture designs
#
# Both runners reproduce the paper's seed protocol exactly: the cell seed is
# bs = match(rate, canonical_rates) * 1e5 + rep * 100, and the injection seed
# is bs + match(pattern, canonical_patterns) * 7 — so a SUBSET run (fewer
# patterns/rates/reps) reproduces the corresponding cells of the full paper
# grid bit-for-bit.

#' Internal: coherent-mechanism response probability arrays
#'
#' Builds the k = 2 and k = 1.5 amplified response-probability arrays for the
#' respondents in \code{idx}, used by the coherent adversary mechanisms.
#' @param dgp1 A dgp result (with elements X, a, b, theta).
#' @param idx Integer vector of respondent rows.
#' @return A list with arrays \code{aiP2} and \code{aiP15}.
.ai_arrays <- function(dgp1, idx) {
  nR <- nrow(dgp1$X); nItem <- length(dgp1$a); nCat <- ncol(dgp1$b) + 1
  aiP2 <- array(0, dim = c(nR, nItem, nCat)); aiP15 <- array(0, dim = c(nR, nItem, nCat))
  for (k_ in seq_along(idx)) for (j in 1:nItem) {
    aiP2[idx[k_], j, ] <- cum2cat(plogis(2 * dgp1$a[j] * (dgp1$theta[idx[k_]] - dgp1$b[j, ])))
    aiP15[idx[k_], j, ] <- cum2cat(plogis(1.5 * dgp1$a[j] * (dgp1$theta[idx[k_]] - dgp1$b[j, ])))
  }
  list(aiP2 = aiP2, aiP15 = aiP15)
}

#' Internal: score one cell into the canonical result rows
.score_cell <- function(Xc, X1, truth, thr, ncat, items_ref, classic,
                        pattern, rate, rep, ckey, psi_bench) {
  bt <- tryCatch(battery(as.data.frame(Xc), as.data.frame(X1), thr, ncat = ncat),
    error = function(e) { message('BATTERY ERROR: ', conditionMessage(e)); NULL })
  if (is.null(bt)) return(NULL)
  det <- do.call(rbind, lapply(V5_METHODS, function(mn) {
    m <- metrics(bt$flags[[mn]], truth)
    f1v <- m['f1']; if (is.na(f1v) && !is.na(m['specificity'])) f1v <- 0
    data.frame(cellkey = ckey, key = paste(ckey, mn, sep = '|'), pattern = pattern,
      rate = rate, rep = rep, method = mn, sensitivity = m['sensitivity'],
      specificity = m['specificity'], f1 = f1v,
      flagRate = if (all(is.na(bt$flags[[mn]]))) NA else mean(bt$flags[[mn]], na.rm = TRUE),
      stringsAsFactors = FALSE) }))
  ex <- extras_cell(bt, truth)
  ex$pattern <- pattern; ex$rate <- rate; ex$rep <- rep
  ex$cellkey <- ckey; ex$key <- paste(ckey, ex$method, sep = '_')
  e2 <- NULL; psi <- NULL
  if (!is.null(items_ref)) {
    e2 <- e2e_cell(bt, Xc, truth, classic, items_ref)
    ac <- alpha_fun(Xc)
    thc <- mean(sapply(seq_len(nrow(Xc)), function(i) tryCatch(theta_mle(Xc[i, ], items_ref), error = function(e) NA)), na.rm = TRUE)
    e2$alpha_unsc <- ac; e2$mtheta_unsc <- thc
    e2$alpha_0 <- psi_bench[1]; e2$mtheta_0 <- psi_bench[2]
    e2$d_alpha_e2e <- e2$alpha_surv - e2$alpha_0; e2$d_mtheta_e2e <- e2$mtheta_surv - e2$mtheta_0
    e2$d_alpha_unsc <- ac - e2$alpha_0; e2$d_mtheta_unsc <- thc - e2$mtheta_0
    e2$pattern <- pattern; e2$rate <- rate; e2$rep <- rep
    e2$cellkey <- ckey; e2$key <- paste(ckey, e2$rule, sep = '_')
    if (!is.null(psi_bench)) {
      psi <- data.frame(pattern = pattern, rate = rate, rep = rep,
        alpha_c = ac, mtheta_c = thc, alpha_0 = psi_bench[1], mtheta_0 = psi_bench[2],
        d_alpha = ac - psi_bench[1], d_mtheta = thc - psi_bench[2], stringsAsFactors = FALSE)
    }
    s0 <- if (!is.null(attr(Xc, 'clean_sums'))) NULL else NULL
  }
  s0 <- rowSums(Xc, na.rm = TRUE)
  list(det = det, ex = ex, e2 = e2, psi = psi,
    sum = if (!is.null(e2)) data.frame(cellkey = ckey, key = ckey, pattern = pattern,
      rate = rate, rep = rep, stringsAsFactors = FALSE) else NULL,
    thetas = bt$thetas)
}

#' Run the simulated-instrument grid (Study 1 style)
#'
#' Full pipeline for the parametric adversary spectrum on a simulated graded
#' response instrument: per-cell clean data generation, adversary overwrite,
#' 13-index battery under fixed reference calibration, detection metrics,
#' threshold-free diagnostics, end-to-end workflow analysis, and Psi
#' degradation (alpha and fixed-reference mean-location bias). Deterministic;
#' cell seeds follow the paper protocol (bs = rate_index * 1e5 + rep * 100,
#' injection seed bs + pattern_index * 7, with indices taken from the
#' CANONICAL pattern/rate orders so that subset runs reproduce the full-grid
#' cells bit-for-bit).
#' @param nItem,nCat,n Integer dataset dimensions.
#' @param patterns Character vector of adversary mechanisms to run (subset of
#'   the canonical eight: ai_coherent, ai_coherent_k15, ai_persona,
#'   ai_persona_k1, ai_blur, ai_mix, random, straightline).
#' @param rates Numeric contamination rates (subset of the canonical
#'   c(.10, .20, .30)).
#' @param nRep Integer replications per cell.
#' @param ncat_fit Integer categories for the PerFit indices.
#' @param ref_seed Integer seed for the clean reference calibration.
#' @param classic Character indices for the classic deletion rule.
#' @param e2e,psi Logical; include end-to-end workflow analysis / Psi
#'   degradation.
#' @param out_prefix Optional file path prefix; when given, result rows are
#'   appended to `<out_prefix>_partial.csv`, `..._extras_partial.csv`,
#'   `..._e2e_partial.csv`, `..._sum_partial.csv`.
#' @return Invisibly, a list with data frames \code{detection}, \code{extras},
#'   \code{e2e}, \code{psi}, \code{sum}.
#' @export
run_sim_grid <- function(nItem = 20, nCat = 5, n = 500,
                         patterns = c('ai_coherent', 'ai_coherent_k15', 'ai_persona',
                           'ai_persona_k1', 'ai_blur', 'ai_mix', 'random', 'straightline'),
                         rates = c(.10, .20, .30), nRep = 30, ncat_fit = nCat,
                         ref_seed = 999,
                         classic = c('lz_std', 'ls', 'irv', 'md', 'psychsyn'),
                         e2e = TRUE, psi = TRUE, out_prefix = NULL) {
  canon_p <- c('ai_coherent', 'ai_coherent_k15', 'ai_persona', 'ai_persona_k1',
    'ai_blur', 'ai_mix', 'random', 'straightline')
  canon_r <- c(.10, .20, .30)
  ref <- dgp(n, nItem, nCat, seed = ref_seed)
  cb <- calibrate_reference(ref$X, ref$X + 1, ncat_fit)
  thr <- cb$thr; items_ref <- cb$items
  det_all <- list(); ex_all <- list(); e2_all <- list(); psi_all <- list(); su_all <- list()
  clean_cache <- list(); nw <- 0
  for (pi_ in seq_along(patterns)) {
    p_ <- patterns[pi_]
    pi_seed <- match(p_, canon_p)
    if (is.na(pi_seed)) stop('unknown pattern: ', p_)
    for (ri_ in seq_along(rates)) {
      r_ <- rates[ri_]
      r_seed <- match(r_, canon_r); if (is.na(r_seed)) stop('unknown rate: ', r_)
      for (rep in 1:nRep) {
        bs <- r_seed * 100000 + rep * 100
        dgp1 <- dgp(n, nItem, nCat, seed = bs)
        set.seed(bs + 1)
        ierIdx <- sort(sample(1:n, round(r_ * n)))
        truth <- rep(0, n); truth[ierIdx] <- 1
        if (p_ == 'random') { Xc <- overwrite(dgp1$X, ierIdx, 'random', bs + pi_seed * 7, nCat) }
        else if (p_ == 'straightline') { Xc <- overwrite(dgp1$X, ierIdx, 'straightline', bs + pi_seed * 7, nCat) }
        else {
          A <- .ai_arrays(dgp1, ierIdx)
          Xc <- overwrite(dgp1$X, ierIdx, p_, bs + pi_seed * 7, nCat,
            aiP2 = A$aiP2, aiP15 = A$aiP15, a = dgp1$a, b = dgp1$b)
        }
        bkey <- paste(r_, rep, sep = '|')
        if (is.null(clean_cache[[bkey]])) {
          clean_cache[[bkey]] <- c(alpha_fun(dgp1$X),
            mean(sapply(seq_len(n), function(i) tryCatch(theta_mle(dgp1$X[i, ], items_ref), error = function(e) NA)), na.rm = TRUE))
        }
        sc <- .score_cell(Xc, Xc + 1, truth, thr, ncat_fit, items_ref, classic,
          p_, r_, rep, paste(p_, r_, rep, sep = '|'), clean_cache[[bkey]])
        if (is.null(sc)) next
        det_all[[length(det_all) + 1]] <- sc$det; ex_all[[length(ex_all) + 1]] <- sc$ex
        if (!is.null(sc$e2)) e2_all[[length(e2_all) + 1]] <- sc$e2
        if (!is.null(sc$psi)) psi_all[[length(psi_all) + 1]] <- sc$psi
        if (!is.null(sc$sum)) {
          sc$sum$sumshift_raw <- mean(rowSums(Xc)) - mean(rowSums(dgp1$X))
          sc$sum$sumshift_sd <- (mean(rowSums(Xc)) - mean(rowSums(dgp1$X))) / stats::sd(rowSums(dgp1$X))
          su_all[[length(su_all) + 1]] <- sc$sum
        }
        nw <- nw + 1
        if (!is.null(out_prefix)) {
          w <- function(df, f) write.table(df, paste0(out_prefix, f), append = file.exists(paste0(out_prefix, f)),
            sep = ',', row.names = FALSE, col.names = !file.exists(paste0(out_prefix, f)))
          w(sc$det, '_partial.csv'); w(sc$ex, '_extras_partial.csv')
          if (!is.null(sc$e2)) w(sc$e2, '_e2e_partial.csv')
          if (!is.null(sc$psi)) w(sc$psi, '_psi_partial.csv')
          w(sc$sum, '_sum_partial.csv')
        }
      }
    }
    cat('run_sim_grid:', pi_, '/', length(patterns), p_, '|', format(Sys.time()), '\n'); flush.console()
  }
  invisible(list(detection = do.call(rbind, det_all), extras = do.call(rbind, ex_all),
    e2e = do.call(rbind, e2_all), psi = do.call(rbind, psi_all), sum = do.call(rbind, su_all),
    n_cells = nw))
}

#' Run the real-data mixture grid (Study 2 style)
#'
#' Full pipeline for the real-data mixture design: human respondents drawn
#' from a pool per cell, a contamination subset overwritten by LLM response
#' vectors (per model), random, or straightline patterns, the 13-index battery
#' under fixed reference calibration, and the same diagnostics as
#' \code{\link{run_sim_grid}}. Deterministic under the paper seed protocol;
#' subset runs reproduce full-grid cells bit-for-bit.
#' @param hum0,hum1 Human response pools (0-based and 1-based matrices; the
#'   same respondents row-aligned).
#' @param llm0,llm1 Named lists of LLM response pools (0-based/1-based), one
#'   element per generator; pattern names starting with the pool names select
#'   them.
#' @param patterns Character vector of contamination sources (canonical:
#'   llm_gemma, llm_gptoss, llm_qwen38, llm_qwen35, random, straightline, none).
#' @param rates,nRep,n Contamination rates, replications, respondents.
#' @param ncat_fit Integer categories for the PerFit indices.
#' @param ref_seed Integer seed for the reference-sample draw.
#' @param ref_n Integer reference-sample size.
#' @param classic,e2e,psi,out_prefix As in \code{\link{run_sim_grid}}.
#' @return Invisibly, a list with data frames \code{detection}, \code{extras},
#'   \code{e2e}, \code{psi}, \code{sum}.
#' @export
run_mixture_grid <- function(hum0, hum1, llm0, llm1,
                             patterns = c('llm_gemma', 'llm_gptoss', 'llm_qwen38',
                               'llm_qwen35', 'random', 'straightline', 'none'),
                             rates = c(.10, .20, .30), nRep = 10, n = 500,
                             ncat_fit = 7, ref_seed = 9999, ref_n = 500,
                             classic = c('lz_std', 'ls', 'irv', 'md', 'psychsyn'),
                             e2e = TRUE, psi = TRUE, out_prefix = NULL) {
  canon_r <- c(.10, .20, .30)
  canon_p <- c('llm_gemma', 'llm_gptoss', 'llm_qwen38', 'llm_qwen35', 'random', 'straightline', 'none')
  set.seed(ref_seed)
  ridx <- sort(sample(1:nrow(hum0), ref_n))
  refd0 <- hum0[ridx, ]; refd1 <- hum1[ridx, ]
  cb <- calibrate_reference(refd0, refd1, ncat_fit)
  thr <- cb$thr; items_ref <- cb$items
  det_all <- list(); ex_all <- list(); e2_all <- list(); psi_all <- list(); su_all <- list()
  clean_cache <- list(); nw <- 0
  for (pi_ in seq_along(patterns)) {
    p_ <- patterns[pi_]
    pi_seed <- match(p_, canon_p)
    if (is.na(pi_seed)) stop('unknown pattern: ', p_)
    for (ri_ in seq_along(rates)) {
      r_ <- rates[ri_]
      r_seed <- match(r_, canon_r); if (is.na(r_seed)) stop('unknown rate: ', r_)
      for (rep in 1:nRep) {
        bs <- r_seed * 100000 + rep * 100
        set.seed(bs)
        bidx <- sort(sample(1:nrow(hum0), n))
        b0 <- hum0[bidx, ]; b1 <- hum1[bidx, ]
        if (p_ == 'none') { truth <- rep(0, n); c0 <- b0; c1 <- b1 }
        else {
          set.seed(bs + 1)
          ierIdx <- sort(sample(1:n, round(r_ * n)))
          truth <- rep(0, n); truth[ierIdx] <- 1
          c0 <- b0; c1 <- b1
          if (p_ %in% c('random', 'straightline')) {
            set.seed(bs + pi_seed * 7)
            for (i in ierIdx) {
              if (p_ == 'random') c0[i, ] <- sample(0:6, ncol(c0), replace = TRUE) else c0[i, ] <- sample(0:6, 1)
              c1[i, ] <- c0[i, ] + 1
            }
          } else {
            set.seed(bs + pi_seed * 7)
            ai_rows <- sample(1:nrow(llm0[[p_]]), length(ierIdx), replace = FALSE)
            for (k in seq_along(ierIdx)) {
              c0[ierIdx[k], ] <- llm0[[p_]][ai_rows[k], ]; c1[ierIdx[k], ] <- llm1[[p_]][ai_rows[k], ]
            }
          }
        }
        bkey <- paste(r_, rep, sep = '|')
        if (is.null(clean_cache[[bkey]])) {
          clean_cache[[bkey]] <- c(alpha_fun(b0),
            mean(sapply(seq_len(n), function(i) tryCatch(theta_mle(b0[i, ], items_ref), error = function(e) NA)), na.rm = TRUE))
        }
        sc <- .score_cell(c0, c1, truth, thr, ncat_fit, items_ref, classic,
          p_, r_, rep, paste(p_, r_, rep, sep = '|'), clean_cache[[bkey]])
        if (is.null(sc)) next
        det_all[[length(det_all) + 1]] <- sc$det; ex_all[[length(ex_all) + 1]] <- sc$ex
        if (!is.null(sc$e2)) e2_all[[length(e2_all) + 1]] <- sc$e2
        if (!is.null(sc$psi)) psi_all[[length(psi_all) + 1]] <- sc$psi
        if (!is.null(sc$sum)) {
          sc$sum$sumshift_raw <- mean(rowSums(c0)) - mean(rowSums(b0))
          sc$sum$sumshift_sd <- (mean(rowSums(c0)) - mean(rowSums(b0))) / stats::sd(rowSums(b0))
          su_all[[length(su_all) + 1]] <- sc$sum
        }
        nw <- nw + 1
        if (!is.null(out_prefix)) {
          w <- function(df, f) write.table(df, paste0(out_prefix, f), append = file.exists(paste0(out_prefix, f)),
            sep = ',', row.names = FALSE, col.names = !file.exists(paste0(out_prefix, f)))
          w(sc$det, '_partial.csv'); w(sc$ex, '_extras_partial.csv')
          if (!is.null(sc$e2)) w(sc$e2, '_e2e_partial.csv')
          if (!is.null(sc$psi)) w(sc$psi, '_psi_partial.csv')
          w(sc$sum, '_sum_partial.csv')
        }
      }
    }
    cat('run_mixture_grid:', pi_, '/', length(patterns), p_, '|', format(Sys.time()), '\n'); flush.console()
  }
  invisible(list(detection = do.call(rbind, det_all), extras = do.call(rbind, ex_all),
    e2e = do.call(rbind, e2_all), psi = do.call(rbind, psi_all), sum = do.call(rbind, su_all),
    n_cells = nw))
}
