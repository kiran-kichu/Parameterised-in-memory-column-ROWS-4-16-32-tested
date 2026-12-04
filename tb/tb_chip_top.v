// tb_chip_top.v - the board again, but now connected ONLY to the pads
`timescale 1ns/1ps
module tb_chip_top;
  reg clk = 0;
  always #20 clk = ~clk;               // 25 MHz
  reg rst_n = 0;
  initial begin repeat (20) @(posedge clk); rst_n = 1; end

  // pad ports are 'inout', so the board drives them through wires
  wire clk_pad = clk, rst_n_pad = rst_n, uart_rx_pad = 1'b1;
  wire uart_tx, flash_csb, flash_clk;
  wire flash_io0, flash_io1, flash_io2, flash_io3;

  chip_top chip (
    .clk_PAD(clk_pad), .rst_n_PAD(rst_n_pad),
    .uart_rx_PAD(uart_rx_pad), .uart_tx_PAD(uart_tx),
    .flash_csb_PAD(flash_csb), .flash_clk_PAD(flash_clk),
    .flash_io0_PAD(flash_io0), .flash_io1_PAD(flash_io1),
    .flash_io2_PAD(flash_io2), .flash_io3_PAD(flash_io3)
  );

  // the flash chip on the board, wired straight to the data pads
  spiflash flash (.csb(flash_csb), .clk(flash_clk),
                  .io0(flash_io0), .io1(flash_io1), .io2(flash_io2), .io3(flash_io3));

  // PC terminal on the uart_tx pad: 217 clocks per bit
  localparam BIT = 217;
  reg [7:0] ch; reg [8*64-1:0] line; integer i;
  initial begin
    line = 0;
    forever begin
      @(negedge uart_tx);
      repeat (BIT + BIT/2) @(posedge clk);
      for (i = 0; i < 8; i = i + 1) begin ch[i] = uart_tx; repeat (BIT) @(posedge clk); end
      $write("%c", ch);
      line = {line[8*63-1:0], ch};
      if (line[8*5-1:0] == "DONE\n") begin
        $display("-- finished after %0d ms (through the pads) --", $time/1000000);
        $finish;
      end
    end
  end
  initial begin #200_000_000 $display("TIMEOUT"); $finish; end
endmodule
