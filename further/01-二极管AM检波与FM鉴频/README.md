# 7.14　中心抽头回路的 FM 鉴频与 AM 检波

## FM频偏 → AM包络的LC回路转换机制。

> 利用LC回路的频响曲线，加载在FM瞬时频率中的调制信息，被映射到LC回路的幅频响应，从而实现了FM频偏到AM包络的转换。

原理图:

![image-20261229203723361](https://ali-oss-yceachan.oss-cn-chengdu.aliyuncs.com/img-bed-typora/image-20261229203723361.png)

时序:

![上升斜坡的频幅转换示意。上排等幅 FM 波，中排瞬时频偏，下排保留频率变化的次级射频波，黄色曲线为正包络。](https://ali-oss-yceachan.oss-cn-chengdu.aliyuncs.com/img-bed-typora/7-14-fm-to-am.svg)

## (a) 双失谐 FM 鉴频

![图 (a) 上下回路分别调在载频两侧，中心抽头 ct 接两只检波电容的公共端。](https://ali-oss-yceachan.oss-cn-chengdu.aliyuncs.com/img-bed-typora/a-FM-circuit.svg)

上下回路分调在载频两侧。两只二极管分别给两只电容充电，从地到 `ct` 电位下降 $U_2$，再到 `out` 上升 $U_1$。因此 $u_o=U_1-U_2$。

![双失谐 FM 鉴频的时域波形。两路绕组、检波电容及差分输出沿同一时间轴对齐。](https://ali-oss-yceachan.oss-cn-chengdu.aliyuncs.com/img-bed-typora/a-FM.png)

- 波形阐述：

  | index     | LTspice 波形          | 测量含义                                       |
  | --------- | --------------------- | ---------------------------------------------- |
  | 1　输入   | `V(rf)`               | 初级等幅 FM                                    |
  | 2　频偏   | `V(df_in_kHz)`        | 相对载频的瞬时频偏                             |
  | 3　上绕组 | `V(s1,ct)`            | 上路射频，与频偏同相                           |
  | 4　下绕组 | `V(s2,ct)`            | 下路射频，与频偏反向                           |
  | 5　检波   | `V(out,ct)`、`-V(ct)` | D1、D2 分别对AM包络检出的电容电压 $U_1$、$U_2$ |
  | 6　输出   | `V(out)`              | 差分输出                                       |

- 双失谐的两路包络与差分鉴频特性：

  ![图 (a) 上窗两路射频包络反向变化。下窗是同一频偏下的实际检波电压差。](https://ali-oss-yceachan.oss-cn-chengdu.aliyuncs.com/img-bed-typora/a-FM-envelope.png)


## (b) 单斜率 FM 鉴频

![图 (b) 的中心抽头 out 接共同负载。两个回路调在载频上方，两只二极管的阴极都接地。](https://ali-oss-yceachan.oss-cn-chengdu.aliyuncs.com/img-bed-typora/b-FM-circuit.svg)

两个槽路都调到 475 kHz，摆频范围落在同一条上升斜坡上。两段绕组的射频电压反相，包络重合。D1 和 D2 轮流给同一只 Ch1 充电，接地极板为正，抽头为负。

![单斜率 FM 鉴频的时域波形。等幅输入、输入频偏、绕组射频与检波输出。](https://ali-oss-yceachan.oss-cn-chengdu.aliyuncs.com/img-bed-typora/b-FM.png)

- 波形阐述：

  | Index       | LTspice 波形   | 测量含义                               |
  | ----------- | -------------- | -------------------------------------- |
  | 1　输入     | `V(rf)`        | 初级等幅 FM                            |
  | 2　频偏     | `V(df_in_kHz)` | 相对载频的瞬时频偏                     |
  | 3　绕组     | `V(s1,out)`    | 上端对抽头的射频电压，两路包络同步起伏 |
  | 4　检波输出 | `V(out)`       | 抽头对地电压 $u_o=-U_C$，含直流分量    |

- 单斜率的包络基准与输出极性
  
  ![图 (b) 两路包络沿同一条绿线变化。负频偏时包络低于基准，正频偏时高于基准。](https://ali-oss-yceachan.oss-cn-chengdu.aliyuncs.com/img-bed-typora/b-FM-envelope.png)


## (b) 全波 AM 检波

![图 (b) AM 检波原理图。两回路调到载频，检波器接线与单斜率鉴频相同](https://ali-oss-yceachan.oss-cn-chengdu.aliyuncs.com/img-bed-typora/b-AM-circuit.svg)

AM 输入本身已有起伏的包络。两路都调到载频 465 kHz，直接从输入包络跟到检波电容。

![全波 AM 检波时域波形。调幅波、绕组射频电压和电容正向电压](https://ali-oss-yceachan.oss-cn-chengdu.aliyuncs.com/img-bed-typora/b-AM.png)

- 波形阐述：

  | Index       | LTspice 波形 | 测量含义                                     |
  | ----------- | ------------ | -------------------------------------------- |
  | 1　输入     | `V(rf)`      | 初级调幅波，色带上边界就是输入正包络         |
  | 2　绕组     | `V(s1,out)`  | 上端对抽头的射频电压，正峰值跟随输入包络     |
  | 3　检波输出 | `-V(out)`    | Ch1 的正向电压 $U_C$，取反后便于和正包络对照 |
