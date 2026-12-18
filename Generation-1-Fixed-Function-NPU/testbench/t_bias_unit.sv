`timescale 1ns / 1ps

module t_bias_unit;
    localparam int COLUMN = 2;
    localparam int ACC_W = 32;
    localparam int ADD_W = 33;

    logic clk;
    logic rst_n;
    logic valid_in;
    logic signed[ACC_W-1:0] y [COLUMN];
    logic signed[ACC_W-1:0] b_m [COLUMN];
    logic signed[ADD_W-1:0] b_o [COLUMN];
    logic valid_out;

    logic signed[ACC_W-1:0] y_1 [COLUMN];
    logic signed[ACC_W-1:0] b_m_1 [COLUMN];

    logic signed[ACC_W-1:0] y_2 [COLUMN];
    logic signed[ACC_W-1:0] b_m_2 [COLUMN];

    logic signed[ACC_W-1:0] y_3 [COLUMN];
    logic signed[ACC_W-1:0] b_m_3 [COLUMN];

    logic signed[ACC_W-1:0] y_4 [COLUMN];
    logic signed[ACC_W-1:0] b_m_4 [COLUMN];

    bias_unit dut (.clk(clk), .rst_n(rst_n), .valid_in(valid_in), .y(y), .b_m(b_m), .b_o(b_o), .valid_out(valid_out));

    initial begin
        clk = 1'b0;
        forever #5 clk = ~clk;
    end

    task automatic execute_operation(input logic v_in, input logic signed[ACC_W-1:0] y_in [COLUMN], input logic signed[ACC_W-1:0] b_m_in [COLUMN]);
        @(negedge clk);
        valid_in = v_in;
        y = y_in;
        b_m = b_m_in;

        @(posedge clk);
        #1;

        $display("Bias Unit execution occured.");
        $display("valid_out = %b",valid_out);
        for(int i = 0; i < COLUMN; i++) begin
            $display("b_o[%0d] = %0d",i,b_o[i]);
        end
        $display("=============================");

        valid_in = 0;
    endtask

    initial begin
        rst_n = 0;
        valid_in = 0;

        y_1 = '{3,5};
        b_m_1 = '{1,2};

        y_2 = '{5,6};
        b_m_2 = '{3,2};

        y_3 = '{8,5};
        b_m_3 = '{4,9};

        y_4 = '{5,3};
        b_m_4 = '{4,5};

        @(negedge clk);
        rst_n = 1;

        execute_operation(1'b1,y_1,b_m_1);
        execute_operation(1'b1,y_2,b_m_2);
        execute_operation(1'b1,y_3,b_m_3);
        execute_operation(1'b1,y_4,b_m_4);

        $display("Bias Unit Test completed.");
        $finish;
    end

endmodule
