// imc_block.v - near-memory compute block (4 rows x 4 weights, 4 MACs)
// Letterboxes:  000 CTRL | 004 STATUS | 010-01C X0..X3 | 100-13C W | 200-20C RES0..3
module imc_block (
  input  wire        clk,
  input  wire        rst,
  input  wire        sel,     // 1 = letter is for this block
  input  wire [3:0]  wstrb,   // not 0 = store, 0 = load
  input  wire [11:0] addr,    // which letterbox
  input  wire [31:0] wdata,   // number posted in
  output reg  [31:0] rdata    // number sent back
);
  reg [7:0]  x   [0:3];   // inputs
  reg [7:0]  w   [0:15];  // weights
  reg [19:0] acc [0:3];   // row answers
  reg        busy, done;
  reg [1:0]  k;           // column counter 0..3
  integer    i;

  wire wr    = sel && (wstrb != 4'b0);
  wire start = wr && (addr == 12'h000) && wdata[0];

  always @(posedge clk) begin
    if (rst) begin
      busy <= 0; done <= 0; k <= 0;
      for (i = 0; i < 4; i = i + 1) acc[i] <= 0;
    end else begin
      if (wr && addr[11:4] == 8'h01) x[addr[3:2]] <= wdata[7:0];
      if (wr && addr[11:6] == 6'd4)  w[addr[5:2]] <= wdata[7:0];

      if (start) begin
        busy <= 1; done <= 0; k <= 0;
        for (i = 0; i < 4; i = i + 1) acc[i] <= 0;
      end else if (busy) begin
        for (i = 0; i < 4; i = i + 1)
          acc[i] <= acc[i] + w[i*4 + k] * x[k];
        if (k == 2'd3) begin busy <= 0; done <= 1; end
        k <= k + 1;
      end
    end
  end

  always @(*) begin
    rdata = 32'b0;
    if (addr == 12'h004)          rdata = {31'b0, done};
    else if (addr[11:4] == 8'h20) rdata = {12'b0, acc[addr[3:2]]};
  end
endmodule
