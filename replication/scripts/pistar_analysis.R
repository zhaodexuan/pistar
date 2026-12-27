# =====================================================================
# pistar_analysis.R  (v4 — final consolidated, self-contained)
#
# Study 1: simulation (parametric AI adversary spectrum + anchors)
# Study 2: real LLM data (Bulut & Dilek 2026, IPIP-HEXACO, 4 open-weight models)
#
# 13 detectors, all computed from scratch with ltm / PerFit / careless / base R.
# IRT path: per-item observed-category relabeling + per-person MLE theta
#   (robust to category loss under contamination; expectations on the
#   original response scale). PerFit path: original 1-based coding.
#
# Deterministic: all seeds fixed. Reproducible from this file alone.
# =====================================================================

## ---------------- Part 0: setup ----------------
.libPaths(c('C:/Users/zhaod/AppData/Local/R/win-library/4.6', 'C:/Program Files/R/R-4.6.1/library', 'C:/Users/zhaod/AppData/Local/R/win-library/4.3'))
suppressPackageStartupMessages(library(ltm))
suppressPackageStartupMessages(library(PerFit))
suppressPackageStartupMessages(library(careless))
BASE <- 'C:/Users/zhaod/OneDrive/Desktop/temp/20261223_pi_tau'
dir.create(file.path(BASE, 'pistar', 'results'), recursive = TRUE, showWarnings = FALSE)
setwd(file.path(BASE, 'pistar', 'results'))
t_start <- Sys.time()
cat('START', format(t_start), '\n'); flush.console()

## ---------------- Part 1: core functions ----------------

# cumulative -> category probabilities (categories 0..m)
cum2cat <- function(cum) { v <- c(1, cum); p <- v[1:length(cum)] - v[2:(length(cum) + 1)]; c(p, cum[length(cum)]) }

# --- GRM data-generating process (categories 0..K-1) ---
dgp <- function(n, nItem, nCat, seed, a_lo = 1.5, a_hi = 3.5) {
  set.seed(seed)
  a <- runif(nItem, a_lo, a_hi)
  b <- t(apply(matrix(0, nItem, nCat - 1), 1, function(r) sort(rnorm(nCat - 1, 0, 1))))
  theta <- rnorm(n, 0, 1)
  X <- matrix(0, n, nItem)
  for (i in 1:n) for (j in 1:nItem) {
    cum <- plogis(a[j] * (theta[i] - b[j, ]))
    X[i, j] <- sample(0:(nCat - 1), 1, prob = cum2cat(cum))
  }
  list(X = X, a = a, b = b, theta = theta)
}

# --- pattern overwrites (0-based data) ---
overwrite <- function(X, idx, type, seed, nCat, aiP2 = NULL, aiP15 = NULL, a = NULL, b = NULL) {
  set.seed(seed)
  for (i in idx) {
    if (type == 'random') X[i, ] <- sample(0:(nCat - 1), ncol(X), replace = TRUE)
    else if (type == 'straightline') X[i, ] <- sample(0:(nCat - 1), 1)
    else if (type == 'ai_coherent') { for (j in 1:ncol(X)) X[i, j] <- sample(0:(nCat - 1), 1, prob = aiP2[i, j, ]) }
    else if (type == 'ai_coherent_k15') { for (j in 1:ncol(X)) X[i, j] <- sample(0:(nCat - 1), 1, prob = aiP15[i, j, ]) }
    else if (type == 'ai_blur') { for (j in 1:ncol(X)) { if (runif(1) < 0.2) X[i, j] <- sample(0:(nCat - 1), 1) else X[i, j] <- sample(0:(nCat - 1), 1, prob = aiP2[i, j, ]) } }
    else if (type == 'ai_mix') { for (j in 1:ncol(X)) { if (runif(1) < 0.5) X[i, j] <- sample(0:(nCat - 1), 1) else X[i, j] <- sample(0:(nCat - 1), 1, prob = aiP2[i, j, ]) } }
    else if (type %in% c('ai_persona', 'ai_persona_k1')) {
      th_p <- rnorm(1); k_amp <- if (type == 'ai_persona') 2 else 1
      for (j in 1:ncol(X)) { cum <- plogis(k_amp * a[j] * (th_p - b[j, ])); X[i, j] <- sample(0:(nCat - 1), 1, prob = cum2cat(cum)) }
    }
  }
  X
}

