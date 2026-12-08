
# Functional Evaluation of Universal Circuit Obfuscation

**A UVM-Based Framework for Comparing Configuration-Key Similarity and Functional Correctness**

**Research Project:** Preliminary Research Investigation  
**Author:** Md Reajul Karim Hridoy  
**Research Area:** Hardware Security | Logic Obfuscation | Functional Verification  
**Date:** November 2026

---

## 1. Overview

Universal Circuit (UC)-based hardware obfuscation uses a programmable circuit structure whose configuration bitstream determines the implemented functionality.

An important question in evaluating these architectures is whether recovering the original configuration key necessarily means recovering the original circuit functionality.

These two objectives are not always equivalent. A candidate configuration may differ significantly from the reference configuration while preserving the same input-output behavior. Conversely, changing a single functionally significant configuration bit may introduce substantial functional errors.

This project investigates the relationship between configuration-key recovery accuracy and functional correctness through a SystemVerilog/UVM-based evaluation framework.

**Research Question:**

How well does configuration-key recovery accuracy represent functional recovery in Universal Circuit-based hardware obfuscation?

## 2. Motivation and Research Background

This work is motivated by the research paper:

**"Security Analysis of Universal Circuits as a Mechanism for Hardware Obfuscation"**

by Abideen, Garg, Pileggi, and Pagliarini (2026).

The reference paper evaluates UC-based obfuscation against several attack methodologies, including SAT, AppSAT, ATPG-guided SAT, SMT, D-DIP, cyclic-SAT (Icy), and oracle-less attacks.

A UC fabric is designed to support worst-case functionality, meaning some programming bits may be don't-cares for a particular target circuit.

Therefore, the percentage of configuration bits matching the reference bitstream may not accurately represent whether an attacker has recovered the original circuit's behavior.

My investigation explores this distinction by measuring configuration similarity and functional correctness as separate evaluation dimensions.

**This project does not claim to break Universal Circuit-based obfuscation. It proposes a complementary functional-evaluation approach.**

## 3. Research Objectives

- Develop a functional-evaluation framework for UC-based hardware obfuscation.
- Compare configuration-key similarity with circuit-level functional correctness.
- Investigate the impact of modifying different configuration fields.
- Measure key Hamming distance, key-bit accuracy, and output error rate.
- Independently cross-check SystemVerilog results against a Python model.
- Establish a foundation for evaluating configurations recovered through realistic attack methodologies.

## 4. Experimental Architecture

The current implementation uses a demonstration programmable LUT-based fabric developed in SystemVerilog.

### DUT Architecture

| Component | Configuration |
|---|---|
| Primary inputs | 7 |
| LUT nodes | 16 |
| LUT structure | Two-input LUT |
| Primary outputs | 4 |
| Configuration key | 244 bits |
| Target benchmark | ISCAS'89 s27 |
| Input combinations | 128 |

Each LUT selects two signals from the primary inputs or previously evaluated LUT outputs. Its four truth-table bits define the Boolean function.

Four five-bit output selectors determine which internal signals drive the primary outputs.

The target s27 function is represented as a one-frame combinational mapping:

- Seven inputs: Four primary inputs and three present-state bits.
- Four outputs: Three next-state bits and one primary output.

### UVM Verification Environment

The verification environment includes:

- **Sequence:** Generates input vectors and candidate configurations.
- **Driver:** Applies input vectors and configuration keys to the DUT.
- **Monitor:** Observes DUT activity and outputs.
- **Golden Reference Model:** Calculates expected outputs for the target function.
- **Scoreboard:** Compares expected and observed outputs and records mismatches.
- **Python Cross-Check:** Independently verifies the reported experimental statistics.

All 128 possible seven-bit input combinations are evaluated for each candidate configuration.

<img width="2400" height="1450" alt="uc_framework_architecture" src="https://github.com/user-attachments/assets/c6d48284-10df-4626-9cf6-91f3832309e5" />

## 5. Candidate Configuration Generation

To investigate the relationship between key similarity and functional correctness, several controlled candidate configurations are generated.

The experiments include:

1. **Randomized Don't-Care Fields:** Modify unused configuration fields while preserving the demonstrated circuit's behavior.
2. **Dead-LUT Modification:** Modify a LUT that does not affect the primary outputs.
3. **Active-LUT Modification:** Modify configuration bits belonging to functionally active LUTs.
4. **Output-Selector Changes:** Modify output selection fields to investigate their impact on circuit functionality.
5. **Random Key Mutations:** Introduce random changes to configuration bits and evaluate the resulting behavior.

These experiments help identify how the location and functional significance of modified configuration bits affect circuit behavior.

## 6. Evaluation Metrics

Three metrics are used to evaluate each candidate configuration.

### 6.1 Key Hamming Distance (KHD)

The number of configuration bits that differ between a candidate key and the reference key.

### 6.2 Key-Bit Accuracy (KBA)

The fraction of configuration bits that match the reference key.

For a 244-bit configuration key:

KBA = 1 - (KHD / 244)

### 6.3 Output Error Rate (OER)

The fraction of the 128 input vectors for which at least one output bit differs from the golden reference.

OER = Mismatching input vectors / 128

