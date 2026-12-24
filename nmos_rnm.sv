`timescale 1ns/1fs

module nmos_rnm #(parameter real VTH=0.415, BETA=562.6e-6)
  (input bit tick, input real vg, vd, vs, output real id);
  real vov, vds;
  always @(posedge tick) begin
    vov = vg - vs - VTH;
    vds = vd - vs;
    if (vov <= 0 || vds <= 0) id = 0;
    else if (vds < vov)       id = BETA*(vov*vds - 0.5*vds*vds);
    else                      id = 0.5*BETA*vov*vov;
  end
endmodule
