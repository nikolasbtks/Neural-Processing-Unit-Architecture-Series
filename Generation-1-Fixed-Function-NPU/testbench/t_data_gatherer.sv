`timescale 1ns / 1ps

module t_data_gatherer;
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
    logic signed [WIDTH-1:0] data_out_a [ROW*COLUMN];
    logic signed [WIDTH-1:0] data_out_w [ROW*COLUMN];
    logic signed [ACC_W-1:0] data_out_b [ROW*COLUMN];
    logic valid_out;

    initial begin
        clk = 1'b0;
        forever #5 clk = ~clk;
    end

    data_gatherer dut (.clk(clk), .rst_n(rst_n), .wr(wr), .data_in_a(data_in_a), .data_in_w(data_in_w), .data_in_b(data_in_b), .start(start), .data_out_a(data_out_a), .data_out_w(data_out_w), .data_out_b(data_out_b), .valid_out(valid_out));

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
        $display("full_a = %0d, full_w = %0d, full_b = %0d,",dut.full_a,dut.full_w,dut.full_b);

    endtask

    initial begin
        rst_n = 0;
        wr = 0;

        @(negedge clk);
        rst_n = 1;
        start = 1;

        push_data(1'b1,1,4,3);
        push_data(1'b1,2,3,1);
        push_data(1'b1,3,2,2);
        push_data(1'b1,4,1,4);

        @(posedge clk);
        #1;

        //Push the limits
        push_data(1'b1,0,0,0);
        push_data(1'b1,0,0,0);

        @(posedge clk);
        #1;
        $display("Test 1");   
        $display("========================");   
        for(int i = 0; i < ROW*COLUMN; i++) begin
            $display("data_out_a[%0d] = %0d",i,data_out_a[i]);
            $display("data_out_w[%0d] = %0d",i,data_out_w[i]);
            $display("data_out_b[%0d] = %0d",i,data_out_b[i]);
        end
        $display("========================");        


        @(negedge clk);
        start = 1;

        push_data(1'b1,0,0,0);
        push_data(1'b1,1,2,3);
        push_data(1'b1,2,3,4);
        push_data(1'b1,0,0,0);

        @(posedge clk);
        #1;

        $display("Test 2"); 
        for(int i = 0; i < ROW*COLUMN; i++) begin
            $display("data_out_a[%0d] = %0d",i,data_out_a[i]);
            $display("data_out_w[%0d] = %0d",i,data_out_w[i]);
            $display("data_out_b[%0d] = %0d",i,data_out_b[i]);
        end
        $display("========================");   
        $display("Data Gatherer Test completed.");
        $finish;
    end

endmodule
