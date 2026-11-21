// cim_column8.v - in-memory column, 8-bit inputs -> 8 clock cycles
module cim_column8 (
  input  wire        clk,
  input  wire        rst,
  input  wire        w_we,
  input  wire [1:0]  w_addr,
  input  wire        w_data,
  input  wire        start,
  input  wire [31:0] x_in,      // {x3,x2,x1,x0}, 8 bits each
  output reg  [9:0]  result,    // max 4*255 = 1020
  output reg         done
);
  reg [3:0]  w;
  reg [31:0] x;
  reg [2:0]  t;                 // input bit 0..7
  reg        busy;

  wire [3:0] in_bit = { x[24+t], x[16+t], x[8+t], x[0+t] };
  wire [3:0] prod   = in_bit & w;
  wire [2:0] count  = prod[0] + prod[1] + prod[2] + prod[3];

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
