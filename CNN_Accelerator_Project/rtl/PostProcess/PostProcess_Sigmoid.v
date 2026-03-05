module PostProcess_Sigmoid (
    input clk,
    input rst_b,
    input en,
    input [8:0] iter_in,
    input [7:0] data_in0, // 作为查找表的地址
    input [7:0] data_in1,
    output reg valid,
    output [31:0] float32_output0,
    output [31:0] float32_output1
);

    parameter MAX_ITER = 288; // 18*2*8 后的总迭代数

    // 只有在最后一次计算完成时，输出才有效
    always @(posedge clk or negedge rst_b) begin
        if (!rst_b) valid <= 1'b0;
        else if (en && (iter_in == MAX_ITER - 1)) valid <= 1'b1;
        else valid <= 1'b0;
    end

    // 实例化两个 Sigmoid 查找表 SRAM (每个输入通道一个)
    asdrlspkb1p64x16cm2sw0_sigmoid u_sig0 (
        .Q(float32_output0),
        .ADR(data_in0),
        .D(32'h0),
        .WE(1'b0),
        .ME(en),
        .CLK(clk),
        .TEST1(1'b0),
        .RM(4'b0000),
        .RME(1'b0)
    );

    asdrlspkb1p64x16cm2sw0_sigmoid u_sig1 (
        .Q(float32_output1),
        .ADR(data_in1),
        .D(32'h0),
        .WE(1'b0),
        .ME(en),
        .CLK(clk),
        .TEST1(1'b0),
        .RM(4'b0000),
        .RME(1'b0)
    );

endmodule