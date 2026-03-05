module Conv_DataSelector (
    input [0:30*10*8-1] mem,
    input clk,
    input rst_b,
    input en,
    input [4:0] cnt_in,  // 对应 32 个卷积核
    input [3:0] pos_in,  // 对应 9 个滑窗位置
    output reg [7:0] systolic_pixel_out,
    output reg valid_out // 告诉 PE 阵列现在的数据是有效的
);
    // 计数器：11x7 卷积核需要 77 个周期流完
    reg [6:0] inner_step;
    
    always @(posedge clk or negedge rst_b) begin
        if (!rst_b) begin
            inner_step <= 0;
            valid_out <= 0;
        end else if (en) begin
            valid_out <= 1;
            if (inner_step == 76) inner_step <= 0;
            else inner_step <= inner_step + 1;
        end else begin
            valid_out <= 0;
        end
    end

    // 精确的 bit 寻址
    // 11x7 窗口，r 为行 (0-10)，c 为列 (0-6)
    wire [3:0] r = inner_step / 7;
    wire [2:0] c = inner_step % 7;
    
    // 计算公式：窗口起始 + (当前行 * 图像宽10 * 8bit) + (当前列 * 8bit)
    wire [31:0] bit_addr = (pos_in * 20 * 8) + (r * 10 * 8) + (c * 8);

    always @(*) begin
        systolic_pixel_out = mem[bit_addr +: 8];
    end

endmodule