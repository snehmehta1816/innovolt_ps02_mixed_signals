`timescale 1ns/1fs

module tb;
  bit tick;
  real vin = 0.0, vout, ip, in, vdd = 1.8, gnd = 0.0;

  always #0.0005 tick = ~tick;   // one period = 1 ps = DT

  pmos_rnm p (tick, vin, vout, vdd, ip);
  nmos_rnm n (tick, vin, vout, gnd, in);
  node_cap c (tick, ip, in, vout);

  initial begin
    for (int i = 0; i <= 800; i++) begin
      @(posedge tick);
      if (i == 400) vin = 1.8;
      if (i % 40 == 0)
        $display("t=%0d ps  vin=%.2f  vout=%.3f", i, vin, vout);
    end
    $finish;
  end
endmodule
