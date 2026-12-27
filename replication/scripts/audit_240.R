# Audit of the 240-item Study 2 run + side-by-side vs 40-item matrix.
.libPaths(c('C:/Users/zhaod/AppData/Local/R/win-library/4.6', 'C:/Program Files/R/R-4.6.1/library'))
setwd('C:/Users/zhaod/OneDrive/Desktop/temp/20261223_pi_tau/pistar/results')
methods <- c('lz_std', 'lz_high', 'lz_cv', 'u3poly', 'gnormedpg', 'md', 'ls', 'irv', 'psychsyn', 'ent_low', 'vr_low', 'mapdev_low', 'twin_high')

r <- read.csv('study2_240_results.csv', stringsAsFactors = FALSE)
cat('S2-240 rows:', nrow(r), '| expected 2730 | cells:', nrow(unique(r[, c('pattern', 'rate', 'rep')])), '\n')
cat('all cells have 13 methods:', all(table(paste(r$pattern, r$rate, r$rep)) == 13), '\n')
cat('NA-sensitivity rows:', sum(is.na(r$sensitivity)), '(none cells contribute', sum(r$pattern == 'none'), ')\n')
bad <- r[is.na(r$sensitivity) & r$pattern != 'none', ]
if (nrow(bad) > 0) { cat('NA rows outside none:\n'); print(table(bad$method, bad$pattern)) }

none <- r[r$pattern == 'none', ]
fp <- tapply(none$flagRate, none$method, function(x) if (all(is.na(x))) NA else mean(x, na.rm = TRUE))
cat('\n--- S2-240 FPR baseline (none, 30 cells) ---\n')
for (m in methods) cat(sprintf('  %-11s %.3f\n', m, fp[[m]]))

r$f1[is.na(r$f1)] <- 0
m2 <- tapply(r$f1, list(r$pattern, r$method), mean)
ord <- c('llm_gemma', 'llm_gptoss', 'llm_qwen38', 'llm_qwen35', 'random', 'straightline', 'none')
cat('\n--- S2-240 matrix: mean F1 (rate+rep averaged) ---\n')
print(round(m2[ord, methods], 3))

cat('\n--- S2-240 rate curve (llm_gemma) ---\n')
g <- r[r$pattern == 'llm_gemma', ]
print(round(tapply(g$f1, list(g$rate, g$method), mean)[, methods], 3))

cat('\n--- side-by-side: 40-item vs 240-item (llm patterns, mean F1) ---\n')
r40 <- read.csv('study2_results.csv', stringsAsFactors = FALSE)
r40 <- r40[r40$pattern %in% c('llm_gemma', 'llm_gptoss', 'llm_qwen38', 'llm_qwen35'), ]
r40$f1[is.na(r40$f1)] <- 0
m40 <- tapply(r40$f1, list(r40$pattern, r40$method), mean)
llm <- c('llm_gemma', 'llm_gptoss', 'llm_qwen38', 'llm_qwen35')
out <- cbind(m40[llm, methods], m2[llm, methods])
colnames(out) <- c(paste0(methods, '_40'), paste0(methods, '_240'))
print(round(out, 3))
