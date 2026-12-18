`timescale 1ns / 1ps

module EXU #(
    parameter int SELECT_WIDTH = 2,
    parameter int DATA_WIDTH = 32,
    parameter int DESTINATION_WIDTH = 3,
    parameter int SOURCE_WIDTH = 3,
    parameter int EXTRA_SOURCE_WIDTH = 12,
    parameter int ADDR_WIDTH = 2,
    parameter int GM_ADDR_WIDTH = 8,
    parameter int GM_DEPTH = 1 << GM_ADDR_WIDTH,
    parameter int DEPTH = 1 << ADDR_WIDTH,
    parameter string INIT_FILE = "",
    parameter int ROW = 2,
    parameter int COLUMN = 2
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
    output logic en,

    input logic host_rd_en,
    input logic [GM_ADDR_WIDTH-1:0] host_addr,
    output logic [DATA_WIDTH-1:0] host_dout,
    output logic host_valid
);
    logic valid_cl;
    logic clear_all;
    logic [SELECT_WIDTH-1:0] select;

    logic signed [DATA_WIDTH-1:0] cu_mem_din [4];
    logic [ADDR_WIDTH-1:0] cu_mem_addr [4];
    logic signed [DATA_WIDTH-1:0] cu_mem_dout [4];

    logic [3:0] cu_mem_rd_en;
    logic [3:0] cu_mem_wr_en;
    logic [3:0] cu_mem_valid_rd;
    logic [3:0] cu_mem_valid_wr;

    logic signed [DATA_WIDTH-1:0] tm_mem_din [4];
    logic [ADDR_WIDTH-1:0] tm_mem_addr [4];
    logic signed [DATA_WIDTH-1:0] tm_mem_dout [4];
    
    logic [3:0] tm_mem_rd_en;
    logic [3:0] tm_mem_wr_en;
    logic [3:0] tm_mem_valid_rd;
    logic [3:0] tm_mem_valid_wr;

    logic signed [DATA_WIDTH-1:0] ttu_mem_din;
    logic [ADDR_WIDTH-1:0] ttu_mem_addr;
    logic signed [DATA_WIDTH-1:0] ttu_mem_dout;

    logic ttu_mem_rd_en;
    logic ttu_mem_wr_en;
    logic ttu_mem_valid_rd;
    logic ttu_mem_valid_wr;
    logic [1:0] ttu_bank;

    logic signed [DATA_WIDTH-1:0] gm_mem_din;
    logic [GM_ADDR_WIDTH-1:0] gm_mem_addr;
    logic signed [DATA_WIDTH-1:0] gm_mem_dout;

    logic gm_mem_rd_en;
    logic gm_mem_wr_en;
    logic gm_mem_valid_rd;
    logic gm_mem_valid_wr; 
    
    logic [DESTINATION_WIDTH-1:0] dest;
    logic [SOURCE_WIDTH-1:0] src;
    logic [EXTRA_SOURCE_WIDTH-1:0] extra_src;
    logic valid_cu;
    logic instr_relu;
    logic instr_add;
    logic instr_matmul;
    logic instr_load_tile;
    logic instr_store_tile;
    logic valid_tl;

    logic signed [DATA_WIDTH-1:0] cu_dout_1 [ROW*COLUMN];
    logic signed [DATA_WIDTH-1:0] cu_dout_2 [ROW*COLUMN];
    logic valid_out_1;
    logic valid_out_2;

    logic signed [DATA_WIDTH-1:0] result [ROW*COLUMN];
    logic valid_rs;

    logic ttu_sel;
    logic finished_cu;
    logic finished_ttu;

    controller #(
        .SELECT_WIDTH(SELECT_WIDTH),
        .DESTINATION_WIDTH(DESTINATION_WIDTH),
        .SOURCE_WIDTH(SOURCE_WIDTH),
        .EXTRA_SOURCE_WIDTH(EXTRA_SOURCE_WIDTH)
    ) cntrl (
        .clk(clk),
        .rst_n(rst_n),
        .destination(destination),
        .source(source),
        .extra_source(extra_source),
        .illegal_instr(illegal_instr),
        .c_mem(c_mem),
        .ex_relu(ex_relu),
        .ex_matmul(ex_matmul),
        .ex_add(ex_add),
        .l_tile(l_tile),
        .s_tile(s_tile),
        .valid_clear(valid_cl),
        .en(en),
        .select(select),
        .clear_all(clear_all),
        .dest(dest),
        .src(src),
        .extra_src(extra_src),
        .valid_cu(valid_cu),
        .instr_relu(instr_relu),
        .instr_matmul(instr_matmul),
        .instr_add(instr_add),
        .instr_load_tile(instr_load_tile),
        .instr_store_tile(instr_store_tile),
        .valid_tl(valid_tl),
        .ttu_sel(ttu_sel),
        .finished_cu(finished_cu),
        .finished_ttu(finished_ttu)
    );

    compute_unit #(
        .DESTINATION_WIDTH(DESTINATION_WIDTH),
        .SOURCE_WIDTH(SOURCE_WIDTH),
        .EXTRA_SOURCE_WIDTH(EXTRA_SOURCE_WIDTH),
        .DATA_WIDTH(DATA_WIDTH),
        .ADDR_WIDTH(ADDR_WIDTH)
    ) c_u (
        .clk(clk),
        .rst_n(rst_n),
        .dest(dest),
        .src(src),
        .extra_src(extra_src),
        .valid_cu(valid_cu),
        .instr_relu(instr_relu),
        .instr_matmul(instr_matmul),
        .instr_add(instr_add),
        .din_1(cu_mem_din[0]),
        .dout_1(cu_mem_dout[0]),
        .addr_1(cu_mem_addr[0]),
        .rd_en_1(cu_mem_rd_en[0]),
        .wr_en_1(cu_mem_wr_en[0]),
        .valid_rd_1(cu_mem_valid_rd[0]),
        .valid_wr_1(cu_mem_valid_wr[0]),
        .din_2(cu_mem_din[1]),
        .dout_2(cu_mem_dout[1]),
        .addr_2(cu_mem_addr[1]),
        .rd_en_2(cu_mem_rd_en[1]),
        .wr_en_2(cu_mem_wr_en[1]),
        .valid_rd_2(cu_mem_valid_rd[1]),
        .valid_wr_2(cu_mem_valid_wr[1]),
        .din_3(cu_mem_din[2]),
        .dout_3(cu_mem_dout[2]),
        .addr_3(cu_mem_addr[2]),
        .rd_en_3(cu_mem_rd_en[2]),
        .wr_en_3(cu_mem_wr_en[2]),
        .valid_rd_3(cu_mem_valid_rd[2]),
        .valid_wr_3(cu_mem_valid_wr[2]),
        .din_4(cu_mem_din[3]),
        .dout_4(cu_mem_dout[3]),
        .addr_4(cu_mem_addr[3]),
        .rd_en_4(cu_mem_rd_en[3]),
        .wr_en_4(cu_mem_wr_en[3]),
        .valid_rd_4(cu_mem_valid_rd[3]),
        .valid_wr_4(cu_mem_valid_wr[3]),
        .cu_dout_1(cu_dout_1),
        .cu_dout_2(cu_dout_2),
        .valid_out_1(valid_out_1),
        .valid_out_2(valid_out_2),   
        .result(result),
        .valid_rs(valid_rs),
        .finished(finished_cu)      
    );

    arithmetic_datapath #(
        .DESTINATION_WIDTH(DESTINATION_WIDTH),
        .SOURCE_WIDTH(SOURCE_WIDTH),
        .EXTRA_SOURCE_WIDTH(EXTRA_SOURCE_WIDTH),
        .DATA_WIDTH(DATA_WIDTH),
        .ADDR_WIDTH(ADDR_WIDTH)
    ) a_d (
        .clk(clk),
        .rst_n(rst_n),
        .operand_1(cu_dout_1),
        .operand_2(cu_dout_2),
        .valid_out_1(valid_out_1),
        .valid_out_2(valid_out_2),
        .instr_relu(instr_relu),
        .instr_matmul(instr_matmul),
        .instr_add(instr_add),
        .result(result),
        .valid_rs(valid_rs)        
    );

    tile_transfer_unit #(
        .DATA_WIDTH(DATA_WIDTH),
        .DESTINATION_WIDTH(DESTINATION_WIDTH),
        .SOURCE_WIDTH(SOURCE_WIDTH),
        .EXTRA_SOURCE_WIDTH(EXTRA_SOURCE_WIDTH),
        .GM_ADDR_WIDTH(GM_ADDR_WIDTH),
        .TM_ADDR_WIDTH(ADDR_WIDTH)
    ) t_t_u (
        .clk(clk),
        .rst_n(rst_n),
        .dest(dest),
        .src(src),
        .extra_src(extra_src),
        .instr_load_tile(instr_load_tile),
        .instr_store_tile(instr_store_tile),
        .valid_tl(valid_tl),
        .gm_din(gm_mem_din),
        .gm_dout(gm_mem_dout),
        .gm_addr(gm_mem_addr),
        .gm_rd_en(gm_mem_rd_en),
        .gm_wr_en(gm_mem_wr_en),
        .gm_valid_rd(gm_mem_valid_rd),
        .gm_valid_wr(gm_mem_valid_wr),
        .tm_din(ttu_mem_din),
        .tm_dout(ttu_mem_dout),
        .tm_addr(ttu_mem_addr),
        .tm_rd_en(ttu_mem_rd_en),
        .tm_wr_en(ttu_mem_wr_en),
        .tm_valid_rd(ttu_mem_valid_rd),
        .tm_valid_wr(ttu_mem_valid_wr), 
        .tm_bank(ttu_bank),
        .finished(finished_ttu)       
    );

    memory_interface_mux #(
        .DATA_WIDTH(DATA_WIDTH),
        .ADDR_WIDTH(ADDR_WIDTH)
    ) m_i_m (
        .ttu_sel(ttu_sel),
        .cu_dout(cu_mem_dout),
        .cu_addr(cu_mem_addr),
        .cu_rd_en(cu_mem_rd_en),
        .cu_wr_en(cu_mem_wr_en),
        .cu_din(cu_mem_din),
        .cu_valid_rd(cu_mem_valid_rd),
        .cu_valid_wr(cu_mem_valid_wr),
        .ttu_bank(ttu_bank),
        .ttu_din(ttu_mem_din),
        .ttu_dout(ttu_mem_dout),
        .ttu_addr(ttu_mem_addr),
        .ttu_valid_rd(ttu_mem_valid_rd),
        .ttu_valid_wr(ttu_mem_valid_wr),
        .ttu_rd_en(ttu_mem_rd_en),
        .ttu_wr_en(ttu_mem_wr_en),
        .tm_din(tm_mem_din),
        .tm_dout(tm_mem_dout),
        .tm_addr(tm_mem_addr),
        .tm_rd_en(tm_mem_rd_en),
        .tm_wr_en(tm_mem_wr_en),
        .tm_valid_rd(tm_mem_valid_rd),
        .tm_valid_wr(tm_mem_valid_wr)
    );

    tensor_memory #(
        .SELECT_WIDTH(SELECT_WIDTH),
        .DATA_WIDTH(DATA_WIDTH),
        .ADDR_WIDTH(ADDR_WIDTH),
        .DEPTH(DEPTH)
    ) tm (
        .clk(clk),
        .rst_n(rst_n),
        .clear_all(clear_all),
        .select(select),
        .valid_cl(valid_cl),

        .din_1(tm_mem_din[0]),
        .addr_1(tm_mem_addr[0]),
        .dout_1(tm_mem_dout[0]),        
        .rd_en_1(tm_mem_rd_en[0]),
        .wr_en_1(tm_mem_wr_en[0]),
        .valid_rd_1(tm_mem_valid_rd[0]),
        .valid_wr_1(tm_mem_valid_wr[0]),

        .din_2(tm_mem_din[1]),
        .addr_2(tm_mem_addr[1]),
        .dout_2(tm_mem_dout[1]),        
        .rd_en_2(tm_mem_rd_en[1]),
        .wr_en_2(tm_mem_wr_en[1]),
        .valid_rd_2(tm_mem_valid_rd[1]),
        .valid_wr_2(tm_mem_valid_wr[1]),

        .din_3(tm_mem_din[2]),
        .addr_3(tm_mem_addr[2]),
        .dout_3(tm_mem_dout[2]),        
        .rd_en_3(tm_mem_rd_en[2]),
        .wr_en_3(tm_mem_wr_en[2]),
        .valid_rd_3(tm_mem_valid_rd[2]),
        .valid_wr_3(tm_mem_valid_wr[2]),

        .din_4(tm_mem_din[3]),
        .addr_4(tm_mem_addr[3]),
        .dout_4(tm_mem_dout[3]),        
        .rd_en_4(tm_mem_rd_en[3]),
        .wr_en_4(tm_mem_wr_en[3]),
        .valid_rd_4(tm_mem_valid_rd[3]),
        .valid_wr_4(tm_mem_valid_wr[3])
    );

    general_memory #(
        .DATA_WIDTH(DATA_WIDTH),
        .ADDR_WIDTH(GM_ADDR_WIDTH),
        .DEPTH(GM_DEPTH)
    ) g_m (
        .clk(clk),
        .rst_n(rst_n),
        .rd_en(gm_mem_rd_en),
        .wr_en(gm_mem_wr_en),
        .addr(gm_mem_addr),
        .din(gm_mem_dout),
        .dout(gm_mem_din),
        .valid_rd(gm_mem_valid_rd),
        .valid_wr(gm_mem_valid_wr),
        .host_rd_en(host_rd_en),
        .host_addr(host_addr),
        .host_dout(host_dout),
        .host_valid(host_valid)
    );
endmodule