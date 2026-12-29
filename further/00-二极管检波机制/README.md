# 二极管检波机制

## 峰值包络检波

二极管在一个载波周期内只导通很短一段时间，负载上却能得到连续的音频电压。决定下一次导通时刻的，除了输入 $u_i$，还有上一次导通结束后电容保留下来的电压 $u_o$。

![理想二极管的检波过程。蓝线为输入，绿虚线为包络，橙线为电容电压，浅色区为导通时段。](https://ali-oss-yceachan.oss-cn-chengdu.aliyuncs.com/img-bed-typora/peak.png)

*据《通信电路（第四版）》P133 图 6.4.1、图 6.4.2 重绘。为看清单个周期，图中拉大了载波周期相对调制周期的比例。*

先忽略二极管正向压降。刚接入信号时，电容电压很低，输入进入正半周就能使二极管导通，电容迅速充电。输入从峰顶回落后，二极管截止，电容经 $R$ 缓慢放电。

到了下一个正半周，输入得先追上电容的放电曲线，二极管才会再次导通。随着电容电压逐渐建立，导通时段收窄到峰值附近。

## Sharpen View · 全波检波与平衡差分检波

单管检波只利用载波的正半周。把变压器次级的中心抽头作为参考点，两端就能得到幅度相等、相位相反的两路 AM 信号。上端处于负半周时，下端恰好处于正半周，可以用另一只二极管检波。

这两只二极管构成推挽电路。**两管轮流给同一只电容充电，构成全波检波。两路各自检出包络，再取两个检波电压之差，构成平衡差分检波。**

![左图全波检波，两只二极管阴极相连。右图平衡差分检波，两只检波电容各自跨接在二极管阴极与 ct 之间。](https://ali-oss-yceachan.oss-cn-chengdu.aliyuncs.com/img-bed-typora/topology.png)

> 绕组抽头 `tap` 和负载公共端 `ct` 之间还可以串入与 AM 载波同频的参考信号 $u_r$。先令 $u_r=0$，让两点等电位，比较两种接法怎样处理同一对反相信号。

### 全波检波

设上端对抽头的电压为 $s(t)$。上端的正峰使 D1 导通，半个周期后，下端的正峰使 D2 导通，给同一只电容充电。每个载波周期有两次充电机会，理想整流波形为

$$
u_{\mathrm{rect}}=\max\{s(t),-s(t)\}=|s(t)|.
$$

左图将两只二极管的公共阴极接地，电容的正极板就在地端。按图示方向取输出，$u_o=-U_C$。仿真中 `-V(ct)` 对应正向检波电压，`V(ct)` 对应输出。

### 平衡差分检波

右图中，D1 和 D2 分别做半波检波。上、下两只电容的正向电压分别为 $U_1$ 和 $U_2$。从地到 `ct` 电位降低 $U_2$，再从 `ct` 到 `out` 升高 $U_1$，所以

$$
u_o=U_1-U_2.
$$

两路射频反相，包络却相同。两路都检出了 AM 包络，匹配时音频分量也就在相减时抵消了。

### 同频参考载波

要从差分端取出音频，得让调制信息体现在**两路包络的差异**上。现在接入图中的 $u_r$。它同时加到两路反相的射频信号上，恰好可以让一路增强、另一路减弱。

设半段绕组的 AM 包络为 $A(t)$，参考载波与上路同相，峰值为 $U_r$。以 `ct` 为参考，两个阳极的电压近似为

$$
\begin{aligned}
u_1(t)&=[U_r+A(t)]\sin\omega_c t,\\
u_2(t)&=[U_r-A(t)]\sin\omega_c t.
\end{aligned}
$$

当 $U_r>\max A(t)$ 时，两路载波同相，包络却随 $A(t)$ 一增一减。平衡差分检波的理想输出为

$$
u_o \approx [U_r+A(t)]-[U_r-A(t)]=2A(t).
$$

[双失谐 FM 鉴频](../01-二极管AM检波与FM鉴频/README.md)也利用了这个差值。那里靠两个谐振回路相反的幅频斜率，让频偏引起两路包络一增一减。

## 参考偏置1——无参考载波

先把题 6.5 中的参考源 `Bref` 置零。

> 各工况按图旁的参数运行 LTspice 工程。同名 `.plt` 显示 1～3 ms 的两个完整调制周期。展开局部波形可对照 2 ms 附近的导通脉冲，通过 **Plot Settings → Open Plot Settings** 载入相应视图。黑底图均由 LTspice `.raw` 数据按视图设置绘制。

### 全波检波拓扑

| 原理图 | 工况设置 |
|:---:|:---|
| ![全波检波原理图](https://ali-oss-yceachan.oss-cn-chengdu.aliyuncs.com/img-bed-typora/full-wave-circuit.png) | [full-wave-am.asc](full-wave/full-wave-am.asc)<br>参考源 Bref　`Ur=0 Ph=0`<br>AM　465 kHz，载波峰值 4 V<br>调制　1 kHz，50%<br>检波管　1N4148<br>负载　47 kΩ ∥ 1.5 nF<br>电容电压 `-V(ct)`<br>输出 `V(ct)` |

![无参考下的全波检波，1～3 ms 完整包络与输出](https://ali-oss-yceachan.oss-cn-chengdu.aliyuncs.com/img-bed-typora/full-wave-am.png)

电容电压 `-V(ct)` 跟随 AM 包络。按图示极性取输出，包络最大时 `V(ct)` 最低。

- 局部波形 · 两管交替导通

设载波周期为 $T_0$。D1 刚把电容充到峰值 $U_m(t)$，再过半个周期就轮到 D2。忽略导通时间，这段时间电容放电至 $U_m(t)e^{-T_0/(2RC)}$。峰值越高，半个周期内的电压降也越大。

![无参考下的全波检波，2.000～2.008 ms 的导通电流与纹波](https://ali-oss-yceachan.oss-cn-chengdu.aliyuncs.com/img-bed-typora/full-wave-am-pulses.png)

[峰顶导通 · 8 μs](full-wave/full-wave-am-pulses.plt)　[下降段跟踪 · 100 μs](full-wave/full-wave-am-tracking.plt)

### 平衡差分检波拓扑

| 原理图 | 工况设置 |
|:---:|:---|
| ![平衡差分检波原理图](https://ali-oss-yceachan.oss-cn-chengdu.aliyuncs.com/img-bed-typora/balanced-circuit.png) | [balanced-am.asc](balanced/balanced-am.asc)<br>参考源 Bref　`Ur=0 Ph=0`<br>AM　465 kHz，载波峰值 4 V<br>调制　1 kHz，50%<br>检波管　1N4148<br>每臂　47 kΩ ∥ 1.5 nF<br>上臂 `V(out,ct)`，下臂 `-V(ct)`<br>输出 `V(out)` |

![无参考下的平衡差分检波，1～3 ms 完整包络与输出](https://ali-oss-yceachan.oss-cn-chengdu.aliyuncs.com/img-bed-typora/balanced-am.png)

第四窗里，两臂检出的包络几乎重合,只有半个载波周期的相位差。相减以后，为什么第五窗的 `V(out)` 仍能看出 AM 包络的轮廓？

- 局部波形 · 两臂交替充电

两臂各自每个载波周期充电一次，彼此错开半个周期。若相邻两次充电的峰值都近似为 $U_m(t)$，上臂刚充到峰值时，下臂已放电 $T_0/2$时间。两臂的电压差正好是这半个周期的放电压降

$$
u_o=U_1-U_2\approx U_m(t)-U_m(t)e^{\frac{-T0/2}{RC}}.
$$

半个周期后轮到下臂充电，差分电压大小近似不变，但uo反向，整体纹波如下图pane5，它在0V上下交替，但峰值与Um正相关。

故而整体仍是一个AM的小幅度包络（如上1-3ms仿真所示），没有实现检波取出输入AM的包络。

具体充放电细节如下：

![无参考下的平衡差分检波，2.000～2.008 ms 的导通电流与纹波](https://ali-oss-yceachan.oss-cn-chengdu.aliyuncs.com/img-bed-typora/balanced-am-pulses.png)

[峰顶导通 · 8 μs](balanced/balanced-am-pulses.plt)　[下降段跟踪 · 100 μs](balanced/balanced-am-tracking.plt)

## 参考偏置2——同相参考载波

现在从中心抽头加一个与上臂同相的参考载波，考察他对于两种检波拓扑的帮助。设半段绕组上加载的 AM 包络为 $A(t)\propto Uam$ ,一般是令$Ur > A $ ,两管阳极相对 `ct` 的电压为

$$
u_1(t)=[U_r+A(t)]\sin\omega_c t,\qquad
u_2(t)=[U_r-A(t)]\sin\omega_c t.
$$

 $U_r-A(t)$ 始终为正。下臂的载波也转为与上臂同相，**两臂的正峰同时到达，峰值却相差 $2A(t)$**。

### 全波检波拓扑

| 原理图 | 工况设置 |
|:---:|:---|
| ![全波检波原理图](https://ali-oss-yceachan.oss-cn-chengdu.aliyuncs.com/img-bed-typora/full-wave-circuit.png) | [full-wave-ref.asc](full-wave/full-wave-ref.asc)<br>参考源 Bref　`Ur=5 Ph=0`<br>AM　465 kHz，载波峰值 4 V<br>调制　1 kHz，50%<br>检波管　1N4148<br>负载　47 kΩ ∥ 1.5 nF<br>电容电压 `-V(ct)`<br>输出 `V(ct)` |

![同相参考下的全波检波，1～3 ms 完整包络与输出](https://ali-oss-yceachan.oss-cn-chengdu.aliyuncs.com/img-bed-typora/full-wave-ref.png)

两臂同时到达正峰,且D1振幅更大时，D1 已把 Ch1 充到接近上臂峰值。下臂的正峰追不上电容电压，D2 截止。原来的全波检波变成了 D1 的半波检波，电容跟随 $U_r+A(t)$。**这个包络交流耦合后可用，但实现的是半波检波而不是全波检波，即每个载波周期只有一个半周正峰来给RC充电。**

<details>
<summary>局部波形 · D2 的截止</summary>

![同相参考下的全波检波，2.000～2.008 ms 的导通电流与纹波](https://ali-oss-yceachan.oss-cn-chengdu.aliyuncs.com/img-bed-typora/full-wave-ref-pulses.png)

[峰顶导通 · 8 μs](full-wave/full-wave-ref-pulses.plt)　[下降段跟踪 · 100 μs](full-wave/full-wave-ref-tracking.plt)

</details>

### 平衡差分检波拓扑

| 原理图 | 工况设置 |
|:---:|:---|
| ![平衡差分检波原理图](https://ali-oss-yceachan.oss-cn-chengdu.aliyuncs.com/img-bed-typora/balanced-circuit.png) | [balanced-ref.asc](balanced/balanced-ref.asc)<br>参考源 Bref　`Ur=5 Ph=0`<br>AM　465 kHz，载波峰值 4 V<br>调制　1 kHz，50%<br>检波管　1N4148<br>每臂　47 kΩ ∥ 1.5 nF<br>上臂 `V(out,ct)`，下臂 `-V(ct)`<br>输出 `V(out)` |

![同相参考下的平衡差分检波，1～3 ms 完整包络与输出](https://ali-oss-yceachan.oss-cn-chengdu.aliyuncs.com/img-bed-typora/balanced-ref.png)

推挽二极管上，D1 ，D2 载频同相，仅有正峰差异。两管在同一半周时刻分别给各自的电容充电。

然而，平衡RC负载，中间是抽头中心，上臂充电的行为，是拉高`out+`到`ct`的压差，下臂下端接地，它的充电行为，是拉高`gnd`到`ct`电压，即降低`ct` 电压。记上臂电压为`V(out,ct)`,下臂为`V(0,ct)`即`-v(ct)`。 二者是相同的充电行为，但体现在上下臂的单端输出时，是反相的。

取差分输出
$$
u_o=V(out,ct)-V(0,ct)\approx[U_r+A(t)]-[U_r-A(t)]=2A(t).
$$

观察包络，可知这个工况跟拓扑下，完成了平衡差分检波。

<details>
<summary>局部波形 · D2 的导通条件</summary>

![同相参考下的平衡差分检波，2.000～2.008 ms 的导通电流与纹波](https://ali-oss-yceachan.oss-cn-chengdu.aliyuncs.com/img-bed-typora/balanced-ref-pulses.png)

[峰顶导通 · 8 μs](balanced/balanced-ref-pulses.plt)　[下降段跟踪 · 100 μs](balanced/balanced-ref-tracking.plt)

</details>

#### 补充工况 · 参考载波小于抽头

| 原理图 | 工况设置 |
|:---:|:---|
| ![平衡差分检波原理图](https://ali-oss-yceachan.oss-cn-chengdu.aliyuncs.com/img-bed-typora/balanced-circuit.png) | [balanced-ref.asc](balanced/balanced-ref.asc)<br>参考源 Bref　改为 `Ur=2 Ph=0`<br>AM　465 kHz，载波峰值 4 V<br>调制　1 kHz，50%<br>检波管　1N4148<br>每臂　47 kΩ ∥ 1.5 nF<br>上臂 `V(out,ct)`，下臂 `-V(ct)`<br>输出 `V(out)` |

按表中参数重新运行，载入 [balanced-ref-crossing.plt](balanced/balanced-ref-crossing.plt)。

$U_r-A(t)$ 经过零点时，下路载波翻转半个周期。单看第二窗的包络只能看到收缩和展开。第三窗用下路射频乘参考载波，正负号区分同相与反相。下路检波电容跟随的是 $|U_r-A(t)|$，因而理想差值变成 $2\min\{A(t),U_r\}$，输出顶部受到限制。

![参考为 2 V 时，下路信号在一个调制周期内两次改变相位，输出顶部被压平。](https://ali-oss-yceachan.oss-cn-chengdu.aliyuncs.com/img-bed-typora/balanced-ref-crossing.png)


## 参考偏置3——反相参考载波

同相参考下，两种接法都能检出音频。要看输出是否随参考相位改变，保持 AM 输入不变，只把参考载波反相。原来在上臂相加的两路信号现在相减，上下臂的峰值随之互换。

### 全波检波拓扑

| 原理图 | 工况设置 |
|:---:|:---|
| ![全波检波原理图](https://ali-oss-yceachan.oss-cn-chengdu.aliyuncs.com/img-bed-typora/full-wave-circuit.png) | [full-wave-ref.asc](full-wave/full-wave-ref.asc)<br>参考源 Bref　改为 `Ur=5 Ph=180`<br>AM　465 kHz，载波峰值 4 V<br>调制　1 kHz，50%<br>检波管　1N4148<br>负载　47 kΩ ∥ 1.5 nF<br>电容电压 `-V(ct)`<br>输出 `V(ct)` |

![反相参考下的全波检波，1～3 ms 完整包络与输出](https://ali-oss-yceachan.oss-cn-chengdu.aliyuncs.com/img-bed-typora/full-wave-ref-rev.png)

下臂的正峰更高，改由 D2 给 Ch1 充电。电容跟随的仍是 $U_r+A(t)$，音频极性不变。

<details>
<summary>局部波形 · 从 D1 换到 D2</summary>

![反相参考下的全波检波，2.000～2.008 ms 的导通电流与纹波](https://ali-oss-yceachan.oss-cn-chengdu.aliyuncs.com/img-bed-typora/full-wave-ref-rev-pulses.png)

[峰顶导通 · 8 μs](full-wave/full-wave-ref-pulses.plt)　[下降段跟踪 · 100 μs](full-wave/full-wave-ref-tracking.plt)

</details>

### 平衡差分检波拓扑

| 原理图 | 工况设置 |
|:---:|:---|
| ![平衡差分检波原理图](https://ali-oss-yceachan.oss-cn-chengdu.aliyuncs.com/img-bed-typora/balanced-circuit.png) | [balanced-ref.asc](balanced/balanced-ref.asc)<br>参考源 Bref　改为 `Ur=5 Ph=180`<br>AM　465 kHz，载波峰值 4 V<br>调制　1 kHz，50%<br>检波管　1N4148<br>每臂　47 kΩ ∥ 1.5 nF<br>上臂 `V(out,ct)`，下臂 `-V(ct)`<br>输出 `V(out)` |

![反相参考下的平衡差分检波，1～3 ms 完整包络与输出](https://ali-oss-yceachan.oss-cn-chengdu.aliyuncs.com/img-bed-typora/balanced-ref-rev.png)

Ch1 和 Ch2 的电压互换，取差的方向不变。于是 $u_o\approx[U_r-A(t)]-[U_r+A(t)]=-2A(t)$，音频随调制包络反相。

<details>
<summary>局部波形 · 两臂检波电压互换</summary>

![反相参考下的平衡差分检波，2.000～2.008 ms 的导通电流与纹波](https://ali-oss-yceachan.oss-cn-chengdu.aliyuncs.com/img-bed-typora/balanced-ref-rev-pulses.png)

[峰顶导通 · 8 μs](balanced/balanced-ref-rev-pulses.plt)　[下降段跟踪 · 100 μs](balanced/balanced-ref-rev-tracking.plt)

</details>

## 题 6.5 · 检波结果对照

| 参考载波 | 题设要求 | 全波检波拓扑 | <u>平衡差分检波拓扑</u> |
|---|---|---|---|
| 无 | 包络检波 | **能**。D1、D2 交替导通，实现全波包络检波 | **不能**。两臂各自做半波包络检波，音频在差分端抵消 |
| 同相（0°） | 同步检波 | **不能**。仅 D1 导通，靠半波包络检波恢复音频 | **能**。平衡差分同步检波，输出音频与调制信号同相 |
| 反相（180°） | 同步检波 | **不能**。改由 D2 做半波包络检波，音频极性不变 | **能**。平衡差分同步检波，输出音频与调制信号反相 |

## 包络检波失真

### 惰性失真

包络下降时，电容靠 $R$ 放电。如果电容电压下降得比包络慢，接下来几个载波的正峰就追不上电容电压。二极管连续截止，输出沿电容自身的放电曲线下滑，直到输入重新追上它。

教材 P135 图 6.4.3 中的 $t_1$ 到 $t_2$ 就是这段脱离包络的时间。调制度越大、调制频率越高，下降段对放电速度的要求越高，允许的 $RC$ 越小。

### 底部切割失真

检波器接入后级后，隔直电容 $C_c$ 隔开了直流，后级输入电阻 $R_L$ 却仍然参与音频负载。检波器的直流负载为 $R$，音频负载约为 $R\parallel R_L$。

![检波器与经隔直电容接入的后级。C 是检波电容，Cc 是级间耦合电容。](https://ali-oss-yceachan.oss-cn-chengdu.aliyuncs.com/img-bed-typora/loads.png)

教材 P136 图 6.4.4 中，耦合电容 $C_c$ 足够大，其两端电压在一个调制周期内近似保持为检波输出的直流分量。包络降到谷底、二极管截止时，$C_c$ 仍通过 $R$ 和 $R_L$ 分压，在检波端维持一个电压下限。输入峰值低于这个下限的部分被切掉，后级得到的音频负半周出现平底。

前一种失真取决于包络**降得多快**，后一种取决于谷底**降得多低**。提高后级输入电阻可以降低这个分压下限。
