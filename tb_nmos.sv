`timescale 1ns/1fs

module tb;
  bit tick;
  real vg, vd, vs = 0.0, id;

  always #0.5 tick = ~tick;

  nmos_rnm dut (tick, vg, vd, vs, id);

  task check(input real g, d);
    vg = g; vd = d;
    @(negedge tick);
    $display("vg=%.2f vd=%.2f id=%.2f uA", g, d, id*1e6);
  endtask

  initial begin
    check(0.30, 1.80);
    check(1.45, 0.50);
    check(1.45, 1.80);
    $finish;
  end
endmodule
