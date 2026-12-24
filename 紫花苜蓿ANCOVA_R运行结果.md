# 紫花苜蓿产草量协方差分析：模拟数据与 R 实际运行结果

> **数据性质：本报告中的120条观测值均为计算机生成的教学模拟数据，仅用于验证R脚本和演示协方差分析流程，不是论文中的真实科研测产数据，不用于替代论文研究结果。**

## 1. 模拟试验设计及输入文件

采用两个品种（中苜1号、甘农3号）和两种水分处理（干旱胁迫、正常水分）的2×2析因结构，每个组合30条独立模拟观测，共120条。产草量为因变量，株高为连续协变量。为演示共同斜率模型，在生成数据时设定各组合具有相同的株高回归斜率，并加入品种、水分处理、二者交互项和随机误差。模拟株高允许随品种及水分处理改变。

随机种子：`20261224`；可通过 `generate_simulated_data.R` 复现模拟数据。

| 变量 | 类型 | 含义 | 单位或水平 |
|---|---|---|---|
| Yield | 连续数值型 | 产草量 | kg/m² |
| Breed | 分类变量 | 品种 | 中苜1号、甘农3号 |
| Treatment | 分类变量 | 水分处理 | 干旱胁迫、正常水分 |
| Height | 连续数值型 | 株高 | cm |

输入文件：[alfalfa_yield.csv](alfalfa_yield.csv)。

前4条记录：

| Yield | Breed | Treatment | Height |
|---:|---|---|---:|
| 0.63 | 中苜1号 | 干旱胁迫 | 48.9 |
| 0.907 | 甘农3号 | 干旱胁迫 | 62.9 |
| 1.418 | 中苜1号 | 正常水分 | 88.8 |
| 1.212 | 甘农3号 | 正常水分 | 65.9 |


### 样本量和描述性统计

| 品种 | 干旱胁迫 | 正常水分 | 合计 |
|---|---:|---:|---:|
| 中苜1号 | 30 | 30 | 60 |
| 甘农3号 | 30 | 30 | 60 |
| 合计 | 60 | 60 | 120 |

运行中原始观测数与有效观测数均为120，无缺失值被剔除。实际输出的描述性统计如下：

| 统计量 | Yield（kg/m²） | Height（cm） |
|---|---:|---:|
| 最小值 | 0.4780 | 44.40 |
| 第1四分位数 | 0.8325 | 59.20 |
| 中位数 | 0.9640 | 65.05 |
| 均值 | 0.9896 | 65.55 |
| 第3四分位数 | 1.1658 | 71.60 |
| 最大值 | 1.4690 | 88.80 |

## 2. 斜率同质性检验与模型选择

原脚本不作修改，分别建立共同斜率模型与不同斜率模型：

```r
m0 <- lm(Yield ~ Breed * Treatment + Height, data = dat_clean, contrasts = contrast_method)  # 各品种×水分处理组合共享株高斜率
m1 <- lm(Yield ~ Breed * Treatment * Height, data = dat_clean, contrasts = contrast_method)  # 允许各组合具有不同株高斜率
anova(m0, m1)  # 通过嵌套模型F检验判断与株高相关的交互项整体是否显著
```

### R 实际输出

```text
Analysis of Variance Table

Model 1: Yield ~ Breed * Treatment + Height
Model 2: Yield ~ Breed * Treatment * Height
  Res.Df     RSS Df Sum of Sq      F Pr(>F)
1    115 0.67885                           
2    112 0.64435  3  0.034496 1.9987 0.1183
```

**结果解读：** F(3,112)=1.9987，p=0.1183。以α=0.05为阈值，未发现足够证据拒绝斜率同质性假设，因此按照原脚本选择共同斜率模型m0。此处“不显著”不等同于证明所有斜率完全相等，还需结合残差诊断及试验结构进行判断。

## 3. 共同斜率模型的Ⅲ型平方和分析

以下为原脚本中 `car::Anova(fit, type = 3)` 的实际输出（不含截距及残差行的整理表）。

| 变异来源 | 平方和 | 自由度 | F值 | p值 |
|---|---:|---:|---:|---:|
| 品种（Breed） | 0.67156 | 1 | 113.7659 | <2.2×10⁻¹⁶ |
| 水分处理（Treatment） | 1.34364 | 1 | 227.6176 | <2.2×10⁻¹⁶ |
| 株高（Height） | 1.37276 | 1 | 232.5513 | <2.2×10⁻¹⁶ |
| 品种×水分处理 | 0.01318 | 1 | 2.2319 | 0.137924 |
| 残差 | 0.67885 | 115 | — | — |

**结果解读：** 在模拟数据中，控制株高后，品种、水分处理及株高的相关效应均达到显著水平，品种与水分处理的交互项未达到显著水平。由于株高可能受水分处理影响，水分处理效应应解释为给定株高条件下的关联，不是处理的总效应。

## 4. 回归系数与模型拟合

使用 `summary(fit)` 输出回归系数（原脚本使用和为零的对比编码）：

