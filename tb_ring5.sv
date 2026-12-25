`timescale 1ns/1fs

module tb;
  bit tick;
  real v1, v2, v3, v4, v5;
  real ip1, in1, ip2, in2, ip3, in3, ip4, in4, ip5, in5;
  real vdd = 1.8, gnd = 0.0;

  always #0.0005 tick = ~tick;   // DT = 1 ps

  pmos_rnm p1 (tick, v5, v1, vdd, ip1);
  nmos_rnm n1 (tick, v5, v1, gnd, in1);
  node_cap #(.V0(0.0)) c1 (tick, ip1, in1, v1);

  pmos_rnm p2 (tick, v1, v2, vdd, ip2);
  nmos_rnm n2 (tick, v1, v2, gnd, in2);
  node_cap #(.V0(1.8)) c2 (tick, ip2, in2, v2);

  pmos_rnm p3 (tick, v2, v3, vdd, ip3);
  nmos_rnm n3 (tick, v2, v3, gnd, in3);
  node_cap #(.V0(0.0)) c3 (tick, ip3, in3, v3);

  pmos_rnm p4 (tick, v3, v4, vdd, ip4);
  nmos_rnm n4 (tick, v3, v4, gnd, in4);
  node_cap #(.V0(1.8)) c4 (tick, ip4, in4, v4);

  pmos_rnm p5 (tick, v4, v5, vdd, ip5);
  nmos_rnm n5 (tick, v4, v5, gnd, in5);
  node_cap #(.V0(0.0)) c5 (tick, ip5, in5, v5);

  int edges = 0;
  real prev = 0.0, t_first = 0.0, t_last = 0.0;

  initial begin
    for (int i = 0; i < 4000; i++) begin
      @(posedge tick);
      if ($realtime > 1.0 && prev < 0.9 && v1 >= 0.9) begin
        if (edges == 0) t_first = $realtime;
        t_last = $realtime;
        edges++;
      end
      prev = v1;
    end
    if (edges > 1)
      $display("RNM 5-stage period=%.1f ps", (t_last-t_first)*1000.0/(edges-1));
    else
      $display("NO OSCILLATION");
    $finish;
  end
endmodule
