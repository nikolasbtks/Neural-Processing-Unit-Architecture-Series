`timescale 1ns / 1ps

module matrix_multiplication_unit #(
    parameter int DATA_WIDTH = 32,
    parameter int ADDR_WIDTH = 2,
    parameter int MEM_DEPTH = 4,
    parameter int ROW = 2,
    parameter int COLUMN = 2    
)(
    input logic clk,
    input logic rst_n,
    input logic valid_in,
    input logic signed [DATA_WIDTH-1:0] operand_1 [ROW*COLUMN],
    input logic signed [DATA_WIDTH-1:0] operand_2 [ROW*COLUMN],
    output logic signed [DATA_WIDTH-1:0] result [ROW*COLUMN],
    output logic valid_rs
);
    import pkg::*;

    mmu_state_t mmu_state, next_mmu_state;

    logic vector_pending;
    logic column_counter;

    logic trs_idle_exec;
    assign trs_idle_exec = (mmu_state == MMU_IDLE) && (next_mmu_state == MMU_EXECUTION);

    assign valid_rs = (mmu_state == MMU_DONE);

    logic signed [DATA_WIDTH-1:0] local_operand_1 [ROW*COLUMN];
    logic signed [DATA_WIDTH-1:0] local_operand_2 [ROW*COLUMN];

    logic signed [DATA_WIDTH-1:0] splitted_operand_2 [COLUMN];

    logic signed [DATA_WIDTH-1:0] local_result [ROW];

    logic valid_exec_out;
    logic exec_en;

    logic valid_split_in;
    assign valid_split_in = exec_en && !vector_pending;

    always_ff @(posedge clk) begin
        if (!rst_n) begin
            mmu_state <= MMU_IDLE;
            local_operand_1 <= '{default: '0};
            local_operand_2 <= '{default: '0};
        end
        else begin
            mmu_state <= next_mmu_state;
            if (trs_idle_exec) begin
                local_operand_1 <= operand_1;
                local_operand_2 <= operand_2;
            end
        end
    end

    always_comb begin
        next_mmu_state = mmu_state;

        case (mmu_state) 
            MMU_IDLE: begin
                if (valid_in) begin
                    next_mmu_state = MMU_EXECUTION;
                end
            end

            MMU_EXECUTION: begin
                if (valid_exec_out && (column_counter == COLUMN-1)) begin
                    next_mmu_state = MMU_DONE;
                end
            end

            MMU_DONE: begin
                next_mmu_state = MMU_IDLE;
            end

            default: next_mmu_state = MMU_IDLE;
        endcase
    end

    always_comb begin
        exec_en = 1'b0;

        case (mmu_state) 
            MMU_EXECUTION: begin
                exec_en = 1'b1;
            end  
        endcase      
    end

    always_ff @(posedge clk) begin
        if (!rst_n) begin
            column_counter <= '0;
            vector_pending <= '0;
            result <= '{default: '0};
        end
        else begin
            if (exec_en) begin
                if (valid_split_in) begin
                    vector_pending <= '1;
                end
                if (valid_exec_out) begin
                    vector_pending <= '0;
                    if (column_counter != COLUMN-1) begin
                        column_counter <= column_counter + 1;
                    end

                    for (int r = 0; r < ROW; r++) begin
                        result[r*COLUMN + column_counter] <= local_result[r];
                    end
                end
            end
            else if (trs_idle_exec) begin
                column_counter <= '0;
                vector_pending <= '0;
            end
        end
    end

    always_comb begin
        for (int k = 0; k < COLUMN; k++) begin
            splitted_operand_2[k] = local_operand_2[k*COLUMN+column_counter];
        end
    end

    systolic_array s_a (
        .clk(clk),
        .rst_n(rst_n),
        .valid_in(valid_split_in),
        .operand_1(local_operand_1),
        .operand_2(splitted_operand_2),
        .result(local_result),
        .valid_out(valid_exec_out)
    );

endmodule