# --- per-item observed-category GRM fit (0-based relabeled) ---
# returns: items[[j]] = list(ov = observed values, a, b = thresholds on relabeled scale)
grm_fit_items <- function(data0) {
  J <- ncol(data0)
  obs <- lapply(seq_len(J), function(j) sort(unique(data0[, j])))
  rel <- data0
  for (j in seq_len(J)) rel[, j] <- match(data0[, j], obs[[j]]) - 1
  fit <- suppressWarnings(ltm::grm(as.data.frame(rel)))
  S <- summary(fit)
  theC <- apply(rel, 2, max, na.rm = TRUE)
  items <- vector('list', J)
  for (j in 1:J) {
    cfj <- S$coefficients[[j]]
    items[[j]] <- list(ov = obs[[j]], a = cfj[length(cfj)], b = cfj[1:(length(cfj) - 1)])
  }
  items
}
# per-person MLE theta under the fitted items
theta_mle <- function(xrow, items) {
  f <- function(th) { s <- 0
    for (j in seq_along(items)) {
      it <- items[[j]]
      k <- match(xrow[j], it$ov)
      if (is.na(k)) next
      cum <- plogis(it$a * (th - it$b)); p <- cum2cat(cum); p <- pmax(p, 1e-10)
      s <- s + log(p[k])
    }
    -s }
  optimize(f, c(-4, 4))$minimum
}
# per-item category probabilities over obs values, given theta
item_probs <- function(th, items) lapply(items, function(it) { cum <- plogis(it$a * (th - it$b)); cum2cat(cum) })

# --- standardized person log-likelihood (lz) ---
calc_lz <- function(xrow, items, th) {
  s1 <- 0; s2 <- 0; s3 <- 0
  for (j in seq_along(items)) {
    it <- items[[j]]
    k <- match(xrow[j], it$ov); if (is.na(k)) next
    cum <- plogis(it$a * (th - it$b)); p <- cum2cat(cum); p <- pmax(p, 1e-12); p <- p / sum(p)
    lp <- log(p[k])
    s1 <- s1 + lp; s2 <- s2 + sum(p * log(p)); s3 <- s3 + sum(p * log(p)^2) - sum(p * log(p))^2
  }
  if (s3 > 0) (s1 - s2) / sqrt(s3) else NA
}

# --- cross-validated lz: 3-fold GRM refits, per-person MLE theta under the
#     fold fit (the CV-based lz variant; cvSeed = 125 as before) ---
calc_lzcv <- function(data0, seed = 125, nFolds = 3) {
  n <- nrow(data0)
  out <- rep(NA_real_, n)
  set.seed(seed)
  fold <- sample(rep(1:nFolds, length.out = n))
  for (fd in 1:nFolds) {
    tr <- data0[fold != fd, , drop = FALSE]
    itf <- tryCatch(grm_fit_items(tr), error = function(e) NULL)
    if (is.null(itf)) next
    for (i in which(fold == fd)) {
      th <- tryCatch(theta_mle(data0[i, ], itf), error = function(e) NA)
      out[i] <- if (is.na(th)) NA else tryCatch(calc_lz(data0[i, ], itf, th), error = function(e) NA)
    }
  }
  out
}

# --- expectations on the original scale (CV or full-sample) ---
item_E <- function(th, items) sapply(items, function(it) { cum <- plogis(it$a * (th - it$b)); p <- cum2cat(cum); p <- pmax(p, 1e-12); p <- p / sum(p); sum(it$ov * p) })

