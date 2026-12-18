# Generation 2 - Programmable NPU

## 1. Overview

Generation 2 introduces the first programmable neural processing architecture of the Neural Processing Unit Architecture Series.

The architecture extends the fixed-function design of Generation 1 by introducing a custom instruction set, dedicated instruction fetch, decode, and execution units, programmable execution control, scratchpad memory, and dedicated data movement mechanisms.

Matrix multiplication, element-wise addition, and ReLU activation are implemented as independently selectable operations, allowing different computation sequences to be defined through instructions.

The architecture is implemented in SystemVerilog and targets the AMD Kria KV260 FPGA platform.

## 2. Architectural Overview

The architecture consists of three main processing units:
 
 - Instruction Fetch Unit (IFU).
 - Instruction Decode Unit (IDU).
 - Execution Unit (EXU).

The Instruction Fetch Unit retrieves instructions from instruction memory. The Instruction Decode Unit identifies the required operation and extracts its operands. The Execution Unit coordinates arithmetic operations, memory accesses, and data transfers.

<img width="493" height="963" alt="Gen2-Programmable" src="https://github.com/user-attachments/assets/a740de0b-592b-4fc3-b68b-aa742befa702" />

Unlike Generation 1, the computation sequence is defined by the instruction program rather than a fixed hardware execution flow.

## 3. Instruction Set Architecture

The architecture implements a lightweight custom 21-bit Instruction Set Architecture, designed for arithmetic operations, memory management, and tile-based computation.

### 3.1 Instruction Format

Each instruction consists of four fields:

| Field        | Bit Range       | Width      |
|----------------|-------------------|----------------|
|     Opcode        |     [20:18]    |     3 bits    |
|     Destination      |     [17:15]    |     3 bits   |
|     Source      |     [14:12]    |     3 bits    |
|     Extra Source         |     [11:0]    |     12 bits   |

<img width="1184" height="303" alt="isa" src="https://github.com/user-attachments/assets/0270e8ed-be39-45c6-94ef-801dbcefebaa" />

The interpretation of the destination, source, and extra-source fields depends on the selected instruction.

### 3.2 Supported Instructions

| Opcode        | Instruction      | Description      |
|----------------|-------------------|----------------|
|     000        |     CLEAR    |    Clear a selected tensor memory bank    |
|     001      |     RELU    |     Perform in-place ReLU activation   |
|     010      |     MATMUL    |     Perform matrix multiplication    |
|     011         |     ADD    |     Perform element-wise addition   |
|     100         |     LOAD_TILE    |     Transfer a tile from general memory to tensor memory   |
|     101         |     STORE_TILE    |     Transfer a tile from tensor memory to general memory   |

The remaining opcode values are treated as illegal instructions.

### 3.3 Operand Organization

The destination and source fields identify tensor memory banks or general memory matrix regions, depending on the operation.

For arithmetic instructions requiring two source operands, the second source bank is specified using bits [11:9] of the extra-source field.

For memory transfer instructions, the extra-source field contains the tile coordinates.

### 3.4 Tile Coordinate Format

| Field        | Bit Range       |
|----------------|-------------------|
|     Row Start     |     [11:9]    |
|     Row End      |    [8:6]    |
|     Column Start     |     [5:3]    |
|     Column End     |    [2:0]   |

The coordinates are zero-based and inclusive.

The decoder validates the tile dimensions and coordinate boundaries before allowing execution of a LOAD_TILE or STORE_TILE instruction.

The current implementation supports 2x2 tiles within 7x7 general memory matrix regions.

## 4. Microarchitecture

### 4.1 Instruction Fetch Unit (IFU)

The Instruction Fetch Unit is responsible for retrieving instructions from instruction memory.

It consists of two main components:
 - Instruction Counter.
 - Instruction Memory

#### Instruction Counter

The Instruction Counter implements a 10-bit Program Counter (PC), identifying the address of the current instruction.

The Program Counter increments when instruction fetching is enabled by the execution controller and retains its current value when execution is stalled.

#### Instruction Memory

The Instruction Memory stores the 21-bit instructions executed by the NPU.

The default implementation contains 1024 instruction locations and supports initialization through a binary memory file.

