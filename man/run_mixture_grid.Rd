\name{run_mixture_grid}
\alias{run_mixture_grid}
\title{Run the real-data mixture grid (Study 2 style)}
\usage{
run_mixture_grid(hum0, hum1, llm0, llm1, patterns = c("llm_gemma",
  "llm_gptoss", "llm_qwen38", "llm_qwen35", "random", "straightline", "none"),
  rates = c(0.1, 0.2, 0.3), nRep = 10, n = 500, ncat_fit = 7,
  ref_seed = 9999, ref_n = 500, classic = c("lz_std", "ls", "irv", "md",
  "psychsyn"), e2e = TRUE, psi = TRUE, out_prefix = NULL)
}
\arguments{
\item{hum0, hum1}{Human response pools (0-based and 1-based).}
\item{llm0, llm1}{Named lists of LLM response pools per generator.}
\item{patterns}{Contamination sources (canonical seven).}
\item{rates, nRep, n}{Contamination rates, replications, respondents.}
\item{ncat_fit}{Categories for the PerFit indices.}
\item{ref_seed, ref_n}{Reference-sample draw.}
\item{classic}{Indices for the classic deletion rule.}
\item{e2e, psi}{Include end-to-end / Psi analyses.}
\item{out_prefix}{Optional CSV output prefix (append-mode, resumable).}
}
\value{
Invisibly, a list with data frames detection, extras, e2e, psi, sum and the
cell count.
}
\description{
Full pipeline for the real-data mixture design: human respondents drawn per
cell, a contamination subset overwritten by LLM response vectors or anchor
patterns, the 13-index battery under fixed reference calibration. Deterministic
under the paper seed protocol; subset runs reproduce full-grid cells
bit-for-bit.
}
\examples{
\dontrun{
run_mixture_grid(hum0, hum1, llm0, llm1,
                 patterns = c("llm_gemma", "none"),
                 rates = c(.10), nRep = 1, out_prefix = "check_s2")
}
}
