`timescale 1ns / 1ps

module CNN_Top_tb;

    // 1. 信号定义
    reg clk;
    reg rst_b;
    reg en;
    reg write_en;
    reg [7:0] count;
    reg [11:0] pins; // 对应 pin0 ~ pin11
    
    wire valid;
    wire [31:0] float_out0;
    wire [31:0] float_out1;
    wire [0:300*8-1] mem_wire;

    // 2. 实例化 Memory (模拟外部加载图像)
    Memory u_mem (
        .clk(clk),
        .rst_b(rst_b),
        .write_en(write_en),
        .count(count),
        .pin0(pins[11]), .pin1(pins[10]), .pin2(pins[9]), .pin3(pins[8]),
        .pin4(pins[7]),  .pin5(pins[6]),  .pin6(pins[5]), .pin7(pins[4]),
        .pin8(pins[3]),  .pin9(pins[2]),  .pin10(pins[1]),.pin11(pins[0]),
        .mem(mem_wire)
    );

    // 3. 实例化 CNN 核心顶层
    CNN u_cnn (
        .clk(clk),
        .rst_b(rst_b),
        .en(en),
        .mem(mem_wire),
        .valid(valid),
        .float_out0(float_out0),
        .float_out1(float_out1)
    );

    // 4. 时钟生成 (100MHz)
    initial clk = 0;
    always #5 clk = ~clk;

    // 5. 测试激励流程
    initial begin : stimulus_block
        integer i;
        // --- 初始化 ---
        rst_b = 0;
        en = 0;
        write_en = 0;
        count = 0;
        pins = 0;

        // --- 复位释放 ---
        #20 rst_b = 1;
        #10;

        // --- 步骤 1: 加载图像数据到 Memory ---
        // 模拟 200 个周期写入 300 像素 (12-bit/cycle)
        $display("Starting Image Loading...");
        write_en = 1;
        for (i = 0; i < 200; i = i + 1) begin
            count = i;
            pins = $random % 4096; // 模拟随机像素输入
            @(posedge clk);
        end
        write_en = 0;
        $display("Image Loading Finished.");

        // --- 步骤 2: 启动 CNN 推理 ---
        #50;
        $display("Starting CNN Inference...");
        en = 1;

        // --- 步骤 3: 等待分类结果 ---
        // 流式架构需要一定时钟周期让流水线填满并输出
        wait(valid == 1'b1);
        
        $display("Inference Complete!");
        $display("Class 0 Score (Float32): %h", float_out0);
        $display("Class 1 Score (Float32): %h", float_out1);

        // --- 结束仿真 ---
        #100;
        $display("Testbench Finished.");
        $finish;
    end

    // 6. 辅助：波形保存 (用于 Verdi/gtkwave)
    initial begin
        $dumpfile("cnn_test.vcd");
        $dumpvars(0, CNN_Top_tb);
    end

endmodule