`timescale 1ns / 1ps

module t_instruction_counter;
    localparam int ADDR_WIDTH = 10;

    logic clk;
    logic rst_n;
    logic en;
    logic [ADDR_WIDTH-1:0] PC;

    instruction_counter dut (.clk(clk), .rst_n(rst_n), .en(en), .PC(PC));

    initial begin
        clk = 1'b0;
        forever #5 clk = ~clk;
    end

    task automatic increase_pc();
        $display("PC = %0d ",PC);
    endtask

    initial begin
        rst_n = 0;
        en = 0;

        @(negedge clk);
        rst_n = 1;
        en = 1;


        ///////////////////// Test 1

        increase_pc();
        increase_pc();
        increase_pc();
        increase_pc();
        increase_pc();
        increase_pc();
        increase_pc();
        increase_pc();

        /////////////////////


        ///////////////////// Test 2
        rst_n = 0;
        en = 1;

        increase_pc();
        increase_pc();

        /////////////////////


        ///////////////////// Test 3

        rst_n = 1;
        en = 0;

        increase_pc();
        increase_pc();

        /////////////////////
        
        $finish;
    end
endmodule
