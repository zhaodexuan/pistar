# pistar_v5_s1.R — Study 1 under the v5 engine (patched twin, AUC/matched-F1, end-to-end Psi, sum-score)
source('C:/Users/zhaod/OneDrive/Desktop/temp/20261223_pi_tau/pistar/pistar_v5_core.R')
t_start <- Sys.time(); cat('V5-S1 START', format(t_start), '\n'); flush.console()
cb <- calib_s1(); thr1 <- cb$thr; items1ref <- cb$items; cat('S1 calibration done\n'); flush.console()
psi1 <- read.csv('psi_s1_results.csv', stringsAsFactors = FALSE)
psi1$bkey <- paste(psi1$rate, psi1$rep, sep = '|')
bench <- psi1[!duplicated(psi1$bkey), c('bkey', 'alpha_0', 'mtheta_0')]
psi1$ckey <- paste(psi1$pattern, psi1$rate, psi1$rep, sep = '|')
unsc <- psi1[, c('ckey', 'alpha_c', 'mtheta_c')]
classic5 <- c('lz_std', 'ls', 'irv', 'md', 'psychsyn')
pats1 <- c('ai_coherent', 'ai_coherent_k15', 'ai_persona', 'ai_persona_k1', 'ai_blur', 'ai_mix', 'random', 'straightline')
rates <- c(0.10, 0.20, 0.30); nRep1 <- 30; n1 <- 500; J1 <- 20; K1 <- 5
pf <- 'study1_v5_partial.csv'; pfe <- 'study1_v5_extras_partial.csv'; pfd <- 'study1_v5_e2e_partial.csv'; pfs <- 'study1_v5_sum_partial.csv'
doneC <- character(0)
if (file.exists(pfe)) { pv <- read.csv(pfe, stringsAsFactors = FALSE); doneC <- unique(pv$key); cat('resume v5-S1:', length(doneC), 'cells\n') }
for (pi_ in seq_along(pats1)) for (ri_ in seq_along(rates)) for (rep in 1:nRep1) {
  bs <- ri_ * 100000 + rep * 100
  dgp1 <- dgp(n1, J1, K1, seed = bs)
  set.seed(bs + 1)
  ierIdx <- sort(sample(1:n1, round(rates[ri_] * n1)))
  truth <- rep(0, n1); truth[ierIdx] <- 1
  aiP2 <- array(0, dim = c(n1, J1, K1)); aiP15 <- array(0, dim = c(n1, J1, K1))
  for (k_ in seq_along(ierIdx)) for (j in 1:J1) {
    cum2 <- plogis(2 * dgp1$a[j] * (dgp1$theta[ierIdx[k_]] - dgp1$b[j, ]))
    aiP2[ierIdx[k_], j, ] <- cum2cat(cum2)
    cum15 <- plogis(1.5 * dgp1$a[j] * (dgp1$theta[ierIdx[k_]] - dgp1$b[j, ]))
    aiP15[ierIdx[k_], j, ] <- cum2cat(cum15)
  }
  Xc <- overwrite(dgp1$X, ierIdx, pats1[pi_], bs + pi_ * 7, K1, aiP2 = aiP2, aiP15 = aiP15, a = dgp1$a, b = dgp1$b)
  ckey <- paste(pats1[pi_], rates[ri_], rep, sep = '|')
  if (!(ckey %in% doneC)) {
    bt <- tryCatch(battery_v5(as.data.frame(Xc), as.data.frame(Xc + 1), thr1, ncat = 5), error = function(e) { cat('BATTERY ERROR:', conditionMessage(e), '\n'); NULL })
    if (!is.null(bt)) {
      det <- do.call(rbind, lapply(V5_METHODS, function(mn) {
        m <- metrics(bt$flags[[mn]], truth)
        f1v <- m['f1']; if (is.na(f1v) && !is.na(m['specificity'])) f1v <- 0
        data.frame(key = paste(pats1[pi_], rates[ri_], rep, mn, sep = '|'), pattern = pats1[pi_], rate = rates[ri_], rep = rep, method = mn, sensitivity = m['sensitivity'],
          specificity = m['specificity'], f1 = f1v,
          flagRate = if (all(is.na(bt$flags[[mn]]))) NA else mean(bt$flags[[mn]], na.rm = TRUE), stringsAsFactors = FALSE) }))
      ex <- extras_cell(bt, truth); ex$pattern <- pats1[pi_]; ex$rate <- rates[ri_]; ex$rep <- rep; ex$key <- paste(ckey, ex$method, sep = '_')
      e2 <- e2e_cell(bt, Xc, truth, classic5, items1ref)
      bkey <- paste(rates[ri_], rep, sep = '|'); br <- bench[bench$bkey == bkey, ]
      e2$alpha_0 <- br$alpha_0; e2$mtheta_0 <- br$mtheta_0
      ur <- unsc[unsc$ckey == ckey, ]
      e2$alpha_unsc <- ur$alpha_c; e2$mtheta_unsc <- ur$mtheta_c
      e2$d_alpha_e2e <- e2$alpha_surv - e2$alpha_0; e2$d_mtheta_e2e <- e2$mtheta_surv - e2$mtheta_0
      e2$d_alpha_unsc <- e2$alpha_unsc - e2$alpha_0; e2$d_mtheta_unsc <- e2$mtheta_unsc - e2$mtheta_0
      e2$pattern <- pats1[pi_]; e2$rate <- rates[ri_]; e2$rep <- rep; e2$key <- paste(ckey, e2$rule, sep = '_')
      s0 <- rowSums(dgp1$X); s1 <- rowSums(Xc)
      e2$sumshift_raw <- mean(s1) - mean(s0); e2$sumshift_sd <- (mean(s1) - mean(s0)) / stats::sd(s0)
      write.table(det, pf, append = file.exists(pf), sep = ',', row.names = FALSE, col.names = !file.exists(pf))
      write.table(ex, pfe, append = file.exists(pfe), sep = ',', row.names = FALSE, col.names = !file.exists(pfe))
      write.table(e2, pfd, append = file.exists(pfd), sep = ',', row.names = FALSE, col.names = !file.exists(pfd))
      write.table(data.frame(key = ckey, pattern = pats1[pi_], rate = rates[ri_], rep = rep, sumshift_raw = e2$sumshift_raw[1], sumshift_sd = e2$sumshift_sd[1]), pfs, append = file.exists(pfs), sep = ',', row.names = FALSE, col.names = !file.exists(pfs))
    }
    doneC <- c(doneC, ckey)
  }
  if (rep == nRep1) { cat('V5-S1:', pi_, '/', length(pats1), pats1[pi_], 'rate', ri_, 'rep', rep, '|', format(Sys.time()), '\n'); flush.console() }
}
d1 <- read.csv(pf, stringsAsFactors = FALSE); d1 <- d1[!duplicated(d1$key, fromLast = TRUE), ]; d1$f1[is.na(d1$f1)] <- 0
a1 <- aggregate(cbind(sensitivity, specificity, f1) ~ pattern + rate + method, data = d1, FUN = mean); write.csv(a1, 'study1_v5_summary.csv', row.names = FALSE)
dE <- read.csv(pfe, stringsAsFactors = FALSE); dE <- dE[!duplicated(dE$key, fromLast = TRUE), ]
aE <- aggregate(cbind(auc, f1_05, f1_10, f1_20) ~ pattern + rate + method, data = dE, FUN = mean); write.csv(aE, 'study1_v5_auc_summary.csv', row.names = FALSE)
dD <- read.csv(pfd, stringsAsFactors = FALSE); dD <- dD[!duplicated(dD$key, fromLast = TRUE), ]
aD <- aggregate(cbind(del_rate, resid_contam, human_loss, alpha_surv, mtheta_surv, d_alpha_e2e, d_mtheta_e2e) ~ pattern + rate + rule, data = dD, FUN = mean); write.csv(aD, 'study1_v5_e2e_summary.csv', row.names = FALSE)
dS <- read.csv(pfs, stringsAsFactors = FALSE); dS <- dS[!duplicated(dS$key, fromLast = TRUE), ]
aS <- aggregate(cbind(sumshift_raw, sumshift_sd) ~ pattern + rate, data = dS, FUN = mean); write.csv(aS, 'study1_v5_sum_summary.csv', row.names = FALSE)
cat('\nV5-S1 END', format(Sys.time()), '| elapsed:', round(as.numeric(difftime(Sys.time(), t_start, units = 'mins')), 1), 'min\n')