| 参数 | 估计值 | 标准误 | t值 | p值 |
|---|---:|---:|---:|---:|
| 截距 | 0.1486958 | 0.0555863 | 2.675 | 0.00856 |
| Breed1 | -0.0788677 | 0.0073942 | -10.666 | <2×10⁻¹⁶ |
| Treatment1 | -0.1167584 | 0.0077390 | -15.087 | <2×10⁻¹⁶ |
| Height | 0.0128290 | 0.0008413 | 15.250 | <2×10⁻¹⁶ |
| Breed1:Treatment1 | 0.0104784 | 0.0070138 | 1.494 | 0.13792 |

| 模型指标 | 实际运行结果 |
|---|---:|
| 残差标准误 | 0.07683 |
| 残差自由度 | 115 |
| R² | 0.9026 |
| 调整R² | 0.8992 |
| 整体模型F值 | 266.5 |
| 整体模型p值 | <2.2×10⁻¹⁶ |

在这一模拟情景下，在品种与水分处理条件相同的情况下，株高每增加1 cm，预测平均产草量增加约0.01283 kg/m²。分类变量使用和为零的对比编码，因此Breed1和Treatment1的系数不能直接当作两个水平的均值差。

## 5. 模型诊断

![图1 残差与拟合值、正态Q-Q、尺度位置及残差-杠杆值诊断图](figures/diagnostic.png)

- **残差—拟合值图：** 残差围绕零值波动，平滑线接近水平，未见明显的系统性曲线模式。
- **正态Q-Q图：** 散点整体接近参考直线，尾部存在轻微偏离。
- **尺度—位置图：** 高拟合值区域的平滑线略有下降，应提示学生关注残差方差是否随拟合值变化，而非断言方差齐性已经得到证明。
- **残差—杠杆值图：** 用于识别潜在影响点；标记的观测应结合数据和试验记录检查，不应仅凭图中标记将其删除。

上述诊断是教学中的可视化判断，不能仅凭诊断图证明所有模型假设成立；独立性需要根据试验设计判断。

## 6. 交互关系可视化

![图2 不同品种及水分处理下的株高与产草量回归拟合图](figures/interaction.png)

图中散点为模拟观测，回归线为所选择共同斜率模型的拟合值，阴影为平均产草量的95%置信区间。各条拟合线分别限定在相应品种与水分处理组合实际观测的株高范围内。共同斜率模型中的各线斜率一致，组间差异表现为截距位置不同。图例中 Zhongmu 1 是中苜1号，Gannong 3 是甘农3号；Drought stress 和 Normal watering 分别表示干旱胁迫和正常水分。

为避免当前R运行环境缺少中文字形，报告图在原脚本生成的 `p` 对象上只将图例和分面标签转换为英文，拟合值、数据和置信区间没有任何修改。重现报告图可在运行原分析脚本后执行：

```r
p_readable <- p +  # 保留原脚本生成的整张拟合图
  facet_wrap(~Treatment, labeller=as_labeller(c("干旱胁迫"="Drought stress","正常水分"="Normal watering"))) +  # 将分面标签改为英文
  scale_colour_discrete(labels=c("中苜1号"="Zhongmu 1","甘农3号"="Gannong 3")) +  # 将品种颜色图例改为英文
  scale_fill_discrete(labels=c("中苜1号"="Zhongmu 1","甘农3号"="Gannong 3"))  # 同步改写置信区间图例
ggsave("alfalfa_ANCOVA_interaction_english.png", plot=p_readable, width=8, height=5, dpi=300)  # 导出英文标签版交互关系图
```

## 7. 脚本运行验证

以相同的原分析脚本检验两条模型选择路径，并在第二条路径中加入两条缺失株高的模拟记录，以验证完整案例筛选。

| 验证场景 | 原始记录 | 有效记录 | 斜率同质性检验p值 | 实际选择 | 运行状态 |
|---|---:|---:|---:|---|---|
| 本报告主模拟数据：共同斜率 | 120 | 120 | 0.118270323008 | m0 | 成功 |
| 独立附加测试：不同斜率且株高缺失 | 120 | 118 | 8.21160010422×10⁻²³ | m1 | 成功 |

第二个场景独立于交付的输入文件，用于测试程序分支；对主模拟数据中的甘农3号观测增加与株高有关的斜率项，再将两条株高设为缺失。两组测试均使用同一份原R脚本，均生成拟合图，且未发生R错误或警告。

```text
BRANCH_TEST_COMMON: n=120; p=0.118270323008; model=m0
BRANCH_TEST_DIFFERENT: n=118; p=8.21160010422e-23; model=m1
```

## 8. 在 RStudio 中复现

1. 将完整材料解压至同一文件夹，并将R工作目录设为该文件夹。
2. 在R（4.1.0或以上版本，建议使用近期版本）中安装所需扩展包。
3. 运行原分析脚本；如希望重新生成相同的模拟数据，可先运行模拟数据生成脚本。

```r
install.packages(c("dplyr","tidyr","car","ggplot2"))  # 首次运行时安装所需扩展包
# source("generate_simulated_data.R", encoding="UTF-8")  # 可选：按照固定随机种子重新生成模拟数据
source("analysis.R", encoding="UTF-8")  # 在清洁R会话中读取模拟CSV并执行原脚本
```

