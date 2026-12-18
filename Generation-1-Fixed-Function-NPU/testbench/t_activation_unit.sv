`timescale 1ns / 1ps

module t_activation_unit;
    localparam int COLUMN = 2;
    localparam int ADD_W = 33;

    logic clk;
    logic rst_n;
    logic valid_in;
    logic signed[ADD_W-1:0] b [COLUMN];
    logic signed[ADD_W-1:0] ac [COLUMN];
    logic valid_out;

    logic signed[ADD_W-1:0] b_1 [COLUMN];
    logic signed[ADD_W-1:0] b_2 [COLUMN];
    logic signed[ADD_W-1:0] b_3 [COLUMN];

    activation_unit dut (.clk(clk), .rst_n(rst_n), .valid_in(valid_in), .b(b), .ac(ac), .valid_out(valid_out));

    initial begin
        clk = 1'b0;
        forever #5 clk = ~clk;
    end

    task automatic execution(input logic v_in, input logic signed[ADD_W-1:0] b_in [COLUMN]);
        @(negedge clk);
        valid_in = v_in;
        b = b_in;

        @(posedge clk);
        #1;

        $display("valid_out = %b",valid_out);
        for(int i = 0; i < COLUMN; i++) begin
            $display("ac[%0d] = %0d",i,ac[i]);
        end
        $display("=============================");

        valid_in = 0;
    endtask

    initial begin
        rst_n = 0;
        valid_in = 0;

        b_1 = '{-1,2};
        b_2 = '{11,3};
        b_3 = '{4,-10};

        @(negedge clk);
        rst_n = 1;

        execution(1'b1,b_1);
        execution(1'b1,b_2);
        execution(1'b1,b_3);
        execution(1'b0,b_1);

        $display("Activation Unit Test complete.");
        $finish;
    end

endmodule