longstring <- function(row) { row <- row[!is.na(row)]; if (length(row) == 0) return(0); max(rle(row)$lengths) }
twin_fun <- function(X) { R <- suppressWarnings(cor(t(X))); diag(R) <- 0; apply(abs(R), 1, max, na.rm = TRUE) }
ent_ratio <- function(xrow, items, th) {
  itp <- item_probs(th, items)
  K <- max(sapply(items, function(it) length(it$ov)))
  fx <- tabulate(xrow + 1, nbins = max(xrow, na.rm = TRUE) + 1); fx <- fx / sum(fx)
  hx <- -sum(fx[fx > 0] * log(fx[fx > 0]))
  hm <- mean(sapply(itp, function(p) { p <- pmax(p, 1e-12); p <- p / sum(p); -sum(p[p > 0] * log(p[p > 0])) }))
  if (hm > 0) hx / hm else NA
}
vr_fun <- function(xrow, E_row) { vx <- var(xrow, na.rm = TRUE); vE <- var(round(E_row), na.rm = TRUE); ifelse(vE > 0, vx / vE, NA) }
mapdev_fun <- function(xrow, E_row) mean(abs(xrow - round(E_row)), na.rm = TRUE)

# --- battery: full-sample fit + per-person MLE thetas + 13 detectors ---
battery <- function(data0, data1, thr, ncat) {
  data0 <- as.matrix(data0); data1 <- as.matrix(data1)
  n <- nrow(data0)
  items <- tryCatch(grm_fit_items(data0), error = function(e) NULL)
  thetas <- if (is.null(items)) rep(NA, n) else sapply(seq_len(n), function(i) theta_mle(data0[i, ], items))
  lz <- sapply(seq_len(n), function(i) if (is.na(thetas[i])) NA else calc_lz(data0[i, ], items, thetas[i]))
  Er <- if (is.null(items)) matrix(NA, n, ncol(data0)) else t(sapply(seq_len(n), function(i) if (is.na(thetas[i])) rep(NA, ncol(data0)) else item_E(thetas[i], items)))
  u3 <- tryCatch(PerFit::U3poly(as.data.frame(data0), Ncat = ncat, IRT.PModel = 'GRM', Ability.PModel = 'EAP')$PFscores[, 1], error = function(e) rep(NA, n))
  gn <- tryCatch(PerFit::Gnormed.poly(as.data.frame(data0), Ncat = ncat, IRT.PModel = 'GRM', Ability.PModel = 'EAP')$PFscores[, 1], error = function(e) rep(NA, n))
  md <- tryCatch(mahalanobis(as.data.frame(data1), colMeans(data1), cov(data1) + diag(1e-6, ncol(data1))), error = function(e) rep(NA, n))
  ls <- apply(data1, 1, longstring)
  iv <- apply(data1, 1, function(r) stats::sd(r, na.rm = TRUE))
  ps <- tryCatch({ q <- careless::psychsyn(as.data.frame(data1), critval = 0.50); if (is.data.frame(q)) q[[1]] else as.numeric(q) }, error = function(e) rep(NA, n))
  tw <- twin_fun(data1)
  lzcv <- if (is.null(items)) rep(NA_real_, n) else tryCatch(calc_lzcv(data0), error = function(e) rep(NA_real_, n))
  f <- list()
  f$lz_std <- as.numeric(!is.na(lz) & lz < thr$lz)
  f$lz_high <- as.numeric(!is.na(lz) & lz > thr$lz_high)
  f$u3poly <- as.numeric(!is.na(u3) & u3 < thr$u3)
  f$gnormedpg <- as.numeric(!is.na(gn) & gn < thr$gnormed)
  f$md <- as.numeric(!is.na(md) & md > thr$md)
  f$ls <- as.numeric(!is.na(ls) & ls > thr$ls)
  f$irv <- as.numeric(!is.na(iv) & iv < thr$irv)
  f$psychsyn <- as.numeric(!is.na(ps) & ps < thr$psychsyn)
  f$lz_cv <- as.numeric(!is.na(lzcv) & lzcv < thr$lzcv)
  f$ent_low <- rep(NA_real_, n); f$vr_low <- rep(NA_real_, n); f$mapdev_low <- rep(NA_real_, n)
  if (!is.null(items)) for (i in 1:n) {
    if (!is.na(thetas[i])) {
      ent_i <- ent_ratio(data0[i, ], items, thetas[i])
      f$ent_low[i] <- as.numeric(!is.na(ent_i) & ent_i < thr$ent)
    }
    if (!is.na(Er[i, 1])) {
      vr_i <- vr_fun(data0[i, ], Er[i, ])
      f$vr_low[i] <- as.numeric(!is.na(vr_i) & vr_i < thr$vr)
      f$mapdev_low[i] <- as.numeric(mapdev_fun(data0[i, ], Er[i, ]) < thr$mapdev)
    }
  }
  f$twin_high <- as.numeric(!is.na(tw) & tw > thr$twin)
  f
}
metrics <- function(pred, truth) {
  tp <- sum(pred == 1 & truth == 1, na.rm = TRUE); fp <- sum(pred == 1 & truth == 0, na.rm = TRUE)
  tn <- sum(pred == 0 & truth == 0, na.rm = TRUE); fn <- sum(pred == 0 & truth == 1, na.rm = TRUE)
  sens <- if (tp + fn > 0) tp / (tp + fn) else NA
  spec <- if (tn + fp > 0) tn / (tn + fp) else NA
  prec <- if (tp + fp > 0) tp / (tp + fp) else NA
  f1 <- if (!is.na(prec) && !is.na(sens) && prec + sens > 0) 2 * prec * sens / (prec + sens) else if (!is.na(sens) && !is.na(spec)) 0 else NA
  c(sensitivity = sens, specificity = spec, f1 = f1)
}