注意：原脚本优先使用工作环境中已有的 `dat` 数据框，因此建议在新R会话中执行，以确保读取本报告附带的模拟输入文件。诊断图会在R绘图窗口显示；原脚本同时输出 `alfalfa_ANCOVA_interaction.png`。

**实际运行环境：** R 4.6.0（WebR 0.6.1，WebAssembly运行环境）；dplyr 1.2.1、tidyr 1.3.2、car 3.1-5、ggplot2 4.0.3。

## 附录：原脚本的完整R控制台统计输出

以下为实际执行原脚本所捕获的标准输出（包含数据检查、嵌套模型检验、Ⅲ型平方和分析、回归结果及R运行环境信息）。

```text
原始观测数： 120 ；有效观测数： 120 
         
          干旱胁迫 正常水分
  中苜1号       30       30
  甘农3号       30       30
     Yield            Breed       Treatment      Height     
 Min.   :0.4780   中苜1号:60   干旱胁迫:60   Min.   :44.40  
 1st Qu.:0.8325   甘农3号:60   正常水分:60   1st Qu.:59.20  
 Median :0.9640                              Median :65.05  
 Mean   :0.9896                              Mean   :65.55  
 3rd Qu.:1.1658                              3rd Qu.:71.60  
 Max.   :1.4690                              Max.   :88.80  
Analysis of Variance Table

Model 1: Yield ~ Breed * Treatment + Height
Model 2: Yield ~ Breed * Treatment * Height
  Res.Df     RSS Df Sum of Sq      F Pr(>F)
1    115 0.67885                           
2    112 0.64435  3  0.034496 1.9987 0.1183
Anova Table (Type III tests)

Response: Yield
                 Sum Sq  Df  F value    Pr(>F)    
(Intercept)     0.04224   1   7.1559  0.008562 ** 
Breed           0.67156   1 113.7659 < 2.2e-16 ***
Treatment       1.34364   1 227.6176 < 2.2e-16 ***
Height          1.37276   1 232.5513 < 2.2e-16 ***
Breed:Treatment 0.01318   1   2.2319  0.137924    
Residuals       0.67885 115                       
---
Signif. codes:  0 ‘***’ 0.001 ‘**’ 0.01 ‘*’ 0.05 ‘.’ 0.1 ‘ ’ 1

Call:
lm(formula = Yield ~ Breed * Treatment + Height, data = dat_clean, 
    contrasts = contrast_method)

Residuals:
      Min        1Q    Median        3Q       Max 
-0.196512 -0.044377 -0.006834  0.043033  0.199517 

Coefficients:
                    Estimate Std. Error t value Pr(>|t|)    
(Intercept)        0.1486958  0.0555863   2.675  0.00856 ** 
Breed1            -0.0788677  0.0073942 -10.666  < 2e-16 ***
Treatment1        -0.1167584  0.0077390 -15.087  < 2e-16 ***
Height             0.0128290  0.0008413  15.250  < 2e-16 ***
Breed1:Treatment1  0.0104784  0.0070138   1.494  0.13792    
---
Signif. codes:  0 ‘***’ 0.001 ‘**’ 0.01 ‘*’ 0.05 ‘.’ 0.1 ‘ ’ 1

Residual standard error: 0.07683 on 115 degrees of freedom
Multiple R-squared:  0.9026,	Adjusted R-squared:  0.8992 
F-statistic: 266.5 on 4 and 115 DF,  p-value: < 2.2e-16


===== VERIFICATION =====
Fitted model: m0 (common slope) 
Records: 120 
Slope test p: 0.118270323008 
Model R-squared: 0.9026166 
R session:
R version 4.6.0 (2026-04-24)
Platform: wasm32-unknown-emscripten (32-bit)
Running under: emscripten

Matrix products: default
  LAPACK version 3.12.1

locale:
[1] en_US.UTF-8 C           en_US.UTF-8 en_US.UTF-8 en_US.UTF-8 C          

time zone: Asia/Shanghai
tzcode source: internal

attached base packages:
[1] stats     graphics  grDevices utils     datasets  methods   base     

other attached packages:
[1] ggplot2_4.0.3 car_3.1-5     carData_3.0-6 tidyr_1.3.2   dplyr_1.2.1  

loaded via a namespace (and not attached):
 [1] vctrs_0.7.3        cli_3.6.6          rlang_1.3.0        Formula_1.2-6      purrr_1.2.2       
 [6] generics_0.1.4     S7_0.2.2           glue_1.8.1         labeling_0.4.3     scales_1.4.0      
[11] grid_4.6.0         tibble_3.3.1       abind_1.4-8        lifecycle_1.0.5    RColorBrewer_1.1-3
[16] pkgconfig_2.0.3    farver_2.1.2       R6_2.6.1           tidyselect_1.2.1   pillar_1.11.1     
[21] magrittr_2.0.5     webr_0.6.1         tools_4.6.0        withr_3.0.3        gtable_0.3.6      
Output chart: TRUE
```
