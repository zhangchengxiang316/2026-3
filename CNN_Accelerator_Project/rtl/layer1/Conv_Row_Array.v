// 路径: rtl/layer1_conv/Conv_Row_Array.v
module Conv_Row_Array (
    input clk,
    input rst_b,
    input en,
    input [0:77*8-1] weight_bundle, // 所有的 77 个权重
    input [7:0] pixel_in,           // 每一拍流进一个像素
    output signed [31:0] conv_out,  // 最终的卷积和
    output valid_out
);

    // 内部连线
    wire [7:0]  data_conn [0:11]; // 数据传递链
    wire [31:0] acc_conn  [0:11]; // 累加和传递链

    // 输入端初始化
    assign data_conn[0] = pixel_in;
    assign acc_conn[0]  = 32'd0;    // 最左边的累加初值为 0

    // 每一时刻我们处理的是 77 个权重中的一组（比如当前通道的 11 个）
    // 实际上我们需要根据 inner_cnt 来给每个 PE 切换权重，
    // 或者一次性加载 11 个。这里为了简单直接实例化 11 个 PE。

    genvar i;
    generate
        for (i = 0; i < 11; i = i + 1) begin : systolic_chain
            Systolic_PE u_pe (
                .clk(clk),
                .rst_b(rst_b),
                .en(en),
                .weight(weight_bundle[i*8 +: 8]), // 这里假设输入的是当前行的11个权重
                .data_in(data_conn[i]),
                .acc_in(acc_conn[i]),
                .data_out(data_conn[i+1]),
                .acc_out(acc_conn[i+1])
            );
        end
    endgenerate

    // 最终输出：最后一个 PE 的累加结果
    assign conv_out = acc_conn[11];

    // 延迟对齐：数据流过 11 个 PE 需要 11 拍，所以有效信号要打 11 拍
    reg [10:0] valid_pipe;
    always @(posedge clk or negedge rst_b) begin
        if (!rst_b) valid_pipe <= 0;
        else if (en) valid_pipe <= {valid_pipe[9:0], 1'b1};
    end
    assign valid_out = valid_pipe[10];

endmodule