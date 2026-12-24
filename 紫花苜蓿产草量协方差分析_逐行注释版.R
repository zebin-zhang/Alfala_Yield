# 紫花苜蓿产草量协方差分析（ANCOVA）
# 对应论文第3.1—3.3节；适用于本科生统计分析微项目。
# 数据：Yield（产草量，kg/m²）、Breed（品种）、Treatment（水分处理）、Height（株高，cm）。
# 使用已导入的 dat 数据框，或将真实数据保存为 alfalfa_yield.csv（UTF-8 编码）。
# 首次使用时可运行下一行注释中的命令安装所需扩展包。
# install.packages(c("dplyr", "tidyr", "car", "ggplot2"))

# 1. 加载扩展包并读取数据
library(dplyr)  # 加载数据整理包，便于筛选、分组和汇总数据
library(tidyr)  # 加载数据整形包，用于处理缺失值及展开预测数据
library(car)  # 加载统计分析包，用于计算III型平方和的方差分析表
library(ggplot2)  # 加载绘图包，用于展示不同品种和水分处理的拟合关系
if (!exists("dat", inherits = FALSE)) {  # 若当前工作环境中没有已导入的dat数据框，则读取CSV文件
  dat <- read.csv("alfalfa_yield.csv", fileEncoding = "UTF-8")  # 读取真实测产数据，首行为变量名
}  # 结束数据读取条件判断
required_cols <- c("Yield", "Breed", "Treatment", "Height")  # 指定本次协方差分析必需的4个变量
stopifnot(is.data.frame(dat), all(required_cols %in% names(dat)))  # 确认输入为数据框且包含全部必需变量
stopifnot(is.numeric(dat$Yield), is.numeric(dat$Height))  # 确认产草量与株高为连续数值型变量

# 2. 数据整理及试验结构检查
n_raw <- nrow(dat)  # 记录原始数据的观测数
dat_clean <- dat |>  # 使用管道符连接数据整理步骤，并保留原始数据框
  select(all_of(required_cols)) |>  # 仅提取本案例分析所需变量
  mutate(across(c(Breed, Treatment), ~ na_if(trimws(as.character(.x)), ""))) |>  # 去除分类标签首尾空格，并把空白标签视为缺失
  drop_na() |>  # 剔除4个分析变量中存在缺失值的观测，确保两个模型使用相同数据
  mutate(Breed = factor(Breed), Treatment = factor(Treatment))  # 将品种与水分处理转换为分类因子
cat("原始观测数：", n_raw, "；有效观测数：", nrow(dat_clean), "\n")  # 输出数据整理前后的样本量
stopifnot(all(is.finite(dat_clean$Yield)), all(is.finite(dat_clean$Height)))  # 检查连续变量是否包含无穷大等异常数值
stopifnot(nlevels(dat_clean$Breed) == 2L, nlevels(dat_clean$Treatment) == 2L)  # 核对本案例是否包含2个品种和2种水分处理
print(table(dat_clean$Breed, dat_clean$Treatment))  # 列出各品种与水分处理组合的样本量
stopifnot(all(table(dat_clean$Breed, dat_clean$Treatment) > 0L))  # 确认每个处理组合均有实际观测
print(summary(dat_clean))  # 查看各变量的数据分布及取值范围

# 3. 构建共同斜率与不同斜率模型
contrast_method <- list(Breed = "contr.sum", Treatment = "contr.sum")  # 对两个分类因子采用和为零的对比编码，为III型平方和检验作准备
m0 <- lm(Yield ~ Breed * Treatment + Height, data = dat_clean,  # 构建共同斜率ANCOVA：包含品种、处理、品种×处理交互项及株高
         contrasts = contrast_method)  # 指定分类变量的对比编码
m1 <- lm(Yield ~ Breed * Treatment * Height, data = dat_clean,  # 构建不同斜率模型：增加与株高相关的所有二阶及三阶交互项
         contrasts = contrast_method)  # 使用与共同斜率模型相同的对比编码
stopifnot(m1$rank == ncol(model.matrix(m1)), df.residual(m1) > 0L)  # 确认完整模型参数可估计且具有剩余自由度

