# π\* 论文骨架（目标期刊：Psychological Methods）

> **状态更新 2026-12-25**：完整英文初稿已撰写 → `PISTAR_manuscript_v1.md`
> （约 9,600 词含表格文献；题名采用陈述式 A；全部数字对审计输出逐一核对）。
> 本骨架保留作为撰写地图与决策记录；后续修订以初稿为准。
>
> 状态：骨架 v1（2026-12-24）。全部数字来自 `pistar_analysis.R` 全量运行（117.6 min，零错误），
> 审计锚点见 `NOTES_citation_and_fixes.md`；结果文件 `pistar/results/study{1,2}_summary.csv`。
> 代码：`pistar_analysis.R`（136 表达式，零 ierdetect/awld 依赖，确定性种子，断点续跑）。

---

## 0. 标题（已定 2026-12-24：陈述式，去问号）

**采用**：*The Contamination Tolerance of Psychological Measures: A Breakdown-Point Analogue for Validity Conclusions Under AI-Generated Survey Responses*

- 决策理由：设问式标题在心理学期刊合法且常见，但方法学贡献用陈述句更稳，
  且主副标题分工后设问的信息量重复。主标题前置量名（与量命名
  "contamination tolerance" 直接呼应），副标题承载 breakdown point 血统。
- 备选存档：B *How Much AI Contamination a Survey Can Tolerate: A Breakdown-Point
  Analogue for Validity Conclusions Under Synthetic Respondents*（保留原句式仅去问号）；
  C *Certifying Contamination Tolerance: A Breakdown-Point Analogue for the Validity
  of Human-Data Conclusions Under AI-Generated Responses*（强调证书动作）。

---

## 1. Abstract（英文草稿，可直接改用）

Large language models (LLMs) can complete psychological questionnaires with a plausibility that undermines the human-data assumption behind every survey-based inference. Current practice responds with screening: responses pass through careless- and AI-detection batteries, flagged cases are dropped, and the remainder are treated as human. We show that this practice confuses detection with certification. Across 720 simulated datasets spanning a parametric adversary spectrum and 210 datasets contaminated by four real open-weight LLMs (59,611 synthetic IPIP-HEXACO respondents), a 13-detector battery exhibited paradigm-level blind spots: likelihood- and distance-based indices were nearly blind to coherent AI contamination (F1 ≤ .03) yet caught random noise, whereas distributional indices detected the same contamination (F1 up to .93) — and the profile of working versus blind detectors changed with the generating model (e.g., IRV: F1 = .91 for one model vs. .18 for another). Because no fixed screening stack supports an adversary-invariant claim, we formalize what screening *can* support: π\*(τ), a contamination-tolerance quantity defined as the largest admixture proportion for which the worst-case admissible adversary keeps a preregistered validity functional within τ of its human-data value — a breakdown-point analogue whose inputs are all measurable or preregisterable (channel constraints, red-team audit, human false-positive floor). We distill the empirical lessons into a five-step certificate workflow and release a self-contained, dependency-light replication package.

（约 210 词；若期刊限 250 词内可直接用。数字锚点：F1 ≤ .03 = 四盲方法对 4 真模型上界；.93 = twin_high@qwen35；.91/.18 = irv@gemma/qwen35。）

---

## 2. 正文骨架

### 2.1 Introduction（5 段逻辑链）

- **¶1 威胁（Threat）**：LLM 已能以真人级合理性完成量表（合成被试文献：Argyle et al. 2023 机器偏见人格；Bulut 2026 coverage strip——4 开源模型覆盖真实人群 17%–45%）；调查欺诈工业化。人的数据假设在规模上可证伪。
  - lift-ready 主题句：*"The assumption that survey responses come from humans is now empirically falsifiable at scale."*
- **¶2 现状防御（Practice）**：筛查栈 = person-fit（lz、U3、Gnormed）+ careless 指标（LS、IRV、psychsyn、MAH、even/odd）+ 新兴 AI 检测。惯例：报警即删，剩下的当人类数据。引用 careless/person-fit 综述（Meijer & Sijtsma 2001; Curran 2016）。
  - lift-ready：*"Screening has become the field's default immune system."*