Instruction retrieval is performed synchronously, with a valid signal indicating that an instruction has been fetched.

### 4.2 Instruction Decode Unit (IDU)

The Instruction Decode Unit receives instructions from the Instruction Fetch Unit and identifies the operation to be executed.

Its main responsibilities include:
 - Opcode decoding.
 - Destination operand extraction.
 - Source operand extraction.
 - Extra-source field extraction.
 - Arithmetic operation selection.
 - Memory transfer operation selection.
 - Illegal instruction detection.
 - Tile coordinate validation.

The decoded operands and control signals are forwarded to the Execution Unit through pipeline registers.

### 4.3 Execution Unit (EXU)

The Execution Unit is responsible for performing the operations defined by the decoded instructions.

It incorporates the following subsystems:
 - Execution Controller.
 - Compute Unit.
 - Arithmetic Datapath.
 - Tile Transfer Unit.
 - Memory Interface Multiplexer.
 - Tensor Memory.
 - General Memory.

The Execution Unit coordinates arithmetic operations and memory transfers while managing instruction completion and pipeline control.

### 4.4 Execution Controller

The Execution Controller implements a Finite State Machine (FSM) responsible for instruction sequencing and execution control.

The controller determines whether an instruction requires an arithmetic operation, memory clearing, or tile transfer.

| State        | Description       |
|----------------|-------------------|
|    CTRL_IDLE    |     Instruction issue and pipeline advancement    |
|    CTRL_WAIT_CLEAR     |    Wait for memory clearing completion    |
|     CTRL_WAIT_CU     |     Wait for computation and write-back completion    |
|     CTRL_WAIT_TILE   |    Wait for tile transfer completion   |

During multi-cycle operations, the instruction pipeline is stalled until the corresponding operation has completed.

This mechanism ensures in-order execution and prevents conflicts between arithmetic operations and memory transfers.

<img width="464" height="419" alt="CTRL_FSM" src="https://github.com/user-attachments/assets/cd4d3611-c973-444c-9113-6b0b456fdb9a" />

### 4.5 Compute Unit

The Compute Unit manages operand retrieval, local buffering, arithmetic execution, and result write-back.

Depending on the selected instruction, one or two operand tiles are retrieved from tensor memory.

The operands are collected using dedicated Loader and Feeder instances before being forwarded to the Arithmetic Datapath.

Following completion of the arithmetic operation, the result is stored in a local result buffer and written back to the selected destination memory bank.

The Compute Unit is controlled by a dedicated FSM.

| State        | Description       |
|----------------|-------------------|
|    CU_IDLE    |     Wait for an arithmetic instruction    |
|    CU_READ     |    Retrieve and buffer operands    |
|     CU_WAIT_RESULT     |     Wait for arithmetic completion    |
|     CU_WRITE_BACK   |    Write results to tensor memory   |
|     CU_DONE  |    Signal operation completion   |

<img width="461" height="377" alt="CU_FSM" src="https://github.com/user-attachments/assets/13bb8bbc-c270-43f5-b94b-37517d114bc8" />

### 4.6 Arithmetic Datapath

The Arithmetic Datapath consists of three independently selectable functional units:
 - Matrix Multiplication Unit.
 - Bias Addition Unit.
 - Activation Unit.

Unlike Generation 1, these functional units are not organized into a mandatory fixed computation sequence.

The selected operation is determined by the decoded instruction, and the corresponding result is forwarded to the Compute Unit.

### 4.7 Matrix Multiplication Unit

The Matrix Multiplication Unit performs multiplication between two 2x2 operand matrices.

For signed INT8 values, the mathematic operation is:

$$
C_{i,j} = \sum_{k=0}^{1} A_{i,k}B_{k,j}
$$

The unit stores the incoming operand matrices in local registers and extracts the columns of the second matrix.

Each column is forwarded to the systolic array together with the complete first operand matrix.

The resulting output vectors are collected and stored in their corresponding positions within the output matrix.

$$
C = \begin{bmatrix}
c_{00} & c_{01} \\
c_{10} & c_{11}
\end{bmatrix}
$$

The unit is controlled by a dedicated FSM that coordinates operand selection, systolic array execution, and result collection.

