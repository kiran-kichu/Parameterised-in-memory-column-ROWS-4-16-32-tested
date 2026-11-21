// cim_column_p.v - in-memory column with a ROWS setting
module cim_column_p #(
  parameter ROWS = 16                         // change this one number
)(
  input  wire                     clk,
  input  wire                     rst,
  input  wire                     w_we,
  input  wire [$clog2(ROWS)-1:0]  w_addr,
  input  wire                     w_data,
  input  wire                     start,
  input  wire [ROWS*8-1:0]        x_in,       // all inputs side by side
  output reg  [$clog2(ROWS)+7:0]  result,     // big enough for ROWS*255
  output reg                      done
);
  reg [ROWS-1:0]   w;                         // the memory: ROWS bit-cells
  reg [ROWS*8-1:0] x;
  reg [2:0]        t;                         // input bit 0..7
  reg              busy;

  // broadcast + AND in every cell
  reg [ROWS-1:0] prod;
  integer r;
  always @(*)
    for (r = 0; r < ROWS; r = r + 1)
      prod[r] = x[r*8 + t] & w[r];

  // adder tree: count the 1s (0 .. ROWS)
  reg [$clog2(ROWS):0] count;
  always @(*) begin
    count = 0;
    for (r = 0; r < ROWS; r = r + 1)
      count = count + prod[r];
  end

  // control + shift-and-add (same as before)
  always @(posedge clk) begin
    if (rst) begin
      w <= 0; busy <= 0; done <= 0; result <= 0; t <= 0;
    end else begin
      if (w_we) w[w_addr] <= w_data;
      if (start) begin
        x <= x_in; t <= 0; busy <= 1; done <= 0; result <= 0;
      end else if (busy) begin
        result <= result + (count << t);
        if (t == 3'd7) begin busy <= 0; done <= 1; end
        t <= t + 1'b1;
      end
    end
  end
endmodule
