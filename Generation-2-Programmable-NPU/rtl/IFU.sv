`timescale 1ns / 1ps

module IFU#(
    parameter int DATA_WIDTH = 21,
    parameter int ADDR_WIDTH = 10,
    parameter string INIT_FILE = "instruction_memory.mem"
)(
    input logic clk,
    input logic rst_n,
    input logic en,
    output logic [DATA_WIDTH-1:0] instruction,
    output logic valid
);
    logic [ADDR_WIDTH-1:0] PC;  
    
    instruction_counter #(
        .ADDR_WIDTH(ADDR_WIDTH)
    ) i_c (
        .clk(clk), 
        .rst_n(rst_n), 
        .en(en), 
        .PC(PC)
    );

    instruction_memory #(
        .DATA_WIDTH(DATA_WIDTH), 
        .ADDR_WIDTH(ADDR_WIDTH), 
        .INIT_FILE(INIT_FILE)
    ) i_m (
        .clk(clk), 
        .rst_n(rst_n),
        .en(en), 
        .addr(PC), 
        .dout(instruction),
        .valid(valid)
    );

endmodule