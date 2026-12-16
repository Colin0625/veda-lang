# Veda

Veda is an experimental, compiled systems programming language being bootstrapped from handwritten x86-64 assembly.

The long-term goal of Veda is to provide native performance, explicit memory control, and compile-time safety guarantees, with a particular emphasis on deterministic, low-latency computing.

## Current State

Veda is in its early stages of development. The bootstrap compiler is written entirely in x86-64 assembly, targets Linux, and generates native assembly code.

## Project Goals

- Fully self-hosted compiler
- Zero-cost abstractions
- Compile-time memory safety
- Explicit control over memory and hardware
- Compiler-enforced execution constraints
- Predictable performance for latency-critical systems

Veda is under active development and is not yet intended for production use.