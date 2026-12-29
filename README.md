# ATTENZA — RTL-Based Scaled Dot-Product Attention Accelerator

**ATTENZA** is a Verilog RTL implementation of a simplified scaled dot-product attention accelerator, designed to explore the hardware architecture behind the attention mechanism used in Transformer models.

The project implements attention computation as a sequence of hardware modules, covering dot-product calculation, score scaling, softmax approximation, and weighted-sum generation.

## Overview

The attention mechanism computes:

\[
Attention(Q,K,V)=softmax\left(\frac{QK^T}{\sqrt{d_k}}\right)V
\]

ATTENZA implements a simplified hardware version of this computation using synthesizable Verilog RTL.

The design processes four-element vectors and three Key-Value pairs, producing a four-element attention output.

## Architecture

The design is divided into seven functional RTL modules:

| Module | Description |
|---|---|
| `mac_unit` | Performs multiply-accumulate operations. |
| `dot_product_engine` | Computes the dot product between Query and Key vectors. |
| `scaling_unit` | Scales the dot-product score. |
| `multi_score_engine` | Computes attention scores for multiple Key vectors. |
| `softmax_unit` | Converts scores into normalized attention weights using a LUT-based approximation. |
| `weighted_sum_engine` | Computes the weighted sum of Value vectors. |
| `attention_top` | Integrates the modules into the complete attention datapath. |

## Design Specifications

- **HDL:** Verilog
- **Development tool:** AMD Xilinx Vivado 2026.1
- **Target FPGA:** Xilinx Artix-7 `xc7a35tftg256-1`
- **Design type:** RTL-based digital hardware accelerator
- **Vector dimension:** 4
- **Number of Key-Value pairs:** 3
- **Scaling:** Fixed division by 2 for the selected configuration
- **Softmax:** LUT-based approximation
- **Arithmetic:** Simplified fixed-width integer arithmetic

## Verification

Each functional module was tested using a dedicated Verilog testbench. The integrated design was also verified through a top-level testbench.

**Verification status: All implemented module and integration testbench checks passed.**

The top-level simulation produced the following output:

| Output | Simulated value |
|---|---:|
| Output 0 | 7 |
| Output 1 | 8 |
| Output 2 | 9 |
| Output 3 | 10 |
| Done | 1 |

Seven testbenches are included in the repository to support module-level and integrated functional verification.

## Synthesis

The RTL design was synthesized using Vivado for the selected Xilinx Artix-7 target.

Reported synthesis resource utilization:

| Resource | Utilization |
|---|---:|
| LUTs | 2,755 |
| Flip-Flops | 135 |
| Block RAM | 0 |
| DSP | 0 |

These figures represent reported synthesis results for this configuration, not a routed implementation.

## Project Structure

```text
ATTENZA/
├── rtl/
│   ├── mac_unit.v
│   ├── dot_product_engine.v
│   ├── scaling_unit.v
│   ├── multi_score_engine.v
│   ├── softmax_unit.v
│   ├── weighted_sum_engine.v
│   └── attention_top.v
├── tb/
│   ├── mac_unit_tb.v
│   ├── dot_product_engine_tb.v
│   ├── scaling_unit_tb.v
│   ├── multi_score_engine_tb.v
│   ├── softmax_unit_tb.v
│   ├── weighted_sum_engine_tb.v
│   └── attention_top_tb.v
├── constraints/
│   └── attenza_timing.xdc
└── README.md
```

## Current Scope and Limitations

This project is a simplified hardware implementation intended to demonstrate the RTL design of an attention computation.

Current limitations include:

- Fixed vector dimension and number of Key-Value pairs.
- Approximate LUT-based softmax rather than floating-point softmax.
- Fixed scaling configuration.
- Simplified fixed-width arithmetic.
- No complete Transformer architecture or trained neural network.

## Future Scope

Potential extensions include configurable vector dimensions, scalable sequence lengths, improved numerical precision, memory interfaces, and multi-head attention support.

## Author

**Nivetha Mohanraj**

B.E. VLSI Design and Technology  
Interested in RTL Design, Digital Design, and ASIC Design.

---

*ATTENZA — Exploring Transformer Attention Through RTL Design.*
