`timescale 1ns / 1ps

module feeder #(
    parameter int MEM_DEPTH = 4,
    parameter int WIDTH = 32,
    parameter int ROW = 2,
    parameter int COLUMN = 2
)(
    input logic clk,
    input logic rst_n,
    input logic signed [WIDTH-1:0] data_in,
    input logic valid_in,
    input logic full,
    input logic [$clog2(MEM_DEPTH)-1:0] local_addr,
    output logic signed [WIDTH-1:0] data_out [ROW*COLUMN],
    output logic valid_out
);
    logic signed [WIDTH-1:0] buffer [ROW*COLUMN]; 
    logic full_d;

    always_ff @(posedge clk) begin
        if (!rst_n) begin
            valid_out <= '0;
            full_d <= '0;
            for (int i = 0; i < ROW*COLUMN; i++) begin
                data_out[i] <= '0;
            end
        end
        else begin
            valid_out <= 1'b0;
            full_d <= full;
            
            if (valid_in) begin
                buffer[local_addr] <= data_in;
            end
            else if (full && !full_d) begin
                for (int i = 0; i < ROW*COLUMN; i++) begin
                    data_out[i] <= buffer[i];
                end
                valid_out <= '1;
            end
        end   
    end
endmodule
