`timescale 1ns / 1ps


module compute_unit #(
    parameter int DESTINATION_WIDTH = 3,
    parameter int SOURCE_WIDTH = 3,
    parameter int EXTRA_SOURCE_WIDTH = 12,
    parameter int DATA_WIDTH = 32,
    parameter int ADDR_WIDTH = 2,
    parameter int MEM_DEPTH = 4,
    parameter int ROW = 2,
    parameter int COLUMN = 2
)(
    input logic clk,
    input logic rst_n,

    input logic [DESTINATION_WIDTH-1:0] dest,
    input logic [SOURCE_WIDTH-1:0] src,
    input logic [EXTRA_SOURCE_WIDTH-1:0] extra_src,
    input logic valid_cu,
    input logic instr_relu,
    input logic instr_matmul,
    input logic instr_add,

    input logic signed [DATA_WIDTH-1:0] din_1,
    output logic signed [DATA_WIDTH-1:0] dout_1,
    output logic [ADDR_WIDTH-1:0] addr_1,
    output logic rd_en_1,
    output logic wr_en_1,
    input logic valid_rd_1,
    input logic valid_wr_1,

    input logic signed [DATA_WIDTH-1:0] din_2,
    output logic signed [DATA_WIDTH-1:0] dout_2,
    output logic [ADDR_WIDTH-1:0] addr_2,
    output logic rd_en_2,
    output logic wr_en_2,
    input logic valid_rd_2,
    input logic valid_wr_2,

    input logic signed [DATA_WIDTH-1:0] din_3,
    output logic signed [DATA_WIDTH-1:0] dout_3,
    output logic [ADDR_WIDTH-1:0] addr_3,
    output logic rd_en_3,
    output logic wr_en_3,
    input logic valid_rd_3,
    input logic valid_wr_3,

    input logic signed [DATA_WIDTH-1:0] din_4,
    output logic signed [DATA_WIDTH-1:0] dout_4,
    output logic [ADDR_WIDTH-1:0] addr_4,
    output logic rd_en_4,
    output logic wr_en_4,    
    input logic valid_rd_4,
    input logic valid_wr_4,

    output logic signed [DATA_WIDTH-1:0] cu_dout_1 [ROW*COLUMN],
    output logic signed [DATA_WIDTH-1:0] cu_dout_2 [ROW*COLUMN],
    output logic valid_out_1,
    output logic valid_out_2,

    input logic signed [DATA_WIDTH-1:0] result [ROW*COLUMN],
    input logic valid_rs,

    output finished
);
    import pkg::*;

    cu_state_t cu_state, next_cu_state;

    /////////////////////
    memory_select mem_sel_d;
    memory_select mem_sel_s;
    memory_select mem_sel_e;

    logic slot_usage;

    logic one_operand_ready;
    logic two_operand_ready;
    logic operands_ready;

    assign one_operand_ready = full_1;
    assign two_operand_ready = full_1 && full_2;
    assign operands_ready = slot_usage ? two_operand_ready : one_operand_ready;

    logic [$clog2(MEM_DEPTH+1)-1:0] read_count;
    logic reads_requests_complete;
    assign reads_requests_complete = (read_count == MEM_DEPTH);

    logic [$clog2(MEM_DEPTH+1)-1:0] write_count;
    logic write_requests_complete;
    assign write_requests_complete = (write_count == MEM_DEPTH);

    logic signed [DATA_WIDTH-1:0] local_result [ROW*COLUMN];
    /////////////////////

    logic trs_idle_read;
    assign trs_idle_read = (cu_state == CU_IDLE) && (next_cu_state == CU_READ);

    logic trs_wresult_writeback;
    assign trs_wresult_writeback = (cu_state == CU_WAIT_RESULT) && (next_cu_state == CU_WRITE_BACK);

    assign rd_en_1 = (cu_state == CU_READ) && (((d_m_1 && instr_relu) || ((s_m_1 || e_m_1) && (instr_add  || instr_matmul))) && !reads_requests_complete);
    assign rd_en_2 = (cu_state == CU_READ) && (((d_m_2 && instr_relu) || ((s_m_2 || e_m_2) && (instr_add  || instr_matmul))) && !reads_requests_complete);
    assign rd_en_3 = (cu_state == CU_READ) && (((d_m_3 && instr_relu) || ((s_m_3 || e_m_3) && (instr_add  || instr_matmul))) && !reads_requests_complete);
    assign rd_en_4 = (cu_state == CU_READ) && (((d_m_4 && instr_relu) || ((s_m_4 || e_m_4) && (instr_add  || instr_matmul))) && !reads_requests_complete);

    assign wr_en_1 = (cu_state == CU_WRITE_BACK) && (d_m_1 && (instr_relu || (instr_add  || instr_matmul)) && !write_requests_complete);
    assign wr_en_2 = (cu_state == CU_WRITE_BACK) && (d_m_2 && (instr_relu || (instr_add  || instr_matmul)) && !write_requests_complete);
    assign wr_en_3 = (cu_state == CU_WRITE_BACK) && (d_m_3 && (instr_relu || (instr_add  || instr_matmul)) && !write_requests_complete);
    assign wr_en_4 = (cu_state == CU_WRITE_BACK) && (d_m_4 && (instr_relu || (instr_add  || instr_matmul)) && !write_requests_complete);

    logic write_ack;
    assign write_ack = (d_m_1 && valid_wr_1) ||  (d_m_2 && valid_wr_2) || (d_m_3 && valid_wr_3) || (d_m_4 && valid_wr_4);

    /////////////////////
    logic [DATA_WIDTH-1:0] data_inter_1;
    logic [DATA_WIDTH-1:0] data_inter_2;
    
    logic [$clog2(MEM_DEPTH)-1:0] local_addr_1;
    logic [$clog2(MEM_DEPTH)-1:0] local_addr_2;

    logic signed [DATA_WIDTH-1:0] data_in_1;
    logic signed [DATA_WIDTH-1:0] data_in_2;
    
    logic we_1;
    logic we_2;

    logic valid_inter_1;
    logic valid_inter_2;
    
    logic full_1;
    logic full_2; 

    logic wr_1;
    logic wr_2;

    logic start_1;
    logic start_2;
    assign start_1 = trs_idle_read;
    assign start_2 = trs_idle_read && (instr_add || instr_matmul);
    /////////////////////

    logic rd_en;
    logic w_r_en;
    logic w_b_en;

    /////////////////////
    logic d_m_1;
    logic d_m_2;
    logic d_m_3;
    logic d_m_4;

    logic s_m_1;
    logic s_m_2;
    logic s_m_3;
    logic s_m_4;

    logic e_m_1;
    logic e_m_2;
    logic e_m_3;
    logic e_m_4;    

    always_comb begin
        d_m_1 = '0;
        d_m_2 = '0;
        d_m_3 = '0;
        d_m_4 = '0;

        s_m_1 = '0;
        s_m_2 = '0;
        s_m_3 = '0;
        s_m_4 = '0;

        e_m_1 = '0;
        e_m_2 = '0;
        e_m_3 = '0;
        e_m_4 = '0;

        mem_sel_d = memory_select'(dest);
        mem_sel_s = memory_select'(src);
        mem_sel_e = memory_select'(extra_src[11:9]);

        unique case (mem_sel_d) 
            A_MEMORY : begin
                d_m_1 = '1;
            end

            B_MEMORY : begin
                d_m_2 = '1;
            end

            C_MEMORY : begin
                d_m_3 = '1;
            end

            D_MEMORY : begin
                d_m_4 = '1;
            end                        
            default: ;
        endcase

        unique case (mem_sel_s) 
            A_MEMORY : begin
                s_m_1 = '1;
            end

            B_MEMORY : begin
                s_m_2 = '1;
            end

            C_MEMORY : begin
                s_m_3 = '1;
            end

            D_MEMORY : begin
                s_m_4 = '1;
            end                        
            default: ;
        endcase

        unique case (mem_sel_e) 
            A_MEMORY : begin
                e_m_1 = '1;
            end

            B_MEMORY : begin
                e_m_2 = '1;
            end

            C_MEMORY : begin
               e_m_3 = '1;
            end

            D_MEMORY : begin
                e_m_4 = '1;
            end                        
            default: ;
        endcase              
    end

    assign finished = (cu_state == CU_DONE);

    always_ff @(posedge clk) begin
        if (!rst_n) begin
            cu_state <= CU_IDLE;
        end
        else begin
            cu_state <= next_cu_state;
        end
    end

    always_comb begin
        next_cu_state = cu_state;

        case (cu_state) 
            CU_IDLE: begin
                if (valid_cu) begin
                    next_cu_state = CU_READ;
                end
            end

            CU_READ: begin
                if (operands_ready) begin
                    next_cu_state = CU_WAIT_RESULT;                
                end
            end

            CU_WAIT_RESULT: begin
                if (valid_rs) begin
                    next_cu_state = CU_WRITE_BACK;
                end
            end

            CU_WRITE_BACK: begin
                if (write_requests_complete && write_ack) begin
                    next_cu_state = CU_DONE;
                end
            end

            CU_DONE: begin
                if (finished) begin
                    next_cu_state = CU_IDLE;
                end 
            end

            default: next_cu_state = CU_IDLE;
        endcase
    end

    always_comb begin
        rd_en = 1'b0;
        w_r_en = 1'b0;
        w_b_en = 1'b0;

        case (cu_state)
            CU_READ: begin
                rd_en = 1'b1;
            end

            CU_WAIT_RESULT: begin
                w_r_en = 1'b1;
            end

            CU_WRITE_BACK: begin
                w_b_en = 1'b1;
            end
        endcase
    end

    always_ff @(posedge clk) begin
        if (!rst_n) begin
            slot_usage <= 1'b0;
            addr_1 <= '0;
            addr_2 <= '0;
            addr_3 <= '0;
            addr_4 <= '0;   
            wr_1 <= '0;  
            wr_2 <= '0;   
            read_count <= '0;
            write_count <= '0;
        end
        else begin 
            wr_1 <= '0;  
            wr_2 <= '0;   
            if (trs_idle_read) begin
                if (instr_relu) begin
                    slot_usage <= 1'b0;
                end
                else if (instr_add || instr_matmul) begin
                    slot_usage <= 1'b1;
                end
                addr_1 <= '0;
                addr_2 <= '0;
                addr_3 <= '0;
                addr_4 <= '0;    
                wr_1 <= '0;  
                wr_2 <= '0; 
                read_count <= '0; 
            end
            else if (trs_wresult_writeback) begin
                local_result <= result;
                addr_1 <= '0;
                addr_2 <= '0;
                addr_3 <= '0;
                addr_4 <= '0;  
                write_count <= '0;
            end
            else if (rd_en) begin
                if (rd_en_1) begin
                    addr_1 <= addr_1 + 1;
                    read_count <= read_count + 1;
                end

                if (rd_en_2) begin
                    addr_2 <= addr_2 + 1;
                    read_count <= read_count + 1;
                end

                if (rd_en_3) begin
                    addr_3 <= addr_3 + 1;
                    read_count <= read_count + 1;
                end

                if (rd_en_4) begin
                    addr_4 <= addr_4 + 1;
                    read_count <= read_count + 1;
                end

                if (valid_rd_1) begin
                    if (instr_relu) begin
                        data_in_1 <= din_1;
                        wr_1 <= '1;
                    end
                    else if (instr_add || instr_matmul) begin
                        if (s_m_1) begin
                            data_in_1 <= din_1;
                            wr_1 <= '1;
                        end
                        if (e_m_1) begin
                            data_in_2 <= din_1;
                            wr_2 <= '1;
                        end
                    end
                end

                if (valid_rd_2) begin
                    if (instr_relu) begin
                        data_in_1 <= din_2;
                        wr_1 <= '1;
                    end
                    else if (instr_add || instr_matmul) begin
                        if (s_m_2) begin
                            data_in_1 <= din_2;
                            wr_1 <= '1;
                        end
                        if (e_m_2) begin
                            data_in_2 <= din_2;
                            wr_2 <= '1;
                        end
                    end
                end

                if (valid_rd_3) begin
                    if (instr_relu) begin
                        data_in_1 <= din_3;
                        wr_1 <= '1;
                    end
                    else if (instr_add || instr_matmul) begin
                        if (s_m_3) begin
                            data_in_1 <= din_3;
                            wr_1 <= '1;
                        end
                        if (e_m_3) begin
                            data_in_2 <= din_3;
                            wr_2 <= '1;
                        end
                    end
                end

                if (valid_rd_4) begin
                    if (instr_relu) begin
                        data_in_1 <= din_4;
                        wr_1 <= '1;
                    end
                    else if (instr_add || instr_matmul) begin
                        if (s_m_4) begin
                            data_in_1 <= din_4;
                            wr_1 <= '1;
                        end
                        if (e_m_4) begin
                            data_in_2 <= din_4;
                            wr_2 <= '1;
                        end
                    end
                end
            end
            else if (w_b_en) begin
                if (wr_en_1) begin
                    addr_1 <= addr_1 + 1;
                    write_count <= write_count + 1;
                end
                if (wr_en_2) begin
                    addr_2 <= addr_2 + 1;
                    write_count <= write_count + 1;
                end
                if (wr_en_3) begin
                    addr_3 <= addr_3 + 1;
                    write_count <= write_count + 1;
                end
                if (wr_en_4) begin
                    addr_4 <= addr_4 + 1;
                    write_count <= write_count + 1;
                end
            end
        end
    end

    assign dout_1 = local_result[addr_1];
    assign dout_2 = local_result[addr_2];
    assign dout_3 = local_result[addr_3];
    assign dout_4 = local_result[addr_4];
    
    loader lo_1 (.clk(clk),.rst_n(rst_n),.wr(wr_1),.data_in(data_in_1),.start(start_1),.data_out(data_inter_1),.local_addr(local_addr_1),.we(we_1),.full(full_1));
    loader lo_2 (.clk(clk),.rst_n(rst_n),.wr(wr_2),.data_in(data_in_2),.start(start_2),.data_out(data_inter_2),.local_addr(local_addr_2),.we(we_2),.full(full_2));

    feeder fe_1 (.clk(clk),.rst_n(rst_n),.data_in(data_inter_1),.valid_in(we_1),.local_addr(local_addr_1),.full(full_1),.data_out(cu_dout_1),.valid_out(valid_inter_1));
    feeder fe_2 (.clk(clk),.rst_n(rst_n),.data_in(data_inter_2),.valid_in(we_2),.local_addr(local_addr_2),.full(full_2),.data_out(cu_dout_2),.valid_out(valid_inter_2));   

    assign valid_out_1 = valid_inter_1;
    assign valid_out_2 = valid_inter_2 && slot_usage; 
endmodule