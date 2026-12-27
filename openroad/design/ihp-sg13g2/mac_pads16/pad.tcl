# ===============================
# Basic IO geometry + helpers
# ===============================
set IO_LENGTH 180
set IO_WIDTH 80
set BONDPAD_SIZE 70
set SEALRING_OFFSET 70
set IO_OFFSET [expr { $BONDPAD_SIZE + $SEALRING_OFFSET }]
set PAD_PER_SIDE 21

proc calc_horizontal_pad_location { index total IO_LENGTH IO_WIDTH BONDPAD_SIZE SEALRING_OFFSET } {
  set DIE_WIDTH [expr { [lindex $::env(DIE_AREA) 2] - [lindex $::env(DIE_AREA) 0] }]
  set PAD_OFFSET [expr { $IO_LENGTH + $BONDPAD_SIZE + $SEALRING_OFFSET }]
  set PAD_AREA_WIDTH [expr { $DIE_WIDTH - ($PAD_OFFSET * 2) }]
  set HORIZONTAL_PAD_DISTANCE [expr { ($PAD_AREA_WIDTH / $total) - $IO_WIDTH }]
  return [expr { $PAD_OFFSET + (($IO_WIDTH + $HORIZONTAL_PAD_DISTANCE) * $index) + ($HORIZONTAL_PAD_DISTANCE / 2) }]
}

proc calc_vertical_pad_location { index total IO_LENGTH IO_WIDTH BONDPAD_SIZE SEALRING_OFFSET } {
  set DIE_HEIGHT [expr { [lindex $::env(DIE_AREA) 3] - [lindex $::env(DIE_AREA) 1] }]
  set PAD_OFFSET [expr { $IO_LENGTH + $BONDPAD_SIZE + $SEALRING_OFFSET }]
  set PAD_AREA_HEIGHT [expr { $DIE_HEIGHT - ($PAD_OFFSET * 2) }]
  set VERTICAL_PAD_DISTANCE [expr { ($PAD_AREA_HEIGHT / $total) - $IO_WIDTH }]
  return [expr { $PAD_OFFSET + (($IO_WIDTH + $VERTICAL_PAD_DISTANCE) * $index) + ($VERTICAL_PAD_DISTANCE / 2) }]
}

make_fake_io_site -name IOLibSite -width 1 -height $IO_LENGTH
make_fake_io_site -name IOLibCSite -width $IO_LENGTH -height $IO_LENGTH

make_io_sites \
  -horizontal_site IOLibSite \
  -vertical_site IOLibSite \
  -corner_site IOLibCSite \
  -offset $IO_OFFSET


# =============================================
# PAD PLACEMENT (21 slots per side, 83 pads: 79 signal + 4 power)
# =============================================