An OER of 0 indicates that the candidate configuration produces the same outputs as the reference for all tested input combinations.

An OER of 1 indicates that all tested input vectors produce at least one incorrect output.

## 7. Experimental Results

The following table summarizes representative experimental results across the complete 128-vector input space.

| Candidate Configuration | Key-Bit Errors | KBA | OER | Functional Result |
|---|---:|---:|---:|---|
| Reference Key | 0 | 100.00% | 0.0000 | Equivalent |
| Randomized Don't-Care A | 51 | 79.10% | 0.0000 | Equivalent |
| Randomized Don't-Care B | 46 | 81.15% | 0.0000 | Equivalent |
| Randomized Don't-Care C | 49 | 79.92% | 0.0000 | Equivalent |
| Dead-LUT Modification | 1 | 99.59% | 0.0000 | Equivalent |
| Active-LUT Modification A | 1 | 99.59% | 0.8281 | Not equivalent |
| Active-LUT Modification B | 1 | 99.59% | 0.1719 | Not equivalent |
| Output-Selector Swap | 10 | 95.90% | 0.3594 | Not equivalent |
| Random Mutation A | 1 | 99.59% | 0.0625 | Not equivalent |
| Random Mutation B | 2 | 99.18% | 0.0000 | Equivalent |
| 122-bit Mutation | 122 | 50.00% | 1.0000 | Not equivalent |

<img width="877" height="477" alt="image" src="https://github.com/user-attachments/assets/8de76b02-d821-4882-b71b-de959cdd7637" />

### Key Observations

**1. High key similarity does not guarantee functional equivalence.**

An active-LUT modification with only one changed configuration bit achieved 99.59% key-bit accuracy but produced an output error rate of 82.81%.

**2. Substantial key differences can coexist with equivalent behavior.**

A randomized don't-care configuration with 51 differing bits achieved only 79.10% key-bit accuracy while preserving the reference circuit's outputs across all 128 input combinations.

**3. The location of a modified bit matters.**

Changing a bit in an unused configuration field or a dead LUT can preserve functionality, whereas changing an active configuration bit can introduce significant output errors.

**4. Key-bit accuracy and functional correctness measure different properties.**

A 50% key-bit accuracy result does not, by itself, establish functional recovery or successful key recovery.

## 8. Independent Verification

To improve confidence in the experimental results, the SystemVerilog simulation results are compared against an independently developed Python model.

The cross-check verifies that:

- Both implementations evaluate the same candidate configurations.
- All 128 input combinations are considered.
- The calculated key-bit accuracy and output error rate agree.
- The reported experimental statistics are consistent between the two implementations.

The current investigation reports identical results between the SystemVerilog and Python implementations.

## 9. Limitations

This work is a preliminary demonstration framework, not an implementation of the actual EUG-based Universal Circuit evaluated in the reference paper.

The current limitations include:

- The experiments use a simplified programmable LUT-based fabric.
- Candidate configurations are synthetically generated rather than recovered through actual SAT, SMT, ATPG-based, or other attack procedures.
- The randomized don't-care experiment relies on six spare LUT nodes whose unused configuration fields are don't-cares by construction.
- The target benchmark is the small ISCAS'89 s27 circuit.
- The evaluation considers a one-frame combinational input-output mapping rather than full sequential behavior.
- Scalability to larger and more realistic circuit architectures has not yet been evaluated.

Consequently, these results should not be interpreted as evidence that the actual Universal Circuit evaluated in the reference paper is broken or vulnerable.

## 10. Future Research Directions

The next stages of this investigation will focus on:

1. Integrating the actual EUG-based Universal Circuit implementation into the verification framework, subject to access to the relevant RTL/netlist and configuration information.
2. Validating the reference configuration against the golden target circuit.
3. Evaluating candidate configurations recovered through applicable SAT, SMT, ATPG-based, or other attack methodologies.
4. Comparing key-bit accuracy with functional equivalence and output error rate for attack-recovered configurations.
5. Extending the methodology to larger designs and sequential circuits with appropriate temporal and state-based checks.

The broader objective is to establish a more meaningful evaluation approach that considers whether an attacker can reproduce the original circuit's functionality rather than relying exclusively on configuration-key similarity.

## 11. Project Repository and Technologies

### Technologies

- SystemVerilog
- Universal Circuit-based Obfuscation
- UVM
- Python
- Vivado XSIM 2025.2
- ISCAS'89 s27 Benchmark

### Repository

[**GitHub Repository – UC OER Harness**](https://github.com/hridoy7862/uc_oer_harness)

The repository contains:

- SystemVerilog demonstration DUT.
- UVM verification environment.
- Golden reference model.
- Python utilities and independent cross-check.
- Candidate-key generation scripts.
- Experimental configuration files.

## 12. Reference Paper

Abideen, Z., Garg, S., Pileggi, L., and Pagliarini, S. (2026).

**Security Analysis of Universal Circuits as a Mechanism for Hardware Obfuscation.**

[arXiv:2604.03396](https://arxiv.org/abs/2604.03396)

---

## Research Areas

Hardware Security | Universal Circuit Obfuscation | Logic Obfuscation | SystemVerilog | UVM | Functional Verification | Hardware IP Protection
