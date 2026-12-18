`timescale 1ns / 1ps

module t_IDU;

    localparam int DATA_WIDTH = 21;
    localparam int DESTINATION_WIDTH = 3;
    localparam int SOURCE_WIDTH = 3;
    localparam int EXTRA_SOURCE_WIDTH = 12;

    logic [DATA_WIDTH-1:0] instruction;
    logic [DESTINATION_WIDTH-1:0] destination;
    logic [SOURCE_WIDTH-1:0] source;
    logic [EXTRA_SOURCE_WIDTH-1:0] extra_source;
    logic illegal_instr;
    logic c_mem;
    logic ex_relu;
    logic ex_matmul;
    logic ex_add;
    logic l_tile;
    logic s_tile;

    IDU #(
        .DATA_WIDTH(DATA_WIDTH),
        .DESTINATION_WIDTH(DESTINATION_WIDTH),
        .SOURCE_WIDTH(SOURCE_WIDTH),
        .EXTRA_SOURCE_WIDTH(EXTRA_SOURCE_WIDTH)    
    ) dut (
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

    task automatic instruction_decode(input logic [DATA_WIDTH-1:0] instr);
        instruction = instr;
        #1;
        
        
        $display("=======================");
        $display("Instruction Decoded");
        $display("destination = %0d", destination);
        $display("source = %0d", source);
        $display("extra_source = %0d", extra_source);
        $display("illegal_instr = %b", illegal_instr);
        $display("c_mem = %b", c_mem);
        $display("ex_relu = %b", ex_relu);
        $display("ex_matmul = %b", ex_matmul);
        $display("ex_add = %b", ex_add);
        $display("l_tile = %b", l_tile);
        $display("s_tile = %b", s_tile);
        $display("=======================");

    endtask

    initial begin

        instruction_decode(21'b000_011_000_000000000000);
        instruction_decode(21'b001_011_000_000000000000);
        instruction_decode(21'b010_011_000_001000000000);
        instruction_decode(21'b011_011_000_001000000000);
        instruction_decode(21'b100_100_010_000001000000);
        instruction_decode(21'b101_011_011_000001000001);

        $finish;
    end

endmodule
