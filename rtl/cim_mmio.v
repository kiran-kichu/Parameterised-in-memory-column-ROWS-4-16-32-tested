// cim_mmio.v - letterbox (memory-mapped) wrapper around cim_mvm
//   0x000 CTRL | 0x004 STATUS | 0x040-0x07C X0..X15
//   0x100-0x1FC W (letterbox n = row n/4, output n%4) | 0x200-0x20C Y0..Y3
module cim_mmio #(
  parameter ROWS = 16,
  parameter OUTS = 4
)(
  input  wire        clk,
  input  wire        rst,
  input  wire        sel,     // 1 = letter is for this block
  input  wire [3:0]  wstrb,   // not 0 = store, 0 = load
  input  wire [11:0] addr,    // which letterbox
  input  wire [31:0] wdata,
  output reg  [31:0] rdata
);
  localparam YW = $clog2(ROWS) + 16;
  localparam OB = $clog2(OUTS);

  wire wr = sel && (wstrb != 4'b0);

  // which letterbox?
  wire is_ctrl = (addr == 12'h000);
  wire is_x    = (addr[11:6] == 6'd1);   // 0x040-0x07C
  wire is_w    = (addr[11:8] == 4'd1);   // 0x100-0x1FC
  wire is_y    = (addr[11:6] == 6'd8);   // 0x200-0x23C

  // input letterboxes
  reg [ROWS*8-1:0] xreg;
  always @(posedge clk)
    if (wr && is_x) xreg[addr[5:2]*8 +: 8] <= wdata[7:0];

  // weight letterbox number (0..63)
  wire [5:0] widx = addr[7:2];

  // the in-memory macro
  wire [OUTS*YW-1:0] y;
  wire               done;
  cim_mvm #(.ROWS(ROWS), .OUTS(OUTS)) macro (
    .clk   (clk),
    .rst   (rst),
    .w_we  (wr && is_w),
    .w_row (widx[OB +: $clog2(ROWS)]),
    .w_out (widx[OB-1:0]),
    .w_data(wdata[7:0]),
    .start (wr && is_ctrl && wdata[0]),
    .x_in  (xreg),
    .y     (y),
    .done  (done)
  );

  // loads
  always @(*) begin
    rdata = 32'b0;
    if (addr == 12'h004) rdata = {31'b0, done};           // STATUS
    else if (is_y)       rdata = y[addr[5:2]*YW +: YW];   // Y0..Y3
  end
endmodule
