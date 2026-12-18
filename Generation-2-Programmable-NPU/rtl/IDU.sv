`timescale 1ns / 1ps

module IDU#(
    parameter int DATA_WIDTH = 21,
    parameter int DESTINATION_WIDTH = 3,
    parameter int SOURCE_WIDTH = 3,
    parameter int EXTRA_SOURCE_WIDTH = 12
)(
    input logic [DATA_WIDTH-1:0] instruction,
    output logic [DESTINATION_WIDTH-1:0] destination,
    output logic [SOURCE_WIDTH-1:0] source,
    output logic [EXTRA_SOURCE_WIDTH-1:0] extra_source,
    output logic illegal_instr,
    output logic c_mem,
    output logic ex_relu,
    output logic ex_matmul,
    output logic ex_add,
    output logic l_tile,
    output logic s_tile
);

    decoder #(
        .DATA_WIDTH(DATA_WIDTH),
        .DESTINATION_WIDTH(DESTINATION_WIDTH),
        .SOURCE_WIDTH(SOURCE_WIDTH),
        .EXTRA_SOURCE_WIDTH(EXTRA_SOURCE_WIDTH)
    ) dec (
        .instruction(instruction),
        .destination(destination),
        .source(source),
        .extra_source(extra_source),
        .illegal_instr(illegal_instr),
        .c_mem(c_mem),
        .ex_relu(ex_relu),
        .ex_matmul(ex_matmul),
        .ex_add(ex_add),
        .l_tile(l_tile),
        .s_tile(s_tile)
    );

endmodule
