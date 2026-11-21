// cim_mvm.v - in-memory matrix-vector multiply
//   ROWS inputs (8-bit), OUTS outputs, 8-bit weights
//   y[o] = sum over r of x[r] * w[r][o]   (all outputs in the same 8 cycles)
module cim_mvm #(
  parameter ROWS = 16,
  parameter OUTS = 4
)(
  input  wire                          clk,
  input  wire                          rst,
  input  wire                          w_we,
  input  wire [$clog2(ROWS)-1:0]       w_row,    // which input row
  input  wire [$clog2(OUTS)-1:0]       w_out,    // which output
  input  wire [7:0]                    w_data,
  input  wire                          start,
  input  wire [ROWS*8-1:0]             x_in,
  output reg  [OUTS*($clog2(ROWS)+16)-1:0] y,    // all outputs side by side
  output reg                           done
);
  localparam YW = $clog2(ROWS) + 16;           // width of one output

  reg [7:0]        w [0:ROWS-1][0:OUTS-1];      // the memory array
  reg [ROWS*8-1:0] x;
  reg [2:0]        t;
  reg              busy;
  integer r, o, j;

  // every output: 8 columns (AND + adder tree), then combine columns
  reg [$clog2(ROWS):0]   count;
  reg [$clog2(ROWS)+8:0] partial [0:OUTS-1];
  always @(*) begin
    for (o = 0; o < OUTS; o = o + 1) begin
      partial[o] = 0;
      for (j = 0; j < 8; j = j + 1) begin
        count = 0;
        for (r = 0; r < ROWS; r = r + 1)
          count = count + (x[r*8 + t] & w[r][o][j]);
        partial[o] = partial[o] + (count << j);
      end
    end
  end

  always @(posedge clk) begin
    if (rst) begin
      busy <= 0; done <= 0; y <= 0; t <= 0;
    end else begin
      if (w_we) w[w_row][w_out] <= w_data;
      if (start) begin
        x <= x_in; t <= 0; busy <= 1; done <= 0; y <= 0;
      end else if (busy) begin
        for (o = 0; o < OUTS; o = o + 1)
          y[o*YW +: YW] <= y[o*YW +: YW] + (partial[o] << t);
        if (t == 3'd7) begin busy <= 0; done <= 1; end
        t <= t + 1'b1;
      end
    end
  end
endmodule
