`timescale 1ns/1fs

module doubler (input bit tick, input real a, output real y);
  always @(posedge tick) y = 2.0 * a;
endmodule

module tb;
  bit tick;
  real a = 0.9, y;

  always #0.5 tick = ~tick;

  doubler d (tick, a, y);

  initial begin
    #3;
    $display("a = %.3f, y = %.3f", a, y);
    $finish;
  end
endmodule
