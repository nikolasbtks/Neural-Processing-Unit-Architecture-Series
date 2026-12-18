`timescale 1ns / 1ps

module t_Top;
    import pkg::*;

    logic clk = 1'b0;
    logic rst_n = 1'b0;

    always #5 clk = ~clk;

    Top #(
        .INSTRUCTION_INIT_FILE("")
    ) dut (
        .clk(clk),
        .rst_n(rst_n),
        .instruction_rg(),
        .destination_rg(),
        .source_rg(),
        .extra_source_rg(),
        .illegal_instr_rg(),
        .c_mem_rg(),
        .ex_relu_rg(),
        .ex_matmul_rg(),
        .ex_add_rg(),
        .l_tile_rg(),
        .s_tile_rg()
    );

    `define TB_IM dut.ifu.i_m.mem
    `define TB_GM dut.exu.g_m.rom_general_memory.gen_ram_1.mem
    `define TB_A  dut.exu.tm.a_memory.gen_ram_2.mem
    `define TB_B  dut.exu.tm.b_memory.gen_ram_2.mem
    `define TB_C  dut.exu.tm.c_memory.gen_ram_2.mem
    `define TB_D  dut.exu.tm.d_memory.gen_ram_2.mem

    task check_tile(
        input string name,
        input logic [127:0] actual,
        input int v0, v1, v2, v3
    );
        if (actual !== {v0, v1, v2, v3})
            $fatal(1,
                "%s: expected [%0d, %0d, %0d, %0d], got [%0d, %0d, %0d, %0d]",
                name,
                v0, v1, v2, v3,
                $signed(actual[127:96]),
                $signed(actual[95:64]),
                $signed(actual[63:32]),
                $signed(actual[31:0])
            );

        $display(
            "[%0t] PASS: %s = [%0d, %0d, %0d, %0d]",
            $time, name, v0, v1, v2, v3
        );
    endtask

    logic [20:0] instr;
    logic [2:0] op;
    integer step;

    initial begin

        repeat (4) @(negedge clk);

        //Init General Memory

        for (int i = 0; i < 256; i++)
            `TB_GM[i] = 32'd99;

        `TB_GM[0] = 2;
        `TB_GM[1] = -3;
        `TB_GM[7] = 4;
        `TB_GM[8] = 5;

        `TB_GM[66] = 6;
        `TB_GM[67] = 7;
        `TB_GM[73] = -8;
        `TB_GM[74] = 9;

        //Init Tensor Memory

        for (int i = 0; i < 4; i++) begin
            `TB_A[i] = 32'd11;
            `TB_B[i] = 32'd22;
            `TB_C[i] = 32'd33;
            `TB_D[i] = 32'd44;
        end

        //Init Instruction Memory

        for (int i = 0; i < 1024; i++)
            `TB_IM[i] = {3'b111, 18'b0};
        `TB_IM[0] = {
            OPCODE_LOAD_TILE,
            3'd0, 3'd0,
            3'd0, 3'd1, 3'd0, 3'd1
        };
        `TB_IM[1] = {
            OPCODE_LOAD_TILE,
            3'd1, 3'd1,
            3'd2, 3'd3, 3'd3, 3'd4
        };
        `TB_IM[2] = {
            OPCODE_MATMUL,
            3'd2, 3'd0,
            3'd1, 9'd0
        };
        `TB_IM[3] = {
            OPCODE_RELU,
            3'd2, 3'd0,
            12'd0
        };
        `TB_IM[4] = {
            OPCODE_STORE_TILE,
            3'd3, 3'd2,
            3'd5, 3'd6, 3'd5, 3'd6
        };
        `TB_IM[5] = {
            OPCODE_CLEAR,
            3'd2, 3'd0,
            12'd0
        };
        `TB_IM[6] = {
            OPCODE_LOAD_TILE,
            3'd3, 3'd3,
            3'd5, 3'd6, 3'd5, 3'd6
        };
        `TB_IM[7] = {
            OPCODE_ADD,
            3'd2, 3'd0,
            3'd1, 9'd0
        };
        `TB_IM[8] = {
            OPCODE_STORE_TILE,
            3'd2, 3'd2,
            3'd2, 3'd3, 3'd2, 3'd3
        };

        rst_n = 1'b1;

        //Execution

        for (step = 0; step < 9; step++) begin

            instr = `TB_IM[step];
            op = instr[20:18];

            do @(negedge clk);
            while (!(dut.exu.valid_tl ||
                     dut.exu.valid_cu ||
                     dut.exu.clear_all));

            case (op)
                OPCODE_LOAD_TILE,
                OPCODE_STORE_TILE: begin
                    if (dut.exu.valid_tl !== 1'b1 ||
                        {dut.exu.dest,
                         dut.exu.src,
                         dut.exu.extra_src} !== instr[17:0] ||
                        {dut.exu.instr_load_tile,
                         dut.exu.instr_store_tile} !==
                        {(op == OPCODE_LOAD_TILE),
                         (op == OPCODE_STORE_TILE)})

                        $fatal(1,
                            "Step %0d: wrong tile dispatch",
                            step + 1
                        );

                    do @(negedge clk);
                    while (dut.exu.finished_ttu !== 1'b1);
                end

                OPCODE_CLEAR: begin
                    if (dut.exu.clear_all !== 1'b1 ||
                        dut.exu.select !== instr[16:15])

                        $fatal(1,
                            "Step %0d: wrong clear dispatch",
                            step + 1
                        );

                    do @(negedge clk);
                    while (dut.exu.valid_cl !== 1'b1);
                end

                default: begin
                    if (dut.exu.valid_cu !== 1'b1 ||
                        {dut.exu.dest,
                         dut.exu.src,
                         dut.exu.extra_src} !== instr[17:0] ||
                        {dut.exu.instr_matmul,
                         dut.exu.instr_relu,
                         dut.exu.instr_add} !==
                        {(op == OPCODE_MATMUL),
                         (op == OPCODE_RELU),
                         (op == OPCODE_ADD)})

                        $fatal(1,
                            "Step %0d: wrong compute dispatch",
                            step + 1
                        );

                    do @(negedge clk);
                    while (dut.exu.finished_cu !== 1'b1);
                end
            endcase

            //Check results

            case (step)

                0: check_tile(
                    "LOAD A",
                    {`TB_A[0], `TB_A[1],
                     `TB_A[2], `TB_A[3]},
                    2, -3, 4, 5
                );

                1: check_tile(
                    "LOAD B",
                    {`TB_B[0], `TB_B[1],
                     `TB_B[2], `TB_B[3]},
                    6, 7, -8, 9
                );

                2: check_tile(
                    "MATMUL C",
                    {`TB_C[0], `TB_C[1],
                     `TB_C[2], `TB_C[3]},
                    36, -13, -16, 73
                );

                3: check_tile(
                    "RELU C",
                    {`TB_C[0], `TB_C[1],
                     `TB_C[2], `TB_C[3]},
                    36, 0, 0, 73
                );

                4: check_tile(
                    "STORE d",
                    {`TB_GM[187], `TB_GM[188],
                     `TB_GM[194], `TB_GM[195]},
                    36, 0, 0, 73
                );

                5: check_tile(
                    "CLEAR C",
                    {`TB_C[0], `TB_C[1],
                     `TB_C[2], `TB_C[3]},
                    0, 0, 0, 0
                );

                6: check_tile(
                    "LOAD D",
                    {`TB_D[0], `TB_D[1],
                     `TB_D[2], `TB_D[3]},
                    36, 0, 0, 73
                );

                7: check_tile(
                    "ADD C",
                    {`TB_C[0], `TB_C[1],
                     `TB_C[2], `TB_C[3]},
                    8, 4, -4, 14
                );

                8: check_tile(
                    "STORE c",
                    {`TB_GM[114], `TB_GM[115],
                     `TB_GM[121], `TB_GM[122]},
                    8, 4, -4, 14
                );

            endcase
        end

        //Final memory check

        repeat (10) begin
            @(negedge clk);

            if (dut.exu.valid_tl ||
                dut.exu.valid_cu ||
                dut.exu.clear_all)

                $fatal(1, "Unexpected dispatch after final instruction");
        end

        check_tile(
            "Final A",
            {`TB_A[0], `TB_A[1], `TB_A[2], `TB_A[3]},
            2, -3, 4, 5
        );

        check_tile(
            "Final B",
            {`TB_B[0], `TB_B[1], `TB_B[2], `TB_B[3]},
            6, 7, -8, 9
        );

        check_tile(
            "Final C",
            {`TB_C[0], `TB_C[1], `TB_C[2], `TB_C[3]},
            8, 4, -4, 14
        );

        check_tile(
            "Final D",
            {`TB_D[0], `TB_D[1], `TB_D[2], `TB_D[3]},
            36, 0, 0, 73
        );

        $display("ALL NINE INSTRUCTIONS PASSED");

        $finish;
    end

    //Timeout

    initial begin
        #10000;

        $fatal(1,
            "Timeout at step %0d: controller=%0d",
            step + 1,
            dut.exu.cntrl.controller_state
        );
    end

    `undef TB_IM
    `undef TB_GM
    `undef TB_A
    `undef TB_B
    `undef TB_C
    `undef TB_D

endmodule