## ---------------- Part 2: STUDY 1 (simulation) ----------------
methods <- c('lz_std', 'lz_high', 'lz_cv', 'u3poly', 'gnormedpg', 'md', 'ls', 'irv', 'psychsyn', 'ent_low', 'vr_low', 'mapdev_low', 'twin_high')
pats1 <- c('ai_coherent', 'ai_coherent_k15', 'ai_persona', 'ai_persona_k1', 'ai_blur', 'ai_mix', 'random', 'straightline')
rates <- c(0.10, 0.20, 0.30)
nRep1 <- 30; n1 <- 500; J1 <- 20; K1 <- 5
cat('== Study 1: reference calibration ==\n'); flush.console()
ref1 <- dgp(500, J1, K1, seed = 999)
items1 <- grm_fit_items(ref1$X)
thetas1_ref <- sapply(seq_len(500), function(i) theta_mle(ref1$X[i, ], items1))
lz1_ref <- sapply(seq_len(500), function(i) calc_lz(ref1$X[i, ], items1, thetas1_ref[i]))
Er1_ref <- t(sapply(seq_len(500), function(i) item_E(thetas1_ref[i], items1)))
u3_ref <- tryCatch(PerFit::U3poly(as.data.frame(ref1$X), Ncat = 5, IRT.PModel = 'GRM', Ability.PModel = 'EAP')$PFscores[, 1], error = function(e) rep(NA, 500))
gn_ref <- tryCatch(PerFit::Gnormed.poly(as.data.frame(ref1$X), Ncat = 5, IRT.PModel = 'GRM', Ability.PModel = 'EAP')$PFscores[, 1], error = function(e) rep(NA, 500))
md_ref <- tryCatch(mahalanobis(as.data.frame(ref1$X + 1), colMeans(ref1$X + 1), cov(ref1$X + 1) + diag(1e-6, J1)), error = function(e) rep(NA, 500))
ls_ref <- apply(ref1$X + 1, 1, longstring)
iv_ref <- apply(ref1$X + 1, 1, function(r) stats::sd(r, na.rm = TRUE))
ps_ref <- tryCatch({ q <- careless::psychsyn(as.data.frame(ref1$X + 1), critval = 0.50); if (is.data.frame(q)) q[[1]] else as.numeric(q) }, error = function(e) rep(NA, 500))
tw_ref <- twin_fun(ref1$X + 1)
ent_ref <- sapply(seq_len(500), function(i) if (is.na(thetas1_ref[i])) NA else ent_ratio(ref1$X[i, ], items1, thetas1_ref[i]))
vr_ref <- sapply(seq_len(500), function(i) vr_fun(ref1$X[i, ], Er1_ref[i, ]))
mdd_ref <- sapply(seq_len(500), function(i) mapdev_fun(ref1$X[i, ], Er1_ref[i, ]))
lzcv_ref <- calc_lzcv(ref1$X)
thr1 <- list(lz = quantile(lz1_ref, 0.05, na.rm = TRUE), lz_high = quantile(lz1_ref, 0.95, na.rm = TRUE),
  u3 = quantile(u3_ref, 0.05, na.rm = TRUE), gnormed = quantile(gn_ref, 0.05, na.rm = TRUE),
  md = quantile(md_ref, 0.95, na.rm = TRUE), ls = quantile(ls_ref, 0.99, na.rm = TRUE),
  irv = quantile(iv_ref, 0.05, na.rm = TRUE), psychsyn = quantile(ps_ref, 0.05, na.rm = TRUE),
  ent = quantile(ent_ref, 0.05, na.rm = TRUE), vr = quantile(vr_ref, 0.05, na.rm = TRUE),
  mapdev = quantile(mdd_ref, 0.05, na.rm = TRUE), twin = quantile(tw_ref, 0.95, na.rm = TRUE),
  lzcv = quantile(lzcv_ref, 0.05, na.rm = TRUE))
