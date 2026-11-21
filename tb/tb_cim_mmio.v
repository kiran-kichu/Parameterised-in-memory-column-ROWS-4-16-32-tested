// tb_cim_mmio.v - a fake CPU that only uses store and load
`timescale 1ns/1ps
module tb_cim_mmio;
  localparam ROWS = 16, OUTS = 4;
  reg clk = 0, rst = 1, sel = 0;
  reg [3:0] wstrb = 0;
  reg [11:0] addr = 0;
  reg [31:0] wdata = 0;
  wire [31:0] rdata;

  cim_mmio dut (.clk(clk), .rst(rst), .sel(sel), .wstrb(wstrb),
                .addr(addr), .wdata(wdata), .rdata(rdata));
  always #5 clk = ~clk;

  task store(input [11:0] a, input [31:0] d);
    begin
      @(negedge clk); sel = 1; wstrb = 4'hF; addr = a; wdata = d;
      @(negedge clk); sel = 0; wstrb = 0;
    end
  endtask

  task load(input [11:0] a, output [31:0] d);
    begin
      @(negedge clk); sel = 1; wstrb = 0; addr = a;
      #1 d = rdata;
      @(negedge clk); sel = 0;
    end
  endtask

  integer r, o, n, errors, expected;
  integer X [0:ROWS-1];
  integer W [0:ROWS-1][0:OUTS-1];
  reg [31:0] status, result;

  task do_job;
    begin
      for (r = 0; r < ROWS; r = r + 1)                   // 1. weights
        for (o = 0; o < OUTS; o = o + 1)
          store(12'h100 + (r*OUTS + o)*4, W[r][o]);
      for (r = 0; r < ROWS; r = r + 1)                   // 2. inputs
        store(12'h040 + r*4, X[r]);
      store(12'h000, 1);                                 // 3. start
      status = 0;                                        // 4. wait
      while (status[0] == 0) load(12'h004, status);
    end
  endtask

  initial begin
    $dumpfile("mmio.vcd"); $dumpvars(0, tb_cim_mmio);
    repeat (2) @(negedge clk); rst = 0;

    for (r = 0; r < ROWS; r = r + 1) begin               // example
      X[r] = 0;
      for (o = 0; o < OUTS; o = o + 1) W[r][o] = 0;
    end
    X[0] = 3; X[1] = 2;
    for (o = 0; o < OUTS; o = o + 1) begin W[0][o] = o+1; W[1][o] = o+5; end
    do_job;
    for (o = 0; o < OUTS; o = o + 1) begin               // 5. read results
      load(12'h200 + o*4, result);
      $display("Y%0d = %0d", o, result);
    end

    errors = 0;                                          // random jobs
    for (n = 0; n < 20; n = n + 1) begin
      for (r = 0; r < ROWS; r = r + 1) begin
        X[r] = $random & 8'hFF;
        for (o = 0; o < OUTS; o = o + 1) W[r][o] = $random & 8'hFF;
      end
      do_job;
      for (o = 0; o < OUTS; o = o + 1) begin
        expected = 0;
        for (r = 0; r < ROWS; r = r + 1) expected = expected + X[r]*W[r][o];
        load(12'h200 + o*4, result);
        if (result !== expected) begin
          errors = errors + 1;
          $display("MISMATCH Y%0d got %0d expected %0d", o, result, expected);
        end
      end
    end
    if (errors == 0) $display("All 20 random jobs PASSED (only stores and loads used)");
    else             $display("%0d errors", errors);
    $finish;
  end
endmodule
