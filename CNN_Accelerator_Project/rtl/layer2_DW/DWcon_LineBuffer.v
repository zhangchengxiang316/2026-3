// 路径: rtl/layer2_dw/DWconv_LineBuffer.v
module DWconv_LineBuffer (
    input clk,
    input rst_b,
    input en,
    input [7:0] din,           // 来自 Layer 1 的像素流
    input [3:0] pos_in,        // 当前像素在 4 宽图像中的位置
    output reg [0:9*8-1] dout, // 输出 3x3 窗口 (9个像素)
    output reg valid_out       // 窗口数据是否已填满并有效
);

    // 因为宽度 W=4，我们需要两个长度为 4 的行缓存
    reg [7:0] line0 [0:3];
    reg [7:0] line1 [0:3];

    // 计数器，判断当前是否已经存够了至少 3 行数据
    reg [5:0] pixel_cnt; 

    integer i;

    always @(posedge clk or negedge rst_b) begin
        if (!rst_b) begin
            pixel_cnt <= 0;
            valid_out <= 0;
            for (i=0; i<4; i=i+1) begin
                line0[i] <= 0;
                line1[i] <= 0;
            end
        end else if (en) begin
            // 移位逻辑：新像素进入 line0，line0 溢出进入 line1
            line0[0] <= din;
            for (i=1; i<4; i=i+1) line0[i] <= line0[i-1];
            
            line1[0] <= line0[3];
            for (i=1; i<4; i=i+1) line1[i] <= line1[i-1];

            // 计数：总共 20x4=80 个点。
            // 当存满 3 行（12个点）后，且当前 pos_in >= 2 (窗口右侧对齐) 时，输出有效
            if (pixel_cnt < 80) pixel_cnt <= pixel_cnt + 1;
            
            // 逻辑判定：当处于第3行及以后，且窗口宽度拉满时有效
            // 简化逻辑：只要 pos_in >= 2 且已经过了前两行 (pixel_cnt >= 10)
            if (pixel_cnt >= 10 && pos_in >= 2) 
                valid_out <= 1;
            else
                valid_out <= 0;
        end
    end

    // 组合逻辑：拼接 3x3 窗口
    // 窗口排布：
    // line1[2] line1[1] line1[0]  (前两行)
    // line0[2] line0[1] line0[0]  (前一行)
    // cur_row  cur_row  din       (当前行)
    always @(*) begin
        dout = {
            line1[2], line1[1], line1[0],
            line0[2], line0[1], line0[0],
            line0[3], line0[2], din       // 注意这里的索引取决于你的输入顺序
        };
    end

endmodule