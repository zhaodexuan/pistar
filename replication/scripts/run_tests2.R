library(testthat); library(pistar)
r <- testthat::test_file('C:/Users/zhaod/OneDrive/Desktop/temp/20261223_pi_tau/pistar-repo/tests/testthat/test-engine.R', reporter = 'silent')
df <- as.data.frame(r)
cat('TOTAL:', nrow(df), '| FAILED:', sum(df$failed > 0), '| ERRORS:', sum(df$error), '| SKIPPED:', sum(df$skipped), '\n')
f <- df[df$failed > 0 | df$error > 0, ]
for (i in seq_len(nrow(f))) {
  cat('===', f$file[i], '|', f$test[i], '\n')
  cat(substr(f$message[i], 1, 400), '\n')
}
cat('\nALL TEST NAMES + STATUS:\n')
for (i in seq_len(nrow(df))) cat(sprintf('%-3s %-3s %s\n', df$failed[i], df$error[i], df$test[i]))
