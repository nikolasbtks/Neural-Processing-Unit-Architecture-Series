`timescale 1ns / 1ps

module instruction_counter#(
    parameter int ADDR_WIDTH = 10
)(
    input logic clk,
    input logic rst_n,
    input logic en,
    output logic [ADDR_WIDTH-1:0] PC
);
    always_ff @(posedge clk) begin
        if (!rst_n) begin
            PC <= '0;
        end
        else if (en) begin
            PC <= PC + 1'b1;
        end
    end
endmodule
