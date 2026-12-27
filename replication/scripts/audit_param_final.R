setwd('C:/Users/zhaod/OneDrive/Desktop/temp/20261223_pi_tau/pistar/results')
methods <- c('lz_std', 'lz_high', 'lz_cv', 'u3poly', 'gnormedpg', 'md', 'ls', 'irv', 'psychsyn', 'ent_low', 'vr_low', 'mapdev_low', 'twin_high')
cat('=== param-240 detection (mean F1 by pattern x method) ===\n')
p <- read.csv('study2param_240_partial.csv', stringsAsFactors = FALSE); p$f1[is.na(p$f1)] <- 0
mp <- tapply(p$f1, list(p$pattern, p$method), mean)
print(round(mp[, methods], 3))
cat('\n=== param-240 e2e (fixed calibration; mean by pattern x rule x rate) ===\n')
dD <- read.csv('study2param_240_e2e_partial.csv', stringsAsFactors = FALSE)
dD <- dD[!duplicated(dD$key, fromLast = TRUE), ]
for (p_ in unique(dD$pattern)) {
  cat('---', p_, '---\n')
  for (rn in c('any13', 'classic5')) for (rt in c(0.1, 0.2, 0.3)) {
    x <- dD[dD$pattern == p_ & dD$rule == rn & dD$rate == rt, ]
    if (nrow(x) == 0) next
    cat(sprintf('  %-9s pi=%.1f del=%.3f resid=%.3f hloss=%.3f | unsc: da=%+.4f dm=%+.4f | e2e: da=%+.4f dm=%+.4f\n',
      rn, rt, mean(x$del_rate), mean(x$resid_contam), mean(x$human_loss),
      mean(x$d_alpha_unsc), mean(x$d_mtheta_unsc), mean(x$d_alpha_e2e), mean(x$d_mtheta_e2e)))
  }
}
