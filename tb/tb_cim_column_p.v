`timescale 1ns/1ps
module tb_cim_column_p;
  parameter ROWS = 16;
  reg clk = 0, rst = 1, w_we = 0, start = 0, w_data = 0;
  reg [$clog2(ROWS)-1:0] w_addr = 0;
  reg [ROWS*8-1:0] x_in = 0;
  wire [$clog2(ROWS)+7:0] result;
  wire done;

  cim_column_p #(.ROWS(ROWS)) dut (.clk(clk), .rst(rst), .w_we(w_we),
      .w_addr(w_addr), .w_data(w_data), .start(start), .x_in(x_in),
      .result(result), .done(done));
  always #5 clk = ~clk;

  integer i, n, errors, expected;
  reg [ROWS-1:0]   wts;
  reg [ROWS*8-1:0] xs;

  task load_weights(input [ROWS-1:0] wv);
    for (i = 0; i < ROWS; i = i + 1) begin
      @(negedge clk); w_we = 1; w_addr = i; w_data = wv[i];
      @(negedge clk); w_we = 0;
    end
  endtask

  task run(input [ROWS*8-1:0] xv);
    begin
      @(negedge clk); x_in = xv; start = 1;
      @(negedge clk); start = 0;
      wait (done); @(negedge clk);
    end
  endtask

  initial begin
    $dumpfile("cimp.vcd"); $dumpvars(0, tb_cim_column_p);
    repeat (2) @(negedge clk); rst = 0;

    load_weights({ROWS{1'b1}});          // all weights 1
    run({ROWS{8'd255}});                 // all inputs 255
    $display("Max case: result = %0d (expected %0d)", result, ROWS*255);

    errors = 0;
    for (n = 0; n < 100; n = n + 1) begin
      wts = $random;
      for (i = 0; i < ROWS; i = i + 1) xs[i*8 +: 8] = $random;
      expected = 0;
      for (i = 0; i < ROWS; i = i + 1) expected = expected + xs[i*8 +: 8] * wts[i];
      load_weights(wts); run(xs);
      if (result !== expected) begin
        errors = errors + 1;
        $display("MISMATCH got %0d expected %0d", result, expected);
      end
    end
    if (errors == 0) $display("ROWS=%0d: all 100 random tests PASSED", ROWS);
    else             $display("%0d tests FAILED", errors);
    $finish;
  end
endmodule
