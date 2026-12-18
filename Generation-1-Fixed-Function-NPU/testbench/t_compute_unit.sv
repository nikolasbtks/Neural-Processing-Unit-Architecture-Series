`timescale 1ns / 1ps

module t_compute_unit;
    localparam int ROW = 2;
    localparam int COLUMN = 2;
    localparam int WIDTH = 8;
    localparam int ACC_W = 32;
    localparam int ADD_W = 33;

    logic clk;
    logic rst_n;
    logic valid_in;
    logic signed [WIDTH-1:0] a [ROW*COLUMN];
    logic signed [WIDTH-1:0] w [ROW];
    logic signed [ACC_W-1:0] bi [ROW];
    logic signed [WIDTH-1:0] y [ROW];
    logic valid_out;

    logic signed [WIDTH-1:0] a_1 [ROW*COLUMN];
    logic signed [WIDTH-1:0] w_1 [ROW];
    logic signed [ACC_W-1:0] bi_1 [ROW];

    logic signed [WIDTH-1:0] a_2 [ROW*COLUMN];
    logic signed [WIDTH-1:0] w_2 [ROW];
    logic signed [ACC_W-1:0] bi_2 [ROW];    

    initial begin
        clk = 1'b0;
        forever #5 clk = ~clk;
    end

    compute_unit dut (.clk(clk), .rst_n(rst_n), .valid_in(valid_in), .a(a), .w(w), .bi(bi), .y(y), .valid_out(valid_out));

    task automatic compute(input logic v_in, input logic signed [WIDTH-1:0] a_t [ROW*COLUMN], input logic signed [WIDTH-1:0] w_t [ROW], input logic signed [ACC_W-1:0] bi_t [ROW]);
        @(negedge clk);
        valid_in = v_in;
        a = a_t;
        w = w_t;
        bi = bi_t;

        repeat(20) @(posedge clk);
        
        $display("Compute Unit execution occured.");
        $display("valid_out = %b",valid_out);
        for(int i = 0; i < COLUMN; i++) begin
            $display("y[%0d] = %0d",i,y[i]);
        end
        $display("=============================");

        valid_in = 1'b0;
    endtask

    initial begin
        rst_n = 0;
        valid_in = 0;

        a_1 = '{3,2,1,4};
        w_1 = '{2,6};
        bi_1 = '{1,2};

        a_2 = '{2,3,4,1};
        w_2 = '{2,7};
        bi_2 = '{0,1};

        @(negedge clk);
        rst_n = 1;

        compute(1'b1,a_1,w_1,bi_1);
                
        compute(1'b1,a_2,w_2,bi_2);


        $display("Compute Unit Test completed.");
        $finish;
    end
endmodule