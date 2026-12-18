`timescale 1ns / 1ps

module controller #(
    parameter int SELECT_WIDTH = 2,
    parameter int DESTINATION_WIDTH = 3,
    parameter int SOURCE_WIDTH = 3,
    parameter int EXTRA_SOURCE_WIDTH = 12
)(
    input logic clk,
    input logic rst_n,

    input logic [DESTINATION_WIDTH-1:0] destination,
    input logic [SOURCE_WIDTH-1:0] source,
    input logic [EXTRA_SOURCE_WIDTH-1:0] extra_source,

    input logic illegal_instr,
    input logic c_mem,
    input logic ex_relu,
    input logic ex_matmul,
    input logic ex_add,
    input logic l_tile,
    input logic s_tile,

    input logic valid_clear,

    output logic en,
    
    output logic [SELECT_WIDTH-1:0] select,
    output logic clear_all,

    output logic [DESTINATION_WIDTH-1:0] dest,
    output logic [SOURCE_WIDTH-1:0] src,
    output logic [EXTRA_SOURCE_WIDTH-1:0] extra_src,
    output logic valid_cu,
    output logic valid_tl,
    
    output logic instr_relu,
    output logic instr_matmul,
    output logic instr_add,
    output logic instr_load_tile,
    output logic instr_store_tile,

    output logic ttu_sel,

    input logic finished_cu,
    input logic finished_ttu
);
    import pkg::*;

    exec_select_e instr_sel;
    controller_state_t controller_state, next_controller_state;

    logic [6:0] slct;
    assign slct = {c_mem,ex_relu,ex_matmul,ex_add,l_tile,s_tile,illegal_instr};

    logic clear_instr;
    logic load_tile_instr;
    logic store_tile_instr;
    logic relu_instr;
    logic add_instr;
    logic matmul_instr;

    assign en = (controller_state == CTRL_IDLE);

    logic issue_cu;
    logic issue_clear;
    logic issue_tile;

    assign issue_cu = (controller_state == CTRL_IDLE) && (next_controller_state == CTRL_WAIT_CU);
    assign issue_clear = (controller_state == CTRL_IDLE) && (next_controller_state == CTRL_WAIT_CLEAR);
    assign issue_tile = (controller_state == CTRL_IDLE) && (next_controller_state == CTRL_WAIT_TILE);

    assign ttu_sel = (controller_state == CTRL_WAIT_TILE);

    always_ff @(posedge clk) begin
        if (!rst_n) begin
            controller_state <= CTRL_IDLE;
        end
        else begin
            controller_state <= next_controller_state;
        end
    end

    always_comb begin
        next_controller_state = controller_state;

        case (controller_state) 
            CTRL_IDLE : begin
                if (relu_instr || add_instr || matmul_instr) begin
                    next_controller_state = CTRL_WAIT_CU;
                end
                else if (clear_instr) begin
                    next_controller_state = CTRL_WAIT_CLEAR;
                end
                else if (load_tile_instr || store_tile_instr) begin
                    next_controller_state = CTRL_WAIT_TILE;
                end
            end
            
            CTRL_WAIT_CU : begin
                if (finished_cu) begin
                    next_controller_state = CTRL_IDLE;
                end
            end

            CTRL_WAIT_CLEAR : begin
                if (valid_clear) begin
                    next_controller_state = CTRL_IDLE;
                end
            end

            CTRL_WAIT_TILE : begin
                if (finished_ttu) begin
                    next_controller_state = CTRL_IDLE;
                end
            end

            default: next_controller_state = CTRL_IDLE;
        endcase
    end

    always_comb begin
        clear_instr = '0;
        relu_instr = '0;
        add_instr = '0;
        matmul_instr = '0;
        load_tile_instr = '0;
        store_tile_instr = '0;

        instr_sel = exec_select_e'(slct);
        unique case (instr_sel) 
            CLEAR_SELECT : begin
                clear_instr = '1;
            end

            RELU_SELECT : begin
                relu_instr = '1;
            end

            MATMUL_SELECT : begin
                matmul_instr = '1;
            end

            ADD_SELECT : begin
                add_instr = '1;
            end

            L_TILE_SELECT : begin
                load_tile_instr = '1;
            end

            S_TILE_SELECT : begin
                store_tile_instr = '1;
            end 

            ILLEGAL_INSTR_SELECT : begin
            
            end

            default: ;
        endcase
    end

    always_ff @(posedge clk) begin
        if (!rst_n) begin
            dest <= '0;
            src <= '0;
            extra_src <= '0;

            select <= '0; 
            clear_all <= '0; 
            instr_add <= '0;
            instr_relu <= '0; 
            instr_matmul <= '0;
            instr_load_tile <= '0;
            instr_store_tile <= '0;
            valid_cu <= '0;
            valid_tl <= '0;       
        end
        else begin  
            clear_all <= '0; 
            valid_cu <= '0;
            valid_tl <= '0;
            if (issue_cu) begin
                dest <= destination;
                src <= source;
                extra_src <= extra_source;
                instr_add <= add_instr;
                instr_relu <= relu_instr;
                instr_matmul <= matmul_instr;
                valid_cu <= '1;                  
            end
            else if (issue_clear) begin
                select <= destination;
                clear_all <= '1;              
            end
            else if (issue_tile) begin
                dest <= destination;
                src <= source;
                extra_src <= extra_source;
                instr_load_tile <= load_tile_instr;
                instr_store_tile <= store_tile_instr;
                valid_tl <= '1; 
            end
        end
    end
endmodule