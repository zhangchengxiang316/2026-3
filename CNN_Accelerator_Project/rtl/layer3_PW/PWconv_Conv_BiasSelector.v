// 路径: rtl/layer3_pw/PWconv_BiasSelector.v
module PWconv_BiasSelector (
    input clk,
    input rst_b,
    input en,
    input [4:0] out_ch_idx,      // 对应输出通道 (0-31)
    output signed [31:0] bias
);

    // 偏置 SRAM 通常是 32-bit 位宽
    asdrlspkb1p64x16cm2sw0_pwconv_bias pwconv_bias (
        .Q(bias),
        .ADR(out_ch_idx),       // 地址由输出通道索引驱动
        .D(32'h0),
        .WE(1'b0),
        .ME(en),
        .CLK(clk),
        .TEST1(1'b0),
        .RM(4'b0000),
        .RME(1'b0)
    );

endmodule