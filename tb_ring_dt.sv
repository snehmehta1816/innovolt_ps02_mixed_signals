`timescale 1ns/1fs

module tb;
  parameter real DT = 1e-12;          // seconds
  localparam real HALF_NS = DT*1e9/2; // half-period in ns

  bit tick;
  real v1, v2, v3;
  real ip1, in1, ip2, in2, ip3, in3;
  real vdd = 1.8, gnd = 0.0;

  always #(HALF_NS) tick = ~tick;

  pmos_rnm p1 (tick, v3, v1, vdd, ip1);
  nmos_rnm n1 (tick, v3, v1, gnd, in1);
  node_cap #(.C(10.5e-15), .DT(DT), .V0(0.0)) c1 (tick, ip1, in1, v1);

  pmos_rnm p2 (tick, v1, v2, vdd, ip2);
  nmos_rnm n2 (tick, v1, v2, gnd, in2);
  node_cap #(.C(10.5e-15), .DT(DT), .V0(1.8)) c2 (tick, ip2, in2, v2);

  pmos_rnm p3 (tick, v2, v3, vdd, ip3);
  nmos_rnm n3 (tick, v2, v3, gnd, in3);
  node_cap #(.C(10.5e-15), .DT(DT), .V0(0.0)) c3 (tick, ip3, in3, v3);

  int steps = int'(2e-9 / DT);
  int edges = 0;
  real prev = 0.0, t_first = 0.0, t_last = 0.0;

  initial begin
    for (int i = 0; i < steps; i++) begin
      @(posedge tick);
      if ($realtime > 0.5 && prev < 0.9 && v1 >= 0.9) begin
        if (edges == 0) t_first = $realtime;
        t_last = $realtime;
        edges++;
      end
      prev = v1;
    end
    if (edges > 1)
      $display("DT=%.1f ps | events=%0d | period=%.2f ps | freq=%.2f GHz",
               DT*1e12, steps, (t_last-t_first)*1000.0/(edges-1), (edges-1)/(t_last-t_first));
    else
      $display("DT=%.1f ps | events=%0d | NO OSCILLATION", DT*1e12, steps);
    $finish;
  end
endmodule
