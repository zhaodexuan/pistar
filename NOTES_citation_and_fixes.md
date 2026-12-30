# π* 数据溯源核对与分析文件修复备忘（2026-12-24）
>
> ⚠ 位置迁移（2026-12-24）：项目已整体迁至
> `C:\Users\zhaod\OneDrive\Desktop\temp\20261223_pi_tau\`；`pistar_analysis.R`
> 的 `BASE`/Compare 路径已同步更新，验证脚本 `pistar\validate_paths.R` 全部
> 通过（parse 136 表达式 + 11 项依赖路径 OK）。旧临时目录仅余空工作目录；
> 论文骨架在 `pistar\paper_skeleton.md`。

## 一、Bulut 数据的引用修正（重要）

### 1. 预印本是单作者，无 Dilek
- PsyArXiv 预印本 `10.31234/osf.io/j9ya7_v1`（2026-11-05，评审状态 accepted）：
  **Bulut, O. (2026). mirtverse: Accessible, AI-ready Item Response Theory in R with mirt.**
  OSF API 核实 bibliographic_contributors 总数 = 1（仅 Okan Bulut，University of Alberta）。
- 此前记录中的 "Bulut & Dilek (2026)" 无法在包文档与 OSF 元数据中找到对应者。
  若用户手头确有 Dilek 合著论文，可补充引用；否则按单作者引用。
- 预印本 data_links 明确指向 https://github.com/okanbulut/mirtverse ✓（与此前核实一致）。

### 2. hexaco_real（真人数据）的实际来源
- 17,874 名成人（加拿大 1,708 / 英国 1,149 / 美国 15,017），240 题 IPIP-HEXACO，1–7 计分。
- **来源：Open-Source Psychometrics Project 公开数据集**（志愿者在线作答，2014 年发布；
  原始 22,786 人含所有国家，包内筛选为 3 国）。原始数据中 117 个越界回答（编码 0）置为 NA。
- 来源页：http://openpsychometrics.org/_rawdata/ （HEXACO data, 2014）。
- 工具：IPIP-HEXACO（public domain），Ashton, Lee, & Goldberg (2007)。

### 3. hexaco_llm（合成数据）的生成细节（写论文方法节用）
- 59,611 条合成回答，4 个开放权重模型：
  - Gemma 4 26B（google/gemma-4-26B-A4B-it, FP8, Google）
  - GPT-OSS-120B（openai/gpt-oss-120b, MXFP4, OpenAI）
  - Qwen 3.8 27B（Qwen/Qwen3.8-27B-FP8, Alibaba）
  - Qwen 3.5 122B（Qwen/Qwen3.5-122B-A10B-FP8, Alibaba）
- 运行于 Aleph Inference Gateway（Vulcan 集群，Digital Research Alliance of Canada）。
- 3 国（CA/GB/US）× 10 次独立尝试 × 每次约 500 人；temperature 1.0；2026 年 7–9 月生成。
- 每个被试独立对话；提示要求"模拟随机抽取的一名该国成年人，以该人而非 AI 或社会赞许者
  作答，使用全量表"；不提供任何人口学细节（仅国家不同）；题目按原顺序分 6 块（每块 40 题）。
- Qwen 3.8 27B 文件中 379 行因模型归属错误被移除（少数 attempt < 500 人）。
- 反向题未反转存储；无缺失。

### 4. π* 论文建议引用链
1. Bulut, O. (2026). mirtverse: Accessible, AI-ready Item Response Theory in R with mirt.
   PsyArXiv. https://doi.org/10.31234/osf.io/j9ya7_v1
2. Bulut, O. (2026). mirtverse (Version 0.7.0) [R package]. Zenodo.
   https://doi.org/10.5281/zenodo.24696833 （GPL-3.0-or-later）
3. Open-Source Psychometrics Project (2014). HEXACO raw data.
   http://openpsychometrics.org/_rawdata/
4. Ashton, M. C., Lee, K., & Goldberg, L. R. (2007). The IPIP-HEXACO scales...
   Personality and Individual Differences, 42(8), 1515-1526.

### 5. 方法节/伦理句草稿（英文）
Human responses were drawn from a publicly available secondary dataset: 17,874 volunteers
from Canada, Great Britain, and the United States completed the 240-item IPIP-HEXACO
online through the Open-Source Psychometrics Project, which released the anonymized data
in 2014. No new human data were collected for this study; the secondary use of these
publicly posted, de-identified responses is consistent with the original data-release
terms. Synthetic respondent data (59,611 LLM-generated response vectors) were obtained
from the mirtverse R package (Bulut, 2026) and involve no human subjects.

## 二、pistar_analysis.R 本轮修复清单（审计用）

1. **battery 矩阵化**：`data0 <- as.matrix(data0); data1 <- as.matrix(data1)`。
   根因：data.frame 输入时 `data0[i, ]` 返回列表型行 → `ent_ratio` 内 `tabulate()` 报
   "'bin' must be numeric or a factor" → 整个 battery 失败；且 `theta_mle`/`calc_lz`
   对列表行 match 失败 → 静默全题跳过（theta=边界值）。这是冒烟全 NA 的直接原因。
2. **Study 2 池子处理**：hum0/hum1 完全例筛选后转矩阵；llm0/llm1 转矩阵。
   （hexaco_real 有 117 个越界 NA；完全例筛选使 IRT 路径无缺失。）
3. **PerFit 喂 0 编码**：battery 与两处校准的 U3poly/Gnormed.poly 均改喂 0-based 数据、
   Ncat 固定（模拟 5、真实 7）。
   **重要发现**：旧 v2 真实数据轮的 u3poly/gnormedpg 列是退化假象——v2 喂 1-based 数据 →
   PerFit 报错 → 全 NA → `!is.na(gn)=FALSE & NA = FALSE` → 旗标全 0 → F1=.000、
   FPR=.000 假象。v4 的 0-based 修复使其成为真实检测器输出（u3poly 对连贯 AI
   sens≈.54）。论文对比节需说明。
4. **Gnormed.poly**：PerFit 没有导出 `Gnormedpg`（旧 v2 调用必然报错）。正确导出名
   `Gnormed.poly(matrix, Ncat, ..., IRT.PModel, Ability.PModel)`；0-based、GRM+EAP 可用
   （5%/50%/95% ≈ .039/.16/.32）。方法标签仍用 'gnormedpg' 以便与旧结果键匹配。
5. **lz_cv 补全**：v4 battery 原本缺失 lz_cv 计算。新增 `calc_lzcv`：3 折 GRM 重拟合
   （fold 内逐题观测类别重标记）+ 折内 MLE θ + 折模型 lz；cvSeed=125 与旧约定一致。
   校准节同步加入 lzcv_ref 与 thr$lzcv。
6. **overwrite 的 a/b 实参**：ai_persona 分支需要 a[j]、b[j, ]，S1 调用补传。
7. **ncat 参数**：battery 增加固定类别数参数，替代 max+1（避免污染导致顶类丢失时
   Ncat 估计错误）。
8. **s2agg tryCatch 保护**（与 s1agg 同）；**cmp_one 接受文件路径**（内部 read.csv +
   缺失文件保护）。
9. **冒烟生成器修复**：make_pistar_smoke.R 改为子串 gsub + 命中报告 + 标记自检；
   此前用错误路径调用导致冒烟副本停留在旧版（18:30），最近几次冒烟跑的是旧代码。

## 三、单 battery 定点验证结果（debug_battery2，ai_coherent 10%）
- battery 5.3s 完成，13 方法全出旗标，无 NA。
- u3poly sens=.54 / spec=.93；lz_high sens=.58 / spec=.85（污染下 FPR 升至 15%——
  固定阈值检测器在污染样本中失稳，与论文叙事一致）；lz_std/lz_cv/gnormedpg/md
  对连贯 AI 盲（sens=0）✓ 与旧结果方向一致。
- 预估耗时：S1 ≈ 720 × 5.5s ≈ 66 min；S2 取决于 240 题单 battery 耗时（冒烟将实测）。

## 四、全量运行最终结果（2026-12-24，117.6 min，零错误）
- 格子完整性：S1 = 9,360/9,360 行（720 格 × 13 方法，0 个 battery 失败）；
  S2 = 2,730/2,730 行（210 格；除 'none' 构造性 NA 390 行外仅 12 行 NA，
  全部为 psychsyn、11/12 集中在 llm_qwen35——careless::psychsyn 在该模型
  响应分布下临界对相关未定义，论文披露 0.4%）。
- S2 FPR 基线（'none' 30 格 × n=500）：lz_std .049、lz_cv .055、lz_high .059、
  u3 .042、gn .040、md .050、irv .041、ent .039、vr .038、mapdev .041、
  twin .035、ls .006、psychsyn .000——全部 ≤ .059，名义水平成立。
- S2 13 方法 × 7 模式矩阵（mean F1，rate+rep 平均）：
  - 连贯 LLM（4 真模型）：lz_std .000–.016、lz_cv .000–.018、md .000、psychsyn .000
    （四者全盲）；u3 .523–.900、gn .554–.900、lz_high .629–.926、vr .749–.894、
    mapdev .836–.917、twin .865–.930、irv .176–.910、ls .028–.390、
    ent .004–.738（irv/ent 的模型依赖极端：irv gemma .910 vs qwen35 .176；
    ent gptoss .738 vs qwen35 .004——检测= f(生成机制) 的直接证据）。
  - random：仅 lz_std .470、lz_cv .531、md .346（似然/距离族）。
  - straightline：ls .982、irv .911、ent .913、vr .903、mapdev .922、u3 .922、
    gn .913、lz_high .450；lz_std/lz_cv .02x、twin .000。
- S2 llm_gemma 污染率曲线（F1）：lz_high .831→.965→.982；u3 .784→.943→.972；
  twin .873→.950→.967；mapdev .812→.926→.959；irv .845→.940→.946；
  vr .823→.914→.937（π*(τ) 的逐方法功效输入）。
- S1 对手谱系（mean F1）：ai_coherent u3 .635/gn .541/lz_high .521/mapdev .341/
  twin .263；k15（弱 AI）全面下降（u3 .407）；persona_k1（最难）u3 .119/
  lz_high .193；ai_blur（20% 噪声）使似然族苏醒（lz_cv .361、md .222 vs
  纯连贯 .03/.00）——连贯规避一旦混入随机噪声即被破。
- Compare（全量）：baselines n=4319 mean|dF1|=.013 agree 98.6%；overcons n=4317
  mean|dF1|=.093 agree 86.8%；v2 n=2432 mean|dF1|=.113 agree 86.8%。
  大偏差全部归因：(a) lz_cv 实现更换；(b) 旧轮 u3/gn/lz_high 的退化假象
  （PerFit 1-based 报错 → 全 NA → 假 0）vs v4 真实检出。
- 关键签名方向发现：lz_high（上尾）抓连贯 AI（.63–.93），lz_std（下尾）全盲
  ——同一统计量、相反尾；不加权过度一致检测器 = lz 上尾的结论在真实 LLM
  数据上成立。

## 五、Ψ 退化曲线结果（2026-12-24，pistar_psi.R）

- 设计：与检测管线同种子同格子；Ψ₁ = Cronbach α（0 编码，反向题已 rc）；
  Ψ₂ = 固定参照校准下逐人 MLE θ 的样本均值偏移（规范使用失真）；
  干净侧按 (rate, rep) 缓存。S1 = 720 格（9.4 min）；S2 = 210 格。
- S1（20 题模拟）：连贯 AI 对 Ψ 几乎无害——d_alpha +.003/+.006/+.008
  （复现旧实验 +.008 锚点 ✓）；d_mtheta |Δ| ≤ .01。mix/random 使 α 下移
  （−.023/−.039@.3）；straightline α +.018、均值 −.072@.3。
- S2（40 题真实数据，α₀ = .626）：真实 LLM 污染 → 单调、模型有序的 Ψ 损伤：
  d_alpha @.1/.2/.3 = gemma .008/.018/.028、qwen38 .023/.042/.064、
  qwen35 .038/.064/.091、gptoss .040/.070/.102；
  d_mtheta = gptoss .060/.130/.204、gemma .025/.055/.090、qwen38 .021/.038/.075、
  qwen35 .021/.043/.074（SD 单位）。straightline：α +.26/+.31/+.34；
  random：α −.01/−.04/−.06。
- **正交性发现**：检测功率与 Ψ 损伤不相关（gemma 检出最高 .930 但 α 损伤最小
  .028；gptoss 损伤最大 .102 而检出 .914 中游）→ 不能从检测率推断容忍度。
- **参数化对手低估真实伤害**：模拟连贯 AI α +.008 vs 真实模型最高 +.102
  （差 13 倍）→ 红队审计必须含真实模型。
- 'none' 格 delta 恒为 0（配对构造）✓；心理测量学解释：α 膨胀 = 被污染量表
  "显得"更可靠；均值偏移 = 总体水平估计被推高（LLM 回答偏中高类别且一致）。

## 六、240 题全集 Study 2（2026-12-25，430 min，零错误）

- `pistar_s2_240.R`（运行时从 pistar_analysis.R 逐字提取 Study 2 代码，
  仅换物品全集与文件名）；完全例池 14,983（240 题下比 40 题多剔 25 人）；
  thr2 全有限；结果 study2_240_{results,summary}.csv（2,730 行 / 210 格）。
- **决策：240 题转正为主文 Study 2**（用户"先算后定"→ 审计后拍板）：
  - 完整性：2,730/2,730；额外 NA = 0（40 题版有 12 行 psychsyn NA）。
  - FPR 底线：全方法 .021–.080（irv .065、psychsyn .072、ent .080 略高，披露）。
  - 四盲复现：连贯 AI F1 = .000–.017；random 被 md .905 / psychsyn .900 抓住
    （互补性增强，堵死"盲方法只是弱"替代解释）。
  - 一致性族：twin .887–.916、mapdev .835–.890、vr .724–.882、lz_high .740–.964、
    u3 .448–.906、gn .452–.897。
  - 新轴（量表长度）：40 题版 irv 剧烈波动（.176–.910）→ 240 题消失（.656–.865）；
    ls 反向（40 题 .028–.390 → 240 题 gemma .000 / gptoss .789）；
    ent_low 非单调更强（gemma .769/.926/.438，高污染检测崩溃）。
  - 跨尺度格级一致率 94.1%（n=2,697；核心方法 mean|dF1|：twin .018、mapdev .024、
    u3 .032、vr .037、gn .038、lz_cv .033、lz_std .042、lz_high .052）。
- 审计脚本：audit_240.R；日志 run2_240_log.txt。

## 七、修订轮（2026-12-25，响应 12 条审稿意见）

- **去混淆运行（pistar_s2_240_param.R，参数化对手 @240 题）**：参数化连贯 AI
  （k=2/k=1.5/persona/k=1）在 240 题下 d_mtheta ≈ −.014~+.002、d_alpha ±.004——
  **与 20 题时一样无害**；真实 LLM 同长度同率下 +.10~+.39 SD。
  ⇒ Ψ 伤害是 realism（响应风格）效应，不是长度效应（reviewer 第 5 条解决，
  支持"参数化对手低估真实伤害"的原主张）。机制：参数化对手 on-model 生成 →
  人类校准精确恢复其位置；真实 LLM 风格被人类校准读高。
- **v5 管线（pistar_v5_core.R + 三运行器）**：(a) twin 补丁（常数向量相关未定义
  → 相同常数向量计为完全相似，否则 0）；(b) 每指数 AUC（按先验尾向定向）+
  匹配预算 F1（干净旗标率 .05/.10/.20）；(c) 端到端 Ψ(W(G_π))：any-of-13 与
  classic-5 两条删除规则，幸存者用固定参照校准重打分；(d) sum-score 位置检验。
- **C2 回归诊断**：12 阈值 v4-vs-v5 逐位一致（twin +.008 属补丁）；单格旗标零差异；
  回归差异全部来自 twin 补丁与 NA 语义修正（v4 将不可打分者记 0，v5 记 NA 剔除）。
- **S1 AUC（20 题）**：连贯 AI 上 lz 下尾 AUC .15–.26（反向信号）、lz_high .74–.85、
  u3 .78–.90、gn .89；persona_k1 全指数 AUC ≈ .50（零信号）；random 上 lz_std .999、
  lz_cv .998、md .976、mapdev .034（反）；straightline 上 vr/ls/irv/ent ≈ 1.0、
  MD .009（结构性失明的阈值无关确认）。
- **e2e 首轮（校准混杂 bug 已修复）**：修复前 classic5 在 π=.30 删除率 ~21% 但
  幸存者污染占比 .325（高于删除前 .30）——常规栈反而使留存数据更"AI 化"；
  修复版数字待 v5 运行完成确认。

## 八、v5 全量完成（2026-12-26）

- v5-S1（78 min×2 次含重启）、param-240（2.3h）、v5-S2-240（18.8h）全部完成；
  四份汇总文件重建（修复 key 语义 + na.pass）。
- **端到端主结果（S2-240，§5.2.8 + Table 7）**：
  - π=.10：any13 残余污染 .000–.002、筛后 d_θ̂ −.01~+.04（未筛 +.10~+.13）——筛选有效；
    classic5 残余 .000–.054、筛后 −.06~+.01，删除量减半。
  - 纯人类代价（2026-12-30 按 Table 7 口径修正）：any13 删 33.6%、幸存者均值
    +.02 SD；classic5 删 21.0%、幸存者均值 −.04 SD（见 §十四）。
  - π=.30：any13 删 71–96%，幸存者估计失稳（straightline −.38、qwen35 −.30
    ——过删除制造与原偏倚同量级的新偏倚）；qwen35 classic5 残余 39% 筛不掉。
  - 证书含义：W=identity 的审计容忍度是低污染率下筛选工作流的乐观上界，
    中污染率近似（计入人类损失后），高污染率不可靠。
- **psychsyn@240 NA 普查**：30 个 straightline 格全部未定义（常数向量破坏题对相关），
  其余格正常；40 题结构性退化维持（1 合格题对）。
- **param-240 AUC**：u3 .97–.99、gn .98–1.00、lz_high .98–1.00、twin .90–.98 vs
  lz_std .005–.024、md .09–.18——范式分裂阈值无关确认；k=1 全指数 ≈.50。
- **param-240 lz 地板膨胀**：none 格 lz_std 旗标率 .366（名义 .05；20 题与真实数据
  240 题均正常）——高区分度 DGP + 2 人/题的校准迁移失败；classic5 并集删除率 .45 即其后果。
- 稿件同步：§5.2.7（AUC + lz 地板）、§5.2.8（端到端）、§5.2.9（psychsyn 可用性）、
  §6.2（长度不变性）、§6.5（去混淆）、Table 6/7、§4.2.6（方向性选择）。

## 十、收尾（2026-12-27）

- **v5 数字全面入库**：Table 2（twin 列 .024/.247/.158/.001/.241/.080/.904 +
  vr straightline .991）、Table 3（straightline vr .978；twin 行此前已更）与正文
  twin 范围（§4.2.1 .241–.247）全部更新为 v5 终值；v5-vs-v4 差异仅 twin 补丁与
  NA 语义（C2 已证 12 指数零差异）。
- **补充材料生成**：`PISTAR_supplement.md`（程序化生成，7 表）：S1 40 题矩阵、
  S2/S3 逐率 F1+旗标率、S4 重复级 SD、S5 AUC（S1/param/S2）、S6 param-240
  检测+Ψ、S7 复现锚点。
- **图件生成**：`figures/` 五个 PDF——Figure 1 速率曲线（gemma@240）、
  Figure 2 足迹图（3×3）、Figure 3 尺度指纹（40/240 双面板）、Figure 4a/4b
  Ψ 曲线（含 τ 虚线）。
- **剩余（投稿前）**：复现包 DOI（需用户上传 Zenodo）、Mazzullo & Bulut 与
  Horowitz & Manski 的最终核实、全文人工通读。

## 十一、发布（2026-12-27）

- **GitHub**：https://github.com/zhaodexuan/pistar （public，master 已推送）
- **Zenodo**：仓库已启用；GitHub Release v0.1.0 已发布并铸 DOI——
  **concept DOI: 10.5281/zenodo.25677191 / version DOI: 10.5281/zenodo.25677192**
  （经 doi.org 解析验证 → Zenodo record "zhaodexuan/pistar: pistar 0.1.0"）。
- **回填**：稿件透明声明（DOI + GitHub 链接）、DESCRIPTION URL/BugReports、
  README Zenodo badge；已提交并推送。

## 十二、v0.2.0 release（2026-12-28，响应"DOI 指向"问题）

- **Zenodo DOI 机制确认**：版本 DOI（25677192）永久冻结指向 v0.1.0、不可更新；
  概念 DOI（25677191）自动指向最新 release。
- **v0.2.0 release 已发布**（GitHub Release + tag v0.2.0）：统一网格运行器
  （run_sim_grid / run_mixture_grid——编排逻辑全部收进包内，修正"R 文件覆盖
  R 包功能"的架构偏差）、twin 补丁、NA 语义、AUC/matched-F1、端到端分析。
- **v0.2.0 版本 DOI = 10.5281/zenodo.25707450**；概念 DOI 25677191 现解析到
  v0.2.0 ✓（浏览器解析验证）。
- **稿件更新**：透明声明改引概念 DOI（25677191，"resolves to the latest
  release — v0.2.0 at submission"）+ v0.1.0 快照 DOI 并列；README badge 换为
  概念 badge。
- **提交版单文件重写为薄驱动层**：`PISTAR_analysis_submission.R` v2——全部
  计算经 `run_sim_grid` / `run_mixture_grid`，文件只做配置 + 调用 + 一致性
  验证（6 项校验 max |d| < 1e-10，覆盖 Table 2/3/5A-B/7 与图件源数据）。

## 九、第二轮修订（2026-12-26，响应查新意见）

- **数据主引用更正（重要）**：MDPI 覆盖率论文 = **Bulut, O., & Dilek, I. (2026),
  Psychology International, 8(4):85, doi:10.3390/psycholint8040085**——用户最初的
  "Bulut & Dilek 2026" 引用正确；此前基于软件预印本的"单作者更正"有误（两篇论文：
  数据论文 vs mirtverse 软件预印本）。摘要逐字核实：overlap median **29%
  (range 14–78%)**（对比真实随机样本 ~95%、非 LLM 基线 49–59%）、H/A/C 高于
  真实均值 **0.9–2.0 SD**、screening 后仍成立、国家标签无效应、结构最好模型
  overlap 最差。稿件引言的 "17–45%"（vignette 子集数字）已替换为论文主数字并引用。
- **新增 11 条文献（全部经 Crossref/OpenAlex 核实作者）**：Bandyopadhyay (2026,
  SSRN 7530080, "What Can Data Certify About a Causal Claim?..."——**同构先行文献**,
  Crossref 精确匹配)；Masten & Poirier (2020, QE 11(1), 41–111)；Horowitz & Manski
  (1995, JASA 90(429))；Christmann & Van Aelst (2005, JMVA 97(7))；Zhang & Yuan
  (2016, EPM 76(3))；Zygmont & Smith (2014, TQMP 10(1))；Han et al. (2026, EACL
  Findings 6070–6088)；Salecha et al. (2024, PNAS Nexus 3(12))；Ertuna et al. (2026,
  Frontiers 17:1815225)；Kay & Vlasceanu (2026, ECLAIR 预印本)；Lukauskas &
  Šarkauskaitė (2026, "Plausible but Not Valid" arXiv 2608.14606)；Wang et al. (2024,
  "Not Yet" OSF rwy9b)。Mazzullo & Bulut (2026) 标注 [verify] 待查。
- **novelty 收窄**（引言 ¶4 + §2.6）：承认 causal inference 的 breakdown frontier
  （Masten & Poirier）与 certification ceilings（Bandyopadhyay）为概念先行；
  收窄为 "no design-level, admixture-referenced, conclusion-referenced tolerance
  quantity for survey-based psychological conclusions"；§2.6 增加三差异
  （identification vs design、assumption-space vs π、post-hoc vs preregistered-audited）
  + robust psychometrics 的 estimator-level 对比（换估计器 vs 测设计吸收力）。
- **术语段（§2.1）**：Han et al. 的 benchmark contamination ≠ 本文的 respondent
  admixture contamination。
- **样本级 vs 个体级段（§6.3）**：ECLAIR 类检测器的 AUC .99 是样本级可分性；
  混合样本中的个体级检测是不同问题（本稿 matched-budget F1 为直接证据）；
  trained classifier 需标注数据、不保证泛化、自身是 adaptive adversary。
- **robust α 对照段（§6.4）**：estimator-level robustness ≠ design-level tolerance；
  robust functional 下的证书是 π* 框架的一个合法实例（可能给出更大容忍度——
  作为讨论点，未新算）。
- **§6.7 更新**：端到端 Ψ(W(G_π)) 已测量（§4.2.6/§5.2.8）；careless 文献
  screened-vs-unscreened 先例承认（Ertuna et al. 2026）；lz 地板膨胀披露并入。
- **结论（查新意见裁定）**：意见成立——"certificate 层"是空白，检测/审计/筛选
  效应/breakdown analogue 四邻域已拥挤；稿件定位改为"在已有检测与审计之上
  补 certificate 层 + 检测与 Ψ 退化联合审计"。

## 十二、投稿包（2026-12-27）

- **PISTAR_submission/**（项目根下，88 文件，6.5 MB）：
  manuscript（正文 + 补充材料）/ figures ×5 / data（derived 28 个结果与日志
  文件 + source 3 个 Bulut & Dilek 数据 .rda）/ code（单文件提交版分析
  PISTAR_analysis_submission.R + 全管线脚本 + pistar-Rpackage 源码）/ audit
  (NOTES) / README（结构指南 + 复现说明 + 许可与伦理声明）。
- 用途：投稿直接上传（审稿附件 + 数据仓库），或作为 Zenodo 版本 v0.1.1 的内容。查新意见自身两处小误已核：
  Huang et al. 实为 2011 JBP（非 2012 JOM）；Christmann & Van Aelst 实为 2005。
- **Ψ-240（pistar_psi_240.R，05:40–06:0x，210 格；显示 bug 已修不影响结果）**：
  α₀ = .924（240 题基线）。d_alpha 最坏情形（4 模型 max）：.0156/.0244/.0305
  （天花板压缩 vs 40 题的 .040/.070/.102）。d_mtheta 最坏情形：**.134/.272/.393 SD**
  （40 题版 .060/.130/.204 → 主尺度伤害更大：240 题测量精度足以让 LLM 应答者
  落在其真实高位）。random 均值偏移仅 +.01–.03、straightline ≈ 0（均值上无害），
  但 straightline α +.069@.3——同一对手类对不同 Ψ 的伤害完全不同。
  π\*(τ) 示例：τ(Δα)=.02 → π\* ≈ .15；τ(|Δ均值|)=.05 SD → π\* < .10；
  τ=.10 SD → π\* < .10；.20 SD → π\* ≈ .15。audit_psi240.R 出表。

## 十三、APA 排版另存 docx（2026-12-29）

- 产物：`pistar/PISTAR_manuscript_APA.docx`（53 页，12,891 词，1,063 段，9 表，
  428 个 Word 原生公式 OMML）；抽检用 PDF：`pistar/PISTAR_manuscript_APA_preview.pdf`
  （仅预览，非投稿件）。
- 管线（三段，脚本均留在 `pistar/`）：
  1. `prep_apa_md.R`：`PISTAR_manuscript_v1.md` → `PISTAR_apa_src.md`。删除题页
     草稿区与全部内部批注（Title note、Draft、Running head 行、生产说明、
     References 头注、`[V — …]` 标记、Funding 占位、Production notes）；去节号
     （APA 标题不编号）；13 处 “(Section x.y)” 数字引用逐条改写为描述式
     （核对无残留）；节序重排：题页 → Abstract → 正文 → Box 1 → References →
     Transparency → Tables 1–7 → Figure Captions（APA：参考文献在表前）；
     **参考文献 40 条按字母序（忽略大小写）重排**：Argyle … Ashton,
     Bandyopadhyay … Tendeiro, van der Flier, Wang, Ward, Westwood … Zygmont
     （v1.md 原为插入序未动，见下注）；分页符 12 个（题页断 + Introduction/
     References/Transparency/Table 1–7/Figure Captions）。
  2. `pandoc 3.8.2`（`-f markdown -t docx`）：LaTeX 数学 → OMML；9 张 pipe 表 →
     Word 表（Table 5 区含 5A/5B/5C）。
  3. `postprocess_apa.ps1`（Word COM 16.0，纯 ASCII 数字常量，本地化 Word 安全）：
     页边距 1″；Normal = Times New Roman 12 黑色 + 双倍行距（480）+ 段前段后 0；
     Body Text/First Paragraph 首行缩进 0.5″（720 twips）；标题：题名居中加粗
     （段前 72pt）、L1 居中加粗、L2 左齐加粗、L3 左齐加粗斜体；摘要段不缩进、
     Keywords 行 0.5″ 缩进；参考文献 40 条悬挂缩进 0.5″；表注 `Note.` 不缩进；
     表：仅顶线/表头下线/底线（APA 三线），去表头底纹加粗表头，≥6 列自适应页宽，
     单元格单倍行距；页眉 running head “CONTAMINATION TOLERANCE” + PAGE 域
     （右对齐 Tab 6.5″）；URL 超链接黑字无下划线。
- 验证（全部通过）：分页符 12 ✓；悬挂缩进 = 40 条文献（+1 空段）✓；docDefaults
  sz=24（12pt）✓；样式链 Normal→Body Text→First Paragraph 继承 ✓；页眉含
  running head + PAGE 域 ✓；9 表三线边框 ✓；锚点一致：`.924`（ψ 基线 α =
  0.92445，psi_s2_240_summary.csv gptoss π=.30 行）、`.39`（d_θ̂ 0.3932 gptoss /
  0.3910 qwen35 同文件）、`.926/.769/.438`（study2_240_results.csv ent_low 行）、
  29%、59,611、Dan Zhu、Zhizhong Xu、Dexuan Zhao、zhaodexuan@ptu.edu.cn、DOI 25677191/25677192 ✓；
  内部批注零残留 ✓。
- 注：`PISTAR_manuscript_v1.md` 未改动（内容源）。docx 与 v1.md 的两处有意差异：
  参考文献已字母排序；标题无节号 + 交叉引用已改描述式（若以 md 为主稿需同步）。
- 排障：PDF 读取工具报 “Invalid input / this model does not support pdf input”
  为模型侧不支持 PDF 输入，非文件损坏——PDF 1.7 头、%%EOF、53 页对象、
  startxref 完整；docx zip 20 项（document.xml + 3 header）完整，Word 可正常
  打开并统计（53 页）。
- 已知历史小插曲（已修）：排序后曾漏还原文献间空行 → markdown 把 40 条并成
  1 段（段数 1063→1024）；`sort(method='radix')` 需 `enc2utf8` 否则报编码错；
  PowerShell `switch` 内 `continue` 不跳过外层 `foreach`（已用带标签
  `continue ploop` 修正，误把 Author Note 标题左对齐的问题随之消失）。

## 十四、最终定稿与投稿包（2026-12-30）

- **最终 Word/PDF**：`pistar/PISTAR_manuscript_APA.docx` 为 50 页、12,887 词、9 个
  Word 表（Table 5 含 A/B/C 三个 panel）、0 批注；匹配 PDF
  `pistar/PISTAR_manuscript_APA_preview.pdf` 经 Word `ExportAsFixedFormat` 重新导出，
  50 页、Letter 612×792 pt、921 KB。正文/Box 为双倍行距 12 pt Times New Roman；
  表格 9 pt、表内单倍行距、SpaceBefore/After=0、三线表；表与 Note 均未跨页。
- **最终分页**（`_pagemap.ps1` / `_qa_final.ps1`）：p1 题页；p2 Abstract + 5 个
  Keywords；p3 Nontechnical Abstract；p4–37 正文（Box 1 完整落在 p37，Step 1–5
  止于 y≈657）；p38–42 References（40 条，全部悬挂缩进 0.5″）；p43 Table 1；
  p44 Table 2；p45 Table 3；p46 Table 4；p47 Table 5（A/B/C + Note）；
  p48 Table 6；p49 Table 7；p50 Figure Captions（Fig 1–4 图题与 Note 全部单页）。
- **本轮实质性修订（正文/表/图/注同步）**：
  - Table 2 `psychsyn` 均值按 summary CSV 口径取 ai_mix .217、random .287；
    Table 2 note 说明 partial 的 15 个 NA（ai_mix π=.3 1 个、random π=.2 1 个、
    random π=.3 13 个）。
  - Table 5B α 读数以 `psi_s2_240_summary.csv` 为准：GPT-OSS-120B π=.30 为
    +.030、Qwen 3.8 27B π=.30 为 +.016；正文对应范围改为 +.011–+.030。
  - Table 7 全表无 NA，删除 `none (pure human)` 行；note 增补纯人类代价：
    any-of-13 删 33.6%、幸存者均值 +.02 SD；classic-5 删 21.0%、−.04 SD。
    同时修正 §八 line 194 的旧读法。
  - 图题/正文：Fig 1 列实际 8 个 consistency-tail 指标；Fig 2 家族均值
    .69/.00/.85、.00/.77/.01、.91/.00/.92；Fig 3 改述 40 题 panel 的 `IRV`
    .176–.910 与 longstring 依赖；Fig 4 caption 定为上 dθ/下 dα 双 panel、
    τ=.20 SD 与 Δα=.02 虚线、worst-case crossing ≈.15；四个图题 Data 文件改为
    代码实际使用：`study2_240_v5_partial.csv`、`study2_results.csv`、
    `psi_s2_240_results.csv`。
  - 正文/Box 精简约 200+ 词（关键数字未动）；Fig 4 图题压至 3 行后 p50 单页放下。
    实现方式仍为双倍行距 12 pt，未改行距换页。
  - 5.1.7 Transparency and Openness 压缩为 125 词（2026-12-30 作者信息更新轮
    再次核对）；总页数保持 50。
  - Author Note（2026-12-30 作者确认版）：资助 Putian University（Grant No.
    2024128）、无利益冲突、通用作者贡献声明、未会议/未预印本/未张贴、通讯作者
    Dexuan Zhao（zhaodexuan@ptu.edu.cn）；不再保留待确认标记。
  - 最终 PDF 导出注意：Word COM `ExportAsFixedFormat` 的 Range 必须为 0
    （wdExportAllDocument）；初次误传 1 只导出 1 页，已修正并核实 50 页。
- **图件重生成**：`make_figures.R` 重写 Figure 4 为单一上下双 panel 文件，删除旧
  `figure4a/figure4b`；所有图不再含内嵌 “Figure N.” 标题；四图均导出
  PDF + EPS + 300-dpi TIFF（LZW）到 `pistar/figures/`：Fig 1 2100×1350、
  Fig 2 2100×1110、Fig 3 2520×1320、Fig 4 2100×2040（300×300 dpi）；EPS
  BoundingBox 与单页 PDF 已核。
- **投稿包**：`PISTAR_submission/` 重建（105 文件）；包含 cover_letter（docx/pdf/md）、
  manuscript（最终 docx、匹配 PDF、v1.md、supplement.md）、figures（4 图 ×
  PDF/EPS/TIFF = 12）、data/derived 29 + data/source 3、code（v2
  `PISTAR_analysis_submission.R` + 13 个管线/R 脚本 + `pistar-Rpackage/` 源码）、
  audit（NOTES + CHECK 验证日志）、README；根目录 `PISTAR_submission.zip`
  （约 5.65 MB）。本轮补入 `study2_240_v5_e2e_partial.csv`（此前 28 文件清单漏项，
  驱动 e2e 校验需要它）与 CHECK 日志
  `audit/PISTAR_analysis_submission_CHECK_log.txt`。
- **GitHub 同步**：为使命题 “all data ... publicly available at GitHub”
  与仓库内容一致，在 `pistar-repo/replication/data/source/` 补入 3 个 `.rda`；
  并将此前被 `.gitignore` 规则 `replication/results/*partial*.csv` 忽略的 5 个
  canonical partial CSV（`study1_v5_partial.csv`、`study2param_240_partial.csv`、
  `study2param_240_e2e_partial.csv`、`study2_240_v5_partial.csv`、
  `study2_240_v5_e2e_partial.csv`）纳入版本控制（移除该 ignore 规则）。同时更新
  `replication/figures/`（四单文件图 12 文件，删除旧 figure4a/4b）、
  `replication/manuscript/`（最终 v1.md、APA docx/PDF）、`replication/scripts/`
  （`make_figures.R` 与便携化 `PISTAR_analysis_submission.R`）、`README.md` 与
  NOTES；未改动 R 包版本 0.2.0、v0.2.0/v0.1.0 tag 或 Zenodo 归档。
- **Cover letter**：`pistar/PISTAR_cover_letter.{md,docx,pdf}` 经 pandoc + Word COM
  排版，1 页、Letter、417 词、11 pt Times New Roman；含三项保证（未一稿多投；稿件
  与分析未发表、未被接收；无新原始人类数据、无需 IRB、遵循 APA 伦理）、无利益冲突、
  资助 Putian University（Grant No. 2024128）、未会议/未预印本/未张贴，以及公开仓库
  与 Zenodo 概念 DOI 链接；由通讯作者 Dexuan Zhao（zhaodexuan@ptu.edu.cn）署名。
- **文档刷新**：根 `README.md` 更新至 2026-12-30 交付状态；新建
  `SUBMISSION_CHECKLIST.md`（已核验项、需作者确认项、Editorial Manager 上传顺序）；
  `PISTAR_submission_README.md` 更新目录结构、数据来源（公开释放 17,874 名加英美
  应答者、分析用美国池 n = 15,017；LLM 合成应答 59,611 条、美国池 5,000/5,000/
  4,671/5,000）、复现说明与 CHECK 日志位置。
- **可移植性**：`PISTAR_analysis_submission.R` v2 顶部改为自动解析脚本目录，支持
  `PISTAR_RESULT_DIR`/`PISTAR_DATA_DIR` 环境变量，兼容投稿包 `code/ + data/` 与
  仓库 `replication/scripts + replication/results/`；头部 Zenodo 注释更新为概念 DOI
  25677191。CHECK 模式从投稿包启动验证（退出码 0），完整日志存于
  `pistar/_subcheck_log.txt`（并收入投稿包 audit）：Study 1 detection 156 rows，
  max |dF1| = 5.00e-16；Study 2 detection 78 rows，max |dF1| = 4.44e-16；
  Study 2 Psi 6 cells，max |dA| = 8.67e-18、max |dM| = 4.16e-16；Study 2 e2e
  12 rows，max |dDEL| = 0、max |dRES| = 0、max |dMTH| = 7.22e-16。六项全部 OK，
  VERDICT: CONSISTENT（pistar 0.2.0 与归档结果一致，max |d| < 1e-10）。
- **Table 6 聚合口径备注**：`study1_v5_e2e_summary.csv` 的 `aggregate` 默认
  `na.omit` 会剔除 13 个聚合列中任一缺失的整条 rep；partial 中 44 个 cell 为 30
  rep、3 个 29 rep、1 个 28 rep（ai_coherent .3 any13、ai_coherent_k15 .3 any13、
  ai_persona .3 any13、random .3 any13）。Table 6 以 `study1_v5_e2e_partial.csv`
  的 30 rep 为准并在 note 标 NA；未改动包/归档内 summary，仅留此档。

## 十五、作者信息与声明更新（2026-12-30 第二轮）

- 按作者 2026-12-30 指示：作者顺序改为 Dan Zhu、Zhizhong Xu、Dexuan Zhao；三人
  单位均为 Basic Education College, Putian University, Putian, China；通讯作者
  改为 Dexuan Zhao（zhaodexuan@ptu.edu.cn）。已同步 `PISTAR_manuscript_v1.md`
  题页信息、`prep_apa_md.R` 题页生成、题页 Author Note、cover letter、投稿包
  README、根 README、清单、replication 稿件与 R 包元数据（DESCRIPTION、LICENSE、
  README、驱动脚本作者注释）。
- Author Note 更新为：资助 Putian University（Grant No. 2024128）；无利益冲突；
  通用作者贡献声明（All authors contributed to conceptualization, methodology,
  formal analysis, data curation, and writing [original draft, review, and editing],
  and approved the final version of the manuscript）；未会议/未预印本/未张贴；
  公开数据/代码；通讯作者 Dexuan Zhao 的联系方式。5.1.7 精简为 125 词。
- 重建结果：Word/PDF 50 页、12,874 词、9 表、0 批注；p1 题页（Author Note 完整
  落在 p1）；p2 Abstract；p3 Nontechnical；p4–37 正文（Box 1 在 p37）；p38–42
  References；p43–49 Tables 1–7；p50 Figure Captions；双倍行距、9 pt 表、三线表与
  40 条悬挂缩进检查全部通过（`_qa_final_out.txt`、`_proof_final.txt`）。
- Cover letter 重建：1 页、417 词、Letter、11 pt；署名 Dexuan Zhao；含三项保证、
  无利益冲突、Putian University 资助（Grant No. 2024128）、未会议/未预印本；
  `PISTAR_cover_letter.{md,docx,pdf}` 均已更新。
- 投稿包重建：`PISTAR_submission/` 105 文件、`PISTAR_submission.zip` 约 5.65 MB
  （5.9 MB 级）；`code/pistar-Rpackage/` 的 DESCRIPTION/LICENSE/README 与驱动
  文件同步更新；`manuscript/`、`cover_letter/`、`audit/` 与 `README.md` 均为新版
  （加入 §十六 masked 文件后最终为 109 文件、约 6.37 MB）。
- GitHub：master 新提交并 push，含 replication 稿件/图/驱动/NOTES/数据更新与
  包元数据作者顺序更新；未改 R 包版本 0.2.0、v0.2.0/v0.1.0 tag 或 Zenodo 归档。

## 十六、Masked review 文件与投稿系统填写（2026-12-30 第三轮）

- **Masked manuscript**：由 `make_masked_manuscript.R` 从 `PISTAR_apa_src.md`
  去掉题页/Author Note（自 `## Abstract` 起至文末），并将 5.1.7 Transparency
  and Openness 中的 GitHub/Zenodo 标识链接替换为 public-archive 表述（说明仓库
  细节因 masked review 暂隐、最终版本提供）。经 pandoc + `_postprocess_masked.ps1`
  排版，`_sanitize_docx_core.ps1` 清空 docx `dc:creator`/`cp:lastModifiedBy`，
  `_export_pdf.ps1` 导出。结果：`pistar/masked_review/maskedManuscript.pdf`
  49 页；p1 Abstract（含 Keywords）、p2 Nontechnical Abstract、p3–36 正文
  （Box 1 在 p36）、p37–41 References、p42–48 Tables 1–7、p49 Figure Captions；
  docx/PDF 元数据无作者名，正文/XML 无作者姓名、邮箱、单位、资助号、贡献声明、
  Author Note 或仓库链接；9 表（9 pt 三线）、40 条悬挂缩进文献与 4 图题分页检查
  全部通过（`_qa_masked_out.txt`）。
- **Title Page**：`_make_title_page.ps1` 从完整定稿 p1 提取并单独导出
  `pistar/masked_review/Title Page.docx` / `.pdf`（1 页、192 词），含标题、作者
  Dan Zhu / Zhizhong Xu / Dexuan Zhao、单位 Basic Education College, Putian
  University, Putian, China、完整 Author Note（Putian University Grant No.
  2024128、无利益冲突、通用作者贡献、prior dissemination、通讯作者 Dexuan Zhao
  及邮箱）。
- **投稿系统填写材料**：新增 `SUBMISSION_SYSTEM_ENTRIES.md`，列可直接粘贴的标题、
  作者顺序/单位/通讯作者、三位作者一致的六个 CRediT 角色（Conceptualization、
  Methodology、Formal analysis、Data curation、Writing – original draft、
  Writing – review & editing）、资助（Putian University, 2024128）、无利益冲突、
  prior dissemination、masked review 上传方案与 Open science badges 状态；更新
  `SUBMISSION_CHECKLIST.md`（prior dissemination 已确认属实；系统内表单与 masked
  上传顺序；Open science badges 未申请并说明可选条件）。
- **投稿包**：`PISTAR_submission/` 加入 `masked_review/` 4 文件后为 109 文件；
  `PISTAR_submission.zip` 约 6.37 MB；`PISTAR_submission_README.md` 增加 masked
  review 文件说明与上传建议，结构树更新。GitHub `pistar-repo` 同步新增
  `replication/manuscript/masked_review/` 4 文件与本 NOTES（master 新提交并 push；
  未动 R 包版本/tag/Zenodo 归档）。

## 十七、Open Materials badge 申请材料（2026-12-30 第四轮）

- 按作者指示申请 **Open Materials badge**：新增
  `pistar/badge/Open_Materials_Badge_Disclosure_Form.{md,docx,pdf}`。PDF 为 1 页
  签署版（252 词，Times New Roman 11 pt），逐项确认 APA Open Materials 标准：
  可数字共享的复现材料全部公开；开放仓库具有持久标识符且可长期保存；开放许可允许
  复制/共享/使用。列出 GitHub 仓库与 Zenodo（概念 DOI 10.5281/zenodo.25677191；
  v0.2.0 版本 DOI 10.5281/zenodo.25707450）；材料包括 `pistar` R 包源码（v0.2.0，
  含 tests）、单文件复现驱动 `PISTAR_analysis_submission.R`、数据生成/分析/图/补充
  材料脚本、README 与复现说明、规范化结果和日志、补充材料；代码与脚本 GPL-3，
  应答数据 GPL-3.0-or-later（`mirtverse`，Bulut & Dilek, 2026），IPIP-HEXACO 题目
  公有领域（Ashton et al., 2007）。签署：Dexuan Zhao（on behalf of all authors），
  日期 2026-12-30。*（依据 `_met_submit_guidelines.txt` 所列 Open Materials
  标准与字段生成；若 Editorial Manager 提供 APA 官方 33KB 表单，可将本表内容照填
  或替换为官方表单。）*
- **Cover letter**：加入 Open Materials 资格声明（GitHub + Zenodo concept/version
  DOI；GPL-3；签署版 disclosure form 作为 supplemental material）。为保持 1 页，
  压缩相关段落；重建后 1 页、440 词、Letter、11 pt，原有三项保证、无利益冲突、
  资助、prior dissemination 均保留；`PISTAR_cover_letter.{md,docx,pdf}` 同步更新。
- **清单与系统字段**：`SUBMISSION_SYSTEM_ENTRIES.md` 与 `SUBMISSION_CHECKLIST.md`
  更新为：Open Materials 已申请（上传 disclosure form 作为 Supplemental Material），
  Open Data / Preregistered / Preregistered + Analysis Plan 不申请（本研究未
  preregister）；新增 badge form 上传顺序说明。
- **投稿包**：`PISTAR_submission/` 新增 `badge/` 2 文件，最终 111 文件；
  `PISTAR_submission.zip` 约 6.50 MB；`PISTAR_submission_README.md` 结构树与
  Open Materials 小节更新。GitHub `pistar-repo` 同步新增
  `replication/manuscript/badge/` 2 文件、更新 README 与 NOTES（master 新提交并
  push；未动 R 包版本/tag/Zenodo 归档）。