- **¶3 实证缺口（本研究的实证论点）**：检测效度 = f(生成机制) × 检测范式，不是检测器固有属性。预演四个发现：(a) 四盲（lz_std/lz_cv/md/psychsyn 对连贯 AI F1≈0，却能抓随机）；(b) 尾向签名（lz_high 抓连贯 .63–.93，lz_std 全盲——同一统计量相反尾）；(c) 模型依赖（irv .91 vs .18）；(d) 噪声悖论（掺 20% 噪声使似然族苏醒 .36，掺 50% 达 .74，而一致性族反而熄灭）。
  - lift-ready：*"What a screening battery can and cannot see is a joint property of the detector and the adversary — not a fixed attribute of the battery."*
- **¶4 概念缺口（需要的新量）**：筛查主张若无可容忍污染比例的陈述，就只是"我们筛查过"而不是效度证书。鲁棒统计学用 breakdown point 解决了同构问题（估计量能吸收多大污染而结论不变）；测量学缺对应物 → 提出 π\*(τ)。
  - lift-ready：*"Robust statistics answered the analogous question with the breakdown point; measurement has yet to ask it."*
- **¶5 贡献 + 路线图**：(i) π\*(τ) 形式定义（输入全部可测/可预注册）；(ii) 双实证（参数对手谱系 + 真实开源模型）证明容忍度是对手相对的；(iii) 五步证书工作流；(iv) 复制包（单文件 R、13 指标电池、依赖仅 ltm/PerFit/careless/base）。

### 2.2 The π\* Quantity（形式节）

- **记号**：响应矩阵 X；人类响应分布 F_H；对手分布 F_A；混合 G_π ~ (1−π)F_H + πF_A；效度泛函 Ψ（信度、因子结构、潜均值差、选择切点……）；可容许对手类 A_pass。
- **定义**：
  π\*(τ) = sup{ π : sup_{F_A∈A_pass} |Ψ(G_π) − Ψ(F_H)| ≤ τ }
- **A_pass 的三个可审计约束**（全部实测或预注册——这是"设计层导出量"的要义）：
  1. **通道物理约束 F_K**：响应格式可行性、作答时长下限、注意力检查、提交频率上限——生成器"能推过通道"的应答集；
  2. **红队审计界**：审计生成器族（参数谱系 + 真实模型白名单）上的最坏情形；
  3. **人类 FPR 底线 α_H**：筛查同样会误删人类应答——删人本身移动 Ψ，证书必须双侧计价。
- **性质**：(a) 对 τ 单调；(b) 对对手强度非增；(c) 电池相对（换了筛查栈要重测）；(d) **Ψ 相对**（同一污染对不同 Ψ 容忍度不同：连贯 AI 下 α 几乎不动 +.008@π=.30，但选择决策可被致敏——见 Discussion）。
- **估计与报告**：证书下界 π̂\*(τ) = min over 审计族对手（保守量）；证书 = {π̂\*, 审计生成器白名单, 复测触发条件}；新生成器出现 → 证书失效待复测（living certificate）。
- **命名避险段**（防审稿人混淆）：与 (a) breakdown point（估计量固有、对手无界）——π\* 是设计相对、审计类有界；(b) tolerance interval（抽样内容/置信）——同名不同物，文中一次澄清；(c) gross-error sensitivity——π\* 是其设计层离散化。建议正文用 "contamination tolerance"（污染容忍度），符号 π\*。

### 2.3 Overview of the Two Studies

- Study 1 = 内部效度：参数化对手谱系（k=2 → k=1.5 → persona → persona-k1 → blur → mix → random → straightline），机制可解析归因。
- Study 2 = 外部效度：4 个真实开源权重模型（Gemma 4 26B / GPT-OSS-120B / Qwen 3.8 27B / Qwen 3.5 122B）+ 真人池污染注入。
- **尺度（决策 2026-12-25）**：Study 2 主文用 240 题全集（`pistar_s2_240.R`，7.2 h，
  零额外 NA）；40 题子集版（同种子）作为量表长度敏感性分析入补充材料
  （格级一致率 94.1%，核心方法 mean|dF1| ≤ .052）。
