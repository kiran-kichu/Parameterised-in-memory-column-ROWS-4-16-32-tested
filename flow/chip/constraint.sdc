current_design chip_top
set_units -time ns -resistance kOhm -capacitance pF -voltage V -current uA

set clk_period 20.0

set_ideal_network [get_pins sg13g2_IOPad_clk/p2c]
create_clock [get_pins sg13g2_IOPad_clk/p2c] -name clk_core -period $clk_period
create_clock -name vclk -period $clk_period
set_clock_uncertainty 0.15 [get_clocks clk_core]
set_clock_transition  0.25 [get_clocks clk_core]

set io_delay [expr {$clk_period * 0.2}]

set_driving_cell -lib_cell sg13g2_IOPadIn -pin pad [get_ports clk_PAD]

set in_ports [get_ports {rst_n_PAD uart_rx_PAD}]
set_driving_cell -lib_cell sg13g2_IOPadIn -pin pad $in_ports
set_input_delay $io_delay -clock vclk $in_ports

set out_ports [get_ports {uart_tx_PAD flash_csb_PAD flash_clk_PAD}]
set_driving_cell -lib_cell sg13g2_IOPadOut4mA -pin pad $out_ports
set_output_delay $io_delay -clock vclk $out_ports

set bidir_ports [get_ports {flash_io0_PAD flash_io1_PAD flash_io2_PAD flash_io3_PAD}]
set_driving_cell -lib_cell sg13g2_IOPadInOut4mA -pin pad $bidir_ports
set_input_delay  $io_delay -clock vclk $bidir_ports
set_output_delay $io_delay -clock vclk $bidir_ports

set_load -pin_load 5 [all_inputs]
set_load -pin_load 5 [all_outputs]
