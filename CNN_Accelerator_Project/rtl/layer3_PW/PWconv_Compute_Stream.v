// 路径: rtl/layer3_pw/PWconv_Compute_Stream.v
module PWconv_Compute_Stream (
    input clk,
    input rst_b,
    input en,
    input signed [7:0] data_in,
    input [255:0] weight_bundle,
    input signed [31:0] bias_in,
    input [4:0] in_ch_idx,
    input is_first,
    input is_last,
    
    output reg signed [31:0] data_out,
    output reg valid_out
);

    // 1. MUX 逻辑：从 256 bits 中选出当前通道的权重
    wire signed [7:0] cur_w = weight_bundle[in_ch_idx * 8 +: 8];

    // 2. 乘法流水线 (第一拍)
    reg signed [15:0] prod;
    reg first_d, last_d, en_d;
    reg signed [31:0] bias_d;

    always @(posedge clk or negedge rst_b) begin
        if (!rst_b) begin
            prod <= 0;
            {first_d, last_d, en_d} <= 0;
            bias_d <= 0;
        end else if (en) begin
            prod <= data_in * cur_w;
            first_d <= is_first;
            last_d <= is_last;
            en_d <= en;
            bias_d <= bias_in;
        end
    end

    // 3. 累加逻辑 (第二拍)
    reg signed [31:0] acc;
    always @(posedge clk or negedge rst_b) begin
        if (!rst_b) begin
            acc <= 0;
            data_out <= 0;
            valid_out <= 0;
        end else if (en_d) begin
            if (first_d) begin
                acc <= prod; // 一个新位置的开始
                valid_out <= 0;
            end else if (last_d) begin
                data_out <= acc + prod + bias_d; // 满 32 通道，加偏置并输出
                valid_out <= 1;
                acc <= 0;
            end else begin
                acc <= acc + prod;
                valid_out <= 0;
            end
        end else begin
            valid_out <= 0;
        end
    end

endmodule