// 路径: rtl/layer2_dw/DWconv_WeightSelector.v
module DWconv_WeightSelector (
    input rst_b,
    input clk,
    input [4:0] cnt_in,  // 对应 32 个通道
    input en,
    output wire [71:0] select_weight // 9个8bit权重：9*8=72
);

    // 显式连接 SRAM
    // 注意：如果你的 SRAM 输出是 Q[71:0]，直接连接即可
    asdrlspkb1p64x16cm2sw0_dwconv_weight u_dw_weight_mem (
        .Q(select_weight),
        .ADR(cnt_in),    // 根据通道计数器选择对应的 3x3 权重包
        .D(72'h0),       // 读模式，输入数据接0
        .WE(1'b0),       // 写使能关闭
        .ME(en),         // 模块使能
        .CLK(clk),
        .TEST1(1'b0),    // 测试管脚接低
        .RM(4'b0000),
        .RME(1'b0)
    );

endmodule