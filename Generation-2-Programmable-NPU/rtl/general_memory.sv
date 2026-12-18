`timescale 1ns / 1ps

module general_memory #(
    parameter int DATA_WIDTH = 32,
    parameter int ADDR_WIDTH = 8,
    parameter int DEPTH = 1 << ADDR_WIDTH,
    parameter string INIT_FILE = "general_memory.mem"
)(
    input logic clk,
    input logic rst_n,
    input logic rd_en,
    input logic wr_en,
    input logic [ADDR_WIDTH-1:0] addr,
    input logic signed [DATA_WIDTH-1:0] din,
    output logic signed [DATA_WIDTH-1:0] dout,
    output logic valid_rd,   
    output logic valid_wr,    

    input logic host_rd_en,
    input logic [ADDR_WIDTH-1:0] host_addr,
    output logic [DATA_WIDTH-1:0] host_dout,
    output logic host_valid
);

    memory #(
        .DATA_WIDTH(DATA_WIDTH),
        .ADDR_WIDTH(ADDR_WIDTH),
        .DEPTH(DEPTH),
        .MODE(1'b1),
        .INIT_FILE(INIT_FILE)
    ) rom_general_memory (
        .clk(clk),
        .rst_n(rst_n),
        .rd_en(rd_en),
        .wr_en(wr_en),
        .clear_all(1'b0),
        .din(din),
        .addr(addr),
        .dout(dout),
        .valid_rd(valid_rd),
        .valid_wr(valid_wr),
        .valid_cl(),
        .host_rd_en(host_rd_en),
        .host_addr(host_addr),
        .host_dout(host_dout),
        .host_valid(host_valid)
    );
endmodule
