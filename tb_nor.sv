`timescale 1ns/1fs

module tb;
  bit tick;
  real a, b, y, x;                 // x = node between the series PMOS
  real ina, inb, in, itop, ibot;
  real vdd = 1.8, gnd = 0.0;

  always #0.0005 tick = ~tick;     // DT = 1 ps

  pmos_rnm pa (tick, a, x, vdd, itop);   // PMOS in series
  pmos_rnm pb (tick, b, y, x, ibot);
  nmos_rnm na (tick, a, y, gnd, ina);    // NMOS in parallel
  nmos_rnm nb (tick, b, y, gnd, inb);

  assign in = ina + inb;

  node_cap              cy (tick, ibot, in, y);
  node_cap #(.C(2e-15)) cx (tick, itop, ibot, x);

  task check(input real va, vb);
    a = va; b = vb;
    repeat (500) @(posedge tick);
    @(negedge tick); #0.0001;
    $display("A=%.1f B=%.1f  Y=%.3f V", va, vb, y);
  endtask

  initial begin
    check(0.0, 0.0);
    check(0.0, 1.8);
    check(1.8, 0.0);
    check(1.8, 1.8);
    check(0.0, 0.0);
    $finish;
  end
endmodule
