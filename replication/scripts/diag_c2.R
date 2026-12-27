# C2 diagnostic: v4 vs v5 calibration thresholds + one-cell flag diff
.libPaths(c('C:/Users/zhaod/AppData/Local/R/win-library/4.6', 'C:/Program Files/R/R-4.6.1/library', 'C:/Users/zhaod/AppData/Local/R/win-library/4.3'))
suppressPackageStartupMessages(library(ltm)); suppressPackageStartupMessages(library(PerFit)); suppressPackageStartupMessages(library(careless))
BASE <- 'C:/Users/zhaod/OneDrive/Desktop/temp/20261223_pi_tau'
txt <- readLines(file.path(BASE, 'pistar', 'pistar_analysis.R'), warn = FALSE)
.s <- grep('^## ---------------- Part 1', txt); .e <- grep('^## ---------------- Part 2', txt)
eval(parse(text = paste(txt[(.s):(.e - 1)], collapse = '\n')))   # v4 Part 1 (v4 twin_fun, v4 battery)
cat('v4 Part 1 loaded\n')
# v4-style calibration (exact copy of v4 Part 2 calibration)
ref1 <- dgp(500, 20, 5, seed = 999)
items1 <- grm_fit_items(ref1$X)
thetas1_ref <- sapply(seq_len(500), function(i) theta_mle(ref1$X[i, ], items1))
lz1_ref <- sapply(seq_len(500), function(i) calc_lz(ref1$X[i, ], items1, thetas1_ref[i]))
Er1_ref <- t(sapply(seq_len(500), function(i) item_E(thetas1_ref[i], items1)))
u3_ref <- tryCatch(PerFit::U3poly(as.data.frame(ref1$X), Ncat = 5, IRT.PModel = 'GRM', Ability.PModel = 'EAP')$PFscores[, 1], error = function(e) rep(NA, 500))
gn_ref <- tryCatch(PerFit::Gnormed.poly(as.data.frame(ref1$X), Ncat = 5, IRT.PModel = 'GRM', Ability.PModel = 'EAP')$PFscores[, 1], error = function(e) rep(NA, 500))
md_ref <- tryCatch(mahalanobis(as.data.frame(ref1$X + 1), colMeans(ref1$X + 1), cov(ref1$X + 1) + diag(1e-6, 20)), error = function(e) rep(NA, 500))
ls_ref <- apply(ref1$X + 1, 1, longstring)
iv_ref <- apply(ref1$X + 1, 1, function(r) stats::sd(r, na.rm = TRUE))
ps_ref <- tryCatch({ q <- careless::psychsyn(as.data.frame(ref1$X + 1), critval = 0.50); if (is.data.frame(q)) q[[1]] else as.numeric(q) }, error = function(e) rep(NA, 500))
tw_ref <- twin_fun(ref1$X + 1)
ent_ref <- sapply(seq_len(500), function(i) if (is.na(thetas1_ref[i])) NA else ent_ratio(ref1$X[i, ], items1, thetas1_ref[i]))
vr_ref <- sapply(seq_len(500), function(i) vr_fun(ref1$X[i, ], Er1_ref[i, ]))
mdd_ref <- sapply(seq_len(500), function(i) mapdev_fun(ref1$X[i, ], Er1_ref[i, ]))
lzcv_ref <- calc_lzcv(ref1$X)
thr_v4 <- list(lz = quantile(lz1_ref, 0.05, na.rm = TRUE), lz_high = quantile(lz1_ref, 0.95, na.rm = TRUE),
  lzcv = quantile(lzcv_ref, 0.05, na.rm = TRUE), u3 = quantile(u3_ref, 0.05, na.rm = TRUE), gnormed = quantile(gn_ref, 0.05, na.rm = TRUE),
  md = quantile(md_ref, 0.95, na.rm = TRUE), ls = quantile(ls_ref, 0.99, na.rm = TRUE), irv = quantile(iv_ref, 0.05, na.rm = TRUE),
  psychsyn = quantile(ps_ref, 0.05, na.rm = TRUE), ent = quantile(ent_ref, 0.05, na.rm = TRUE), vr = quantile(vr_ref, 0.05, na.rm = TRUE),
  mapdev = quantile(mdd_ref, 0.05, na.rm = TRUE), twin = quantile(tw_ref, 0.95, na.rm = TRUE))
cat('v4 calibration done\n')
# v5 calibration (patched twin)
source(file.path(BASE, 'pistar', 'pistar_v5_core.R'))
thr_v5 <- calib_s1()$thr
cat('\nthreshold diffs (v5 - v4):\n')
for (nm in names(thr_v4)) cat(sprintf('  %-9s v4=%.4f v5=%.4f d=%+.4f\n', nm, thr_v4[[nm]], thr_v5[[nm]], thr_v5[[nm]] - thr_v4[[nm]]))
# one-cell flag diff on identical data
set.seed(100100)
dgp1 <- dgp(500, 20, 5, seed = 100100)
set.seed(100101)
ierIdx <- sort(sample(1:500, 50))
truth <- rep(0, 500); truth[ierIdx] <- 1
aiP2 <- array(0, dim = c(500, 20, 5)); aiP15 <- array(0, dim = c(500, 20, 5))
for (k_ in seq_along(ierIdx)) for (j in 1:20) {
  cum2 <- plogis(2 * dgp1$a[j] * (dgp1$theta[ierIdx[k_]] - dgp1$b[j, ]))
  aiP2[ierIdx[k_], j, ] <- cum2cat(cum2)
  cum15 <- plogis(1.5 * dgp1$a[j] * (dgp1$theta[ierIdx[k_]] - dgp1$b[j, ]))
  aiP15[ierIdx[k_], j, ] <- cum2cat(cum15)
}
Xc <- overwrite(dgp1$X, ierIdx, 'ai_coherent', 100107, 5, aiP2 = aiP2, aiP15 = aiP15, a = dgp1$a, b = dgp1$b)
bt4 <- battery(as.data.frame(Xc), as.data.frame(Xc + 1), thr_v4, ncat = 5)
bt5 <- battery_v5(as.data.frame(Xc), as.data.frame(Xc + 1), thr_v5, ncat = 5)
cat('\nflag diffs per index (v4 battery+thr_v4 vs v5 battery+thr_v5, identical data):\n')
for (mn in c('lz_std', 'lz_high', 'lz_cv', 'u3poly', 'gnormedpg', 'md', 'ls', 'irv', 'psychsyn', 'ent_low', 'vr_low', 'mapdev_low', 'twin_high')) {
  a <- bt4$flags[[mn]]; b <- bt5$flags[[mn]]
  d <- sum(abs(a - b), na.rm = TRUE) + sum(xor(is.na(a), is.na(b)))
  cat(sprintf('  %-11s ndiff=%d\n', mn, d))
}
cat('\nscore diffs (max abs) per index:\n')
for (mn in names(bt4$scores)) {
  a <- bt4$scores[[mn]]; b <- bt5$scores[[mn]]
  cat(sprintf('  %-11s maxdiff=%s\n', mn, format(max(abs(a - b), na.rm = TRUE))))
}
