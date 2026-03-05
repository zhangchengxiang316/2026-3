// 路径: rtl/layer2_dw/DWconv_RescaleReLu.v
module DWconv_RescaleReLu (
    input clk,
    input rst_b,
    input en,
    input signed [31:0] data_in,
    input [4:0] cnt_in,
    input [3:0] pos_in,
    output [4:0] cnt_out,
    output [3:0] pos_out,
    output signed [7:0] data_out,
    output valid_out
);

    // 调用通用的 RescaleReLu 模块
    // 注意：这里的参数 M0 和 N 需要根据算法同事给出的 Layer 2 参数进行调整
    RescaleReLu #(
        .M0(8'sd100), // 示例参数
        .N(8'd12)     // 示例参数
    ) u_dw_rescalerelu (
        .rst_b(rst_b),
        .clk(clk),
        .en(en),
        .data_in(data_in),
        .data_out(data_out)
    );

    // 延迟对齐：RescaleReLu 内部有 2 拍延迟（Mult + Shifter）
    // 我们必须把 cnt 和 pos 也打 2 拍
    reg [4:0] cnt_d1, cnt_d2;
    reg [3:0] pos_d1, pos_d2;
    reg v_d1, v_d2;

    always @(posedge clk or negedge rst_b) begin
        if (!rst_b) begin
            {cnt_d1, cnt_d2} <= 0;
            {pos_d1, pos_d2} <= 0;
            {v_d1, v_d2} <= 0;
        end else if (en) begin
            cnt_d1 <= cnt_in;
            cnt_d2 <= cnt_d1;
            pos_d1 <= pos_in;
            pos_d2 <= pos_d1;
            v_d1 <= en;
            v_d2 <= v_d1;
        end else begin
            v_d1 <= 0;
            v_d2 <= v_d1;
        end
    end

    assign cnt_out = cnt_d2;
    assign pos_out = pos_d2;
    assign valid_out = v_d2;

endmodule