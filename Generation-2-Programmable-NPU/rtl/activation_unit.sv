`timescale 1ns / 1ps

module activation_unit #(
    parameter int COLUMN = 2,
    parameter int ROW = 2,
    parameter int DATA_WIDTH = 32
)(
    input logic clk,
    input logic rst_n,
    input logic valid_in,
    input logic signed [DATA_WIDTH-1:0] operand [COLUMN*ROW],
    output logic signed [DATA_WIDTH-1:0] result [COLUMN*ROW],
    output logic valid_rs
);
    always_ff @(posedge clk) begin
        if (!rst_n) begin
            valid_rs <= 1'b0;
            for (int i = 0; i < COLUMN*ROW; i++) begin
                result[i] <= '0;
            end
        end
        else if (valid_in) begin
            for (int i = 0; i < COLUMN*ROW; i++) begin
                if (operand[i] < 0) begin
                    result[i] <= '0;
                end 
                else begin
                    result[i] <= operand[i];
                end
                valid_rs <= valid_in;
            end
        end
        else begin
            valid_rs <= 1'b0;
        end
    end
endmodule