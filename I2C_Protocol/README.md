# I2C Protocol – Master and Slave Design & Verification

## 1. Project Overview

This project implements an **I2C (Inter-Integrated Circuit) communication protocol** using Verilog HDL. It consists of an I2C Master and Slave architecture supporting bidirectional serial communication over a shared two-wire interface.

The design demonstrates master-controlled communication, slave addressing, data transmission, data reception, and acknowledgment handling.

The design is simulated using **Xezim** and verified through waveform analysis using **GTKWave**. RTL synthesis is performed using **Yosys**.

## 2. Design Specifications

| Parameter | Specification |
|---|---|
| Protocol | I2C |
| Architecture | Master–Slave |
| System Clock | 50 MHz |
| SCL Frequency | 100 kHz |
| Slave Address | 7'h50 |
| Data Width | 8 bits |
| Communication | Serial, Bidirectional |
| SDA / SCL | Open-drain interface |
| Simulation | Xezim |
| Waveform Viewer | GTKWave |
| Synthesis | Yosys |

## 3. Key Features

- I2C Master and Slave RTL implementation.
- 7-bit slave address recognition.
- Single-byte WRITE operation.
- Single-byte READ operation.
- START and STOP condition generation and detection.
- ACK and NACK handling.
- MSB-first data transmission.
- Open-drain SDA and SCL interface.
- Internal slave register for data storage.
- Simulation-based functional verification.

## 4. I2C Architecture

The design consists of the following modules:

**I2C Master**
- Generates the SCL clock.
- Generates START and STOP conditions.
- Transmits the 7-bit slave address and R/W bit.
- Sends data during WRITE operations.
- Receives data during READ operations.
- Handles acknowledgment signals.

**I2C Slave**
- Detects START and STOP conditions.
- Identifies its assigned slave address.
- Decodes the R/W control bit.
- Receives and stores incoming data.
- Transmits stored data during READ operations.
- Generates ACK/NACK responses.

## 5. I2C Communication Operations

### WRITE Operation
1. Master generates the START condition.
2. Master transmits the 7-bit slave address.
3. Master sends the WRITE bit (0).
4. Slave verifies the address and generates ACK.
5. Master transmits 8-bit data.
6. Slave receives and stores the data.
7. Slave generates ACK.
8. Master generates the STOP condition.

### READ Operation
1. Master generates the START condition.
2. Master transmits the 7-bit slave address.
3. Master sends the READ bit (1).
4. Slave verifies the address and generates ACK.
5. Slave transmits the stored 8-bit data.
6. Master receives the data and acknowledges it.
7. Master generates the STOP condition.

## 6. Project Directory Structure

```text
I2C_Protocol/
│
├── src/
│   ├── dut.v
│   ├── include.vh
│   ├── master_i2c.v
│   └── slave_i2c.v
│
├── tb/
│   └── tb_top.v
│
├── scripts/
│   ├── lint.sh
│   ├── sim.sh
│   ├── syn.sh
│   ├── yosys_lint.ys
│   └── yosys_synth.ys
│
└── run/
    └── Makefile
```

## 7. Simulation and Verification

The design is simulated using Xezim.

The testbench verifies:
- I2C START and STOP conditions.
- Slave address recognition.
- Data transmission and reception.
- ACK/NACK responses.
- Successful WRITE and READ operations.

The waveform is inspected using GTKWave to verify SDA and SCL transitions, data transfer, and acknowledgment timing.

## 8. Synthesis

RTL synthesis is performed using Yosys.

The synthesis flow includes:
1. Reading Verilog source files.
2. Checking module hierarchy.
3. Converting RTL processes into logic.
4. Performing synthesis optimization.
5. Generating the synthesized netlist.
6. Reviewing synthesis statistics.

## 9. Tools Used

| Tool | Purpose |
|---|---|
| Verilog HDL | RTL Design |
| Xezim | Compilation and Simulation |
| GTKWave | Waveform Analysis |
| Yosys | RTL Synthesis |
| Ubuntu / WSL | Development Environment |
| Git & GitHub | Version Control |

## 10. Learning Outcomes

- Understanding the I2C serial communication protocol.
- Implementing Master–Slave communication.
- Understanding START, STOP, ACK and NACK conditions.
- Designing serial data transmission and reception logic.
- Verifying protocol functionality using simulation waveforms.
- Performing RTL synthesis using Yosys.

---

**Project:** I2C Protocol – Master and Slave Design & Verification

**Language:** Verilog HDL

**Repository:** Verilog RTL Design and Testbenches
