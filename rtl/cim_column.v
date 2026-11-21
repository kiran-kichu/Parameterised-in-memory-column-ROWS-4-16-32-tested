// cim_column.v - tiny digital IN-MEMORY column
//   4 bit-cells (1-bit weights), 4 inputs of 2 bits, 1 bit per clock cycle
module cim_column (
  input  wire       clk,
  input  wire       rst,
  input  wire       w_we,
  input  wire [1:0] w_addr,
  input  wire       w_data,
  input  wire       start,
  input  wire [7:0] x_in,     // {x3,x2,x1,x0}
  output reg  [3:0] result,
  output reg        done
);
  reg [3:0] w;                // the memory: 4 bit-cells
  reg [7:0] x;
  reg       t;                // which input bit: 0 or 1
  reg       busy;

  wire [3:0] in_bit = { x[6+t], x[4+t], x[2+t], x[0+t] };   // broadcast
  wire [3:0] prod   = in_bit & w;                           // AND in each cell
  wire [2:0] count  = prod[0] + prod[1] + prod[2] + prod[3];// adder tree

  always @(posedge clk) begin
    if (rst) begin
      w <= 0; busy <= 0; done <= 0; result <= 0; t <= 0;
    end else begin
      if (w_we) w[w_addr] <= w_data;
      if (start) begin
        x <= x_in; t <= 0; busy <= 1; done <= 0; result <= 0;
      end else if (busy) begin
        result <= result + (count << t);                    // shift-and-add
        if (t == 1'b1) begin busy <= 0; done <= 1; end
        t <= t + 1'b1;
      end
    end
  end
endmodule
