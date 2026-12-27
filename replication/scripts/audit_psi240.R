setwd('C:/Users/zhaod/OneDrive/Desktop/temp/20261223_pi_tau/pistar/results')
a <- read.csv('psi_s2_240_summary.csv', stringsAsFactors = FALSE)
cat('--- S2-240 psi: mean d_alpha / d_mtheta by pattern x rate ---\n')
for (p in unique(a$pattern)) for (rt in c(0.1, 0.2, 0.3)) {
  s <- a[a$pattern == p & a$rate == rt, ]
  cat(sprintf('  %-13s %.1f  d_alpha=%+.4f  d_mtheta=%+.4f\n', p, rt, s$d_alpha, s$d_mtheta))
}
cat('\n--- alpha_0 (clean baseline) mean:', round(mean(a$alpha_0), 3), '\n')
# worst-case (max over the 4 real models) d_alpha / d_mtheta per rate -> pi* interpolation
w <- a[a$pattern %in% c('llm_gemma', 'llm_gptoss', 'llm_qwen38', 'llm_qwen35'), ]
da <- tapply(w$d_alpha, w$rate, max); dm <- tapply(w$d_mtheta, w$rate, max)
cat('worst-case over 4 models: d_alpha =', paste(round(da, 4), collapse = '/'),
    '| d_mtheta =', paste(round(dm, 4), collapse = '/'), '\n')
# linear interpolation of the crossing rate for each tau on d_alpha and d_mtheta
cross <- function(v, tau) {
  r <- as.numeric(names(v))
  if (v[1] > tau) return(NA)  # already exceeded at the lowest rate
  for (i in 2:length(v)) if (v[i] > tau) return(r[i - 1] + (tau - v[i - 1]) / (v[i] - v[i - 1]) * (r[i] - r[i - 1]))
  Inf
}
cat('\n--- pi*(tau) illustration (audited class = 4 real models, worst case) ---\n')
for (tau in c(0.01, 0.02, 0.03, 0.05)) cat(sprintf('  tau(d_alpha)=%.2f  ->  pi* ~ %.3f\n', tau, cross(da, tau)))
for (tau in c(0.05, 0.10, 0.20)) cat(sprintf('  tau(d_mtheta)=%.2f SD -> pi* ~ %.3f\n', tau, cross(dm, tau)))
