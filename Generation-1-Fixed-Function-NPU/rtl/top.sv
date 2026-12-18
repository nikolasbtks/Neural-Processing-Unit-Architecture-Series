`timescale 1ns / 1ps

module top #(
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
    output logic signed [WIDTH-1:0] y [ROW],
    output logic valid_out
);
    logic wr_r;
    logic signed [WIDTH-1:0] a_r;
    logic signed [WIDTH-1:0] w_r;
    logic signed [ACC_W-1:0] b_r;
    logic start_r;

    logic signed [WIDTH-1:0] data_out_a [ROW*COLUMN];
    logic signed [WIDTH-1:0] data_out_w [ROW*COLUMN];
    logic signed [ACC_W-1:0] data_out_b [ROW*COLUMN];
    logic valid_out_d_g;

    logic signed [WIDTH-1:0] a [ROW*COLUMN];
    logic signed [WIDTH-1:0] w [ROW];
    logic signed [ACC_W-1:0] bi [ROW];
    logic valid_out_d_c;

    data_gatherer d_g (.clk(clk), .rst_n(rst_n), .wr(wr_r), .data_in_a(a_r), .data_in_w(w_r), .data_in_b(b_r), .start(start_r), .data_out_a(data_out_a), .data_out_w(data_out_w), .data_out_b(data_out_b), .valid_out(valid_out_d_g));
    data_controller d_c (.clk(clk), .rst_n(rst_n), .valid_in(valid_out_d_g), .data_out_a(data_out_a), .data_out_w(data_out_w), .data_out_b(data_out_b), .a(a), .w(w), .bi(bi), .valid_out(valid_out_d_c));
    compute_unit c_u (.clk(clk), .rst_n(rst_n), .valid_in(valid_out_d_c), .a(a), .w(w), .bi(bi), .y(y), .valid_out(valid_out));

    always_ff @(posedge clk) begin
        wr_r <= wr;
        a_r <= data_in_a;
        w_r <= data_in_w;
        b_r <= data_in_b;
        start_r <= start;
    end
endmodule