| State        | Description       |
|----------------|-------------------|
|    MMU_IDLE    |     Wait for valid input operands    |
|    MMU_EXECUTION     |    Perform matrix multiplication    |
|     MMU_DONE     |    Signal complete result availability    |

The current implementation processes one weight column at a time, waiting for its result before issuing the next column.

<img width="375" height="250" alt="MMU_FSM" src="https://github.com/user-attachments/assets/8d065820-e936-4753-a3e3-911c30ebe213" />

### 4.8 Systolic Array

The Systolic Array consists of four MAC processing elements organized into two rows and two columns.

The architecture performs parallel dot-product computations using signed INT8 operands and INT32 partial sums.

Weight values and valid signals are delayed according to their respective column positions, while partial sums propagate horizontally through each row.

Although operands are stored as 32-bit values in tensor memory, the systolic array uses the least-significant eight bits of each operand, interpreted as signed INT8.

The resulting matrix elements remain signed INT32 values.

### 4.9 Processing Element (PE)

Each Processing Element implements a registered Multiply-Accumulate operation.

$$
s_{out} = s_{in} + a \times b
$$

The multiplication is performed between two signed INT8 values, and the product is added to the incoming signed INT32 partial sum.

The resulting partial sum is registered and forwarded to the next processing element.

### 4.10 Bias Addition Unit

The Bias Addition Unit performs element-wise addition between two operand matrices.

$$
C_{i,j} = A_{i,j} + B_{i,j}
$$

Although originally designed for bias addition, the unit supports general element-wise addition through the ADD instruction.

All four matrix elements are processed in parallel using signed INT32 arithmetic.

The results are registered and remain signed INT32 values. Arithmetic overflow follows fixed-width 32-bit behavior rather than saturation.

### 4.11 Activation Unit

The Activation Unit implements the Rectified Linear Unit (ReLU) activation function.

$$
C_{i,j} = \max(0,A_{i,j})
$$

The operation is applied independently to each element of a 2x2 matrix.

Negative values are replaced with zero, while non-negative values remain unchanged.

The resulting matrix is stored using signed INT32 values.

The ReLU instruction operates in place on the selected tensor memory bank.

## 5. Memory Architecture

Generation 2 introduces a dedicated memory organization consisting of two main memory subsystems:
 - Tensor Memory.
 - General Memory.

The two memory subsystems are connected through the Tile Transfer Unit, enabling programmable data movement.

### 5.1 Tensor Memory

The Tensor Memory acts as a local scratchpad memory for the Compute Unit.

It consists of four independently accessible memory banks.

| Bank        | Identifier      | Capacity      |
|----------------|-------------------|----------------|
|     Bank A        |     000    |    4 x 32 bits    |
|     Bank B      |     001    |     4 x 32 bits   |
|     Bank C      |     010    |     4 x 32 bits    |
|     Bank D         |     011    |     4 x 32 bits   |

Each memory bank stores one 2x2 matrix tile.

The banks can be used to store input activations, weights, biases, intermediate results, and output matrices.

Their roles are defined through the instruction program rather than being permanently assigned to a specific operand type.

Independent bank interfaces allow simultaneous operand retrieval from different memory banks.

The total default tensor memory capacity is 64 bytes.

### 5.2 General Memory

General Memory provides larger local storage for input matrices, weights, biases, and computation results.

The default implementation contains 256 words, each 32 bits wide, providing a total storage capacity of 1 KiB.

The memory is organized into four 7x7 matrix regions.

| Matrix Region        | Identifier      | Base Address      | Base Address      |
|----------------|-------------------|----------------|----------------|
|     Matrix 0        |     000    |    0    |    0-48    |
|     Matrix 1     |     001    |     49   |     49-97   |
|     Matrix 2     |     010    |     98    |     98-146    |
|     Matrix 3         |     011    |     147   |     147-195   |

For a matrix with base word address `b`, its element at zero-based row `r` and column `c` is addressed by:

$$
\mathrm{addr}(r,c) = b + 7r + c
$$

Each matrix is stored in row-major order. The remaining 60 memory words are outside the four defined matrix regions.

