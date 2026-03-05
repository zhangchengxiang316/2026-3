// 路径: rtl/post_process/PostProcess_Rescale_Stream.v
module PostProcess_Rescale_Stream (
    input clk,
    input rst_b,
    input en,
    input [8:0] iter_in,
    input signed [31:0] data_in0,
    input signed [31:0] data_in1,
    output signed [7:0] data_out0,
    output signed [7:0] data_out1,
    output reg [8:0] iter_out
);
    // 迭代信号同步打拍
    reg [8:0] iter_pipe;
    always @(posedge clk or negedge rst_b) begin
        if (!rst_b) begin
            iter_pipe <= 9'd0;
            iter_out <= 9'd0;
        end else if (en) begin
            iter_pipe <= iter_in;
            iter_out <= iter_pipe;
        end
    end

    // 实例化重量化单元
    Rescale #(.M0(8'sd11), .N(8'd15)) u_rescale0 (
        .clk(clk), .rst_b(rst_b), .en(en),
        .data_in(data_in0), .data_out(data_out0)
    );

    Rescale #(.M0(8'sd11), .N(8'd15)) u_rescale1 (
        .clk(clk), .rst_b(rst_b), .en(en),
        .data_in(data_in1), .data_out(data_out1)
    );
endmodule