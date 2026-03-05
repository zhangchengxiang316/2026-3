// ??: rtl/layer2_dw/DWconv_Compute.v
module DWconv_Compute (
    input clk,
    input rst_b,
    input en,
    input [0:71] window_pixels,
    input [0:71] weights,      
    input signed [31:0] bias,  
    output reg signed [31:0] data_out,
    output reg valid_out
);

    // --- 1. ???? ---
    wire signed [7:0] p [0:8];
    wire signed [7:0] w [0:8];
    
    genvar i;
    generate
        for (i = 0; i < 9; i = i + 1) begin : unpack
            assign p[i] = window_pixels[i*8 +: 8];
            assign w[i] = weights[i*8 +: 8];
        end
    endgenerate

    // --- 2. ???? (Multiplication) ---
    reg signed [15:0] prod [0:8];
    
    // ?????? integer j ????
    integer j; 

    always @(posedge clk or negedge rst_b) begin
        if (!rst_b) begin
            for (j = 0; j < 9; j = j + 1) begin
                prod[j] <= 16'd0;
            end
        end else if (en) begin
            for (j = 0; j < 9; j = j + 1) begin
                prod[j] <= p[j] * w[j];
            end
        end
    end

    // --- 3. ????? (Adder Tree) ---
    reg signed [31:0] sum_stage1;
    reg signed [31:0] sum_stage2;

    always @(posedge clk or negedge rst_b) begin
        if (!rst_b) begin
            sum_stage1 <= 32'd0;
            sum_stage2 <= 32'd0;
            data_out   <= 32'd0;
            valid_out  <= 1'b0;
        end else if (en) begin
            sum_stage1 <= prod[0] + prod[1] + prod[2] + prod[3] + prod[4];
            sum_stage2 <= prod[5] + prod[6] + prod[7] + prod[8];
            
            data_out   <= sum_stage1 + sum_stage2 + bias;
            valid_out  <= 1'b1; 
        end else begin
            valid_out  <= 1'b0;
        end
    end

endmodule