# 紫花苜蓿产草量协方差分析教学微项目

**Alfalfa Yield Analysis Using ANCOVA: A GenAI-Assisted Teaching Microproject**

本仓库为教改论文《基于紫花苜蓿产草量分析微项目的〈生物统计附试验设计〉生成式人工智能辅助教学改革实践》的配套教学资源，面向草业科学及相关农林生物类本科专业。以紫花苜蓿产草量为分析对象，将试验设计、R 语言编程、协方差分析（Analysis of Covariance, ANCOVA）、生成式人工智能（GenAI）辅助编程和审辩式思维训练融入同一个科研微项目。

本项目的重点不是让 AI 代替学生完成统计分析，而是训练学生**理解研究问题、选择适当模型、检验统计假设、核验 AI 输出并解释生物学意义**。

> **数据声明：** 为便于在不同院校和计算环境下重复运行，仓库公开的 CSV 数据均为教学模拟数据。它们不是真实试验站测产记录，不代表紫花苜蓿品种的实际生产性能，也不包含论文中的学生个人成绩、问卷或评教原始数据。下文所列统计结果均来自模拟案例的实际 R 运行，不属于教学改革成效的推断统计结果。

## 1. 教学目标与项目内容

围绕“品种、水分处理和株高与紫花苜蓿产草量之间有何关系？”这一问题，学生将依次完成以下任务：

- **试验设计与变量识别：** 区分因变量、分类因素、连续协变量，理解 2×2 析因试验及交互作用。
- **数据整理：** 规范数据格式，检查变量类型、缺失值、各处理组合的有效样本量。
- **统计建模：** 构建共同斜率和不同斜率的 ANCOVA 模型，理解斜率同质性检验、嵌套模型比较及Ⅲ型平方和。
- **模型诊断：** 检查残差正态性、方差齐性、潜在影响点及模型适用条件。
- **可视化与结果解释：** 绘制不同品种和水分处理下株高与产草量的回归关系，结合置信区间解释结果。
- **GenAI 审辩纠错：** 利用结构化提示词生成和调试 R 代码，识别 AI 可能忽视的统计前提及不合理的因果解释。

## 2. 仓库资源导航

| 文件 | 主要内容 |
|---|---|
| [alfalfa_yield.csv](./alfalfa_yield.csv) | 120 条模拟测产记录，原 R 脚本的直接输入文件。 |
| [紫花苜蓿产草量协方差分析_逐行注释版.R](./紫花苜蓿产草量协方差分析_逐行注释版.R) | 完整 R 分析脚本，逐行中文注释，涵盖数据整理、模型选择、统计检验、诊断与绘图。 |
| [紫花苜蓿ANCOVA_R运行结果.md](./紫花苜蓿ANCOVA_R运行结果.md) | Markdown 格式的实际运行报告，包含数据描述、统计结果、图表及控制台输出。 |
| [紫花苜蓿ANCOVA_R运行结果.html](./紫花苜蓿ANCOVA_R运行结果.html) | 自包含 HTML 格式运行报告，适合下载后在浏览器中直接查看图文结果。 |
| [紫花苜蓿ANCOVA_模拟运行完整材料.zip](./紫花苜蓿ANCOVA_模拟运行完整材料.zip) | 便于整体下载的材料包，含分析脚本、数据生成脚本、模拟数据、Markdown 报告及配套图件。 |

**推荐下载方式：** 初次学习可直接下载完整 ZIP 材料包并解压；仅查看运行结果时，可下载 HTML 报告后使用本地浏览器打开。如果 GitHub 的 Markdown 预览未能显示图件，请使用 HTML 报告，或解压完整材料包后打开其中的 Markdown 报告（保留 `figures/` 目录）。

完整材料包解压后的结构如下：

```text
├── analysis.R                         # 与仓库根目录逐行注释版 R 脚本相同
├── generate_simulated_data.R          # 固定随机种子的模拟数据生成脚本
├── alfalfa_yield.csv                  # 模拟输入文件
├── 紫花苜蓿ANCOVA_R运行结果.md        # 配套运行报告
└── figures/
    ├── diagnostic.png                # 模型诊断图
    └── interaction.png               # 株高—产草量回归拟合图
```

## 3. 模拟试验设计与数据字典

