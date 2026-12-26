---
title: LTspice 高频通信电路仿真与测量常用操作
tags: [LTspice, AC扫频, 瞬态分析, 参数扫描, meas, PlotPane]
note_types: Cognition
created: 2026-12-26
updated: 2026-12-26

---

# LTspice 高频通信电路仿真与测量常用操作

## Abstract

本仓库的 Lab 1–4 原理图用到 `.ac` 扫频、`.tran` 瞬态、`.op` 工作点、`.step` 参数扫描和 `.meas` 自动读数。本文把这几类常用写法和几个最容易踩的细节（例如 `M` 与 `Meg`、AC 测量默认的 dB 复数格式、分 Pane 绘 `@n`、去掉 `startup` 配合 `.ic` 加快收敛）整理到一处，方便打开 `.asc` 后直接上手改参。

---

## 单张原理图切换 AC、瞬态与直流分析

同一张 `.asc` 里可以并排放多条分析语句，但**每次运行只能有一条是黑色有效指令（`!.`）**，其余用分号 `;` 注释。在图纸上对指令文本按 **Shift + 左键** 就能快速切换注释状态：

```spice
.ac lin 4000 800k 1200k
;.tran 0 120u 80u 2n
;.op
```

同一只电压源可以同时填瞬态波形和 AC 小信号幅度，比如 `SINE(0 10m 999k)` 配 `AC 10m 0`：
- `.tran` 只读 `SINE(...)`，第二个参数是**峰值**不是峰峰值；兆赫兹必须写 `Meg`（SPICE 不区分大小写，`M` 表示毫 `1e-3`）。
- `.ac` 是在直流工作点处线性化后的结果；如果瞬态激励峰值超过几十毫伏，BJT 指数非线性会让 `.tran` 实际增益低于 `.ac` 读数。

---

## 画传递函数与用 `.meas` 读带宽

看选频放大器增益时，在波形窗口 **Add Trace** 里输入 `V(vout)/V(vsig)`，不要只画 `V(vout)`——比值的 `0 dB` 才严格代表 1 倍增益。若想把幅度和相位拆成上下两栏：右键 **Add Plot Pane** → 按住 `Ctrl` 把曲线名拖到新栏 → 上栏右侧相位轴右键选 **Don't plot the phase**，下栏左侧幅度轴右键选 **Don't plot the magnitude**。

带通槽路的 `-3 dB` 点是**相对峰值掉 3 dB**（线性幅值 `GPEAK / sqrt(2)`），不是纵轴的绝对 `-3 dB`。常用 `.meas` 写法（跑完按 `Ctrl+L` 打开 **SPICE Output Log** 看结果）：

```spice
.options meascplxfmt=cartesian
.meas AC GPEAK MAX mag(V(vout)/V(vsig))
.meas AC GPEAK_dB PARAM 20*log10(GPEAK)
.meas AC FPEAK WHEN mag(V(vout)/V(vsig))=GPEAK
.meas AC BW TRIG mag(V(vout)/V(vsig))=GPEAK/sqrt(2) RISE=1 TARG mag(V(vout)/V(vsig))=GPEAK/sqrt(2) FALL=1
```

> [!warning]
> 不加 `.options meascplxfmt=cartesian`（或 `polar`）时，LTspice 会把 `.meas AC` 的算术结果按 dB 复数格式打印（例如把 `34.3 kHz` 显示成 `90.7 dB`）。用 `TRIG ... TARG ...` 直接测横轴频率差，或在算导纳时加上 `meascplxfmt=cartesian`，读数就不会看混。

---

## `.step param` 扫参与 `@n` 分栏对比

需要对比不同参数（比如 Lab 1 里理想电感 `Rser_L=1m` 与有损电感 `35`，或同时跑 `1 kHz` 与 `10 kHz` 调制）时，把元件值改成 `{变量名}` 再加 `.step`：

```spice
.step param Rser_L list 1m 35
.step param RL 1k 10k 3k
```

默认情况下，所有 step 会叠在一张图里。想拆到上下独立窗口对比：
1. 在波形窗口右键 **Add Plot Pane** 加新栏；
2. 分别按 `Ctrl+A`，在节点名后加 `@序号`，例如下栏填 `V(vout)@1`、上栏填 `V(vout)@2`；
3. 右键纵轴 → **Manual Limits** 把两栏刻度锁一致；
4. 执行 **Plot Settings → Save Plot Settings As…** 存为同名 `.plt`，下次打开自动还原视图。

> [!warning]
> `@n` 从 **1** 开始编号，而且 LTspice 会把 `.step ... list` 里的数值自动按**从小到大**重排（写 `list 10k 1k` 时 `@1` 依然是 `1k`）。想确认对应关系，在波形窗口按 `Ctrl+S`（**View → Select Steps**）看完整列表；注意 Select Steps 是全局过滤，分 Pane 对比必须用 `@n`。

---

## 振荡与大电容电路的收敛及测频技巧

### 去掉 `startup` 改用 `.ic` 加快稳态收敛

当电路里既有 MHz 本振，又有几百微法音频隔直电容时，开 `.tran ... startup` 会让所有电容从 `0 V` 慢慢充电，跑很久波形基线还是歪的。更快的做法是去掉 `startup`，让 LTspice 先用 `.op` 把所有电容预充到直流稳态，再给本振集电极加一条初值扰动（如 `.ic V(vc)=1.5`）触发起振，同时加 `.options plotwinsize=0` 关闭波形压缩以保证 FFT 精度。

### 跨多周期测频

用 `RISE=1` 到 `RISE=51` 跨 50 个周期求平均频率，既能提高频率读数分辨率，也能避免单周期过零受高频纹波干扰误触发：

```spice
.options plotwinsize=0
.meas TRAN T50 TRIG V(vout) VAL=0 TD=0.9m RISE=1 TARG V(vout) VAL=0 TD=0.9m RISE=51
.meas TRAN Fosc PARAM 50/T50
```

> [!note]
> **Ref:** [Lab 1 1 MHz 高放](../../schematics/lab1/lab1_rf_amp_1M.asc) | [Lab 2 1.465 MHz 本振](../../schematics/lab2/lab2_colpitts_1465k.asc) | [ADI: LTspice Waveform Viewer Guide](https://analogdevicesinc.github.io/ltspice-reference/ai_ref/WAVEFORM-VIEWER-GUIDE.html)
