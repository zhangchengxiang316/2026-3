// 路径: rtl/layer1_conv/Conv_Layer1_Top.v
module Conv_Layer1_Top (
    input clk,
    input rst_b,
    input en,
    input [0:30*10*8-1] image_mem, // 原始 30x10 图像数据
    
    // 输出给下一层 (DWConv)
    output [7:0] data_out,         // 激活后的像素流
    output [4:0] cnt_out,          // 当前通道号 (0-31)
    output [3:0] pos_out,          // 当前位置号 (0-8)
    output [0:9*8-1] dw_weight,    // 预读给下一层的 DW 权重
    output valid_out               // 标志当前输出数据有效
);

    // --- 1. 内部连线 ---
    wire [4:0] cnt_wire;
    wire [3:0] pos_wire;
    wire [6:0] inner_cnt;
    wire pulse_en;
    
    wire [7:0] pixel_to_systolic;
    wire [0:77*8-1] weights_to_systolic;
    wire signed [31:0] conv_raw_result;
    wire systolic_valid;

    // --- 2. 逻辑控制器 (大脑) ---
    // 负责生成 77 拍一个循环的节奏
    CNN_DataController u_controller (
        .clk(clk),
        .rst_b(rst_b),
        .en(en),
        .cnt(cnt_wire),
        .pos(pos_wire),
        .inner_cnt(inner_cnt),
        .pulse_en(pulse_en)
    );

    // --- 3. 数据与权重选择器 ---
    Conv_DataSelector u_data_sel (
        .mem(image_mem),
        .clk(clk),
        .rst_b(rst_b),
        .en(pulse_en),
        .cnt_in(cnt_wire),
        .pos_in(pos_wire),
        .systolic_pixel_out(pixel_to_systolic),
        .valid_out() // 内部逻辑控制
    );

    Conv_WeightSelector u_weight_sel (
        .rst_b(rst_b),
        .clk(clk),
        .en(pulse_en),
        .cnt_in(cnt_wire),
        .select_weight(weights_to_systolic)
    );

    // --- 4. 脉动阵列核心 (计算) ---
    // 11个PE组成的行阵列，处理 11x7 的卷积
    Conv_Row_Array u_systolic_array (
        .clk(clk),
        .rst_b(rst_b),
        .en(pulse_en),
        .weight_bundle(weights_to_systolic),
        .pixel_in(pixel_to_systolic),
        .conv_out(conv_raw_result),
        .valid_out(systolic_valid)
    );

    // --- 5. 后处理与激活 (Rescale + ReLU) ---
    // 包含延迟对齐逻辑，确保 cnt/pos 和数据同步
    Conv_Activation u_activation (
        .clk(clk),
        .rst_b(rst_b),
        .en(systolic_valid),
        .conv_in(conv_raw_result),
        .cnt_in(cnt_wire),
        .pos_in(pos_wire),
        .cnt_out(cnt_out),
        .pos_out(pos_out),
        .dwconv_weight(dw_weight),
        .data_out(data_out)
    );

    assign valid_out = systolic_valid; // 简单起见，直接引出

endmodule