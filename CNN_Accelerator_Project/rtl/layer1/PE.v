module Systolic_PE (
    input clk,
    input rst_b,
    input en,
    input signed [7:0] weight,    // 本地锁存的权重
    input signed [7:0] data_in,   // 来自左侧 PE 的数据
    input signed [31:0] acc_in,   // 来自左侧 PE 的累加和
    output reg signed [7:0] data_out,
    output reg signed [31:0] acc_out
);
    always @(posedge clk or negedge rst_b) begin
        if (!rst_b) begin
            data_out <= 0;
            acc_out <= 0;
        end else if (en) begin
            data_out <= data_in;
            // 乘加运算：本地乘法 + 传递过来的累加值
            acc_out  <= acc_in + (data_in * weight);
        end
    end
endmodule