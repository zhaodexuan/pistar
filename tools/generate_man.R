# tools/generate_man.R — emit man/*.Rd from the installed package's actual signatures
# run AFTER `R CMD INSTALL pistar-repo` (or after load_all) so args() matches.
.libPaths(c('C:/Users/zhaod/AppData/Local/R/win-library/4.6', 'C:/Program Files/R/R-4.6.1/library', 'C:/Users/zhaod/AppData/Local/R/win-library/4.3'))
suppressPackageStartupMessages(library(pistar))
mandir <- 'C:/Users/zhaod/OneDrive/Desktop/temp/20261223_pi_tau/pistar-repo/man'
dir.create(mandir, showWarnings = FALSE)

meta <- list(
  list(name = 'battery', title = 'The 13-index detection battery',
    desc = 'Computes the full 13-index battery (model-referenced person fit and distribution-referenced careless-response indices) with flags thresholded at the calibrated percentiles, per-person score vectors, and MLE locations.'),
  list(name = 'calibrate_reference', title = 'Calibrate thresholds and items on a clean reference sample',
    desc = 'Computes the 13 index thresholds at nominal percentiles on a clean reference sample and returns the reference item fits for fixed-reference scoring.'),
  list(name = 'run_simulation', title = 'Run a contamination-tolerance simulation grid',
    desc = 'Resume-capable grid runner over the parametric adversary spectrum at arbitrary scale length and contamination rates, with optional end-to-end workflow analysis.'),
  list(name = 'calc_lz', title = 'Standardized person log-likelihood (lz)',
    desc = "Drasgow-style standardized log-likelihood; low values flag too-unlikely responses, the same statistic's upper tail flags too-consistent responses."),
  list(name = 'calc_lzcv', title = 'Cross-validated lz',
    desc = 'lz computed against fold-specific fits (k-fold GRM refits, fold-fit MLE locations).'),
  list(name = 'twin_fun', title = 'Between-respondent similarity index (twin)',
    desc = 'Maximum absolute correlation with any other respondent; identical constant vectors scored as perfect similarity.'),
  list(name = 'dgp', title = 'Simulate a graded-response dataset',
    desc = 'Generates respondents under a graded response model with uniform discriminations and standard-normal locations.'),
  list(name = 'overwrite', title = 'Overwrite respondents with an adversary pattern',
    desc = 'Replaces rows by one of eight adversary mechanisms: amplified coherent, persona-coherent, noise-injected hybrids, random, straightline.'),
  list(name = 'metrics', title = 'Classification metrics from a flag vector',
    desc = 'Sensitivity, specificity, and F1 with the no-true-positives and not-scorable conventions.'),
  list(name = 'alpha_fun', title = "Cronbach's alpha",
    desc = "Alpha of a response matrix (contamination-sensitive validity functional)."),
  list(name = 'e2e_cell', title = 'End-to-end screening-workflow analysis',
    desc = 'Deletion rules applied to contaminated data; alpha and survivor locations rescored under the fixed reference calibration.'),
  list(name = 'extras_cell', title = 'Threshold-free discrimination and matched-budget F1',
    desc = 'Oriented AUC and F1 at matched clean-flag-rate budgets for every index.'),
  list(name = 'grm_fit_items', title = 'Fit a graded response model with observed-category relabeling',
    desc = 'ltm::grm fit after per-item observed-category relabeling; robust to category loss under contamination.'),
  list(name = 'theta_mle', title = 'Maximum-likelihood person location',
    desc = 'MLE person location over [-4, 4] under fitted items.'),
  list(name = 'item_E', title = 'Model-implied expected response vector',
    desc = 'Expected responses on the original scale at a given location.'),
  list(name = 'ent_ratio', title = 'Ratio of observed to model-implied response entropy',
    desc = 'Entropy-ratio index.'),
  list(name = 'vr_fun', title = 'Ratio of observed to model-implied within-person variance',
    desc = 'Variance-ratio index.'),
  list(name = 'mapdev_fun', title = 'Mean absolute deviation from model-implied expected responses',
    desc = 'MAP-deviation index.'),
  list(name = 'longstring', title = 'Longest run of identical consecutive responses',
    desc = 'Longstring index.'),
  list(name = 'cum2cat', title = 'Category probabilities from cumulative logits',
    desc = 'Converts cumulative probabilities to the graded-response category-probability vector.'),
  list(name = 'overwrite_internal', title = 'internal', desc = 'internal')
)

esc <- function(s) gsub('\\', '\\\\', s, fixed = TRUE)
for (md in meta) {
  fn <- md$name
  if (fn == 'overwrite_internal') next
  if (!exists(fn, envir = asNamespace('pistar'))) { cat('MISSING:', fn, '\n'); next }
  a <- args(get(fn, envir = asNamespace('pistar')))
  an <- names(a)[-1]
  usage <- paste0(fn, '(', paste(sprintf('%s = %s', an, sapply(an, function(x) deparse(a[[x]])[1])), collapse = ', '), ')')
  usage <- gsub('\\\\', '\\\\', usage, fixed = TRUE)
  args_txt <- paste(vapply(an, function(x) paste0('\\item{', x, '}{(see usage)}'), character(1)), collapse = '\n')
  rd <- paste0(
    '\\name{', fn, '}\n',
    '\\alias{', fn, '}\n',
    '\\title{', md$title, '}\n',
    '\\usage{\n', esc(usage), '\n}\n',
    '\\arguments{\n', args_txt, '\n}\n',
    '\\value{\\item{...}{see the function documentation in the package source.}}\n',
    '\\description{\n', md$desc, '\n}\n',
    '\\examples{\n\\dontrun{\n# see the package README for a worked example\n}\n}\n')
  writeLines(rd, file.path(mandir, paste0(fn, '.Rd')))
}
cat('man pages written\n')
