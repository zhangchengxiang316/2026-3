// 路径: rtl/post_process/PostProcess_Linear_1group.v
module PostProcess_Linear_1group (
    input clk,
    input rst_b,
    input en,
    input [8:0] iter,         // 迭代次数 (0-287)
    input signed [7:0] data_in,
    input signed [7:0] weight,
    input signed [31:0] bias,
    output reg signed [31:0] data_out
);
    wire signed [15:0] prod = data_in * weight;

    always @(posedge clk or negedge rst_b) begin
        if (!rst_b) begin
            data_out <= 32'd0;
        end else if (en) begin
            if (iter == 9'd0) begin
                // 第一次迭代，加载初始 Bias
                data_out <= bias + {{16{prod[15]}}, prod};
            end else begin
                // 持续累加点积
                data_out <= data_out + {{16{prod[15]}}, prod};
            end
        end
    end
endmodule