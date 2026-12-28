\name{run_sim_grid}
\alias{run_sim_grid}
\title{Run the simulated-instrument grid (Study 1 style)}
\usage{
run_sim_grid(nItem = 20, nCat = 5, n = 500, patterns = c("ai_coherent",
  "ai_coherent_k15", "ai_persona", "ai_persona_k1", "ai_blur", "ai_mix",
  "random", "straightline"), rates = c(0.1, 0.2, 0.3), nRep = 30,
  ncat_fit = nCat, ref_seed = 999, classic = c("lz_std", "ls", "irv", "md",
  "psychsyn"), e2e = TRUE, psi = TRUE, out_prefix = NULL)
}
\arguments{
\item{nItem, nCat, n}{Dataset dimensions.}
\item{patterns}{Adversary mechanisms (subset of the canonical eight).}
\item{rates}{Contamination rates (subset of the canonical c(.10, .20, .30)).}
\item{nRep}{Replications per cell.}
\item{ncat_fit}{Categories for the PerFit indices.}
\item{ref_seed}{Seed for the clean reference calibration.}
\item{classic}{Indices for the classic deletion rule.}
\item{e2e, psi}{Include end-to-end / Psi analyses.}
\item{out_prefix}{Optional CSV output prefix (append-mode, resumable).}
}
\value{
Invisibly, a list with data frames detection, extras, e2e, psi, sum and the
cell count.
}
\description{
Full pipeline for the parametric adversary spectrum on a simulated graded
response instrument. Deterministic under the paper seed protocol; subset
runs reproduce full-grid cells bit-for-bit.
}
\examples{
\dontrun{
run_sim_grid(patterns = c("ai_coherent", "straightline"),
             rates = c(.10), nRep = 2, out_prefix = "check_s1")
}
}
