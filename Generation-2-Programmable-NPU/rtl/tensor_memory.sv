`timescale 1ns / 1ps

module tensor_memory #(
    parameter int SELECT_WIDTH = 2,
    parameter int DATA_WIDTH = 32,
    parameter int ADDR_WIDTH = 2,
    parameter int DEPTH = 1 << ADDR_WIDTH,
    parameter string INIT_FILE = "temporary_memory.mem",
    parameter string SRAM_A_FILE = "sram_a.mem",
    parameter string SRAM_B_FILE = "sram_b.mem"
)(
    input logic clk,
    input logic rst_n,

    input logic clear_all,
    input logic [SELECT_WIDTH-1:0] select,
    output logic valid_cl,

    input logic signed [DATA_WIDTH-1:0] din_1,
    input logic [ADDR_WIDTH-1:0] addr_1,
    output logic signed [DATA_WIDTH-1:0] dout_1,
    input logic rd_en_1,
    input logic wr_en_1,
    output logic valid_rd_1,
    output logic valid_wr_1,

    input logic signed [DATA_WIDTH-1:0] din_2,
    input logic [ADDR_WIDTH-1:0] addr_2,
    output logic signed [DATA_WIDTH-1:0] dout_2,
    input logic rd_en_2,
    input logic wr_en_2,
    output logic valid_rd_2,
    output logic valid_wr_2,

    input logic signed [DATA_WIDTH-1:0] din_3,
    input logic [ADDR_WIDTH-1:0] addr_3,
    output logic signed [DATA_WIDTH-1:0] dout_3,
    input logic rd_en_3,
    input logic wr_en_3,
    output logic valid_rd_3,
    output logic valid_wr_3,

    input logic signed [DATA_WIDTH-1:0] din_4,
    input logic [ADDR_WIDTH-1:0] addr_4,
    output logic signed [DATA_WIDTH-1:0] dout_4,    
    input logic rd_en_4,
    input logic wr_en_4,
    output logic valid_rd_4,
    output logic valid_wr_4  
);
    import pkg::*;

    select_e slc;
    select_e slc_q;

    logic a_select;
    logic b_select;
    logic c_select;
    logic d_select;

    logic a_valid_cl;
    logic b_valid_cl;
    logic c_valid_cl;
    logic d_valid_cl;

    assign slc = select_e'(select);

    always_ff @(posedge clk) begin
        if (!rst_n) begin
            slc_q <= SELECT_A;
        end
        else begin
            slc_q <= slc;
        end
    end

    always_comb begin
        a_select = 1'b0;
        b_select = 1'b0;
        c_select = 1'b0;
        d_select = 1'b0;

        unique case (slc) 
            SELECT_A : begin
                a_select = 1'b1;
            end

            SELECT_B : begin
                b_select = 1'b1;
            end

            SELECT_C : begin
                c_select = 1'b1;
            end

            SELECT_D : begin
                d_select = 1'b1;
            end
            default: ;
        endcase
    end

    always_comb begin
        valid_cl = 1'b0;

        unique case (slc_q) 
            SELECT_A : begin
                valid_cl = a_valid_cl;
            end

            SELECT_B : begin
                valid_cl = b_valid_cl;
            end

            SELECT_C : begin  
                valid_cl = c_valid_cl;
            end

            SELECT_D : begin
                valid_cl = d_valid_cl;
            end
            default: ;
        endcase
    end

    memory #(
        .DATA_WIDTH(DATA_WIDTH),
        .ADDR_WIDTH(ADDR_WIDTH),
        .DEPTH(DEPTH),
        .MODE(1'b0),
        .INIT_FILE(SRAM_A_FILE)
    ) a_memory (
        .clk(clk),
        .rst_n(rst_n),
        .rd_en(rd_en_1),
        .wr_en(wr_en_1),
        .clear_all(clear_all & a_select),
        .din(din_1),
        .addr(addr_1),
        .dout(dout_1),
        .valid_rd(valid_rd_1),
        .valid_wr(valid_wr_1),
        .valid_cl(a_valid_cl),
        .host_rd_en(),
        .host_addr(),
        .host_dout(),
        .host_valid()
    );

    memory #(
        .DATA_WIDTH(DATA_WIDTH),
        .ADDR_WIDTH(ADDR_WIDTH),
        .DEPTH(DEPTH),
        .MODE(1'b0),
        .INIT_FILE(SRAM_B_FILE)
    ) b_memory (
        .clk(clk),
        .rst_n(rst_n),
        .rd_en(rd_en_2),
        .wr_en(wr_en_2),
        .clear_all(clear_all & b_select),
        .din(din_2),
        .addr(addr_2),
        .dout(dout_2),
        .valid_rd(valid_rd_2),
        .valid_wr(valid_wr_2),
        .valid_cl(b_valid_cl),
        .host_rd_en(),
        .host_addr(),
        .host_dout(),
        .host_valid()
    );

    memory #(
        .DATA_WIDTH(DATA_WIDTH),
        .ADDR_WIDTH(ADDR_WIDTH),
        .DEPTH(DEPTH),
        .MODE(1'b0),
        .INIT_FILE(INIT_FILE)
    ) c_memory (
        .clk(clk),
        .rst_n(rst_n),
        .rd_en(rd_en_3),
        .wr_en(wr_en_3),
        .clear_all(clear_all & c_select),
        .din(din_3),
        .addr(addr_3),
        .dout(dout_3),
        .valid_rd(valid_rd_3),
        .valid_wr(valid_wr_3),
        .valid_cl(c_valid_cl),
        .host_rd_en(),
        .host_addr(),
        .host_dout(),
        .host_valid()
    );        

    memory #(
        .DATA_WIDTH(DATA_WIDTH),
        .ADDR_WIDTH(ADDR_WIDTH),
        .DEPTH(DEPTH),
        .MODE(1'b0),
        .INIT_FILE(INIT_FILE)
    ) d_memory (
        .clk(clk),
        .rst_n(rst_n),
        .rd_en(rd_en_4),
        .wr_en(wr_en_4),
        .clear_all(clear_all & d_select),
        .din(din_4),
        .addr(addr_4),
        .dout(dout_4),
        .valid_rd(valid_rd_4),
        .valid_wr(valid_wr_4),
        .valid_cl(d_valid_cl),
        .host_rd_en(),
        .host_addr(),
        .host_dout(),
        .host_valid()
    );


endmodule
