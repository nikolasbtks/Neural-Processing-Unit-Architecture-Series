`timescale 1ns / 1ps

module activation_unit #(
    parameter int COLUMN = 2,
    parameter int ADD_W = 33
)(
    input logic clk,
    input logic rst_n,
    input logic valid_in,
    input logic signed[ADD_W-1:0] b [COLUMN],
    output logic signed[ADD_W-1:0] ac [COLUMN],
    output logic valid_out
);
    always_ff @(posedge clk) begin
        if (!rst_n) begin
            valid_out <= 1'b0;
            for (int i = 0; i < COLUMN; i++) begin
                ac[i] <= 33'd0;
            end
        end
        else if (valid_in) begin
            for (int i = 0; i < COLUMN; i++) begin
                if (b[i] < 0) begin
                    ac[i] <= 33'd0;
                end 
                else begin
                    ac[i] <= b[i];
                end
                valid_out <= valid_in;
            end
        end
        else begin
            valid_out <= 1'b0;
        end
    end
endmodule