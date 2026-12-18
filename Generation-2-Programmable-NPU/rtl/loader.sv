`timescale 1ns / 1ps

module loader#(
    parameter int MEM_DEPTH = 4,
    parameter int WIDTH = 32
)(
    input logic clk,
    input logic rst_n,
    input logic wr,
    input logic signed [WIDTH-1:0] data_in,
    input logic start,
    output logic signed [WIDTH-1:0] data_out,
    output logic [$clog2(MEM_DEPTH)-1:0] local_addr,
    output logic we,
    output logic full
);
    logic [$clog2(MEM_DEPTH+1)-1:0] counter;
    
    always_ff @(posedge clk) begin
        if (!rst_n) begin
            counter <= '0;
        end
        else begin      
            if (start) begin
                counter <= '0;
            end
            else if (wr && !full) begin
                counter <= counter + 1;
            end
        end
    end
    
    assign data_out = data_in;
    assign local_addr = counter;    
    assign full = (counter == MEM_DEPTH);
    assign we = (wr && !full && !start);
endmodule
