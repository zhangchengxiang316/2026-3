// 路径: rtl/layer3_pw/PWconv_WeightSelector.v
module PWconv_WeightSelector (
    input clk,
    input rst_b,
    input en,
    input [4:0] out_ch_idx,        // 当前正在计算第几个输出通道 (0-31)
    output [0:255] selected_weight // 一次性输出该输出通道对应的 32 个输入通道权重
);

    wire [0:127] weight0, weight1;
    
    // 地址线连接到输出通道索引
    wire [4:0] ADR = out_ch_idx;

    // 实例化两个 128-bit 位宽的 SRAM，拼接成 256-bit
    // 假设深度为 32 (对应 32 个输出通道)
    asdrlspkb1p64x16cm2sw0_pwconv_weight pwconv_weight_0 (
        .Q(weight0),
        .ADR(ADR),
        .D(128'h0),
        .WE(1'b0),
        .ME(en),
        .CLK(clk),
        .TEST1(1'b0),
        .RM(4'b0000),
        .RME(1'b0)
    );

    asdrlspkb1p64x16cm2sw0_pwconv_weight pwconv_weight_1 (
        .Q(weight1),
        .ADR(ADR),
        .D(128'h0),
        .WE(1'b0),
        .ME(en),
        .CLK(clk),
        .TEST1(1'b0),
        .RM(4'b0000),
        .RME(1'b0)
    );

    assign selected_weight = {weight0, weight1};

endmodule