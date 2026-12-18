`timescale 1ns / 1ps

module requantization_unit#(
    parameter int COLUMN = 2,
    parameter int ADD_W = 33,
    parameter int WIDTH = 8,
    parameter int SHIFT = 4
)(
    input logic clk,
    input logic rst_n,
    input logic valid_in,
    input logic signed[ADD_W-1:0] ac [COLUMN],
    output logic signed[WIDTH-1:0] re [COLUMN],
    output logic valid_out  
);
    logic signed [ADD_W-1:0] rounded [COLUMN];
    logic signed [WIDTH-1:0] result [COLUMN];
    
    genvar i;
    generate
        for (i = 0; i < COLUMN; i++) begin
            assign rounded[i] = (ac[i] + (33'sd1 <<< (SHIFT - 1))) >>> SHIFT;
        end
    endgenerate;
    
    always_comb begin
        for (int i = 0; i < COLUMN; i++) begin
            if (rounded[i] > 33'sd127) result[i] = 8'sd127;
            else if (rounded[i] < -33'sd128) result[i] = -8'sd128;
            else result[i] = rounded[i][7:0];
        end
    end
    
    always_ff @(posedge clk) begin
        if (!rst_n) begin
            valid_out <= 1'b0;
            for (int i = 0; i < COLUMN; i++) begin
                re[i] <= '0;
            end
        end
        else if (valid_in) begin
            for (int i = 0; i < COLUMN; i++) begin
                re[i] <= result[i];
            end
            valid_out <= valid_in;
        end
        else begin
            valid_out <= 1'b0;
        end
    end
endmodule