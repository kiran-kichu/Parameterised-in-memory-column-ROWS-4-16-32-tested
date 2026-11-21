`timescale 1ns/1ps
module tb_cim_column;
  reg clk = 0, rst = 1, w_we = 0, start = 0, w_data = 0;
  reg [1:0] w_addr = 0;
  reg [7:0] x_in = 0;
  wire [3:0] result;
  wire done;

  cim_column dut (.clk(clk), .rst(rst), .w_we(w_we), .w_addr(w_addr),
                  .w_data(w_data), .start(start), .x_in(x_in),
                  .result(result), .done(done));
  always #5 clk = ~clk;

  integer i, n, errors, expected;
  reg [3:0] wts;
  reg [7:0] xs;

  task load_weights(input [3:0] wv);
    for (i = 0; i < 4; i = i + 1) begin
      @(negedge clk); w_we = 1; w_addr = i; w_data = wv[i];
      @(negedge clk); w_we = 0;
    end
  endtask

  task run(input [7:0] xv);
    begin
      @(negedge clk); x_in = xv; start = 1;
      @(negedge clk); start = 0;
      wait (done); @(negedge clk);
    end
  endtask

  initial begin
    $dumpfile("cim.vcd"); $dumpvars(0, tb_cim_column);
    repeat (2) @(negedge clk); rst = 0;

    load_weights(4'b1101);
    run({2'd1, 2'd2, 2'd1, 2'd3});
    $display("Animation example: result = %0d (expected 6)", result);

    errors = 0;
    for (n = 0; n < 50; n = n + 1) begin
      wts = $random; xs = $random;
      expected = xs[1:0]*wts[0] + xs[3:2]*wts[1] + xs[5:4]*wts[2] + xs[7:6]*wts[3];
      load_weights(wts); run(xs);
      if (result !== expected) begin
        errors = errors + 1;
        $display("MISMATCH got %0d expected %0d", result, expected);
      end
    end
    if (errors == 0) $display("All 50 random tests PASSED");
    else             $display("%0d tests FAILED", errors);
    $finish;
  end
endmodule
