* Clapp design: 3 V, direct 1 kohm, 500 mVpp, 1.006 MHz
.param Ftarget=1.006Meg
.param C1=33n C2=33n C3=3.3n
.param Rc=100 Re=16.6925420144
.param Rb1=2000 Rb2=1000 Cbase=100n
.param Lv=9.93428614279e-06 RL=1k
* Reference loss model: Q measured at Ftarget; ESR applies to C1/C2/C3.
.param QL=20 Cesr=0.1
.param R_L=2*pi*Ftarget*Lv/QL
