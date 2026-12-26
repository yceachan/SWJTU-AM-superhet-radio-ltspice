---
title: 高频振荡器的负导纳分析、偏置选参与调谐方法
tags: [通信电路, Colpitts振荡器, Clapp振荡器, 负导纳分析, 偏置设计, LTspice]
note_types: Cognition
created: 2026-12-26
updated: 2026-12-26

---

# 高频振荡器的负导纳分析、偏置选参与调谐方法

## Abstract

在 3 V 单电源、直接接 `1 kΩ` 负载且电感自带几欧损耗的条件下，搭建 1–1.5 MHz 电容三点式本振（Colpitts / Clapp）最常遇到的问题是“仿真起振，上板不起振”或“频率和幅度互相拉扯”。本文一方面给出实验二最终实装验证的 `1.465 MHz` 共基极 Colpitts 振荡电路（`4.7 μH` 含 `2 Ω` 损耗，`3.3 nF / 10 nF / 33 pF`，输出 `2.10 Vpp`），另一方面引入 ADI 的单端口负导纳测试法，通过对比 Clapp 十倍电容比与强耦合实用组合的实测仿真数据，说明电容耦合比、直流偏置分压和有限振幅频偏补偿的取舍逻辑。

---

## 实验二实装电路：共基极 Colpitts 本振

为配合实验一 `1.000 MHz` 射频信号产生 `465 kHz` 中频，实验二采用电感供电的共基极电容三点式（Colpitts）振荡器（[lab2_colpitts_1465k.asc](../../schematics/lab2/lab2_colpitts_1465k.asc)），目标本振频率 `1.465 MHz`：

![Lab 2 1.465 MHz 共基极 Colpitts 振荡电路 LTspice 原理图](../../assets/schematics/lab2_colpitts_1465k.png)

各元件分工清晰，整机仅 13 个元器件（不含电源与仪表）：
- **直流偏置与共基极交流地**：`R1 = 4.7 kΩ`、`R2 = 3.3 kΩ` 建立基极电位约 `1.24 V`，配 `RE = 470 Ω` 提供毫安级静态电流与充裕跨导；`CB = 100 nF` 在 1.465 MHz 处容抗仅 `1.1 Ω`，将基极交流接地，构成共基极组态。
- **电感供电与正反馈网络**：`L1 = 4.7 μH` 直接接在 `VCC` 与集电极之间（省去集电极供电电阻的直流压降，提升集电极摆幅余量），仿真里串入 `Rser = 2 Ω` 模拟实际线圈和插孔损耗（实物不额外焊电阻）。`C1 = 3.3 nF`（C–E）与 `C2 = 10 nF`（E–GND）构成电容分压正反馈，串联等效电容约 `2.48 nF`；`C3 = 33 pF`（C–GND）用于上板后微调频率。
- **输出耦合**：经 `COUT = 100 nF` 接 `RL = 1 kΩ` 负载。

LTspice 瞬态核验（`0–1 ms, startup`）实测结果：稳态输出 **`2.103 Vpp`**，振荡频率 **`1.46586 MHz`**（与设计目标 `1.465 MHz` 偏差不足 `0.9 kHz`）。

---

## 用单端口负导纳判断起振余量

常规教材讲振荡器常用巴克豪森开环增益法（断开环路测环路增益和相位），但在面包板调试中，开环法很难直接回答“电感 $Q$ 值从 20 掉到 15 时，电路还能不能起振”。

借鉴 ADI 晶体振荡器设计文档里的负阻分析法，可以把电容三点式振荡器（Colpitts 与 Clapp 均适用）在电感端口 `vo` 处一分为二：左侧保留完整的晶体管、偏置电阻与反馈电容，看成一个有源单端口网络 $Y_a(f) = G_a(f) + jB_a(f)$；右侧是外部有损电感（电感 $L$ 串损耗 $r_L$）和负载 $R_L$。

![电容三点式振荡器的单端口负导纳等效切分](../../assets/diagrams/03-clapp-port-admittance.svg)

在 LTspice 测试电路 [neg_admittance_test.asc](../../schematics/lab2/neg_admittance/neg_admittance_test.asc) 中，拆掉外部 `L1` 和 `RL1`，在 `vo` 对地接一只测试源 `Vtest`（`DC 0, AC 1`）做 `.ac` 扫描。`DC 0` 保持原电路直流电位不变，`AC 1` 用来求端口导纳。因为 LTspice 规定电压源电流正方向指向其正端，流入有源网络的导纳为：

$$
Y_a(f) = \frac{-I(V_{\text{test}})}{V(v_o)} = G_a(f) + jB_a(f).
$$

电感串联损耗 $r_L = \omega L / Q_L$ 折算到并联端的损耗电导为 $G_{\text{coil}} = \frac{r_L}{r_L^2 + (\omega L)^2}$。电路能够可靠起振的条件很直观：

1. 在谐振频率 $f_0$ 处，总电纳过零：$B_a(f_0) - \frac{\omega_0 L}{r_L^2 + (\omega_0 L)^2} = 0$；
2. 在该频点处，有源网络提供的负电导必须大于外部负载和电感损耗之和：
   $$
   -G_a(f_0) > \frac{1}{R_L} + G_{\text{coil}}(f_0).
   $$

按理想共基极小信号近似，端口串联等效阻抗为：