模拟数据采用 2 个紫花苜蓿品种与 2 种水分处理的 2×2 析因结构，每个组合包含 30 条独立模拟观测，共 120 条记录。

| 品种 | 干旱胁迫 | 正常水分 | 合计 |
|---|---:|---:|---:|
| 中苜1号 | 30 | 30 | 60 |
| 甘农3号 | 30 | 30 | 60 |
| 合计 | 60 | 60 | 120 |

| 变量名 | 数据类型 | 统计角色 | 含义与单位 |
|---|---|---|---|
| `Yield` | 连续数值型 | 因变量 | 产草量（kg/m²） |
| `Breed` | 分类变量 | 固定效应因素 | 中苜1号、甘农3号 |
| `Treatment` | 分类变量 | 固定效应因素 | 干旱胁迫、正常水分 |
| `Height` | 连续数值型 | 协变量 | 株高（cm） |

主模拟数据在生成时设定各品种×水分处理组合具有共同的株高回归斜率，并加入品种、水分处理、二者交互项及随机误差。模拟株高本身也可随品种及水分处理变化。

输入 CSV 采用 UTF-8 编码，首行为变量名，变量名需与上述数据字典一致。ZIP 中的 `generate_simulated_data.R` 使用固定随机种子 `20261224`，可以重新生成主模拟数据。

## 4. 快速开始：运行 R 脚本

### 4.1 软件与扩展包

建议使用较新的 R 版本及 RStudio。原脚本使用 R 原生管道运算符 `|>`，因此 R 版本至少为 4.1.0；扩展包建议使用与所选 R 版本兼容的近期版本。

首次运行时安装以下扩展包：

```r
install.packages(c("dplyr", "tidyr", "car", "ggplot2"))
```

| 扩展包 | 用途 |
|---|---|
| `dplyr` | 数据筛选、分组和汇总 |
| `tidyr` | 缺失值处理与预测数据整形 |
| `car` | 计算Ⅲ型平方和的方差分析表 |
| `ggplot2` | 绘制回归拟合图及置信区间 |

### 4.2 在 RStudio 中复现

**方式一：使用仓库根目录文件。**

将 `alfalfa_yield.csv` 和逐行注释版 R 脚本下载至同一文件夹，开启新的 R 会话，将工作目录设置为该文件夹后运行：

```r
# 检查当前工作目录及输入文件
getwd()
stopifnot(file.exists("alfalfa_yield.csv"))

# 运行完整分析脚本
source("紫花苜蓿产草量协方差分析_逐行注释版.R", encoding = "UTF-8")
```

**方式二：使用完整 ZIP 材料包。**

将工作目录设为解压后的文件夹，然后运行：

```r
# 可选：重新生成相同模拟数据，会更新当前目录中的 CSV
# source("generate_simulated_data.R", encoding = "UTF-8")

source("analysis.R", encoding = "UTF-8")
```

原脚本优先使用当前环境中已存在的 `dat` 数据框，否则读取当前目录中的 `alfalfa_yield.csv`。因此建议在新 R 会话中运行，以确保使用本仓库的模拟输入文件。

### 4.3 查看运行结果

脚本将在控制台输出有效样本数、处理组合样本量、描述性统计、斜率同质性检验、所选模型的统计结果等信息。模型诊断图和回归拟合图在绘图窗口中显示，回归拟合图同时自动保存至当前工作目录：

```text
alfalfa_ANCOVA_interaction.png
```

图片为 300 dpi，展示各品种和水分处理组合的模拟观测值、模型拟合线及平均产草量的 95% 置信区间。

若中文图例出现缺字，可参考运行报告中对 `p` 图形对象仅转换图例和分面标签为英文的代码；该操作不改变数据或统计结果。若希望输出诊断 PDF，可在 `source()` 前后分别调用 `pdf("diagnostic_plots.pdf")` 和 `dev.off()`。

## 5. 协方差分析的模型与实施流程

### 5.1 候选模型

在本微项目的固定效应分析情境中，以产草量为响应变量，品种、水分处理及其交互项为固定效应，株高为连续协变量。课程一般混合线性模型中的随机效应只有在实际试验存在区组、重复测量等结构时才需要纳入；本模拟案例不设额外随机效应。

核心 R 模型如下（完整脚本已先清理缺失数据并采用相同的和为零对比编码）：