cat('Study 1 calibration done\n'); flush.console()

pf1 <- 'study1_partial.csv'
rows1 <- list(); r1 <- 0; done1 <- character(0)
if (file.exists(pf1)) { pv <- read.csv(pf1, stringsAsFactors = FALSE); if (nrow(pv) > 0) {
  rows1 <- lapply(seq_len(nrow(pv)), function(i) pv[i, , drop = FALSE]); r1 <- nrow(pv)
  done1 <- paste(pv$pattern, pv$rate, pv$rep, pv$method, sep = '|'); cat('resume Study 1:', r1, 'rows\n') } }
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
  Xc1 <- Xc + 1
  fl <- tryCatch(battery(as.data.frame(Xc), as.data.frame(Xc1), thr1, ncat = 5), error = function(e) { cat('BATTERY ERROR:', conditionMessage(e), '\n'); NULL })
  for (mn in methods) {
    key <- paste(pats1[pi_], rates[ri_], rep, mn, sep = '|')
    if (key %in% done1) next
    if (is.null(fl)) { r1 <- r1 + 1; rows1[[r1]] <- data.frame(pattern = pats1[pi_], rate = rates[ri_], rep = rep, method = mn, sensitivity = NA, specificity = NA, f1 = NA, flagRate = NA) }
    else { m <- metrics(fl[[mn]], truth); f1v <- m['f1']; if (is.na(f1v) && !is.na(m['specificity'])) f1v <- 0
      r1 <- r1 + 1; rows1[[r1]] <- data.frame(pattern = pats1[pi_], rate = rates[ri_], rep = rep, method = mn,
        sensitivity = m['sensitivity'], specificity = m['specificity'], f1 = f1v,
        flagRate = if (all(is.na(fl[[mn]]))) NA else mean(fl[[mn]], na.rm = TRUE)) }
  }
  write.csv(do.call(rbind, rows1), pf1, row.names = FALSE)
  cat('S1:', pi_, '/', length(pats1), pats1[pi_], 'rate', ri_, 'rep', rep, '|', format(Sys.time()), '\n'); flush.console()
}
s1res <- do.call(rbind, rows1)
cat('S1 s1res rows:', nrow(s1res), '\n'); flush.console()
write.csv(s1res, 'study1_results.csv', row.names = FALSE)
s1ok <- s1res; s1ok$f1[is.na(s1ok$f1)] <- 0
s1agg <- tryCatch(aggregate(cbind(sensitivity, specificity, f1) ~ pattern + rate + method, data = s1ok,
  FUN = function(x) if (all(is.na(x))) NA_real_ else mean(x, na.rm = TRUE), na.action = na.pass),
  error = function(e) { cat('S1 agg error:', conditionMessage(e), '\n'); NULL })
if (!is.null(s1agg)) write.csv(s1agg, 'study1_summary.csv', row.names = FALSE)