$$
Z_a \approx -\frac{g_m}{\omega^2 C_1 C_2} - \frac{j}{\omega}\left(\frac{1}{C_1} + \frac{1}{C_2} + \frac{1}{C_3}\right) \equiv -R_a - jX_a,
$$

转成并联负电导是 $-G_a = R_a / (R_a^2 + X_a^2)$。式子直接说明了一个取舍：**$C_1, C_2$ 越大，晶体管结电容漂移对频率的影响越小，但同时负阻按 $1/(C_1 C_2)$ 缩水，起振越来越困难**。

![Clapp 有源反馈端口负导纳曲线与闭环起振波形](../../assets/notes/clapp-neg-admittance.png)

---

## Clapp 两种电容比与偏置分压的实测对比

在 `3 V` 供电、直接并联 `1 kΩ` 负载、电感参考 $Q_L = 20$、电容 `ESR = 0.1 Ω`、统一校准到 `500 mVpp @ 1.006 MHz` 的条件下，对比书本常见的**十倍电容比**（[clapp_10x_closed_loop.asc](../../schematics/lab2/neg_admittance/clapp_10x_closed_loop.asc)）和**较强耦合实用组合**（[clapp_friend_500mV.asc](../../schematics/lab2/neg_admittance/clapp_friend_500mV.asc)）：

![十倍电容比与强耦合实用组合的同输出性能对比](../../assets/notes/clapp-comparison.png)

| 指标 | 十倍电容比 (`design.inc`) | 强耦合实用组合 (`friend_500mV.inc`) |
| :--- | ---: | ---: |
| $C_1 / C_2 / C_3$ | `33 / 33 / 3.3 nF`（比值 10 / 10） | `6.7 / 10 / 4.7 nF`（比值 1.43 / 2.13） |
| 基极分压 $R_{b1} / R_{b2}$ | `2 kΩ / 1 kΩ` ($V_B = 0.967\text{ V}$) | `4 kΩ / 8 kΩ` ($V_B = 1.987\text{ V}$) |
| $R_c$ / $R_e$ | `100 Ω` / `16.69 Ω` | `330 Ω` / `883.39 Ω` |
| 平均集电极电流 / 功耗 | `14.48 mA` / `46.42 mW` | **`1.51 mA` / `5.30 mW`** |
| 可用负电导 $-G_a$ | `1.885 mS` | **`2.514 mS`** |
| $Q_L = 20$ 时的净负电导余量 | `0.091 mS` | **`0.869 mS`** |
| 输出 THD（2–10 次谐波） | **`1.70%`** | `5.86%` |
| $C_1 / C_2 / C_3$ 各增 1% 频偏 | `−462 / −753 / −4011 Hz` | `−1728 / −1157 / −2259 Hz` |

把电感 $Q$ 值从 `20` 降到 `15` 时，十倍电容比方案直接停振衰减到直流，而强耦合实用组合仍能维持约 `415 mVpp` 的稳定振荡。

这里还可以看到基极分压方向的影响：把上/下臂从 `8 kΩ / 4 kΩ`（$V_B \approx 1\text{ V}$）反转为 `4 kΩ / 8 kΩ`（$V_B \approx 2\text{ V}$），同一只 `680 Ω` 射极电阻下静态电流就从 `0.52 mA` 提高到 `1.92 mA`，跨导和负电导同步抬高。实验二最终的 Colpitts 方案采用 `4.7 kΩ / 3.3 kΩ` 配 `470 Ω` 和电感直连 `VCC`，正是为了在 3 V 低压和 `2 Ω` 线圈损耗下留出足够大的负电导余量，保证面包板一次起振。

---

## 有限振幅频偏与上板调谐顺序

小信号 `.ac` 算出来的总电纳过零频率，通常会比闭环稳态后的真实振荡频率高出几千赫兹（例如 `design.inc` 中小信号是 `1.0091 MHz`，达到 `500 mVpp` 稳态后落到 `1.0061 MHz`）。这是因为大幅值稳幅时晶体管结电容平均值变大，等效并入槽路拉低了频率。

实际调谐按下面三步来，不容易陷入“调完幅度频率跑了，调完频率幅度又变了”的死循环：

1. **先核直流点与起振**：确认静态 $V_B, V_E, V_C$ 正常。如果不起振，优先怀疑线圈损耗偏大或负电导不够，先适当减小 `RE` 提高电流，或减小 $C_1 / C_2$ 增强反馈，不要先去瞎拧电感。
2. **调 `RE` 定幅度和波形**：`RE` 偏小时幅度大但波谷容易进集电结正偏导致削顶失真（THD 升高）；调大 `RE` 把输出收到合适幅值，保证波形圆润。
3. **调微调电容 `C3`（或电感）定频**：幅度稳住后再微调 `C3`（实验二中 `33 pF` 附近增减）把频率拉到 `1.465 MHz`；如果大幅改过 `RE`，记得顺手复查一次频率。

> [!note]
> **Ref:** [Lab 2 1.465 MHz Colpitts 本振](../../schematics/lab2/lab2_colpitts_1465k.asc) | [单端口负导纳测试](../../schematics/lab2/neg_admittance/neg_admittance_test.asc) | [Clapp 两组选值工程](../../schematics/lab2/neg_admittance/) | [ADI: Design a Crystal Oscillator to Match Your Application](https://www.analog.com/en/resources/technical-articles/2022/07/16/11/17/design-a-crystal-oscillator-to-match-your-application.html)
