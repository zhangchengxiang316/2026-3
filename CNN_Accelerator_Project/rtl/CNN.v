// ??: rtl/CNN.v
module CNN (
    input clk,
    input rst_b,
    input en,
    input [0:30*10*8-1] mem, // ??????
    output valid,
    output [31:0] float_out0,
    output [31:0] float_out1
);

    // --- 1. ?????? ---
    // Layer 1 -> Layer 2
    wire [7:0] data_l1;
    wire [4:0] cnt_l1;
    wire [3:0] pos_l1;
    wire [0:71] dw_weight_wire; // ????? 72? (9*8)
    wire valid_l1;

    // Layer 2 -> Layer 3
    wire [7:0] data_l2;
    wire [4:0] cnt_l2;
    wire [3:0] pos_l2;
    wire valid_l2;

    // Layer 3 -> PostProcess
    wire [7:0] data_l3;
    wire valid_l3;

    // ??????? CNN_DataController ???????
    // ?? Conv_Layer1_Top ?????????????

    // --- 2. Layer 1: Conv (???) ---
    // ?????? cnt_in/pos_in?????????
    Conv_Layer1_Top u_layer1 (
        .clk(clk),
        .rst_b(rst_b),
        .en(en),
        .image_mem(mem),         // ?????? image_mem
        .data_out(data_l1),      // ?????? data_out
        .cnt_out(cnt_l1),        // ?????? cnt_out
        .pos_out(pos_l1),        // ?????? pos_out
        .dw_weight(dw_weight_wire), // ?????? dw_weight
        .valid_out(valid_l1)     // ?????? valid_out
    );

    // --- 3. Layer 2: DWconv (?????) ---
    // ??: ?? L1 ????????
    DWconv_Top u_layer2 (
        .clk(clk),
        .rst_b(rst_b),
        .en(valid_l1),           // ?? L1 ???????
        .pixel_in(data_l1),
        .cnt_in(cnt_l1),
        .pos_in(pos_l1),
        .weight_in(dw_weight_wire),
        .dw_pixel_out(data_l2),
        .dw_cnt_out(cnt_l2),
        .dw_pos_out(pos_l2),
        .dw_valid_out(valid_l2)
    );

    // --- 4. Layer 3: PWconv (?????) ---
    // ??: ?? L2 ??
    PWconv_Top u_layer3 (
        .clk(clk),
        .rst_b(rst_b),
        .en(valid_l2),           // ?? L2 ???????
        .pixel_in(data_l2),
        .cnt_in(cnt_l2),
        .final_pixel(data_l3),
        .final_valid(valid_l3)
    );

    // --- 5. PostProcess (???) ---
    // ??: ?? L3 ??????
    PostProcess u_post (
        .clk(clk),
        .rst_b(rst_b),
        .en(valid_l3),
        .cnt_in(cnt_l2),         // ?? L2 ?????????
        .pos_in(pos_l2),
        .data_in(data_l3),
        .valid(valid),
        .float_out0(float_out0),
        .float_out1(float_out1)
    );

endmodule