`timescale 1ns/1fs

module node_cap_var #(parameter real C=10.5e-15, V0=0.0, VDD=1.8)
  (input bit tick, input real dt, ip, in, output real v);
  initial v = V0;
  always @(negedge tick) begin
    v = v + (ip - in)*dt/C;
    if (v < 0)   v = 0;
    if (v > VDD) v = VDD;
  end
endmodule
