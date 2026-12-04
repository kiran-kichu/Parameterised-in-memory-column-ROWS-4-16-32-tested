// sram_wrap.v - makes IHP's 64-bit SRAM macro look like a 32-bit RAM
// PicoSoC wants: 1024 words x 32 bit, byte write enables, data 1 clock later
// IHP gives:     512 rows x 64 bit with a bit mask
// Trick: one 64-bit row holds TWO 32-bit words. addr[0] picks the half.
module sram_wrap #(
  parameter integer WORDS = 1024
)(
  input             clk,
  input      [3:0]  wen,      // byte write enables from the CPU
  input      [21:0] addr,     // 32-bit word address
  input      [31:0] wdata,
  output     [31:0] rdata
);
  wire        half = addr[0];
  wire [8:0]  row  = addr[9:1];

  wire [31:0] bm32 = {{8{wen[3]}}, {8{wen[2]}}, {8{wen[1]}}, {8{wen[0]}}};
  wire [63:0] bm   = half ? {bm32, 32'b0} : {32'b0, bm32};

  reg half_q;
  always @(posedge clk) half_q <= half;

  wire [63:0] dout;
  assign rdata = half_q ? dout[63:32] : dout[31:0];

  RM_IHPSG13_1P_512x64_c2_bm_bist sram (
    .A_CLK  (clk),
    .A_MEN  (1'b1),
    .A_WEN  (|wen),
    .A_REN  (1'b1),
    .A_ADDR (row),
    .A_DIN  ({wdata, wdata}),
    .A_BM   (bm),
    .A_DLY  (1'b1),
    .A_DOUT (dout),
    .A_BIST_CLK (1'b0), .A_BIST_EN  (1'b0), .A_BIST_MEN (1'b0),
    .A_BIST_WEN (1'b0), .A_BIST_REN (1'b0), .A_BIST_ADDR(9'b0),
    .A_BIST_DIN (64'b0), .A_BIST_BM (64'b0)
  );
endmodule
