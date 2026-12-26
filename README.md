# AM-superhet-radio

## BG

《SWJTU-通信电路》的实验课程，会深入应用BJT管，搭建AM超外差架构的面包板电路。然而，理论课程缺乏对超外差的细致讲解；实验室电路与测量条件比较差（面包板高插入损耗；色环电感与陶瓷电容Q值和标准型较差；示波器只有BNC 1x 转鳄鱼夹的高耦合电容探头）。

故而，在此开源一套基于LTSPICE的电路方案，每份电路都是实物调试过的，并附带电路原理与调试的应用笔记分享。

- Why LTspice ？
  - ADI出品，开源免费，wine友好，随安装分发MCP，对SPICE仿真有很好的底层认知，方便进阶PCB设计与Cadence集成电路的仿真。

- It includes ：

  - 电路方案，设计抉择，储备理论，LTspice basic use , 调试经验

- it excludes :

  - course report,or any others leads to Academic Integrity.

## Academic

Welcome studying under guidance of Agents,refuse using agent one shot to completely copy this project.

## Sharpen View

> if u fell strange or confused with these , see [Schematic](##Schematic) first.

[todo] link with notes.

- lab1 DDS 串大电阻，近恒流源激励LC回路，整定调谐
- lab1   面包板插入损耗对LC回路的影响，通过有损仿真来验证电路调试方向的方法论
- lab2 ADI ，Claap电路，负阻分析理论与BJT偏置选参，补偿调谐方法。
- lab 2/4/5 射随器、22pf电容弱耦合等方案的阻抗变换与负载隔离；
- lab4 10nf电容射级偏置，1M Hz虚拟地，1k Hz 信号低通的集电极调制信号
- lab5 OTL 甲乙类低失真功放设计。

## Schematic

### Lab1

[<design file>](<1.asc>)

[design notes] ()

![schematic1]("schematic1")

....

to lab4

## Lab5

系统级联，前后级输入输出电阻与寄生电容互相耦合，是一个复杂的电路工程问题。本项目给出射随器解耦，22pf弱耦合，与OTL甲乙类功放等视野拓展，不附带完整仿真工程。

## courses theory

[todo]

- 射级负反馈的小放增益分析
- BJT的尖峰脉冲电流序列与非线性性质
- BJT 的过压驱动与集电极调制性质
- BJT的时变跨导与混频原理



