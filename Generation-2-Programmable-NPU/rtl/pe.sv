`timescale 1ns / 1ps

module pe #(
    parameter int MULT_WIDTH = 8,
    parameter int ACC_WIDTH = 32
)(
    input logic clk,
    input logic rst_n,
    input logic valid,
    input logic signed[MULT_WIDTH-1:0] in_a,
    input logic signed[MULT_WIDTH-1:0] in_b,
    input logic signed[ACC_WIDTH-1:0] in_partial_sum,
    output logic signed[ACC_WIDTH-1:0] out_partial_sum
);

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
