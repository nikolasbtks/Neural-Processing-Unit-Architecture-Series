# Neural-Processing-Unit-Architecture-Series

## Overview

The Neural Processing Unit (NPU) Architecture Series is a multi-generation hardware engineering project exploring the progressive architectural evolution of neural network accelerators, from fixed-function computation to advanced programmable and SoC-integrated neural processing architectures.

The series evolves from an INT8 Multiply-Accumulate (MAC) unit and a parameterized systolic array with INT32 accumulation to increasingly advanced programmable NPU architectures supporting instruction-based execution, scratchpad memory, custom data movement mechanisms, a lightweight instruction set, and a Python-based compiler toolchain.

The project follows two complementary implementation directions:
  - FPGA and SoC implementation: Integration of the NPU with the AMD Kria KV260 platform, incorporating embedded Linux, external DDR memory, and DMA-based communication.
  - ASIC implementation: Physical implementation and evaluation of the final standalone programmable NPU architecture through an RTL-to-GDSII design flow.

Particular emphasis is placed on architectural efficiency, computational performance, memory organization, hardware-software co-design, and Power, Performance, and Area (PPA) optimization.

## Architectural Evolution

The series consists of four architectural generations, each introducing new capabilities and building upon the architectural foundations, design decisions, and limitations of its predecessors.

| Generation        | Architecture       | Primary Focus        | Status        | 
|----------------|-------------------|----------------|----------------|
|     Gen 1     |     Fixed-Function NPU    |     Computational Architecture     |     Completed     |
| Gen 2  |     Programmable NPU     |     Instruction driven execution     |     Completed     |
| Gen 3   |     Enhanced Programmable NPU    |     Architectural and feature improvements, compiler toolchain     |     Planned     |
| Gen 4  | SoC-Integrated Programmable NPU |  Hardware-software system integration |  Planned |

## Generation 1 - Fixed-Function

The foundational generation implements a fixed-function neural processing pipeline, establishing the fundamental arithmetic, computational structures, and dataflow mechanisms of the architecture series.

The architecture incorporates a dedicated input buffering subsystem, a two-phase data controller, and a pipelined systolic MAC array, followed by bias addition, ReLU activation, and requantization.

Architectural features:
  - Signed INT8 input and weight operands.
  - Systolic MAC aray with a default 2 x 2 configuration.
  - Input loading and buffering mechanisms
  - INT32 bias addition with a 33-bit result. 
  - ReLU activation.
  - Shift-based requantization with rounding and saturation.

The computation sequence is defined directly by the hardware, without an instruction set or programmable execution control.

## Generation 2 - Programmable NPU

The second generation introduces an instruction-driven neural processing architecture, separating computation and data movement into independently selectable operations rather than a fixed processing sequence.

Architectural features:
  - Lightweight 21-bit custom Instruction Set Architecture (ISA).
  - Dedicated instruction fetch, decode, and execution units.
  - FSM-based instruction sequencing and execution control.
  - Systolic MAC array with signed INT8 operands and INT32 accumulation.
  - Independently selectable matrix multiplication, element-wise addition, and ReLU activation.
  - Four independently accessible tensor memory banks.
  - General memory organized into four 7 x 7 matrix regions.
  - Dedicated Tile Transfer Unit (TTU) implementing internal DMA-style data movement.

This generation establishes the foundation for programmable neural network acceleration and memory management.

## Generation 3 - Enhanced Programmable NPU

The third generation builds upon the first programmable NPU architecture, introducing additional hardware capabilities, architectural optimizations, microarchitectural improvements, and a lightweight Python-based compiler toolchain.

The compiler toolchain aims to bridge neural network workloads and the NPU instruction set, enabling automated workload mapping and instruction generation.

This generation will also adopt an enhanced functional verification methodology using cocotb, enabling automated RTL simulation, Python-based reference models, randomized test cases, and system-level functional verification.

Development objectives:
  - Architectural and microarchitectural improvements.
  - Additional computational features.
  - Memory efficiency.
  - Lightweight Python-based compiler toolchain.
  - Automated instruction generation.

This generation is intended to serve as the final standalone NPU architecture and the primary candidate for ASIC implementation.

## Generation 4 - SoC-Integrated Programmable NPU

The fourth generation extends the programmable NPU architecture into a complete hardware-software acceleration system through integration with the AMD Kria KV260 platform.

Development objectives:
  - Processing System (PS) and Programmable Logic (PL) integration.
  - Embedded Linux.
  - External DDR memory.
  - DMA-based data transfers.
  - End-to-end neural network execution.

## ASIC Implementation

Alongside FPGA prototyping and SoC integration, the project aims to extend the final standalone programmable NPU architecture toward ASIC implementation.

The architecture will be evaluated through an RTL-to-GDSII design flow, including:
  - Logic synthesis and technology mapping.
  - Floorplanning, placement, and routing.
  - Clock Tree Synthesis (CTS).
  - Static Timing Analysis (STA)
  - Power, Performance, and Area (PPA) analysis

The ASIC implementation will focus on evaluating the architecture under silicon-oriented design constraints, identifying architectural and physical implementation bottlenecks, and investigating opportunities for area reduction, timing improvement, and power optimization.

This implementation direction is independent of the FPGA-specific SoC integration introduced in Generation 4.

## Technologies and Tools

| Category        | Technology / Tool       | 
|----------------|-------------------|
|     RTL Design     |     SystemVerilog    | 
| FPGA Platform  |     AMD Kria KV260    |  
| FPGA Design and Simulation  |     AMD Vivado    |
| ASIC Design Flow  | OpenROAD-flow-scripts (ORFS) | 
| Logic Synthesis  | Yosys | 
| Physical Design  | OpenROAD | 
| Static Timing Analysis  | OpenSTA |
| Software and Compiler Development  | Python |
| Embedded Operating System  | Linux |   

## Repository Organization

Each generation is organized as an independent hardware engineering project, containing its RTL implementation, verification resources, architectural diagrams, implementation results, and technical documentation.

The individual generation READMEs provide detailed information regarding:
  - Architectural overview.
  - Datapath and control architecture.
  - RTL implementation.
  - Functional verification and simulation results.
  - Synthesis and physical implementation results.
  - Architectural limitations and design trade-offs.

## Technical Report

Following the completion of all four architectural generations and the planned implementation studies, a technical report will be published, documenting the architectural evolution of the series.

The report will include detailed architectural and microarchitectural analysis, design decisions, verification methodologies, FPGA and ASIC implementation results, and quantitative cross-generation comparisons, with emphasis on performance, hardware efficiency, and architectural trade-offs.