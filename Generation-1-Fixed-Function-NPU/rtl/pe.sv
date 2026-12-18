`timescale 1ns / 1ps

module pe(
    input logic clk,
    input logic rst_n,
    input logic valid,
    input logic signed[7:0] in_a,
    input logic signed[7:0] in_b,
    input logic signed[31:0] in_partial_sum,
    output logic signed[31:0] out_partial_sum
);

    //logic signed[15:0] product;
    logic signed[31:0] result;
    
    assign result = in_partial_sum + in_a * in_b;
    
    always_ff @(posedge clk) begin
        if (!rst_n) begin
            out_partial_sum <= '0;
        end
        else if (valid) begin
            out_partial_sum <= result;
        end
    end
endmodule
