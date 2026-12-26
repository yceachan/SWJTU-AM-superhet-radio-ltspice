---
title: Clapp 高频振荡器的负导纳分析、偏置选参与补偿调谐
tags: [通信电路, Clapp振荡器, 负阻分析, 偏置设计, LTspice]
note_types: Cognition
created: 2026-12-26
updated: 2026-12-26

---

# Clapp 高频振荡器的负导纳分析、偏置选参与补偿调谐

## Abstract

在 3 V 单电源、直接并联 1 kΩ 负载与有损电感（$Q_L \approx 15\text{–}20$）的约束下，传统巴克豪森开环断环法容易因断口处阻抗失配与静态偏置扰动导致起振裕量误判。借鉴 ADI 晶体振荡器负阻分析方法，将 Clapp 振荡器在电感端口拆分为**有源电容反馈单端口网络**与**外部损耗/负载网络**，通过 LTspice `.ac` 端口扫频直接量化负电导 $G_a(f)$ 与电纳 $B_a(f)$，可在几秒内判别起振裕量并指导偏置与电容比取舍。本文基于实验二电阻供电、扼流圈供电以及“十倍电容比 vs 强耦合实用比”四套可复现仿真工程，完整建立 Clapp 振荡器的定量选参、偏置分压方向权衡与有限振幅补偿调谐体系。

---

## 断环增益法的局限与单端口负导纳模型

实验二目标是在 3 V 单电源下实现稳定输出约 `0.5–0.7 Vpp`、`1.006 MHz`（对应 `541 kHz` 信号接收与 `465 kHz` 中频的高本振）的正弦振荡器，并直接驱动 `1 kΩ` 并联负载。

![实验二电阻供电 Clapp 振荡电路原理图](../../assets/schematics/lab2_clapp_schematic.png)

常规教材采用开环分析法（对应工程 [lab2_clapp_open_loop.asc](../../schematics/lab2/lab2_clapp_open_loop.asc)）：将电容反馈支路从发射极断开注入小信号，测量环路传递函数 $H(j\omega) = V(v_o)/V(v_E)$。该方法虽能给出小信号谐振峰（实测峰值增益 `12.71×`、中心 `991.9 kHz`、相位过零 `992.29 kHz`），但存在两项工程盲区：一是断环后未保留闭合环路的真实终端加载，二是无法直观给出“面对实际色环电感 $Q$ 值跌落时，电路还剩多少供能余量”。

借鉴 ADI 负阻分析理论，从输出端 `vo` 切开，将完整保留偏置、晶体管 `Q1` 与三只反馈电容（$C_1$ 跨接 C–E、$C_2$ 跨接 E–GND、$C_3$ 跨接 `vo`–C）的子电路视作一个单端口有源网络 $Y_a(f) = G_a(f) + jB_a(f)$，与外部电感（含串联损耗 $r_L$）及负载 $R_L$ 并联：

```mermaid
flowchart TD
    PORT["切分端口 vo — GND"]
    ACT["有源反馈网络 Y_a(f) = G_a + jB_a<br/>Q1 + Rb1/Rb2/Rc/Re + C1/C2/C3"]
    IND["外部电感支路 Y_L(f)<br/>1 / (r_L + jωL) ≈ G_coil - j/(ωL)"]
    LOAD["外部负载电导<br/>G_load = 1 / R_L"]

    PORT --- ACT
    PORT --- IND
    PORT --- LOAD
```

### LTspice 端口负导纳测试法

在 [neg_admittance_test.asc](../../schematics/lab2/neg_admittance/neg_admittance_test.asc) 中，移除外部 `L1` 与 `RL1`，在 `vo` 对地施加一只测试电压源 `Vtest`（`DC 0, AC 1`）：`DC 0` 精确维持了原电感直流接地下的端口电位，`AC 1` 提供归一化交流激励。因 LTspice 约定流经电压源的正电流指向其正端，流入被测有源网络的端口导纳为：

$$
Y_a(f) = \frac{-I(V_{\text{test}})}{V(v_o)} = G_a(f) + jB_a(f).
$$

在工作频率处，电感串联损耗 $r_L = \omega L / Q_L$ 对应的并联损耗电导为 $G_{\text{coil}} = \frac{r_L}{r_L^2 + (\omega L)^2}$。系统满足稳健起振的充要条件为：

1. **谐振相条件（虚部过零）**：$B_a(f_0) - \frac{\omega_0 L}{r_L^2 + (\omega_0 L)^2} = 0$；
2. **起振供能条件（总电导为负）**：
   $$
   G_{\text{total}}(f_0) = G_a(f_0) + \frac{1}{R_L} + G_{\text{coil}}(f_0) < 0 \iff -G_a(f_0) > \frac{1}{R_L} + G_{\text{coil}}(f_0).
   $$

