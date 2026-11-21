// cim_macro.v - digital in-memory compute macro
//   ROWS weights (8-bit) stored as ROWS x 8 bit-cells
//   ROWS inputs (8-bit), sent 1 bit per cycle -> 8 cycles
module cim_macro #(
  parameter ROWS = 16
)(
  input  wire                     clk,
  input  wire                     rst,
  input  wire                     w_we,       // 1 = write one weight
  input  wire [$clog2(ROWS)-1:0]  w_addr,     // which row
  input  wire [7:0]               w_data,     // the 8-bit weight
  input  wire                     start,
  input  wire [ROWS*8-1:0]        x_in,
  output reg  [$clog2(ROWS)+15:0] result,     // up to ROWS*255*255
  output reg                      done
);
  reg [7:0]        w [0:ROWS-1];              // memory array: ROWS x 8
  reg [ROWS*8-1:0] x;
  reg [2:0]        t;
  reg              busy;
  integer r, j;

  // 8 columns: AND in every cell + adder tree per column
  reg [$clog2(ROWS):0] count [0:7];
  always @(*) begin
    for (j = 0; j < 8; j = j + 1) begin
      count[j] = 0;
      for (r = 0; r < ROWS; r = r + 1)
        count[j] = count[j] + (x[r*8 + t] & w[r][j]);
    end
  end

  // combine columns: column j is worth 2^j
  reg [$clog2(ROWS)+8:0] partial;
  always @(*) begin
    partial = 0;
    for (j = 0; j < 8; j = j + 1)
      partial = partial + (count[j] << j);
  end

  // control + shift-and-add over input bits
  always @(posedge clk) begin
    if (rst) begin
      busy <= 0; done <= 0; result <= 0; t <= 0;
    end else begin
      if (w_we) w[w_addr] <= w_data;
      if (start) begin
        x <= x_in; t <= 0; busy <= 1; done <= 0; result <= 0;
      end else if (busy) begin
        result <= result + (partial << t);
        if (t == 3'd7) begin busy <= 0; done <= 1; end
        t <= t + 1'b1;
      end
    end
  end
endmodule
