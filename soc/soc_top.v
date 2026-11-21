// soc_top.v - PicoRV32 RISC-V CPU + RAM + in-memory compute macro
//   0x0000_0000 - 0x0000_1FFF   RAM, 8 KB
//   0x1000_0000                 debug: store a character
//   0x1000_0004                 debug: program finished
//   0x3000_0000 - 0x3000_0FFF   CIM macro letterboxes
module soc_top #(
  parameter FIRMWARE = "fw/firmware.hex"
)(
  input wire clk,
  input wire rst
);
  wire        mem_valid, mem_instr;
  reg         mem_ready;
  wire [31:0] mem_addr, mem_wdata;
  wire [3:0]  mem_wstrb;
  reg  [31:0] mem_rdata;

  picorv32 #(
    .ENABLE_MUL      (1),      // CPU has a multiplier (fair comparison)
    .ENABLE_DIV      (1),      // and a divider (used by print_num)
    .ENABLE_COUNTERS (1),      // lets C code read the cycle counter
    .PROGADDR_RESET  (32'h0),
    .STACKADDR       (32'h2000)
  ) cpu (
    .clk(clk), .resetn(!rst),
    .mem_valid(mem_valid), .mem_instr(mem_instr), .mem_ready(mem_ready),
    .mem_addr(mem_addr), .mem_wdata(mem_wdata), .mem_wstrb(mem_wstrb),
    .mem_rdata(mem_rdata)
  );

  // address check
  wire req    = mem_valid && !mem_ready;
  wire is_ram = (mem_addr[31:13] == 0);
  wire is_cim = (mem_addr[31:12] == 20'h30000);

  // RAM
  reg [31:0] ram [0:2047];
  initial $readmemh(FIRMWARE, ram);

  // CIM macro
  wire [31:0] cim_rdata;
  cim_mmio cim (
    .clk(clk), .rst(rst),
    .sel  (req && is_cim),
    .wstrb(mem_wstrb),
    .addr (mem_addr[11:0]),
    .wdata(mem_wdata),
    .rdata(cim_rdata)
  );

  // answer every request in one cycle
  always @(posedge clk) begin
    mem_ready <= 0;
    if (rst) begin
      mem_rdata <= 0;
    end else if (req) begin
      mem_ready <= 1;
      if (is_ram) begin
        mem_rdata <= ram[mem_addr[12:2]];
        if (mem_wstrb[0]) ram[mem_addr[12:2]][ 7: 0] <= mem_wdata[ 7: 0];
        if (mem_wstrb[1]) ram[mem_addr[12:2]][15: 8] <= mem_wdata[15: 8];
        if (mem_wstrb[2]) ram[mem_addr[12:2]][23:16] <= mem_wdata[23:16];
        if (mem_wstrb[3]) ram[mem_addr[12:2]][31:24] <= mem_wdata[31:24];
      end else if (is_cim) begin
        mem_rdata <= cim_rdata;
      end else begin
        mem_rdata <= 0;
      end
    end
  end
endmodule