## ---------------- Part 3: STUDY 2 (real HEXACO data) ----------------
load(file.path(BASE, 'mirtverse', 'data', 'hexaco_items.rda'))
load(file.path(BASE, 'mirtverse', 'data', 'hexaco_real.rda'))
load(file.path(BASE, 'mirtverse', 'data', 'hexaco_llm.rda'))
ids <- hexaco_items$item[seq(1, 240, by = 6)]
revmap <- setNames(hexaco_items$reverse, hexaco_items$item)
rc <- function(X) { out <- X; for (cn in colnames(out)) if (isTRUE(revmap[[cn]])) out[, cn] <- 8 - out[, cn]; out }
us <- hexaco_real$country == 'United States'
hum1 <- rc(hexaco_real[us, ids]); hum0 <- hum1 - 1
llm1 <- list(
  llm_gemma = rc(hexaco_llm[hexaco_llm$model == 'Gemma 4 26B' & hexaco_llm$country == 'United States', ids]),
  llm_gptoss = rc(hexaco_llm[hexaco_llm$model == 'GPT-OSS-120B' & hexaco_llm$country == 'United States', ids]),
  llm_qwen38 = rc(hexaco_llm[hexaco_llm$model == 'Qwen 3.8 27B' & hexaco_llm$country == 'United States', ids]),
  llm_qwen35 = rc(hexaco_llm[hexaco_llm$model == 'Qwen 3.5 122B' & hexaco_llm$country == 'United States', ids]))
llm0 <- lapply(llm1, function(X) X - 1)
okr <- complete.cases(hum0)
hum0 <- as.matrix(hum0[okr, ]); hum1 <- as.matrix(hum1[okr, ])
llm0 <- lapply(llm0, as.matrix); llm1 <- lapply(llm1, as.matrix)
cat('complete-case pool:', nrow(hum0), 'humans | llm:', paste(sapply(llm0, nrow), collapse = '/'), '\n'); flush.console()
cat('== Study 2: reference calibration ==\n'); flush.console()
set.seed(9999)
ridx <- sort(sample(1:nrow(hum0), 500))
refd0 <- hum0[ridx, ]; refd1 <- hum1[ridx, ]
items2 <- grm_fit_items(refd0)
thetas2_ref <- sapply(seq_len(500), function(i) theta_mle(refd0[i, ], items2))
lz2_ref <- sapply(seq_len(500), function(i) calc_lz(refd0[i, ], items2, thetas2_ref[i]))
Er2_ref <- t(sapply(seq_len(500), function(i) item_E(thetas2_ref[i], items2)))
u3_ref <- tryCatch(PerFit::U3poly(as.data.frame(refd0), Ncat = 7, IRT.PModel = 'GRM', Ability.PModel = 'EAP')$PFscores[, 1], error = function(e) rep(NA, 500))
gn_ref <- tryCatch(PerFit::Gnormed.poly(as.data.frame(refd0), Ncat = 7, IRT.PModel = 'GRM', Ability.PModel = 'EAP')$PFscores[, 1], error = function(e) rep(NA, 500))
md_ref <- tryCatch(mahalanobis(as.data.frame(refd1), colMeans(refd1), cov(refd1) + diag(1e-6, ncol(refd1))), error = function(e) rep(NA, 500))
ls_ref <- apply(refd1, 1, longstring)
iv_ref <- apply(refd1, 1, function(r) stats::sd(r, na.rm = TRUE))
ps_ref <- tryCatch({ q <- careless::psychsyn(refd1, critval = 0.50); if (is.data.frame(q)) q[[1]] else as.numeric(q) }, error = function(e) rep(NA, 500))
tw_ref <- twin_fun(refd1)
ent_ref <- sapply(seq_len(500), function(i) if (is.na(thetas2_ref[i])) NA else ent_ratio(refd0[i, ], items2, thetas2_ref[i]))
vr_ref <- sapply(seq_len(500), function(i) vr_fun(refd0[i, ], Er2_ref[i, ]))
mdd_ref <- sapply(seq_len(500), function(i) mapdev_fun(refd0[i, ], Er2_ref[i, ]))
lzcv_ref <- calc_lzcv(refd0)
thr2 <- list(lz = quantile(lz2_ref, 0.05, na.rm = TRUE), lz_high = quantile(lz2_ref, 0.95, na.rm = TRUE),
  u3 = quantile(u3_ref, 0.05, na.rm = TRUE), gnormed = quantile(gn_ref, 0.05, na.rm = TRUE),
  md = quantile(md_ref, 0.95, na.rm = TRUE), ls = quantile(ls_ref, 0.99, na.rm = TRUE),
  irv = quantile(iv_ref, 0.05, na.rm = TRUE), psychsyn = quantile(ps_ref, 0.05, na.rm = TRUE),
  ent = quantile(ent_ref, 0.05, na.rm = TRUE), vr = quantile(vr_ref, 0.05, na.rm = TRUE),
  mapdev = quantile(mdd_ref, 0.05, na.rm = TRUE), twin = quantile(tw_ref, 0.95, na.rm = TRUE),
  lzcv = quantile(lzcv_ref, 0.05, na.rm = TRUE))