# -------- IO_NORTH --------
place_pad -row IO_NORTH -location [calc_horizontal_pad_location 0 $PAD_PER_SIDE $IO_LENGTH $IO_WIDTH $BONDPAD_SIZE $SEALRING_OFFSET] sg13g2_IOPadVdd_north -master sg13g2_IOPadVdd
place_pad -row IO_NORTH -location [calc_horizontal_pad_location 1 $PAD_PER_SIDE $IO_LENGTH $IO_WIDTH $BONDPAD_SIZE $SEALRING_OFFSET] sg13g2_IOPadIn_clk_inst -master sg13g2_IOPadIn
place_pad -row IO_NORTH -location [calc_horizontal_pad_location 2 $PAD_PER_SIDE $IO_LENGTH $IO_WIDTH $BONDPAD_SIZE $SEALRING_OFFSET] sg13g2_IOPadIn_rst_n_inst -master sg13g2_IOPadIn
place_pad -row IO_NORTH -location [calc_horizontal_pad_location 3 $PAD_PER_SIDE $IO_LENGTH $IO_WIDTH $BONDPAD_SIZE $SEALRING_OFFSET] sg13g2_IOPadIn_valid_in_inst -master sg13g2_IOPadIn
place_pad -row IO_NORTH -location [calc_horizontal_pad_location 4 $PAD_PER_SIDE $IO_LENGTH $IO_WIDTH $BONDPAD_SIZE $SEALRING_OFFSET] sg13g2_IOPadIn_clear_acc_inst -master sg13g2_IOPadIn
place_pad -row IO_NORTH -location [calc_horizontal_pad_location 5 $PAD_PER_SIDE $IO_LENGTH $IO_WIDTH $BONDPAD_SIZE $SEALRING_OFFSET] sg13g2_IOPadIn_ready_out_inst -master sg13g2_IOPadIn
place_pad -row IO_NORTH -location [calc_horizontal_pad_location 6 $PAD_PER_SIDE $IO_LENGTH $IO_WIDTH $BONDPAD_SIZE $SEALRING_OFFSET] sg13g2_IOPadIn_a_15_inst -master sg13g2_IOPadIn
place_pad -row IO_NORTH -location [calc_horizontal_pad_location 7 $PAD_PER_SIDE $IO_LENGTH $IO_WIDTH $BONDPAD_SIZE $SEALRING_OFFSET] sg13g2_IOPadIn_a_14_inst -master sg13g2_IOPadIn
place_pad -row IO_NORTH -location [calc_horizontal_pad_location 8 $PAD_PER_SIDE $IO_LENGTH $IO_WIDTH $BONDPAD_SIZE $SEALRING_OFFSET] sg13g2_IOPadIn_a_13_inst -master sg13g2_IOPadIn
place_pad -row IO_NORTH -location [calc_horizontal_pad_location 9 $PAD_PER_SIDE $IO_LENGTH $IO_WIDTH $BONDPAD_SIZE $SEALRING_OFFSET] sg13g2_IOPadIn_a_12_inst -master sg13g2_IOPadIn
place_pad -row IO_NORTH -location [calc_horizontal_pad_location 10 $PAD_PER_SIDE $IO_LENGTH $IO_WIDTH $BONDPAD_SIZE $SEALRING_OFFSET] sg13g2_IOPadIn_a_11_inst -master sg13g2_IOPadIn
place_pad -row IO_NORTH -location [calc_horizontal_pad_location 11 $PAD_PER_SIDE $IO_LENGTH $IO_WIDTH $BONDPAD_SIZE $SEALRING_OFFSET] sg13g2_IOPadIn_a_10_inst -master sg13g2_IOPadIn
place_pad -row IO_NORTH -location [calc_horizontal_pad_location 12 $PAD_PER_SIDE $IO_LENGTH $IO_WIDTH $BONDPAD_SIZE $SEALRING_OFFSET] sg13g2_IOPadIn_a_9_inst -master sg13g2_IOPadIn
place_pad -row IO_NORTH -location [calc_horizontal_pad_location 13 $PAD_PER_SIDE $IO_LENGTH $IO_WIDTH $BONDPAD_SIZE $SEALRING_OFFSET] sg13g2_IOPadIn_a_8_inst -master sg13g2_IOPadIn
place_pad -row IO_NORTH -location [calc_horizontal_pad_location 14 $PAD_PER_SIDE $IO_LENGTH $IO_WIDTH $BONDPAD_SIZE $SEALRING_OFFSET] sg13g2_IOPadIn_a_7_inst -master sg13g2_IOPadIn
place_pad -row IO_NORTH -location [calc_horizontal_pad_location 15 $PAD_PER_SIDE $IO_LENGTH $IO_WIDTH $BONDPAD_SIZE $SEALRING_OFFSET] sg13g2_IOPadIn_a_6_inst -master sg13g2_IOPadIn
place_pad -row IO_NORTH -location [calc_horizontal_pad_location 16 $PAD_PER_SIDE $IO_LENGTH $IO_WIDTH $BONDPAD_SIZE $SEALRING_OFFSET] sg13g2_IOPadIn_a_5_inst -master sg13g2_IOPadIn
place_pad -row IO_NORTH -location [calc_horizontal_pad_location 17 $PAD_PER_SIDE $IO_LENGTH $IO_WIDTH $BONDPAD_SIZE $SEALRING_OFFSET] sg13g2_IOPadIn_a_4_inst -master sg13g2_IOPadIn
place_pad -row IO_NORTH -location [calc_horizontal_pad_location 18 $PAD_PER_SIDE $IO_LENGTH $IO_WIDTH $BONDPAD_SIZE $SEALRING_OFFSET] sg13g2_IOPadIn_a_3_inst -master sg13g2_IOPadIn
place_pad -row IO_NORTH -location [calc_horizontal_pad_location 19 $PAD_PER_SIDE $IO_LENGTH $IO_WIDTH $BONDPAD_SIZE $SEALRING_OFFSET] sg13g2_IOPadIn_a_2_inst -master sg13g2_IOPadIn
place_pad -row IO_NORTH -location [calc_horizontal_pad_location 20 $PAD_PER_SIDE $IO_LENGTH $IO_WIDTH $BONDPAD_SIZE $SEALRING_OFFSET] sg13g2_IOPadIn_a_1_inst -master sg13g2_IOPadIn

