`timescale 1ns/1fs

module nmos #(parameter real VTH=0.45, BETA=200e-6)
  (input bit tick, input real vg, vd, vs, output real id);
  real vov, vds;
  always @(posedge tick) begin
    vov = vg - vs - VTH;
    vds = vd - vs;
    if (vov <= 0 || vds <= 0) id = 0;                             // cutoff / no reverse current
    else if (vds < vov)       id = BETA*(vov*vds - 0.5*vds*vds);  // linear
    else                      id = 0.5*BETA*vov*vov;              // saturation
  end
endmodule
