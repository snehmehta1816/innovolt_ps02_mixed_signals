`timescale 1ns/1fs

module tb;
  parameter int N = 5;
  parameter real VCTRL = 1.2;

  bit tick;
  real v[N], p[N], q[N];                        // stage output, upper and lower internal nodes
  real ibp[N], ip[N], in[N], ibn[N];
  real vdd = 1.8, gnd = 0.0;
  real vbn = VCTRL, vbp = 1.8 - VCTRL;          // ideal complementary bias

  always #0.0005 tick = ~tick;                  // DT = 1 ps

  for (genvar i = 0; i < N; i++) begin : st
    pmos_rnm bp (tick, vbp, p[i], vdd, ibp[i]); // starving PMOS
    pmos_rnm mp (tick, v[(i+N-1)%N], v[i], p[i], ip[i]);
    nmos_rnm mn (tick, v[(i+N-1)%N], v[i], q[i], in[i]);
    nmos_rnm bn (tick, vbn, q[i], gnd, ibn[i]); // starving NMOS

    node_cap #(.C(2e-15), .V0(1.8)) cp (tick, ibp[i], ip[i], p[i]);
    node_cap #(.C(2e-15), .V0(0.0)) cq (tick, in[i], ibn[i], q[i]);
    node_cap #(.V0(i % 2 == 1 ? 1.8 : 0.0)) co (tick, ip[i], in[i], v[i]);
  end

  int edges = 0;
  real prev = 0.0, t_first = 0.0, t_last = 0.0;

  initial begin
    for (int s = 0; s < 40000; s++) begin       // 40 ns
      @(posedge tick);
      if ($realtime > 5.0 && prev < 0.9 && v[0] >= 0.9) begin
        if (edges == 0) t_first = $realtime;
        t_last = $realtime;
        edges++;
      end
      prev = v[0];
    end
    if (edges > 1)
      $display("VCTRL=%.2f V  freq=%.3f GHz", VCTRL, (edges-1)/(t_last-t_first));
    else
      $display("VCTRL=%.2f V  NO OSCILLATION", VCTRL);
    $finish;
  end
endmodule