理想共基极交流接地简化模型给出端口串联等效阻抗：

$$
Z_a \approx -\frac{g_m}{\omega^2 C_1 C_2} - \frac{j}{\omega}\left(\frac{1}{C_1} + \frac{1}{C_2} + \frac{1}{C_3}\right) \equiv -R_a - jX_a,
$$

将其转换为并联等效负电导，得 $-G_a = \frac{R_a}{R_a^2 + X_a^2}$。该式直接锁定了 Clapp 振荡器的核心矛盾：**增大 $C_1, C_2$ 可屏蔽晶体管结电容漂移、提高频率稳定度，但会以 $1/(C_1 C_2)$ 的速度急剧压缩可用负阻 $R_a$ 与负电导 $-G_a$**。

![Clapp 有源反馈端口负导纳曲线与闭环起振波形](../../assets/notes/clapp-neg-admittance.png)

---

## 两组电容比方案的量化权衡对照

在统一 `3 V` 供电、直接并联 `1 kΩ` 负载、电感参考 $Q_L = 20$、三只电容 `ESR = 0.1 Ω` 与目标输出 `500 mVpp @ 1.006 MHz` 条件下，对比经典教材推荐的**十倍电容比方案**（[clapp_10x_closed_loop.asc](../../schematics/lab2/neg_admittance/clapp_10x_closed_loop.asc)）与面向面包板有损器件的**强耦合实用组合**（[clapp_friend_500mV.asc](../../schematics/lab2/neg_admittance/clapp_friend_500mV.asc)）：

![十倍电容比与强耦合实用组合的同输出性能对比](../../assets/notes/clapp-comparison.png)

| 指标 | 十倍电容比方案 (`design.inc`) | 强耦合实用组合 (`friend_500mV.inc`) | 工程意义解读 |
| :--- | ---: | ---: | :--- |
| $C_1 / C_2 / C_3$ | `33 / 33 / 3.3 nF`（比值 10 / 10） | `6.7 / 10 / 4.7 nF`（比值 1.43 / 2.13） | 前者 $C_3$ 占串联总倒数电容 83.3% |
| 基极分压 $R_{b1} / R_{b2}$ | `2 kΩ / 1 kΩ` ($V_B = 0.967\text{ V}$) | `4 kΩ / 8 kΩ` ($V_B = 1.987\text{ V}$) | 后者高基极电位提升偏置电流裕量 |
| $R_c$ / $R_e$ | `100 Ω` / `16.69 Ω` | `330 Ω` / `883.39 Ω` | 前者须以大电流弥补强电容衰减 |
| 调谐电感 $L_v$ | `9.934 μH` | `12.231 μH` | 同频下两者感量处于相近量级 |
| 平均集电极电流 $I_C$ / 功耗 | `14.48 mA` / `46.42 mW` | **`1.51 mA` / `5.30 mW`** | 强耦合组合节省 **88.6%** 功耗 |
| 可用负电导 $-G_a$ | `1.885 mS` | **`2.514 mS`** | 后者供能能力高出 33% |
| 净负电导余量（$Q_L = 20$） | `0.091 mS`（贴近起振底线） | **`0.869 mS`**（近 10 倍裕量） | 当电感 $Q$ 降至 15 时前者停振，后者仍稳出 `415 mVpp` |
| 输出 THD（2–10 次谐波） | **`1.70%`** | `5.86%` | 十倍电容比谐波抑制显著更优 |
| 电容 +1% 频偏（$C_1 / C_2 / C_3$） | `−462 / −753 / −4011 Hz` | `−1728 / −1157 / −2259 Hz` | 十倍方案对 $C_1$ 漂移敏感度仅为后者的 27% |

这组对照破除了“严格照搬十倍电容比必然更好”的书本直觉：
- 当实验室色环电感 $Q$ 值偏低（如 `15–18`）且要求低功耗可靠起振时，应优先采用**较强电容耦合**（$C_1/C_3 \approx 1.5\text{–}3$），以毫安级电流换取充裕的净负电导余量；
- 当对频谱纯度（THD < 2%）与单电容 $C_3$ 独立调谐灵敏度有严苛要求、且电感品质因数高（$Q > 30$）时，十倍电容比方案才具备工程收益。

---

## BJT 偏置选参与供电拓扑取舍

### 分压方向反转与集电极饱和边界

