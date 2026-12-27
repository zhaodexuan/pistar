# Generates a reduced copy of pistar_s2_240.R for smoke testing.
# Grid parameters live inside the runtime-extracted s2block, so the smoke
# generator rewrites the two hook gsub calls (both sides) in pistar_s2_240.R.
# Filenames: a single prefix rewrite "'study2_240_" -> "'smoke2_240_" covers
# partial/results/summary AND leaves the 40-item compare reference untouched.
txt <- paste(readLines('C:/Users/zhaod/OneDrive/Desktop/temp/20261223_pi_tau/pistar/pistar_s2_240.R', warn = FALSE), collapse = '\n')
subs <- list(
  c("s2block <- gsub('rates2 <- c(0.10, 0.20, 0.30); nRep2 <- 10; n2 <- 500', 'rates2 <- c(0.10, 0.20, 0.30); nRep2 <- 10; n2 <- 500', s2block, fixed = TRUE)",
    "s2block <- gsub('rates2 <- c(0.10, 0.20, 0.30); nRep2 <- 10; n2 <- 500', 'rates2 <- c(0.10, 0.20, 0.30); nRep2 <- 1; n2 <- 150', s2block, fixed = TRUE)"),
  c("s2block <- gsub(\"pats2 <- c('llm_gemma', 'llm_gptoss', 'llm_qwen38', 'llm_qwen35', 'random', 'straightline', 'none')\", \"pats2 <- c('llm_gemma', 'llm_gptoss', 'llm_qwen38', 'llm_qwen35', 'random', 'straightline', 'none')\", s2block, fixed = TRUE)",
    "s2block <- gsub(\"pats2 <- c('llm_gemma', 'llm_gptoss', 'llm_qwen38', 'llm_qwen35', 'random', 'straightline', 'none')\", \"pats2 <- c('llm_gemma', 'none')\", s2block, fixed = TRUE)"))
for (s in subs) {
  hit <- grepl(s[1], txt, fixed = TRUE)
  if (!hit) cat('MISSING SUB PATTERN:', s[1], '\n')
  txt <- gsub(s[1], s[2], txt, fixed = TRUE)
}
txt <- gsub("'study2_240_", "'smoke2_240_", txt, fixed = TRUE)
writeLines(txt, 'C:/Users/zhaod/OneDrive/Desktop/temp/20261223_pi_tau/pistar/pistar_s2_240_smoke.R', useBytes = TRUE)
sm <- paste(readLines('C:/Users/zhaod/OneDrive/Desktop/temp/20261223_pi_tau/pistar/pistar_s2_240_smoke.R', warn = FALSE), collapse = '\n')
marks <- list(
  c('runtime ids-gsub pattern intact', "'ids <- hexaco_items$item[seq(1, 240, by = 6)]'"),
  c('rates2/n2 hook rewritten', 'nRep2 <- 1; n2 <- 150'),
  c('pats2 hook rewritten', "pats2 <- c('llm_gemma', 'none')"),
  c('smoke filename prefix', "'smoke2_240_partial.csv'"),
  c('THR2 guard', 'THR2 NA DETECTED'))
for (mk in marks) cat('marker [', mk[1], '] : ', any(grepl(mk[2], sm, fixed = TRUE)), '\n', sep = '')
cat('s2-240 smoke written\n')
