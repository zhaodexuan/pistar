# The Contamination Tolerance of Survey Designs: A Breakdown-Point Analogue for Validity Conclusions Under AI-Generated Survey Responses

*(Title note 2026-12-25 review: the original title "...of Psychological Measures" contradicted the paper's own design-relativity property — tolerance is a property of the claim-and-defense pair, not of a measure. Title narrowed accordingly; final choice to be confirmed by the authors.)*

**Running head:** CONTAMINATION TOLERANCE

**Draft:** v1.0, 2026-12-25. All empirical numbers are taken from the audited replication
pipeline (`pistar_analysis.R`, `pistar_s2_240.R`, `pistar_psi.R`, `pistar_psi_240.R`;
logs and per-replication files in `pistar/results/`). No number in this manuscript is
transcribed from intermediate exploratory rounds.

**Authors:** Dexuan Zhao, Zhizhong Xu, and Dan Zhu — Basic Education College, Putian University, Putian, Fujian, China

**Corresponding author:** Dan Zhu (zhudan@ptu.edu.cn)

*(The title page above carries the full author information for production; the version submitted for review is anonymized.)*

---

## Abstract

Large language models (LLMs) can complete psychological questionnaires with a plausibility that undermines the human-data assumption behind every survey-based inference. Current practice responds with screening: responses pass through careless- and AI-detection batteries, flagged cases are deleted, and the remainder are analyzed as human. We show that this practice confuses detection with certification. In 720 simulated datasets spanning a parametric adversary spectrum and 210 datasets contaminated by four real open-weight LLMs responding to the 240-item IPIP-HEXACO (with a 40-item scale-length replication), a 13-index screening battery—read with the tail directions that careless-response practice conventionally uses—failed against coherent AI contamination: the four most widely used workhorse indices did not exceed $F1 = .02$ against any real generator, while the same indices caught random noise ($F1$ up to .91). The same statistics read in their opposite tails detected the contamination nearly perfectly ($F1$ up to .96). The working/blind profile changed with the generating model and with scale length, and one index's operating characteristic was non-monotone in the contamination rate. Because no fixed battery supports an adversary-invariant claim, we formalize what an audit can support: the contamination tolerance $\pi^{*}(\tau)$, the largest admixture proportion for which the worst-case audited adversary keeps a preregistered validity functional within $\tau$ of its human-data value—a breakdown-point analogue whose inputs are all measurable or preregisterable. Degradation is measured on unscreened contaminated data, so the audited tolerance is an upper bound on what a screening workflow can guarantee. At rates where the conventional readings saw nothing ($F1 \leq .02$), the estimated population mean had already shifted by up to .39 $SD$; for tolerances at or below .10 $SD$, the audited tolerance fell below the lowest audited contamination rate. We distill these results into a five-step audit workflow and release a self-contained replication package.

*Keywords:* measurement validity; large language models; synthetic respondents; person fit; careless responding; robust statistics; survey screening

## 1. Introduction

The assumption that survey responses come from humans is now empirically falsifiable at scale. Large language models (LLMs) can complete personality inventories, attitude scales, and symptom checklists with response distributions that look demographically plausible, and they can do so by the tens of thousands at negligible marginal cost (Argyle et al., 2023). The most systematic demonstration to date compared the responses of four open-weight models to the 240-item IPIP-HEXACO—59,611 synthetic respondents for three countries, in ten independent attempts of about 500 respondents each—against 17,874 real respondents from the same countries (Bulut & Dilek, 2026). Overlap, the share of synthetic respondents falling in the same deciles of the real score distribution, had a median of 29% (range 14%–78%), against about 95% for random samples of real respondents and 49%–59% for simple non-LLM baselines; the divergence persisted after the real data were screened for careless responding (Bulut & Dilek, 2026). Survey researchers have meanwhile begun to document the threat directly, from the distributional divergences of synthetic respondents to their industrial-scale deployability (Bisbee et al., 2024; Westwood, 2025). Divergence of that magnitude is not an exotic capability demo; it is the operating envelope of tools that any pasted-together script can invoke. Every reliability coefficient, factor structure, group difference, norm table, and selection cutoff that psychology publishes rests on the premise that the rows of the response matrix are people. That premise is now something an adversary—or a careless research assistant—can violate silently.

The field's default immune system is screening. Responses are passed through batteries of careless-response indices—longstring counts, within-person response variability, psychometric synonym pairs, multivariate distance (Curran, 2016; Huang et al., 2011; Meade & Craig, 2012; Ward & Meade, 2023)—supplemented by person-fit statistics from the psychometric tradition (Drasgow et al., 1985; Emons, 2008; Meijer & Sijtsma, 2001; van der Flier, 1982) and by a growing set of ad hoc AI detectors and classifiers (Dominguez-Olmedo et al., 2024; Kay & Vlasceanu, 2026; Schroeders et al., 2021). There is already evidence that the conventional readings misfire on LLM responses specifically: synthetic respondents show social-desirability shifts of roughly one standard deviation (Salecha et al., 2024), compressed variability and higher internal consistency—"idealized rather than realistic" response patterns—and psychometric audits conclude that LLM respondents are plausible but not valid as human stand-ins (Lukauskas & Šarkauskaitė, 2026; Wang et al., 2024). Flagged cases are deleted, and the remainder is analyzed as human data. The practice is reasonable; the claim that travels with it is not. "We screened for AI responses" is routinely treated as certifying that the retained data support human-data conclusions. To our knowledge, no measurement framework states—or provides an estimator for—how much contamination a given screening design can absorb before human-data conclusions fail. Adjacent literatures come close: the careless-responding field has simulated the effects of careless data on scale properties (Huang et al., 2011) and codified screening practice (Ward & Meade, 2023); the AI-detection literature proposes ever-new indices and classifiers; the LLM-survey literature documents how synthetic responses diverge from human ones (Bisbee et al., 2024; Bulut & Dilek, 2026). What none of these provides is a design-level quantity that a researcher can preregister, audit, and attach to a validity claim.

This paper reports two empirical facts that make the unstated question unavoidable, and then states the question formally. The first fact is that detection validity is not a property of the battery. It is a joint property of the battery and the adversary. Using a single 13-index battery that spans the careless-response and person-fit traditions, we find that the indices most often treated as workhorses—standardized person likelihood ($lz$; Drasgow et al., 1985), its cross-validated variant, Mahalanobis distance, and psychometric synonym agreement—were essentially blind to coherent AI contamination: $F1 \leq .02$ against all four real models at all contamination rates we audited, on a real 240-item instrument. The same indices caught random responding easily ($F1$ up to .91). What caught the AI was a different set of indices entirely—indices read in the tail that signifies being *too consistent for one's estimated trait level* ($F1$ up to .96), and an index of between-respondent similarity ($F1$ up to .92). The informative tail of a statistic, the informative index within a family, and even the informative *scale length* all change with the generating mechanism: one index's detection curve rose and then collapsed as contamination increased, and an index whose detection power swung between .18 and .91 across models at one scale length became uniformly strong at another.

The second fact is that detection power does not track harm. At contamination rates where the blind indices saw nothing ($F1 = .00$–$.02$), the validity functionals had already moved: on the 240-item scale, 30% contamination by the most damaging audited model inflated Cronbach's alpha from .924 and biased the estimated population mean trait level by .39 $SD$. The region where screening is silent is precisely the region where conclusions are already wrong.

If detection cannot certify, what can? Robust statistics faced an isomorphic problem and answered it with a defined, estimable quantity: the breakdown point—the largest contamination fraction an estimator can absorb before its error becomes unbounded (Donoho & Huber, 1983; Hampel, 1974). The breakdown point is what turned "we use robust methods" into a statement with a number attached. Causal inference has since generalized the idea from estimators to *conclusions*: breakdown frontiers trace how far the assumptions behind a conclusion can be violated before the conclusion fails (Horowitz & Manski, 1995; Masten & Poirier, 2020), and recent work certifies a causal claim with explicit violation floors and certification ceilings (Bandyopadhyay, 2026). Survey-based psychological measurement has no counterpart: no design-level, admixture-referenced, conclusion-referenced tolerance quantity exists for the conclusions survey researchers draw. Robust psychometrics works at the estimator level—reliability and factor-analysis estimators that resist a small fraction of outlying data (Christmann & Van Aelst, 2005; Zhang & Yuan, 2016; Zygmont & Smith, 2014)—which is a different response: change the estimator rather than measure what the design can absorb. We propose the latter: the **contamination tolerance** $\pi^{*}(\tau)$, the largest admixture proportion $\pi$ for which the worst-case admissible adversary keeps a preregistered validity functional within a preregistered tolerance $\tau$ of its human-data value. Every input of the definition is either measurable or registrable: the tolerance and the functional are chosen by the researcher before data collection; the admissible adversary class is pinned down by the survey channel's physical constraints and by a red-team audit; the false-positive cost of the screen is measured on human data.

This paper makes four contributions. First, it defines $\pi^{*}(\tau)$ precisely, establishes its properties, and shows how each ingredient is operationalized (Section 2). Second, it reports a two-study demonstration designed to stress the definition from both sides: a parametric adversary spectrum that makes the mechanism of each failure analytically attributable (Study 1), and four real open-weight generators acting on a real 240-item instrument (Study 2), together with a scale-length replication that adds a third axis to the fragmentation result (Sections 4–5). Third, it measures what the detection literature has not: the degradation of the validity functionals themselves—reliability and the estimated population mean—under the same contaminated datasets on which detection was scored, which is what allows a $\pi^{*}(\tau)$ certificate to be read off the results rather than asserted. Fourth, it distills the results into a five-step certificate workflow (Box 1) and releases a fully self-contained replication package whose only dependencies are open-source and whose every number is regenerable from fixed seeds.

## 2. The Contamination-Tolerance Quantity

### 2.1 Setting

Let $X$ denote an $n \times J$ matrix of item responses on a $K$-category scale, and let $\mathcal{F}_H$ denote the response distribution of the human population the researcher intends to describe. A generator (a parametric response model or a language model under a prompting regime) induces a response distribution $\mathcal{F}_A$. A contaminated dataset is an exchangeable mixture
$$G_{\pi}[F_A] \sim (1-\pi)\,\mathcal{F}_H + \pi\,\mathcal{F}_A, \qquad \pi \in [0,1],$$
in which a proportion $\pi$ of respondents are replaced by draws from $\mathcal{F}_A$. The researcher's workflow $W$—which may include screening and deletion—transforms $G_{\pi}$ into the data actually analyzed. A **validity functional** $\Psi$ is any scalar or vector summary of the processed data whose value under $\mathcal{F}_H$ supports a scientific conclusion: Cronbach's $\alpha$ or McDonald's $\omega$ as evidence of measurement quality; the estimated population mean of a latent trait for norming; factor loadings or correlations for structural claims; a selection rate for decision claims. Degradation is measured against the human-data benchmark:
$$\Delta_\Psi(\pi, F_A) \;=\; \Psi\!\big(W(G_{\pi}[F_A])\big) - \Psi\!\big(W(G_0)\big),$$
where $G_0$ is the uncontaminated counterpart of the same sample. Pairing contaminated and clean versions of the *same* respondents isolates the contamination effect from sampling noise.

**A note on terminology.** In the LLM-evaluation literature, "data contamination" refers to benchmark contamination—a model having memorized the evaluation materials (Han et al., 2026). This paper uses the word in the robust-statistics sense: an *admixture* contamination, in which responses generated by an AI enter a dataset alongside human responses. The two problems are unrelated except in name; no benchmark-memorization concern arises here.

### 2.2 Definition

The **contamination tolerance** of the design (instrument, workflow, screening battery) at tolerance $\tau$ is
$$\pi^{*}(\tau) \;=\; \sup \Big\{ \pi \in [0,1] \;:\; \sup_{F_A \in \mathcal{A}_{pass}} \big| \Delta_\Psi(\pi, F_A) \big| \leq \tau \Big\},$$
where $\mathcal{A}_{pass}$ is the **admissible adversary class**: the set of response distributions that a generator could actually push through the survey channel. In words: $\pi^{*}(\tau)$ is the largest contamination proportion for which *no admissible adversary* can move the preregistered validity conclusion by more than $\tau$.

### 2.3 What makes $\pi^{*}$ measurable

The definition earns its keep by making every ingredient operational.

**$\Psi$ and $\tau$ are preregistered.** The researcher states, before data collection, which conclusions the instrument must protect and how much distortion each can absorb. Different conclusions license different tolerances: an $\alpha$ reported as evidence of internal consistency may tolerate less movement than a decision rule with an economic margin. Nothing in the definition requires $\Psi$ to be scalar; the certificate can carry a vector of functionals with per-component $\tau$.

**The admissible class $\mathcal{A}_{pass}$ is pinned by three auditable constraints.** (a) *Channel constraints*: the survey's response format, completion-time floor, attention checks, and submission-rate limits determine which response distributions are physically deliverable; a generator that cannot pass these is not in $\mathcal{A}_{pass}$. (b) *The audited generator class*: a red-team audit enumerates the generators that will be certified against—a parametric adversary spectrum constructed to span the mechanism axes of response generation (Study 1) plus the real generators currently reachable through public APIs and open weights (Study 2). (c) *The human false-positive floor*: any screen deletes some human responses; the resulting selection effect is measured on clean data and charged to the workflow's account.

**The screen is audited through its operating characteristic, not through its existence.** As formalized below, the definition evaluates $\Psi$ on the processed data $W(G_{\pi})$. In our empirical instantiation $W$ is the identity: we measure the *unscreened* degradation that the screen must then mitigate. A screening battery is characterized by its detection and false-positive rates at each $\pi$ (reported here in full), and the certificate arithmetic combines the two. A workflow that deletes flagged cases converts the unscreened degradation plus the deletion bias into the effective $\Delta_\Psi$; measuring that end-to-end object on real workflows is a natural extension we return to in the Limitations.

### 2.4 Properties

Four properties structure interpretation. (i) *Monotone in $\tau$*: $\pi^{*}$ is non-decreasing in the tolerance; looser claims survive more contamination. (ii) *Adversary-dominant*: $\pi^{*}$ is non-increasing in the richness of $\mathcal{A}_{pass}$; adding a more damaging adversary can only reduce tolerance. (iii) *Design-relative*: $\pi^{*}$ is conditional on the instrument, the workflow, the battery, and the audited class; there is no such thing as the tolerance of "a scale" independent of the claim and the defense. (iv) *$\Psi$-relative*: the same adversary class can leave one functional nearly untouched and move another past any reasonable $\tau$ (demonstrated empirically in Section 5.2.6). Consequently $\pi^{*}$ is not a number but the value of a four-place function, $(\Psi, \tau, W, \mathcal{A}_{pass})$, and every reported certificate must carry all four arguments.

### 2.5 Estimating $\pi^{*}$ by audit

The supremum over $\mathcal{A}_{pass}$ is not enumerable, so $\pi^{*}$ is estimated by audit. The audit fixes a $\pi$-grid, realizes contaminated datasets for each audited adversary $F_A$ in a class $\mathcal{A}' \subseteq \mathcal{A}_{pass}$, records the degradation curves $\Delta_\Psi(\pi, F_A)$, and reads off the worst-case crossing:
$$\hat{\pi}^{*}(\tau) \;=\; \sup \Big\{ \pi \;:\; \max_{F_A \in \mathcal{A}'} |\Delta_\Psi(\pi, F_A)| \leq \tau \Big\}.$$
Because adversary-dominance (property ii) implies $\hat{\pi}^{*}(\tau) \geq \pi^{*}(\tau)$ for any enlargement of the class, the audited value is an *upper* bound on the tolerance of the full admissible class: optimism, not conservatism, is the audit's failure mode. The certificate therefore does not rest on the number alone. It carries four load-bearing elements: (a) the white list of audited generators and the parameterization of the adversary spectrum; (b) the channel constraints in force; (c) the measured false-positive floor of the screen; and (d) **re-audit triggers**—conditions (a new model release, a change to the channel, a threshold revision) under which the certificate lapses. The warrant for treating $\hat{\pi}^{*}$ as certifying is the *coverage argument*: the audited class must be shown to span the response-generation mechanisms that the channel admits. Our two studies are, in this sense, a coverage demonstration for a particular instrument; the certificate template generalizes.

### 2.6 Relation to existing quantities

The breakdown point of an estimator is the largest contamination fraction the estimator can absorb before its error becomes unbounded (Donoho & Huber, 1983; Hampel, 1974). Closest to the present proposal, causal inference has generalized the breakdown idea from estimators to conclusions: the breakdown frontier of Masten and Poirier (2020) traces the boundary between the regions in which a chosen conclusion holds and fails, Horowitz and Manski (1995) introduced identification breakdown under contaminated data, and Bandyopadhyay (2026) certifies a causal claim with explicit violation floors and certification ceilings. These are the conceptual ancestors of $\pi^{*}$: conclusion-referenced robustness quantities. Three differences from our setting matter. First, they are properties of causal *identification*—of the assumptions connecting data to an estimand—whereas $\pi^{*}$ is a property of a data-generation *design*: an instrument, a workflow, a screening battery, and an audited class of AI adversaries that the survey channel constrains. Second, their violation space is the space of assumptions; ours is a physically interpretable admixture proportion $\pi$ populated by channel-feasible generators. Third, they are analytical devices for post-hoc robustness reporting; $\pi^{*}$ is preregistered, audited against realized generators, and attached to a survey design before deployment. Within psychometrics, robust reliability and factor-analysis estimators (Christmann & Van Aelst, 2005; Zhang & Yuan, 2016; Zygmont & Smith, 2014) respond to contamination by *changing the estimator*; $\pi^{*}$ instead measures what the design can absorb *before* changing anything, and treats the choice of estimator as part of the workflow that is itself audited. Sampling-theoretic tolerance intervals share only the word. In robustness language, $\pi^{*}$ is a design-level, admixture-referenced, conclusion-referenced gross-error bound—discretized by the preregistered $\tau$ and made empirical by the audit; the certificate is its operational form.

## 3. Overview of the Two Studies

The two studies stress the definition from complementary directions. **Study 1** holds the instrument (a graded response model, 20 items, 5 categories) and the human distribution fixed and sweeps a *parametric adversary spectrum*—eight response-generation mechanisms constructed to span the axes along which generators can differ from humans (amplified-consistency, persona-coherent, noise-injected, and the classical random and straightline anchors)—across three contamination rates and 30 replications (720 datasets). Because each mechanism is constructed, every detection failure or success is attributable to a specific mechanism, which is what the fragmentation claim requires. **Study 2** holds the instrument real (the full 240-item IPIP-HEXACO answered by a large human sample) and lets the adversaries be *real generators*: four open-weight LLMs whose responses were produced independently of this study, plus random and straightline anchors and an uncontaminated baseline, across three rates and 10 replications (210 datasets). A 40-item version with identical seeds and injections provides a scale-length replication. Both studies use the same 13-index battery, the same threshold calibration rules, and the same metrics; both also record the degradation of two validity functionals—reliability and the estimated population mean—on the very datasets on which detection was scored.

## 4. Study 1: A Parametric Adversary Spectrum

### 4.1 Method

#### 4.1.1 Data-generating process

Each clean dataset contained $n = 500$ respondents to $J = 20$ items with $K = 5$ ordered categories (scored 0–4), generated from a graded response model (Samejima, 1969): discriminations $a_j \sim U(1.5, 3.5)$, threshold vectors $b_{j}$ drawn from ordered standard normal deviates, and $\theta \sim N(0,1)$. Twenty items is small by survey standards but sufficient to expose mechanism-level effects, and it keeps every cell of the design computable at full replication depth.

#### 4.1.2 Adversary spectrum

The eight adversaries were constructed to span the mechanisms by which a generator's responses can differ from human responses. Four are *coherent* mechanisms whose responses are on-model for a graded response model but differ from humans in their consistency structure: `ai_coherent` draws each injected respondent's item responses from the model's category probabilities evaluated at the respondent's own $\theta$ with discriminations amplified by a factor $k = 2$ (a sharper, more internally consistent response vector anchored at the same trait position); `ai_coherent_k15` is the same mechanism at $k = 1.5$; `ai_persona` and `ai_persona_k1` draw an independent $\theta_p \sim N(0,1)$ per injected respondent (a persona-coherent responder, unanchored to any human), at $k = 2$ and $k = 1$ respectively. Two are *noise-injected* hybrids: `ai_blur` replaces each coherent response with a uniform draw with per-item probability .2 (80% coherent, 20% noise), and `ai_mix` at .5. Two are classical anchors: `random` (uniform over categories) and `straightline` (one category drawn uniformly, repeated across all items). Contamination rates were $\pi \in \{.10, .20, .30\}$ with 30 replications per cell, giving $8 \times 3 \times 30 = 720$ datasets.

#### 4.1.3 Detection battery

Thirteen indices were computed for every respondent in every dataset (Table 1). They span two paradigms. *Model-referenced* indices compare a respondent's vector with the fitted item response model's expectation: the standardized log-likelihood $lz$ (Drasgow et al., 1985) and its cross-validated variant, van der Flier's $U3$ for polytomous items and the $G$-normed statistic (both implemented in the PerFit package; Tendeiro et al., 2016; the $G$-normed statistic following Zhang & Walker, 2008), the mean absolute deviation of responses from model-implied expected responses, the ratio of observed to model-implied within-person variance, and the ratio of observed response entropy to model-implied entropy. *Distribution-referenced* indices compare respondents with each other or with the empirical response distribution: Mahalanobis distance from the sample centroid, within-person response variability (the $SD$ implementation of the IRV logic), longest string of identical consecutive responses, psychometric-synonym agreement (Curran, 2016), and a between-respondent similarity index (the maximum absolute correlation of a person's vector with any other person's; "twin"). Crucially, the battery embeds the *signature-direction* experiment: the same $lz$ statistic is screened in both tails, as `lz_std` (lower tail, the careless-responding reading) and `lz_high` (upper tail, the too-consistent-for-$\hat\theta$ reading).

#### 4.1.4 Thresholds and flag directions

Indices were flagged in the tail fixed a priori by the index's semantics and the over-consistency hypothesis (Table 1): lower-tail thresholds at the 5th percentile of the calibration distribution for `lz_std`, `lz_cv`, $U3$, $G$-normed, entropy ratio, variance ratio, mean absolute deviation, within-person $SD$, and psychometric synonyms; upper-tail thresholds at the 95th percentile for `lz_high`, the twin index, and Mahalanobis distance; and the 99th percentile for longest string. Calibration percentiles were taken from a single clean reference dataset ($n = 500$) generated from the same data-generating process, so nominal false-positive rates are .05 (.01 for longest string) by construction. This a-priori convention was fixed in code before any contamination cell was computed, and its calibration side is verified by the empirical floors reported in Section 5.2.5.

#### 4.1.5 Implementation

The IRT path was designed for robustness under contamination: item parameters were estimated with a graded response model fitted to the *observed* categories of each dataset (items whose category support shrank under contamination were relabeled to their observed support), and person locations were obtained by maximum likelihood under the fitted model, with expectations computed on the original response scale. $U3$ and $G$-normed used PerFit's graded-model routines with fixed category counts; psychometric synonyms used the `careless` implementation with a .50 critical correlation. Respondents whose location could not be estimated were treated as unflagged and excluded from rate denominators; this affected no Study 1 cell. All analyses ran from a single self-contained R script with fixed seeds (ltm; PerFit; careless; base R), fully reproducible and resumable.

### 4.2 Results

#### 4.2.1 Paradigm complementarity

Table 2 reports mean $F1$ (averaged over rates and replications). The pattern is a clean double dissociation between two index families. The *lower-tail likelihood and distance* indices—`lz_std`, `lz_cv`, and Mahalanobis distance—were nearly blind to the coherent mechanisms: `lz_std` did not exceed $F1 = .007$ against any of them, Mahalanobis distance reached only .079 and `lz_cv` only .130, both against the weakest coherent adversary (`ai_persona_k1`); against random responding, by contrast, the same indices scored $F1 = .772$, $.914$, $.721$ respectively. The *consistency-tail* indices—`lz_high`, $U3$, $G$-normed, mean absolute deviation, and the twin similarity index—showed the reverse profile: strong against the two $k = 2$ coherent mechanisms (`lz_high` .521–.537, $U3$ .635–.639, $G$-normed .541–.549, mean absolute deviation .336–.341, twin .241–.247; the $k = 1.5$ and $k = 1$ mechanisms degrade monotonically, Section 4.2.2) and exactly zero against random. Longest string and within-person $SD$ joined the consistency side against straightline responses (.957 and .857) while remaining near-blind to coherent AI (.054/.183 and below). The dissociation is not a power difference: Mahalanobis distance, for instance, is a highly sensitive multivariate index whose sensitivity here was spent entirely on the noise mechanisms (.222–.530 against `ai_blur` and `ai_mix`). Coherent AI responses are not *deviant*—they are *too well organized for the person's estimated position*—and only indices read in the too-consistent tail register that.

#### 4.2.2 Adversary dose–response

The spectrum was built to be ordered in adversary strength, and detection tracks the ordering. Against the amplified-coherence family, $U3$ fell from .639 (`ai_persona`, $k=2$) to .407 (`ai_coherent_k15`, $k=1.5$) to .119 (`ai_persona_k1`, $k=1$); `lz_high` fell from .537 to .399 to .193. A generator that merely responds "like a somewhat sharper human" (persona-coherent, unamplified) is nearly invisible: no index exceeded $F1 = .193$ against it. This is the empirical content of adversary-dominance (property ii): tolerance estimates are only as good as the strongest adversary in the audited class.

#### 4.2.3 The noise paradox

The two noise-injected hybrids reverse the dissociation. Under `ai_blur` (20% per-item noise), the lower-tail likelihood family partially wakes—`lz_cv` .361, Mahalanobis .222, `lz_std` .133—while the consistency tail stays low (.115 for $U3$, .138 for `lz_high`). Under `ai_mix` (50% noise) the reversal is complete: `lz_cv` .704, `lz_std` .406, Mahalanobis .530, psychometric synonyms .213, and every consistency-tail index at or near zero (.00–.02, entropy ratio excepted at .105). Noise destroys the coherence signature that the consistency tail reads and creates the atypicality signature that the lower tail reads. A generator seeking to defeat a *fixed* screening battery therefore faces a dilemma: stay coherent and be caught by the too-consistent tail (if the battery reads it), or inject noise and be caught by the atypicality tail. The battery as a whole is harder to defeat than either family alone—which is precisely why the fragmentation result is about *profiles*, not single indices.

#### 4.2.4 Psi degradation

On the same datasets we measured two validity functionals: Cronbach's $\alpha$ of the (keyed) response matrix, and the estimated population mean trait level (the sample mean of maximum-likelihood $\hat\theta$ under a fixed reference calibration estimated on clean data), each scored as the difference between the contaminated sample and its own clean counterpart (the same respondents, uncontaminated). Under the coherent mechanisms—the very cells in which most indices were blind—$\alpha$ moved by at most $+.0077$ ($\pi = .30$) and the mean-$\hat\theta$ bias never exceeded .012 $SD$ in absolute value. Reliability and normative conclusions are, at this instrument length, nearly immune to coherent admixture even where detection fails; the action is in the anchors: random responding *deflated* $\alpha$ by up to .039 and straightline responding *inflated* it by .018 while biasing the mean downward by .072 $SD$. Two readings matter for the definition. First, $\Psi$-relativity (property iv) is visible within a single adversary class: straightline responses damage $\alpha$ and the mean in opposite directions. Second, the near-immunity is instrument-relative: at 20 items with a well-specified generating model, coherent admixture is benign for these functionals. Study 2 shows that this does not generalize to a real instrument at full length.

#### 4.2.6 The end-to-end workflow: screening trades contamination damage for selection damage

The certificate definition evaluates $\Psi$ on the *processed* data, so we applied two concrete deletion rules to every contaminated dataset — *any-of-13* (delete a respondent flagged by any index) and *classic-5* (delete on any of the five conventional indices: `lz_std`, `LS`, `IRV`, `MD`, psychsyn) — recomputed both functionals on the survivors under the fixed reference calibration, and benchmarked against the same respondents' uncontaminated values (Table 6). Three results. First, the union false-positive cost is large at this scale: any-of-13 deletes 48%–88% of all respondents depending on the adversary, so a battery that is hard to defeat is also expensive to run; the human-loss column of Table 6 is the price of the screen. Second, for the adversaries the battery cannot see, screening makes the conclusions *worse*, not better: against the nearly invisible `ai_persona_k1` adversary (unscreened mean-shift ≈ .01 $SD$), any-of-13 screening produces a screened mean-shift of −.03 to −.07 $SD$ at the cost of deleting roughly half the sample; against random responding the screened mean-shift (+.02 to +.14 $SD$) exceeds the unscreened one (+.01 $SD$). The directional character of this selection effect deserves emphasis: even against the fully detectable `ai_coherent` adversary—whose unscreened $\Psi$ damage is ≈0 at this scale—any-of-13 screening shifts the survivor mean by −.06 to −.12 $SD$ (Table 6), because the consistency-tail indices preferentially flag high-trait respondents, whose response patterns are the most consistency-looking at this scale length; deleting flagged cases removes the upper end of the trait distribution, so a normative conclusion drawn from screened data is biased downward even when the screening "worked". Third, for the fully detectable straightline adversary, screening does restore the conclusions: the unscreened mean bias of −.07 $SD$ at $\pi = .30$ becomes +.02 $SD$ under any-of-13, and the $\alpha$ inflation of +.018 disappears (+.001). Screening, in short, is a trade: it converts contamination damage into selection damage, and the trade is favorable only where detection is strong — which is precisely the instrument- and adversary-relative statement the certificate is designed to make. The same analysis at 240 items against the real generators is reported in Section 5.2.8.

#### 4.2.7 Reproduction anchors

The pipeline reproduces the anchors of the exploratory rounds that motivated it: against the previous baseline round's comparable cells ($n = 4{,}319$), mean $|\Delta F1| = .013$ with 98.6% conclusion-level agreement; against the over-consistency round ($n = 4{,}317$), .093 and 86.8%, with the largest deviations confined to indices whose implementation changed between rounds (documented in the replication package).

## 5. Study 2: Real Generators on a Real Instrument

### 5.1 Method

#### 5.1.1 Human data

Responses came from the 240-item IPIP-HEXACO (Ashton et al., 2007), a public-domain six-trait inventory answered on a 7-point scale. The data were collected by the Open-Source Psychometrics Project from volunteers who took the inventory online and were released publicly in 2014; the release contains 22,786 respondents, of whom 17,874 are from Canada, the United Kingdom, or the United States. We used the United States pool ($n = 15{,}017$), reverse-keyed the marked items ($8 - x$), and retained complete cases on the analyzed item set. No new human data were collected for this study; secondary use of these de-identified public responses is consistent with the original release terms. The LLM response data involve no human subjects.

#### 5.1.2 LLM data

Synthetic respondents come from the cross-national coverage study of Bulut and Dilek (2026), distributed with the `mirtverse` R package (Bulut, 2026b; GPL-3.0-or-later). Four open-weight models—Gemma 4 26B, GPT-OSS-120B, Qwen 3.8 27B, and Qwen 3.5 122B—generated 59,611 responses to the full 240 items for Canada, Great Britain, and the United States in ten independent attempts of about 500 respondents per model and country (temperature 1.0, each respondent in its own conversation, no demographic information in the prompt, items presented in their original order in six blocks of 40; July–September 2026, on the Aleph Inference Gateway of the Vulcan cluster, Digital Research Alliance of Canada; full checkpoint and provenance documentation in the package). We used the United States attempts (pool sizes 5,000, 5,000, 4,671, and 5,000 per model; the smaller Qwen 3.8 27B pool reflects the package's removal of 379 rows that its logging attributed to another model). Responses are stored as given (1–7) and were keyed exactly like the human data.

#### 5.1.3 Construction

Each battery drew $n = 500$ respondents from the complete-case human pool without replacement. In contaminated cells, a proportion $\pi \in \{.10, .20, .30\}$ of the drawn respondents, selected at random, had their entire response vector replaced by the vector of one LLM respondent sampled without replacement from the designated model's pool (the same vector replacing both the keyed and unkeyed versions). The design crossed 7 sources (4 models, random, straightline, and an uncontaminated `none` baseline) $\times$ 3 rates $\times$ 10 replications $= 210$ datasets. The `none` cells are pure human samples and serve as the empirical false-positive floor. Identical seeds generate the human draws and the injection indices at every scale, which is what makes the 40-item replication a paired comparison.

#### 5.1.4 Item sets, battery, and thresholds

The primary analysis uses all 240 items. A scale-length replication uses a systematic 40-item subset (every sixth item), analyzed with identical seeds, injections, battery, and rules. The battery, the a-priori tail directions, and the percentile threshold rules are identical to Study 1 (Table 1); the calibration reference is a clean 500-person human sample (fixed seed). The complete-case pools were 14,983 of 15,017 US respondents (240 items) and 15,008 (40 items). The source documentation reports 117 out-of-range answers (coded 0 and treated as missing) across the full 17,874-respondent release; that figure counts *answers*, whereas the pool losses above count *respondents*, and most out-of-range answers fall outside the US subset, so the two counts are not directly reconcilable. Psychometric synonyms are structurally length-dependent: the 40-item reference calibration contains only one item pair with $|r| \geq .50$, making the index degenerate at that length (undefined in 33 of 210 batteries, with a flag rate of .000 in the defined cells), whereas the 240-item calibration contains 204 qualifying pairs and the index is defined in every battery. Undefined scores are treated as unflagged and excluded from that index's denominators; psychsyn-at-40 results are accordingly interpreted over its defined cells only, and the scale-length comparison for this index is descriptive.

#### 5.1.5 Psi measures

As in Study 1: $\alpha$ of the keyed matrix, and the mean of maximum-likelihood $\hat\theta$ under a fixed reference calibration (a clean 500-person human sample, seed-fixed), scored as contaminated minus clean on the same respondents. The clean reference $\alpha$ was .924 at 240 items and .626 at 40 items.

#### 5.1.6 Implementation

The 240-item run extracts its data, calibration, and grid code verbatim from the same script family as Study 1; every cell is regenerable from fixed seeds, and the 40-item run is cell-paired to it.

### 5.2 Results

#### 5.2.1 The blind core, replicated on real generators

Table 3 reports mean $F1$ for the 240-item analysis. The Study 1 blind core survives contact with real generators: `lz_std`, `lz_cv`, Mahalanobis distance, and psychometric synonyms scored $F1 = .000$–$.018$ against all four models at all three rates, at nominal false-positive rates (.053, .058, .058, .072 in the pure-human cells). And their blindness is mechanism-specific, not weakness: the same four indices caught random responding at $F1 = .622$, $.652$, $.905$, and $.900$ respectively. On a real 240-item instrument, random noise is gross atypicality that model- and distribution-position indices register immediately; coherent AI responses sit inside the human response manifold, where these indices have no purchase.

#### 5.2.2 What does catch the AI: three signatures

Three detector signatures fired against coherent LLM contamination. First, the *too-consistent tail*: `lz_high` .740–.964, $U3$ .448–.906, $G$-normed .452–.897, mean absolute deviation .835–.890, variance ratio .724–.882. Second, the *within-person flatness and structure* indices: within-person $SD$ .656–.865 and longest string .000–.789. Third, the *between-respondent similarity* index: twin .887–.916 against every model—because mass-produced synthetic respondents resemble each other, a footprint that idiosyncratic anchors do not produce. The anchor rows for twin require two remarks. Against straightline responding the index is undefined under the raw correlation implementation—a constant response vector has zero variance, so its correlation with any other respondent does not exist—and the unpatched implementation scored such rows as unflagged. Under the patched definition used throughout the revision (identical constant vectors scored as perfect similarity, otherwise 0), straightline respondents, who almost always share their constant category with another straightliner, are detected at $F1 = .85$–$.95$ (Table 3)—a footprint as strong as the one the index leaves under real generators. Against random responding the index is genuinely blind: independent uniform vectors correlate at approximately zero. Mahalanobis distance's zero against straightline responding, by contrast, is a real structural property: a constant vector deviates from the human centroid almost entirely along the shared scale direction, and because the items are inter-correlated, that direction carries large variance—the resulting Mahalanobis contribution is on the order of .1, three orders of magnitude below the 95th-percentile threshold of a 240-degree-of-freedom statistic. Distance indices, in other words, are structurally blind to one-dimensional anomalies at long scale lengths, however extreme those anomalies are. The three signatures are complementary footprints of one contamination event; a battery that reads only the conventional careless tails (low likelihood, high distance) reads none of them.

#### 5.2.3 Fragmentation across models and scale length

The working/blind profile is not a fixed property of the index; it shifts with the generator and with the scale. Against the 40-item version, within-person $SD$ swung from .176 (Qwen 3.5) to .910 (Gemma)—a five-fold detection gap between two real models on the same index. At 240 items that volatility collapsed (.656–.865): with 240 opportunities to under-use the scale, every model's flatness becomes visible. Longest string moved the opposite way: weak at 40 items (.028–.390), sharply split at 240 items (Gemma .000—its responses contain essentially no long runs—versus GPT-OSS .789). The entropy-ratio index kept a model-specific blind spot at full length: $F1 = .069$ against Qwen 3.5, whose category usage is human-like, versus .668–.843 against the other three. Overall, the 240- and 40-item analyses agree on 94.1% of the 2,697 paired index-level cells with non-missing $F1$ at both scales (2,730 cells per scale, minus 33 psychometric-synonym cells undefined at 40 items); two paired cells are called *concordant* when $F1$ falls on the same side of .30 in both scales, a descriptive threshold rather than a validated operating point. Mean $|\Delta F1| = .069$; the consistency-tail core—twin, mean absolute deviation, variance ratio, $U3$, $G$-normed, both $lz$ tails—agrees within .052 on average. The fragmentation finding is thus not an artifact of the item subset, and the residual disagreement is itself structured by scale length, adding a third axis—mechanism $\times$ index $\times$ scale—to the fragmentation claim.

#### 5.2.4 Non-monotone operating characteristics

Detection curves in $\pi$ need not be monotone. Against Gemma at 240 items, the entropy-ratio index scored $F1 = .769$ at $\pi = .10$ and $.926$ at $\pi = .20$, then *collapsed* to .438 at $\pi = .30$: as contamination grows, the fitted model shifts toward the LLM response style, the calibration anchor degrades, and the index's advantage decays. Every other index in the battery rose monotonically for this adversary (e.g., `lz_high` .909/.994/.990; twin .845/.945/.956). The lesson for certificates is direct: a screening operating characteristic measured at one contamination rate cannot be extrapolated to another; the audit must evaluate the grid.

#### 5.2.5 The empirical false-positive floor

In the 30 pure-human cells ($n = 500$ each), flag rates at the 240-item calibration were .021–.080 across indices (Table 4): at or below nominal for longest string (.021), twin (.042), $U3$ (.047), `lz_high` (.049), `lz_std` (.053), variance ratio (.053), $G$-normed (.055), `lz_cv` (.058), Mahalanobis (.058), mean absolute deviation (.058); mildly above nominal for within-person $SD$ (.065), psychometric synonyms (.072), and the entropy ratio (.080). The floor is thus verified, with three indices whose excess is reported rather than hidden—the certificate form requires exactly this disclosure.

#### 5.2.6 Psi degradation and the tolerance numbers

Figure 4 and Table 5 report the degradation of the two functionals on the 240-item instrument. The latent-mean bias is the headline: under coherent LLM contamination the estimated population mean shifted *upward* for every model, monotonically in $\pi$, reaching $+.30$ to $+.39$ $SD$ at $\pi = .30$ (GPT-OSS .393, Qwen 3.5 .391, Gemma .303, Qwen 3.8 .303) and $+.10$ to $+.13$ $SD$ already at $\pi = .10$. The direction is mechanical—LLM responses cluster in mid-to-high categories—but its magnitude was not predictable from the 40-item version, where the same comparison yielded $+.06$ to $+.20$ $SD$: with 240 items the location estimates are precise enough for the LLM respondents' true (high) positions to materialize rather than be attenuated by local measurement noise. Alpha inflation, by contrast, was compressed by the ceiling (clean $\alpha = .924$): $+.011$ to $+.031$ at $\pi = .30$ across models, versus $+.102$ for the most damaging model at 40 items where $\alpha_0 = .626$. The two functionals also dissociate *within* adversary classes: straightline contamination inflated $\alpha$ by .069 at $\pi = .30$ while leaving the mean untouched ($+.004$ at $\pi = .10$, $-.001$ at .30), and random responding deflated $\alpha$ (−.027) while nudging the mean up slightly (+.033)—different claims, different vulnerability profiles.

These curves convert into tolerance numbers. Reading the worst-case degradation curves over the four real generators: a preregistered tolerance of $\tau = .02$ on $\Delta\alpha$ yields $\hat\pi^{*} \approx .15$ and $\tau = .03$ yields $\approx .29$; within this generator-only class no audited rate reaches $\Delta\alpha = .05$. The anchors change that: straightline contamination inflates $\alpha$ by .057 already at $\pi = .10$, so over the full audited class every $\alpha$ tolerance up to .05 yields $\hat\pi^{*} < .10$ (Table 5C). On the latent mean the generators dominate the anchors (worst-case .134/.272/.393 $SD$), so the mean-based tolerances are the same under either class: every tolerance at or below .10 $SD$ yields $\hat\pi^{*} < .10$, and $\tau = .20$ $SD$ yields $\approx .15$. Pair these numbers with the detection table: at $\pi = .10$–$.30$ against all four models, the four conventional workhorse indices scored $F1 = .000$–$.018$ while the population-mean estimate was moving by .10–.39 $SD$. That co-occurrence is the paper's thesis in one sentence: the region where the conventional lower-tail readings are silent is the region where conclusions have already failed.

#### 5.2.7 Flag budgets and the structural cap on F1

$F1$ magnitudes are not comparable across indices with different flag budgets. An index calibrated at a 5% tail can flag at most 5% of the sample; against 30% contamination, even a perfect detector at that budget attains recall 1/6 at precision 1, i.e., $F1 = .29$; the cap is .40 at $\pi = .20$ and .67 at $\pi = .10$. Three consequences. First, the near-zero $F1$ of the workhorse indices against coherent LLM contamination (.000–.018 at calibration budgets of approximately .05–.07) sits far below every cap, so the blindness conclusion survives the budget confound. Second, an index whose contaminated-cell flag rate exceeds its calibration budget—as every consistency-tail index's does when it detects—can exceed the nominal-budget cap, which is why the consistency-tail indices reach .96. Third, $F1$ magnitudes across indices with different budgets must not be read as power differences; for threshold-free comparisons the revision pipeline reports, for every index and cell, the area under the ROC curve (AUC, oriented to the a-priori flag direction) and $F1$ at matched clean-flag-rate budgets of 5%, 10%, and 20% (supplement tables generated from the replication output). The threshold-free results confirm and sharpen every fixed-threshold conclusion. At 20 items, the oriented AUC of the conventional lower-tail readings against the amplified coherent mechanisms was .01–.26—not merely uninformative but *anti*-informative, since coherent AI responses are *more* likely under the fitted model than human responses at the same location—while the same statistics' opposite tails reached .74–.90. At 240 items against the same parametric mechanisms, the split is invariant while the power scales: $U3$ .97–.99, $G$-normed .98–1.00, `lz_high` .98–1.00, twin .90–.98, and the entropy and variance-ratio indices .87–.94, against `lz_std` .005–.024, `lz_cv` .03–.08, and Mahalanobis .09–.18. Against the unamplified mechanism ($k = 1$), every one of the thirteen indices sat at .49–.52 at both scale lengths: that adversary is invisible to the entire paradigm, threshold-free. A further caution also emerged from this run: on the highly discriminating simulated instrument at full length, the `lz` index's clean-data flag rate was .37 rather than the nominal .05 (it was nominal at 20 items, and remained nominal (.05–.08) on the real-data instrument at full length)—with roughly two persons per item, item-parameter estimation noise does not transfer a fixed threshold between samples. Threshold-free AUC comparisons are unaffected, but fixed-threshold deployments on long scales should recalibrate thresholds per sample, and the classic-5 union deletion rate of .45 in pure-human cells from this run is driven by exactly this inflation.

#### 5.2.8 The end-to-end workflow against real generators

Section 4.2.6 showed, on the simulated instrument, that screening trades contamination damage for selection damage. The same analysis against the real generators at 240 items answers the question that motivated it: *does a screening battery plus deletion actually restore the validity functionals?* We applied the same two deletion rules (any-of-13; classic-5) to every contaminated dataset, rescored the survivors under the fixed reference calibration, and benchmarked against the uncontaminated counterpart of the same sample (Table 7). Four results. First, at $\pi = .10$ screening works: any-of-13 reduces the residual contamination among survivors to .000–.002 across all four models and the screened mean-shift falls from +.10 to +.13 $SD$ unscreened to −.01 to +.04 $SD$—the bias is essentially removed. The classic-5 stack performs similarly at $\pi = .10$ (residual .000–.054; screened shift −.06 to +.01 $SD$) at less than half the deletion. Second, the screen's cost on *clean* data is now measurable rather than hypothetical: in the uncontaminated cells, classic-5 deletes 21% of true-human respondents and shifts the survivor mean by −.04 $SD$; any-of-13 deletes 33% with a smaller mean shift (−.01 $SD$), because its deletions are split across both tails of the trait distribution. Third, at $\pi = .30$ the trade breaks down in both directions: any-of-13 deletes 71%–96% of the sample, and the survivor-based mean becomes unstable in proportion—against straightline contamination the screened estimate is biased by −.38 $SD$ (the unscreened bias was −.001), and against Qwen 3.5 it is −.30 $SD$ (the unscreened bias was +.39): over-deletion creates a new bias as large as the one it removes. Meanwhile the classic-5 stack leaves 39% of the Qwen 3.5 contamination in place at $\pi = .30$ (screened shift +.29 $SD$), because that model's responses sit close enough to the human centroid that the conventional indices cannot separate the mixture at high contamination. Fourth, the direction of the selection bias is systematic: the classic-5 stack's deletions concentrate at the low end of the trait distribution (pure-human survivor shift −.04 to −.05 $SD$), the consistency-tail deletions concentrate at the high end, and their mixture in any-of-13 partially cancels—which is why any-of-13's pure-human shift (−.01) is smaller than classic-5's (−.04) despite deleting more. For the certificate this means: the audited tolerance with $W$ = identity is an upper bound on what the screened workflow delivers at low contamination, roughly correct at moderate contamination once the human loss is priced in, and unreliable at high contamination, where both rules distort the estimate they are meant to protect.

#### 5.2.9 Psychometric-synonym availability

The psychometric-synonym index was undefined in all 30 straightline cells at 240 items (the injected constant vectors destabilize the item-pair correlations that the index requires) and in no other cells at that length; at 40 items it was structurally degenerate (Section 5.1.4). Detection and end-to-end values for this index are accordingly reported over its defined cells only.

## 6. General Discussion

### 6.1 What was found

Across 720 simulated datasets spanning a parametric adversary spectrum and 210 datasets contaminated by four real open-weight generators on a real 240-item instrument (with a paired 40-item scale replication), one conclusion held in every cell we audited: *what a screening battery can see is a joint property of the battery, the adversary's generating mechanism, the index's tail direction, and the scale's length—and none of these regularities is visible from inside the battery*. The indices most often relied on in applied practice—standardized person likelihood, its cross-validated variant, multivariate distance, and psychometric-synonym agreement—were blind to coherent AI contamination as conventionally read: against all four real generators at full scale they did not exceed $F1 = .018$, and in the parametric spectrum of Study 1 they rose above .13 only against the weakest (unamplified) coherent mechanism—while catching random responding easily ($F1 = .62$–$.91$). The signal sat in tails and indices that careless-response practice does not read: the too-consistent tail of the model-referenced statistics ($F1$ up to .96), within-person flatness at sufficient scale ($F1$ up to .87), and between-respondent similarity ($F1$ up to .92). Which of these fired depended on the generator; one index's curve was non-monotone in the contamination rate; and scale length reorganized the profile of an entire index family.

### 6.2 The fragmentation thesis

We summarize the empirical regularity as a thesis: **detection validity is a function of the generating mechanism, the detection paradigm, and the measurement context—not a property of the detector.** The mechanism axis is the deepest. Coherent AI responses are not deviant; they are *too well organized for their estimated position*, which is invisible to atypicality indices (low likelihood, high distance) and glaring to consistency-tail indices. Noise-injected and random adversaries invert the profile. The paradigm axis operates within mechanisms: against the same LLM contamination, the entropy-ratio index was blind for one model (.069) and strong for the others (.67–.84) because that model's category usage happens to be human-like. The components of this claim have scattered precedents—social-desirability shifts of about one standard deviation (Salecha et al., 2024), homogeneity and extreme-category avoidance with trait-level biases of up to two standard deviations (Bulut & Dilek, 2026), and carelessness-like response patterns under standard indices in LLM-generated psychometric data (Mazzullo & Bulut, 2026)—but no prior study maps the mechanism $\times$ index $\times$ scale structure jointly, and none grounds it in a mixed-sample individual-level design. The scale axis is subtler: within-person flatness detection became uniformly strong only at full length, while longstring detection *acquired* its model dependence at full length. And the parametric-at-full-length run showed that the *paradigm split itself* is length-invariant while detection power is not: the consistency family's threshold-free AUC against amplified coherence rose from .65–.90 (20 items) to .77–1.00 (240 items), the conventional lower-tail family stayed at .01–.26, and the unamplified mechanism remained at ≈.50 for all thirteen indices at both lengths. The operating characteristic itself can also be non-monotone in $\pi$, so an operating point measured at one contamination rate does not extrapolate. A battery, in short, is not a measurement instrument for AI contamination; it is a particular claim about which mechanisms have been searched.

### 6.3 Detection is not certification

The second finding sharpens the first into the paper's central point: **detection power does not track harm, and the blind region of the standard stack is exactly the region where conclusions fail.** Against all four real models at all audited rates, the four conventional indices scored $F1 = .000$–$.017$ while the estimated population mean had moved by .10–.39 $SD$ and reliability had shifted as well. Even the best-detected adversary (Gemma, twin $F1 = .916$) biased the mean by .30 $SD$ at $\pi = .30$; detecting contamination well is not the same as the data being safe. It follows that no claim of the form "we screened for AI responses" implies a tolerance. What screening can support is a certificate: a statement of the form "for conclusions $(\Psi, \tau)$, under constraints $(C)$, against audited generators $(\mathcal{A}')$, the largest sustainable admixture is $\hat\pi^{*}(\tau)$," together with the false-positive floor and the re-audit triggers.

Nor can trained classifiers substitute for the audit. The near-perfect AUCs reported for purpose-built detectors (Kay & Vlasceanu, 2026) are *sample-level* separabilities between an all-LLM sample and an all-human sample; they do not imply usable individual-level detection within a mixed sample, which is a different statistical problem—our mixture cells with matched flag-rate budgets show how differently the two quantities behave (Section 5.2.7). Such classifiers also require labeled training data, offer no guarantee of generalization to the next generator, and are themselves part of the adaptive-adversary problem the certificate is designed to bound. A fixed battery audited at nominal flag rates, by contrast, makes a claim that holds for any member of a stated adversary class.

### 6.4 What tolerance is relative to

The $\Psi$-relativity of the definition is not a formal nicety; it carried real weight in the results. The same adversary class produced opposite vulnerability profiles across two functionals: coherent LLM contamination moved the latent mean by up to .39 $SD$ while inflating $\alpha$ by only .03, whereas straightline contamination inflated $\alpha$ by .07 while leaving the mean untouched (−.001 at $\pi = .30$). The small $\alpha$ movement under LLM contamination is not a ceiling artifact—straightline contamination pushes $\alpha$ up by .07 even at a baseline of .924—but reflects that LLM response vectors preserve the human inter-item covariance structure while shifting the overall location; reliability is nearly invariant to a pure location shift. The larger $\alpha$ inflation observed at 40 items (+.10) parallels that scale's lower baseline (.626) and is better read as baseline- and length-dependence of the inflation than as headroom near a ceiling. Location estimates are accordingly not "ceiling-free"—no functional is—they are simply *differently sensitive*. This is why the audit must name the functional, the tolerance, and the direction of expected bias, and why we recommend reporting at least one location functional alongside reliability-based ones. A complementary route is to change the functional itself: robust reliability coefficients and factor analyses (Christmann & Van Aelst, 2005; Zhang & Yuan, 2016; Zygmont & Smith, 2014) down-weight outlying data, and a certificate computed on a robust functional would report different—likely larger—tolerances for the contamination types those estimators resist. That is not an alternative to $\pi^{*}$ but an instance of it: the framework treats $(\Psi, \tau)$ as preregistered choices, and choosing a robust functional is one legitimate choice, with its own audited certificate.

### 6.5 The certificate workflow

Box 1 distills the results into the five-step workflow we propose. Two design choices deserve comment. First, the workflow's audited class combines parametric adversaries with real generators deliberately: the parametric spectrum makes failures attributable to mechanisms, and a dedicated deconfound run shows that the two studies' $\Psi$ difference is a realism effect rather than a scale-length effect—applying the same parametric coherent mechanisms at the full 240-item length leaves both functionals untouched ($|\Delta_{\hat\theta}| \leq .02$ $SD$ and $|\Delta\alpha| \leq .004$ at every audited rate), whereas the real generators at the same length and rates move the mean by .10–.39 $SD$. The mechanism is transparent: parametric coherence is generated *on* the fitted model, so a human calibration recovers its location exactly, whereas real generators respond in a style that the human calibration reads as higher trait levels. Real models are therefore not a luxury in the audit; they are the only auditors that capture the response styles actually reachable today. Second, the workflow treats the audited $\hat\pi^{*}(\tau)$ as an upper bound (Section 2.5): its warrant is the coverage of the audited class, and its validity is conditional on the white list and constraints in force. The certificate is therefore a *living* object: a new model release, a channel change, or a battery revision triggers re-audit, and the certificate states those triggers explicitly. What the certificate does not claim is equally important: it does not claim that individual AI respondents have been identified, that unaudited generators are harmless, or that the number transfers to other instruments.

### 6.6 Practical guidance

For applied researchers, the results translate into four recommendations. (a) *Report the battery and its tails.* A screening description that names indices but not tail directions is underspecified: `lz` screened in the lower tail saw nothing of the threat studied here; the same statistic screened in the upper tail was among the strongest detectors. (b) *Pair at least one model-referenced consistency-tail index with at least one distribution-referenced index, including a between-respondent similarity check.* The three signature families showed complementary coverage with partial overlap—the straightline anchor, for example, was caught by both the consistency-tail family and the within-person flatness indices—but each family also had exclusive catches, and a battery confined to one family carries structural blind spots of the other families' magnitude. (c) *Verify the false-positive floor empirically on clean data and report it*, including indices whose floor exceeds nominal (here: within-person $SD$, psychometric synonyms, entropy ratio at full length). (d) *Do not extrapolate operating characteristics across contamination rates or scale lengths*; evaluate the audit grid, and re-evaluate when the instrument changes length.

### 6.7 Limitations

Six limitations bound the claims. First, the demonstration uses one instrument family (IPIP-HEXACO inventories) and one human pool (United States volunteers from a web-based project); the *magnitudes* of $\Psi$ degradation and of $\pi^{*}$ are instrument-relative, and certificates must be re-audited per instrument. Second, the parametric adversary spectrum, while mechanism-structured, is a small parametric family; adversaries that adapt to a specific battery (true red-team optimization) lie outside it, and by the upper-bound logic of Section 2.5 such adversaries can only reduce tolerance—our $\hat\pi^{*}$ values should be read as optimistic until the audited class is enlarged. Third, the validity functionals measured here are two (reliability and a location estimate); structural and decision-level functionals remain to be audited. The end-to-end object $\Psi(W(G_{\pi}))$ is measured for two concrete deletion rules (Sections 4.2.6 and 5.2.8); other workflow components—robust estimators, down-weighting schemes, or model-based handling of flagged cases—remain to be audited, and screened-versus-unscreened comparisons of this kind have precedents in the careless-responding literature (Ertuna et al., 2026), so the new content is the AI-admixture version and the directional selection effects it reveals. Fourth, thresholds were calibrated from a single reference sample per scale; threshold uncertainty propagates to every reported rate, the mildly elevated floors of three indices at full length are one visible consequence, and the parametric run at full length showed that the inflation can be severe on some instruments (the `lz` flag rate of .37). Fifth, one index (psychometric synonyms) was undefined in a subset of batteries—structurally at 40 items, and in all straightline cells at 240 items—and was treated as unflagged there; the convention is disclosed and the affected records are reported with each result. Sixth, the LLM response data reflect one prompting regime (one anonymous adult per conversation, country-only demographic framing, temperature 1.0); other regimes—personas, demographic conditioning, higher or lower temperatures—will produce different $\mathcal{F}_A$ and must enter the audit separately.

### 6.8 Future directions

Three extensions follow directly. (a) *Adaptive red-teaming*: let the adversary class be optimized against a candidate battery, making the coverage argument constructive rather than enumerated. (b) *Screened-workflow certificates*: measure $\Psi(W(G_{\pi}))$ end-to-end for concrete deletion rules, pricing the false-positive selection effect against the residual contamination effect. (c) *Multi-instrument certificates*: the battery, thresholds, and $\Psi$ curves are all instrument-relative; a shared audit harness would make cross-instrument tolerance statements comparable. (d) *Expected-case tolerances*: the worst-case orientation of the definition is calibrated to adversarial contamination. Accidental contamination—respondents or research assistants using whatever generator they happen to invoke, without optimizing against the screen—draws from the audited class without adversarial selection, and an expected-case tolerance that averages rather than supremes over the audited class, weighted by usage prevalence, would be substantially larger; the certificate template accommodates both by stating the adversary class and its weighting. At the individual level, a companion framework for classifying AI-generated responses is developed elsewhere (under review); the present quantity operates upstream of any individual classification, at the level of what a design can promise.

### 6.9 Conclusion

Psychology's data are now adversarial in a specific, technical sense: a fraction of the rows can be produced by an optimization process rather than a person, at a rate the researcher cannot see. The response of record—screen and delete—confuses seeing with certifying. This paper offered the certifying object: a contamination tolerance $\pi^{*}(\tau)$ defined over preregistered conclusions, measured by audit, and reported with the conditions that make it true. Its empirical content in the demonstration is sobering—the standard screening stack was silent exactly where the validity functionals moved most—but the framework's point is constructive: tolerance is measurable, its inputs are registrable, and a field that expects synthetic respondents should start attaching numbers to what its instruments can absorb.

## Box 1. The contamination-tolerance certificate workflow

**Step 1 — Preregister the conclusions and tolerances.** State which validity functionals the instrument must protect ($\Psi$: e.g., population-mean level, reliability, selection rate) and the tolerance $\tau$ for each (e.g., $|\Delta_{\text{mean}}| \leq .10$ $SD$; $|\Delta\alpha| \leq .02$). The certificate is meaningless without both.

**Step 2 — Freeze the channel constraints.** Document the survey's response format, completion-time floor, attention checks, item randomization, and submission-rate limits. These define which response distributions are physically admissible, i.e., the boundary of $\mathcal{A}_{pass}$.

**Step 3 — Red-team audit on a $\pi$-grid.** For each audited generator—parametric adversaries spanning the mechanism axes (amplified-consistency, persona-coherent, noise-injected, random, straightline anchors) *and* the real generators reachable today—realize contaminated datasets at $\pi \in \{0, .05, .10, \ldots\}$ and record (i) the degradation curves of every preregistered $\Psi$, and (ii) the detection operating characteristic of the screening battery at each $\pi$.

**Step 4 — Verify the human false-positive floor.** On uncontaminated data, measure every index's flag rate against its nominal level and report excesses. The floor is charged to the workflow's account and disclosed in the certificate.

**Step 5 — Issue the certificate.** Report $\hat\pi^{*}(\tau)$ per functional (worst-case crossing of the audited curves), the white list of audited generators and their versions, the channel constraints, the battery version and tail directions, and the **re-audit triggers** (new generator releases, channel changes, battery revisions). The certificate lapses when a trigger fires; it never transfers to unaudited generators or other instruments.

## Table 1. The 13-index battery: paradigm, statistic, flag direction, and threshold rule

| Index | Paradigm | Statistic | Flag direction | Threshold rule |
|---|---|---|---|---|
| `lz_std` | model-referenced | standardized log-likelihood of the response vector under the fitted graded model at $\hat\theta_{\text{MLE}}$ | lower tail (too unlikely) | 5th pct |
| `lz_high` | model-referenced | the same $lz$ statistic | upper tail (too consistent for $\hat\theta$) | 95th pct |
| `lz_cv` | model-referenced | $lz$ with item and person parameters from 3-fold cross-validated refits (fold-fit MLE $\theta$) | lower tail | 5th pct |
| `U3poly` | model-referenced | van der Flier's $U3$ for polytomous items (PerFit) | lower tail | 5th pct |
| `Gnormed` | model-referenced | $G$-normed statistic for polytomous items (PerFit) | lower tail | 5th pct |
| `MAPdev` | model-referenced | mean absolute deviation of responses from model-implied expected responses | lower tail | 5th pct |
| `VR` | model-referenced | ratio of observed to model-implied within-person response variance | lower tail | 5th pct |
| `ent_ratio` | model-referenced | observed response entropy / mean model-implied entropy | lower tail | 5th pct |
| `MD` | distribution-referenced | Mahalanobis distance of the response vector from the sample centroid | upper tail | 95th pct |
| `IRV` | distribution-referenced | within-person $SD$ of item scores | lower tail | 5th pct |
| `LS` | distribution-referenced | longest run of identical consecutive responses | upper tail | 99th pct |
| `psychsyn` | distribution-referenced | proportion of endorsed psychometric-synonym item pairs (critical $r$ = .50) | lower tail | 5th pct |
| `twin` | distribution-referenced | maximum absolute correlation of a person's vector with any other respondent's | upper tail | 95th pct |

*Note.* All indices were computed from scratch with open-source components only (ltm; PerFit; careless; base R). The IRT path uses per-item observed-category relabeling and per-person MLE locations; expectations are computed on the original response scale. Flag directions were fixed a priori and verified against the empirical false-positive floor (Table 4).

## Table 2. Study 1: mean $F1$ by adversary and index (20 items, $n = 500$, 30 replications, rates averaged)

| Index | `ai_blur` | `ai_coherent` | `ai_coherent_k15` | `ai_mix` | `ai_persona` | `ai_persona_k1` | `random` | `straightline` |
|---|---|---|---|---|---|---|---|---|
| `lz_std` | .133 | .001 | .001 | .405 | .000 | .007 | .772 | .105 |
| `lz_high` | .138 | .521 | .399 | .014 | .537 | .193 | .000 | .041 |
| `lz_cv` | .361 | .029 | .050 | .704 | .024 | .130 | .914 | .264 |
| `U3poly` | .115 | .635 | .407 | .002 | .639 | .119 | .000 | .565 |
| `Gnormed` | .069 | .541 | .330 | .001 | .549 | .106 | .000 | .510 |
| `MD` | .222 | .000 | .006 | .530 | .000 | .079 | .721 | .000 |
| `LS` | .008 | .054 | .050 | .000 | .055 | .036 | .000 | .957 |
| `IRV` | .019 | .183 | .160 | .000 | .180 | .104 | .000 | .857 |
| `psychsyn` | .071 | .014 | .022 | .213 | .014 | .040 | .224 | .000 |
| `ent_ratio` | .107 | .163 | .137 | .106 | .162 | .087 | .156 | .808 |
| `VR` | .003 | .022 | .015 | .000 | .015 | .006 | .000 | .991 |
| `MAPdev` | .057 | .341 | .243 | .001 | .336 | .142 | .000 | .574 |
| `twin` | .024 | .247 | .158 | .001 | .241 | .080 | .000 | .904 |

*Note.* $F1$ is averaged over contamination rates $\pi \in \{.10, .20, .30\}$ and 30 replications. Amplified-coherence mechanisms are on-model for the graded response model with amplified discriminations ($k = 2$ or $1.5$); `ai_persona`/`ai_persona_k1` draw an independent person location per synthetic respondent.

## Table 3. Study 2 (240-item IPIP-HEXACO): mean $F1$ by source and index ($n = 500$, 10 replications, rates averaged)

| Index | Gemma 4 26B | GPT-OSS-120B | Qwen 3.8 27B | Qwen 3.5 122B | `random` | `straightline` |
|---|---|---|---|---|---|---|
| `lz_std` | .000 | .004 | .017 | .000 | .622 | .028 |
| `lz_high` | .964 | .937 | .740 | .938 | .000 | .503 |
| `lz_cv` | .000 | .005 | .018 | .000 | .652 | .030 |
| `U3poly` | .906 | .786 | .448 | .494 | .000 | .911 |
| `Gnormed` | .897 | .794 | .452 | .521 | .000 | .886 |
| `MD` | .000 | .000 | .000 | .000 | .905 | .000 |
| `LS` | .000 | .789 | .218 | .001 | .000 | .951 |
| `IRV` | .865 | .846 | .817 | .656 | .000 | .865 |
| `psychsyn` | .000 | .010 | .003 | .000 | .900 | .000 |
| `ent_ratio` | .711 | .843 | .668 | .069 | .000 | .834 |
| `VR` | .877 | .809 | .724 | .882 | .000 | .978 |
| `MAPdev` | .886 | .876 | .835 | .890 | .000 | .880 |
| `twin` | .915 | .906 | .887 | .915 | .000 | .916 |

*Note.* The `none` baseline (pure human samples) produced no flags by construction and is omitted. Complete-case human pool: 14,983.

## Table 4. Empirical false-positive floors in pure-human cells (30 cells of $n = 500$ per scale)

| Index | Nominal | 240-item | 40-item |
|---|---|---|---|
| `lz_std` | .05 | .053 | .049 |
| `lz_high` | .05 | .049 | .059 |
| `lz_cv` | .05 | .058 | .055 |
| `U3poly` | .05 | .047 | .042 |
| `Gnormed` | .05 | .055 | .040 |
| `MD` | .05 | .058 | .050 |
| `LS` | .01 | .021 | .006 |
| `IRV` | .05 | .065 | .041 |
| `psychsyn` | .05 | .072 | .000 |
| `ent_ratio` | .05 | .080 | .039 |
| `VR` | .05 | .053 | .038 |
| `MAPdev` | .05 | .058 | .041 |
| `twin` | .05 | .042 | .035 |

*Note.* Study 1 thresholds are calibrated at nominal rates on a clean reference dataset by construction; the 40-item floors come from the scale-replication run.

## Table 5. Study 2 (240 items): Psi degradation and the certificate reading

**Panel A — degradation of the estimated population mean ($d_{\hat\theta}$, in $SD$ units; clean baseline $\alpha_0 = .924$):**

| Source | $\pi = .10$ | $\pi = .20$ | $\pi = .30$ |
|---|---|---|---|
| Gemma 4 26B | +.103 | +.213 | +.303 |
| GPT-OSS-120B | +.131 | +.270 | +.393 |
| Qwen 3.8 27B | +.103 | +.203 | +.303 |
| Qwen 3.5 122B | +.134 | +.272 | +.391 |
| `random` | +.013 | +.032 | +.033 |
| `straightline` | +.004 | −.011 | −.001 |

**Panel B — degradation of Cronbach's $\alpha$ ($d_\alpha$):**

| Source | $\pi = .10$ | $\pi = .20$ | $\pi = .30$ |
|---|---|---|---|
| Gemma 4 26B | +.005 | +.010 | +.011 |
| GPT-OSS-120B | +.016 | +.024 | +.031 |
| Qwen 3.8 27B | +.007 | +.013 | +.017 |
| Qwen 3.5 122B | +.014 | +.022 | +.027 |
| `random` | −.008 | −.014 | −.027 |
| `straightline` | +.057 | +.064 | +.069 |

**Panel C — the audit reading (worst-case crossing of the audited curves, linear interpolation):**

| Preregistered tolerance $\tau$ | $\hat\pi^{*}(\tau)$: four real generators | $\hat\pi^{*}(\tau)$: full audited class (incl. anchors) |
|---|---|---|
| $|\Delta\alpha| \leq .01$ | < .10 | < .10 |
| $|\Delta\alpha| \leq .02$ | ≈ .15 | < .10 |
| $|\Delta\alpha| \leq .03$ | ≈ .29 | < .10 |
| $|\Delta\alpha| \leq .05$ | not reached within the grid | < .10 |
| $|\Delta\alpha| \leq .06$ | — | ≈ .14 |
| $|\Delta_{\hat\theta}| \leq .05$ $SD$ | < .10 | < .10 |
| $|\Delta_{\hat\theta}| \leq .10$ $SD$ | < .10 | < .10 |
| $|\Delta_{\hat\theta}| \leq .20$ $SD$ | ≈ .15 | ≈ .15 |
| $|\Delta_{\hat\theta}| \leq .25$ $SD$ | — | ≈ .18 |
| $|\Delta_{\hat\theta}| \leq .30$ $SD$ | — | ≈ .22 |

*Note.* The latent-mean columns are identical because the anchors' mean-shifts (+.01–.03 $SD$) are dominated by the generators' (+.13–.39 $SD$); the $\alpha$ columns differ because straightline contamination is the most $\alpha$-damaging adversary in the audited class (+.069 at $\pi = .30$). The audited tolerance is computed on unscreened contaminated data and is an upper bound relative to any larger adversary class (Section 2.5).

## Table 6. Study 1: end-to-end workflow analysis (20 items; deletion rules applied to every contaminated dataset; $\Psi$ recomputed on survivors under the fixed reference calibration)

| Adversary | Rule | $\pi$ | Deleted | Residual contamination | Human loss | $d_{\hat\theta}$ unscreened | $d_{\hat\theta}$ screened | $d_\alpha$ unscreened | $d_\alpha$ screened |
|---|---|---|---|---|---|---|---|---|---|
| `ai_coherent` | any-of-13 | .10 | .546 | .027 | .458 | +.002 | −.062 | +.003 | −.015 |
| `ai_coherent` | any-of-13 | .20 | .575 | .055 | .399 | −.002 | −.117 | +.006 | −.013 |
| `ai_coherent` | any-of-13 | .30 | .637 | .106 | .377 | −.001 | −.088 | +.008 | NA |
| `ai_coherent` | classic-5 | .10 | .171 | .101 | .155 | +.002 | +.022 | +.003 | −.004 |
| `ai_coherent` | classic-5 | .20 | .174 | .210 | .147 | −.002 | −.004 | +.006 | +.001 |
| `ai_coherent` | classic-5 | .30 | .211 | .325 | .167 | −.001 | +.005 | +.008 | +.004 |
| `ai_persona_k1` | any-of-13 | .10 | .477 | .096 | .428 | +.008 | −.031 | +.000 | −.019 |
| `ai_persona_k1` | any-of-13 | .20 | .479 | .201 | .384 | −.012 | −.072 | −.000 | −.017 |
| `ai_persona_k1` | any-of-13 | .30 | .488 | .293 | .338 | +.009 | −.051 | −.000 | −.018 |
| `ai_persona_k1` | classic-5 | .10 | .155 | .099 | .139 | +.008 | +.036 | +.000 | −.009 |
| `ai_persona_k1` | classic-5 | .20 | .147 | .199 | .117 | −.012 | −.004 | −.000 | −.007 |
| `ai_persona_k1` | classic-5 | .30 | .152 | .301 | .108 | +.009 | +.022 | −.000 | −.008 |
| `random` | any-of-13 | .10 | .640 | .002 | .541 | +.009 | +.022 | −.011 | −.025 |
| `random` | any-of-13 | .20 | .828 | .028 | .632 | +.007 | +.025 | −.025 | −.021 |
| `random` | any-of-13 | .30 | .880 | .125 | .593 | +.012 | +.141 | −.039 | NA |
| `straightline` | any-of-13 | .10 | .569 | .000 | .469 | −.027 | −.011 | +.007 | −.013 |
| `straightline` | any-of-13 | .20 | .672 | .000 | .472 | −.055 | −.032 | +.013 | −.007 |
| `straightline` | any-of-13 | .30 | .756 | .000 | .456 | −.072 | +.022 | +.018 | +.001 |
| `straightline` | classic-5 | .10 | .263 | .000 | .163 | −.027 | +.026 | +.007 | −.005 |
| `straightline` | classic-5 | .20 | .393 | .000 | .193 | −.055 | +.003 | +.013 | +.002 |
| `straightline` | classic-5 | .30 | .570 | .000 | .270 | −.072 | +.013 | +.018 | +.008 |

*Note.* "Deleted" is the fraction of all respondents removed by the rule; "residual contamination" is the contaminated share among survivors; "human loss" is the fraction of true-clean respondents deleted (the union false-positive rate of the rule). Screened values are means over 30 replications; NA = survivor-based $\alpha$ undefined in at least one replication. The negative screened $d_{\hat\theta}$ under any-of-13 reflects directional selection: the consistency-tail indices flag respondents whose response patterns look most consistency-like, which at this scale length are disproportionately high-trait respondents, so deletion removes the upper end of the trait distribution even when the contamination itself is fully detected.

*Note.* Degradation is the contaminated sample minus its own clean counterpart (same respondents). The four model rows in Panels A–B are the audited generator class of the illustration; the anchors are shown for contrast.

## Table 7. Study 2 (240 items): end-to-end workflow analysis against real generators ($d_{\hat\theta}$ in $SD$; survivors rescored under the fixed reference calibration)

| Rule | $\pi$ | Metric | Gemma 4 26B | GPT-OSS-120B | Qwen 3.8 27B | Qwen 3.5 122B |
|---|---|---|---|---|---|---|
| unscreened | .10 | $d_{\hat\theta}$ | +.103 | +.131 | +.103 | +.134 |
| unscreened | .30 | $d_{\hat\theta}$ | +.303 | +.393 | +.303 | +.391 |
| any-of-13 | .10 | $d_{\hat\theta}$ screened | +.040 | +.027 | +.022 | −.005 |
| any-of-13 | .30 | $d_{\hat\theta}$ screened | +.054 | +.006 | +.006 | NA |
| any-of-13 | .10 | deleted / residual | .445 / .000 | .443 / .000 | .440 / .002 | .441 / .000 |
| any-of-13 | .30 | deleted / residual | .859 / .000 | .787 / .000 | .708 / .003 | .866 / .000 |
| classic-5 | .10 | $d_{\hat\theta}$ screened | −.056 | −.053 | −.046 | +.010 |
| classic-5 | .30 | $d_{\hat\theta}$ screened | NA | NA | NA | +.286 |
| classic-5 | .10 | deleted / residual | .356 / .000 | .348 / .003 | .323 / .012 | .316 / .054 |
| classic-5 | .30 | deleted / residual | .814 / .000 | .739 / .011 | .637 / .061 | .726 / .389 |
| none (pure human) | — | deleted / screened $d_{\hat\theta}$ | any-of-13: .336 / −.007 | | classic-5: .210 / −.042 | |

*Note.* Screened values are means over 10 replications; residual contamination is the contaminated share among survivors; "none" rows give the screen's cost on clean data (deleted = union false-positive rate; screened $d_{\hat\theta}$ = pure selection bias). NA = survivor-based location estimate undefined in at least one replication (over-deletion at $\pi = .30$). The unscreened rows reproduce Table 5A. Regenerated from `study2_240_v5_e2e_summary.csv`.

## Figure captions

**Figure 1.** *Detection operating characteristics at full scale.* Mean $F1$ as a function of contamination rate $\pi$ for Gemma 4 26B at 240 items, for the consistency-tail indices (`lz_high`, `twin`, `MAPdev`, `U3poly`, `IRV`), the blind workhorses (`lz_std`, `lz_cv`, `MD`, `psychsyn`), and the entropy-ratio index, whose curve rises and then collapses (.769/.926/.438). The horizontal band marks $F1 = 0$. Data: `study2_240_results.csv`.

**Figure 2.** *The footprint map: three signatures, three mechanisms.* Mean $F1$ aggregated over the indices in each signature family (consistency-tail: `lz_high`, `U3poly`, `Gnormed`, `MAPdev`, `VR`, `ent_ratio`, `IRV`, `LS`; atypicality: `lz_std`, `lz_cv`, `MD`, `psychsyn`; similarity: `twin`) against three mechanisms (coherent LLM contamination averaged over the four models; `random`; `straightline`), at 240 items. Family means: consistency-tail .69/.00/.85; atypicality .00/.77/.01; similarity .91/.00/.00. Data: `study2_240_results.csv`.

**Figure 3.** *Model and scale fingerprints.* Heatmaps of mean $F1$ (models $\times$ indices) at 240 and 40 items with identical seeds and injections. The 40-item panel shows the five-fold within-index swings (e.g., `IRV` .176–.910) that disappear at full length, and the longstring dependence that appears only at full length. Data: `study2_results.csv`, `study2_240_results.csv`.

**Figure 4.** *Psi degradation and the certificate reading.* Top: $d_{\hat\theta}$ (in $SD$) against $\pi$ for the four real models at 240 items. Bottom: $d_\alpha$. Dashed horizontal lines mark example tolerances ($\tau = .10$ $SD$; $\Delta\alpha = .02$); the crossings mark the audited $\hat\pi^{*}(\tau)$. Data: `psi_s2_240_summary.csv`.

## References

*(Bibliographic details were verified against Crossref, OpenAlex, and Semantic Scholar records on 2026-12-25/27; no entries remain unverified. Fifteen further references were added during the two revision rounds after systematic novelty searches, which also repositioned the novelty claim (Section 1) and expanded Section 2.6.)*

Argyle, L. P., Busby, E. C., Gubler, M., Howe, T., Rytting, C. L., & Wingate, D. (2023). Out of one, many: Using language models to simulate human samples. *Political Analysis, 31*(3), 337–351. https://doi.org/10.1017/pan.2023.2

Bandyopadhyay, A. P. (2026). *What can data certify about a causal claim? Violation floors, certification ceilings, and the weak-instrument statistics* [Working paper]. SSRN. https://doi.org/10.2139/ssrn.7530080

Ashton, M. C., Lee, K., & Goldberg, L. R. (2007). The IPIP-HEXACO scales: An alternative, public-domain measure of the personality constructs in the HEXACO model. *Personality and Individual Differences, 42*(8), 1515–1526. https://doi.org/10.1016/j.paid.2006.10.027

Bisbee, J., Clinton, J. D., Dorff, C., Kenkel, B., & Larson, J. M. (2024). Synthetic replacements for human survey data? The perils of large language models. *Political Analysis, 32*(4), 401–416. https://doi.org/10.1017/pan.2024.5

Bulut, O. (2026a). *mirtverse: Accessible, AI-ready item response theory in R with mirt*. PsyArXiv. https://doi.org/10.31234/osf.io/j9ya7_v1

Bulut, O. (2026b). *mirtverse* (Version 0.7.0) [R package]. Zenodo. https://doi.org/10.5281/zenodo.24696833

Bulut, O., & Dilek, I. (2026). Evaluating whether LLM-generated respondents can stand in for real people in personality assessment: A cross-national comparison. *Psychology International, 8*(4), 85. https://doi.org/10.3390/psycholint8040085

Chalmers, R. P. (2012). mirt: A multidimensional item response theory package for the R environment. *Journal of Statistical Software, 48*(6), 1–29. https://doi.org/10.18637/jss.v048.i06

Christmann, A., & Van Aelst, S. (2005). Robust estimation of Cronbach's alpha. *Journal of Multivariate Analysis, 97*(7), 1660–1674. https://doi.org/10.1016/j.jmva.2005.05.012

Curran, P. G. (2016). Methods for the detection of carelessly invalid responses in survey data. *Journal of Experimental Social Psychology, 66*, 4–19. https://doi.org/10.1016/j.jesp.2015.07.006

Dominguez-Olmedo, R., Hardt, M., & Mendler-Dünner, C. (2024). Questioning the survey responses of large language models. *Advances in Neural Information Processing Systems, 37*, 45850–45878. https://doi.org/10.52202/079017-1458

Donoho, A. W., & Huber, P. J. (1983). The notion of breakdown point. In P. J. Bickel, K. A. Doksum, & J. L. Hodges (Eds.), *A festschrift for Erich L. Lehmann* (pp. 157–184). Wadsworth.

Drasgow, F., Levine, M. V., & Williams, E. A. (1985). Appropriateness measurement with polychotomous item response models and standardized indices. *British Journal of Mathematical and Statistical Psychology, 38*(1), 67–86. https://doi.org/10.1111/j.2044-8317.1985.tb00817.x

Emons, W. H. M. (2008). Nonparametric person-fit analysis of polytomous item scores. *Applied Psychological Measurement, 32*(3), 224–247. https://doi.org/10.1177/0146621607302479

Ertuna, L., Kaya-Uyanik, G., & Gençaslan, D. (2026). More than just noise: Careless responding and its systematic effects on reliability, validity, and measurement. *Frontiers in Psychology, 17*, 1815225. https://doi.org/10.3389/fpsyg.2026.1815225

Hampel, F. R. (1974). The influence curve and its role in robust estimation. *Journal of the American Statistical Association, 69*(346), 383–393. https://doi.org/10.1080/01621459.1974.10482962

Han, J., Song, W., Lee, J., & Jo, Y. (2026). Quantifying data contamination in psychometric evaluations of LLMs. In *Findings of the Association for Computational Linguistics: EACL 2026* (pp. 6070–6088). Association for Computational Linguistics. https://doi.org/10.18653/v1/2026.findings-eacl.319

Horowitz, J. L., & Manski, C. F. (1995). Identification and robustness with contaminated and corrupted data. *Econometrica, 63*(2), 281–302. https://doi.org/10.2307/2951627

Huang, J. L., Curran, P. G., Keeney, J., Poposki, E. M., & DeShon, R. P. (2011). Detecting and deterring insufficient effort responding to surveys. *Journal of Business and Psychology, 27*(1), 99–114. https://doi.org/10.1007/s10869-011-9231-8

Kay, C. S., & Vlasceanu, M. (2026). *A scale for detecting LLM-generated responses in online survey research*. PsyArXiv. https://doi.org/10.31234/osf.io/4p7ns_v5

Lukauskas, M., & Šarkauskaitė, V. (2026). *Plausible but not valid: A psychometric audit of LLMs as synthetic survey respondents*. arXiv. https://doi.org/10.48550/arxiv.2608.14606

Mazzullo, E., & Bulut, O. (2026). Diversity and carelessness in LLM-generated psychometric data: Implications for data quality and trust. *Computers, 15*(9), 562. https://doi.org/10.3390/computers15090562

Masten, M. A., & Poirier, A. (2020). Inference on breakdown frontiers. *Quantitative Economics, 11*(1), 41–111. https://doi.org/10.3982/qe1288

Meade, A. W., & Craig, S. B. (2012). Identifying careless responses in survey data. *Psychological Methods, 17*(3), 437–455. https://doi.org/10.1037/a0028085

Meijer, R. R., & Sijtsma, K. (2001). Methodology review: Evaluating person fit. *Applied Psychological Measurement, 25*(2), 107–135. https://doi.org/10.1177/01466210122031957

Nosek, B. A., Ebersole, C. R., DeHaven, A. C., & Mellor, D. T. (2018). The preregistration revolution. *Proceedings of the National Academy of Sciences, 115*(11), 2600–2606. https://doi.org/10.1073/pnas.1708274114

Open-Source Psychometrics Project. (2014). *HEXACO raw data*. http://openpsychometrics.org/_rawdata/

R Core Team. (2026). *R: A language and environment for statistical computing*. R Foundation for Statistical Computing.

Rizopoulos, D. (2006). ltm: An R package for latent variable modeling and item response theory analyses. *Journal of Statistical Software, 17*(5), 1–25. https://doi.org/10.18637/jss.v017.i05

Salecha, A., Ireland, M. E., Subrahmanya, S., Sedoc, J., Ungar, L. H., & Eichstaedt, J. C. (2024). Large language models display human-like social desirability biases in Big Five personality surveys. *PNAS Nexus, 3*(12), pgae533. https://doi.org/10.1093/pnasnexus/pgae533

Samejima, F. (1969). *Estimation of latent ability using a response pattern of graded scores* (Psychometrika Monograph No. 17). Psychometric Society.

Schroeders, U., Schmidt, C., & Gnambs, T. (2021). Detecting careless responding in survey data using stochastic gradient boosting. *Educational and Psychological Measurement, 82*(1), 29–56. https://doi.org/10.1177/00131644211004708

Tendeiro, J. N., Meijer, R. R., & Niessen, A. S. M. (2016). PerFit: An R package for person-fit analysis in IRT. *Journal of Statistical Software, 74*(5), 1–27. https://doi.org/10.18637/jss.v074.i05

van der Flier, H. (1982). Deviant response patterns and comparability of test scores. *Journal of Cross-Cultural Psychology, 13*(3), 267–298. https://doi.org/10.1177/0022002182013003001

Ward, M. K., & Meade, A. W. (2023). Dealing with careless responding in survey data: Prevention, identification, and recommended best practices. *Annual Review of Psychology, 74*, 577–596. https://doi.org/10.1146/annurev-psych-040422-045007

Wang, P., Zou, H., Yan, Z., Guo, F., Sun, T., & Xiao, Z. (2024). *Not yet: Large language models cannot replace human respondents for psychometric research*. OSF. https://doi.org/10.31219/osf.io/rwy9b

Westwood, S. J. (2025). The potential existential threat of large language models to online survey research. *Proceedings of the National Academy of Sciences, 122*(47), e2518075122. https://doi.org/10.1073/pnas.2518075122

Zhang, B., & Walker, C. M. (2008). Impact of missing data on person–model fit and person trait estimation. *Applied Psychological Measurement, 32*(6), 466–479. https://doi.org/10.1177/0146621607307692

Zhang, Z., & Yuan, K.-H. (2016). Robust coefficients alpha and omega and confidence intervals with outlying observations and missing data: Methods and software. *Educational and Psychological Measurement, 76*(3), 387–411. https://doi.org/10.1177/0013164415594658

Zygmont, C., & Smith, M. R. (2014). Robust factor analysis in the presence of normality violations, missing data, and outliers: Empirical questions and potential solutions. *The Quantitative Methods for Psychology, 10*(1), 40–55. https://doi.org/10.20982/tqmp.10.1.p040

## Transparency and Open Practices

All data and code are openly available at https://github.com/zhaodexuan/pistar (Zenodo: concept DOI https://doi.org/10.5281/zenodo.25677191, which resolves to the latest release — v0.2.0 at submission; the v0.1.0 snapshot cited at first submission is archived as https://doi.org/10.5281/zenodo.25677192). Every number in this manuscript is regenerable from the versioned scripts and fixed seeds that accompany the submission; the single-file analysis driver (`replication/scripts/PISTAR_analysis_submission.R`) verifies bit-level consistency with the archived results at run time. The analysis code is a single self-contained R script family (`pistar_analysis.R`, `pistar_s2_240.R`, `pistar_psi.R`, `pistar_psi_240.R`, and the revision pipeline `pistar_v5_core.R` with runners `pistar_v5_s1.R`, `pistar_v5_s2.R`, `pistar_s2_240_param.R`, plus a smoke-test generator and audit scripts) whose only dependencies are open-source packages (`ltm`, `PerFit`, `careless`, base R); every number in the manuscript is regenerable from fixed seeds, and interrupted runs resume deterministically. The synthetic-respondent data are distributed under GPL-3.0-or-later with the `mirtverse` package (Bulut, 2026b); the human response data are publicly released secondary data from the Open-Source Psychometrics Project (2014). The study used no new human data collection; no human-subjects approval was required for the secondary analysis of de-identified public data and the use of synthetic (non-human) LLM responses. This draft was prepared without preregistration; the certificate workflow in Box 1 specifies what a preregistered deployment requires. **[V — repository DOIs for the replication package to be added at submission]**

## Author Note

The LLM response data analyzed here were generated by Okan Bulut and Ismail Dilek (Bulut & Dilek, 2026) and distributed with the `mirtverse` package; we thank the Open-Source Psychometrics Project for releasing the human response data. The authors declare no conflicts of interest. *(Funding statement to be completed by the authors.)* Correspondence concerning this article should be addressed to Dan Zhu, Basic Education College, Putian University, Putian, Fujian, China (email: zhudan@ptu.edu.cn).

*(Production notes: running head CONTAMINATION TOLERANCE; JARS-Quant checklist to be completed against Sections 4.1–5.1; references verified against Crossref/OpenAlex records on 2025-12-25, with three bibliographic corrections applied (Huang et al. year and journal; PerFit authorship and journal; Meijer & Sijtsma title) — see the reference-list headnote; the four figures are generated from the replication package's result files.)*