- 同一 13 指标电池、同一阈值校准约定、同一指标（F1/sens/spec/flagRate）→ 两矩阵可直接并读。

### 2.4 Study 1: Method（小节清单）

1. **Data-generating process**：GRM，J=20，K=5（0–4 计分），a ~ U(1.5, 3.5)，阈值 b 排序 N(0,1)，θ ~ N(0,1)，n=500；网格 8 对手 × 3 污染率（.10/.20/.30）× 30 重复 = 720 数据集。
2. **Adversary spectrum**（作为论文贡献之一正式定义——生成器无关的对手轴）：
   - `ai_coherent`（k=2）/`ai_coherent_k15`（k=1.5）：以被试自身 θ 生成，判别力放大 k（"高一致度 AI"）；
   - `ai_persona`（k=2）/`ai_persona_k1`（k=1）：每条 AI 应答独立抽取 θ_p（人设一致性）；
   - `ai_blur`（80% 连贯 + 20% 均匀）/`ai_mix`（50/50）：噪声注入轴；
   - `random`（均匀）/`straightline`（常数）：经典 careless 锚点。
3. **Detection battery**：13 指标（Table 1 给公式与尾向）：lz_std/lz_high（同一 lz 的下/上尾）、lz_cv（3 折 CV-GRM 重拟合版 lz，cvSeed=125）、U3poly、Gnormed.poly、MD、LS、IRV（SD 实现）、psychsyn、ent_ratio、VR、MAPdev、twin（max correlation）。
4. **Threshold calibration**：干净参照样本（seed 999）分位数：下尾 .05（lz_std/U3/Gn/IRV/ent/VR/MAPdev/psychsyn/lz_cv）、上尾 .95（lz_high/twin）、MD .95、LS .99；FPR 底线实测验证。
5. **Implementation**：单文件 R；IRT 路径 = 逐题观测类别重标记 + 逐人 MLE θ（污染致类别丢失稳健）；期望在原始量表计算；依赖 ltm/PerFit/careless/base R；全部种子固定。

### 2.5 Study 1: Results（小节清单 + 数字）

1. **范式互补 2×2（核心表 + Figure 2）**：mean F1（rate+rep 平均）：
   - 纯连贯族（coherent/k15/persona/persona-k1）：似然/距离族全盲（lz_std .000–.007、md .000–.079）；一致性族检出（u3 .119–.639、gn .106–.549、lz_high .193–.537、mapdev .142–.341）。
   - 掺噪族（blur/mix）：反转——似然族苏醒（blur: lz_cv .361、md .222、lz_std .133；mix: lz_cv .675–.743、md .462–.572、lz_std .266–.539），一致性族熄灭（u3 .002–.115、twin .002–.031）。
   - random：似然族 .47–.77；straightline：一致性族 .57–.92（u3/gn/ent/VR/MAPdev）+ LS .957，但 lz_std .105、twin .000。
2. **对手剂量效应**：k=2 → k=1.5 → persona-k1，u3 .635 → .407 → .119；lz_high .521 → .399 → .193——对手越"温和"越接近人类，检测越难（π\* 随对手强度非增的实证对应）。
3. **噪声悖论**：20% 噪声即可部分唤醒似然族（.13–.36），50% 达 .41–.74；同时一致性族对掺噪 AI 全灭——"完美连贯"正是 AI 的检测盲区，掺噪反而暴露。
4. **FPR 底线**：参照样本校准在纯数据上的实测（Table 4）。
5. **Ψ 退化（已补算，pistar_psi.R）**：20 题模拟中连贯 AI 对 Ψ 几乎无害——
   d_alpha +.003/+.006/+.008（π=.1/.2/.3，复现旧实验 +.008 锚点 ✓），
   d_mtheta |Δ| ≤ .01；掺噪/随机才使 α 下移（mix −.023、random −.039@.3）。
   straightline 使 α 上移 +.018、潜均值下移 −.072@.3。

