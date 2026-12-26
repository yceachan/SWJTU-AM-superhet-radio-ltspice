[Transient Analysis]
{
   Npanes: 3
   {
      traces: 1 {3,0,"V(out)"}
      X: ('m',0,0,0.0005,0.005)
      Y[0]: (' ',0,-3,1,3)
      Y[1]: (' ',0,0,1,10)
      Log: 0 0 0
      GridStyle: 1
   },
   {
      traces: 1 {4,0,"V(env)"}
      X: ('m',0,0,0.0005,0.005)
      Y[0]: (' ',0,0,2,8)
      Y[1]: (' ',0,0,1,10)
      Log: 0 0 0
      GridStyle: 1
   },
   {
      traces: 1 {5,0,"V(am_in)"}
      X: ('m',0,0,0.0005,0.005)
      Y[0]: (' ',0,-8,4,8)
      Y[1]: (' ',0,0,1,10)
      Log: 0 0 0
      GridStyle: 1
   }
}