# -------- IO_SOUTH --------
place_pad -row IO_SOUTH -location [calc_horizontal_pad_location 0 $PAD_PER_SIDE $IO_LENGTH $IO_WIDTH $BONDPAD_SIZE $SEALRING_OFFSET] sg13g2_IOPadVss_south -master sg13g2_IOPadVss
place_pad -row IO_SOUTH -location [calc_horizontal_pad_location 1 $PAD_PER_SIDE $IO_LENGTH $IO_WIDTH $BONDPAD_SIZE $SEALRING_OFFSET] sg13g2_IOPadIn_a_0_inst -master sg13g2_IOPadIn
place_pad -row IO_SOUTH -location [calc_horizontal_pad_location 2 $PAD_PER_SIDE $IO_LENGTH $IO_WIDTH $BONDPAD_SIZE $SEALRING_OFFSET] sg13g2_IOPadIn_b_15_inst -master sg13g2_IOPadIn
place_pad -row IO_SOUTH -location [calc_horizontal_pad_location 3 $PAD_PER_SIDE $IO_LENGTH $IO_WIDTH $BONDPAD_SIZE $SEALRING_OFFSET] sg13g2_IOPadIn_b_14_inst -master sg13g2_IOPadIn
place_pad -row IO_SOUTH -location [calc_horizontal_pad_location 4 $PAD_PER_SIDE $IO_LENGTH $IO_WIDTH $BONDPAD_SIZE $SEALRING_OFFSET] sg13g2_IOPadIn_b_13_inst -master sg13g2_IOPadIn
place_pad -row IO_SOUTH -location [calc_horizontal_pad_location 5 $PAD_PER_SIDE $IO_LENGTH $IO_WIDTH $BONDPAD_SIZE $SEALRING_OFFSET] sg13g2_IOPadIn_b_12_inst -master sg13g2_IOPadIn
place_pad -row IO_SOUTH -location [calc_horizontal_pad_location 6 $PAD_PER_SIDE $IO_LENGTH $IO_WIDTH $BONDPAD_SIZE $SEALRING_OFFSET] sg13g2_IOPadIn_b_11_inst -master sg13g2_IOPadIn
place_pad -row IO_SOUTH -location [calc_horizontal_pad_location 7 $PAD_PER_SIDE $IO_LENGTH $IO_WIDTH $BONDPAD_SIZE $SEALRING_OFFSET] sg13g2_IOPadIn_b_10_inst -master sg13g2_IOPadIn
place_pad -row IO_SOUTH -location [calc_horizontal_pad_location 8 $PAD_PER_SIDE $IO_LENGTH $IO_WIDTH $BONDPAD_SIZE $SEALRING_OFFSET] sg13g2_IOPadIn_b_9_inst -master sg13g2_IOPadIn
place_pad -row IO_SOUTH -location [calc_horizontal_pad_location 9 $PAD_PER_SIDE $IO_LENGTH $IO_WIDTH $BONDPAD_SIZE $SEALRING_OFFSET] sg13g2_IOPadIn_b_8_inst -master sg13g2_IOPadIn
place_pad -row IO_SOUTH -location [calc_horizontal_pad_location 10 $PAD_PER_SIDE $IO_LENGTH $IO_WIDTH $BONDPAD_SIZE $SEALRING_OFFSET] sg13g2_IOPadIn_b_7_inst -master sg13g2_IOPadIn
place_pad -row IO_SOUTH -location [calc_horizontal_pad_location 11 $PAD_PER_SIDE $IO_LENGTH $IO_WIDTH $BONDPAD_SIZE $SEALRING_OFFSET] sg13g2_IOPadIn_b_6_inst -master sg13g2_IOPadIn
place_pad -row IO_SOUTH -location [calc_horizontal_pad_location 12 $PAD_PER_SIDE $IO_LENGTH $IO_WIDTH $BONDPAD_SIZE $SEALRING_OFFSET] sg13g2_IOPadIn_b_5_inst -master sg13g2_IOPadIn
place_pad -row IO_SOUTH -location [calc_horizontal_pad_location 13 $PAD_PER_SIDE $IO_LENGTH $IO_WIDTH $BONDPAD_SIZE $SEALRING_OFFSET] sg13g2_IOPadIn_b_4_inst -master sg13g2_IOPadIn
place_pad -row IO_SOUTH -location [calc_horizontal_pad_location 14 $PAD_PER_SIDE $IO_LENGTH $IO_WIDTH $BONDPAD_SIZE $SEALRING_OFFSET] sg13g2_IOPadIn_b_3_inst -master sg13g2_IOPadIn
place_pad -row IO_SOUTH -location [calc_horizontal_pad_location 15 $PAD_PER_SIDE $IO_LENGTH $IO_WIDTH $BONDPAD_SIZE $SEALRING_OFFSET] sg13g2_IOPadIn_b_2_inst -master sg13g2_IOPadIn
place_pad -row IO_SOUTH -location [calc_horizontal_pad_location 16 $PAD_PER_SIDE $IO_LENGTH $IO_WIDTH $BONDPAD_SIZE $SEALRING_OFFSET] sg13g2_IOPadIn_b_1_inst -master sg13g2_IOPadIn
place_pad -row IO_SOUTH -location [calc_horizontal_pad_location 17 $PAD_PER_SIDE $IO_LENGTH $IO_WIDTH $BONDPAD_SIZE $SEALRING_OFFSET] sg13g2_IOPadIn_b_0_inst -master sg13g2_IOPadIn
place_pad -row IO_SOUTH -location [calc_horizontal_pad_location 18 $PAD_PER_SIDE $IO_LENGTH $IO_WIDTH $BONDPAD_SIZE $SEALRING_OFFSET] sg13g2_IOPadOut16mA_ready_in_inst -master sg13g2_IOPadOut16mA
place_pad -row IO_SOUTH -location [calc_horizontal_pad_location 19 $PAD_PER_SIDE $IO_LENGTH $IO_WIDTH $BONDPAD_SIZE $SEALRING_OFFSET] sg13g2_IOPadOut16mA_valid_out_inst -master sg13g2_IOPadOut16mA
place_pad -row IO_SOUTH -location [calc_horizontal_pad_location 20 $PAD_PER_SIDE $IO_LENGTH $IO_WIDTH $BONDPAD_SIZE $SEALRING_OFFSET] sg13g2_IOPadOut16mA_result_39_inst -master sg13g2_IOPadOut16mA

