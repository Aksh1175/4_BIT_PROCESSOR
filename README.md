# 4-Bit Processor

## Overview

This project implements a simple **4-bit processor** using **Verilog**. It is designed to demonstrate the basic concepts of digital processor design, including instruction execution, arithmetic operations, and data movement.

## Features

* 4-bit data processing
* Basic Arithmetic Logic Unit (ALU)
* Simple instruction execution
* Register-based architecture
* Verilog RTL implementation
* Simulation and verification using a testbench

## Project Structure

```text
├── processor.v      # Top-level processor module
├── alu.v            # Arithmetic Logic Unit
├── register.v       # Register module
├── control.v        # Control unit
├── testbench.v      # Testbench for simulation
└── README.md
```

## Requirements

* Verilog simulator (e.g., Icarus Verilog, ModelSim, or Vivado)

## How to Run

1. Compile the Verilog files.
2. Run the testbench.
3. View the simulation waveform to verify processor operation.

## Applications

* Learning processor architecture
* Understanding Verilog RTL design
* Digital design and VLSI education

## Future Improvements

* Increase processor width to 8-bit or 16-bit
* Add more instructions
* Implement memory interface
* FPGA implementation
