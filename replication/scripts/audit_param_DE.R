# Sections D + E: param-240 detection table (if present) + unscreened Psi (creates psi_param240_results.csv)
.libPaths(c('C:/Users/zhaod/AppData/Local/R/win-library/4.6', 'C:/Program Files/R/R-4.6.1/library', 'C:/Users/zhaod/AppData/Local/R/win-library/4.3'))
suppressPackageStartupMessages(library(ltm))
BASE <- 'C:/Users/zhaod/OneDrive/Desktop/temp/20261223_pi_tau'
setwd(file.path(BASE, 'pistar', 'results'))
methods <- c('lz_std', 'lz_high', 'lz_cv', 'u3poly', 'gnormedpg', 'md', 'ls', 'irv', 'psychsyn', 'ent_low', 'vr_low', 'mapdev_low', 'twin_high')

cat('=== D. param-240 detection (mean F1 by pattern x method) ===\n')
if (file.exists('study2param_240_partial.csv')) {
  p <- read.csv('study2param_240_partial.csv', stringsAsFactors = FALSE); p$f1[is.na(p$f1)] <- 0
  mp <- tapply(p$f1, list(p$pattern, p$method), mean)
  print(round(mp[, methods], 3))
} else cat('partial missing (param re-run pending) — skipped\n')

cat('\n=== E. param-240 unscreened Psi ===\n')
txt <- readLines(file.path(BASE, 'pistar', 'pistar_analysis.R'), warn = FALSE)
.s <- grep('^## ---------------- Part 1', txt); .e <- grep('^## ---------------- Part 2', txt)
eval(parse(text = paste(txt[(.s):(.e - 1)], collapse = '\n')))
alpha_fun <- function(X) { Xc <- cov(X); k <- ncol(X)
  if (k < 2) return(NA_real_); tv <- sum(Xc); if (tv <= 0) return(NA_real_)
  (k / (k - 1)) * (1 - sum(diag(Xc)) / tv) }
J1 <- 240; K1 <- 5; n1 <- 500
ref1 <- dgp(n1, J1, K1, seed = 999)
items1 <- grm_fit_items(ref1$X)
cat('reference ready\n'); flush.console()
pats1 <- c('ai_coherent', 'ai_coherent_k15', 'ai_persona', 'ai_persona_k1', 'none')
rates <- c(0.10, 0.20, 0.30); nRep1 <- 5
clean_cache <- list()
rows <- list(); r <- 0
for (pi_ in seq_along(pats1)) for (ri_ in seq_along(rates)) for (rep in 1:nRep1) {
  bs <- ri_ * 100000 + rep * 100
  dgp1 <- dgp(n1, J1, K1, seed = bs)
  if (pats1[pi_] == 'none') { Xc <- dgp1$X } else {
    set.seed(bs + 1)
    ierIdx <- sort(sample(1:n1, round(rates[ri_] * n1)))
    aiP2 <- array(0, dim = c(n1, J1, K1))
    for (k_ in seq_along(ierIdx)) for (j in 1:J1) {
      cum2 <- plogis(2 * dgp1$a[j] * (dgp1$theta[ierIdx[k_]] - dgp1$b[j, ]))
      aiP2[ierIdx[k_], j, ] <- cum2cat(cum2)
    }
    Xc <- overwrite(dgp1$X, ierIdx, pats1[pi_], bs + pi_ * 7, K1, aiP2 = aiP2, a = dgp1$a, b = dgp1$b)
  }
  bkey <- paste(rates[ri_], rep, sep = '|')
  if (is.null(clean_cache[[bkey]])) clean_cache[[bkey]] <- c(alpha_fun(dgp1$X), mean(sapply(seq_len(n1), function(i) tryCatch(theta_mle(dgp1$X[i, ], items1), error = function(e) NA)), na.rm = TRUE))
  br <- clean_cache[[bkey]]
  ac <- alpha_fun(Xc)
  thc <- mean(sapply(seq_len(n1), function(i) tryCatch(theta_mle(Xc[i, ], items1), error = function(e) NA)), na.rm = TRUE)
  r <- r + 1
  rows[[r]] <- data.frame(pattern = pats1[pi_], rate = rates[ri_], rep = rep,
    alpha_c = ac, mtheta_c = thc, alpha_0 = br[1], mtheta_0 = br[2])
  rows[[r]]$d_alpha <- ac - br[1]; rows[[r]]$d_mtheta <- thc - br[2]
  if (rep == nRep1) { cat(pats1[pi_], 'rate', ri_, 'done |', format(Sys.time()), '\n'); flush.console() }
}
psires <- do.call(rbind, rows)
write.csv(psires, 'psi_param240_results.csv', row.names = FALSE)
cat('\nparam-240 UNSCREENED degradation (mean by pattern x rate):\n')
for (p_ in unique(psires$pattern)) for (rt in c(0.1, 0.2, 0.3)) {
  s <- psires[psires$pattern == p_ & psires$rate == rt, ]
  cat(sprintf('  %-16s %.1f  d_alpha=%+.4f  d_mtheta=%+.4f\n', p_, rt, s$d_alpha, s$d_mtheta))
}
write.csv(aggregate(cbind(d_alpha, d_mtheta) ~ pattern + rate, data = psires, FUN = mean), 'psi_param240_summary.csv', row.names = FALSE)
