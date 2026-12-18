`timescale 1ns / 1ps

module instruction_memory#(
    parameter int DATA_WIDTH = 21,
    parameter int ADDR_WIDTH = 10,
    parameter int DEPTH = 1 << ADDR_WIDTH,
    parameter string INIT_FILE = "instruction_memory.mem"
)(
    input logic clk,
    input logic rst_n,
    input logic en,
    input logic [ADDR_WIDTH-1:0] addr,
    output logic [DATA_WIDTH-1:0] dout,
    output logic valid
);
    (* rom_style = "block" *)
    logic [DATA_WIDTH-1:0] mem [0:DEPTH-1];

    initial begin
        if (INIT_FILE != "") begin
            $readmemb(INIT_FILE,mem);
        end
    end

    always_ff @(posedge clk) begin
        if (!rst_n) begin
            valid <= '0;
        end
        else if (en) begin
           dout <= mem[addr];
           valid <= '1;
        end
    end
endmodule