```r
contrast_method <- list(Breed = "contr.sum", Treatment = "contr.sum")

# m0：共同斜率，四个处理组合共享株高斜率
m0 <- lm(Yield ~ Breed * Treatment + Height,
         data = dat_clean, contrasts = contrast_method)

# m1：不同斜率，允许株高与品种、水分处理及其组合发生交互
m1 <- lm(Yield ~ Breed * Treatment * Height,
         data = dat_clean, contrasts = contrast_method)

# 在相同有效观测上比较两个嵌套模型
slope_test <- anova(m0, m1)
```

### 5.2 模型选择

完整脚本以 `α = 0.05` 为本教学实例的决策阈值：

- 当斜率相关交互项的整体检验 `p ≥ 0.05` 时，未发现足够证据表明斜率存在差异，选择较简洁的共同斜率模型 `m0`，并报告Ⅲ型平方和分析。
- 当 `p < 0.05` 时，保留包含株高相关交互项的不同斜率模型 `m1`，结合回归系数和拟合图解释组间差异如何随株高变化。

无论选择哪个模型，均需进行残差诊断。**不显著不等于证明斜率相等；显著性检验也不能代替对研究设计、模型假设和生物学意义的判断。**

### 5.3 流程概览

```mermaid
flowchart TD
    A["科研问题与变量识别"] --> B["R 数据读取与完整观测筛选"]
    B --> C["建立共同斜率 m0 和不同斜率 m1"]
    C --> D{"嵌套模型 F 检验"}
    D -->|"p ≥ 0.05"| E["m0：共同斜率 / III 型平方和"]
    D -->|"p < 0.05"| F["m1：不同斜率 / 交互效应解释"]
    E --> G["残差及模型诊断"]
    F --> G
    G --> H["可视化、核验 AI 输出及解释边界"]
```

由于品种及水分处理可能影响株高，控制株高后估计的组间差异应解释为**给定株高条件下的关联**，而不是水分处理的总因果效应。对于真实的区组试验、田间重复或纵向测定，应依据实际随机结构和观测独立性选择相应模型，不能直接套用该教学示例。

## 6. 实际运行结果与程序验证

同一份 R 脚本已在两种模拟情景下运行验证，包括模型选择的两个分支及缺失值处理。

| 验证情景 | 原始记录数 | 有效记录数 | 斜率同质性检验 p 值 | 实际选定模型 |
|---|---:|---:|---:|---|
| 主模拟数据：共同斜率 | 120 | 120 | 0.1183 | `m0` |
| 附加测试：不同斜率且含两条株高缺失记录 | 120 | 118 | 8.2116 × 10⁻²³ | `m1` |

主模拟数据的共同斜率模型比较结果为 F(3, 112) = 1.9987，p = 0.1183。最终模型的 R² = 0.9026，调整 R² = 0.8992。

共同斜率模型的Ⅲ型平方和分析如下：

| 变异来源 | 自由度 | F 值 | p 值 |
|---|---:|---:|---:|
| 品种（Breed） | 1 | 113.7659 | < 2.2 × 10⁻¹⁶ |
| 水分处理（Treatment） | 1 | 227.6176 | < 2.2 × 10⁻¹⁶ |
| 株高（Height） | 1 | 232.5513 | < 2.2 × 10⁻¹⁶ |
| 品种×水分处理 | 1 | 2.2319 | 0.137924 |

以上结果说明脚本能够完成设定的分析任务，仅用于展示统计结果的读取和解释，不应外推为真实品种或水分处理效果。

### 附加练习：复现不同斜率模型

第二个情景不另行提供根目录 CSV，但可通过以下代码从主模拟输入文件构造（在新的 R 会话中、仓库根目录运行；已解压 ZIP 时，将脚本名改为 `analysis.R`）。完整分析脚本本身无需修改。

```r
script <- normalizePath("紫花苜蓿产草量协方差分析_逐行注释版.R")
dat <- read.csv("alfalfa_yield.csv", fileEncoding = "UTF-8")

# 对甘农3号增加额外株高斜率
dat$Yield <- round(dat$Yield +
  0.025 * (dat$Height - 65) * (dat$Breed == "甘农3号"), 3)

# 构造两条缺失株高记录
dat$Height[c(1, 2)] <- NA_real_

# 将本次输出另存于子目录，避免覆盖主模拟情景的图片
dir.create("branch_test", showWarnings = FALSE)
old_dir <- getwd()
setwd("branch_test")
source(script, encoding = "UTF-8")
setwd(old_dir)

stopifnot(nrow(dat_clean) == 118, identical(fit, m1), p_slope < 0.05)
```

