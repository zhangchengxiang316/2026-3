// 路径: rtl/layer3_pw/PWconv_Controller.v
module PWconv_Controller (
    input clk,
    input rst_b,
    input en,
    input [4:0] cnt_in,      // 来自 Layer 2 的通道计数 (0-31)
    
    output is_first_ch,      // 标志第 0 通道，用于清空/重置累加器
    output is_last_ch,       // 标志第 31 通道，用于触发输出和 Bias 加法
    output reg acc_en        // 累加器使能
);

    assign is_first_ch = (cnt_in == 5'd0);
    assign is_last_ch  = (cnt_in == 5'd31);

    always @(posedge clk or negedge rst_b) begin
        if (!rst_b) acc_en <= 1'b0;
        else acc_en <= en; 
    end

endmodule