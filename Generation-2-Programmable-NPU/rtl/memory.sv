`timescale 1ns / 1ps

module memory #(
    parameter int DATA_WIDTH = 32,
    parameter int ADDR_WIDTH = 10,
    parameter int DEPTH = 1 << ADDR_WIDTH,
    parameter bit MODE = 1,
    parameter string INIT_FILE = "",
    parameter int GM_ADDR_WIDTH = 8
)(
    input logic clk,
    input logic rst_n,
    input logic rd_en,
    input logic wr_en,
    input logic clear_all,
    input logic signed [DATA_WIDTH-1:0] din,
    input logic [ADDR_WIDTH-1:0] addr,
    output logic signed [DATA_WIDTH-1:0] dout,
    output logic valid_rd,
    output logic valid_wr,
    output logic valid_cl,

    input logic host_rd_en,
    input logic [GM_ADDR_WIDTH-1:0] host_addr,
    output logic [DATA_WIDTH-1:0] host_dout,
    output logic host_valid
);
    generate
        if (MODE) begin : gen_ram_1
            (* ram_style = "block" *)
            logic [DATA_WIDTH-1:0] mem [0:DEPTH-1];

            assign valid_cl = 1'b0;

            initial begin
                if (INIT_FILE != "") begin
                    $readmemb(INIT_FILE,mem);
                end
            end

            always_ff @(posedge clk) begin
                if (!rst_n) begin
                    valid_rd <= '0;
                    valid_wr <= '0; 
                end
                else begin
                    valid_rd <= rd_en; 
                    valid_wr <= wr_en; 
                    if (wr_en) begin
                        mem[addr] <= din;
                    end
                    else if (rd_en) begin
                        dout <= mem[addr];
                    end
                end
            end

            always_ff @(posedge clk) begin
                if (!rst_n) begin
                    host_dout <= '0;
                    host_valid <= '0; 
                end
                else begin
                    host_valid <= host_rd_en;
                    if (host_rd_en) begin
                        host_dout <= mem[host_addr];
                    end
                end
            end
        end
        else begin : gen_ram_2
            (* ram_style = "block" *)
            logic [DATA_WIDTH-1:0] mem [0:DEPTH-1];

            logic clearing;
            logic [ADDR_WIDTH-1:0] c_addr;

            initial begin
                if (INIT_FILE != "") begin
                    $readmemb(INIT_FILE,mem);
                end
            end

            always_ff @(posedge clk) begin
                if (!rst_n) begin
                    valid_rd <= '0;
                    valid_wr <= '0;
                    valid_cl <= '0;
                    c_addr <= '0;
                    clearing <= '0;
                end
                else begin
                    valid_rd <= '0;
                    valid_wr <= '0;
                    valid_cl <= '0;
                    if (clearing) begin
                        mem[c_addr] <= '0;

                        if(c_addr == ADDR_WIDTH'(DEPTH-1)) begin
                            clearing <= '0;
                            valid_cl <= '1; 
                            c_addr <= '0;
                        end
                        else begin
                            c_addr <= c_addr + 1'b1;
                        end
                    end
                    else if (clear_all) begin
                        clearing <= '1;
                    end
                    else if (rd_en || wr_en) begin
                        valid_rd <= rd_en;
                        valid_wr <= wr_en;
                        if (wr_en) begin
                            mem[addr] <= din;
                        end
                        else if (rd_en) begin
                            dout <= mem[addr];
                        end
                    end
                end
            end
        end
    endgenerate
endmodule