### 5.3 Memory Interface Multiplexer

The Memory Interface Multiplexer manages access to the Tensor Memory subsystem.

It selects between two possible memory clients:

 - Compute Unit.
 - Tile Transfer Unit.

The multiplexer routes memory addresses, input and output data, read and write enables, and memory response signals.

The Execution Controller determines which subsystem has access to the Tensor Memory.

The current architecture serializes arithmetic operations and tile transfers, preventing simultaneous access conflicts between the two subsystems.

## 6. Tile Transfer Unit (TTU)

The Tile Transfer Unit implements a dedicated internal DMA-style data movement mechanism.

Its main purpose is to transfer 2x2 matrix tiles between General Memory and Tensor Memory without requiring separate instructions for every individual element.

The unit supports two directions of data transfer:
 - LOAD_TILE: General Memory to Tensor Memory.
 - STORE_TILE: Tensor Memory to General Memory.

The Tile Transfer Unit manages:
 - Source and destination selection.
 - Matrix base address generation.
 - General Memory address generation.
 - Tensor Memory address generation.

### 6.1 Tile Address Generation

The General Memory address of a matrix element is calculated using the matrix base address, row index, and column index.

For the current 7x7 matrix organization:

$$
\text{Address} = \text{Base Address} + (\text{Row} \times 7) + \text{Column}
$$

For example, transferring a tile starting at row 1 and column 2 of Matrix 1 produces the following memory accesses:

| Tensor Memory Address        | General Memory Address       |
|----------------|-------------------|
|    0    |     58    |
|    1     |    59    |
|     2     |    65    |
|     3     |    66    |

This address generation mechanism allows non-contiguous matrix elements in General Memory to be transferred into a contiguous Tensor Memory bank.

### 6.2 Transfer Control

The Tile Transfer Unit is controlled by a dedicated FSM.

| State        | Description       |
|----------------|-------------------|
|    TTU_IDLE    |     Wait for transfer instruction    |
|    TTU_READ     |    Retrieve one element from the source memory    |
|    TTU_WRITE     |    Write the element to the destination memory    |
|    TTU_DONE     |    Signal transfer completion    |

The current implementation transfers one element at a time, waiting for the corresponding memory read and write acknowledgements before proceeding.

The transfer completes after all four elements of the tile have been copied.

The unit operates entirely within the NPU memory architecture and does not provide an external DDR or AXI DMA interface.

<img width="331" height="400" alt="TTU_FSM" src="https://github.com/user-attachments/assets/bfc688fc-d896-4727-8baa-9b7999d0c5c0" />

## 7. Pipeline Organization

The instruction execution architecture consists of three main stages:

| State        | Function       |
|----------------|-------------------|
|    IF    |     Instruction Fetch    |
|    ID     |    Instruction Decode    |
|    EX     |    Instruction Execution    |

Pipeline registers are used to store fetched instructions, decoded operands, and operation control signals.

The Execution Controller manages pipeline advancement and stalls the instruction pipeline during multi-cycle arithmetic and memory transfer operations.

The current implementation executes operations sequentially and does not support concurrent arithmetic and tile transfer execution.

## 8. Example Instruction Program

The instruction program defines the sequence of arithmetic operations and data transfers required to execute a neural network workload.

For example, a matrix multiplication followed by bias addition and ReLU activation can be organized as follows:

| Step        | Instruction      | Operation      |
|----------------|-------------------|----------------|
|     1        |     LOAD_TILE    |    Load activation into Bank A    |
|     2     |     LOAD_TILE    |     Load weights into Bank B   |
|     3      |     MATMUL    |     Multiply Bank A and Bank B into Bank C    |
|     4         |     LOAD_TILE    |     Load biases into Bank D   |
|     5         |     ADD    |     Add Bank C and Bank D into Bank C   |
|     6         |     RELU    |     Apply ReLU to Bank C   |
|     7         |     STORE_TILE    |     Store Bank C into General Memory   |

Example input tiles:

$$
A = \begin{bmatrix}
2 & -1 \\
3 & 4
\end{bmatrix}
\quad
B = \begin{bmatrix}
5 & 2 \\
-2 & 1
\quad
\end{bmatrix}
D = \begin{bmatrix}
-15 & 1 \\
2 & -12
\end{bmatrix}
$$

