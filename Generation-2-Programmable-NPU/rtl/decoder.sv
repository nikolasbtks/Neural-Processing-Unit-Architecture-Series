`timescale 1ns / 1ps

module decoder #(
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
    import pkg::*;

    opcode_e opcode;

    assign destination = instruction[17:15];
    assign source = instruction[14:12];
    assign extra_source = instruction[11:0];

    logic [2:0] row_start;
    logic [2:0] row_end;
    logic [2:0] column_start;
    logic [2:0] column_end;

    assign row_start = extra_source[11:9];
    assign row_end = extra_source[8:6];
    assign column_start = extra_source[5:3];
    assign column_end = extra_source[2:0];

    logic valid_coordinates;
    assign valid_coordinates = (row_end > row_start) && 
                               (column_end > column_start) &&
                               (row_end - row_start == 1) && 
                               (column_end - column_start == 1) && 
                               (row_end <= 3'd6) && 
                               (column_end <= 3'd6);

    logic valid_matrix_ids;
    assign valid_matrix_ids = (destination <= 3'd3) && (source <= 3'd3);

    always_comb begin
        illegal_instr = 1'b0;
        c_mem = 1'b0;
        ex_relu = 1'b0;
        ex_matmul = 1'b0;
        ex_add = 1'b0;
        l_tile = 1'b0;
        s_tile = 1'b0;

        opcode = opcode_e'(instruction[20:18]);

        unique case (opcode)
            OPCODE_CLEAR : begin
                c_mem = 1'b1;
            end
            
            OPCODE_RELU : begin
                ex_relu = 1'b1;
            end
            
            OPCODE_MATMUL : begin
                ex_matmul = 1'b1;
            end
            
            OPCODE_ADD : begin
                ex_add = 1'b1;
            end
            
            OPCODE_LOAD_TILE : begin
                if (valid_coordinates && valid_matrix_ids) begin
                    l_tile = 1'b1;
                end
                else begin
                    illegal_instr = 1'b1;
                end
            end
            
            OPCODE_STORE_TILE : begin
                if (valid_coordinates && valid_matrix_ids) begin
                    s_tile = 1'b1;
                end
                else begin
                    illegal_instr = 1'b1;
                end
            end

            default: begin
                illegal_instr = 1'b1;
            end
        endcase
    end

endmodule
