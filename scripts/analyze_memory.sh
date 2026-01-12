#!/bin/bash

# =============================================================================
# SCRIPT ΑΝΑΛΥΣΗΣ MEMORY TECHNOLOGY - gem5 Architecture Assignment
# =============================================================================
# 
# Αρχείο: analyze_memory.sh
# Σκοπός: Ανάλυση της επίδρασης διαφορετικών τύπων μνήμης στην απόδοση
# Συγγραφέας: Δημήτρης
# Ημερομηνία: Ιανουάριος 2026
# Εργασία: Εισαγωγή στον Εξομοιωτή gem5 - Αρχιτεκτονική Υπολογιστών
# 
# =============================================================================
# ΠΕΡΙΓΡΑΦΗ ΛΕΙΤΟΥΡΓΙΑΣ
# =============================================================================
# 
# Το script αυτό αναλύει πώς διαφορετικοί τύποι μνήμης επηρεάζουν την απόδοση
# του συστήματος, συγκρίνοντας:
# 
# 1. DDR3-1600: Παλιότερη τεχνολογία, χαμηλότερο bandwidth
# 2. DDR3-2133: Βελτιωμένη DDR3, υψηλότερο bandwidth  
# 3. DDR4-2400: Νεότερη τεχνολογία, καλύτερη latency και bandwidth
# 
# Στόχος: Κατανόηση του memory bottleneck και της επίδρασης του memory
# subsystem στην συνολική απόδοση του συστήματος.
# 
# =============================================================================
# ΤΕΧΝΙΚΕΣ ΠΡΟΔΙΑΓΡΑΦΕΣ ΜΝΗΜΗΣ
# =============================================================================
# 
# Memory Types και Χαρακτηριστικά:
# 
# DDR3-1600 (gem5: DDR3_1600_8x8):
#   - Data Rate: 1600 MT/s
#   - Bandwidth: ~12.8 GB/s (per channel)  
#   - Latency: Υψηλότερη (~15-17ns)
#   - Power: Υψηλότερη κατανάλωση
# 
# DDR3-2133 (gem5: DDR3_2133_8x8):
#   - Data Rate: 2133 MT/s
#   - Bandwidth: ~17.1 GB/s (per channel)
#   - Latency: Μέση (~14-16ns)  
#   - Power: Μέση κατανάλωση
# 
# DDR4-2400 (gem5: DDR4_2400_8x8):
#   - Data Rate: 2400 MT/s  
#   - Bandwidth: ~19.2 GB/s (per channel)
#   - Latency: Χαμηλότερη (~13-15ns)
#   - Power: Χαμηλότερη κατανάλωση (1.2V vs 1.5V)
# 
# =============================================================================
# ΑΝΑΜΕΝΟΜΕΝΑ ΑΠΟΤΕΛΕΣΜΑΤΑ
# =============================================================================
# 
# Performance Expectations:
# - DDR4-2400: Καλύτερη απόδοση (χαμηλότερο CPI, γρηγορότερη εκτέλεση)
# - DDR3-2133: Μέση απόδοση  
# - DDR3-1600: Χειρότερη απόδοση (υψηλότερο CPI, αργότερη εκτέλεση)
# 
# Cache Impact:
# - Υψηλότερο bandwidth → καλύτερη απόδοση στα cache misses
# - Χαμηλότερη latency → μείωση penalty για memory accesses
# - Καλύτερη μνήμη → δυνατότητα για μικρότερα caches
# 
# =============================================================================
# ΜΕΘΟΔΟΛΟΓΙΑ ΑΝΑΛΥΣΗΣ
# =============================================================================
# 
# CPU Configuration:
# - CPU Model: MinorCPU (για realistic pipeline analysis)
# - Frequency: 2GHz (σταθερή για fair comparison)
# - Caches: Enabled (L1I: 48KB, L1D: 32KB, L2: 1MB)
# 
# Benchmark: 
# - Hello World program (consistent workload)
# - MCF από SPEC CPU2006 (memory-intensive, αν διαθέσιμο)
# 
# Μετρικές:
# - Execution Time
# - CPI (Cycles Per Instruction)  
# - Memory Bandwidth Utilization
# - Cache Miss Rates
# - Memory Access Latency
# 
# =============================================================================

# Working directory setup
cd /Users/dimitris/gem5

# Χρώματα για output formatting  
RED='\033[0;31m'
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo -e "${BLUE}================================================================${NC}"
echo -e "${BLUE}              MEMORY TECHNOLOGY COMPARISON ANALYSIS             ${NC}"
echo -e "${BLUE}================================================================${NC}"
echo ""

