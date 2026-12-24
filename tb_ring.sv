`timescale 1ns/1fs

module tb;
  bit tick;
  real v1, v2, v3;
  real ip1, in1, ip2, in2, ip3, in3;
  real vdd = 1.8, gnd = 0.0;

  always #0.0005 tick = ~tick;   // one period = 1 ps = DT

  // stage 1: input v3, output v1
  pmos_rnm p1 (tick, v3, v1, vdd, ip1);
  nmos_rnm n1 (tick, v3, v1, gnd, in1);
  node_cap #(.V0(0.0)) c1 (tick, ip1, in1, v1);

  // stage 2: input v1, output v2
  pmos_rnm p2 (tick, v1, v2, vdd, ip2);
  nmos_rnm n2 (tick, v1, v2, gnd, in2);
  node_cap #(.V0(1.8)) c2 (tick, ip2, in2, v2);

  // stage 3: input v2, output v3
  pmos_rnm p3 (tick, v2, v3, vdd, ip3);
  nmos_rnm n3 (tick, v2, v3, gnd, in3);
  node_cap #(.V0(0.0)) c3 (tick, ip3, in3, v3);

  int f, edges;
  real prev, t_first, t_last;

  initial begin
    f = $fopen("ring.csv", "w");
    $fdisplay(f, "time_ns,v1,v2,v3");
    for (int i = 0; i < 2000; i++) begin
      @(posedge tick);
      $fdisplay(f, "%f,%f,%f,%f", $realtime, v1, v2, v3);
      if (i > 500 && prev < 0.9 && v1 >= 0.9) begin   // rising edge of v1
        if (edges == 0) t_first = $realtime;
        t_last = $realtime;
        edges++;
      end
      prev = v1;
    end
    $fclose(f);
    if (edges > 1)
      $display("rising edges=%0d  period=%.1f ps  freq=%.2f GHz", edges,
               (t_last-t_first)*1000.0/(edges-1), (edges-1)/(t_last-t_first));
    else
      $display("NO OSCILLATION");
    $finish;
  end
endmodule