# -------- IO_EAST --------
place_pad -row IO_EAST -location [calc_vertical_pad_location 0 $PAD_PER_SIDE $IO_LENGTH $IO_WIDTH $BONDPAD_SIZE $SEALRING_OFFSET] sg13g2_IOPadVdd_east -master sg13g2_IOPadVdd
place_pad -row IO_EAST -location [calc_vertical_pad_location 1 $PAD_PER_SIDE $IO_LENGTH $IO_WIDTH $BONDPAD_SIZE $SEALRING_OFFSET] sg13g2_IOPadOut16mA_result_38_inst -master sg13g2_IOPadOut16mA
place_pad -row IO_EAST -location [calc_vertical_pad_location 2 $PAD_PER_SIDE $IO_LENGTH $IO_WIDTH $BONDPAD_SIZE $SEALRING_OFFSET] sg13g2_IOPadOut16mA_result_37_inst -master sg13g2_IOPadOut16mA
place_pad -row IO_EAST -location [calc_vertical_pad_location 3 $PAD_PER_SIDE $IO_LENGTH $IO_WIDTH $BONDPAD_SIZE $SEALRING_OFFSET] sg13g2_IOPadOut16mA_result_36_inst -master sg13g2_IOPadOut16mA
place_pad -row IO_EAST -location [calc_vertical_pad_location 4 $PAD_PER_SIDE $IO_LENGTH $IO_WIDTH $BONDPAD_SIZE $SEALRING_OFFSET] sg13g2_IOPadOut16mA_result_35_inst -master sg13g2_IOPadOut16mA
place_pad -row IO_EAST -location [calc_vertical_pad_location 5 $PAD_PER_SIDE $IO_LENGTH $IO_WIDTH $BONDPAD_SIZE $SEALRING_OFFSET] sg13g2_IOPadOut16mA_result_34_inst -master sg13g2_IOPadOut16mA
place_pad -row IO_EAST -location [calc_vertical_pad_location 6 $PAD_PER_SIDE $IO_LENGTH $IO_WIDTH $BONDPAD_SIZE $SEALRING_OFFSET] sg13g2_IOPadOut16mA_result_33_inst -master sg13g2_IOPadOut16mA
place_pad -row IO_EAST -location [calc_vertical_pad_location 7 $PAD_PER_SIDE $IO_LENGTH $IO_WIDTH $BONDPAD_SIZE $SEALRING_OFFSET] sg13g2_IOPadOut16mA_result_32_inst -master sg13g2_IOPadOut16mA
place_pad -row IO_EAST -location [calc_vertical_pad_location 8 $PAD_PER_SIDE $IO_LENGTH $IO_WIDTH $BONDPAD_SIZE $SEALRING_OFFSET] sg13g2_IOPadOut16mA_result_31_inst -master sg13g2_IOPadOut16mA
place_pad -row IO_EAST -location [calc_vertical_pad_location 9 $PAD_PER_SIDE $IO_LENGTH $IO_WIDTH $BONDPAD_SIZE $SEALRING_OFFSET] sg13g2_IOPadOut16mA_result_30_inst -master sg13g2_IOPadOut16mA
place_pad -row IO_EAST -location [calc_vertical_pad_location 10 $PAD_PER_SIDE $IO_LENGTH $IO_WIDTH $BONDPAD_SIZE $SEALRING_OFFSET] sg13g2_IOPadOut16mA_result_29_inst -master sg13g2_IOPadOut16mA
place_pad -row IO_EAST -location [calc_vertical_pad_location 11 $PAD_PER_SIDE $IO_LENGTH $IO_WIDTH $BONDPAD_SIZE $SEALRING_OFFSET] sg13g2_IOPadOut16mA_result_28_inst -master sg13g2_IOPadOut16mA
place_pad -row IO_EAST -location [calc_vertical_pad_location 12 $PAD_PER_SIDE $IO_LENGTH $IO_WIDTH $BONDPAD_SIZE $SEALRING_OFFSET] sg13g2_IOPadOut16mA_result_27_inst -master sg13g2_IOPadOut16mA
place_pad -row IO_EAST -location [calc_vertical_pad_location 13 $PAD_PER_SIDE $IO_LENGTH $IO_WIDTH $BONDPAD_SIZE $SEALRING_OFFSET] sg13g2_IOPadOut16mA_result_26_inst -master sg13g2_IOPadOut16mA
place_pad -row IO_EAST -location [calc_vertical_pad_location 14 $PAD_PER_SIDE $IO_LENGTH $IO_WIDTH $BONDPAD_SIZE $SEALRING_OFFSET] sg13g2_IOPadOut16mA_result_25_inst -master sg13g2_IOPadOut16mA
place_pad -row IO_EAST -location [calc_vertical_pad_location 15 $PAD_PER_SIDE $IO_LENGTH $IO_WIDTH $BONDPAD_SIZE $SEALRING_OFFSET] sg13g2_IOPadOut16mA_result_24_inst -master sg13g2_IOPadOut16mA
place_pad -row IO_EAST -location [calc_vertical_pad_location 16 $PAD_PER_SIDE $IO_LENGTH $IO_WIDTH $BONDPAD_SIZE $SEALRING_OFFSET] sg13g2_IOPadOut16mA_result_23_inst -master sg13g2_IOPadOut16mA
place_pad -row IO_EAST -location [calc_vertical_pad_location 17 $PAD_PER_SIDE $IO_LENGTH $IO_WIDTH $BONDPAD_SIZE $SEALRING_OFFSET] sg13g2_IOPadOut16mA_result_22_inst -master sg13g2_IOPadOut16mA
place_pad -row IO_EAST -location [calc_vertical_pad_location 18 $PAD_PER_SIDE $IO_LENGTH $IO_WIDTH $BONDPAD_SIZE $SEALRING_OFFSET] sg13g2_IOPadOut16mA_result_21_inst -master sg13g2_IOPadOut16mA
place_pad -row IO_EAST -location [calc_vertical_pad_location 19 $PAD_PER_SIDE $IO_LENGTH $IO_WIDTH $BONDPAD_SIZE $SEALRING_OFFSET] sg13g2_IOPadOut16mA_result_20_inst -master sg13g2_IOPadOut16mA
place_pad -row IO_EAST -location [calc_vertical_pad_location 20 $PAD_PER_SIDE $IO_LENGTH $IO_WIDTH $BONDPAD_SIZE $SEALRING_OFFSET] sg13g2_IOPadOut16mA_result_19_inst -master sg13g2_IOPadOut16mA

