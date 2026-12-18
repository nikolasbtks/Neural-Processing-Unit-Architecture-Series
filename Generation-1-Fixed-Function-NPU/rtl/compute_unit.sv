`timescale 1ns / 1ps

module compute_unit#(
    parameter int ROW = 2,
    parameter int COLUMN = 2,
    parameter int WIDTH = 8,
    parameter int ACC_W = 32,
    parameter int ADD_W = 33
)(
    input logic clk,
    input logic rst_n,
    input logic valid_in,
    input logic signed [WIDTH-1:0] a [ROW*COLUMN],
    input logic signed [WIDTH-1:0] w [ROW],
    input logic signed [ACC_W-1:0] bi [ROW],
    output logic signed [WIDTH-1:0] y [ROW],
    output logic valid_out
);

    logic signed [WIDTH-1:0] a_r [ROW*COLUMN];
    logic signed [WIDTH-1:0] w_r [ROW];

    logic valid_out_s;
    logic signed [ACC_W-1:0] s_o [ROW];
    
    logic valid_out_b;
    logic signed [ADD_W-1:0] b_o [ROW];    
 
    logic valid_out_a;
    logic signed [ADD_W-1:0] ac [ROW];    

    logic valid_out_r;
    logic signed [WIDTH-1:0] re [ROW];  

    logic signed [ACC_W-1:0] bi_delay [ROW];
    logic signed [ACC_W-1:0] bi_r [ROW];
    
    always_ff @(posedge clk) begin
        for (int i = 0; i < ROW; i++) begin
            bi_delay[i] <= bi[i];
            bi_r[i] <= bi_delay[i];
        end
    end
    
    systolic_array sa (.clk(clk), .rst_n(rst_n), .valid_in(valid_in), .a(a), .b(w), .y(s_o), .valid_out(valid_out_s));
    
    bias_unit bu (.clk(clk), .rst_n(rst_n), .valid_in(valid_out_s), .y(s_o), .b_m(bi_r), .b_o(b_o), .valid_out(valid_out_b));
    
    activation_unit au (.clk(clk), .rst_n(rst_n), .valid_in(valid_out_b), .b(b_o), .ac(ac), .valid_out(valid_out_a));
    
    requantization_unit ru (.clk(clk), .rst_n(rst_n), .valid_in(valid_out_a), .ac(ac), .re(re), .valid_out(valid_out_r));
    
    genvar j;
    generate
        for (j = 0; j < ROW; j++) begin
            assign y[j] = re[j];
        end
    endgenerate;
    
    assign valid_out = valid_out_r;
endmodule