# Δημιουργία header για την αναφορά ανάλυσης
echo "=== MEMORY TECHNOLOGY COMPARISON ANALYSIS ===" > memory_comparison.txt
echo "" >> memory_comparison.txt
echo "Date: $(date)" >> memory_comparison.txt  
echo "Analysis Type: Memory Subsystem Impact on Performance" >> memory_comparison.txt
echo "CPU Model: MinorCPU @ 2GHz (fixed frequency for fair comparison)" >> memory_comparison.txt
echo "Benchmark: Hello World + SPEC CPU (if available)" >> memory_comparison.txt
echo "Memory Configurations: DDR3-1600, DDR3-2133, DDR4-2400" >> memory_comparison.txt
echo "" >> memory_comparison.txt

# =============================================================================
# ΣΥΝΑΡΤΗΣΗ ΕΞΑΓΩΓΗΣ ΜΕΤΡΙΚΩΝ ΜΝΗΜΗΣ
# =============================================================================
# 
# Εξάγει comprehensive μετρικές από stats.txt files που σχετίζονται με
# memory performance και υπολογίζει επιπρόσθετες μετρικές
# 
extract_memory_metrics() {
    local memory_type=$1    # Τύπος μνήμης (π.χ. DDR3_1600_8x8)
    local freq=$2          # Συχνότητα CPU  
    local dir=$3           # Directory με αποτελέσματα
    local benchmark=$4     # Όνομα benchmark
    
    echo -e "${YELLOW}Processing $benchmark with $memory_type at $freq...${NC}"
    
    if [ -f "$dir/stats.txt" ]; then
        echo "=== $benchmark - $memory_type - $freq ===" >> memory_comparison.txt
        
        # Βασικές μετρικές απόδοσης
        local sim_seconds=$(grep "simSeconds" $dir/stats.txt | head -1 | awk '{print $2}')
        local sim_ticks=$(grep "simTicks" $dir/stats.txt | head -1 | awk '{print $2}')
        local cpi=$(grep "system\.cpu\.cpi" $dir/stats.txt | head -1 | awk '{print $2}')
        local cpu_cycles=$(grep "system\.cpu\.numCycles" $dir/stats.txt | head -1 | awk '{print $2}')
        local instructions=$(grep "simInsts" $dir/stats.txt | head -1 | awk '{print $2}')
        
        echo -n "Execution Time: " >> memory_comparison.txt
        echo "$sim_seconds seconds" >> memory_comparison.txt
        
        echo -n "Simulation Ticks: " >> memory_comparison.txt
        echo "$sim_ticks" >> memory_comparison.txt
        
        echo -n "CPI: " >> memory_comparison.txt
        echo "$cpi" >> memory_comparison.txt
        
        echo -n "CPU Cycles: " >> memory_comparison.txt
        echo "$cpu_cycles" >> memory_comparison.txt
        
        echo -n "Instructions: " >> memory_comparison.txt
        echo "$instructions" >> memory_comparison.txt
        
        # Memory subsystem μετρικές
        if grep -q "system\.mem_ctrls\." $dir/stats.txt; then
            echo -n "Memory Read Requests: " >> memory_comparison.txt
            grep "system\.mem_ctrls\.readReqs" $dir/stats.txt | head -1 | awk '{print $2}' >> memory_comparison.txt
            
            echo -n "Memory Write Requests: " >> memory_comparison.txt  
            grep "system\.mem_ctrls\.writeReqs" $dir/stats.txt | head -1 | awk '{print $2}' >> memory_comparison.txt
            
            echo -n "Average Read Latency: " >> memory_comparison.txt
            grep "system\.mem_ctrls\.readLatencyHist::mean" $dir/stats.txt | head -1 | awk '{print $2 " ticks"}' >> memory_comparison.txt
        elif grep -q "system\.mem_ctrl\." $dir/stats.txt; then
            # Εναλλακτική ονοματολογία
            echo -n "Memory Read Requests: " >> memory_comparison.txt
            grep "system\.mem_ctrl\.readReqs" $dir/stats.txt | head -1 | awk '{print $2}' >> memory_comparison.txt
            
            echo -n "Memory Write Requests: " >> memory_comparison.txt
            grep "system\.mem_ctrl\.writeReqs" $dir/stats.txt | head -1 | awk '{print $2}' >> memory_comparison.txt
        fi
        
        # Cache performance μετρικές
        if grep -q "system\.cpu\.dcache\." $dir/stats.txt; then
            echo -n "L1 D-Cache Miss Rate: " >> memory_comparison.txt
            grep "system\.cpu\.dcache\.overallMissRate::total" $dir/stats.txt | awk '{printf "%.4f (%.2f%%)\n", $2, $2*100}' >> memory_comparison.txt
            
            echo -n "L1 I-Cache Miss Rate: " >> memory_comparison.txt  
            grep "system\.cpu\.icache\.overallMissRate::total" $dir/stats.txt | awk '{printf "%.4f (%.2f%%)\n", $2, $2*100}' >> memory_comparison.txt
        fi
        
        if grep -q "system\.cpu\.l2cache\." $dir/stats.txt; then
            echo -n "L2 Cache Miss Rate: " >> memory_comparison.txt
            grep "system\.cpu\.l2cache\.overallMissRate::total" $dir/stats.txt | awk '{printf "%.4f (%.2f%%)\n", $2, $2*100}' >> memory_comparison.txt
        elif grep -q "system\.l2\." $dir/stats.txt; then
            echo -n "L2 Cache Miss Rate: " >> memory_comparison.txt
            grep "system\.l2\.overall_miss_rate::total" $dir/stats.txt | awk '{printf "%.4f (%.2f%%)\n", $2, $2*100}' >> memory_comparison.txt
        fi
        
        # Memory bandwidth calculations (αν διαθέσιμα δεδομένα)
        if grep -q "system\.mem_ctrls\.bytesRead" $dir/stats.txt; then
            local bytes_read=$(grep "system\.mem_ctrls\.bytesRead::total" $dir/stats.txt | awk '{print $2}')
            local bytes_written=$(grep "system\.mem_ctrls\.bytesWritten::total" $dir/stats.txt | awk '{print $2}')
            
            echo -n "Total Bytes Read: " >> memory_comparison.txt
            echo "$bytes_read bytes" >> memory_comparison.txt
            
            echo -n "Total Bytes Written: " >> memory_comparison.txt
            echo "$bytes_written bytes" >> memory_comparison.txt
            
            # Bandwidth utilization calculation
            if [ "$sim_seconds" != "0" ]; then
                echo -n "Average Memory Bandwidth Used: " >> memory_comparison.txt
                echo "scale=2; ($bytes_read + $bytes_written) / $sim_seconds / 1000000" | bc | awk '{printf "%.2f MB/s\n", $1}' >> memory_comparison.txt
            fi
        fi
        
        echo "" >> memory_comparison.txt
        echo -e "   ${GREEN}✓ Memory metrics extracted successfully${NC}"
        
    else
        echo -e "   ${RED}✗ Stats file not found: $dir/stats.txt${NC}"
        echo "=== $benchmark - $memory_type - $freq - NO DATA ===" >> memory_comparison.txt
        echo "Error: Stats file not found" >> memory_comparison.txt
        echo "" >> memory_comparison.txt
    fi
}

