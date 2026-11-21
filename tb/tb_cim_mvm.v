`timescale 1ns/1ps
module tb_cim_mvm;
  parameter ROWS = 16;
  parameter OUTS = 4;
  localparam YW = $clog2(ROWS) + 16;
  reg clk = 0, rst = 1, w_we = 0, start = 0;
  reg [$clog2(ROWS)-1:0] w_row = 0;
  reg [$clog2(OUTS)-1:0] w_out = 0;
  reg [7:0] w_data = 0;
  reg [ROWS*8-1:0] x_in = 0;
  wire [OUTS*YW-1:0] y;
  wire done;

  cim_mvm #(.ROWS(ROWS), .OUTS(OUTS)) dut (.clk(clk), .rst(rst),
      .w_we(w_we), .w_row(w_row), .w_out(w_out), .w_data(w_data),
      .start(start), .x_in(x_in), .y(y), .done(done));
  always #5 clk = ~clk;

  integer r, o, n, errors, cycles;
  integer expected [0:OUTS-1];
  reg [7:0]        wts [0:ROWS-1][0:OUTS-1];
  reg [ROWS*8-1:0] xs;

  task load_weights;
    for (r = 0; r < ROWS; r = r + 1)
      for (o = 0; o < OUTS; o = o + 1) begin
        @(negedge clk); w_we = 1; w_row = r; w_out = o; w_data = wts[r][o];
        @(negedge clk); w_we = 0;
      end
  endtask

  task run;
    begin
      @(negedge clk); x_in = xs; start = 1;
      @(negedge clk); start = 0; cycles = 1;
      while (!done) begin @(negedge clk); cycles = cycles + 1; end
    end
  endtask

  task golden;
    for (o = 0; o < OUTS; o = o + 1) begin
      expected[o] = 0;
      for (r = 0; r < ROWS; r = r + 1)
        expected[o] = expected[o] + xs[r*8 +: 8] * wts[r][o];
    end
  endtask

  initial begin
    $dumpfile("mvm.vcd"); $dumpvars(0, tb_cim_mvm);
    repeat (2) @(negedge clk); rst = 0;

    for (r = 0; r < ROWS; r = r + 1)
      for (o = 0; o < OUTS; o = o + 1) wts[r][o] = 0;
    for (o = 0; o < OUTS; o = o + 1) begin wts[0][o] = o+1; wts[1][o] = o+5; end
    xs = 0; xs[7:0] = 3; xs[15:8] = 2;
    load_weights; golden; run;
    for (o = 0; o < OUTS; o = o + 1)
      $display("Example y%0d = %0d (expected %0d)", o, y[o*YW +: YW], expected[o]);
    $display("took %0d cycles for all %0d outputs", cycles, OUTS);

    errors = 0;
    for (n = 0; n < 50; n = n + 1) begin
      for (r = 0; r < ROWS; r = r + 1) begin
        xs[r*8 +: 8] = $random;
        for (o = 0; o < OUTS; o = o + 1) wts[r][o] = $random;
      end
      load_weights; golden; run;
      for (o = 0; o < OUTS; o = o + 1)
        if (y[o*YW +: YW] !== expected[o]) begin
          errors = errors + 1;
          $display("MISMATCH y%0d got %0d expected %0d", o, y[o*YW +: YW], expected[o]);
        end
    end
    if (errors == 0) $display("ROWS=%0d OUTS=%0d: all 50 random tests PASSED", ROWS, OUTS);
    else             $display("%0d errors", errors);
    $finish;
  end
endmodule
