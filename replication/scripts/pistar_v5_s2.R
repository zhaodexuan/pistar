# pistar_v5_s2.R — Study 2 (240 items) under the v5 engine
source('C:/Users/zhaod/OneDrive/Desktop/temp/20261223_pi_tau/pistar/pistar_v5_core.R')
t_start <- Sys.time(); cat('V5-S2 START', format(t_start), '\n'); flush.console()
cb <- calib_s2(); thr2 <- cb$thr; items2ref <- cb$items; hum0 <- cb$hum0; hum1 <- cb$hum1; llm0 <- cb$llm0; llm1 <- cb$llm1
cat('S2 calibration done | pool:', nrow(hum0), '\n'); flush.console()
psi2 <- read.csv('psi_s2_240_results.csv', stringsAsFactors = FALSE)
psi2$bkey <- paste(psi2$pattern, psi2$rate, psi2$rep, sep = '|')
bench <- psi2[!duplicated(psi2$bkey), c('bkey', 'alpha_0', 'mtheta_0')]
psi2$ckey <- paste(psi2$pattern, psi2$rate, psi2$rep, sep = '|')
unsc <- psi2[, c('ckey', 'alpha_c', 'mtheta_c')]
classic5 <- c('lz_std', 'ls', 'irv', 'md', 'psychsyn')
pats2 <- c('llm_gemma', 'llm_gptoss', 'llm_qwen38', 'llm_qwen35', 'random', 'straightline', 'none')
rates2 <- c(0.10, 0.20, 0.30); nRep2 <- 10; n2 <- 500
pf <- 'study2_240_v5_partial.csv'; pfe <- 'study2_240_v5_extras_partial.csv'; pfd <- 'study2_240_v5_e2e_partial.csv'; pfs <- 'study2_240_v5_sum_partial.csv'
doneC <- character(0)
if (file.exists(pfe)) { pv <- read.csv(pfe, stringsAsFactors = FALSE); doneC <- unique(pv$key); cat('resume v5-S2:', length(doneC), 'cells\n') }
for (pi_ in seq_along(pats2)) for (ri_ in seq_along(rates2)) for (rep in 1:nRep2) {
  bs <- ri_ * 100000 + rep * 100
  set.seed(bs); bidx <- sort(sample(1:nrow(hum0), n2))
  b0 <- hum0[bidx, ]; b1 <- hum1[bidx, ]
  if (pats2[pi_] == 'none') { truth <- rep(0, n2); c0 <- b0; c1 <- b1 }
  else {
    set.seed(bs + 1); ierIdx <- sort(sample(1:n2, round(rates2[ri_] * n2)))
    truth <- rep(0, n2); truth[ierIdx] <- 1
    c0 <- b0; c1 <- b1
    if (pats2[pi_] %in% c('random', 'straightline')) {
      set.seed(bs + pi_ * 7)
      for (i in ierIdx) { if (pats2[pi_] == 'random') c0[i, ] <- sample(0:6, ncol(c0), replace = TRUE) else c0[i, ] <- sample(0:6, 1); c1[i, ] <- c0[i, ] + 1 }
    } else {
      set.seed(bs + pi_ * 7); ai_rows <- sample(1:nrow(llm0[[pats2[pi_]]]), length(ierIdx), replace = FALSE)
      for (k in seq_along(ierIdx)) { c0[ierIdx[k], ] <- llm0[[pats2[pi_]]][ai_rows[k], ]; c1[ierIdx[k], ] <- llm1[[pats2[pi_]]][ai_rows[k], ] }
    }
  }
  ckey <- paste(pats2[pi_], rates2[ri_], rep, sep = '|')
  if (!(ckey %in% doneC)) {
    bt <- tryCatch(battery_v5(as.data.frame(c0), as.data.frame(c1), thr2, ncat = 7), error = function(e) { cat('BATTERY ERROR:', conditionMessage(e), '\n'); NULL })
    if (!is.null(bt)) {
      det <- do.call(rbind, lapply(V5_METHODS, function(mn) {
        m <- metrics(bt$flags[[mn]], truth)
        f1v <- m['f1']; if (is.na(f1v) && !is.na(m['specificity'])) f1v <- 0
        data.frame(key = paste(pats2[pi_], rates2[ri_], rep, mn, sep = '|'), pattern = pats2[pi_], rate = rates2[ri_], rep = rep, method = mn, sensitivity = m['sensitivity'],
          specificity = m['specificity'], f1 = f1v,
          flagRate = if (all(is.na(bt$flags[[mn]]))) NA else mean(bt$flags[[mn]], na.rm = TRUE), stringsAsFactors = FALSE) }))
      ex <- extras_cell(bt, truth); ex$pattern <- pats2[pi_]; ex$rate <- rates2[ri_]; ex$rep <- rep; ex$key <- paste(ckey, ex$method, sep = '_')
      e2 <- e2e_cell(bt, c0, truth, classic5, items2ref)
      bkey <- paste(pats2[pi_], rates2[ri_], rep, sep = '|'); br <- bench[bench$bkey == bkey, ]
      e2$alpha_0 <- br$alpha_0; e2$mtheta_0 <- br$mtheta_0
      ur <- unsc[unsc$ckey == ckey, ]
      e2$alpha_unsc <- ur$alpha_c; e2$mtheta_unsc <- ur$mtheta_c
      e2$d_alpha_e2e <- e2$alpha_surv - e2$alpha_0; e2$d_mtheta_e2e <- e2$mtheta_surv - e2$mtheta_0
      e2$d_alpha_unsc <- e2$alpha_unsc - e2$alpha_0; e2$d_mtheta_unsc <- e2$mtheta_unsc - e2$mtheta_0
      e2$pattern <- pats2[pi_]; e2$rate <- rates2[ri_]; e2$rep <- rep; e2$key <- paste(ckey, e2$rule, sep = '_')
      s0 <- rowSums(b0); s1 <- rowSums(c0)
      e2$sumshift_raw <- mean(s1) - mean(s0); e2$sumshift_sd <- (mean(s1) - mean(s0)) / stats::sd(s0)
      write.table(det, pf, append = file.exists(pf), sep = ',', row.names = FALSE, col.names = !file.exists(pf))
      write.table(ex, pfe, append = file.exists(pfe), sep = ',', row.names = FALSE, col.names = !file.exists(pfe))
      write.table(e2, pfd, append = file.exists(pfd), sep = ',', row.names = FALSE, col.names = !file.exists(pfd))
      write.table(data.frame(key = ckey, pattern = pats2[pi_], rate = rates2[ri_], rep = rep, sumshift_raw = e2$sumshift_raw[1], sumshift_sd = e2$sumshift_sd[1]), pfs, append = file.exists(pfs), sep = ',', row.names = FALSE, col.names = !file.exists(pfs))
    }
    doneC <- c(doneC, ckey)
  }
  if (rep == nRep2) { cat('V5-S2:', pi_, '/', length(pats2), pats2[pi_], 'rate', ri_, 'rep', rep, '|', format(Sys.time()), '\n'); flush.console() }
}
d1 <- read.csv(pf, stringsAsFactors = FALSE); d1 <- d1[!duplicated(d1$key, fromLast = TRUE), ]; d1$f1[is.na(d1$f1)] <- 0
a1 <- aggregate(cbind(sensitivity, specificity, f1) ~ pattern + rate + method, data = d1, FUN = mean); write.csv(a1, 'study2_240_v5_summary.csv', row.names = FALSE)
dE <- read.csv(pfe, stringsAsFactors = FALSE); dE <- dE[!duplicated(dE$key, fromLast = TRUE), ]
aE <- aggregate(cbind(auc, f1_05, f1_10, f1_20) ~ pattern + rate + method, data = dE, FUN = mean); write.csv(aE, 'study2_240_v5_auc_summary.csv', row.names = FALSE)
dD <- read.csv(pfd, stringsAsFactors = FALSE); dD <- dD[!duplicated(dD$key, fromLast = TRUE), ]
aD <- aggregate(cbind(del_rate, resid_contam, human_loss, alpha_surv, mtheta_surv, d_alpha_e2e, d_mtheta_e2e) ~ pattern + rate + rule, data = dD, FUN = mean); write.csv(aD, 'study2_240_v5_e2e_summary.csv', row.names = FALSE)
dS <- read.csv(pfs, stringsAsFactors = FALSE); dS <- dS[!duplicated(dS$key, fromLast = TRUE), ]
aS <- aggregate(cbind(sumshift_raw, sumshift_sd) ~ pattern + rate, data = dS, FUN = mean); write.csv(aS, 'study2_240_v5_sum_summary.csv', row.names = FALSE)
cat('\nV5-S2 END', format(Sys.time()), '| elapsed:', round(as.numeric(difftime(Sys.time(), t_start, units = 'mins')), 1), 'min\n')