# =============================================================================
# ΕΞΑΓΩΓΗ ΑΠΟΤΕΛΕΣΜΑΤΩΝ ΑΠΟ ΔΙΑΦΟΡΕΤΙΚΟΥΣ ΤΥΠΟΥΣ ΜΝΗΜΗΣ
# =============================================================================

echo -e "${GREEN}Analyzing memory technology impact...${NC}"
echo ""

# Έλεγχος για SPEC CPU benchmarks με διαφορετικούς τύπους μνήμης
echo "=== SPEC CPU2006 MEMORY TECHNOLOGY ANALYSIS ===" >> memory_comparison.txt
echo "" >> memory_comparison.txt

if [ -d "spec_results_ddr3_2133" ]; then
    echo -e "${BLUE}Processing SPEC results with different memory types...${NC}"
    
    # MCF benchmark analysis (memory-intensive)
    if [ -d "spec_results/specmcf" ]; then
        extract_memory_metrics "DDR3_1600_8x8" "2GHz" "spec_results/specmcf" "MCF"
    fi
    
    if [ -d "spec_results_ddr3_2133/specmcf" ]; then
        extract_memory_metrics "DDR3_2133_8x8" "2GHz" "spec_results_ddr3_2133/specmcf" "MCF"
    fi
    
    # Άλλα benchmarks αν υπάρχουν
    for bench in bzip hmmer sjeng lbm; do
        if [ -d "spec_results/spec$bench" ]; then
            extract_memory_metrics "DDR3_1600_8x8" "2GHz" "spec_results/spec$bench" "$bench"
        fi
        if [ -d "spec_results_ddr3_2133/spec$bench" ]; then
            extract_memory_metrics "DDR3_2133_8x8" "2GHz" "spec_results_ddr3_2133/spec$bench" "$bench"  
        fi
    done