### 2.6 Study 2: Method（小节清单）

1. **Human data**：IPIP-HEXACO 240 题（public domain；Ashton, Lee & Goldberg 2007）；Open-Source Psychometrics Project 2014 公开数据集；本文用美国池完全例 15,008 人（原始 17,874，含 117 个越界值编码 0 → NA，实际缺失多于数据文档所述——披露）。
2. **LLM data**：mirtverse v0.7.0（Bulut 2026, Zenodo 24696833，GPL-3.0-or-later）：59,611 合成应答，4 开源模型（checkpoint 与硬件细节可引用数据文档：Aleph Gateway / Vulcan 集群），3 国 × 10 次尝试 × ~500 人，temperature 1.0，2026 年 7–9 月生成；每人独立对话、提示仅含国家差异、题目按原序 6 块呈现。
3. **Subsetting**：40 题系统子集（每 6 题取 1）× 美国真人池；battery n=500（10 重复），LLM 行按模型抽样注入；7 对手 × 3 污染率 × 10 重复 = 210 数据集（含 'none' 纯人类基线 30 格）。
4. **Battery 与校准**：与 Study 1 同一 13 指标 + 同一分位数约定（参照 = 真人 500 人，seed 9999）。
5. **伦理句（lift-ready）**：*"Human responses were drawn from a publicly available secondary dataset: 17,874 volunteers from Canada, Great Britain, and the United States completed the 240-item IPIP-HEXACO online through the Open-Source Psychometrics Project, which released the anonymized data in 2014. No new human data were collected for this study; secondary use of these de-identified public responses is consistent with the original release terms. The LLM response data involve no human subjects."*
6. **引用链**：Bulut, O. (2026). *mirtverse: Accessible, AI-ready Item Response Theory in R with mirt.* PsyArXiv. https://doi.org/10.31234/osf.io/j9ya7_v1（**单作者——OSF API 已核实，无 Dilek**）；Bulut, O. (2026). mirtverse (v0.7.0) [R package]. Zenodo. https://doi.org/10.5281/zenodo.24696833；Open-Source Psychometrics Project (2014) http://openpsychometrics.org/_rawdata/ ；Ashton et al. (2007)。

### 2.7 Study 2: Results（主文 = 240 题全集；40 题版入补充材料作量表长度敏感性）

1. **四盲的跨模型稳健性（Table 3）**：lz_std/lz_cv/md/psychsyn 对全部 4 真模型连贯污染
   F1 = .000–.017；对 random .62–.90（**md .905、psychsyn .900**——堵死"盲方法只是弱
   检测器"的替代解释：它们对连贯 AI 失明是机制特异性的，不是能力问题）。
2. **一致性族的强检出**：twin .887–.916、mapdev .835–.890、vr .724–.882、
   lz_high .740–.964、u3 .448–.906、gn .452–.897。
3. **模型依赖（240 题版）**：ls 完全分化（gemma .000 vs gptoss .789）；ent_low 保留
   qwen35 盲点（.069 vs 其他模型 .67–.84）；qwen38 对 u3/gn 最难（.448/.452）。
   【量表长度轴】40 题版 irv 剧烈波动（.176–.910）在 240 题消失（.656–.865）；
   ls 在 240 题反而分化——检测效度 = f(机制) × f(范式) × f(量表长度)。
4. **污染率曲线（Figure 1，π\* 的功效输入）**：gemma@240：lz_high .909/.994/.990、
   twin .845/.945/.956、mapdev .797/.914/.948。**ent_low 强非单调**（.769/.926/.438）
   ——高污染处检测崩溃，证书必须按目标 π 处计算、不可外推（讨论点）。
5. **尾向签名在真实数据复现**：lz_high（上尾）.74–.96 vs lz_std（下尾）≈0——
   "过度一致检测器 = lz 上尾"的结论成立。
6. **FPR 基线（Table 4，240 题）**：30 纯人类格（n=500×30）：全方法 .021–.080
   （ls .021、twin .042、u3 .047、lz_high .049、lz_std .053、gn .055、mapdev .058、
   md .058、lz_cv .058、vr .053；irv .065、psychsyn .072、ent .080 略高于名义 .05，披露）。
