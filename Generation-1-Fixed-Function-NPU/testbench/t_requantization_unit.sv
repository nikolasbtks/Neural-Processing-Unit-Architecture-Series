`timescale 1ns / 1ps

module t_requantization_unit;
    localparam int COLUMN = 2;
    localparam int ADD_W = 33;
    localparam int WIDTH = 8;

    logic clk;
    logic rst_n;
    logic valid_in;
    logic signed[ADD_W-1:0] ac [COLUMN];
    logic signed[WIDTH-1:0] re [COLUMN];
    logic valid_out;

    logic signed[ADD_W-1:0] ac_1 [COLUMN];
    logic signed[ADD_W-1:0] ac_2 [COLUMN];
    logic signed[ADD_W-1:0] ac_3 [COLUMN];
    logic signed[ADD_W-1:0] ac_4 [COLUMN];

    requantization_unit dut (.clk(clk), .rst_n(rst_n), .valid_in(valid_in), .ac(ac), .re(re), .valid_out(valid_out));

    initial begin
        clk = 1'b0;
        forever #5 clk = ~clk;
    end

    task automatic execution(input logic v_in, input logic signed[ADD_W-1:0] ac_in [COLUMN]);
        @(negedge clk);
        valid_in <= v_in;
        ac <= ac_in;

        @(posedge clk);
        #1

        $display("Requantization Unit execution occured.");
        $display("valid_out = %b",valid_out);
        for(int i = 0; i < COLUMN; i++) begin
            $display("re[%0d] = %0d",i,re[i]);
        end
        $display("=============================");

        valid_in <= '0;
    endtask

    initial begin
        rst_n = 0;
        valid_in = 0;

        ac_1 = '{1000,5000};
        ac_2 = '{10000, 25000};
        ac_3 = '{50000, 60000};
        ac_4 = '{63500, 70000};

        @(negedge clk);
        rst_n = 1;

        execution(1'b1,ac_1);
        execution(1'b1,ac_2);
        execution(1'b1,ac_3);
        execution(1'b1,ac_4);

        execution(1'b0,ac_1);

        $display("Requantization Unit Test completed.");
        $finish;
    end

endmodule