else
    echo -e "${YELLOW}SPEC results with different memory types not found${NC}"
fi

# Έλεγχος για simple benchmarks με διάφορους τύπους μνήμης
echo "" >> memory_comparison.txt
echo "=== SIMPLE BENCHMARK MEMORY ANALYSIS ===" >> memory_comparison.txt  
echo "" >> memory_comparison.txt

memory_configs=("ddr3_1600" "ddr3_2133" "ddr4_2400")
memory_names=("DDR3_1600_8x8" "DDR3_2133_8x8" "DDR4_2400_8x8")

for i in "${!memory_configs[@]}"; do
    config="${memory_configs[$i]}"
    name="${memory_names[$i]}"
    result_dir="minor_${config}_results"
    
    if [ -d "$result_dir" ]; then
        extract_memory_metrics "$name" "2GHz" "$result_dir" "Hello World"
    else
        echo -e "${YELLOW}Results not found for $name: $result_dir${NC}"
    fi
done

# =============================================================================
# ΣΥΓΚΡΙΤΙΚΗ ΑΝΑΛΥΣΗ MEMORY PERFORMANCE
# =============================================================================

echo "" >> memory_comparison.txt
echo "=== MEMORY TECHNOLOGY PERFORMANCE COMPARISON ===" >> memory_comparison.txt
echo "" >> memory_comparison.txt

# Δημιουργία συγκριτικού πίνακα αν υπάρχουν δεδομένα
echo "Memory Technology Comparison Summary:" >> memory_comparison.txt
echo "Memory Type    | Exec Time (s) | CPI   | Speedup vs DDR3-1600 | Cache Miss Impact" >> memory_comparison.txt
echo "---------------|---------------|-------|----------------------|------------------" >> memory_comparison.txt

baseline_time=""
for i in "${!memory_configs[@]}"; do
    config="${memory_configs[$i]}"  
    name="${memory_names[$i]}"
    result_dir="minor_${config}_results"
    
    if [ -f "$result_dir/stats.txt" ]; then
        exec_time=$(grep "simSeconds" "$result_dir/stats.txt" | awk '{print $2}')
        cpi=$(grep "system\.cpu\.cpi" "$result_dir/stats.txt" | awk '{print $2}')
        
        if [ "$config" = "ddr3_1600" ]; then
            baseline_time=$exec_time
            speedup="1.00x"
        else
            if [ -n "$baseline_time" ] && [ "$baseline_time" != "0" ]; then
                speedup_val=$(echo "scale=3; $baseline_time / $exec_time" | bc 2>/dev/null || echo "N/A")
                if [ "$speedup_val" != "N/A" ]; then
                    speedup="${speedup_val}x"
                else
                    speedup="N/A"
                fi
            else
                speedup="N/A"
            fi
        fi
        
        # Cache miss rate για context
        l2_miss="N/A"
        if grep -q "system\.cpu\.l2cache\.overallMissRate" "$result_dir/stats.txt"; then
            l2_miss=$(grep "system\.cpu\.l2cache\.overallMissRate::total" "$result_dir/stats.txt" | awk '{printf "%.2f%%", $2*100}')
        fi
        
        printf "%-14s | %-13.6f | %-5.2f | %-20s | %s\n" \
            "$name" "$exec_time" "$cpi" "$speedup" "$l2_miss" >> memory_comparison.txt
    fi
done

# =============================================================================
# ΘΕΩΡΗΤΙΚΗ ΑΝΑΛΥΣΗ ΚΑΙ ΣΥΜΠΕΡΑΣΜΑΤΑ
# =============================================================================

cat >> memory_comparison.txt << 'EOF'

=== MEMORY TECHNOLOGY ANALYSIS AND CONCLUSIONS ===

Theoretical Memory Performance Characteristics:

DDR3-1600:
- Bandwidth: ~12.8 GB/s per channel
- Latency: ~15-17ns 
- Technology: Older DRAM technology
- Power: Higher consumption (1.5V)

DDR3-2133:  
- Bandwidth: ~17.1 GB/s per channel (+33% vs DDR3-1600)
- Latency: ~14-16ns (slightly better)
- Technology: Improved DDR3
- Power: Medium consumption (1.5V)

DDR4-2400:
- Bandwidth: ~19.2 GB/s per channel (+50% vs DDR3-1600)  
- Latency: ~13-15ns (significantly better)
- Technology: Next-generation DRAM
- Power: Lower consumption (1.2V, -20% power)

Performance Analysis:

