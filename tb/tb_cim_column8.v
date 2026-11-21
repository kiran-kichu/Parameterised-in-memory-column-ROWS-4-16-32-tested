`timescale 1ns/1ps
module tb_cim_column8;
  reg clk = 0, rst = 1, w_we = 0, start = 0, w_data = 0;
  reg [1:0] w_addr = 0;
  reg [31:0] x_in = 0;
  wire [9:0] result;
  wire done;

  cim_column8 dut (.clk(clk), .rst(rst), .w_we(w_we), .w_addr(w_addr),
                   .w_data(w_data), .start(start), .x_in(x_in),
                   .result(result), .done(done));
  always #5 clk = ~clk;

  integer i, n, errors, expected, cycles;
  reg [3:0] wts;
  reg [31:0] xs;

  task load_weights(input [3:0] wv);
    for (i = 0; i < 4; i = i + 1) begin
      @(negedge clk); w_we = 1; w_addr = i; w_data = wv[i];
      @(negedge clk); w_we = 0;
    end
  endtask

  task run(input [31:0] xv);
    begin
      @(negedge clk); x_in = xv; start = 1;
      @(negedge clk); start = 0; cycles = 1;
      while (!done) begin @(negedge clk); cycles = cycles + 1; end
    end
  endtask

  initial begin
    $dumpfile("cim8.vcd"); $dumpvars(0, tb_cim_column8);
    repeat (2) @(negedge clk); rst = 0;

    load_weights(4'b1101);
    run({8'd255, 8'd99, 8'd17, 8'd200});
    $display("Example: result = %0d (expected 554), took %0d cycles", result, cycles);

    errors = 0;
    for (n = 0; n < 100; n = n + 1) begin
      wts = $random; xs = $random;
      expected = xs[7:0]*wts[0] + xs[15:8]*wts[1] + xs[23:16]*wts[2] + xs[31:24]*wts[3];
      load_weights(wts); run(xs);
      if (result !== expected) begin
        errors = errors + 1;
        $display("MISMATCH got %0d expected %0d", result, expected);
      end
    end
    if (errors == 0) $display("All 100 random tests PASSED");
    else             $display("%0d tests FAILED", errors);
    $finish;
  end
endmodule
