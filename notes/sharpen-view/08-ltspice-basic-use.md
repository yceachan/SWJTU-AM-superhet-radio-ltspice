---
title: LTspice 高频通信电路仿真与定量测量工作流
tags: [LTspice, AC扫频, 瞬态分析, 参数扫描, meas, PlotPane]
note_types: Cognition
created: 2026-12-26
updated: 2026-12-26

---

# LTspice 高频通信电路仿真与定量测量工作流

## Abstract

在 AM 超外差接收机分立电路设计中，LTspice 不仅用于绘制波形，更承担着小信号选频验证（`.ac`）、大信号非线性与起振瞬态评估（`.tran`）、单端口负导纳提取以及多工况自动量化（`.step` + `.meas`）的工程验证任务。本文梳理本仓库全部原理图通用的分析指令切换规范、相对峰值 `-3 dB` 带宽精确测量、`.step param` 分栏（`@n`）视图固化，以及多时间尺度系统的快速稳态收敛技巧，避免常见语法与读数口径误区。

---

## 单图多分析切换与双模式激励源配置

一张 `.asc` 原理图可以保存多条分析指令，但**每次运行只能有一条指令处于有效（黑色 `!.`）状态**，其余指令须以分号 `;` 注释。在原理图界面对指令文本按 **Shift + 左键** 即可在有效指令与注释间一键切换：

```spice
* 同一张原理图内按需启用其中一项
.ac lin 3000 500k 600k
;.tran 0 220u 200u 1n
;.op
```

同一激励电压源可同时填写瞬态波形与小信号 AC 幅度，例如 `SINE(0 10m 541k)` 与 `AC 10m 0`：
- `.tran` 读取 `SINE(...)`（注意第二个参数为**峰值**而非峰峰值；兆赫兹必须写 `Meg`，SPICE 大小写不敏感，`M` 代表毫 `1e-3`）。
- `.ac` 在直流工作点线性化后仅读取 `AC` 幅度；当瞬态信号峰值接近或超过热电压 $U_T = 26\text{ mV}$ 时，BJT 指数非线性会使 `.tran` 实际增益低于 `.ac` 线性预测。

---

## 幅频传递函数与 `.meas` 定量测量口径

### 传递函数与双栏波特图

观测选频放大器增益时，在波形窗口 **Add Trace** 输入 `V(Uo)/V(Ui)` 而非单独的 `V(Uo)`：比值幅度 `20·log10(|V(Uo)/V(Ui)|)` 的 `0 dB` 严格对应单位增益，不受输入激励幅值影响。将幅频与相频拆分为上下独立窗格：右键 **Add Plot Pane** → 按住 `Ctrl` 将 `V(Uo)/V(Ui)` 拖至新栏 → 在上栏右侧相位轴右键选 **Don't plot the phase**，在下栏左侧幅度轴右键选 **Don't plot the magnitude**。

### `-3 dB` 相对带宽与复数格式防坑

带通槽路的 `-3 dB` 截止点永远是**相对峰值下降 3 dB**（线性幅值为 `GPEAK / sqrt(2)`），而非绝对 `-3 dB`。标准精确 `.meas` 写法（运行后按 `Ctrl+L` 查看 **SPICE Output Log**）：

```spice
.options meascplxfmt=cartesian
.meas AC GPEAK MAX mag(V(Uo)/V(Ui))
.meas AC FPEAK WHEN mag(V(Uo)/V(Ui))=GPEAK
.meas AC FL WHEN mag(V(Uo)/V(Ui))=GPEAK/sqrt(2) CROSS=1
.meas AC FH WHEN mag(V(Uo)/V(Ui))=GPEAK/sqrt(2) CROSS=2
.meas AC BW TRIG mag(V(Uo)/V(Ui))=GPEAK/sqrt(2) RISE=1 TARG mag(V(Uo)/V(Ui))=GPEAK/sqrt(2) FALL=1
```