7. **straightline 基线**：一致性族 + LS + IRV 全检出（.83–.95），但 lz_std .028、
   lz_cv .030、twin .000——即使最极端的经典模式也需要"正确的尾"。
8. **Ψ 退化（主尺度 = 240 题，pistar_psi_240.R；干净基线 α₀ = .924）**：
   - d_alpha（α 膨胀；天花板压缩使绝对量变小）：gptoss +.016/+.024/+.031、
     qwen35 +.014/+.022/+.027、gemma +.005/+.010/+.011、qwen38 +.007/+.013/+.017；
     straightline +.057/+.064/+.069；random −.008–.027。
   - d_mtheta（潜均值偏移，SD；**主文 Ψ 重磅数字**）：gptoss **+.13/+.27/+.39**、
     qwen35 +.13/+.27/+.39、gemma +.10/+.21/+.30、qwen38 +.10/+.20/+.30；
     random +.01–.03；straightline ≈ 0。
   - **π\*(τ) 实证示例表（审计类 = 4 真模型最坏情形，线性插值；audit_psi240.R）**：
     τ(Δα)：.01 → π\* < .10（π=.10 处已达 .016）；.02 → π\* ≈ .15；.03 → π\* ≈ .29；
     .05 → α 天花板压缩，永不超限。τ(|Δ均值|)：.05 SD → π\* < .10（已达 .134）；
     .10 SD → π\* < .10；.20 SD → π\* ≈ .15。
     → 对任何合理 τ，规范使用（总体均值估计）的容忍度都低于最低污染率
     （π\* < .10），而四盲检测器在这些格子的 F1 = .00–.02。
   - **Ψ 相对性实证闭环**：同一对手类下 α 的 π\* 因天花板压缩而"虚高"（.03 处已不超限），
     均值的 π\* 极小——容忍度取决于预注册的结论类型，而非量表本身。
   - 40 题版的"检测功率 ⊥ Ψ 损伤"（gemma 最易检出但损伤最小）在主尺度表现为：
     四盲方法 F1=0 的格子恰是均值偏移 +.10–.39 SD 的格子。

### 2.8 General Discussion（小节清单）

1. **Fragmentation 论点的理论化**：检测效度 = f(机制) × 范式 × 污染率（且对部分指标非单调）→ 任何"筛查过"主张必须限定对手类；固定电池的容忍度不是常数。
2. **证书工作流（Box 1，五步）**：① 预注册 Ψ 与 τ；② 冻结通道物理约束；③ 红队审计（参数谱系 + 真实模型逐个扫 π，产出检测/Ψ 退化曲线）；④ 验证人类 FPR 底线并把误删损失计入；⑤ 报告 π̂\*(τ) + 白名单 + 复测触发器。
3. **Ψ 相对性（已实证）**：同一污染对不同效度泛函容忍度不同——α 与潜均值在真实模型
   下已量化（α +.03–.10、均值 +.09–.20 SD @π=.3）；且**检测功率与 Ψ 损伤正交**
   （gemma 最易检出但损伤最小，gptoss 损伤最大）→ 不能从检测率推断容忍度，
   必须直接测 Ψ。π\* 不是"一个数"而是 (Ψ, τ, 电池, 对手类) 的四元组输出。
   → "tolerance is not a property of the scale; it is a property of the claim."
   参数化对手（Study 1）低估真实生成器的 Ψ 损伤（模拟连贯 AI α 仅 +.008，
   真实模型最高 +.102）→ 红队审计必须包含真实模型。
4. **与实践的对接**：对使用者的三条可操作推论（报告筛查栈与其 FPR 底线；报告所对抗的对手类；把 π\* 写进预注册）。
5. **局限**：单一量表（IPIP-HEXACO）与 40 题子集；美国池；参数谱系是真实生成器空间的近似（尽管 Study 2 用了 4 真模型部分弥补）；psychsyn 在 qwen35 下未定义（12/2,730 行）；阈值取参照分位数的约定依赖参照样本纯度；π\* 估计值是审计类下界（新对手可使证书失效）；IER 框架前瞻一句话（见下）。
6. **前瞻（一句话，按既定决策）**：*"A companion framework for individual-level AI-response flags is developed elsewhere (under review); π\* operates at the design level, upstream of any individual classification."*
7. **结语**：从"检测军备竞赛"到"可审计容忍度"的转向。

