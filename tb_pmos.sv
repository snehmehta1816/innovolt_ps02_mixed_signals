`timescale 1ns/1fs

module tb;
  bit tick;
  real vg, vd, vs = 1.8, id;

  always #0.5 tick = ~tick;

  pmos_rnm dut (tick, vg, vd, vs, id);

  task check(input real g, d);
    vg = g; vd = d;
    @(negedge tick);
    $display("vg=%.2f vd=%.2f id=%.2f uA", g, d, id*1e6);
  endtask

  initial begin
    check(1.50, 0.00);
    check(0.35, 1.30);
    check(0.35, 0.00);
    $finish;
  end
endmodule