Expected mathematical results:

$$
AB = \begin{bmatrix}
12 & 3 \\
7 & 10
\end{bmatrix}
$$

$$
AB + D = \begin{bmatrix}
-3 & 4 \\
9 & -2
\end{bmatrix}
$$

$$
\mathrm{ReLU}(AB + D) = \begin{bmatrix}
0 & 4 \\
9 & 0
\end{bmatrix}
$$

The resulting instruction sequence is encoded into binary instructions and stored in Instruction Memory.

This programming model establishes the foundation for the lightweight Python-based compiler toolchain planned for Generation 3.

## 9. RTL Implementation

The architecture is implemented using the following SystemVerilog files:

| File        | Function       |
|----------------|-------------------|
|    Top.sv    |     Top-level architecture   |
|    pkg.sv     |    Instruction definitions and FSM types    |
|    IFU.sv     |    Instruction Fetch Unit    |
|    instruction_counter.sv     |    Program Counter    |
|    instruction_memory.sv     |    Instruction storage    |
|    IDU.sv     |    Instruction Decode Unit    |
|    decoder.sv     |    Instruction decoding    |
|    EXU.sv     |    Execution Unit    |
|    controller.sv     |    Execution control    |
|    compute_unit.sv     |    Operand retrieval and result write-back    |
|    arithmetic_datapath.sv     |    Arithmetic operation selection    |
|    matrix_multiplication_unit.sv     |    Matrix Multiplication control    |
|    systolic_array.sv     |    Systolic computation    |
|    pe.sv     |    Multiply-Accumulate processing element    |
|    bias_addition_unit.sv     |    Element-wise addition    |
|    activation_unit.sv     |    ReLU activation    |
|    loader.sv     |    Operand loading    |
|    feeder.sv     |    Operand buffering    |
|    tile_transfer_unit.sv     |    Programmable tile transfer    |
|    memory_interface_mux.sv     |    Tensor Memory access selection    |
|    tensor_memory.sv     |    Banked scratchpad memory    |
|    general_memory.sv     |    General Memory subsystem    |
|    memory.sv     |    Synchronous memory implementation    |

## 10. Functional Verification

Functional verification was perfomed through RTL simulation of the top-level NPU module using the self-checking SystemVerilog testbench `t_Top`.

The testbench initializes Instruction Memory, General Memory, and the four Tensor Memory banks, then executes a nine-instruction program covering all six supported instruction types. It uses a 10 ns simulation clock
period (100 MHz). The clock used in simulation is distinct from the FPGA implementation timing constraint.

### 10.1 Test Program and Result

The input tiles, stored in General Memory, are A = [2,-3,4,5] and B = [6,7,-8,9], in row-major order.

| Step        | Instruction       | Operation    | Expected result (row-major)     | Status     |
|----------------|-------------------|-------------------|-------------------|-------------------|
|     1    |     LOAD_TILE    |     GM0, rows 0-1, column 0-1 -> Bank A     |     [2,-3,4,5]     |     PASS     |
|     2    |     LOAD_TILE    |     GM1, rows 2-3, column 3-4 -> Bank B     |     [6,7,-8,9]     |     PASS     |
|     3    |     MATMUL    |     Bank C <- Bank A x Bank B     |     [36,-13,-16,73]     |     PASS     |
|     4    |     RELU    |     Apply ReLU to Bank C in place     |     [36,0,0,73]     |     PASS     |
|     5    |     STORE_TILE    |     Bank C -> GM3, row 5-6, column 5-6     |     [36,0,0,73]     |     PASS     |
|     6    |     CLEAR    |     Clear Bank C     |     [0,0,0,0]     |     PASS     |
|     7    |     LOAD_TILE    |     Reload the stored result from GM3 into Bank D     |     [36,0,0,73]     |     PASS     |
|     8    |     ADD    |     Bank C <- Bank A + Bank B (element-wise)     |     [8,4,-4,14]     |     PASS     |
|     9    |     STORE_TILE    |      Bank C <- GM2, rows 2-3, columns 2-3    |     [8,4,-4,14]     |     PASS     |