---

## 3. 表格与图规划

| 编号 | 内容 | 数据来源 |
|---|---|---|
| Table 1 | 13 指标电池定义：范式归属、公式、尾向、阈值约定 | 方法节 |
| Table 2 | Study 1 矩阵：8 对手 × 13 方法 mean F1（率+重复平均） | study1_summary.csv |
| Table 3 | Study 2 矩阵：7 来源（4 模型 + random + straightline + none）× 13 方法 | study2_summary.csv |
| Table 4 | 双研究 FPR 底线（'none'/参照样本实测） | audit_fpr.R 输出 |
| Table 5 | Ψ 退化矩阵：d_alpha 与 d_mtheta 按 对手 × 污染率（双研究） | psi_s{1,2}_summary.csv |
| Figure 1 | 污染率曲线：gemma 等 4 模型 × 方法 F1 vs π（π\* 视觉主图） | study2_results.csv |
| Figure 2 | 范式互补 2×2 热图（连贯/掺噪/random/straightline × 似然/分布族） | 两矩阵聚合 |
| Figure 3 | 模型依赖条形图：IRV 与 ent_low 在 4 模型上的 F1（fragmentation 金句图） | study2_summary.csv |
| S-表/图 | 逐率矩阵、重复级变异（SD）、v2 对比审计表、算法伪代码 | results 目录 |

---

## 4. 方法节必写披露清单（逐条）

1. 编码约定：ltm 路径 0-based；PerFit 路径 0-based + 固定 Ncat（模拟 5 / 真实 7）；期望在原始量表计算。
2. 逐题观测类别重标记 + 逐人 MLE θ：污染致类别丢失的稳健性论证（对照：naive 全类别拟合在类别丢失时计算损坏）。
3. lz_cv：3 折 CV-GRM 重拟合（折内逐题重标记 + 折内 MLE θ），cvSeed=125。
4. 阈值校准约定 + FPR 底线实测表（Table 4）。
5. Study 2 完全例池 15,008（117 越界值 0→NA；实际缺失多于数据文档；抽样框变化 vs 初步探索的说明）。
6. psychsyn NA：最终管线零额外 NA（40 题版 12/2,730 行，已由 240 题版取代；
   240 题版 390 行 NA 全部为 'none' 格构造性 NA）。
7. 探索性旧轮次的 u3/gn/lz_high 列为 PerFit 1-based 报错导致的退化假象（假 .000），已由最终管线取代；对比节（supplement）给出三组审计统计（baselines mean|dF1|=.013、一致率 98.6%；overcons .093/86.8%；v2 .113/86.8%）。
8. 确定性：全部种子固定；单文件；依赖仅 ltm + PerFit + careless + base R；不含任何第三方 AI 检测包内部机制。
9. 数据许可：mirtverse GPL-3.0-or-later；OSP 公开数据；IPIP-HEXACO public domain；PersonaLLM/其他仅在与本研究无关处使用（不涉及）。
10. LLM 生成细节引用（checkpoint、网关、温度、时间窗、379 行归属修正）以 Bulut (2026) 数据文档为准。

---

## 5. 待补计算（更新 2026-12-24）

1. ~~Ψ 退化曲线~~ **已完成**（pistar_psi.R；S1 720 格 + S2 210 格，9.4 + ~8 min；
   结果 psi_s{1,2}_{results,summary}.csv；审计 audit_psi.R）。S1 复现旧锚点
   （coherent α +.0077@.3 vs 旧 +.008 ✓）；S2 给出真实模型 Ψ 损伤主表。
