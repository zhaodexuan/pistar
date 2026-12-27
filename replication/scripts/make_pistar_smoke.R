# Generates a reduced copy of pistar_analysis.R for smoke testing.
# Uses substring gsub (fixed = TRUE) and reports whether each pattern was found,
# so silent substitution failures cannot happen again.
txt <- paste(readLines('C:/Users/zhaod/OneDrive/Desktop/temp/20261223_pi_tau/pistar/pistar_analysis.R', warn = FALSE), collapse = '\n')
subs <- list(
  c('nRep1 <- 30; n1 <- 500; J1 <- 20; K1 <- 5', 'nRep1 <- 2; n1 <- 500; J1 <- 20; K1 <- 5'),
  c('rates2 <- c(0.10, 0.20, 0.30); nRep2 <- 10; n2 <- 500', 'rates2 <- c(0.10, 0.20, 0.30); nRep2 <- 1; n2 <- 150'),
  c("pats2 <- c('llm_gemma', 'llm_gptoss', 'llm_qwen38', 'llm_qwen35', 'random', 'straightline', 'none')",
    "pats2 <- c('llm_gemma', 'random', 'none')"))
for (s in subs) {
  hit <- grepl(s[1], txt, fixed = TRUE)
  if (!hit) cat('MISSING SUB PATTERN:', s[1], '\n')
  txt <- gsub(s[1], s[2], txt, fixed = TRUE)
}
for (f in c('study1_partial.csv', 'study1_results.csv', 'study1_summary.csv', 'study2_partial.csv', 'study2_results.csv', 'study2_summary.csv')) {
  txt <- gsub(f, paste0('smoke_', f), txt, fixed = TRUE)
}
writeLines(txt, 'C:/Users/zhaod/OneDrive/Desktop/temp/20261223_pi_tau/pistar/pistar_smoke.R', useBytes = TRUE)
sm <- readLines('C:/Users/zhaod/OneDrive/Desktop/temp/20261223_pi_tau/pistar/pistar_smoke.R', warn = FALSE)
for (m in c('theta_mle', 'calc_lzcv', 'ncat = 5', 'ncat = 7', 'BATTERY ERROR',
            'nRep2 <- 1; n2 <- 150', "pats2 <- c('llm_gemma', 'random', 'none')")) {
  cat('marker [', m, '] : ', any(grepl(m, sm, fixed = TRUE)), '\n', sep = '')
}
cat('smoke written\n')
