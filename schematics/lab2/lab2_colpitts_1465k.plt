[Transient Analysis]
{
   Npanes: 2
   {
      traces: 1 {3,0,"V(vout)"}
      X: ('u',0,0.00098,2e-06,0.001)
      Y[0]: (' ',0,-1.5,0.5,1.5)
      Y[1]: (' ',0,0,1,10)
      Log: 0 0 0
      GridStyle: 1
   },
   {
      traces: 1 {4,0,"V(vout)"}
      X: ('m',0,0,0.0001,0.001)
      Y[0]: (' ',0,-1.5,0.5,1.5)
      Y[1]: (' ',0,0,1,10)
      Log: 0 0 0
      GridStyle: 1
   }
}
