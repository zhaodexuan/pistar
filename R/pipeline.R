# pipeline.R — resume-capable simulation grid runner

#' Run a contamination-tolerance simulation grid
#'
#' Runs the Study-1-style grid: a clean graded-response dataset per cell,
#' a random contamination subset overwritten by one adversary mechanism, the
#' 13-index battery scored against the reference-calibrated thresholds, and
#' optional end-to-end workflow analysis. Appends to \code{out_prefix} CSV
#' files and is resumable: cells already recorded in the extras file are
#' skipped.
#' @param nItem Integer items per dataset.
#' @param nCat Integer categories (0-based, scored 0..nCat-1).
#' @param n Integer respondents per dataset.
#' @param rates Numeric contamination rates.
#' @param nRep Integer replications per cell.
#' @param patterns Character adversary mechanisms (see
#'   \code{\link{overwrite}}).
#' @param out_prefix Character file path prefix; writes
#'   \code{<out_prefix>_partial.csv}, \code{..._extras_partial.csv},
#'   \code{..._e2e_partial.csv}, \code{..._sum_partial.csv}.
#' @param ref_seed Integer seed for the clean reference calibration sample.
#' @param classic Character indices forming the classic deletion rule.
#' @param include_e2e Logical; include the end-to-end workflow analysis.
#' @return Invisibly, a list with the detection, extras, and e2e data frames.
#' @export
run_simulation <- function(nItem = 20, nCat = 5, n = 500,
                           rates = c(.10, .20, .30), nRep = 5,
                           patterns = c('ai_coherent', 'ai_persona_k1', 'random', 'straightline'),
                           out_prefix = 'pistar_sim', ref_seed = 999,
                           classic = c('lz_std', 'ls', 'irv', 'md', 'psychsyn'),
                           include_e2e = TRUE) {
  ref <- dgp(n, nItem, nCat, seed = ref_seed)
  cb <- calibrate_reference(ref$X, ref$X + 1, nCat)
  thr <- cb$thr; items_ref <- cb$items
  pf <- paste0(out_prefix, '_partial.csv')
  pfe <- paste0(out_prefix, '_extras_partial.csv')
  pfd <- paste0(out_prefix, '_e2e_partial.csv')
  pfs <- paste0(out_prefix, '_sum_partial.csv')
  doneC <- character(0)
  if (file.exists(pfe)) { pv <- read.csv(pfe, stringsAsFactors = FALSE)
    if ('cellkey' %in% names(pv)) doneC <- unique(pv$cellkey) }
  det_all <- list(); ex_all <- list(); e2_all <- list(); su_all <- list()
  clean_cache <- list()
  for (pi_ in seq_along(patterns)) for (ri_ in seq_along(rates)) for (rep in 1:nRep) {
    bs <- ri_ * 100000 + rep * 100
    dgp1 <- dgp(n, nItem, nCat, seed = bs)
    if (patterns[pi_] == 'none') { truth <- rep(0, n); Xc <- dgp1$X }
    else {
      set.seed(bs + 1)
      ierIdx <- sort(sample(1:n, round(rates[ri_] * n)))
      truth <- rep(0, n); truth[ierIdx] <- 1
      aiP2 <- array(0, dim = c(n, nItem, nCat)); aiP15 <- array(0, dim = c(n, nItem, nCat))
      for (k_ in seq_along(ierIdx)) for (j in 1:nItem) {
        cum2 <- plogis(2 * dgp1$a[j] * (dgp1$theta[ierIdx[k_]] - dgp1$b[j, ]))
        aiP2[ierIdx[k_], j, ] <- cum2cat(cum2)
        cum15 <- plogis(1.5 * dgp1$a[j] * (dgp1$theta[ierIdx[k_]] - dgp1$b[j, ]))
        aiP15[ierIdx[k_], j, ] <- cum2cat(cum15)
      }
      Xc <- overwrite(dgp1$X, ierIdx, patterns[pi_], bs + pi_ * 7, nCat,
        aiP2 = aiP2, aiP15 = aiP15, a = dgp1$a, b = dgp1$b)
    }
    ckey <- paste(patterns[pi_], rates[ri_], rep, sep = '|')
    if (ckey %in% doneC) next
    bt <- tryCatch(battery(as.data.frame(Xc), as.data.frame(Xc + 1), thr, ncat = nCat),
      error = function(e) { message('BATTERY ERROR: ', conditionMessage(e)); NULL })
    if (is.null(bt)) next
    det <- do.call(rbind, lapply(V5_METHODS, function(mn) {
      m <- metrics(bt$flags[[mn]], truth)
      f1v <- m['f1']; if (is.na(f1v) && !is.na(m['specificity'])) f1v <- 0
      data.frame(cellkey = ckey, key = paste(ckey, mn, sep = '_'), pattern = patterns[pi_], rate = rates[ri_], rep = rep,
        method = mn, sensitivity = m['sensitivity'], specificity = m['specificity'], f1 = f1v,
        flagRate = if (all(is.na(bt$flags[[mn]]))) NA else mean(bt$flags[[mn]], na.rm = TRUE), stringsAsFactors = FALSE) }))
    ex <- extras_cell(bt, truth); ex$pattern <- patterns[pi_]; ex$rate <- rates[ri_]; ex$rep <- rep
    ex$cellkey <- ckey; ex$key <- paste(ckey, ex$method, sep = '_')
    s0 <- rowSums(dgp1$X); s1 <- rowSums(Xc)
    su <- data.frame(cellkey = ckey, key = ckey, pattern = patterns[pi_], rate = rates[ri_], rep = rep,
      sumshift_raw = mean(s1) - mean(s0), sumshift_sd = (mean(s1) - mean(s0)) / stats::sd(s0))
    e2 <- NULL
    if (include_e2e) {
      e2 <- e2e_cell(bt, Xc, truth, classic, items_ref)
      bkey <- paste(rates[ri_], rep, sep = '|')
      if (is.null(clean_cache[[bkey]])) clean_cache[[bkey]] <- c(alpha_fun(dgp1$X), mean(sapply(seq_len(n), function(i) tryCatch(theta_mle(dgp1$X[i, ], items_ref), error = function(e) NA)), na.rm = TRUE))
      e2$alpha_0 <- clean_cache[[bkey]][1]; e2$mtheta_0 <- clean_cache[[bkey]][2]
      e2$d_alpha_e2e <- e2$alpha_surv - e2$alpha_0; e2$d_mtheta_e2e <- e2$mtheta_surv - e2$mtheta_0
      e2$pattern <- patterns[pi_]; e2$rate <- rates[ri_]; e2$rep <- rep
      e2$cellkey <- ckey; e2$key <- paste(ckey, e2$rule, sep = '_')
      e2$sumshift_raw <- su$sumshift_raw; e2$sumshift_sd <- su$sumshift_sd
    }
    write.table(det, pf, append = file.exists(pf), sep = ',', row.names = FALSE, col.names = !file.exists(pf))
    write.table(ex, pfe, append = file.exists(pfe), sep = ',', row.names = FALSE, col.names = !file.exists(pfe))
    if (include_e2e) write.table(e2, pfd, append = file.exists(pfd), sep = ',', row.names = FALSE, col.names = !file.exists(pfd))
    write.table(su, pfs, append = file.exists(pfs), sep = ',', row.names = FALSE, col.names = !file.exists(pfs))
    det_all[[length(det_all) + 1]] <- det; ex_all[[length(ex_all) + 1]] <- ex
    if (include_e2e) e2_all[[length(e2_all) + 1]] <- e2; su_all[[length(su_all) + 1]] <- su
  }
  invisible(list(detection = do.call(rbind, det_all), extras = do.call(rbind, ex_all),
    e2e = do.call(rbind, e2_all), sum = do.call(rbind, su_all)))
}

V5_METHODS <- c('lz_std', 'lz_high', 'lz_cv', 'u3poly', 'gnormedpg', 'md', 'ls', 'irv', 'psychsyn', 'ent_low', 'vr_low', 'mapdev_low', 'twin_high')
