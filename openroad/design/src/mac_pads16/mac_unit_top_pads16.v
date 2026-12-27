// mac_unit_top_pads16.v - IHP SG13G2 pad ring around the Cadence-flow 16-bit MAC
// (W=16, ACC_W=40, SIGNED=1). 37 input pads + 42 output pads; power pads are
// created by pad.tcl (place_pad -master).
module mac_unit_top_pads16 (
    input  wire clk_pad,
    input  wire rst_n_pad,
    input  wire valid_in_pad,
    input  wire clear_acc_pad,
    input  wire ready_out_pad,
    input  wire a_15_pad,
    input  wire a_14_pad,
    input  wire a_13_pad,
    input  wire a_12_pad,
    input  wire a_11_pad,
    input  wire a_10_pad,
    input  wire a_9_pad,
    input  wire a_8_pad,
    input  wire a_7_pad,
    input  wire a_6_pad,
    input  wire a_5_pad,
    input  wire a_4_pad,
    input  wire a_3_pad,
    input  wire a_2_pad,
    input  wire a_1_pad,
    input  wire a_0_pad,
    input  wire b_15_pad,
    input  wire b_14_pad,
    input  wire b_13_pad,
    input  wire b_12_pad,
    input  wire b_11_pad,
    input  wire b_10_pad,
    input  wire b_9_pad,
    input  wire b_8_pad,
    input  wire b_7_pad,
    input  wire b_6_pad,
    input  wire b_5_pad,
    input  wire b_4_pad,
    input  wire b_3_pad,
    input  wire b_2_pad,
    input  wire b_1_pad,
    input  wire b_0_pad,
    output wire ready_in_pad,
    output wire valid_out_pad,
    output wire result_39_pad,
    output wire result_38_pad,
    output wire result_37_pad,
    output wire result_36_pad,
    output wire result_35_pad,
    output wire result_34_pad,
    output wire result_33_pad,
    output wire result_32_pad,
    output wire result_31_pad,
    output wire result_30_pad,
    output wire result_29_pad,
    output wire result_28_pad,
    output wire result_27_pad,
    output wire result_26_pad,
    output wire result_25_pad,
    output wire result_24_pad,
    output wire result_23_pad,
    output wire result_22_pad,
    output wire result_21_pad,
    output wire result_20_pad,
    output wire result_19_pad,
    output wire result_18_pad,
    output wire result_17_pad,
    output wire result_16_pad,
    output wire result_15_pad,
    output wire result_14_pad,
    output wire result_13_pad,
    output wire result_12_pad,
    output wire result_11_pad,
    output wire result_10_pad,
    output wire result_9_pad,
    output wire result_8_pad,
    output wire result_7_pad,
    output wire result_6_pad,
    output wire result_5_pad,
    output wire result_4_pad,
    output wire result_3_pad,
    output wire result_2_pad,
    output wire result_1_pad,
    output wire result_0_pad
);
  wire clk, rst_n, valid_in, clear_acc, ready_out, ready_in, valid_out;
  wire [15:0] a, b;
  wire [39:0] result;
  sg13g2_IOPadIn     sg13g2_IOPadIn_clk_inst     (.pad(clk_pad), .p2c(clk));
  sg13g2_IOPadIn     sg13g2_IOPadIn_rst_n_inst     (.pad(rst_n_pad), .p2c(rst_n));
  sg13g2_IOPadIn     sg13g2_IOPadIn_valid_in_inst     (.pad(valid_in_pad), .p2c(valid_in));
  sg13g2_IOPadIn     sg13g2_IOPadIn_clear_acc_inst     (.pad(clear_acc_pad), .p2c(clear_acc));
  sg13g2_IOPadIn     sg13g2_IOPadIn_ready_out_inst     (.pad(ready_out_pad), .p2c(ready_out));
  sg13g2_IOPadIn     sg13g2_IOPadIn_a_15_inst     (.pad(a_15_pad), .p2c(a[15]));
  sg13g2_IOPadIn     sg13g2_IOPadIn_a_14_inst     (.pad(a_14_pad), .p2c(a[14]));
  sg13g2_IOPadIn     sg13g2_IOPadIn_a_13_inst     (.pad(a_13_pad), .p2c(a[13]));
  sg13g2_IOPadIn     sg13g2_IOPadIn_a_12_inst     (.pad(a_12_pad), .p2c(a[12]));
  sg13g2_IOPadIn     sg13g2_IOPadIn_a_11_inst     (.pad(a_11_pad), .p2c(a[11]));
  sg13g2_IOPadIn     sg13g2_IOPadIn_a_10_inst     (.pad(a_10_pad), .p2c(a[10]));
  sg13g2_IOPadIn     sg13g2_IOPadIn_a_9_inst     (.pad(a_9_pad), .p2c(a[9]));
  sg13g2_IOPadIn     sg13g2_IOPadIn_a_8_inst     (.pad(a_8_pad), .p2c(a[8]));
  sg13g2_IOPadIn     sg13g2_IOPadIn_a_7_inst     (.pad(a_7_pad), .p2c(a[7]));
  sg13g2_IOPadIn     sg13g2_IOPadIn_a_6_inst     (.pad(a_6_pad), .p2c(a[6]));
  sg13g2_IOPadIn     sg13g2_IOPadIn_a_5_inst     (.pad(a_5_pad), .p2c(a[5]));
  sg13g2_IOPadIn     sg13g2_IOPadIn_a_4_inst     (.pad(a_4_pad), .p2c(a[4]));
  sg13g2_IOPadIn     sg13g2_IOPadIn_a_3_inst     (.pad(a_3_pad), .p2c(a[3]));
  sg13g2_IOPadIn     sg13g2_IOPadIn_a_2_inst     (.pad(a_2_pad), .p2c(a[2]));
  sg13g2_IOPadIn     sg13g2_IOPadIn_a_1_inst     (.pad(a_1_pad), .p2c(a[1]));
  sg13g2_IOPadIn     sg13g2_IOPadIn_a_0_inst     (.pad(a_0_pad), .p2c(a[0]));
  sg13g2_IOPadIn     sg13g2_IOPadIn_b_15_inst     (.pad(b_15_pad), .p2c(b[15]));
  sg13g2_IOPadIn     sg13g2_IOPadIn_b_14_inst     (.pad(b_14_pad), .p2c(b[14]));
  sg13g2_IOPadIn     sg13g2_IOPadIn_b_13_inst     (.pad(b_13_pad), .p2c(b[13]));
  sg13g2_IOPadIn     sg13g2_IOPadIn_b_12_inst     (.pad(b_12_pad), .p2c(b[12]));
  sg13g2_IOPadIn     sg13g2_IOPadIn_b_11_inst     (.pad(b_11_pad), .p2c(b[11]));
  sg13g2_IOPadIn     sg13g2_IOPadIn_b_10_inst     (.pad(b_10_pad), .p2c(b[10]));
  sg13g2_IOPadIn     sg13g2_IOPadIn_b_9_inst     (.pad(b_9_pad), .p2c(b[9]));
  sg13g2_IOPadIn     sg13g2_IOPadIn_b_8_inst     (.pad(b_8_pad), .p2c(b[8]));
  sg13g2_IOPadIn     sg13g2_IOPadIn_b_7_inst     (.pad(b_7_pad), .p2c(b[7]));
  sg13g2_IOPadIn     sg13g2_IOPadIn_b_6_inst     (.pad(b_6_pad), .p2c(b[6]));
  sg13g2_IOPadIn     sg13g2_IOPadIn_b_5_inst     (.pad(b_5_pad), .p2c(b[5]));
  sg13g2_IOPadIn     sg13g2_IOPadIn_b_4_inst     (.pad(b_4_pad), .p2c(b[4]));
  sg13g2_IOPadIn     sg13g2_IOPadIn_b_3_inst     (.pad(b_3_pad), .p2c(b[3]));
  sg13g2_IOPadIn     sg13g2_IOPadIn_b_2_inst     (.pad(b_2_pad), .p2c(b[2]));
  sg13g2_IOPadIn     sg13g2_IOPadIn_b_1_inst     (.pad(b_1_pad), .p2c(b[1]));
  sg13g2_IOPadIn     sg13g2_IOPadIn_b_0_inst     (.pad(b_0_pad), .p2c(b[0]));
  sg13g2_IOPadOut16mA sg13g2_IOPadOut16mA_ready_in_inst (.pad(ready_in_pad), .c2p(ready_in));
  sg13g2_IOPadOut16mA sg13g2_IOPadOut16mA_valid_out_inst (.pad(valid_out_pad), .c2p(valid_out));
  sg13g2_IOPadOut16mA sg13g2_IOPadOut16mA_result_39_inst (.pad(result_39_pad), .c2p(result[39]));
  sg13g2_IOPadOut16mA sg13g2_IOPadOut16mA_result_38_inst (.pad(result_38_pad), .c2p(result[38]));
  sg13g2_IOPadOut16mA sg13g2_IOPadOut16mA_result_37_inst (.pad(result_37_pad), .c2p(result[37]));
  sg13g2_IOPadOut16mA sg13g2_IOPadOut16mA_result_36_inst (.pad(result_36_pad), .c2p(result[36]));
  sg13g2_IOPadOut16mA sg13g2_IOPadOut16mA_result_35_inst (.pad(result_35_pad), .c2p(result[35]));
  sg13g2_IOPadOut16mA sg13g2_IOPadOut16mA_result_34_inst (.pad(result_34_pad), .c2p(result[34]));
  sg13g2_IOPadOut16mA sg13g2_IOPadOut16mA_result_33_inst (.pad(result_33_pad), .c2p(result[33]));
  sg13g2_IOPadOut16mA sg13g2_IOPadOut16mA_result_32_inst (.pad(result_32_pad), .c2p(result[32]));
  sg13g2_IOPadOut16mA sg13g2_IOPadOut16mA_result_31_inst (.pad(result_31_pad), .c2p(result[31]));
  sg13g2_IOPadOut16mA sg13g2_IOPadOut16mA_result_30_inst (.pad(result_30_pad), .c2p(result[30]));
  sg13g2_IOPadOut16mA sg13g2_IOPadOut16mA_result_29_inst (.pad(result_29_pad), .c2p(result[29]));
  sg13g2_IOPadOut16mA sg13g2_IOPadOut16mA_result_28_inst (.pad(result_28_pad), .c2p(result[28]));
  sg13g2_IOPadOut16mA sg13g2_IOPadOut16mA_result_27_inst (.pad(result_27_pad), .c2p(result[27]));
  sg13g2_IOPadOut16mA sg13g2_IOPadOut16mA_result_26_inst (.pad(result_26_pad), .c2p(result[26]));
  sg13g2_IOPadOut16mA sg13g2_IOPadOut16mA_result_25_inst (.pad(result_25_pad), .c2p(result[25]));
  sg13g2_IOPadOut16mA sg13g2_IOPadOut16mA_result_24_inst (.pad(result_24_pad), .c2p(result[24]));
  sg13g2_IOPadOut16mA sg13g2_IOPadOut16mA_result_23_inst (.pad(result_23_pad), .c2p(result[23]));
  sg13g2_IOPadOut16mA sg13g2_IOPadOut16mA_result_22_inst (.pad(result_22_pad), .c2p(result[22]));
  sg13g2_IOPadOut16mA sg13g2_IOPadOut16mA_result_21_inst (.pad(result_21_pad), .c2p(result[21]));
  sg13g2_IOPadOut16mA sg13g2_IOPadOut16mA_result_20_inst (.pad(result_20_pad), .c2p(result[20]));
  sg13g2_IOPadOut16mA sg13g2_IOPadOut16mA_result_19_inst (.pad(result_19_pad), .c2p(result[19]));
  sg13g2_IOPadOut16mA sg13g2_IOPadOut16mA_result_18_inst (.pad(result_18_pad), .c2p(result[18]));
  sg13g2_IOPadOut16mA sg13g2_IOPadOut16mA_result_17_inst (.pad(result_17_pad), .c2p(result[17]));
  sg13g2_IOPadOut16mA sg13g2_IOPadOut16mA_result_16_inst (.pad(result_16_pad), .c2p(result[16]));
  sg13g2_IOPadOut16mA sg13g2_IOPadOut16mA_result_15_inst (.pad(result_15_pad), .c2p(result[15]));
  sg13g2_IOPadOut16mA sg13g2_IOPadOut16mA_result_14_inst (.pad(result_14_pad), .c2p(result[14]));
  sg13g2_IOPadOut16mA sg13g2_IOPadOut16mA_result_13_inst (.pad(result_13_pad), .c2p(result[13]));
  sg13g2_IOPadOut16mA sg13g2_IOPadOut16mA_result_12_inst (.pad(result_12_pad), .c2p(result[12]));
  sg13g2_IOPadOut16mA sg13g2_IOPadOut16mA_result_11_inst (.pad(result_11_pad), .c2p(result[11]));
  sg13g2_IOPadOut16mA sg13g2_IOPadOut16mA_result_10_inst (.pad(result_10_pad), .c2p(result[10]));
  sg13g2_IOPadOut16mA sg13g2_IOPadOut16mA_result_9_inst (.pad(result_9_pad), .c2p(result[9]));
  sg13g2_IOPadOut16mA sg13g2_IOPadOut16mA_result_8_inst (.pad(result_8_pad), .c2p(result[8]));
  sg13g2_IOPadOut16mA sg13g2_IOPadOut16mA_result_7_inst (.pad(result_7_pad), .c2p(result[7]));
  sg13g2_IOPadOut16mA sg13g2_IOPadOut16mA_result_6_inst (.pad(result_6_pad), .c2p(result[6]));
  sg13g2_IOPadOut16mA sg13g2_IOPadOut16mA_result_5_inst (.pad(result_5_pad), .c2p(result[5]));
  sg13g2_IOPadOut16mA sg13g2_IOPadOut16mA_result_4_inst (.pad(result_4_pad), .c2p(result[4]));
  sg13g2_IOPadOut16mA sg13g2_IOPadOut16mA_result_3_inst (.pad(result_3_pad), .c2p(result[3]));
  sg13g2_IOPadOut16mA sg13g2_IOPadOut16mA_result_2_inst (.pad(result_2_pad), .c2p(result[2]));
  sg13g2_IOPadOut16mA sg13g2_IOPadOut16mA_result_1_inst (.pad(result_1_pad), .c2p(result[1]));
  sg13g2_IOPadOut16mA sg13g2_IOPadOut16mA_result_0_inst (.pad(result_0_pad), .c2p(result[0]));
  mac_unit #(.W(16), .ACC_W(40), .SIGNED(1)) u_mac (
    .clk(clk), .rst_n(rst_n), .valid_in(valid_in), .ready_in(ready_in),
    .clear_acc(clear_acc), .a(a), .b(b),
    .valid_out(valid_out), .ready_out(ready_out), .result(result));
endmodule