2. **筛查突破口 π_bd 的正式化（可选）**：由速率曲线插值定义每 (方法, 对手) 的
   π_bd = inf{π : F1 ≥ c₀}；聚合出电池级 π_bd 分布 → π̂\* 的直接实证估计器。
   **π\*(τ) 实证示例表已完成**（audit_psi240.R；数字见骨架 §2.7 bullet 8 与
   NOTES §六——主尺度 4 真模型最坏情形插值）。
3. **补充材料**：逐率完整矩阵、重复级 SD、S1 八模式逐率图、审计对比表、
   240 题跨尺度结果（run2_240 进行中）。

---

## 6. 参考文献骨架（分组 + 角色；[核对] = 引用前需验证出处/年份）

- **A. LLM 合成被试与威胁**：Argyle et al. (2023, Political Analysis) [核对]；Bulut (2026a, PsyArXiv)；Bulut (2026b, Zenodo mirtverse)；Horton (2023) [核对]；Dillion et al. (2023) [核对]；Bail (2024) [核对]；合成被试覆盖度研究 [核对——coverage strip 相关]。
- **B. 调查数据造假 / AI 检测**：调查欺诈检测综述 [核对]；AI 生成调查应答检测 [核对，2–3 篇]。
- **C. Person fit**：Drasgow, Levine & Williams (1985, lz)；van der Flier (1982, U3) [核对]；Zhang & Walker (2007?, Gnormed) [核对]；Meijer & Sijtsma (2001, 综述)；Emons (2008?, 多级 person fit) [核对]；PerFit 包（Tendeiro & ... , JSS）[核对]。
- **D. Careless responding**：Meade & Craig (2012)；Huang et al. (2012, IRV) [核对]；Curran (2016, careless, JSS) [核对]；psychsyn 原始出处 [核对——建议按 careless 包文档回溯]。
- **E. 鲁棒统计学**：Hampel (1974)；Donoho & Huber (1983)；Hampel, Ronchetti, Rousseeuw & Stahel (1986)；Rousseeuw & Leroy (1987)。
- **F. IRT / 实现**：Samejima (1969, GRM)；Rizopoulos (2006, ltm)；（如需）Chalmers (2012, mirt)。
- **G. 量表**：Ashton, Lee & Goldberg (2007, IPIP-HEXACO)。
- **H. 开放科学**：Nosek et al. (2018, 预注册)。
- **I. 自引（在审，讨论一句话）**：IER/AWLD 个体级检测框架（under review）。

---

## 7. 投稿检查清单（Psych Methods）

- [ ] 结构与字数：正文建议 9,000–11,000 词；JARS-Quant 对应小节（DGP、估计、指标、阈值约定）。
- [ ] 匿名化：复制包去身份信息；自引以 "under review" 处理。
- [ ] 开放材料声明：Zenodo（代码 GPL-3.0 + 数据 GPL/CC），OSF 镜像；`pistar_analysis.R` + 结果 CSV + 冒烟/审计脚本。
- [ ] 效应量与不确定性：重复级 SD 或 bootstrap CI（从 30/10 次重复可给）。
- [ ] 数字一致性终检：正文引用数字 vs `study{1,2}_summary.csv` 逐一对表（防转录错误）。
- [ ] 术语表：contamination tolerance / π\*(τ) / adversary class / certificate 首现即定义。

---

## 8. 决策记录（2026-12-24，全部已定）

1. **标题**：陈述式变体 A（见 §0），主标题 = The Contamination Tolerance of Psychological Measures。
2. **Ψ 退化曲线**：补算进行中——`pistar_psi.R`（与检测管线同种子同格子；α 与固定参照
   打分的潜均值偏移；输出 psi_s{1,2}_summary.csv 的 d_alpha / d_mtheta）。
3. **量的命名**：contamination tolerance（污染容忍度），符号 π\*(τ)。
4. **Study 2 扩 240 题全集**：先算后定——`pistar_s2_240.R`（运行时从主脚本逐字提取
   Study 2 代码，仅换物品全集与文件名；冒烟测耗时 → 全量 → 与 40 题版跨尺度对比，
   合适则 240 为主文、40 题入补充材料，画蛇添足则弃用）。
5. **证书工作流**：正文 Box 1。
