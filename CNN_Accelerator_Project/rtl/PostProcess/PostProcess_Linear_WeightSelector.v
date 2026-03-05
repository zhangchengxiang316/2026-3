module PostProcess_Linear_WeightSelector (
    input clk,
    input rst_b,
    input en,
    input [8:0] iter,
    output signed [7:0] weight0,
    output signed [7:0] weight1
);

    wire [8:0] ADR = iter;
    wire [15:0] Q;

    // 假设 SRAM 每次读出 16 bits，分别对应两个分类的 8-bit 权重
    assign weight0 = Q[7:0];
    assign weight1 = Q[15:8];

    // 实例化物理 SRAM 单元
    asdrlspkb1p64x16cm2sw0_linear_weight u_sram_w (
        .Q(Q),
        .ADR(ADR),
        .D(16'h0),
        .WE(1'b0),     // 只读模式
        .ME(en),
        .CLK(clk),
        .TEST1(1'b0),
        .RM(4'b0000),
        .RME(1'b0)
    );

endmodule