### 10.2 Verification Summary

| Metric        | Results       |
|----------------|-------------------|
|     Instruction executed    |    9   |
|     Supported instruction types tested      |    6 of 6    |
|     Per-instruction checks     |    9 of 9 passed    |
|     Unexpected dispatch after program     |    None during the monitored interval    |
|     Overall test status     |    PASSED    |

The successful test execution validates the functional interaction of the instruction pipeline, execution controller, arithmetic datapath, Tensor Memory, General Memory, and Tile Transfer Unit for the tested program.

The testbench reports `ALL NINE INSTRUCTIONS PASSED` when every check succeeds. This results applies to the tested instruction sequence and does not imply exhaustive verification of every operand combination.


## 11. FPGA Implementation

The architecture was synthesized and implemented on the AMD Kria KV260 FPGA platform using AMD Vivado.

### 11.1 Resource Utilization

| Resource        | Post-Synthesis       | Post-Implementation     |
|----------------|-------------------|-------------------|
|     LUTs    |     1432    |     1418     |
|     Flip-Flops      |    1507    |     1524    |
|     DSPs     |     0    |     0    |
|     BRAM     |     2   |     2    |
|     URAM     |     0   |     0    |

### 11.2 Timing Analysis

| Metric        | Results       |
|----------------|-------------------|
|     Target Clock Period     |    10 ns    |
|     Target Clock Frequency      |    100 MHz    |
|     Worst Negative Slack (WNS)      |    +5.828 ns    |
|     Total Negative Slack (TNS)     |     0.000 ns    |
|     Worst Hold Slack (WNS)      |    +0.011 ns    |
|     Total Hold Slack (TNS)      |    0.000 ns    |
|     Worst Pulse Width Slack (WPWS)     |     +4,238 ns   |
|     Setup Violations    |     0   |
|     Hold Violations     |     0   |
|     Pulse Width Violations     |     0   |

All timing constraints were satisfied following physical implementation. The design successfully completed routing with zero failed routes.

### 11.3 Power Analysis

Power estimation results will be provided following hardware implementation, if available.

| Metric        | Results       |
|----------------|-------------------|
|     Total On-Chip Power      |    0.340 W    |
|     Device Static Power     |     0.289 W    |
|     Dynamic Power     |    0.051 W    |
|     Clock Power      |    0.003 W    |
|     Signal Power     |     0.001 W   |
|     Logic Power    |     0.002 W   |
|     I/O Power     |     0.044 W   |
|     Estimated Junction Temperature     |     25.8 °C   |

Power consumption was estimated using the implemented netlist in AMD Vivado. The reported power estimation confidence level is low. Therefore, these values should be considered preliminary estimates rather than measured hardware power consumption.

### 11.4 Implementation Summary

The architecture successfully completed synthesis, placement, and routing while satisfying all specified timing constraints.

Compared to Generation 1, the introduction of programmable execution, instruction processing, banked tensor memory, and dedicated data movement mechanisms increases hardware resource requirements while maintaining positive timing margins.

<img width="952" height="747" alt="stats" src="https://github.com/user-attachments/assets/95dccd29-a68c-4087-ac8d-1e2f67e43d87" />

## 12 Architectural Limitations

The current architecture contains several limitations:

 - Fixed 2x2 tile configuration.
 - Fixed General Memory matrix organization.
 - No dedicated requantization instruction.
 - Limited instruction set.
 - Limited activation functions.
 - Sequential instruction execution.
 - No dedicated matrix accumulation instruction for combining multiple tile products.

Matrix multiplication uses signed INT8 operands obtained from the least-significant eight bits of the stored INT32 values. Reusing an INT32 result as a matrix multiplication operand does not automatically perform requantization or saturation.

These limitations define the development objectives for Generation 3.

## 13 Architectural Limitations

Generation 3 will build upon the programmable NPU architecture by introducing additional computational features, architectural and microarchitectural improvements, improved memory efficiency, and a lightweight Python-based compiler toolchain.

Functional verification will also be extended through automated RTL simulation using cocotb.

This generation is intended to be the final standalone programmable NPU architecture and the primary candidate for ASIC implementation.
