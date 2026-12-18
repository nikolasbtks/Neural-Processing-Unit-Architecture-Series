`timescale 1ns / 1ps

module memory_interface_mux #(
    parameter int DATA_WIDTH = 32,    
    parameter int ADDR_WIDTH = 2
)(
    input ttu_sel,

    // Compute Unit Interface 
    input logic signed [DATA_WIDTH-1:0] cu_dout [4],
    input logic [ADDR_WIDTH-1:0] cu_addr [4],
    input logic [3:0] cu_rd_en,
    input logic [3:0] cu_wr_en,

    output logic signed [DATA_WIDTH-1:0] cu_din [4],
    output logic [3:0] cu_valid_rd,
    output logic [3:0] cu_valid_wr,

    // Tile Transfer Unit Interface 
    output logic ttu_valid_rd,
    output logic ttu_valid_wr,  
    output logic signed [DATA_WIDTH-1:0] ttu_din,

    input logic [1:0] ttu_bank,  
    input logic signed [DATA_WIDTH-1:0] ttu_dout,
    input logic [ADDR_WIDTH-1:0] ttu_addr,
    input logic ttu_rd_en,
    input logic ttu_wr_en,

    // Tensor Memory Interface 
    output logic signed [DATA_WIDTH-1:0] tm_din [4],
    output logic [ADDR_WIDTH-1:0] tm_addr [4],
    output logic [3:0] tm_rd_en,
    output logic [3:0] tm_wr_en,

    input logic signed [DATA_WIDTH-1:0] tm_dout [4],
    input logic [3:0] tm_valid_rd,
    input logic [3:0] tm_valid_wr
);

    always_comb begin
        tm_din = '{default: '0};
        tm_addr = '{default: '0};
        tm_rd_en = '0;
        tm_wr_en  = '0;

        if (ttu_sel) begin
            tm_din[ttu_bank] = ttu_dout;
            tm_addr[ttu_bank] = ttu_addr;
            tm_rd_en[ttu_bank] = ttu_rd_en;
            tm_wr_en[ttu_bank] = ttu_wr_en;
        end
        else begin
            tm_din = cu_dout;
            tm_addr = cu_addr;
            tm_rd_en = cu_rd_en;
            tm_wr_en = cu_wr_en;
        end
    end

    always_comb begin
        ttu_valid_rd = '0; 
        ttu_valid_wr = '0; 
        ttu_din = '0; 

        cu_din = '{default: '0};
        cu_valid_rd = '0; 
        cu_valid_wr = '0; 

        if (ttu_sel) begin
            ttu_din = tm_dout[ttu_bank];
            ttu_valid_wr = tm_valid_wr[ttu_bank];
            ttu_valid_rd = tm_valid_rd[ttu_bank];
        end
        else begin
            cu_din = tm_dout;
            cu_valid_wr = tm_valid_wr;
            cu_valid_rd = tm_valid_rd;
        end
    end
endmodule