> [!warning]
> **AC 复数默认 dB 显示陷阱**：未指定 `.options meascplxfmt=polar` 或 `cartesian` 时，LTspice 会把 `.meas AC BW PARAM {FH-FL}` 默认格式化为分贝对数（如把 `90.22 kHz` 显示成 `(99.11dB, 0°)`）。使用 `TRIG ... TARG ...` 直接测量横轴频率差，或在测负导纳时加 `.options meascplxfmt=cartesian` 直接输出实部与虚部，可彻底消除单位歧义。

---

## `.step param` 参数扫描与 `@n` 分栏视图固化

需要同图对比不同负载、反馈电容或调制频率（如 `1 kHz` 与 `10 kHz`）时，将目标元件值替换为花括号占位符 `{变量名}` 并添加 `.step` 指令：

```spice
* 离散参数列表扫描
.step param fm list 1k 10k
* 线性等步长扫描（起值 终值 步长）
.step param RL 1k 10k 3k
```

默认情况下，LTspice 会把全部 step 叠画在同一栏。拆分为上下独立 Plot Pane 对照的方法如下：

1. 在波形窗口右键 **Add Plot Pane** 新增栏位；
2. 在各栏分别按 `Ctrl+A`（**Add Trace**），在节点表达式后附加步进索引 `@n`：例如下栏填 `V(vo)@1`、上栏填 `V(vo)@2`；
3. 右键各栏纵轴 → **Manual Limits** 锁定相同纵轴范围，确保直观横向对比；
4. 执行 **Plot Settings → Save Plot Settings As…** 存为与 `.asc` 同名的 `.plt` 文件，后续重跑即可自动还原分栏与坐标刻度。

> [!warning]
> **`.step` 排序与筛选边界**：`@n` 索引从 **1** 开始，且 LTspice 内部会自动将 `.step ... list` 按**数值升序**重排（例如写 `list 10k 1k` 时，`@1` 仍对应 `1k`、`@2` 对应 `10k`）；可在波形窗口按 `Ctrl+S`（**View → Select Steps**）核查完整映射表。此外 **Select Steps** 是全局过滤，无法为不同 Pane 分别指定不同 step，分栏对比必须使用 `@n` 语法。

---

## 多时间尺度瞬态收敛与高频测频技巧

### 去掉 `startup` 并用 `.ic` 触发单点起振

在同时包含 MHz 级高频振荡与 ms 级大容量隔直电解电容（如音频 `220 μF`）的电路中，若启用 `.tran ... startup` 强制电源从 `0 V` 爬升，隔直电容需要数十毫秒才能充至稳态，不仅仿真耗时剧增，还会使观测窗口内的输出波形出现明显直流基线斜坡。

更高效的稳态收敛方案是：去掉 `startup`，允许 LTspice 在 `t = 0` 直接以 `.op` 直流稳态解预充全部隔直电容，仅对振荡器节点施加一条初值扰动指令（如 `.ic V(lo_c)=1.5`）触发瞬间起振，并关闭波形压缩（`.options plotwinsize=0`）保证 FFT 精度。

### 跨多周期精确测频与纹波免疫

对叠加微弱高频残余纹波的低频音频信号直接用 `RISE=1` 至 `RISE=2` 测周期，容易在同一过零点窗口被高频纹波多次误触发。通过指定跨周期延迟窗口 `TD`（跨越 $N$ 个完整周期）求平均周期，可同时免疫高频毛刺并大幅提高频率读数分辨率：

```spice
.options plotwinsize=0
* 跨 50 个周期测 1 MHz 振荡器稳态频率
.meas TRAN T50 TRIG V(vo) VAL=0 TD=3.9m RISE=1 TARG V(vo) VAL=0 TD=3.9m RISE=51
.meas TRAN Fosc PARAM 50/T50
```

> [!note]
> **Ref:** [Lab 1 理想高放 AC 扫频](../../schematics/lab1/lab1_ideal_amp.asc) | [Lab 2 负导纳测试](../../schematics/lab2/neg_admittance/neg_admittance_test.asc) | [Analog Devices: LTspice Waveform Viewer Guide](https://analogdevicesinc.github.io/ltspice-reference/ai_ref/WAVEFORM-VIEWER-GUIDE.html)
