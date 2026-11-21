`timescale 1ns/1ps
module tb_imc_block;
  reg clk = 0, rst = 1, sel = 0;
  reg [3:0] wstrb = 0;
  reg [11:0] addr = 0;
  reg [31:0] wdata = 0;
  wire [31:0] rdata;

  imc_block dut (.clk(clk), .rst(rst), .sel(sel), .wstrb(wstrb),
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

  integer W [0:15];
  integer X [0:3];
  integer r, c;
  reg [31:0] status, result;

  initial begin
    $dumpfile("imc.vcd"); $dumpvars(0, tb_imc_block);
    W[0]=1;  W[1]=0;  W[2]=2;  W[3]=1;
    W[4]=2;  W[5]=1;  W[6]=0;  W[7]=3;
    W[8]=0;  W[9]=3;  W[10]=1; W[11]=2;
    W[12]=1; W[13]=1; W[14]=1; W[15]=1;
    X[0]=1; X[1]=2; X[2]=3; X[3]=4;

    repeat (2) @(negedge clk); rst = 0;
    for (r = 0; r < 4; r = r + 1)
      for (c = 0; c < 4; c = c + 1)
        store(12'h100 + (r*4 + c)*4, W[r*4 + c]);
    for (c = 0; c < 4; c = c + 1)
      store(12'h010 + c*4, X[c]);
    store(12'h000, 1);

    status = 0;
    while (status[0] == 0) load(12'h004, status);

    for (r = 0; r < 4; r = r + 1) begin
      load(12'h200 + r*4, result);
      $display("RES%0d = %0d", r, result);
    end
    $finish;
  end
endmodule
