# Final wrap-up tables: v5-canonical Table 2/3 values + supplement tables
setwd('C:/Users/zhaod/OneDrive/Desktop/temp/20261223_pi_tau/pistar/results')
methods <- c('lz_std', 'lz_high', 'lz_cv', 'u3poly', 'gnormedpg', 'md', 'ls', 'irv', 'psychsyn', 'ent_low', 'vr_low', 'mapdev_low', 'twin_high')
meanNN <- function(x) if (all(is.na(x))) NA else mean(x, na.rm = TRUE)

## ---- Table 2 (Study 1, v5) ----
d1 <- read.csv('study1_v5_partial.csv', stringsAsFactors = FALSE)
d1 <- d1[!duplicated(d1$key, fromLast = TRUE), ]
d1$f1[is.na(d1$f1)] <- 0
m1 <- tapply(d1$f1, list(d1$pattern, d1$method), mean)
s1 <- tapply(d1$specificity, list(d1$pattern, d1$method), mean)
cat('=== TABLE 2 (v5): mean F1 by pattern x method ===\n')
pats <- c('ai_blur', 'ai_coherent', 'ai_coherent_k15', 'ai_mix', 'ai_persona', 'ai_persona_k1', 'random', 'straightline')
for (p_ in pats) {
  row <- paste(sprintf('%s=%.3f', methods, m1[p_, methods]), collapse = ' ')
  cat(p_, ':', row, '\n')
}
cat('\n=== TABLE 2 drift vs manuscript (manuscript values in comments) ===\n')
# manuscript Table 2 values for diff
ms <- list(
  ai_blur = c(.133, .138, .361, .115, .069, .222, .008, .019, .071, .107, .003, .057, .031),
  ai_coherent = c(.001, .521, .029, .635, .541, .000, .054, .183, .013, .163, .021, .341, .263),
  ai_coherent_k15 = c(.001, .399, .050, .407, .330, .006, .050, .160, .022, .137, .015, .243, .161),
  ai_mix = c(.406, .014, .704, .003, .001, .530, .000, .000, .213, .105, .000, .001, .002),
  ai_persona = c(.000, .537, .024, .639, .549, .000, .055, .180, .014, .162, .015, .336, .259),
  ai_persona_k1 = c(.007, .193, .130, .119, .106, .079, .036, .104, .039, .087, .006, .142, .079),
  random = c(.772, .000, .914, .000, .000, .721, .000, .000, .223, .156, .000, .000, .000),
  straightline = c(.105, .041, .264, .565, .510, .000, .957, .857, .000, .808, .746, .574, .000))
for (p_ in names(ms)) {
  d <- abs(m1[p_, methods] - ms[[p_]])
  if (any(d > .005)) {
    cat(p_, 'DRIFT: ')
    for (j in which(d > .005)) cat(sprintf('%s %.3f->%.3f  ', methods[j], ms[[p_]][j], m1[p_, methods][j]))
    cat('\n')
  }
}

## ---- Table 3 (Study 2-240, v5) ----
d2 <- read.csv('study2_240_v5_partial.csv', stringsAsFactors = FALSE)
d2 <- d2[!duplicated(d2$key, fromLast = TRUE), ]
d2$f1[is.na(d2$f1)] <- 0
m2 <- tapply(d2$f1, list(d2$pattern, d2$method), mean)
cat('\n=== TABLE 3 (v5): mean F1 ===\n')
o2 <- c('llm_gemma', 'llm_gptoss', 'llm_qwen38', 'llm_qwen35', 'random', 'straightline')
for (p_ in o2) {
  row <- paste(sprintf('%s=%.3f', methods, m2[p_, methods]), collapse = ' ')
  cat(p_, ':', row, '\n')
}
ms3 <- list(
  llm_gemma = c(.000, .964, .000, .906, .897, .000, .000, .865, .000, .711, .877, .886, .916),
  llm_gptoss = c(.004, .937, .005, .786, .794, .000, .789, .846, .010, .843, .809, .876, .906),
  llm_qwen38 = c(.017, .740, .018, .448, .452, .000, .218, .817, .003, .668, .724, .835, .887),
  llm_qwen35 = c(.000, .938, .000, .494, .521, .000, .001, .656, .000, .069, .882, .890, .915),
  random = c(.622, .000, .652, .000, .000, .905, .000, .000, .900, .000, .000, .000, .000),
  straightline = c(.028, .503, .030, .911, .886, .000, .951, .865, .000, .834, .942, .880, .000))
cat('\n=== TABLE 3 drift ===\n')
for (p_ in names(ms3)) {
  d <- abs(m2[p_, methods] - ms3[[p_]])
  if (any(d > .005)) {
    cat(p_, 'DRIFT: ')
    for (j in which(d > .005)) cat(sprintf('%s %.3f->%.3f  ', methods[j], ms3[[p_]][j], m2[p_, methods][j]))
    cat('\n')
  }
}

## ---- Supplement: per-rate F1 (S2-240) ----
cat('\n=== SUPP: S2-240 per-rate mean F1 ===\n')
ar2 <- aggregate(f1 ~ pattern + rate + method, data = d2, FUN = mean)
write.csv(ar2, 'supp_s2240_perrate.csv', row.names = FALSE)
## ---- Supplement: rep-level SD (S2-240) ----
sd2 <- tapply(d2$f1, list(d2$pattern, d2$rate, d2$method), sd)
cat('\n=== SUPP: rep-SD example (llm_gemma u3poly) ===\n')
print(round(sd2['llm_gemma', , 'u3poly'], 3))
write.csv(as.data.frame(as.table(sd2)), 'supp_s2240_repSD.csv', row.names = FALSE)
## ---- Supplement: AUC summaries ----
aE1 <- read.csv('study1_v5_auc_summary.csv', stringsAsFactors = FALSE)
aE2 <- read.csv('study2_240_v5_auc_summary.csv', stringsAsFactors = FALSE)
cat('\nS1 auc summary rows:', nrow(aE1), '| S2-240 auc rows:', nrow(aE2), '\n')
## ---- Supplement: 40-item matrix ----
d40 <- read.csv('study2_results.csv', stringsAsFactors = FALSE)
d40 <- d40[!duplicated(paste(d40$pattern, d40$rate, d40$rep, d40$method), fromLast = TRUE), ]
d40$f1[is.na(d40$f1)] <- 0
m40 <- tapply(d40$f1, list(d40$pattern, d40$method), mean)
cat('\n=== SUPP: 40-item matrix (mean F1) ===\n')
for (p_ in o2) {
  row <- paste(sprintf('%s=%.3f', methods, m40[p_, methods]), collapse = ' ')
  cat(p_, ':', row, '\n')
}
write.csv(as.data.frame(as.table(m40)), 'supp_s40_matrix.csv', row.names = FALSE)
write.csv(as.data.frame(as.table(m1)), 'supp_s1_matrix.csv', row.names = FALSE)
write.csv(as.data.frame(as.table(m2)), 'supp_s2240_matrix.csv', row.names = FALSE)
