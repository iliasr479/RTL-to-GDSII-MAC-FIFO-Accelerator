# Same constraints as the Cadence 16-bit optimum (mac_unit.sdc):
# 100 MHz clock, input delay 2.0 ns, output delay 0.1 ns, reset false path
set clk_period 10.0
set in_delay   2.0
set out_delay  0.1

create_clock -name func_clk -period $clk_period -waveform [list 0 [expr {$clk_period/2.0}]] [get_ports clk]
set_false_path -from [get_ports rst_n]
set_input_delay  $in_delay  -clock func_clk [get_ports {valid_in clear_acc ready_out a[*] b[*]}]
set_output_delay $out_delay -clock func_clk [get_ports {ready_in valid_out result[*]}]
