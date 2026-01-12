# Simulation Results Organization

This directory contains all simulation results generated during the gem5 assignment analysis, organized by analysis type.

## Directory Structure

### 1. CPU Model Comparison (`cpu_comparison/`)
Contains simulation results for comparing different CPU models:
- `atomic_results/` - AtomicSimpleCPU simulation outputs  
- `timing_results_new/` - TimingSimpleCPU simulation outputs
- `minor_results_new/` - MinorCPU simulation outputs

**Usage**: These results answer Questions 1-2 about CPU model performance characteristics and differences.

### 2. Frequency Scaling Analysis (`frequency_analysis/`)
Contains MinorCPU simulation results at different frequencies:
- `minor_1ghz_results/` - 1 GHz frequency simulation
- `minor_2ghz_results/` - 2 GHz frequency simulation  
- `minor_4ghz_results/` - 4 GHz frequency simulation

**Usage**: These results answer Question 3 about frequency scaling impact on performance.

### 3. Memory Technology Analysis (`memory_analysis/`)
Contains MinorCPU simulation results with different memory technologies:
- `minor_ddr3_1600_results/` - DDR3-1600 memory simulation
- `minor_ddr3_2133_results/` - DDR3-2133 memory simulation

**Usage**: These results answer Question 4 about memory technology impact on performance.

### 4. SPEC CPU Benchmarks (`spec_benchmarks/`)
Contains SPEC CPU2006 benchmark simulation results:
- `spec_results/` - Standard configuration SPEC results
- `spec_results_1ghz/` - SPEC results at 1 GHz frequency
- `spec_results_4ghz/` - SPEC results at 4 GHz frequency
- `spec_results_ddr3_2133/` - SPEC results with DDR3-2133 memory

**Usage**: These results answer Question 5 about realistic benchmark performance evaluation.

### 5. Hello World Program (`hello_world/`)
Contains basic hello world program simulation results:
- `atomic_hello_results/` - AtomicSimpleCPU hello world
- `timing_hello_results/` - TimingSimpleCPU hello world  
- `minor_hello_results/` - MinorCPU hello world
- `hello_result/` - Basic hello world simulation

**Usage**: Baseline validation results to verify simulator setup and configuration.

### 6. Custom Programs (`custom_programs/`)
Contains simulation results for custom benchmark programs:
- `sum_atomic_results/` - Sum program with AtomicSimpleCPU
- `sum_program_results/` - Sum program with various configurations
- `minimal_sum_results/` - Minimal sum program results

**Usage**: Results from our custom sum and fibonacci programs used for detailed analysis.

### 7. Additional Results (`results/`, `m5out/`)
Contains additional simulation outputs and gem5 working directories:
- `results/` - General results directory with various experiment outputs
- `m5out/` - Latest gem5 output directory

## File Format Information

Each simulation directory typically contains:
- `config.ini` - Complete gem5 configuration used for simulation
- `config.json` - JSON format configuration 
- `stats.txt` - Detailed simulation statistics
- `fs/` - Filesystem-related outputs (if applicable)
- `citations.bib` - Bibliography references for gem5 components used

## Analysis Scripts Reference

The simulation results in this directory are analyzed by scripts in `../scripts/`:
- `run_cpu_comparison.sh` - Processes CPU comparison results
- `analyze_frequency.sh` - Analyzes frequency scaling results  
- `analyze_memory.sh` - Processes memory technology results
- `comprehensive_benchmark.sh` - Analyzes SPEC benchmark results

## Cross-References

All results directories correspond to specific sections in the main assignment documentation:
- See `../documentation/ASSIGNMENT_README.md` for detailed analysis using these results
- See `../code/` for source programs that generated these results
- See `../scripts/` for automation scripts that collected these results

## Result Reproducibility

To reproduce any of these results:
1. Use the corresponding source code from `../code/`
2. Run the appropriate analysis script from `../scripts/`
3. Ensure gem5 environment matches configuration in `config.ini` files

---
*Generated as part of gem5 Computer Architecture Assignment - January 2025*