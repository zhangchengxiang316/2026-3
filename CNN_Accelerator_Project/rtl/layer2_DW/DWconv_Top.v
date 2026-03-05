// 路径: rtl/layer2_dw/DWconv_Top.v
module DWconv_Top (
    input clk,
    input rst_b,
    input en,
    
    // 来自 Layer 1 的输入
    input [7:0] pixel_in,
    input [4:0] cnt_in,
    input [3:0] pos_in,
    input [0:71] weight_in, // 预取的 9 个权重
    
    // 输出给下一层 (PWConv)
    output [7:0] dw_pixel_out,
    output [4:0] dw_cnt_out,
    output [3:0] dw_pos_out,
    output dw_valid_out
);

    // --- 内部信号 ---
    wire [0:71] window_pixels;
    wire buffer_valid;
    wire signed [31:0] bias_wire;
    wire signed [31:0] compute_out;
    wire compute_valid;

    // 1. 行缓存：把像素流变成 3x3 窗口
    DWconv_LineBuffer u_linebuffer (
        .clk(clk), .rst_b(rst_b), .en(en),
        .din(pixel_in),
        .pos_in(pos_in),
        .dout(window_pixels),
        .valid_out(buffer_valid)
    );

    // 2. 偏置选择：根据当前通道选 bias
    DWconv_BiasSelector u_bias_sel (
        .clk(clk), .rst_b(rst_b), .en(en),
        .cnt_in(cnt_in),
        .select_bias(bias_wire)
    );

    // 3. 计算单元：9x9 乘加树
    DWconv_Compute u_compute (
        .clk(clk), .rst_b(rst_b), .en(buffer_valid),
        .window_pixels(window_pixels),
        .weights(weight_in),
        .bias(bias_wire),
        .data_out(compute_out),
        .valid_out(compute_valid)
    );

    // 4. 后处理：缩放、激活、对齐
    DWconv_RescaleReLu u_post_process (
        .clk(clk), .rst_b(rst_b), .en(compute_valid),
        .data_in(compute_out),
        .cnt_in(cnt_in), // 这里建议用经过计算延迟对齐后的 cnt
        .pos_in(pos_in),
        .cnt_out(dw_cnt_out),
        .pos_out(dw_pos_out),
        .data_out(dw_pixel_out),
        .valid_out(dw_valid_out)
    );

endmodule