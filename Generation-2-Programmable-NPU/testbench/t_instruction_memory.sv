`timescale 1ns / 1ps

module t_instruction_memory;

    localparam int DATA_WIDTH = 21;
    localparam int ADDR_WIDTH = 10;
    localparam int DEPTH = 1 << ADDR_WIDTH;

    logic clk;
    logic en;
    logic rd;
    logic [ADDR_WIDTH-1:0] addr;
    logic [DATA_WIDTH-1:0] dout;

    initial begin
        clk = 1'b0;
        forever #5 clk = ~clk;
    end
    instruction_memory dut (.clk(clk), .en(en), .rd(rd), .addr(addr), .dout(dout));

    task automatic execution(input logic [ADDR_WIDTH-1:0] addr_v, input [DATA_WIDTH-1:0] expected);
        @(negedge clk);
        en = 1;
        rd = 1;
        addr = addr_v;

        @(posedge clk);
        #1;

        if(expected === dout) begin
            $display("PASS: addr = %0d dout = %h",addr_v,dout);
        end
        else begin
            $error("addr = %0d expected = %h got = %h",addr_v,expected,dout);
        end
    endtask

    initial begin
        en = 0;
        rd = 0;
        addr = 0;
        
        // Wait for Vivado built-in global reset to finish
        #120;
        
        execution(0,32'h00000011);    
        execution(1,32'h00000022); 
        execution(2,32'h00000033); 
        execution(3,32'h00000044); 
        execution(4,32'h00000055);
        execution(5,32'h00000066);
        execution(6,32'h00000077); 

        /////////////

        @(negedge clk);
        en = 0;
        rd = 1;
        addr = 3;

        @(posedge clk);
        #1;

        if(32'h00000077 === dout) begin
            $display("PASS: holds dout = %0h when en = 0",dout);
        end
        else begin
            $error(" doesn't hold 32'h0000007 when en = 0");
        end

        /////////////

        @(negedge clk);
        en = 1;
        rd = 0;
        addr = 3;
        
        @(posedge clk);
        #1;

        if(32'h00000077 === dout) begin
            $display("PASS: holds dout = %0h when rd = 0",dout);
        end
        else begin
            $error(" doesn't hold 32'h0000007 when rd = 0");
        end

        /////////////

        $display("Memory Test completed.");
        $finish;
    end

endmodule
