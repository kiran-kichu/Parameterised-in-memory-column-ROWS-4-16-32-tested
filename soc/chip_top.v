// chip_top.v - the whole chip: chip_core + one IHP I/O pad per signal + power pads
// Pad power pins (vdd, vss, iovdd, iovss) are not connected here:
// the place-and-route tool connects them through the pad ring.
module chip_top (
  inout wire clk_PAD,
  inout wire rst_n_PAD,
  inout wire uart_rx_PAD,
  inout wire uart_tx_PAD,
  inout wire flash_csb_PAD,
  inout wire flash_clk_PAD,
  inout wire flash_io0_PAD,
  inout wire flash_io1_PAD,
  inout wire flash_io2_PAD,
  inout wire flash_io3_PAD
);
  wire clk, rst_n, uart_rx, uart_tx, flash_csb, flash_clk;
  wire [3:0] f_oe, f_do, f_di;

  // input pads: outside -> core
  sg13g2_IOPadIn sg13g2_IOPad_clk     (.pad(clk_PAD),     .p2c(clk));
  sg13g2_IOPadIn sg13g2_IOPad_rst_n   (.pad(rst_n_PAD),   .p2c(rst_n));
  sg13g2_IOPadIn sg13g2_IOPad_uart_rx (.pad(uart_rx_PAD), .p2c(uart_rx));

  // output pads: core -> outside
  sg13g2_IOPadOut4mA sg13g2_IOPad_uart_tx   (.pad(uart_tx_PAD),   .c2p(uart_tx));
  sg13g2_IOPadOut4mA sg13g2_IOPad_flash_csb (.pad(flash_csb_PAD), .c2p(flash_csb));
  sg13g2_IOPadOut4mA sg13g2_IOPad_flash_clk (.pad(flash_clk_PAD), .c2p(flash_clk));

  // bidirectional pads: flash data
  sg13g2_IOPadInOut4mA sg13g2_IOPad_flash_io0 (.pad(flash_io0_PAD), .c2p(f_do[0]), .c2p_en(f_oe[0]), .p2c(f_di[0]));
  sg13g2_IOPadInOut4mA sg13g2_IOPad_flash_io1 (.pad(flash_io1_PAD), .c2p(f_do[1]), .c2p_en(f_oe[1]), .p2c(f_di[1]));
  sg13g2_IOPadInOut4mA sg13g2_IOPad_flash_io2 (.pad(flash_io2_PAD), .c2p(f_do[2]), .c2p_en(f_oe[2]), .p2c(f_di[2]));
  sg13g2_IOPadInOut4mA sg13g2_IOPad_flash_io3 (.pad(flash_io3_PAD), .c2p(f_do[3]), .c2p_en(f_oe[3]), .p2c(f_di[3]));

  // power pads
  (* keep *) sg13g2_IOPadVdd   sg13g2_IOPad_vdd   ();
  (* keep *) sg13g2_IOPadVss   sg13g2_IOPad_vss   ();
  (* keep *) sg13g2_IOPadIOVdd sg13g2_IOPad_iovdd ();
  (* keep *) sg13g2_IOPadIOVss sg13g2_IOPad_iovss ();

  // the core from stage A, unchanged
  chip_core core (
    .clk(clk), .resetn(rst_n),
    .ser_tx(uart_tx), .ser_rx(uart_rx),
    .flash_csb(flash_csb), .flash_clk(flash_clk),
    .flash_io0_oe(f_oe[0]), .flash_io1_oe(f_oe[1]), .flash_io2_oe(f_oe[2]), .flash_io3_oe(f_oe[3]),
    .flash_io0_do(f_do[0]), .flash_io1_do(f_do[1]), .flash_io2_do(f_do[2]), .flash_io3_do(f_do[3]),
    .flash_io0_di(f_di[0]), .flash_io1_di(f_di[1]), .flash_io2_di(f_di[2]), .flash_io3_di(f_di[3])
  );
endmodule
