// 路径: rtl/post_process/PostProcess.v
module PostProcess (
    input clk,
    input rst_b,
    input en,
    input [4:0] cnt_in,
    input [3:0] pos_in,
    input signed [7:0] data_in, // 来自 Layer 3 的输出
    output valid,
    output [31:0] float_out0,   // 分类 0 的概率
    output [31:0] float_out1    // 分类 1 的概率
);
    // Flatten 逻辑：将空间和通道转换为一维 iter
    wire [8:0] iter_wire = {pos_in, cnt_in}; 

    // 1. 池化与激活
    wire signed [7:0] pool_data;
    wire pool_valid;
    PostProcess_Maxpool_Stream u_pool (
        .clk(clk), .rst_b(rst_b), .en(en),
        .cnt_in(cnt_in), .pos_in(pos_in), .data_in(data_in),
        .data_out(pool_data), .data_out_valid(pool_valid)
    );

    // 2. 权重与偏置选择
    wire signed [7:0] w0, w1;
    wire signed [31:0] b0, b1;
    PostProcess_Linear_WeightSelector u_w_sel (.clk(clk), .rst_b(rst_b), .en(en), .iter(iter_wire), .weight0(w0), .weight1(w1));
    PostProcess_Linear_BiasSelector   u_b_sel (.clk(clk), .rst_b(rst_b), .en(en), .bias0(b0), .bias1(b1));

    // 3. 全连接层
    wire [31:0] l_data0, l_data1;
    wire [8:0] iter_linear;
    PostProcess_Linear_Top u_linear (
        .clk(clk), .rst_b(rst_b), .en(pool_valid), .iter_in(iter_wire),
        .data_in(pool_data), .weight0(w0), .weight1(w1), .bias0(b0), .bias1(b1),
        .data_out0(l_data0), .data_out1(l_data1), .iter_out(iter_linear)
    );

    // 4. 重放缩
    wire [7:0] r_data0, r_data1;
    wire [8:0] iter_res;
    PostProcess_Rescale_Stream u_res (
        .clk(clk), .rst_b(rst_b), .en(en), .iter_in(iter_linear),
        .data_in0(l_data0), .data_in1(l_data1),
        .data_out0(r_data0), .data_out1(r_data1), .iter_out(iter_res)
    );

    // 5. Sigmoid 查表输出 FP32
    PostProcess_Sigmoid u_sig (
        .clk(clk), .rst_b(rst_b), .en(en), .iter_in(iter_res),
        .data_in0(r_data0), .data_in1(r_data1),
        .valid(valid), .float32_output0(float_out0), .float32_output1(float_out1)
    );
endmodule