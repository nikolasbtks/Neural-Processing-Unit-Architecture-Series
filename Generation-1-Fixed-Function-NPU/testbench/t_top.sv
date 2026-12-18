`timescale 1ns / 1ps

module t_top;

    localparam int WIDTH = 8;
    localparam int ACC_W = 32;
    localparam int ROW = 2;
    localparam int COLUMN = 2;

    logic clk;
    logic rst_n;
    logic wr;
    logic signed [WIDTH-1:0] data_in_a;
    logic signed [WIDTH-1:0] data_in_w;
    logic signed [ACC_W-1:0] data_in_b;
    logic start;
    logic signed [WIDTH-1:0] y [ROW];
    logic valid_out;

    top dut (.clk(clk), .rst_n(rst_n), .wr(wr), .data_in_a(data_in_a), .data_in_w(data_in_w), .data_in_b(data_in_b), .start(start), .y(y), .valid_out(valid_out));

    initial begin
        clk = 1'b0;
        forever #5 clk = ~clk;
    end

    task automatic push_data(input logic w, input logic signed [WIDTH-1:0] in_a, input logic signed [WIDTH-1:0] in_w, input logic signed [ACC_W-1:0] in_b);
        @(negedge clk);
        start = 0;
        wr = w;
        data_in_a = in_a;
        data_in_w = in_w;
        data_in_b = in_b;

        @(posedge clk);
        #1;

        $display("Data pushed.");
        $display("data_in_a = %0d, data_in_w = %0d, data_in_b = %0d", in_a, in_w, in_b);
    endtask

    initial begin
        rst_n = 0;
        wr = 0;

        @(negedge clk);
        rst_n = 1;
        start = 1;

        $display("Test-1");   

        push_data(1'b1,1,4,3);
        push_data(1'b1,2,3,1);
        push_data(1'b1,3,2,2);
        push_data(1'b1,4,1,4);

        wr = 0;

        repeat(8) @(posedge clk);
        #1;

        $display("Result 1");   
        $display("========================");   
        for(int i = 0; i < ROW; i++) begin
            $display("y[%0d] = %0d",i,y[i]);
        end
        $display("========================");  


        repeat(2) @(posedge clk);
        #1;

        $display("Result 2");   
        $display("========================");   
        for(int i = 0; i < ROW; i++) begin
            $display("y[%0d] = %0d",i,y[i]);
        end
        $display("========================");  

        @(posedge clk);
        #1;

        wr = 0;
        rst_n = 0;

        @(negedge clk);
        rst_n = 1;
        start = 1;

        $display("Test-2");   

        push_data(1'b1,1,4,3);
        push_data(1'b1,2,3,1);
        push_data(1'b1,3,2,2);
        push_data(1'b1,4,1,4);

        wr = 0;

        repeat(8) @(posedge clk);
        #1;

        $display("Result 1");   
        $display("========================");   
        for(int i = 0; i < ROW; i++) begin
            $display("y[%0d] = %0d",i,y[i]);
        end
        $display("========================");  


        repeat(2) @(posedge clk);
        #1;

        $display("Result 2");   
        $display("========================");   
        for(int i = 0; i < ROW; i++) begin
            $display("y[%0d] = %0d",i,y[i]);
        end
        $display("========================");  

        $display("Systolic Array Test completed.");
        $finish;
    end
endmodule
