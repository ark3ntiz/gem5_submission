#!/bin/bash

#
# DESIGN SPACE EXPLORATION SCRIPT - gem5 Computer Architecture Assignment
#
# Αρχείο: design_exploration.sh
# Σκοπός: Αυτοματοποιημένη εξερεύνηση design space για cache optimization
# 
# Περιγραφή:
#   Αυτό το script εκτελεί systematic parameter sweeping για cache configurations
#   με στόχο την εύρεση της βέλτιστης cache hierarchy για το bzip2 benchmark.
#   Εξερευνά διαφορετικούς συνδυασμούς L1 και L2 cache parameters.
#
# Χρήση:
#   chmod +x design_exploration.sh
#   ./design_exploration.sh
#
# Παράμετροι που εξερευνάται:
#   - L1 Data Cache sizes: 32KB, 64KB, 128KB
#   - L1 Instruction Cache sizes: 32KB, 64KB  
#   - L2 Cache sizes: 1MB, 2MB, 4MB
#   - Cache line sizes: 64B (default)
#   - Associativity: Διαφορετικές τιμές ανά configuration
#
# Constraints:
#   - L1 συνολικό μέγεθος ≤ 256KB
#   - L2 μέγεθος ≤ 4MB
#   - Target benchmark: bzip2 (baseline CPI: 1.69)
#
# Αποτελέσματα:
#   Δημιουργεί το directory design_exploration/ με:
#   - Subdirectory για κάθε configuration που δοκιμάζεται
#   - stats.txt, config.ini files για κάθε experiment
#   - Comparative analysis στο τέλος της εκτέλεσης
#
# Συγγραφέας: gem5 Assignment Team
# Ημερομηνία: January 2025
# Έκδοση: 1.0
#

# Design Space Exploration for Cache Optimization
# Target: bzip2 benchmark (CPI 1.69, high L2 miss rate 99.17%)

cd /Users/dimitris/gem5

echo "==================================================================="
echo "DESIGN SPACE EXPLORATION - CACHE OPTIMIZATION"
echo "==================================================================="
echo "Target Benchmark: bzip2 (baseline CPI: 1.69)"
echo "Optimization Goal: Minimize CPI through cache parameter tuning"
echo "Constraints: L1 total ≤ 256KB, L2 ≤ 4MB"
echo ""

# Clean up previous results
rm -rf design_exploration
mkdir -p design_exploration

# Base command template
BASE_CMD="./build/ARM/gem5.opt -d design_exploration"
SE_SCRIPT="configs/deprecated/example/se.py"
BZIP_CMD='-c "spec_cpu2006/401.bzip2/src/specbzip" -o "spec_cpu2006/401.bzip2/data/input.program 10"'
COMMON_PARAMS="--cpu-type=MinorCPU --caches --l2cache --cpu-clock=2GHz -I 100000000"
KERNEL_PARAM='--param system.cpu[0].workload[:].release="5.15.0"'

# Function to run benchmark with specific cache configuration
run_cache_config() {
    local config_id=$1
    local l1d_size=$2
    local l1i_size=$3
    local l2_size=$4
    local l1d_assoc=$5
    local l1i_assoc=$6
    local l2_assoc=$7
    local cacheline_size=$8
    
    local output_dir="design_exploration/bzip2_config_${config_id}"
    
    echo ""
    echo "==================================================================="
    echo "Running Configuration ${config_id}:"
    echo "L1D: ${l1d_size} (${l1d_assoc}-way), L1I: ${l1i_size} (${l1i_assoc}-way)"
    echo "L2: ${l2_size} (${l2_assoc}-way), Line: ${cacheline_size}B"
    echo "Output: $output_dir"
    echo "==================================================================="
    echo "Started at: $(date)"
    
    # Run benchmark
    $BASE_CMD $output_dir $SE_SCRIPT $COMMON_PARAMS \
        --l1d_size=$l1d_size --l1i_size=$l1i_size --l2_size=$l2_size \
        --l1d_assoc=$l1d_assoc --l1i_assoc=$l1i_assoc --l2_assoc=$l2_assoc \
        --cacheline_size=$cacheline_size \
        $BZIP_CMD $KERNEL_PARAM
    
    local exit_code=$?
    echo "Completed at: $(date)"
    
    if [ $exit_code -eq 0 ] && [ -f "$output_dir/stats.txt" ]; then
        echo "✅ SUCCESS: Configuration ${config_id}"
        echo "Quick stats:"
        grep -E "(system\.cpu\.cpi|overall_miss_rate)" "$output_dir/stats.txt" | head -4
    else
        echo "❌ ERROR: Configuration ${config_id} failed"
        return 1
    fi
    
    echo ""
}

