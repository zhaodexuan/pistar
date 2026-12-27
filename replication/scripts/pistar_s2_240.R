# =====================================================================
# pistar_s2_240.R — Study 2 at the FULL 240-item IPIP-HEXACO
# Self-building script: extracts the exact Part 1 (functions) and Part 3
# (Study 2: data, calibration, grid) blocks from pistar_analysis.R, so the
# data construction, calibration and battery are verbatim-identical.
# Only differences: (a) all 240 items instead of every-6th 40-item subset;
# (b) output filenames study2_240_*.csv; (c) threshold-NA abort guard;
# (d) cross-scale comparison against the 40-item run (same seeds ->
# identical samples and injections, so the comparison isolates scale).
# No Study 1 here (20-item simulation unchanged in pistar_analysis.R).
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
cat('S2-240 START', format(t_start), '\n'); flush.console()

## ---------------- Part 1: extract functions + Study 2 block ----------------
methods <- c('lz_std', 'lz_high', 'lz_cv', 'u3poly', 'gnormedpg', 'md', 'ls', 'irv', 'psychsyn', 'ent_low', 'vr_low', 'mapdev_low', 'twin_high')
txt <- readLines(file.path(BASE, 'pistar', 'pistar_analysis.R'), warn = FALSE)
start <- grep('^## ---------------- Part 1', txt); end <- grep('^## ---------------- Part 2', txt)
eval(parse(text = paste(txt[(start):(end - 1)], collapse = '\n')))
start <- grep('^## ---------------- Part 3', txt); end <- grep('^## ---------------- Part 4', txt)
s2block <- paste(txt[(start):(end - 1)], collapse = '\n')
s2block <- gsub('ids <- hexaco_items$item[seq(1, 240, by = 6)]', 'ids <- hexaco_items$item', s2block, fixed = TRUE)
s2block <- gsub("'study2_partial.csv'", "'study2_240_partial.csv'", s2block, fixed = TRUE)
s2block <- gsub("'study2_results.csv'", "'study2_240_results.csv'", s2block, fixed = TRUE)
s2block <- gsub("'study2_summary.csv'", "'study2_240_summary.csv'", s2block, fixed = TRUE)
# smoke-mode hooks (identity rewrites in full mode; the smoke generator rewrites
# both sides of these calls so the eval'd block runs a reduced grid):
s2block <- gsub('rates2 <- c(0.10, 0.20, 0.30); nRep2 <- 10; n2 <- 500', 'rates2 <- c(0.10, 0.20, 0.30); nRep2 <- 10; n2 <- 500', s2block, fixed = TRUE)
s2block <- gsub("pats2 <- c('llm_gemma', 'llm_gptoss', 'llm_qwen38', 'llm_qwen35', 'random', 'straightline', 'none')", "pats2 <- c('llm_gemma', 'llm_gptoss', 'llm_qwen38', 'llm_qwen35', 'random', 'straightline', 'none')", s2block, fixed = TRUE)
if (!grepl('ids <- hexaco_items$item\n', s2block, fixed = TRUE)) { cat('ID-SUBSTITUTION FAILED — aborting\n'); quit(status = 1) }
eval(parse(text = s2block))
cat('S2-240 grid complete\n'); flush.console()
if (any(sapply(thr2, is.na))) { cat('THR2 NA DETECTED:', paste(names(thr2)[sapply(thr2, is.na)], collapse = ','), '— aborting to avoid degenerate columns\n'); quit(status = 1) }
cat('thr2 all finite\n'); flush.console()

## ---------------- Part 2: cross-scale comparison vs 40-item run ----------------
if (file.exists('study2_240_results.csv') && file.exists('study2_results.csv')) {
  cat('\n===== CROSS-SCALE COMPARISON: 240-item vs 40-item (same seeds) =====\n')
  new240 <- read.csv('study2_240_results.csv', stringsAsFactors = FALSE)
  old40 <- read.csv('study2_results.csv', stringsAsFactors = FALSE)
  new240$k <- do.call(paste, c(new240[, c('pattern', 'rate', 'rep', 'method')], sep = '|'))
  old40$k <- do.call(paste, c(old40[, c('pattern', 'rate', 'rep', 'method')], sep = '|'))
  mg <- merge(new240[, c('k', 'f1')], old40[, c('k', 'f1')], by = 'k', suffixes = c('.240', '.40'))
  mg <- mg[!is.na(mg$f1.240) & !is.na(mg$f1.40), ]
  mg$dm <- abs(mg$f1.240 - mg$f1.40)
  cat(sprintf('overall: n=%d | mean|dF1|=%.3f | agree(F1>=.3)=%.1f%%\n', nrow(mg), mean(mg$dm), 100 * mean((mg$f1.240 >= 0.3) == (mg$f1.40 >= 0.3))))
  for (m in methods) {
    s <- mg[grepl(paste0('\\|', m, '$'), mg$k), ]
    if (nrow(s) == 0) { cat(sprintf('  %-11s n=0\n', m)); next }
    cat(sprintf('  %-11s n=%4d mean|dF1|=%.3f max|dF1|=%.3f\n', m, nrow(s), mean(s$dm), max(s$dm)))
  }
} else cat('cross-scale compare skipped (needs both full-run files)\n')
cat('\nEND240', format(Sys.time()), '| elapsed:', round(as.numeric(difftime(Sys.time(), t_start, units = 'mins')), 1), 'min\n')
