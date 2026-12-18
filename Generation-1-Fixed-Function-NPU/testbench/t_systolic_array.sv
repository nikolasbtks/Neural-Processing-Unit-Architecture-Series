`timescale 1ns / 1ps

module t_systolic_array;
    localparam int ROW = 2;
    localparam int COLUMN = 2;
    localparam int WIDTH = 8;
    localparam int ACC_W = 32;
    
    logic clk;
    logic rst_n;
    logic valid_in;
    logic signed [WIDTH-1:0] a [ROW*COLUMN];
    logic signed [WIDTH-1:0] b [COLUMN];
    logic signed [ACC_W-1:0] y [COLUMN];
    logic valid_out;

    logic signed [WIDTH-1:0] a_1 [ROW*COLUMN];
    logic signed [WIDTH-1:0] b_1 [COLUMN];
    logic signed [WIDTH-1:0] a_2 [ROW*COLUMN];
    logic signed [WIDTH-1:0] b_2 [COLUMN];
    logic signed [WIDTH-1:0] a_3 [ROW*COLUMN];
    logic signed [WIDTH-1:0] b_3 [COLUMN];        
    logic signed [WIDTH-1:0] a_4 [ROW*COLUMN];
    logic signed [WIDTH-1:0] b_4 [COLUMN];  

    systolic_array dut (.clk(clk), .rst_n(rst_n), .valid_in(valid_in), .a(a), .b(b), .y(y), .valid_out(valid_out));
    
    initial begin
        clk = 1'b0;
        forever #5 clk = ~clk;
    end
    
    task automatic execute_and_verify(input logic signed [WIDTH-1:0] a_in [ROW*COLUMN], input logic signed [WIDTH-1:0] b_in [COLUMN], input logic v_in, input logic signed [ACC_W-1:0] expected_y0, input logic signed [ACC_W-1:0] expected_y1);
        @(negedge clk);
        a = a_in;
        b = b_in;
        valid_in = v_in;
        
        $display("Executing valid_in = %b, a[0][0] = %0d, a[1][0] = %0d, a[0][1] = %0d, a[1][1] = %0d, b[0] = %0d, b[1] = %0d", valid_in, a[0], a[1], a[2], a[3], b[0], b[1]);
        
        @(posedge clk);
        #1;

        if(expected_y0 == y[0] && expected_y1 == y[1] && valid_out) begin
            $display("PASS y[0] = %0d, y[1] = %0d, valid_out = %b", y[0], y[1], valid_out);
        end
        else begin
            $error(" y[0] = %0d, y[1] = %0d, valid_out = %b", y[0], y[1], valid_out);
        end
        valid_in = 0;
    endtask
    
    initial begin
        clk = 0;
        rst_n = 0;
        valid_in = 0;
        
        a_1 = '{3,2,1,4};
        b_1 = '{2,6};        

        a_2 = '{3,2,1,4};
        b_2 = '{5,3};

        a_3 = '{3,2,1,4};
        b_3 = '{2,6};

        a_4 = '{3,2,1,4};
        b_4 = '{5,3};

        @(negedge clk);
        rst_n = 1;

        execute_and_verify(a_1,b_1,1'b1,32'd18,32'd26);

        @(posedge clk);
        #1;

        execute_and_verify(a_2,b_2,1'b1,32'd21,32'd17);

        @(posedge clk);
        #1;

        execute_and_verify(a_3,b_3,1'b1,32'd18,32'd26);

        @(posedge clk);
        #1;

        execute_and_verify(a_4,b_4,1'b1,32'd21,32'd17);

        @(posedge clk);
        #1;

        $display("Systolic Array Test completed");
        $finish;
    end 
endmodule
