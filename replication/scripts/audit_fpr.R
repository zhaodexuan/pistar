.libPaths(c('C:/Users/zhaod/AppData/Local/R/win-library/4.6', 'C:/Program Files/R/R-4.6.1/library'))
setwd('C:/Users/zhaod/OneDrive/Desktop/temp/20261223_pi_tau/pistar/results')
methods <- c('lz_std', 'lz_high', 'lz_cv', 'u3poly', 'gnormedpg', 'md', 'ls', 'irv', 'psychsyn', 'ent_low', 'vr_low', 'mapdev_low', 'twin_high')
r2 <- read.csv('study2_results.csv', stringsAsFactors = FALSE)
none <- r2[r2$pattern == 'none', ]
fp <- tapply(none$flagRate, none$method, function(x) if (all(is.na(x))) NA else mean(x, na.rm = TRUE))
cat('FPR baseline (none, mean over 30 cells):\n')
for (m in methods) cat(sprintf('  %-11s %.3f\n', m, fp[[m]]))
cat('\nS2 NA-sensitivity rows outside none cells:\n')
bad <- r2[is.na(r2$sensitivity) & r2$pattern != 'none', ]
print(bad[, c('pattern', 'rate', 'rep', 'method')], row.names = FALSE)
