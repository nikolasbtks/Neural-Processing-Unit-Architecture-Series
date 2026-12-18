`timescale 1ns / 1ps

module tile_transfer_unit #(
    parameter int DATA_WIDTH = 32,
    parameter int DESTINATION_WIDTH = 3,
    parameter int SOURCE_WIDTH = 3,
    parameter int EXTRA_SOURCE_WIDTH = 12,
    parameter int GM_ADDR_WIDTH = 8,
    parameter int TM_ADDR_WIDTH = 2   
)(
    input logic clk,
    input logic rst_n,

    input logic [DESTINATION_WIDTH-1:0] dest,
    input logic [SOURCE_WIDTH-1:0] src,
    input logic [EXTRA_SOURCE_WIDTH-1:0] extra_src,

    input logic instr_load_tile,
    input logic instr_store_tile,  
    input logic valid_tl,    

    input logic signed [DATA_WIDTH-1:0] gm_din,
    output logic signed [DATA_WIDTH-1:0] gm_dout,
    output logic [GM_ADDR_WIDTH-1:0] gm_addr,
    output logic gm_rd_en,
    output logic gm_wr_en,
    input logic gm_valid_rd,
    input logic gm_valid_wr,

    input logic signed [DATA_WIDTH-1:0] tm_din,
    output logic signed [DATA_WIDTH-1:0] tm_dout,
    output logic [TM_ADDR_WIDTH-1:0] tm_addr,
    output logic tm_rd_en,
    output logic tm_wr_en,
    input logic tm_valid_rd,
    input logic tm_valid_wr,
    output logic [1:0] tm_bank,

    output logic finished
);
    import pkg::*;

    ttu_state_t ttu_state, next_ttu_state;

    logic [2:0] matrix_id;
    logic [GM_ADDR_WIDTH-1:0] base_addr;

    logic load_mode;
    logic request_pending;

    logic trs_idle_read;
    assign trs_idle_read = (ttu_state == TTU_IDLE) && (next_ttu_state == TTU_READ);

    logic [2:0] row_start;
    logic [2:0] column_start;

    assign row_start = extra_src[11:9];
    assign column_start = extra_src[5:3];

    logic [GM_ADDR_WIDTH-1:0] initial_addr;
    assign initial_addr = base_addr + row_start * 8'd7 + column_start;

    logic signed [DATA_WIDTH-1:0] local_data;

    logic read_complete;
    assign read_complete = (ttu_state == TTU_READ) && request_pending && (load_mode ? gm_valid_rd : tm_valid_rd);

    logic write_complete;
    assign write_complete = (ttu_state == TTU_WRITE) && request_pending && (load_mode ? tm_valid_wr : gm_valid_wr);

    assign gm_rd_en = (ttu_state == TTU_READ) && load_mode && !request_pending;
    assign tm_rd_en = (ttu_state == TTU_READ) && !load_mode && !request_pending;

    assign gm_wr_en = (ttu_state == TTU_WRITE) && !load_mode && !request_pending;
    assign tm_wr_en = (ttu_state == TTU_WRITE) && load_mode && !request_pending;

    assign gm_dout = local_data;
    assign tm_dout = local_data;

    assign finished = (ttu_state == TTU_DONE);

    always_comb begin
        matrix_id = '0;
        if (instr_load_tile) begin
            matrix_id = src;
        end
        else if (instr_store_tile) begin
            matrix_id = dest;
        end 
        case (matrix_id)
            3'b000: base_addr = 8'd0;
            3'b001: base_addr = 8'd49;
            3'b010: base_addr = 8'd98;
            3'b011: base_addr = 8'd147;
            default: base_addr = '0;
        endcase
    end    

    always_comb begin
        next_ttu_state = ttu_state;

        case (ttu_state) 
            TTU_IDLE: begin
                if (valid_tl) begin
                    next_ttu_state = TTU_READ;
                end
            end

            TTU_READ: begin
                if (read_complete) begin
                    next_ttu_state = TTU_WRITE;
                end
            end

            TTU_WRITE: begin
                if (write_complete) begin
                    if (tm_addr == 2'd3) begin
                        next_ttu_state = TTU_DONE;
                    end
                    else begin
                        next_ttu_state = TTU_READ;
                    end
                end
            end

            TTU_DONE: begin
                next_ttu_state = TTU_IDLE;
            end

            default: next_ttu_state = TTU_IDLE;
        endcase
    end
    
    always_ff @(posedge clk) begin
        if (!rst_n) begin
            ttu_state <= TTU_IDLE;
        end
        else begin
            ttu_state <= next_ttu_state;
        end
    end

    always_ff @(posedge clk) begin
        if (!rst_n) begin
            gm_addr <= '0;
            tm_addr <= '0;
            local_data <= '0;
            load_mode <= '0;
            request_pending <= 1'b0;
            tm_bank <= '0;
        end
        else begin
            if (trs_idle_read) begin
                gm_addr <= initial_addr;
                tm_addr <= '0;
                load_mode <= instr_load_tile;
                request_pending <= 1'b0;
                if (instr_load_tile) begin
                    tm_bank <= dest[1:0];
                end
                else if (instr_store_tile) begin
                    tm_bank <= src[1:0];
                end 
            end
            else if (read_complete) begin
                request_pending <= 1'b0;
                if (load_mode) begin
                    local_data <= gm_din;
                end
                else begin
                    local_data <= tm_din;
                end
            end
            else if (write_complete) begin
                request_pending <= 1'b0;
                if (tm_addr != 2'd3) begin
                    tm_addr <= tm_addr + 1'b1;

                    if (tm_addr == 2'd1) begin
                        gm_addr <= gm_addr + 8'd6;
                    end
                    else begin
                        gm_addr <= gm_addr + 8'd1;
                    end
                end
            end
            else if (gm_rd_en || tm_rd_en || gm_wr_en || tm_wr_en) begin
                request_pending <= 1'b1;
            end
        end
    end
endmodule
