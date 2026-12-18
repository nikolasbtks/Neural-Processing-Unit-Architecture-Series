package pkg;

typedef enum logic [2:0] {
    OPCODE_CLEAR = 3'b000,
    OPCODE_RELU = 3'b001,
    OPCODE_MATMUL = 3'b010,
    OPCODE_ADD = 3'b011,
    OPCODE_LOAD_TILE = 3'b100,
    OPCODE_STORE_TILE = 3'b101
} opcode_e;


typedef enum logic [1:0] {
    SELECT_A = 2'b00,
    SELECT_B = 2'b01,
    SELECT_C = 2'b10,
    SELECT_D = 2'b11
} select_e;

typedef enum logic [6:0] {
    CLEAR_SELECT = 7'b1000000,
    RELU_SELECT = 7'b0100000,
    MATMUL_SELECT = 7'b0010000,
    ADD_SELECT = 7'b0001000,
    L_TILE_SELECT = 7'b0000100,
    S_TILE_SELECT = 7'b0000010,
    ILLEGAL_INSTR_SELECT = 7'b0000001
} exec_select_e;

typedef enum logic [2:0] {
    A_MEMORY = 3'b000,
    B_MEMORY = 3'b001,
    C_MEMORY = 3'b010,
    D_MEMORY = 3'b011   
} memory_select;

typedef enum logic [1:0] {
    CTRL_IDLE = 2'b00,
    CTRL_WAIT_CLEAR = 2'b01,
    CTRL_WAIT_CU = 2'b10 ,
    CTRL_WAIT_TILE = 2'b11
} controller_state_t;

typedef enum logic [2:0] {
    CU_IDLE = 3'b000,
    CU_READ = 3'b001, 
    CU_WAIT_RESULT = 3'b010,
    CU_WRITE_BACK = 3'b011,  
    CU_DONE = 3'b100
} cu_state_t;

typedef enum logic [1:0] {
    MMU_IDLE = 2'b00,
    MMU_EXECUTION = 2'b01,
    MMU_DONE = 2'b10
} mmu_state_t;


typedef enum logic [1:0] {
    TTU_IDLE = 2'b00,
    TTU_READ = 2'b01,
    TTU_WRITE = 2'b10,
    TTU_DONE = 2'b11
} ttu_state_t;

endpackage