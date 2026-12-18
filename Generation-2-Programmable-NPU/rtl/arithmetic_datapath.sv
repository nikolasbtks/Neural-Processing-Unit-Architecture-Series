`timescale 1ns / 1ps

module arithmetic_datapath #(
    parameter int DESTINATION_WIDTH = 3,
    parameter int SOURCE_WIDTH = 3,
    parameter int EXTRA_SOURCE_WIDTH = 12,
    parameter int DATA_WIDTH = 32,
    parameter int ADDR_WIDTH = 2,
    parameter int MEM_DEPTH = 4,
    parameter int ROW = 2,
    parameter int COLUMN = 2
)(
    input logic clk,
    input logic rst_n,
    input logic signed [DATA_WIDTH-1:0] operand_1 [ROW*COLUMN],
    input logic signed [DATA_WIDTH-1:0] operand_2 [ROW*COLUMN],
    input logic valid_out_1,
    input logic valid_out_2,
    input logic instr_relu,
    input logic instr_matmul,
    input logic instr_add,
    output logic signed [DATA_WIDTH-1:0] result [ROW*COLUMN],
    output logic valid_rs
);
    logic signed [DATA_WIDTH-1:0] rs_1 [ROW*COLUMN];
    logic signed [DATA_WIDTH-1:0] rs_2 [ROW*COLUMN];
    logic signed [DATA_WIDTH-1:0] rs_3 [ROW*COLUMN];

    logic valid_rs_1;
    logic valid_rs_2;
    logic valid_rs_3;

    activation_unit #(
        .COLUMN(COLUMN),
        .ROW(ROW),
        .DATA_WIDTH(DATA_WIDTH)
    ) a_u (
        .clk(clk),
        .rst_n(rst_n),
        .valid_in(valid_out_1 && instr_relu),
        .operand(operand_1),
        .result(rs_1),
        .valid_rs(valid_rs_1)
    );

    bias_addition_unit #(
        .COLUMN(COLUMN),
        .ROW(ROW),
        .DATA_WIDTH(DATA_WIDTH)
    ) b_a_u (
        .clk(clk),
        .rst_n(rst_n),
        .valid_in(valid_out_2 && valid_out_1 && instr_add),
        .operand_1(operand_1),
        .operand_2(operand_2),
        .result(rs_2),
        .valid_rs(valid_rs_2)
    );

    matrix_multiplication_unit #(
        .COLUMN(COLUMN),
        .ROW(ROW),
        .DATA_WIDTH(DATA_WIDTH)
    ) m_m_u (
        .clk(clk),
        .rst_n(rst_n),
        .valid_in(valid_out_2 && valid_out_1 && instr_matmul),
        .operand_1(operand_1),
        .operand_2(operand_2),
        .result(rs_3),
        .valid_rs(valid_rs_3)
    );

    always_comb begin
        result = '{default: '0};
        valid_rs = '0;
        if (instr_relu) begin
            result = rs_1;
            valid_rs = valid_rs_1;
        end
        else if (instr_add) begin
            result = rs_2;
            valid_rs = valid_rs_2;
        end
        else if (instr_matmul) begin
            result = rs_3;
            valid_rs = valid_rs_3;
        end
    end

endmodule