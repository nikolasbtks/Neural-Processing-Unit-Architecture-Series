`timescale 1ns / 1ps

module systolic_array#(
    parameter int ROW = 2,
    parameter int COLUMN = 2,
    parameter int DATA_WIDTH = 32,
    parameter int MULT_WIDTH = 8,
    parameter int ACC_WIDTH = 32
)(
    input logic clk,
    input logic rst_n,
    input logic valid_in,
    input logic signed [DATA_WIDTH-1:0] operand_1 [ROW*COLUMN],
    input logic signed [DATA_WIDTH-1:0] operand_2 [COLUMN],
    output logic signed [ACC_WIDTH-1:0] result [ROW],
    output logic valid_out
);
    logic valid_delay [COLUMN][COLUMN];
    logic valid_col [COLUMN];
    
    logic signed [MULT_WIDTH-1:0] b_delay [COLUMN][COLUMN];
    logic signed [MULT_WIDTH-1:0] b_col [COLUMN];
    
    logic signed [ACC_WIDTH-1:0] sum_bus [ROW][COLUMN+1];
    
    always_ff @(posedge clk) begin
        if (!rst_n) begin
            for (int col = 0; col < COLUMN; col++) begin
                for (int d = 0; d < COLUMN; d++) begin
                    valid_delay[col][d] <= 1'b0;
                    b_delay[col][d] <= '0;
                end
            end
        end
        else begin
            for (int col = 1; col < COLUMN; col++) begin
                valid_delay[col][0] <= valid_in;
                b_delay[col][0] <= operand_2[col][MULT_WIDTH-1:0];
                for (int d = 1; d < COLUMN; d++) begin
                    valid_delay[col][d] <= valid_delay[col][d-1];
                    b_delay[col][d] <= b_delay[col][d-1];
                end
            end
        end
    end
    
    assign valid_col[0] = valid_in;
    assign b_col[0] = operand_2[0][MULT_WIDTH-1:0];
    
    genvar g;
    generate
        for (g = 1; g < COLUMN; g++) begin
            assign valid_col[g] = valid_delay[g][g-1];
            assign b_col[g] = b_delay[g][g-1];
        end
    endgenerate
    
    genvar i,j;
    generate
        for (i = 0; i < ROW; i++) begin : row_gen
            for (j = 0; j < COLUMN; j++) begin : col_gen
                pe pe_inst (
                    .clk (clk),
                    .rst_n (rst_n),
                    .valid (valid_col[j]),
                    .in_a ($signed(operand_1[i*COLUMN+j][MULT_WIDTH-1:0])),
                    .in_b (b_col[j]),
                    .in_partial_sum (sum_bus[i][j]),
                    .out_partial_sum (sum_bus[i][j+1])
                );
            end
        end
    endgenerate
    
    always_ff @(posedge clk) begin
        if (!rst_n) begin
            valid_out <= 1'b0;
        end
        else begin
            valid_out <= valid_col[COLUMN-1];
        end
    end
    
    genvar k;
    generate
        for (k = 0; k < ROW; k++) begin
            assign result[k] = sum_bus[k][COLUMN];
        end
    endgenerate
    
    genvar p;
    generate
        for (p = 0; p < ROW; p++) begin
            assign sum_bus[p][0] = '0;
        end
    endgenerate
endmodule
