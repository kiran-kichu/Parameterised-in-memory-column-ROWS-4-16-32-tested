// chip_core.v - everything inside the pad ring
//   PicoSoC (PicoRV32 + SPI-flash controller + UART) + IHP SRAM 4 KB + CIM macro
// Address map:
//   0x0000_0000  SRAM 4 KB (data + stack)
//   0x0010_0000  SPI flash (program; CPU starts here)
//   0x0200_0004  UART divider   0x0200_0008  UART data
//   0x0300_0000  CIM macro letterboxes
// PicoSoC is told to use sram_wrap as its RAM with the define
// PICOSOC_MEM=sram_wrap on the tool command line (iverilog -D, ORFS VERILOG_DEFINES),
// because picosoc.v is read BEFORE this file and checks the define there.

module chip_core (
  input  clk,
  input  resetn,
  output ser_tx,
  input  ser_rx,
  output flash_csb, flash_clk,
  output flash_io0_oe, flash_io1_oe, flash_io2_oe, flash_io3_oe,
  output flash_io0_do, flash_io1_do, flash_io2_do, flash_io3_do,
  input  flash_io0_di, flash_io1_di, flash_io2_di, flash_io3_di
);
  wire        iomem_valid;
  wire [3:0]  iomem_wstrb;
  wire [31:0] iomem_addr, iomem_wdata;
  reg         iomem_ready;
  reg  [31:0] iomem_rdata;

  picosoc #(
    .MEM_WORDS        (1024),
    .ENABLE_MUL       (1),
    .ENABLE_DIV       (1),
    .ENABLE_COMPRESSED(1),
    .ENABLE_COUNTERS  (1)
  ) soc (
    .clk(clk), .resetn(resetn),
    .iomem_valid(iomem_valid), .iomem_ready(iomem_ready),
    .iomem_wstrb(iomem_wstrb), .iomem_addr(iomem_addr),
    .iomem_wdata(iomem_wdata), .iomem_rdata(iomem_rdata),
    .irq_5(1'b0), .irq_6(1'b0), .irq_7(1'b0),
    .ser_tx(ser_tx), .ser_rx(ser_rx),
    .flash_csb(flash_csb), .flash_clk(flash_clk),
    .flash_io0_oe(flash_io0_oe), .flash_io1_oe(flash_io1_oe),
    .flash_io2_oe(flash_io2_oe), .flash_io3_oe(flash_io3_oe),
    .flash_io0_do(flash_io0_do), .flash_io1_do(flash_io1_do),
    .flash_io2_do(flash_io2_do), .flash_io3_do(flash_io3_do),
    .flash_io0_di(flash_io0_di), .flash_io1_di(flash_io1_di),
    .flash_io2_di(flash_io2_di), .flash_io3_di(flash_io3_di)
  );

  wire        cim_sel = iomem_valid && !iomem_ready && (iomem_addr[31:24] == 8'h03);
  wire [31:0] cim_rdata;

  cim_mmio cim (
    .clk(clk), .rst(!resetn),
    .sel(cim_sel), .wstrb(iomem_wstrb),
    .addr(iomem_addr[11:0]), .wdata(iomem_wdata),
    .rdata(cim_rdata)
  );

  always @(posedge clk) begin
    iomem_ready <= 0;
    if (!resetn) begin
      iomem_rdata <= 0;
    end else if (cim_sel) begin
      iomem_ready <= 1;
      iomem_rdata <= cim_rdata;
    end
  end
endmodule
