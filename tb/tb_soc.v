// tb_soc.v - runs the whole chip: real RISC-V CPU + RAM + CIM macro
`timescale 1ns/1ps
module tb_soc;
  reg clk = 0, rst = 1;
  soc_top dut (.clk(clk), .rst(rst));
  always #5 clk = ~clk;

  always @(posedge clk) begin
    if (dut.mem_valid && !dut.mem_ready && |dut.mem_wstrb) begin
      if (dut.mem_addr == 32'h1000_0000) $write("%c", dut.mem_wdata[7:0]);
      if (dut.mem_addr == 32'h1000_0004) begin
        $display("-- program finished --");
        $finish;
      end
    end
  end

  initial begin
    $dumpfile("soc.vcd"); $dumpvars(0, tb_soc);
    repeat (5) @(posedge clk); rst = 0;
    #20_000_000 $display("TIMEOUT"); $finish;
  end
endmodule