# 4. 检验回归斜率同质性并选择模型
slope_test <- anova(m0, m1)  # 通过嵌套模型F检验，判断与株高有关的交互项整体是否有统计学意义
print(slope_test)  # 输出两个模型的比较结果，包括自由度、F值及P值
p_slope <- slope_test[2, "Pr(>F)"]  # 提取斜率同质性检验的P值
stopifnot(is.finite(p_slope))  # 检查P值能否正常计算
alpha <- 0.05  # 设置教学案例使用的显著性水平
if (p_slope >= alpha) {  # 若P≥0.05，则未发现足够证据表明不同处理组合的斜率存在差异
  fit <- m0  # 保留较简洁的共同斜率协方差模型
  print(car::Anova(fit, type = 3))  # 输出III型平方和检验，评价品种、处理及交互项和株高的条件效应
} else {  # 若P<0.05，则拒绝斜率同质性假设
  fit <- m1  # 保留与株高有关的交互项，允许不同处理组合具有不同的回归斜率
}  # 结束模型选择；不显著不等于已经证明斜率完全相等
print(summary(fit))  # 查看最终模型的回归系数、标准误、显著性检验及拟合优度

# 5. 模型诊断：判断统计分析的适用条件
old_par <- par(mfrow = c(2, 2))  # 将绘图区划分为2行2列，并记录原有绘图设置
plot(fit, which = 1:2)  # 绘制残差-拟合值图及正态Q-Q图，检查线性关系与残差正态性
plot(fit, which = c(3, 5))  # 绘制尺度-位置图及残差-杠杆值图，检查方差齐性和潜在影响点
par(old_par)  # 恢复原有绘图设置
# 若诊断图显示明显偏离模型假设，应结合数据和试验设计审查模型，不宜直接解读P值。
# 观测值的独立性须根据试验设计判断，不能仅凭残差图确认。

# 6. 绘制品种、水分处理与株高的交互关系图
pred_dat <- dat_clean |>  # 使用真实观测数据构建模型预测所需的株高序列
  group_by(Breed, Treatment) |>  # 按品种与水分处理的组合分组
  summarise(Height = list(seq(min(Height), max(Height), length.out = 50)),  # 在各组合实际观测的株高范围内生成50个预测点
            .groups = "drop") |>  # 取消分组，避免影响后续操作
  unnest(Height)  # 将株高序列展开为单独的预测数据行
pred_dat <- bind_cols(pred_dat, as.data.frame(  # 将预测数据与拟合产草量、置信区间合并
  predict(fit, newdata = pred_dat, interval = "confidence", level = 0.95)))  # 计算平均产草量预测值及95%置信区间
p <- ggplot(dat_clean, aes(x = Height, y = Yield, colour = Breed)) +  # 以株高为横坐标、产草量为纵坐标，并用品种区分颜色
  geom_ribbon(data = pred_dat, aes(x = Height, ymin = lwr, ymax = upr, fill = Breed),  # 用色带展示拟合均值的95%置信区间
              alpha = 0.15, colour = NA, inherit.aes = FALSE) +  # 设置置信区间色带的透明度，不继承原始散点映射
  geom_point(alpha = 0.65) +  # 绘制每个实际观测值，展示原始数据分布
  geom_line(data = pred_dat, aes(y = fit), linewidth = 0.8) +  # 根据所选模型绘制各品种的回归拟合线
  facet_wrap(~ Treatment) +  # 按水分处理分面，便于比较不同水分条件下的回归关系
  labs(x = "Plant height (cm)", y = "Forage yield (kg/m²)",  # 设置坐标轴名称及实际测量单位
       colour = "Breed", fill = "Breed") +  # 统一品种的颜色和填充图例名称
  theme_bw()  # 采用简洁的黑白科研绘图主题
print(p)  # 显示模型拟合图
ggsave("alfalfa_ANCOVA_interaction.png", plot = p, width = 8, height = 5, dpi = 300)  # 导出300 dpi的交互关系图

# 结果解释：
# 共同斜率模型下，品种与水分处理效应是在控制株高后的条件关联，而非处理总效应。
# 不同斜率模型下，品种或处理之间的产草量差异可能随株高变化，应结合交互项和拟合图解释。
# 本脚本对应论文中的固定效应教学模型；只有原始试验确有区组或重复测量等随机结构时，才应考虑相应混合模型。
