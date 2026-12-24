# FPGA-Based Smart Parking Management and Slot Monitoring System

## Overview

A four-slot parking occupancy monitoring system implemented using Verilog HDL on the Vicharak Shrike Lite development board featuring the Renesas ForgeFPGA SLG47910V.

The project demonstrates FPGA-based synchronous digital logic for processing vehicle entry and exit events, maintaining parking occupancy, and displaying slot availability through LED indicators.

Push buttons are used to simulate vehicle entry, exit, and reset events.

## Hardware Platform

- Vicharak Shrike Lite FPGA Development Board
- Renesas ForgeFPGA SLG47910V
- Push-button inputs for Entry, Exit, and Reset
- LED indicators for parking occupancy and status

## Development Tools

- Verilog HDL
- ForgeFPGA Workshop / Go Configure Software Hub
- Icarus Verilog
- GTKWave
- Thonny MicroPython

## Design Architecture

Push-Button Inputs → Two-Stage Synchronization → Debouncing → Rising-Edge Detection → Occupancy Counter → LED Output Logic

## Functional Description

- **Entry:** Increments occupancy when a valid entry event occurs and the parking capacity is below four.
- **Exit:** Decrements occupancy when a valid exit event occurs and occupancy is greater than zero.
- **Reset:** Clears the occupancy count.
- **Slot Indicators:** Four LEDs represent occupied parking slots.
- **Available Indicator:** Indicates whether parking capacity is available.
- **Full Indicator:** Indicates when all four parking slots are occupied.

## Key Technical Features

- Synchronous RTL design using Verilog HDL.
- Two-stage flip-flop synchronizers for external button inputs.
- Independent debounce counters for Entry, Exit, and Reset.
- Rising-edge detection for single-event button processing.
- Bounded 3-bit occupancy counter.
- Overflow and underflow protection.
- Combinational LED output decoding.
- FPGA I/O assignment using ForgeFPGA I/O Planner.

## Verification and Testing

The design includes a Verilog testbench that generates a clock, applies reset, and simulates Entry and Exit button operations.

Icarus Verilog is used for RTL simulation, while GTKWave is used to inspect signal transitions, occupancy behaviour, and LED outputs.

The design was also programmed onto the FPGA development board and tested using physical push buttons and LED indicators.

## Repository Structure

```text
fpga-smart-parking-system/
├── src/
│   └── main.v
├── sim/
│   └── smart_parking_tb.vt
├── simulation/
│   └── gtkwave_waveform.png
├── hardware/
│   └── hardware_setup.jpg
├── README.md
└── .gitignore
```

## Future Enhancements

- IR or ultrasonic sensor integration for automatic vehicle detection.
- LCD or seven-segment display for occupancy indication.
- Expansion to multi-level parking facilities.
- Centralized parking-status monitoring.

## Learning Outcomes

Practical experience in RTL design, Verilog HDL, FPGA configuration, synchronous logic, input synchronization, debouncing, functional simulation, waveform analysis, and hardware debugging.