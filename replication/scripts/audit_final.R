.libPaths(c('C:/Users/zhaod/AppData/Local/R/win-library/4.6', 'C:/Program Files/R/R-4.6.1/library', 'C:/Users/zhaod/AppData/Local/R/win-library/4.3'))
setwd('C:/Users/zhaod/OneDrive/Desktop/temp/20261223_pi_tau/pistar/results')
methods <- c('lz_std', 'lz_high', 'lz_cv', 'u3poly', 'gnormedpg', 'md', 'ls', 'irv', 'psychsyn', 'ent_low', 'vr_low', 'mapdev_low', 'twin_high')

r1 <- read.csv('study1_results.csv', stringsAsFactors = FALSE)
r2 <- read.csv('study2_results.csv', stringsAsFactors = FALSE)
cat('S1 rows:', nrow(r1), '| expected:', 8 * 3 * 30 * 13, '\n')
cat('S2 rows:', nrow(r2), '| expected:', 7 * 3 * 10 * 13, '\n')
cat('S1 cells:', nrow(unique(r1[, c('pattern', 'rate', 'rep')])), '| S2 cells:', nrow(unique(r2[, c('pattern', 'rate', 'rep')])), '\n')
cat('S1 methods/cell OK:', all(table(paste(r1$pattern, r1$rate, r1$rep)) == 13), '| S2:', all(table(paste(r2$pattern, r2$rate, r2$rep)) == 13), '\n')
cat('S1 all-NA rows (battery fail):', sum(is.na(r1$sensitivity)), '| S2:', sum(is.na(r2$sensitivity)), '\n')

cat('\n--- Study 2 FPR baseline (none cells, mean flagRate over 30 cells) ---\n')
none <- r2[r2$pattern == 'none', ]
fp <- tapply(none$flagRate, none$method, function(x) if (all(is.na(x))) NA else mean(x, na.rm = TRUE))
print(round(fp[methods], 3))

cat('\n--- Study 2 matrix: mean F1 by pattern x method (rate+rep averaged) ---\n')
r2$f1[is.na(r2$f1)] <- 0
m2 <- tapply(r2$f1, list(r2$pattern, r2$method), mean)
ord2 <- c('llm_gemma', 'llm_gptoss', 'llm_qwen38', 'llm_qwen35', 'random', 'straightline', 'none')
print(round(m2[ord2, methods], 3))

cat('\n--- Study 2 rate curve (llm_gemma: mean F1 by rate x method) ---\n')
g <- r2[r2$pattern == 'llm_gemma', ]
mg <- tapply(g$f1, list(g$rate, g$method), mean)
print(round(mg[, methods], 3))

cat('\n--- Study 1 matrix: mean F1 by pattern x method ---\n')
r1$f1[is.na(r1$f1)] <- 0
m1 <- tapply(r1$f1, list(r1$pattern, r1$method), mean)
print(round(m1[, methods], 3))
