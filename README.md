# pistar: Contamination-Tolerance Audit Engine for Survey Designs

[![DOI](https://zenodo.org/badge/DOI/10.5281/zenodo.25677191.svg)](https://doi.org/10.5281/zenodo.25677191)

An R implementation of the contamination-tolerance ($\pi^*$) audit described in
Zhu, Xu, and Zhao (under review at *Psychological Methods*): **a breakdown-point
analogue for survey-based psychological conclusions under AI-generated
responses**.

The package answers the question that screening practice leaves unstated:
*how much AI admixture can a survey design absorb — with a stated screening
battery, a stated deletion rule, and stated channel constraints — before a
preregistered validity conclusion moves by more than a preregistered
tolerance?*

## What it does

1. **Detection battery** (`battery()`): 13 indices spanning two paradigms —
   model-referenced person fit ($lz$ lower/upper tail, cross-validated $lz$,
   $U3$ for polytomous items, $G$-normed, mean absolute deviation, variance
   ratio, entropy ratio) and distribution-referenced careless-response indices
   (Mahalanobis distance, within-person $SD$, longest string, psychometric
   synonyms, between-respondent similarity) — computed under per-item
   observed-category relabeling with maximum-likelihood person locations,
   robust to category loss under contamination.
2. **Fixed reference calibration** (`calibrate_reference()`): thresholds at
   nominal percentiles on a clean reference sample; flag directions fixed a
   priori and verified against the empirical false-positive floor.
3. **Threshold-free diagnostics** (`extras_cell()`): oriented AUC and $F1$ at
   matched clean-flag-rate budgets (5/10/20%), immune to flag-budget
   differences and to the calibration-transfer failures that arise at long
   scale lengths.
4. **Validity degradation** (`alpha_fun()`, `e2e_cell()`): Cronbach's $\alpha$
   and fixed-reference mean-location bias, scored as contaminated minus clean
   on the same respondents.
5. **End-to-end workflow analysis** (`e2e_cell()`): deletion rules (any-of-13;
   classic-5) applied to contaminated data, survivors rescored under the fixed
   reference calibration — quantifying the trade of contamination damage for
   selection damage, including its *direction*.
6. **Simulation grid** (`run_simulation()`): a resume-capable runner over the
   parametric adversary spectrum (amplified-coherence, persona-coherent,
   noise-injected, random, straightline) at arbitrary scale length and
   contamination rates.

## Installation

```r
# from a local clone
install.packages("path/to/pistar-repo", repos = NULL, type = "source")
```

Dependencies: `ltm`, `PerFit`, `careless` (all CRAN). The real-data pipelines
additionally use the `mirtverse` package (GPL-3) for the IPIP-HEXACO response
data.

## Minimal example

```r
library(pistar)

## clean reference calibration
ref <- dgp(500, 20, 5, seed = 999)
cb  <- calibrate_reference(ref$X, ref$X + 1, ncat = 5)

## contaminated dataset: 10% amplified-coherent AI
d   <- dgp(500, 20, 5, seed = 100100)
set.seed(100101)
idx <- sort(sample(1:500, 50))
aiP <- array(0, dim = c(500, 20, 5))
for (k in seq_along(idx)) for (j in 1:20)
  aiP[idx[k], j, ] <- cum2cat(plogis(2 * d$a[j] * (d$theta[idx[k]] - d$b[j, ])))
Xc  <- overwrite(d$X, idx, "ai_coherent", 100107, 5, aiP2 = aiP,
                 a = d$a, b = d$b)

## 13-index battery
bt  <- battery(as.data.frame(Xc), as.data.frame(Xc + 1), cb$thr, ncat = 5)

## threshold-free diagnostics
extras_cell(bt, truth = rep(c(1, 0), c(50, 450)))

## end-to-end screening (survivors rescored under the reference calibration)
e2e_cell(bt, Xc, truth = rep(c(1, 0), c(50, 450)), items_ref = cb$items)
```

## The certificate workflow (Box 1 of the paper)

1. Preregister the validity functionals $\Psi$ and tolerances $\tau$.
2. Freeze the survey channel's physical constraints.
3. Red-team audit: run this engine's grid over the adversary spectrum and the
   real generators you can reach; record degradation curves and the battery's
   operating characteristic at each contamination rate.
4. Verify the human false-positive floor on clean data and price it into the
   workflow.
5. Report $\hat\pi^{*}(\tau)$ (worst-case crossing over the audited class),
   the generator white list, and the re-audit triggers. The audited value is
   an upper bound on the tolerance of any larger adversary class.

## Replication package

The `replication/` folder contains the final 50-page manuscript
(`manuscript/PISTAR_manuscript_APA.docx` and `.pdf`), the masked-review
manuscript and separate title page (`manuscript/masked_review/`), the signed Open
Materials badge disclosure form (`manuscript/badge/`), the supplement,
the author source markdown, the four publication figures in PDF, EPS, and 300-dpi
TIFF, the fixed-seed pipeline scripts, canonical result files, the source
`hexaco_*.rda` data under `data/source/` (Bulut & Dilek, 2026; GPL-3.0-or-later),
and the audit trail. The single-file driver
`replication/scripts/PISTAR_analysis_submission.R` resolves its paths relative
to its own location (or via `PISTAR_RESULT_DIR` and `PISTAR_DATA_DIR`) and, in
CHECK mode, recomputes a representative subset and verifies bit-level
consistency with the archived results (max |d| < 1e-10 across the compared
cells). Set `FULL <- TRUE` for the complete grid. A copy of the CHECK-mode
verification log is in
`replication/PISTAR_analysis_submission_CHECK_log.txt`.

## Data provenance

The empirical demonstration uses the public data of Bulut and Dilek (2026,
*Psychology International*, GPL-compatible release with the `mirtverse`
package): 17,874 human respondents to the 240-item IPIP-HEXACO (Open-Source
Psychometrics Project release, 2014) and 59,611 LLM-generated responses from
four open-weight models. No new human data were collected.

## License

GPL-3. The synthetic-respondent data ship under GPL-3-or-later with
`mirtverse`.
