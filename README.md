# AM-superhet-radio

## BG

《SWJTU-通信电路》的实验课程，会深入应用 BJT 管，搭建 AM 超外差架构的面包板电路。然而，理论课程缺乏对超外差的细致讲解；实验室电路与测量条件比较差（面包板高插入损耗；色环电感与陶瓷电容 Q 值和标准性较差；示波器只有 BNC 1x 转鳄鱼夹的高耦合电容探头）。

故而，在此开源一套基于 LTspice 的电路方案，每份电路都是实物调试过的，并附带电路原理与调试的应用笔记分享。

| Lab | 实验内容 | 实验讲义 (`docs/`) | 方案与笔记 |
| :--- | :--- | :--- | :--- |
| Lab 1 | 高频小信号单调谐放大器（有损槽路建模与 LC 调谐） | [实验一.pdf](./docs/实验一.pdf) | [跳转 Lab1](#lab1) |
| Lab 2 | 高频 Clapp 振荡器（负导纳分析、偏置选参与补偿调谐） | [实验二 振荡电路设计与实验.docx](./docs/实验二%20振荡电路设计与实验.docx) | [跳转 Lab2](#lab2) |
| Lab 3 | 465 kHz 单管 BJT 混频器（变频、选频解耦与地弹排障） | [实验三及实验报告要求.docx](./docs/实验三及实验报告要求.docx) | [跳转 Lab3](#lab3) |
| Lab 4 | 1065 kHz 集电极调幅与 465 kHz 二极管包络检波 | [实验四.pdf](./docs/实验四.pdf) | [跳转 Lab4](#lab4) |
| Lab 5 | AM 超外差接收机系统级联（级间解耦与 OTL 功放拓展） | [第五个实验要求.docx](./docs/第五个实验要求.docx) | [跳转 Lab5](#lab5) |

- Why LTspice ?
  - ADI 出品，开源免费，Wine 友好，随安装分发 MCP，对 SPICE 仿真有很好的底层认知，方便进阶 PCB 设计与 Cadence 集成电路的仿真。

- It includes :
  - 电路方案，设计抉择，储备理论，[LTspice basic use](./notes/sharpen-view/08-ltspice-basic-use.md)，调试经验

- It excludes :
  - course report, or any others leads to Academic Integrity.

## Academic

Welcome studying under guidance of Agents, refuse using agent one shot to completely copy this project.

## Sharpen View

> if u feel strange or confused with these, see [Schematic](#schematic) first.

- **lab1** [DDS 串大电阻，近恒流源激励 LC 回路，整定调谐](./notes/sharpen-view/01-dds-constant-current-lc-tuning.md)
- **lab1** [面包板插入损耗对 LC 回路的影响，通过有损仿真来验证电路调试方向的方法论](./notes/sharpen-view/02-breadboard-loss-and-lossy-sim-methodology.md)
- **lab2** [ADI，Clapp 电路，负阻分析理论与 BJT 偏置选参，补偿调谐方法](./notes/sharpen-view/03-clapp-negative-resistance-and-bias-tuning.md)
- **lab3** [465 kHz 单管混频器的变频、选频解耦与面包板地弹排障](./notes/sharpen-view/07-single-bjt-465k-mixer-debug.md)
- **lab 2/4/5** [射随器、22 pF 电容弱耦合等方案的阻抗变换与负载隔离](./notes/sharpen-view/04-impedance-transformation-and-stage-isolation.md)
- **lab4** [10 nF 电容射极偏置，1 MHz 虚拟地，1 kHz 信号低通的集电极调制信号](./notes/sharpen-view/05-dual-frequency-bypass-collector-modulation.md)
- **lab5** [OTL 甲乙类低失真功放设计](./notes/sharpen-view/06-otl-class-ab-low-distortion-amp.md)
- **LTspice** [LTspice 高频通信电路仿真与定量测量工作流](./notes/sharpen-view/08-ltspice-basic-use.md)

## Schematic

### Lab1

- Design files: [lab1_board_lossy_amp.asc](./schematics/lab1/lab1_board_lossy_amp.asc) (面包板有损上板版) | [lab1_ideal_amp.asc](./schematics/lab1/lab1_ideal_amp.asc) (理想原型版)
- Design notes: [面包板插入损耗与有损仿真方法论](./notes/sharpen-view/02-breadboard-loss-and-lossy-sim-methodology.md) | [基于 DDS 近恒流激励的 LC 整定调谐](./notes/sharpen-view/01-dds-constant-current-lc-tuning.md)

![Lab1 高频小信号单调谐放大电路原理图](./assets/schematics/lab1_board_schematic.png)

### Lab2

- Design files: [lab2_clapp_closed_loop.asc](./schematics/lab2/lab2_clapp_closed_loop.asc) (电阻供电闭环) | [lab2_clapp_open_loop.asc](./schematics/lab2/lab2_clapp_open_loop.asc) (开环增益) | [lab2_clapp_choke.asc](./schematics/lab2/lab2_clapp_choke.asc) (高频扼流圈供电) | [neg_admittance/](./schematics/lab2/neg_admittance/) (ADI 单端口负导纳测试与两组选值对照)
- Design notes: [Clapp 负导纳分析、偏置选参与补偿调谐](./notes/sharpen-view/03-clapp-negative-resistance-and-bias-tuning.md)

![Lab2 电阻供电 Clapp 高频振荡电路原理图](./assets/schematics/lab2_clapp_schematic.png)

### Lab3

- Design files: [lab3_mixer_465k_100u.asc](./schematics/lab3/lab3_mixer_465k_100u.asc) (标称 100 μH 高特性阻抗固定槽路 465 kHz 单管混频)
- Design notes: [465 kHz 单管混频器的变频、选频与面包板排障](./notes/sharpen-view/07-single-bjt-465k-mixer-debug.md)

![Lab3 465 kHz 单管 BJT 混频器原理图](./assets/schematics/lab3_mixer_schematic.png)

### Lab4

- Design files: [lab4_am50_1065k.asc](./schematics/lab4/modulator/lab4_am50_1065k.asc) (AM 50% 调幅) | [lab4_am80_1065k.asc](./schematics/lab4/modulator/lab4_am80_1065k.asc) (AM 80% 调幅) | [lab4_demod_465k.asc](./schematics/lab4/demodulator/lab4_demod_465k.asc) (465 kHz 包络检波)
- Design notes: [10 nF 双频段旁路与射随缓冲集电极调幅/检波设计](./notes/sharpen-view/05-dual-frequency-bypass-collector-modulation.md)

![Lab4 1065 kHz 射随缓冲高电平集电极调幅原理图](./assets/schematics/lab4_mod_schematic.png)

![Lab4 465 kHz 二极管峰值包络检波原理图](./assets/schematics/lab4_demod_schematic.png)

### Lab5

系统级联，前后级输入输出电阻与寄生电容互相耦合，是一个复杂的电路工程问题。本项目给出射随器解耦，22 pF 弱耦合，与 OTL 甲乙类功放等视野拓展，不附带完整仿真工程。

- 级间阻抗变换与解耦思路：[射随器、22 pF 弱电容耦合与负载隔离对照](./notes/sharpen-view/04-impedance-transformation-and-stage-isolation.md)
- 低频功率输出级设计：[3 V 单电源 OTL 甲乙类低失真功放设计](./notes/sharpen-view/06-otl-class-ab-low-distortion-amp.md)

## courses theory

- [射极负反馈的小放增益分析](./notes/theory/01-emitter-degeneration-rf-amp-gain.md)
- [BJT 的尖峰脉冲电流序列与非线性性质](./notes/theory/02-bjt-current-pulses-and-nonlinearity.md)
- [BJT 的过压驱动与集电极调制性质](./notes/theory/03-overdriven-bjt-collector-modulation.md)
- [BJT 的时变跨导与混频原理](./notes/theory/04-bjt-time-varying-gm-and-mixing.md)

## License

本项目采用 [MIT License](./LICENSE) 开源。
