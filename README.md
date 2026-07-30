# BFLOAT16

# BFloat16 ALU on FPGA (Basys 3)

This repository contains my Verilog HDL implementation of a 16-bit Brain Floating Point (BFloat16) Arithmetic Logic Unit. I built and deployed this on a Digilent Basys 3 (Artix-7) FPGA as part of my core digital systems laboratory coursework at IIT Bhubaneswar. 

Instead of just doing basic binary math, I designed this architecture to handle strict IEEE-754 floating-point edge cases, which are critical for AI and machine learning hardware accelerators.

## Hardware Features & Edge Cases Handled

* Tie-to-Even Rounding (GRS Logic):
    Simple rounding introduces positive statistical drift in neural networks. I implemented Guard, Round, and Sticky (GRS)       bits during mantissa alignment to strictly enforce IEEE-754 "Round-to-Nearest-Even" logic.
* Hardware Exception Bypassing:
   A dedicated exception module pre-checks inputs. If it detects `Infinity` or `NaN`, it flags the operation and physically bypasses the arithmetic cores and normalizer so the hardware doesn't underflow.
* Subnormal Numbers (Gradual Underflow):
   The unpacker module detects when the exponent is `0x00` and dynamically swaps the hidden bit from `1` to `0`, allowing    numbers to gradually underflow rather than dropping off a mathematical cliff to zero.
* Zero-Bypass Normalization:
   I added logic to detect a pure-zero arithmetic result, safely stopping the normalizer's left-shift loop to prevent infinite shifting and exponent underflow.
* Custom Display Multiplexing:
   Includes a custom clock divider that steps the 100MHz onboard clock down to 1kHz to smoothly drive the 4-digit 7-segment display via persistence of vision.

## Physical Board Mapping

The ALU is fully integrated with the Basys 3 physical interface. You load the 16-bit numbers using the 16 slide switches and latch them into internal registers using the push buttons.

| Basys 3 Component | Function |

| Switches [13:0] | Data Input (Lower 14 bits of the BFloat16 number) |
| Switches [15:14] | Opcode (`01` = SUB, `10` = ADD, `11` = MUL) |
| Button Center (btnC) | Global Hardware Reset |
| Button Up (btnU) | Latch Switch Data into Register A |
| Button Down (btnD) | Latch Switch Data into Register B |
| 7-Segment Display | Final 16-bit Hexadecimal Output |
| LED [2] | Sign Flag |
| LED [1] | Zero Flag |
| LED [0] | Exception Flag (Infinity / NaN detected) |

## Repository Structure

* `mainboard.v` - Top-level module handling physical routing and opcode multiplexing.
* `pipo.v` - Parallel-In-Parallel-Out registers for staging operand inputs.
* `unpacker.v` - Extracts Sign, Exponent, and Mantissa, handling the hidden bit injection.
* `exceptionalcases.v` - Pre-computation watchdog that flags NaN and Infinity.
* `largenumberalongwithexpadjuster.v` - Aligns decimal points via right-shifting before addition.
* `grs.v` - Applies the Tie-to-Even rounding logic to the shifted mantissa.
* `addition.v` & `subtraction.v` - 9-bit arithmetic cores (handles exact cancellation to +0.0).
* `multiplication.v` - Fractional multiplier that applies the 127 exponent bias correction.
* `normalizer.v` - Dynamically left/right shifts the math results back into standard `1.M` notation.
* `clkdiv.v` & `bfloat16tohex.v` - UI controllers for multiplexing the 7-segment display.
* `mainboard_tb.v` - Full testbench simulating physical switch inputs and opcodes.

## How to Test on Hardware

If you flash this to a Basys 3, here are the edge-case test vectors I use to verify the pipeline. Input the Hex values via the switches, set the opcode, and press the corresponding button.

| Test Case | Reg A | Reg B | Opcode (`[15:14]`) | Expected Display | What it proves |
| :--- | :--- | :--- | :--- | :--- | :--- |
| Addition | `3F80` (1.0) | `3F80` (1.0) | `10` (ADD) | `4000` (2.0) | Normalizer right-shift overflow handling. |
| Multiplication| `3FC0` (1.5) | `3FC0` (1.5) | `11` (MUL) | `4010` (2.25) | Exponent bias correction & fractional math. |
| Exact Cancel | `4000` (2.0) | `4000` (2.0) | `01` (SUB) | `0000` (+0.0) | Zero-bypass logic works (Zero LED turns on). |
| Neg. Transition| `BF80` (-1.0)| `4000` (2.0) | `10` (ADD) | `3F80` (1.0) | Magnitude comparator correctly assigns the sign. |
| Inf. Exception| `7F80` (+Inf)| `4000` (2.0) | `10` (ADD) | `7F80` (+Inf) | Arithmetic cores are bypassed (Inf LED turns on). |
| High Precision| `3DCD` (0.1) | `3C24` (0.01)| `11` (MUL) | `3A83` (0.001)| Validates precision limits and negative exponents. |
