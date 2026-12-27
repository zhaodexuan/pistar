# pistar_s2_240_param.R — DECONFOUND RUN: parametric adversaries at 240 items
# Purpose: separate the realism effect from the scale-length effect.
# Study 1 (20 items) showed coherent AI moving mean-theta by <= .012 SD while
# real LLMs at 240 items moved it by up to +.39 SD. This run applies the SAME
# parametric coherent mechanisms (k = 2, k = 1.5, persona k = 2, persona k = 1)
# at 240 items with the full v5 engine. If parametric coherence at full length
# still leaves the mean untouched, the harm of real generators is a realism
# (response-style) effect, not a length effect.
source('C:/Users/zhaod/OneDrive/Desktop/temp/20261223_pi_tau/pistar/pistar_v5_core.R')
t_start <- Sys.time(); cat('PARAM-240 START', format(t_start), '\n'); flush.console()
# calibration: clean 240-item, 5-category GRM reference (seed 999)
J1 <- 240; K1 <- 5; n1 <- 500
ref1 <- dgp(n1, J1, K1, seed = 999)
items1 <- grm_fit_items(ref1$X)
th1 <- sapply(seq_len(n1), function(i) theta_mle(ref1$X[i, ], items1))
lz1 <- sapply(seq_len(n1), function(i) calc_lz(ref1$X[i, ], items1, th1[i]))
Er1 <- t(sapply(seq_len(n1), function(i) item_E(th1[i], items1)))
u3 <- tryCatch(PerFit::U3poly(as.data.frame(ref1$X), Ncat = 5, IRT.PModel = 'GRM', Ability.PModel = 'EAP')$PFscores[, 1], error = function(e) rep(NA, n1))
gn <- tryCatch(PerFit::Gnormed.poly(as.data.frame(ref1$X), Ncat = 5, IRT.PModel = 'GRM', Ability.PModel = 'EAP')$PFscores[, 1], error = function(e) rep(NA, n1))
md <- tryCatch(mahalanobis(as.data.frame(ref1$X + 1), colMeans(ref1$X + 1), cov(ref1$X + 1) + diag(1e-6, J1)), error = function(e) rep(NA, n1))
ls <- apply(ref1$X + 1, 1, longstring)
iv <- apply(ref1$X + 1, 1, function(r) stats::sd(r, na.rm = TRUE))
ps <- tryCatch({ q <- careless::psychsyn(as.data.frame(ref1$X + 1), critval = 0.50); if (is.data.frame(q)) q[[1]] else as.numeric(q) }, error = function(e) rep(NA, n1))
tw <- twin_fun(ref1$X + 1)
ent <- sapply(seq_len(n1), function(i) if (is.na(th1[i])) NA else ent_ratio(ref1$X[i, ], items1, th1[i]))
vr <- sapply(seq_len(n1), function(i) vr_fun(ref1$X[i, ], Er1[i, ]))
mdd <- sapply(seq_len(n1), function(i) mapdev_fun(ref1$X[i, ], Er1[i, ]))
lzcv <- calc_lzcv(ref1$X)
thr1 <- list(lz = quantile(lz1, .05, na.rm = TRUE), lz_high = quantile(lz1, .95, na.rm = TRUE),
  lzcv = quantile(lzcv, .05, na.rm = TRUE), u3 = quantile(u3, .05, na.rm = TRUE), gnormed = quantile(gn, .05, na.rm = TRUE),
  md = quantile(md, .95, na.rm = TRUE), ls = quantile(ls, .99, na.rm = TRUE), irv = quantile(iv, .05, na.rm = TRUE),
  psychsyn = quantile(ps, .05, na.rm = TRUE), ent = quantile(ent, .05, na.rm = TRUE), vr = quantile(vr, .05, na.rm = TRUE),
  mapdev = quantile(mdd, .05, na.rm = TRUE), twin = quantile(tw, .95, na.rm = TRUE))
cat('PARAM-240 calibration done\n'); flush.console()
ppsi <- read.csv('psi_param240_results.csv', stringsAsFactors = FALSE)
ppsi$bkey <- paste(ppsi$rate, ppsi$rep, sep = '|')
pbench <- ppsi[!duplicated(ppsi$bkey), c('bkey', 'alpha_0', 'mtheta_0')]
ppsi$ckey <- paste(ppsi$pattern, ppsi$rate, ppsi$rep, sep = '|')
punsc <- ppsi[, c('ckey', 'alpha_c', 'mtheta_c')]
classic5 <- c('lz_std', 'ls', 'irv', 'md', 'psychsyn')
pats1 <- c('ai_coherent', 'ai_coherent_k15', 'ai_persona', 'ai_persona_k1', 'none')
rates <- c(0.10, 0.20, 0.30); nRep1 <- 5
pf <- 'study2param_240_partial.csv'; pfe <- 'study2param_240_extras_partial.csv'; pfd <- 'study2param_240_e2e_partial.csv'; pfs <- 'study2param_240_sum_partial.csv'
doneC <- character(0)
if (file.exists(pfe)) { pv <- read.csv(pfe, stringsAsFactors = FALSE); doneC <- unique(pv$key); cat('resume PARAM-240:', length(doneC), 'cells\n') }
clean_cache <- list()
for (pi_ in seq_along(pats1)) for (ri_ in seq_along(rates)) for (rep in 1:nRep1) {
  bs <- ri_ * 100000 + rep * 100
  dgp1 <- dgp(n1, J1, K1, seed = bs)
  if (pats1[pi_] == 'none') { truth <- rep(0, n1); ierIdx <- integer(0); Xc <- dgp1$X }
  else {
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
  }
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
      e2 <- e2e_cell(bt, Xc, truth, classic5, items1)
      bkey <- paste(rates[ri_], rep, sep = '|'); br <- pbench[pbench$bkey == bkey, ]
      e2$alpha_0 <- br$alpha_0; e2$mtheta_0 <- br$mtheta_0
      ur <- punsc[punsc$ckey == ckey, ]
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
  if (rep == nRep1) { cat('PARAM-240:', pi_, '/', length(pats1), pats1[pi_], 'rate', ri_, 'rep', rep, '|', format(Sys.time()), '\n'); flush.console() }
}
cat('\nPARAM-240 END', format(Sys.time()), '| elapsed:', round(as.numeric(difftime(Sys.time(), t_start, units = 'mins')), 1), 'min\n')
