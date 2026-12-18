`timescale 1ns / 1ps

module t_loader;
    localparam int MEM_DEPTH = 4;
    localparam int WIDTH = 8;

    logic clk;
    logic rst_n;
    logic wr;
    logic signed [WIDTH-1:0] data_in;
    logic empty;
    logic signed [WIDTH-1:0] data_out;
    logic we;
    logic valid_out;
    logic full;
    
    loader dut (.clk(clk), .rst_n(rst_n), .wr(wr), .data_in(data_in), .empty(empty), .data_out(data_out), .we(we), .valid_out(valid_out), .full(full));
    
    initial begin
        clk = 1'b0;
        forever #5 clk = ~clk;
    end
    
    task automatic load_value(input logic w, input logic [WIDTH-1:0] d_i, input logic em);
        @(negedge clk);
        rst_n = 1;
        wr = w;
        data_in = d_i;
        empty = em;
        
        @(posedge clk);
        
        if (wr && !full) begin
            $display("Write is allowed, wr = %b - output = %0d , valid_out = %b, we = %b, full = %b - COUNTER = %0d",wr, data_out, valid_out, we, full, dut.counter);
            $display("input = %0d, COUNTER = %0d", data_in, dut.counter);
            $display("----");
        end
        else if (!wr && !full) begin
            $display("Write forbidden, wr = %b - output = %0d , valid_out = %b, we = %b, full = %b - COUNTER = %0d",wr, data_out, valid_out, we, full, dut.counter);
            $display("input = %0d, COUNTER = %0d", data_in, dut.counter);
            $display("----");
        end
        else begin
            $display("Write forbidden because memory is full, wr = %b - output = %0d , valid_out = %b, we = %b, full = %b - COUNTER = %0d",wr, data_out, valid_out, we, full, dut.counter);
            $display("input = %0d, COUNTER = %0d", data_in, dut.counter);
            $display("----");
        end        
    endtask
    
    
    initial begin
        rst_n = 0;
        wr = 0;
        
        load_value(1'b0, 7'd2,1'b0);
        
        load_value(1'b1, 7'd2,1'b0);
        load_value(1'b1, 7'd3,1'b0);
        load_value(1'b1, 7'd4,1'b0);
        load_value(1'b1, 7'd5,1'b0);
        
        load_value(1'b1, 7'd6,1'b0);
        load_value(1'b1, 7'd7,1'b0);
    
        $display("Loader Test finished.");
        $finish;
    end
endmodule