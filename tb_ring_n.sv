`timescale 1ns/1fs

module tb;
  parameter int N = 5;
  parameter real DT = 1e-12;
  parameter real SIM_NS = 20.0;
  localparam real HALF_NS = DT * 1e9 / 2.0;

  bit tick;
  real v[N], ip[N], in[N];
  real vdd = 1.8, gnd = 0.0;

  always #(HALF_NS) tick = ~tick;

  genvar i;
  generate
    for (i = 0; i < N; i++) begin : st
      pmos_rnm p (tick, v[(i+N-1)%N], v[i], vdd, ip[i]);
      nmos_rnm n (tick, v[(i+N-1)%N], v[i], gnd, in[i]);
      node_cap #(.C(10.5e-15), .DT(DT), .V0(i % 2 == 1 ? 1.8 : 0.0)) c (tick, ip[i], in[i], v[i]);
    end
  endgenerate

  int steps = int'(SIM_NS * 1e-9 / DT);
  int edges = 0;
  real prev = 0.0, t_first = 0.0, t_last = 0.0;

  initial begin
    for (int s = 0; s < steps; s++) begin
      @(posedge tick);
      if ($realtime > 1.0 && prev < 0.9 && v[0] >= 0.9) begin
        if (edges == 0) t_first = $realtime;
        t_last = $realtime;
        edges++;
      end
      prev = v[0];
    end
    if (edges > 1)
      $display("N=%0d | events=%0d | period=%.2f ps | freq=%.3f GHz",
               N, steps * N, (t_last - t_first) * 1000.0 / (edges - 1), (edges - 1) / (t_last - t_first));
    else
      $display("N=%0d | events=%0d | edges=%0d (increase SIM_NS)", N, steps * N, edges);
    $finish;
  end
endmodule
