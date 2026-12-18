`timescale 1ns / 1ps

module bias_unit#(
    parameter int COLUMN = 2,
    parameter int ACC_W = 32,
    parameter int ADD_W = 33
)(
    input logic clk,
    input logic rst_n,
    input logic valid_in,
    input logic signed[ACC_W-1:0] y [COLUMN],
    input logic signed[ACC_W-1:0] b_m [COLUMN],
    output logic signed[ADD_W-1:0] b_o [COLUMN],
    output logic valid_out
);

    always_ff @(posedge clk) begin
        if (!rst_n) begin
            valid_out <= 1'b0;
            for (int i = 0; i < COLUMN; i++) begin
                b_o[i] <= '0;
            end
        end
        else if (valid_in) begin
            for (int i = 0; i < COLUMN; i++) begin
                b_o[i] <= y[i] + b_m[i];
            end
            valid_out <= valid_in;
        end
        else begin
            valid_out <= 1'b0;
        end
    end
endmodule