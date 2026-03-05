// 路径: rtl/layer3_pw/PWconv_Top.v
module PWconv_Top (
    input clk,
    input rst_b,
    input en,
    input [7:0] pixel_in,
    input [4:0] cnt_in,
    
    output [7:0] final_pixel,
    output final_valid
);

    // 内部连线
    wire [255:0] weights;
    wire [31:0]  bias;
    wire is_first, is_last, acc_en;
    wire [31:0]  raw_sum;
    wire sum_valid;

    // 1. 控制器
    PWconv_Controller u_ctrl (
        .clk(clk), .rst_b(rst_b), .en(en),
        .cnt_in(cnt_in),
        .is_first_ch(is_first), .is_last_ch(is_last),
        .acc_en(acc_en)
    );

    // 2. 权重与偏置选择器 (使用你之前的 SRAM 模块)
    // 假设目前只算一个输出通道，地址固定为 0
    PWconv_WeightSelector u_w_sel (
        .clk(clk), 
        .rst_b(rst_b), 
        .en(en),
        .out_ch_idx(5'd0),           // ?????? out_ch_idx
        .selected_weight(weights)    // ?????? selected_weight
    );

    PWconv_BiasSelector u_b_sel (
        .clk(clk), 
        .rst_b(rst_b), 
        .en(en),
        .out_ch_idx(5'd0),           // ?????? out_ch_idx
        .bias(bias)                  // ?????? bias
    );

    // 3. 计算单元
    PWconv_Compute_Stream u_compute (
        .clk(clk), .rst_b(rst_b), .en(acc_en),
        .data_in(pixel_in), .weight_bundle(weights), .bias_in(bias),
        .in_ch_idx(cnt_in), .is_first(is_first), .is_last(is_last),
        .data_out(raw_sum), .valid_out(sum_valid)
    );

    // 4. 激活与量化 (PW 层 Rescale)
    RescaleReLu #(
        .M0(8'sd69), .N(8'd13)
    ) u_rescale (
        .clk(clk), .rst_b(rst_b), .en(sum_valid),
        .data_in(raw_sum),
        .data_out(final_pixel)
    );

    assign final_valid = sum_valid;

endmodule
