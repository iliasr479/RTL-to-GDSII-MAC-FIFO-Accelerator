# Cadence 16-bit optimum constraints applied at the chip (pad) ports:
# 100 MHz, input delay 2.0 ns, output delay 0.1 ns, reset false path
set clk_period 10.0
create_clock -name func_clk -period $clk_period -waveform [list 0 [expr {$clk_period/2.0}]] [get_ports clk_pad]
set_false_path -from [get_ports rst_n_pad]
set_input_delay  2.0 -clock func_clk [get_ports {valid_in_pad clear_acc_pad ready_out_pad a_*_pad b_*_pad}]
set_output_delay 0.1 -clock func_clk [get_ports {ready_in_pad valid_out_pad result_*_pad}]
