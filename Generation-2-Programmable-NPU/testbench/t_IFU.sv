`timescale 1ns / 1ps

module t_IFU;
    localparam int DATA_WIDTH = 21;
    localparam int ADDR_WIDTH = 10;

    logic clk;
    logic rst_n;
    logic en;
    logic [DATA_WIDTH-1:0] instruction;

    IFU dut (.clk(clk), .rst_n(rst_n), .en(en), .instruction(instruction));

    initial begin
        clk = 1'b0;
        forever #5 clk = ~clk; 
    end

    task automatic instruction_output();
        @(posedge clk);
        #1;

        $display("Instruction: %0d", instruction);
    endtask

    initial begin
        rst_n = 0;
        en = 0;

        @(negedge clk);
        rst_n = 1;
        en = 1;

        $display("Test");   

        instruction_output();
        instruction_output();
        instruction_output();
        instruction_output();
        instruction_output();
        instruction_output();
        instruction_output();

        en = 0;

        repeat(2) @(negedge clk);
        $finish;
    end
endmodule
