B <- 'C:/Users/zhaod/OneDrive/Desktop/temp/20261223_pi_tau'
p <- parse(file.path(B, 'pistar', 'pistar_analysis.R'))
cat('parse OK:', length(p), 'exprs\n')
need <- c(
  file.path(B, 'mirtverse', 'data', 'hexaco_items.rda'),
  file.path(B, 'mirtverse', 'data', 'hexaco_real.rda'),
  file.path(B, 'mirtverse', 'data', 'hexaco_llm.rda'),
  file.path(B, 'archive', 'ai_ier_results', 'baselines_per_rep.csv'),
  file.path(B, 'archive', 'ai_ier_results', 'overcons_per_rep.csv'),
  file.path(B, 'archive', 'realdata_v2', 'v2_per_rep.csv'),
  file.path(B, 'pistar', 'results', 'study1_results.csv'),
  file.path(B, 'pistar', 'results', 'study2_results.csv'),
  file.path(B, 'pistar', 'results', 'study1_summary.csv'),
  file.path(B, 'pistar', 'results', 'study2_summary.csv'),
  file.path(B, 'pistar', 'results', 'run_log.txt'))
for (f in need) cat(if (file.exists(f)) 'OK  ' else 'MISS', f, '\n')
