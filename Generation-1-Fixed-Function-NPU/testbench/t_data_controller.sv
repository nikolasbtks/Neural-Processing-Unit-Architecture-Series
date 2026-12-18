`timescale 1ns / 1ps

module t_data_controller;

    localparam int WIDTH = 8;
    localparam int ACC_W = 32;
    localparam int ROW = 2;
    localparam int COLUMN = 2;

    logic clk;
    logic rst_n;
    logic valid_in;
    logic signed [WIDTH-1:0] data_out_a [ROW*COLUMN];
    logic signed [WIDTH-1:0] data_out_w [ROW*COLUMN];
    logic signed [ACC_W-1:0] data_out_b [ROW*COLUMN];
    logic signed [WIDTH-1:0] a [ROW*COLUMN];
    logic signed [WIDTH-1:0] w [ROW];
    logic signed [ACC_W-1:0] bi [ROW];
    logic valid_out;

    logic signed [WIDTH-1:0] a_t [ROW*COLUMN];
    logic signed [WIDTH-1:0] w_t [ROW*COLUMN];
    logic signed [ACC_W-1:0] bi_t [ROW*COLUMN];

    data_controller dut (.clk(clk), .rst_n(rst_n), .valid_in(valid_in), .data_out_a(data_out_a), .data_out_w(data_out_w), .data_out_b(data_out_b), .a(a), .w(w), .bi(bi), .valid_out(valid_out));

    initial begin
        clk = 1'b0;
        forever #5 clk = ~clk;
    end

    task automatic push_data(input logic v_in, input logic signed [WIDTH-1:0] out_a [ROW*COLUMN], input logic signed [WIDTH-1:0] out_w [ROW*COLUMN], input logic signed [ACC_W-1:0] out_b [ROW*COLUMN]);
 
        @(negedge clk);
        $display("Execution started");
        $display("Phase: %b", dut.phase);
        rst_n = 1;
        valid_in = v_in;
        data_out_a = out_a;
        data_out_w = out_w;
        data_out_b = out_b;

        @(posedge clk);
        #1;

        for(int i = 0; i < ROW*COLUMN; i++) begin
            $display("a[%0d] = %0d",i,a[i]);
        end
        for(int j = 0; j < ROW; j++) begin
            $display("w[%0d] = %0d",j,w[j]);
            $display("bi[%0d] = %0d",j,bi[j]);
        end
        $display("valid_out: %b", valid_out);
        $display("========================");

    endtask

    initial begin
        rst_n = 0;
        valid_in = 0;

        a_t = '{3,2,1,4};
        
        w_t = '{1,2,3,4};
        
        bi_t = '{4,3,2,1};

        @(negedge clk);
        rst_n = 1;

        push_data(1'b1,a_t,w_t,bi_t);
        
        @(negedge clk);
        valid_in = 0;
        
        @(posedge clk);
        #1;

        $display("Second Phase");
        $display("Phase: %b", dut.phase);
        for(int i = 0; i < ROW*COLUMN; i++) begin
            $display("a[%0d] = %0d",i,a[i]);
        end
        for(int j = 0; j < ROW; j++) begin
            $display("w[%0d] = %0d",j,w[j]);
            $display("bi[%0d] = %0d",j,bi[j]);
        end
        $display("valid_out: %b", valid_out);
        $display("========================");

        $display("Data Controller Test completed.");
        $finish;
    end

endmodule
