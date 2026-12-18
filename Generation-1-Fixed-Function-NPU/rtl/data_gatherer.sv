`timescale 1ns / 1ps

module data_gatherer #(
    parameter int MEM_DEPTH = 4,
    parameter int WIDTH = 8,
    parameter int ACC_W = 32,
    parameter int ROW = 2,
    parameter int COLUMN = 2
)(
    input logic clk,
    input logic rst_n,
    input logic wr,
    input logic signed [WIDTH-1:0] data_in_a,
    input logic signed [WIDTH-1:0] data_in_w,
    input logic signed [ACC_W-1:0] data_in_b,
    input logic start,
    output logic signed [WIDTH-1:0] data_out_a [ROW*COLUMN],
    output logic signed [WIDTH-1:0] data_out_w [ROW*COLUMN],
    output logic signed [ACC_W-1:0] data_out_b [ROW*COLUMN],
    output logic valid_out
);
    logic signed [WIDTH-1:0] data_inter_a;
    logic signed [WIDTH-1:0] data_inter_w;
    logic signed [ACC_W-1:0] data_inter_b;
    
    logic [$clog2(MEM_DEPTH)-1:0] addr_a;
    logic [$clog2(MEM_DEPTH)-1:0] addr_w;
    logic [$clog2(MEM_DEPTH)-1:0] addr_b;
    
    logic we_a;
    logic we_w;
    logic we_b;

    logic valid_inter_a;
    logic valid_inter_w;
    logic valid_inter_b;
    
    logic full_a;
    logic full_w;
    logic full_b;    
    
    loader lo_a (.clk(clk),.rst_n(rst_n),.wr(wr),.data_in(data_in_a),.start(start),.data_out(data_inter_a),.addr(addr_a),.we(we_a),.full(full_a));
    loader lo_w (.clk(clk),.rst_n(rst_n),.wr(wr),.data_in(data_in_w),.start(start),.data_out(data_inter_w),.addr(addr_w),.we(we_w),.full(full_w));
    loader #(.WIDTH(ACC_W)) lo_b (.clk(clk),.rst_n(rst_n),.wr(wr),.data_in(data_in_b),.start(start),.data_out(data_inter_b),.addr(addr_b),.we(we_b),.full(full_b));
    
    feeder fe_a (.clk(clk),.rst_n(rst_n),.data_in(data_inter_a),.valid_in(we_a),.addr(addr_a),.full(full_a),.data_out(data_out_a),.valid_out(valid_inter_a));
    feeder fe_w (.clk(clk),.rst_n(rst_n),.data_in(data_inter_w),.valid_in(we_w),.addr(addr_w),.full(full_w),.data_out(data_out_w),.valid_out(valid_inter_w));
    feeder #(.WIDTH(ACC_W)) fe_b (.clk(clk),.rst_n(rst_n),.data_in(data_inter_b),.valid_in(we_b),.full(full_b),.addr(addr_b),.data_out(data_out_b),.valid_out(valid_inter_b));
    
    assign valid_out = valid_inter_a && valid_inter_w && valid_inter_b;
endmodule