cat('Study 2 calibration done\n'); flush.console()

pats2 <- c('llm_gemma', 'llm_gptoss', 'llm_qwen38', 'llm_qwen35', 'random', 'straightline', 'none')
rates2 <- c(0.10, 0.20, 0.30); nRep2 <- 10; n2 <- 500
pf2 <- 'study2_partial.csv'
rows2 <- list(); r2 <- 0; done2 <- character(0)
if (file.exists(pf2)) { pv <- read.csv(pf2, stringsAsFactors = FALSE); if (nrow(pv) > 0) {
  rows2 <- lapply(seq_len(nrow(pv)), function(i) pv[i, , drop = FALSE]); r2 <- nrow(pv)
  done2 <- paste(pv$pattern, pv$rate, pv$rep, pv$method, sep = '|'); cat('resume Study 2:', r2, 'rows\n') } }
for (pi_ in seq_along(pats2)) for (ri_ in seq_along(rates2)) for (rep in 1:nRep2) {
  bs <- ri_ * 100000 + rep * 100
  set.seed(bs); bidx <- sort(sample(1:nrow(hum0), n2))
  b0 <- hum0[bidx, ]; b1 <- hum1[bidx, ]
  if (pats2[pi_] == 'none') { truth <- rep(0, n2); c0 <- b0; c1 <- b1 }
  else {
    set.seed(bs + 1); ierIdx <- sort(sample(1:n2, round(rates2[ri_] * n2)))
    truth <- rep(0, n2); truth[ierIdx] <- 1
    c0 <- b0; c1 <- b1
    if (pats2[pi_] %in% c('random', 'straightline')) {
      set.seed(bs + pi_ * 7)
      for (i in ierIdx) { if (pats2[pi_] == 'random') c0[i, ] <- sample(0:6, ncol(c0), replace = TRUE) else c0[i, ] <- sample(0:6, 1); c1[i, ] <- c0[i, ] + 1 }
    } else {
      set.seed(bs + pi_ * 7); ai_rows <- sample(1:nrow(llm0[[pats2[pi_]]]), length(ierIdx), replace = FALSE)
      for (k in seq_along(ierIdx)) { c0[ierIdx[k], ] <- llm0[[pats2[pi_]]][ai_rows[k], ]; c1[ierIdx[k], ] <- llm1[[pats2[pi_]]][ai_rows[k], ] }
    }
  }
  fl <- tryCatch(battery(as.data.frame(c0), as.data.frame(c1), thr2, ncat = 7), error = function(e) { cat('BATTERY ERROR:', conditionMessage(e), '\n'); NULL })
  for (mn in methods) {
    key <- paste(pats2[pi_], rates2[ri_], rep, mn, sep = '|')
    if (key %in% done2) next
    if (is.null(fl)) { r2 <- r2 + 1; rows2[[r2]] <- data.frame(pattern = pats2[pi_], rate = rates2[ri_], rep = rep, method = mn, sensitivity = NA, specificity = NA, f1 = NA, flagRate = NA) }
    else { m <- metrics(fl[[mn]], truth); f1v <- m['f1']; if (is.na(f1v) && !is.na(m['specificity'])) f1v <- 0
      r2 <- r2 + 1; rows2[[r2]] <- data.frame(pattern = pats2[pi_], rate = rates2[ri_], rep = rep, method = mn,
        sensitivity = m['sensitivity'], specificity = m['specificity'], f1 = f1v,
        flagRate = if (all(is.na(fl[[mn]]))) NA else mean(fl[[mn]], na.rm = TRUE)) }
  }
  write.csv(do.call(rbind, rows2), pf2, row.names = FALSE)
  cat('S2:', pi_, '/', length(pats2), pats2[pi_], 'rate', ri_, 'rep', rep, '|', format(Sys.time()), '\n'); flush.console()
}
s2res <- do.call(rbind, rows2)
write.csv(s2res, 'study2_results.csv', row.names = FALSE)
s2ok <- s2res; s2ok$f1[is.na(s2ok$f1)] <- 0
s2agg <- tryCatch(aggregate(cbind(sensitivity, specificity, f1) ~ pattern + rate + method, data = s2ok,
  FUN = function(x) if (all(is.na(x))) NA_real_ else mean(x, na.rm = TRUE), na.action = na.pass),
  error = function(e) { cat('S2 agg error:', conditionMessage(e), '\n'); NULL })
