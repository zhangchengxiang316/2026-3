// ??: rtl/post_process/PostProcess_Maxpool_Stream.v
module PostProcess_Maxpool_Stream (
    input clk,
    input rst_b,
    input en,
    input [4:0] cnt_in,      
    input [3:0] pos_in,      
    input signed [7:0] data_in,
    output reg signed [7:0] data_out,
    output reg data_out_valid
);

    reg signed [7:0] max_val;

    // --- ??? 1: ? wire ???? always ? ---
    wire signed [7:0] relu_data = (data_in[7] == 1'b0) ? data_in : 8'd0;

    always @(posedge clk or negedge rst_b) begin
        if (!rst_b) begin
            max_val <= 8'sh80;
            data_out <= 8'd0;
            data_out_valid <= 1'b0;
        end else if (en) begin
            // --- ??? 2: ???????? relu_data ???????? wire ---
            if (pos_in[0] == 1'b0) begin 
                max_val <= relu_data;
                data_out_valid <= 1'b0;
            end else begin
                data_out <= (relu_data > max_val) ? relu_data : max_val;
                data_out_valid <= 1'b1; 
            end
        end else begin
            data_out_valid <= 1'b0;
        end
    end
endmodule