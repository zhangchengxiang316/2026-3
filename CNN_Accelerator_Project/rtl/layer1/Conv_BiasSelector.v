module Conv_BiasSelector (
    input rst_b,
    input clk,
    input [4:0] cnt_in,  
    input en,
    output signed [31:0] select_bias
);
    // 直接例化你提供的 Bias SRAM
    asdrlspkb1p64x16cm2sw0_conv_bias u_bias_mem (
        .Q(select_bias),
        .ADR(cnt_in),
        .D(32'h0), .WE(1'b0), .ME(en), .CLK(clk),
        .TEST1(1'b0), .RM(4'b0000), .RME(1'b0)
    );
endmodule