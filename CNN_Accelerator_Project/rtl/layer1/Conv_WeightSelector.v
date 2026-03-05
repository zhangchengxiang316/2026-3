// 路径: rtl/layer1_conv/Conv_WeightSelector.v
module Conv_WeightSelector (
    input rst_b,
    input clk,
    input en,
    input [4:0] cnt_in,  
    // 依然保留 616 bits (11*7*8)，这样你可以同时喂给 8 个通道的脉动阵列
    output wire [0:77*8-1] select_weight 
);

    wire [4:0] ADR = cnt_in;
    wire [76:0] Q_bus [0:7]; // 内部中间连线

    // 必须例化 8 个，因为每个 SRAM 只有 77 bit 宽
    genvar i;
    generate
        for (i = 0; i < 8; i = i + 1) begin : weight_srams
            asdrlspkb1p64x16cm2sw0_conv_weight u_sram (
                .Q(Q_bus[i]),        // 这里的 Q 是 77 bits
                .ADR(ADR),
                .D(77'b0),           // 这里的 D 也要对应 77 bits
                .WE(1'b0),
                .ME(en),
                .CLK(clk),
                .TEST1(1'b0),
                .RM(4'b0000),
                .RME(1'b0)
            );
            // 将 8 个 77bit 拼接到总线上
            assign select_weight[i*77 +: 77] = Q_bus[i];
        end
    endgenerate

endmodule