在 3 V 低压供电下，基极分压比直接决定了静态跨导 $g_m \approx I_{CQ}/U_T$ 与集电极摆幅余量之间的分配：

- **常规电阻供电基线**（[lab2_clapp_closed_loop.asc](../../schematics/lab2/lab2_clapp_closed_loop.asc)：$R_{b1}=8\text{ k}\Omega, R_{b2}=4\text{ k}\Omega, R_c=3.3\text{ k}\Omega, R_e=680\ \Omega, C_1/C_2/C_3 = 2/10/4.7\text{ nF}$）：基极电位 $V_{BQ} = 0.995\text{ V}$，$I_{CQ} = 0.523\text{ mA}$，$V_{CQ} = 1.274\text{ V}$，$V_{CEQ} = 0.917\text{ V}$。实测稳态输出 `0.687 Vpp @ 1.0054 MHz`（THD `3.73%`），波谷处 $\min(V_C - V_B) = -48.0\text{ mV}$（轻微进入集电结正偏区，靠弱饱和自动稳幅）。
- **分压反转高跨导方案**（`4 kΩ / 8 kΩ`，$R_c = 330\ \Omega$）：基极电位升至 `~2.0 V`，相同 `Re = 680 Ω` 下静态电流由 `0.524 mA` 跃升至 `1.921 mA`（3.7 倍跨导），同时因 $R_c$ 仅 `330 Ω`，静态压降小，仍保留正向 $\min(V_C - V_B) = +0.122\text{ V}$ 线性余量。若进一步减小 `Re`（`680 Ω → 560 Ω → 470 Ω`），输出峰峰值由 `0.765 V` 升至 `1.237 V`，但 $\min(V_C - V_B)$ 跌至 `−0.339 V`（深度进入集电结正偏削顶），THD 同步从 `7.86%` 恶化至 `10.06%`。
- **高频扼流圈（RFC）供电方案**（[lab2_clapp_choke.asc](../../schematics/lab2/lab2_clapp_choke.asc)：以 `10 mH` 电感替代 `Rc`）：消除集电极直流压降，使 $V_{CQ} \approx V_{CC} = 3.0\text{ V}$，交流摆幅可突破电源轨（仿真稳态输出高达 `1.90 Vpp`），显著提升带载能力；代价是需额外提供高频扼流圈且须防范其自身寄生谐振点落入工作频段。

---

## 有限振幅频偏与补偿调谐流程

小信号线性化模型算出的总电纳过零频率 $f_{\text{small}}$ 与闭环稳态有限振幅频率 $f_{\text{osc}}$ 之间必然存在数千赫兹差值（例如 `design.inc` 中 $f_{\text{small}} = 1.0091\text{ MHz}$，而达到 `500 mVpp` 稳态后回落至 `1.0061 MHz`）。根因在于大信号稳幅期间，发射结非线性平均电容与集电结动态密勒电容增大，等效并联在槽路中拉低了实际谐振频点。

上板与仿真校准须遵循**先幅后频、交替收敛**的补偿调谐次序：

1. **静态与起振确认**：先断开反馈或短接电感核对 $V_B, V_E, V_C$ 直流工作点；恢复闭环后在示波器观察是否起振。若停振，先核实电感实测 $Q$ 值，优先增大静态电流（减小 $R_e$）或收紧电容比（增大耦合反馈），而非盲目调整电感值。
2. **用 $R_e$ 整定幅度与波形纯度**：调大 $R_e$ 降低静态跨导与净负电导，使稳态幅值收敛到目标 `0.5–0.7 Vpp` 且波谷 $\min(V_C - V_B) \ge -0.1\text{ V}$，避免过度进入饱和区导致谐波飙升。
3. **用 $L$ 或 $C_3$ 补偿调谐频率**：在目标输出幅度稳定后，微调可调电感磁芯或串联微调电容 $C_3$ 将稳态频率拉准至目标本振点（`1.006 MHz` 或 `1.530 MHz`）。每次显著改变幅值后，均需复核并微调频率以补偿有限振幅下的结电容牵引。

> [!note]
> **Ref:** [电阻供电闭环](../../schematics/lab2/lab2_clapp_closed_loop.asc) | [电阻供电开环](../../schematics/lab2/lab2_clapp_open_loop.asc) | [扼流圈供电闭环](../../schematics/lab2/lab2_clapp_choke.asc) | [负导纳测试夹具](../../schematics/lab2/neg_admittance/neg_admittance_test.asc) | [ADI: Design a Crystal Oscillator to Match Your Application](https://www.analog.com/en/resources/technical-articles/2022/07/16/11/17/design-a-crystal-oscillator-to-match-your-application.html)
