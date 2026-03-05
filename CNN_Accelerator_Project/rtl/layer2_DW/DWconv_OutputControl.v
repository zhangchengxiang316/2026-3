// 路径: rtl/layer2_dw/DWconv_OutputControl.v
module DWconv_OutputControl (
    input clk,
    input rst_b,
    input en,
    input signed [7:0] input_data, // Layer 2 算出的单点像素
    input [4:0] cnt_in,           // 0-31 通道计数
    input [3:0] pos_in,           // 位置计数
    
    output reg [4:0] cnt_out,
    output reg [3:0] pos_out,
    output [0:32*8-1] pwconv_weight, // 预取给下一层的权重
    output signed [7:0] output_data,  // 直接流出像素
    output reg valid_out
);

    // 1. 标签流转：保持 cnt 和 pos 与数据同步
    always @(posedge clk or negedge rst_b) begin
        if (!rst_b) begin
            cnt_out <= 0;
            pos_out <= 0;
            valid_out <= 0;
        end else begin
            cnt_out <= cnt_in;
            pos_out <= pos_in;
            valid_out <= en;
        end
    end

    // 直接透传数据（如果需要打拍对齐可以在这里加 reg）
    assign output_data = input_data;

    // 2. PWConv 权重选择器 (预取逻辑)
    // 当 DW 在算第 N 个通道时，我们就去读 PW 对应第 N 个通道的权重
    PWconv_WeightSelector u_pw_w_sel (
        .clk(clk),
        .rst_b(rst_b),
        .en(en),
        .cnt(cnt_in), 
        .selected_weight(pwconv_weight)
    );

endmodule