`timescale 1ns / 1ps

module Top #(
    parameter int DATA_WIDTH = 21,
    parameter int DESTINATION_WIDTH = 3,
    parameter int SOURCE_WIDTH = 3,
    parameter int EXTRA_SOURCE_WIDTH = 12,
    //parameter int INSTR_ADDR_WIDTH = 10,
    //parameter int TM_ADDR_WIDTH = 2,
    parameter string INSTRUCTION_INIT_FILE = "instruction_memory.mem",
    parameter int GM_ADDR_WIDTH = 8,
    parameter int GM_DATA_WIDTH = 32
)(
    input logic clk,
    input logic rst_n,

    output logic [DATA_WIDTH-1:0] instruction_rg,
    output logic [DESTINATION_WIDTH-1:0] destination_rg,
    output logic [SOURCE_WIDTH-1:0] source_rg,
    output logic [EXTRA_SOURCE_WIDTH-1:0] extra_source_rg,

    output logic illegal_instr_rg,
    output logic c_mem_rg,
    output logic ex_relu_rg,
    output logic ex_matmul_rg,
    output logic ex_add_rg,
    output logic l_tile_rg,   
    output logic s_tile_rg,

    input logic host_rd_en,
    input logic [GM_ADDR_WIDTH-1:0] host_addr,
    output logic [GM_DATA_WIDTH-1:0] host_dout,
    output logic host_valid
);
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

    logic en;

    logic fetch_valid;
    logic decode_valid;
    logic execute_valid;

    IFU #(
        .DATA_WIDTH(DATA_WIDTH),
        //.ADDR_WIDTH(INSTR_ADDR_WIDTH),
        .INIT_FILE(INSTRUCTION_INIT_FILE)
    ) ifu (
        .clk(clk),
        .rst_n(rst_n),
        .en(en),
        .instruction(instruction),
        .valid(fetch_valid)
    );

    IDU #(
        .DATA_WIDTH(DATA_WIDTH),
        .DESTINATION_WIDTH(DESTINATION_WIDTH),
        .SOURCE_WIDTH(SOURCE_WIDTH),
        .EXTRA_SOURCE_WIDTH(EXTRA_SOURCE_WIDTH)
    ) idu (
        .instruction(instruction_rg),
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

    EXU #(
        .DESTINATION_WIDTH(DESTINATION_WIDTH),
        .SOURCE_WIDTH(SOURCE_WIDTH),
        .EXTRA_SOURCE_WIDTH(EXTRA_SOURCE_WIDTH)
        //.ADDR_WIDTH(INSTR_ADDR_WIDTH)
    ) exu (
        .clk(clk),
        .rst_n(rst_n),
        .destination(destination_rg),
        .source(source_rg),
        .extra_source(extra_source_rg),
        .illegal_instr(illegal_instr_rg),
        .c_mem(c_mem_rg),
        .ex_relu(ex_relu_rg),
        .ex_matmul(ex_matmul_rg),
        .ex_add(ex_add_rg),
        .l_tile(l_tile_rg),
        .s_tile(s_tile_rg),
        .en(en),
        .host_rd_en(host_rd_en),
        .host_addr(host_addr),
        .host_dout(host_dout),
        .host_valid(host_valid)
    );

    always_ff @(posedge clk) begin
        if (!rst_n) begin
            instruction_rg <= '0;
            destination_rg <= '0;
            source_rg <= '0;
            extra_source_rg <= '0;
            illegal_instr_rg <= '0;
            c_mem_rg <= '0;
            ex_relu_rg <= '0;
            ex_matmul_rg <= '0;
            ex_add_rg <= '0;
            l_tile_rg <= '0;
            s_tile_rg <= '0;
        end
        else if (en) begin
            if (fetch_valid) begin
                instruction_rg <= instruction;
            end
            if (decode_valid) begin
                destination_rg <= destination;
                source_rg <= source;
                extra_source_rg <= extra_source;
            end
            //  if (execute_valid) begin
            //      here stays the data which are forwarded from EXU to GM through the pipeline
            //  end
            illegal_instr_rg <= decode_valid & illegal_instr;
            c_mem_rg <= decode_valid & c_mem;
            ex_relu_rg <= decode_valid & ex_relu;
            ex_matmul_rg <= decode_valid & ex_matmul;
            ex_add_rg <= decode_valid & ex_add;
            l_tile_rg <= decode_valid & l_tile;
            s_tile_rg <= decode_valid & s_tile;
        end
    end


    always_ff @(posedge clk) begin
        if (!rst_n) begin
            decode_valid <= '0;
            execute_valid <= '0;
        end
        else if (en) begin
            decode_valid <= fetch_valid;
            execute_valid <= decode_valid;
        end
    end
endmodule