实际验证环境：R 4.6.0（WebR 0.6.1）；dplyr 1.2.1、tidyr 1.3.2、car 3.1-5、ggplot2 4.0.3。不同软件版本可能产生微小数值或图形显示差异。完整控制台输出和诊断图请参阅 [运行报告](./紫花苜蓿ANCOVA_R运行结果.html)（下载后在浏览器中打开）。

## 7. GenAI 辅助教学与 R-C-T-C 提示词示例

本微项目采用 R-C-T-C（Role–Context–Task–Constraint）结构化提示词组织人机交互，将统计问题转化为具有明确背景、任务和约束的 AI 编程请求。

| 要素 | 示例 |
|---|---|
| **Role（角色）** | 你是一名熟悉牧草科研及 R 语言的生物统计分析人员。 |
| **Context（情境）** | 数据含紫花苜蓿产草量（Yield）、品种（Breed）、水分处理（Treatment）和株高（Height），为 2×2 析因结构。 |
| **Task（任务）** | 使用 R 构建共同斜率和不同斜率 ANCOVA 模型，检验斜率同质性，进行模型诊断并绘制拟合图。 |
| **Constraint（约束）** | 比较模型时使用相同有效观测，对代码逐行添加中文注释；检查统计假设，明确株高可能受水分处理影响，不将条件关联解释为总因果效应。 |

课堂实施可采用“提出科研问题 → 编写提示词 → AI 生成代码 → 独立运行验证 → 发现并修正错误 → 统计与生物学解释”的循环路径。

建议学生在项目报告中回答：

1. 如果研究目标是给定株高条件下的组间关联，为什么要纳入株高？若研究的是处理总效应，又应如何选择分析模型？
2. 为什么比较 m0 与 m1 前需要确保两个模型使用相同的有效观测？
3. 若 AI 在斜率同质性检验未满足时仍输出共同斜率 ANCOVA 结果，应如何指出并修正其错误？
4. 如何判断残差图是否提示需要重新审查模型？为什么不能仅凭残差图证明独立性？
5. 如何结合拟合线、置信区间及试验背景解释结果，而非仅报告 p 值？

教学者可将变量识别、代码核验、模型选择、诊断及结果解释作为项目评价要点，重点评价分析过程和统计思维，而非单纯以代码能否执行或结果是否显著评价学习表现。

## 8. 论文关联与引用说明

本资源对应论文：

**中文题名：** 基于紫花苜蓿产草量分析微项目的《生物统计附试验设计》生成式人工智能辅助教学改革实践

**English title:** GenAI-Assisted Teaching Reform in Biostatistics with Experimental Design Based on an Alfalfa Yield Microproject

仓库地址：[https://github.com/zebin-zhang/Alfala_Yield](https://github.com/zebin-zhang/Alfala_Yield)

本仓库提供的是论文教学案例及统计分析流程的复现材料，不代表整篇教改论文的研究数据公开。引用本教学资源时，请注明仓库地址、所用文件及访问日期；引用论文时以正式发表后的书目信息为准。

---

## English overview

This repository accompanies a GenAI-assisted biostatistics teaching reform study in grassland science and related undergraduate disciplines. The alfalfa yield microproject integrates factorial experimental design, R programming, ANCOVA, model diagnostics, prompt engineering, and critical evaluation of AI-generated statistical analyses.

The repository includes a fully annotated R script, a synthetic 2 × 2 factorial dataset (120 observations), actual R output in Markdown and self-contained HTML, and a downloadable reproduction package. Both the common-slope and different-slope model-selection branches have been tested. To reproduce the main example, download and extract the ZIP archive, install `dplyr`, `tidyr`, `car`, and `ggplot2`, then run `source("analysis.R", encoding = "UTF-8")` from the extracted directory in a fresh R session.

**All public CSV observations are synthetic and intended exclusively for teaching and computational demonstration.** The resource does not contain individual student records or the original field-trial measurements. Statistical results based on the synthetic dataset are not empirical evidence of teaching effectiveness or real agronomic treatment effects.