# -------- IO_WEST --------
place_pad -row IO_WEST -location [calc_vertical_pad_location 0 $PAD_PER_SIDE $IO_LENGTH $IO_WIDTH $BONDPAD_SIZE $SEALRING_OFFSET] sg13g2_IOPadVss_west -master sg13g2_IOPadVss
place_pad -row IO_WEST -location [calc_vertical_pad_location 1 $PAD_PER_SIDE $IO_LENGTH $IO_WIDTH $BONDPAD_SIZE $SEALRING_OFFSET] sg13g2_IOPadOut16mA_result_18_inst -master sg13g2_IOPadOut16mA
place_pad -row IO_WEST -location [calc_vertical_pad_location 2 $PAD_PER_SIDE $IO_LENGTH $IO_WIDTH $BONDPAD_SIZE $SEALRING_OFFSET] sg13g2_IOPadOut16mA_result_17_inst -master sg13g2_IOPadOut16mA
place_pad -row IO_WEST -location [calc_vertical_pad_location 3 $PAD_PER_SIDE $IO_LENGTH $IO_WIDTH $BONDPAD_SIZE $SEALRING_OFFSET] sg13g2_IOPadOut16mA_result_16_inst -master sg13g2_IOPadOut16mA
place_pad -row IO_WEST -location [calc_vertical_pad_location 4 $PAD_PER_SIDE $IO_LENGTH $IO_WIDTH $BONDPAD_SIZE $SEALRING_OFFSET] sg13g2_IOPadOut16mA_result_15_inst -master sg13g2_IOPadOut16mA
place_pad -row IO_WEST -location [calc_vertical_pad_location 5 $PAD_PER_SIDE $IO_LENGTH $IO_WIDTH $BONDPAD_SIZE $SEALRING_OFFSET] sg13g2_IOPadOut16mA_result_14_inst -master sg13g2_IOPadOut16mA
place_pad -row IO_WEST -location [calc_vertical_pad_location 6 $PAD_PER_SIDE $IO_LENGTH $IO_WIDTH $BONDPAD_SIZE $SEALRING_OFFSET] sg13g2_IOPadOut16mA_result_13_inst -master sg13g2_IOPadOut16mA
place_pad -row IO_WEST -location [calc_vertical_pad_location 7 $PAD_PER_SIDE $IO_LENGTH $IO_WIDTH $BONDPAD_SIZE $SEALRING_OFFSET] sg13g2_IOPadOut16mA_result_12_inst -master sg13g2_IOPadOut16mA
place_pad -row IO_WEST -location [calc_vertical_pad_location 8 $PAD_PER_SIDE $IO_LENGTH $IO_WIDTH $BONDPAD_SIZE $SEALRING_OFFSET] sg13g2_IOPadOut16mA_result_11_inst -master sg13g2_IOPadOut16mA
place_pad -row IO_WEST -location [calc_vertical_pad_location 9 $PAD_PER_SIDE $IO_LENGTH $IO_WIDTH $BONDPAD_SIZE $SEALRING_OFFSET] sg13g2_IOPadOut16mA_result_10_inst -master sg13g2_IOPadOut16mA
place_pad -row IO_WEST -location [calc_vertical_pad_location 10 $PAD_PER_SIDE $IO_LENGTH $IO_WIDTH $BONDPAD_SIZE $SEALRING_OFFSET] sg13g2_IOPadOut16mA_result_9_inst -master sg13g2_IOPadOut16mA
place_pad -row IO_WEST -location [calc_vertical_pad_location 11 $PAD_PER_SIDE $IO_LENGTH $IO_WIDTH $BONDPAD_SIZE $SEALRING_OFFSET] sg13g2_IOPadOut16mA_result_8_inst -master sg13g2_IOPadOut16mA
place_pad -row IO_WEST -location [calc_vertical_pad_location 12 $PAD_PER_SIDE $IO_LENGTH $IO_WIDTH $BONDPAD_SIZE $SEALRING_OFFSET] sg13g2_IOPadOut16mA_result_7_inst -master sg13g2_IOPadOut16mA
place_pad -row IO_WEST -location [calc_vertical_pad_location 13 $PAD_PER_SIDE $IO_LENGTH $IO_WIDTH $BONDPAD_SIZE $SEALRING_OFFSET] sg13g2_IOPadOut16mA_result_6_inst -master sg13g2_IOPadOut16mA
place_pad -row IO_WEST -location [calc_vertical_pad_location 14 $PAD_PER_SIDE $IO_LENGTH $IO_WIDTH $BONDPAD_SIZE $SEALRING_OFFSET] sg13g2_IOPadOut16mA_result_5_inst -master sg13g2_IOPadOut16mA
place_pad -row IO_WEST -location [calc_vertical_pad_location 15 $PAD_PER_SIDE $IO_LENGTH $IO_WIDTH $BONDPAD_SIZE $SEALRING_OFFSET] sg13g2_IOPadOut16mA_result_4_inst -master sg13g2_IOPadOut16mA
place_pad -row IO_WEST -location [calc_vertical_pad_location 16 $PAD_PER_SIDE $IO_LENGTH $IO_WIDTH $BONDPAD_SIZE $SEALRING_OFFSET] sg13g2_IOPadOut16mA_result_3_inst -master sg13g2_IOPadOut16mA
place_pad -row IO_WEST -location [calc_vertical_pad_location 17 $PAD_PER_SIDE $IO_LENGTH $IO_WIDTH $BONDPAD_SIZE $SEALRING_OFFSET] sg13g2_IOPadOut16mA_result_2_inst -master sg13g2_IOPadOut16mA
place_pad -row IO_WEST -location [calc_vertical_pad_location 18 $PAD_PER_SIDE $IO_LENGTH $IO_WIDTH $BONDPAD_SIZE $SEALRING_OFFSET] sg13g2_IOPadOut16mA_result_1_inst -master sg13g2_IOPadOut16mA
place_pad -row IO_WEST -location [calc_vertical_pad_location 19 $PAD_PER_SIDE $IO_LENGTH $IO_WIDTH $BONDPAD_SIZE $SEALRING_OFFSET] sg13g2_IOPadOut16mA_result_0_inst -master sg13g2_IOPadOut16mA

# =============================================
# Corners, fillers, bondpads, cleanup
# =============================================
place_corners sg13g2_Corner

set iofill {
  sg13g2_Filler10000
  sg13g2_Filler4000
  sg13g2_Filler2000
  sg13g2_Filler1000
  sg13g2_Filler400
  sg13g2_Filler200
}

place_io_fill -row IO_NORTH {*}$iofill
place_io_fill -row IO_SOUTH {*}$iofill
place_io_fill -row IO_WEST  {*}$iofill
place_io_fill -row IO_EAST  {*}$iofill

connect_by_abutment
place_bondpad -bond bondpad_70x70 sg13g2_IOPad* -offset {9.0 -70.0}

remove_io_rows
