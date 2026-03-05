// ??: rtl/CNN_DataController.v
module CNN_DataController (
    input clk,
    input rst_b,
    input en,
    output reg [4:0] cnt,       // 0-31 ??
    output reg [3:0] pos,       // 0-8 ????
    output reg [6:0] inner_cnt, // ?? 77 ???? (??)
    output reg pulse_en         // ?????? (??)
);

    parameter CNT_MAX = 32;
    parameter POS_MAX = 9;
    parameter INNER_MAX = 77; // ???????????

    always @(posedge clk or negedge rst_b) begin
        if (~rst_b) begin
            cnt <= 0;
            pos <= 0;
            inner_cnt <= 0;
            pulse_en <= 0;
        end else if (en) begin
            // 1. ?? 77 ?????
            if (inner_cnt == INNER_MAX - 1) begin
                inner_cnt <= 0;
                pulse_en <= 1'b1; // ????? 77 ???????????????
                
                // 2. ??????? 77 ???????? cnt ? pos
                if (pos == POS_MAX - 1) begin
                    pos <= 0;
                    cnt <= (cnt == CNT_MAX - 1) ? 0 : cnt + 1;
                end else begin
                    pos <= pos + 1;
                end
            end else begin
                inner_cnt <= inner_cnt + 1;
                pulse_en <= 1'b0;
            end
        end else begin
            pulse_en <= 1'b0;
        end
    end

endmodule