// 路径: rtl/layer1_conv/Conv_Activation.v (修正延时版)
module Conv_Activation (
    input clk,
    input rst_b,
    input en,
    input signed [31:0] conv_in,
    input [4:0] cnt_in,
    input [3:0] pos_in,
    output [4:0] cnt_out,
    output [3:0] pos_out,
    output [0:9*8-1] dwconv_weight,
    output [7:0] data_out
);

    // 1. 下一层权重选择 (这个可以保持 cnt_in 直接输入，因为 DW 权重通常需要早点读出来)
    DWconv_WeightSelector u_dw_w_sel (
        .rst_b(rst_b), .clk(clk), .en(en),
        .cnt_in(cnt_in), 
        .select_weight(dwconv_weight)
    );

    // 2. Rescale + ReLU (产生 2 拍延时)
    RescaleReLu #(
        .M0(8'sd111), .N(8'd14)
    ) u_rescale_relu_inst (
        .clk(clk), .rst_b(rst_b), .en(en),
        .data_in(conv_in),
        .data_out(data_out)
    );

    // 3. 标签延迟对齐：必须也打两拍！
    reg [4:0] cnt_d1, cnt_d2;
    reg [3:0] pos_d1, pos_d2;

    always @(posedge clk or negedge rst_b) begin
        if (!rst_b) begin
            {cnt_d1, cnt_d2} <= 0;
            {pos_d1, pos_d2} <= 0;
        end else if (en) begin
            cnt_d1 <= cnt_in;
            cnt_d2 <= cnt_d1; // 打第二拍
            
            pos_d1 <= pos_in;
            pos_d2 <= pos_d1; // 打第二拍
        end
    end

    assign cnt_out = cnt_d2;
    assign pos_out = pos_d2;

endmodule