echo "Design Space Reasoning:"
echo ""
echo "Based on Step 1 Analysis:"
echo "- bzip2 shows L2 miss rate of 99.17% → L2 capacity is bottleneck"
echo "- L1D miss rate 1.58%, L1I miss rate 0.31% → L1 caches adequate but can improve"
echo "- CPI 1.69 → room for improvement through cache optimization"
echo ""
echo "Parameter Selection Strategy:"
echo "1. L2 Cache: Focus on larger sizes (1-4MB) since 99% miss rate"
echo "2. L1 Caches: Modest increases within 256KB constraint"
echo "3. Associativity: Test higher values for conflict miss reduction"
echo "4. Cache Line: 64B optimal for most workloads, test 128B for bandwidth"
echo ""
echo "Excluded Configurations:"
echo "- Very small L1 caches (<16KB) - insufficient for modern workloads"
echo "- Very small L2 caches (<512KB) - inadequate for high miss rates"
echo "- Very high associativity (>16-way) - diminishing returns vs complexity"
echo "- Cache lines >128B - bandwidth waste for spatial locality patterns"
echo ""

read -p "Press Enter to start design exploration (Ctrl+C to cancel)..."

# Configuration Matrix Design
echo "Starting systematic cache exploration..."
echo ""

# Configuration 0: Baseline (current default)
run_cache_config 0 "32kB" "32kB" "2MB" 2 2 8 64

# Configuration 1: Larger L2 with higher associativity  
run_cache_config 1 "32kB" "32kB" "4MB" 2 2 16 64

# Configuration 2: Larger L1 caches, same L2
run_cache_config 2 "64kB" "64kB" "2MB" 4 4 8 64

# Configuration 3: Balanced L1 increase + L2 increase
run_cache_config 3 "64kB" "64kB" "4MB" 4 4 16 64

# Configuration 4: Maximum L1 within constraint
run_cache_config 4 "128kB" "128kB" "4MB" 8 8 16 64

# Configuration 5: Asymmetric L1 (larger data cache)
run_cache_config 5 "128kB" "64kB" "4MB" 8 4 16 64

# Configuration 6: Large cache line test
run_cache_config 6 "64kB" "64kB" "4MB" 4 4 16 128

# Configuration 7: Conservative improvement
run_cache_config 7 "48kB" "48kB" "3MB" 4 4 12 64

echo ""
echo "==================================================================="
echo "DESIGN EXPLORATION COMPLETED"
echo "==================================================================="
echo "Completed at: $(date)"
echo ""
echo "Configuration Summary:"
echo "0: Baseline (32/32KB L1, 2MB L2)"
echo "1: Large L2 (32/32KB L1, 4MB L2 16-way)"  
echo "2: Large L1 (64/64KB L1, 2MB L2)"
echo "3: Balanced (64/64KB L1, 4MB L2)"
echo "4: Max L1 (128/128KB L1, 4MB L2)"
echo "5: Asymmetric (128/64KB L1, 4MB L2)"
echo "6: Large line (64/64KB L1, 4MB L2, 128B line)"
echo "7: Conservative (48/48KB L1, 3MB L2)"
echo ""
echo "Next: Use read_results.sh to analyze results"