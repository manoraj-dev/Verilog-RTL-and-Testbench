# Verilog RTL Design & Verification Portfolio

### A Collection of Digital Design Modules, Peripheral Interfaces, Bus Architectures, and Verification Testbenches

\<p align="center">   \<b>Verilog HDL\</b> • \<b>RTL Design\</b> • \<b>Functional Verification\</b> • \<b>Simulation\</b> • \<b>Synthesis\</b> \</p>

---

## Overview

Welcome to my **Verilog RTL Design and Verification Repository**.

This repository is a structured collection of digital hardware design projects developed using Verilog HDL. It covers fundamental digital logic circuits, combinational and sequential designs, finite state machines, memory architectures, communication protocols, and bus-based peripheral interfaces.

Each project focuses on understanding hardware functionality, developing synthesizable RTL code, creating dedicated testbenches, analyzing simulation waveforms, and exploring synthesis workflows.

The repository reflects a progressive approach to RTL development, from fundamental digital circuits to more complex peripheral interfaces and SoC-related architectures.

## Project Categories

### 1. Fundamental Digital Logic Design

Implementations of basic combinational logic circuits and arithmetic building blocks.

| Project           | Description                      |
| ----------------- | -------------------------------- |
| AND Gate          | Basic AND logic implementation   |
| NAND Gate         | NAND logic implementation        |
| Half Adder        | One-bit binary addition          |
| Full Adder        | Binary addition with carry input |
| 4:1 Multiplexer   | Data selection logic             |
| 4:1 Demultiplexer | Data distribution logic          |
| Encoder           | Binary encoding logic            |
| Decoder           | Binary decoding logic            |
| Parity Generator  | Even and odd parity generation   |
| Priority Encoder  | Priority-based input encoding    |

### 2. Sequential Circuits and Digital Systems

Clock-driven digital circuits involving storage elements, counters, and state-based operations.

| Project                         | Description                         |
| ------------------------------- | ----------------------------------- |
| Shift Register                  | Sequential data shifting            |
| Barrel Shifter                  | Multi-bit shifting operations       |
| Universal Barrel Shift Register | Bidirectional shifting operations   |
| Counters                        | Sequential counting circuits        |
| Mod-N Counter                   | Modulo-based counting               |
| FSM                             | Finite State Machine implementation |
| LFSR                            | Linear Feedback Shift Register      |

### 3. Memory and FIFO Architectures

Memory structures and buffering mechanisms for storing and transferring digital data.

| Project           | Description                             |
| ----------------- | --------------------------------------- |
| 64KB RAM          | Random Access Memory design             |
| 64KB ROM          | Read Only Memory design                 |
| Synchronous FIFO  | Clock-synchronized data buffering       |
| Asynchronous FIFO | Clock-domain-independent data buffering |

### 4. Peripheral Interfaces and Communication Protocols

RTL implementations of commonly used peripheral communication interfaces.

| Project      | Description                               |
| ------------ | ----------------------------------------- |
| APB Protocol | Advanced Peripheral Bus implementation    |
| APB RAM      | APB-based memory interface                |
| UART         | Serial transmitter and receiver           |
| UART FIFO    | UART communication with FIFO buffering    |
| Wishbone Bus | Wishbone bus interface and RAM operations |

### 5. Bus Architecture and SoC Components

Designs involving resource sharing, bus access management, and interrupt handling.

| Project                | Description                               |
| ---------------------- | ----------------------------------------- |
| Fixed Priority Arbiter | Priority-based bus access control         |
| Round Robin Arbiter    | Fair and cyclic resource arbitration      |
| Interrupt Controller   | Interrupt request management and handling |

---

## Repository Structure

Each project is maintained in its own directory with RTL source files, testbenches, and supporting scripts.

A typical project follows this structure:

```text
project_name/
│
├── run/
│   └── Makefile
│
├── scripts/
│   ├── lint.sh
│   ├── sim.sh
│   ├── syn.sh
│   ├── yosys_lint.ys
│   └── yosys_synth.ys
│
├── src/
│   ├── dut.v
│   └── include.vh
│
└── tb/
    └── tb_top.v
```

*Note: The exact files and directory structure may vary between projects.*

## Design and Verification Workflow

The projects follow a structured RTL development workflow:

**1. RTL Design**

- Understand the hardware functionality and architecture.
- Develop the Verilog RTL implementation.
- Ensure synthesizable coding practices.

**2. Testbench Development**

- Develop dedicated testbenches for individual designs.
- Generate input stimulus.
- Verify expected output behavior.

**3. Functional Simulation**

- Execute RTL simulations.
- Observe signal transitions and timing behavior.
- Analyze waveforms to validate functionality.

**4. Linting**

- Perform RTL checks to identify potential coding issues.
- Review warnings and improve code quality.

**5. Synthesis**

- Execute synthesis scripts using Yosys.
- Examine synthesis results and generated netlists.

## Tools and Technologies

| Technology           | Purpose                                |
| -------------------- | -------------------------------------- |
| Verilog HDL          | RTL hardware description               |
| Yosys                | RTL synthesis and design checks        |
| Make                 | Project workflow management            |
| Linux / Ubuntu (WSL) | Development environment                |
| Git & GitHub         | Version control and project management |

Individual project scripts and Makefiles provide the corresponding simulation, linting, and synthesis workflows.

## Key Learning Areas

Through these projects, the following technical concepts are explored:

- Combinational and sequential logic design
- RTL coding and synthesizable design practices
- Finite State Machine (FSM) architectures
- Memory design and FIFO operations
- Serial communication protocols
- Peripheral bus architectures
- Fixed-priority and round-robin arbitration
- Interrupt handling mechanisms
- Testbench development and functional verification
- Simulation waveform analysis
- RTL linting and logic synthesis

## Future Enhancements

This repository will continue to evolve with additional RTL design and verification projects, including:

- Advanced bus protocols and SoC interconnects
- SPI master and slave interfaces
- Advanced FIFO architectures
- More complex control and datapath designs
- SystemVerilog-based verification
- Advanced RTL optimization and synthesis exploration

## Author

**Mano Raj**

Electronics and Communication Engineering

Interested in RTL Design, Functional Verification, Digital System Design, and VLSI/SoC Architectures.

- GitHub: [@manoraj-dev](https://github.com/manoraj-dev)

---

*This repository is maintained as a technical portfolio documenting practical RTL design, simulation, verification, and synthesis experience.*

