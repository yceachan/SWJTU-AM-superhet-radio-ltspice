[Transient Analysis]
{
   Npanes: 2
   {
      traces: 1 {3,0,"V(n)"}
      X: ('m',0,0,0.0002,0.002)
      Y[0]: (' ',0,0,1,5)
      Y[1]: (' ',0,0,1,10)
      Log: 0 0 0
      GridStyle: 1
   },
   {
      traces: 1 {4,0,"V(p,n)"}
      X: ('m',0,0,0.0002,0.002)
      Y[0]: (' ',0,-5,1,5)
      Y[1]: (' ',0,0,1,10)
      Log: 0 0 0
      GridStyle: 1
   }
}

