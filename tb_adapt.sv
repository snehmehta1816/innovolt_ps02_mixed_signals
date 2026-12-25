`timescale 1ns/1fs

module tb;
  parameter bit ADAPT = 1;
  parameter real DVMAX = 0.02;                 // target volts per step
  localparam real C = 10.5e-15, DTMIN = 0.5e-12, DTMAX = 5e-12;

  bit tick;
  real vin = 0.0, vout, ip, in, dt = 1e-12;
  real vdd = 1.8, gnd = 0.0;

  pmos_rnm p (tick, vin, vout, vdd, ip);
  nmos_rnm n (tick, vin, vout, gnd, in);
  node_cap_var c (tick, dt, ip, in, vout);

  int steps = 0, crossings = 0;
  real prev = 0.0, t_prev = 0.0, t_edge = 0.0, delay_sum = 0.0;

  initial forever begin                        // input: toggles every 1 ns
    #1.0; vin = 1.8 - vin; t_edge = $realtime;
  end

  initial begin                                // step scheduler
    real i_net, want, t_last_step;
    want = 1e-12;
    t_last_step = 0.0;
    while ($realtime < 20.5) begin
      tick = 1;                                // transistors update currents
      #0.000002;
      i_net = (ip > in) ? ip - in : in - ip;
      if (ADAPT) begin
        want = (i_net > 0) ? DVMAX*C/i_net : DTMAX;
        if (want < DTMIN) want = DTMIN;
        if (want > DTMAX) want = DTMAX;
        want = $floor(want/0.1e-12 + 0.5)*0.1e-12;
      end
      fork                                     // sleep, but wake if the input changes
        #(want*1e9 - 0.000002);
        @(vin);
      join_any
      disable fork;
      dt = ($realtime - t_last_step)*1e-9;     // time that actually passed
      t_last_step = $realtime;
      tick = 0;                                // node integrates over dt
      #0.000002;                               // let the node finish updating
      steps++;
      // 50% crossing of the output, by linear interpolation
      if (t_edge > 0 && ((prev < 0.9 && vout >= 0.9) || (prev > 0.9 && vout <= 0.9))) begin
        delay_sum += t_prev + ($realtime - t_prev)*(0.9 - prev)/(vout - prev) - t_edge;
        crossings++;
      end
      prev = vout; t_prev = $realtime;
    end
    $display("%s: steps=%0d  crossings=%0d  avg delay=%.2f ps",
             ADAPT ? "adaptive" : "fixed 1ps", steps, crossings, delay_sum*1000.0/crossings);
    $finish;
  end
endmodule
