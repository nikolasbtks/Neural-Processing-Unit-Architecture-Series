`timescale 1ns / 1ps

module t_pe;
    logic clk;
    logic rst_n;
    logic signed[7:0] in_a;
    logic signed[7:0] in_b;
    logic signed[31:0] in_partial_sum;
    logic signed[31:0] out_partial_sum;

    pe dut(.clk(clk), .rst_n(rst_n), .in_a(in_a), .in_b(in_b), .in_partial_sum(in_partial_sum), .outout_partial_sum(out_partial_sum));
    
    initial begin
        clk = 1'b0;
        forever #5 clk = ~clk;
    end
    
    task automatic execute_and_check(input signed [7:0] a, input signed [7:0] b, input signed [31:0] p_s);
        begin
            @(negedge clk);
            in_a = a;
            in_b = b;
            in_partial_sum = p_s;
            
            @(posedge clk);
            #1;
            
            $display("in_a=%0d, in_b=%0d, in_partial_sum=%0d,  out_partial_sum=%0d", in_a, in_b, in_partial_sum, out_partial_sum);
        end
    endtask
    
    initial begin
        rst_n = 0;
        in_a = 0;
        in_b = 0;
        in_partial_sum = 0;
        
        repeat(2) @(negedge clk);
        rst_n = 1;
        
        execute_and_check(8'd1,8'd1,32'd0); 
        execute_and_check(8'd5,8'd5,32'd1); 
        execute_and_check(8'd3,8'd2,32'd26); 
        execute_and_check(8'd1,8'd1,32'd0); 
        
        repeat(2) @(negedge clk);
        $finish;    
    end
    
endmodule
