# Diagnostics for the review: twin/MD .000 mechanism, psychsyn degeneracy, merge reconciliation
.libPaths(c('C:/Users/zhaod/AppData/Local/R/win-library/4.6', 'C:/Program Files/R/R-4.6.1/library'))
suppressPackageStartupMessages(library(ltm))
BASE <- 'C:/Users/zhaod/OneDrive/Desktop/temp/20261223_pi_tau'
setwd(file.path(BASE, 'pistar', 'results'))

cat('=== 1. twin NA mechanism (constant rows) ===\n')
X <- matrix(sample(0:6, 500 * 10, TRUE), 500, 10)
X[1, ] <- 3; X[2, ] <- 3; X[3, ] <- 5   # three constant rows (two identical)
R <- suppressWarnings(cor(t(X))); diag(R) <- 0
tw <- apply(abs(R), 1, max, na.rm = TRUE)
cat('twin scores for constant rows 1-3:', tw[1], tw[2], tw[3], '\n')
cat('NA cells in cor matrix:', sum(is.na(R)), '| row1 all-NA:', all(is.na(R[1, -1])), '\n')
cat('=> constant rows: cor undefined -> na.rm max gives', ifelse(all(is.na(R[1, -1])), '-Inf (unflagged)', 'other'), '\n')

cat('\n=== 2. MD dilution for straightline (analytic) ===\n')
J <- 240; rbar <- .30; sd1 <- 1.5
md_shift <- 3.5^2 / (sd1^2 * (1 + (J - 1) * rbar))
cat('MD of an all-floor vector (uniform shift) with J=240, r=.30, sd=1.5:', round(md_shift, 1), '\n')
cat('95th pct of chi2(', J, '):', round(qchisq(.95, J), 1), '=> uniform shift is FAR below threshold\n')
cat('(for contrast, at J=40: MD =', round(3.5^2 / (sd1^2 * (1 + 39 * rbar)), 1), 'vs chi2 pct', round(qchisq(.95, 40), 1), ')\n')

cat('\n=== 3. psychsyn degeneracy: count item pairs with |r| >= .50 ===\n')
load(file.path(BASE, 'mirtverse', 'data', 'hexaco_items.rda'))
load(file.path(BASE, 'mirtverse', 'data', 'hexaco_real.rda'))
ids40 <- hexaco_items$item[seq(1, 240, by = 6)]
ids240 <- hexaco_items$item
revmap <- setNames(hexaco_items$reverse, hexaco_items$item)
rc <- function(X) { out <- X; for (cn in colnames(out)) if (isTRUE(revmap[[cn]])) out[, cn] <- 8 - out[, cn]; out }
us <- hexaco_real$country == 'United States'
h1 <- rc(hexaco_real[us, ids40]); h0 <- as.matrix(h1 - 1)
ok <- complete.cases(h0); h0 <- h0[ok, ]
set.seed(9999); ref40 <- h0[sample(1:nrow(h0), 500), ]
R40 <- cor(ref40); p40 <- sum(upper.tri(R40) & abs(R40) >= .5)
cat('40-item reference: pairs |r|>=.5:', p40, 'of', 40 * 39 / 2, '\n')
h240 <- rc(hexaco_real[us, ids240]); h0240 <- as.matrix(h240 - 1)
ok2 <- complete.cases(h0240); h0240 <- h0240[ok2, ]
ref240 <- h0240[sample(1:nrow(h0240), 500), ]
R240 <- cor(ref240); p240 <- sum(upper.tri(R240) & abs(R240) >= .5)
cat('240-item reference: pairs |r|>=.5:', p240, 'of', 240 * 239 / 2, '\n')

cat('\n=== 4. merge reconciliation (2697 vs 2718) ===\n')
r40 <- read.csv('study2_results.csv', stringsAsFactors = FALSE)
r240 <- read.csv('study2_240_results.csv', stringsAsFactors = FALSE)
cat('40: NA f1 by method:\n'); print(table(r40$method[is.na(r40$f1)]))
cat('240: NA f1 by method:\n'); print(table(r240$method[is.na(r240$f1)]))
cat('240: NA f1 rows by pattern:\n'); print(table(r240$pattern[is.na(r240$f1)]))
k40 <- do.call(paste, c(r40[, c('pattern', 'rate', 'rep', 'method')], sep = '|'))
k240 <- do.call(paste, c(r240[, c('pattern', 'rate', 'rep', 'method')], sep = '|'))
cat('key sets identical:', setequal(k40, k240), '\n')
common <- intersect(k40[!is.na(r40$f1)], k240[!is.na(r240$f1)])
cat('both non-NA f1:', length(common), '(log said 2697)\n')

cat('\n=== 5. structural cap on F1 given calibration budget ===\n')
capf <- function(b, pi_) { rr <- min(1, b / pi_); 2 * rr / (1 + rr) }
fl40 <- tapply(r40$flagRate[r40$pattern == 'none'], r40$method[r40$pattern == 'none'], function(x) if (all(is.na(x))) NA else mean(x, na.rm = TRUE))
for (m in c('lz_std', 'lz_high', 'lz_cv', 'u3poly', 'gnormedpg', 'md', 'ls', 'irv', 'psychsyn', 'ent_low', 'vr_low', 'mapdev_low', 'twin_high')) {
  b <- fl40[[m]]; if (is.na(b)) b <- .05
  cat(sprintf('  %-11s budget=%.3f  cap@pi=.1: %.3f  cap@.2: %.3f  cap@.3: %.3f\n', m, b, capf(b, .1), capf(b, .2), capf(b, .3)))
}