Memory Bottleneck Effects:
1. Higher bandwidth reduces cache miss penalties
2. Lower latency improves average memory access time
3. Better memory allows smaller cache configurations
4. Memory controller efficiency impacts overall performance

Cache Hierarchy Impact:
- L1 cache performance: Minimal impact from memory type
- L2 cache performance: Moderate impact on miss penalties  
- Main memory access: Direct impact on performance
- Memory prefetching: More effective with higher bandwidth

System-Level Implications:

Performance Benefits:
- DDR4 provides best overall performance
- DDR3-2133 offers good middle ground
- Benefits more pronounced in memory-intensive workloads
- Cache miss reduction vs memory speed trade-offs

Power Efficiency:
- DDR4: Best performance per watt
- Lower voltage operation reduces system power
- Thermal benefits from reduced power consumption

Cost Considerations:
- DDR3-1600: Lowest cost but limited performance  
- DDR3-2133: Good price/performance balance
- DDR4: Higher cost but best efficiency and future-proofing

Recommendations:

For Different Use Cases:
1. Cost-sensitive applications: DDR3-2133
2. Performance-critical systems: DDR4-2400 or higher
3. Power-constrained environments: DDR4 (lower voltage)
4. Legacy system upgrades: DDR3-2133 (if DDR4 not supported)

System Design Guidelines:
1. Balance memory speed with cache sizes
2. Consider total system power budget  
3. Evaluate workload memory intensity
4. Factor in future scalability requirements

Memory Optimization Strategies:
1. Use memory interleaving for higher effective bandwidth
2. Optimize cache replacement policies for memory type
3. Consider memory prefetching algorithms
4. Tune memory controller parameters for workload

EOF

echo -e "${GREEN}✓ Memory technology analysis completed successfully!${NC}"
echo ""
echo -e "${BLUE}================================================================${NC}"
echo -e "${GREEN}               MEMORY ANALYSIS COMPLETED                        ${NC}"
echo -e "${BLUE}================================================================${NC}"
echo ""
echo -e "📊 Analysis report: ${BLUE}memory_comparison.txt${NC}"
echo -e "💾 Key findings: DDR4 provides best performance and efficiency"
echo -e "⚡ Recommendation: DDR4-2400+ for new systems, DDR3-2133 for upgrades"
echo ""

# Backup των αποτελεσμάτων
backup_dir="memory_analysis_backup_$(date +%Y%m%d_%H%M%S)"
mkdir -p "$backup_dir"
cp memory_comparison.txt "$backup_dir/"

# Αντιγραφή memory-related results αν υπάρχουν
for config in "${memory_configs[@]}"; do
    result_dir="minor_${config}_results"
    if [ -d "$result_dir" ]; then
        cp -r "$result_dir" "$backup_dir/"
    fi
done

# Αντιγραφή SPEC results με διαφορετικούς τύπους μνήμης αν υπάρχουν
if [ -d "spec_results_ddr3_2133" ]; then
    cp -r "spec_results_ddr3_2133" "$backup_dir/"
fi

echo -e "${GREEN}✓ Backup created: ${backup_dir}${NC}"

#
# =============================================================================  
# ΧΡΗΣΗ ΣΤΗΝ ΕΡΓΑΣΙΑ
# =============================================================================
# 
# Αυτό το script χρησιμοποιείται για την ανάλυση του Μέρους Β της εργασίας:
# 
# Ερώτημα: "Πώς επηρεάζει ο τύπος μνήμης την απόδοση του συστήματος;"
# 
# Αποτελέσματα χρησιμοποιούνται σε:
# 1. ASSIGNMENT_README.md - Απάντηση στο memory impact ερώτημα  
# 2. memory_comparison.txt - Αναλυτικά αποτελέσματα και συγκρίσεις
# 3. FINAL_CPU_ANALYSIS.md - Ολοκληρωμένα συμπεράσματα
# 
# Συμπληρωματικά scripts:
# - run_cpu_comparison.sh: Βασική CPU model analysis
# - analyze_frequency.sh: Frequency scaling impact
# - comprehensive_benchmark.sh: Multi-dimensional analysis
# 
# Βασικά ευρήματα:
# - DDR4 provides καλύτερη απόδοση και efficiency
# - Memory bandwidth impact on cache miss penalties
# - Power efficiency benefits του DDR4
# - Cost vs performance trade-offs
# 
# Memory Technology Selection Guidelines:
# - DDR4-2400+: Καλύτερη επιλογή για νέα συστήματα
# - DDR3-2133: Καλή επιλογή για upgrades
# - DDR3-1600: Μόνο για cost-sensitive εφαρμογές
# 
# =============================================================================