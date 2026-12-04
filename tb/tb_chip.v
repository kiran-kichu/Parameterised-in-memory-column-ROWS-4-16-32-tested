// tb_chip.v - test the chip core like a real board:
//   a SPI flash chip holds the program, and we read the UART pin
`timescale 1ns/1ps
module tb_chip;
  reg clk = 0;
  always #20 clk = ~clk;              // 25 MHz (40 ns period)

  reg resetn = 0;
  initial begin
    repeat (20) @(posedge clk);
    resetn = 1;
  end

  wire ser_tx;
  wire flash_csb, flash_clk;
  wire flash_io0_oe, flash_io1_oe, flash_io2_oe, flash_io3_oe;
  wire flash_io0_do, flash_io1_do, flash_io2_do, flash_io3_do;
  wire flash_io0, flash_io1, flash_io2, flash_io3;

  chip_core dut (
    .clk(clk), .resetn(resetn),
    .ser_tx(ser_tx), .ser_rx(1'b1),
    .flash_csb(flash_csb), .flash_clk(flash_clk),
    .flash_io0_oe(flash_io0_oe), .flash_io1_oe(flash_io1_oe),
    .flash_io2_oe(flash_io2_oe), .flash_io3_oe(flash_io3_oe),
    .flash_io0_do(flash_io0_do), .flash_io1_do(flash_io1_do),
    .flash_io2_do(flash_io2_do), .flash_io3_do(flash_io3_do),
    .flash_io0_di(flash_io0), .flash_io1_di(flash_io1),
    .flash_io2_di(flash_io2), .flash_io3_di(flash_io3)
  );

  assign flash_io0 = flash_io0_oe ? flash_io0_do : 1'bz;
  assign flash_io1 = flash_io1_oe ? flash_io1_do : 1'bz;
  assign flash_io2 = flash_io2_oe ? flash_io2_do : 1'bz;
  assign flash_io3 = flash_io3_oe ? flash_io3_do : 1'bz;

  spiflash flash (
    .csb(flash_csb), .clk(flash_clk),
    .io0(flash_io0), .io1(flash_io1), .io2(flash_io2), .io3(flash_io3)
  );

  localparam BIT = 217;
  reg [7:0] ch;
  reg [8*64-1:0] line;
  integer i;
  initial begin
    line = 0;
    forever begin
      @(negedge ser_tx);
      repeat (BIT + BIT/2) @(posedge clk);
      for (i = 0; i < 8; i = i + 1) begin
        ch[i] = ser_tx;
        repeat (BIT) @(posedge clk);
      end
      $write("%c", ch);
      line = {line[8*63-1:0], ch};
      if (line[8*5-1:0] == "DONE\n") begin
        $display("-- finished after %0d ms --", $time/1000000);
        $finish;
      end
    end
  end

  initial begin
    #200_000_000 $display("TIMEOUT"); $finish;
  end
endmodule
