# modular-computer-from-transistors

# Custom Modular Computer System

A modular computing system built across custom printed circuit boards with an FPGA-implemented soft core driving a physical, shared backplane.

> **Project Architecture & Scope:**  
> This project is a living design in active development. Architectural parameters (including data bus width, address bus width, and instruction encoding) are intentionally kept open and will be formalized as earlier abstraction levels are completed and verified.

---

## 1. Core Philosophy & Self-Imposed Restrictions

The objective of this project is first-principles hardware engineering and digital design mastery. Every higher-level component must be strictly earned by implementing and proving its underlying mechanics at the tier below it.

### The "Earn Your Abstractions" Rule
* **No Black-Box ICs Before Gate-Level Construction:** Discrete logic ICs (counters, decoders, multiplexers) cannot be used on breadboards or PCBs until their internal logic has been proven from elementary gates.
* **No Sequential Primitives Before Latches:** Flip-flops and registers cannot be written as abstract HDL constructs until their bistable latch and master-slave gating mechanics have been validated.
* **No Microarchitecture Before Arithmetic:** The CPU finite state machine (FSM) cannot be integrated until the combinational ALU and status flag logic are validated independently.
* **No Hardware Board Spins Before Simulation:** No physical PCB can be manufactured until the corresponding digital block is fully verified in behavioral RTL simulation.

### Hardware & Boundary Guardrails
* **No Internal Memory Shortcuts:** The FPGA’s internal Block RAM (BRAM) or distributed LUT-RAM must never hold system RAM or ROM. All program fetches, stack operations, and variable accesses must physically transit external pins over the backplane.
* **No Internal Peripheral Emulation:** Peripherals (UART, GPIO, timers) reside exclusively on external daughterboards and communicate via physical memory-mapped bus cycles.
* **Strict Bus Protocol Conformance:** The core does not assume single-cycle, zero-delay responses. It must strictly adhere to physical bus propagation delays, setup/hold times, and memory access windows.
* **Strict Electrical Boundaries:** Direct 5V contact with FPGA I/O banks is strictly forbidden. All inter-board lines must route through physical bidirectional level translation and bus transceivers.
* **Tri-State Discipline:** The data bus in HDL must explicitly release to high-impedance (`Hi-Z`) during reads and bus releases to prevent physical contention shorts.

---

## 2. Progressive Abstraction Levels

You may only level up to the next tier once the exit criteria of the preceding tier are completely met.

```mermaid
graph TD
    L0[Level 0: Discrete Components & Transistors] -->|Unlock Gate Logic| L1[Level 1: Boolean Logic & Gate-Level Cells]
    L1 -->|Unlock Sequential Registers| L2[Level 2: Digital Primitives & Combinational Blocks]
    L2 -->|Unlock Microarchitecture| L3[Level 3: Microarchitecture & FPGA Soft Core]
    L3 -->|Unlock Machine Code| L4[Level 4: Architecture & ISA Definition]
    L4 -->|Unlock Hardware Routing| L5[Level 5: Physical Boards & Bus Interconnect]
    L5 -->|Unlock Application Execution| L6[Level 6: Systems Software & Bring-Up]
    