// 路径: rtl/post_process/PostProcess_Linear_Top.v
module PostProcess_Linear_Top (
    input clk,
    input rst_b,
    input en,
    input [8:0] iter_in,
    input signed [7:0] data_in,
    input signed [7:0] weight0,
    input signed [7:0] weight1,
    input signed [31:0] bias0,
    input signed [31:0] bias1,
    output signed [31:0] data_out0,
    output signed [31:0] data_out1,
    output reg [8:0] iter_out
);
    // 同步 iter 信号
    always @(posedge clk or negedge rst_b) begin
        if (!rst_b) iter_out <= 9'd0;
        else if (en) iter_out <= iter_in;
    end

    // 实例化两个线性计算组
    PostProcess_Linear_1group u_group0 (
        .clk(clk), .rst_b(rst_b), .en(en), .iter(iter_in),
        .data_in(data_in), .weight(weight0), .bias(bias0), .data_out(data_out0)
    );

    PostProcess_Linear_1group u_group1 (
        .clk(clk), .rst_b(rst_b), .en(en), .iter(iter_in),
        .data_in(data_in), .weight(weight1), .bias(bias1), .data_out(data_out1)
    );
endmodule