if (!is.null(s2agg)) write.csv(s2agg, 'study2_summary.csv', row.names = FALSE)

## ---------------- Part 4: comparison with previous exploratory results ----------------
cat('\n===== COMPARISON with previous exploratory runs =====\n')
R_old <- file.path(BASE, 'archive', 'ai_ier_results'); D_old <- file.path(BASE, 'archive', 'realdata_v2')
cmp_one <- function(newdf, olddf, old_label, new_keys, old_keys) {
  if (is.character(olddf)) { olddf <- tryCatch(read.csv(olddf, stringsAsFactors = FALSE), error = function(e) NULL)
    if (is.null(olddf)) return(cat(old_label, ': old file missing/unreadable\n')) }
  nd <- newdf; nd$k <- do.call(paste, c(nd[new_keys], sep = '|'))
  od <- olddf; od$k <- do.call(paste, c(od[old_keys], sep = '|'))
  mg <- merge(nd[, c('k', 'f1')], od[, c('k', 'f1')], by = 'k', suffixes = c('.new', '.old'))
  mg <- mg[!is.na(mg$f1.new) & !is.na(mg$f1.old), ]
  if (nrow(mg) == 0) return(cat(old_label, ': no comparable cells\n'))
  d <- abs(mg$f1.new - mg$f1.old)
  cat(sprintf('%s: n=%d | max|dF1|=%.3f | mean|dF1|=%.3f | agree(F1>=.3)=%.1f%%\n',
    old_label, nrow(mg), max(d), mean(d), 100 * mean((mg$f1.new >= 0.3) == (mg$f1.old >= 0.3))))
  bad <- mg[d > 0.15, ]
  if (nrow(bad) > 0) { cat('  cells with |dF1| > .15:\n'); print(head(bad[order(-abs(bad$f1.new - bad$f1.old)), ], 8)) }
}
cat('\n-- Study 1 --\n')
cmp_one(s1res, file.path(R_old, 'baselines_per_rep.csv'), 'baselines',
  c('pattern', 'rate', 'rep', 'method'), c('pattern', 'rate', 'rep', 'method'))
cmp_one(s1res, file.path(R_old, 'overcons_per_rep.csv'), 'overcons',
  c('pattern', 'rate', 'rep', 'method'), c('pattern', 'rate', 'rep', 'method'))
cat('\n-- Study 2 --\n')
cmp_one(s2res, file.path(D_old, 'v2_per_rep.csv'), 'v2',
  c('pattern', 'rate', 'rep', 'method'), c('pattern', 'rate', 'rep', 'method'))
cat('\nEND', format(Sys.time()), '| elapsed:', round(as.numeric(difftime(Sys.time(), t_start, units = 'mins')), 1), 'min\n')
