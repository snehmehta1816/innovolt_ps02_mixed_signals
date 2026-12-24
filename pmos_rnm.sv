`timescale 1ns/1fs

module pmos_rnm #(parameter real VTH=0.493, BETA=495.8e-6)
  (input bit tick, input real vg, vd, vs, output real id);
  real vov, vsd;
  always @(posedge tick) begin
    vov = vs - vg - VTH;
    vsd = vs - vd;
    if (vov <= 0 || vsd <= 0) id = 0;
    else if (vsd < vov)       id = BETA*(vov*vsd - 0.5*vsd*vsd);
    else                      id = 0.5*BETA*vov*vov;
  end
endmodule
