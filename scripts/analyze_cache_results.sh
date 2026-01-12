#!/bin/bash

#
# CACHE RESULTS ANALYSIS SCRIPT - gem5 Computer Architecture Assignment
#
# Αρχείο: analyze_cache_results.sh  
# Σκοπός: Detailed performance analysis για cache design exploration results
#
# Περιγραφή:
#   Αυτό το script αναλύει τα αποτελέσματα από cache design exploration
#   και εξάγει λεπτομερείς μετρικές performance για κάθε configuration.
#   Υπολογίζει cache miss rates, CPI improvements, και memory efficiency.
#
# Προαπαιτούμενα:
#   - Εκτέλεση design_exploration.sh πρώτα
#   - Ύπαρξη design_exploration/ directory με results
#   - gem5 stats.txt files σε κάθε configuration subdirectory
#
# Χρήση:
#   chmod +x analyze_cache_results.sh
#   ./analyze_cache_results.sh
#
# Μετρικές που υπολογίζει:
#   - CPI (Cycles Per Instruction) για κάθε configuration
#   - L1 Data Cache miss rate
#   - L1 Instruction Cache miss rate  
#   - L2 Cache miss rate
#   - Overall cache performance improvements
#   - Memory access efficiency
#
# Αποτελέσματα:
#   - cache_analysis.txt: Λεπτομερή analysis results
#   - Console output: Συγκριτικά αποτελέσματα
#   - Performance ranking ανά configuration
#
# Συγγραφέας: gem5 Assignment Team
# Ημερομηνία: January 2025
# Έκδοση: 1.0
#

cd /Users/dimitris/gem5

echo "=== DESIGN EXPLORATION DETAILED ANALYSIS ===" > cache_analysis.txt
echo "" >> cache_analysis.txt

analyze_config() {
    local config=$1
    local dir="design_exploration/bzip2_config_$config"
    
    echo "Configuration $config Analysis:" >> cache_analysis.txt
    
    # Get CPI
    local cpi=$(grep "system\.cpu\.cpi" $dir/stats.txt | awk '{print $2}')
    echo "  CPI: $cpi" >> cache_analysis.txt
    
    # Calculate L1D miss rate
    local l1d_hits=$(grep "system\.cpu\.dcache\.overallHits::total" $dir/stats.txt | awk '{print $2}')
    local l1d_misses=$(grep "system\.cpu\.dcache\.overallMisses::total" $dir/stats.txt | awk '{print $2}')
    local l1d_total=$((l1d_hits + l1d_misses))
    local l1d_miss_rate=$(echo "scale=4; $l1d_misses / $l1d_total * 100" | bc)
    echo "  L1D Miss Rate: ${l1d_miss_rate}% ($l1d_misses/$l1d_total)" >> cache_analysis.txt
    
    # Calculate L1I miss rate  
    local l1i_hits=$(grep "system\.cpu\.icache\.overallHits::total" $dir/stats.txt | awk '{print $2}')
    local l1i_misses=$(grep "system\.cpu\.icache\.overallMisses::total" $dir/stats.txt | awk '{print $2}')
    local l1i_total=$((l1i_hits + l1i_misses))
    local l1i_miss_rate=$(echo "scale=4; $l1i_misses / $l1i_total * 100" | bc)
    echo "  L1I Miss Rate: ${l1i_miss_rate}% ($l1i_misses/$l1i_total)" >> cache_analysis.txt
    
    # Calculate L2 miss rate
    local l2_hits=$(grep "system\.l2\.overallHits::total" $dir/stats.txt | awk '{print $2}')
    local l2_misses=$(grep "system\.l2\.overallMisses::total" $dir/stats.txt | awk '{print $2}')
    local l2_total=$((l2_hits + l2_misses))
    local l2_miss_rate=$(echo "scale=4; $l2_misses / $l2_total * 100" | bc)
    echo "  L2 Miss Rate: ${l2_miss_rate}% ($l2_misses/$l2_total)" >> cache_analysis.txt
    
    echo "" >> cache_analysis.txt
}

echo "Configuration Details:" >> cache_analysis.txt
echo "0: Baseline (32/32KB L1, 2MB L2 8-way)" >> cache_analysis.txt
echo "1: Large L2 (32/32KB L1, 4MB L2 16-way)" >> cache_analysis.txt
echo "2: Large L1 (64/64KB L1 4-way, 2MB L2 8-way)" >> cache_analysis.txt  
echo "3: Balanced (64/64KB L1 4-way, 4MB L2 16-way)" >> cache_analysis.txt
echo "" >> cache_analysis.txt

# Analyze each configuration
for i in 0 1 2 3; do
    analyze_config $i
done

echo "Performance Summary:" >> cache_analysis.txt
echo "Config | CPI      | Improvement | L1D Miss% | L1I Miss% | L2 Miss%" >> cache_analysis.txt
echo "-------|----------|-------------|-----------|-----------|----------" >> cache_analysis.txt

for i in 0 1 2 3; do
    local dir="design_exploration/bzip2_config_$i"
    local cpi=$(grep "system\.cpu\.cpi" $dir/stats.txt | awk '{print $2}')
    local improvement=$(echo "scale=2; (1.728388 - $cpi) / 1.728388 * 100" | bc)
    
    # Calculate miss rates
    local l1d_hits=$(grep "system\.cpu\.dcache\.overallHits::total" $dir/stats.txt | awk '{print $2}')
    local l1d_misses=$(grep "system\.cpu\.dcache\.overallMisses::total" $dir/stats.txt | awk '{print $2}')
    local l1d_miss_rate=$(echo "scale=2; $l1d_misses / ($l1d_hits + $l1d_misses) * 100" | bc)
    
    local l1i_hits=$(grep "system\.cpu\.icache\.overallHits::total" $dir/stats.txt | awk '{print $2}')
    local l1i_misses=$(grep "system\.cpu\.icache\.overallMisses::total" $dir/stats.txt | awk '{print $2}')
    local l1i_miss_rate=$(echo "scale=2; $l1i_misses / ($l1i_hits + $l1i_misses) * 100" | bc)
    
    local l2_hits=$(grep "system\.l2\.overallHits::total" $dir/stats.txt | awk '{print $2}')
    local l2_misses=$(grep "system\.l2\.overallMisses::total" $dir/stats.txt | awk '{print $2}')
    local l2_miss_rate=$(echo "scale=2; $l2_misses / ($l2_hits + $l2_misses) * 100" | bc)
    
    printf "%6s | %8s | %9s%% | %8s%% | %8s%% | %7s%%\n" $i $cpi $improvement $l1d_miss_rate $l1i_miss_rate $l2_miss_rate >> cache_analysis.txt
done

echo "" >> cache_analysis.txt
echo "Analysis complete! Check cache_analysis.txt"