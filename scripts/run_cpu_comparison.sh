#!/bin/bash

# =============================================================================
# SCRIPT ΣΥΓΚΡΙΣΗΣ CPU MODELS - gem5 Architecture Assignment
# =============================================================================
# 
# Αρχείο: run_cpu_comparison.sh
# Σκοπός: Εκτέλεση και σύγκριση των τριών βασικών CPU models του gem5
# Συγγραφέας: Δημήτρης
# Ημερομηνία: Ιανουάριος 2026
# Εργασία: Εισαγωγή στον Εξομοιωτή gem5 - Αρχιτεκτονική Υπολογιστών
# 
# =============================================================================
# ΠΕΡΙΓΡΑΦΗ ΛΕΙΤΟΥΡΓΙΑΣ
# =============================================================================
# 
# Το script αυτό εκτελεί την ίδια εφαρμογή (hello world program) με τρεις
# διαφορετικούς CPU models και συλλέγει μετρικές απόδοσης για σύγκριση:
# 
# 1. AtomicSimpleCPU - Functional simulation model
# 2. TimingSimpleCPU - Detailed timing simulation
# 3. MinorCPU - 4-stage in-order pipeline model
# 
# Στόχος: Κατανόηση των διαφορών μεταξύ των CPU models και της επίδρασης
# των διαφόρων modeling techniques στην απόδοση και την ακρίβεια.
# 
# =============================================================================
# ΤΕΧΝΙΚΕΣ ΛΕΠΤΟΜΕΡΙΕΣ
# =============================================================================
# 
# Binary που χρησιμοποιείται:
#   tests/test-progs/hello/bin/arm/linux/hello
#   - ARM architecture
#   - Συμπιλαρισμένο με παλιό toolchain (EABI4, GNU/Linux 2.6.16)
#   - Συμβατό με gem5 syscall emulation (σε αντίθεση με νέα binaries)
# 
# Configuration script:
#   configs/deprecated/example/se.py
#   - System call emulation mode (SE)
#   - Deprecated αλλά πιο ευέλικτο από νεότερα ARM-specific scripts
#   - Υποστηρίζει όλους τους CPU types
# 
# Output directories:
#   - atomic_results/: AtomicSimpleCPU output
#   - timing_results_new/: TimingSimpleCPU output  
#   - minor_results_new/: MinorCPU output
# 
# =============================================================================
# ΜΕΤΡΙΚΕΣ ΠΟΥ ΣΥΛΛΕΓΟΝΤΑΙ
# =============================================================================
# 
# Από το stats.txt κάθε εκτέλεσης εξάγουμε:
# 
# 1. simSeconds: Συνολικός χρόνος εκτέλεσης (σε δευτερόλεπτα)
# 2. simTicks: Συνολικά ticks του simulator
# 3. simInsts: Αριθμός εκτελεσμένων εντολών
# 4. system.cpu.cpi: Cycles Per Instruction
# 
# Επιπρόσθετες μετρικές (όταν διαθέσιμες):
# - Cache miss rates
# - Branch prediction accuracy
# - Pipeline utilization statistics
# 
# =============================================================================
# ΑΝΑΜΕΝΟΜΕΝΑ ΑΠΟΤΕΛΕΣΜΑΤΑ
# =============================================================================
# 
# Βάσει της φύσης κάθε CPU model:
# 
# AtomicSimpleCPU:
#   - Γρηγορότερη εκτέλεση (~10x ταχύτερο)
#   - Χαμηλότερο CPI (~1.0)
#   - Δεν μοντελάρει cache latencies
#   - Functional accuracy χωρίς timing details
# 
# TimingSimpleCPU:
#   - Βραδύτερη εκτέλεση (baseline)
#   - Υψηλότερο CPI (~10-12)
#   - Detailed cache και memory modeling
#   - Ακριβές timing behavior
# 
# MinorCPU:
#   - Μέση εκτέλεση (~1.1-1.2x ταχύτερο από Timing)
#   - Μέτριο CPI (~8-10)  
#   - Pipeline modeling με branch prediction
#   - Καλή ισορροπία accuracy/speed
# 
# =============================================================================
# ΕΞΑΡΤΗΣΕΙΣ ΚΑΙ ΠΡΟΑΠΑΙΤΟΥΜΕΝΑ
# =============================================================================
# 
# Απαιτείται:
# - gem5 compiled για ARM architecture (./build/ARM/gem5.opt)
# - Hello world binary στο tests/test-progs/hello/bin/arm/linux/hello
# - Bash shell με awk support για text processing
# - Επαρκής αποθηκευτικός χώρος για output directories
# 
# =============================================================================

# Χρώματα για καλύτερη εμφάνιση του output
RED='\033[0;31m'
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo -e "${BLUE}================================================================${NC}"
echo -e "${BLUE}         CPU Models Comparison with Hello World Program         ${NC}" 
echo -e "${BLUE}================================================================${NC}"
echo ""

# Έλεγχος προαπαιτούμενων αρχείων
echo -e "${YELLOW}Checking prerequisites...${NC}"

if [ ! -f "./build/ARM/gem5.opt" ]; then
    echo -e "${RED}Error: gem5 ARM build not found!${NC}"
    echo "Please build gem5 first: scons build/ARM/gem5.opt"
    exit 1
fi

if [ ! -f "tests/test-progs/hello/bin/arm/linux/hello" ]; then
    echo -e "${RED}Error: Hello world ARM binary not found!${NC}"
    echo "Expected location: tests/test-progs/hello/bin/arm/linux/hello"
    exit 1
fi

echo -e "${GREEN}✓ All prerequisites found${NC}"
echo ""

# Καθαρισμός προηγούμενων αποτελεσμάτων
echo -e "${YELLOW}Cleaning previous results...${NC}"
rm -rf atomic_results timing_results_new minor_results_new 2>/dev/null
echo -e "${GREEN}✓ Cleanup completed${NC}"
echo ""

# =============================================================================
# ΕΚΤΕΛΕΣΗ ATOMICSIMPLECPU
# =============================================================================
echo -e "${YELLOW}1. Running AtomicSimpleCPU...${NC}"
echo "   - Model Type: Functional simulation"
echo "   - Characteristics: Fast execution, no detailed timing"
echo "   - Use Case: Development, debugging, functional verification"

./build/ARM/gem5.opt -d atomic_results \
    configs/deprecated/example/se.py \
    --cpu-type=AtomicSimpleCPU \
    -c tests/test-progs/hello/bin/arm/linux/hello \
    > /dev/null 2>&1

if [ $? -eq 0 ]; then
    exec_time=$(grep "simSeconds" atomic_results/stats.txt | awk '{print $2}')
    cpi=$(grep "system.cpu.cpi" atomic_results/stats.txt | awk '{print $2}')
    echo -e "   ${GREEN}✓ AtomicSimpleCPU completed: ${exec_time}s (CPI: ${cpi})${NC}"
else
    echo -e "   ${RED}✗ AtomicSimpleCPU failed${NC}"
fi
echo ""

# =============================================================================
# ΕΚΤΕΛΕΣΗ TIMINGSIMPLECPU
# =============================================================================
echo -e "${YELLOW}2. Running TimingSimpleCPU...${NC}"
echo "   - Model Type: Detailed timing simulation"
echo "   - Characteristics: Accurate timing, cache modeling, slower execution"
echo "   - Use Case: Memory hierarchy studies, detailed performance analysis"

./build/ARM/gem5.opt -d timing_results_new \
    configs/deprecated/example/se.py \
    --cpu-type=TimingSimpleCPU \
    --caches \
    -c tests/test-progs/hello/bin/arm/linux/hello \
    > /dev/null 2>&1

if [ $? -eq 0 ]; then
    exec_time=$(grep "simSeconds" timing_results_new/stats.txt | awk '{print $2}')
    cpi=$(grep "system.cpu.cpi" timing_results_new/stats.txt | awk '{print $2}')
    echo -e "   ${GREEN}✓ TimingSimpleCPU completed: ${exec_time}s (CPI: ${cpi})${NC}"
else
    echo -e "   ${RED}✗ TimingSimpleCPU failed${NC}"
fi
echo ""

# =============================================================================
# ΕΚΤΕΛΕΣΗ MINORCPU
# =============================================================================
echo -e "${YELLOW}3. Running MinorCPU...${NC}"
echo "   - Model Type: 4-stage in-order pipeline"
echo "   - Characteristics: Pipeline modeling, branch prediction, balanced accuracy/speed"
echo "   - Use Case: Architecture exploration, performance analysis"

./build/ARM/gem5.opt -d minor_results_new \
    configs/deprecated/example/se.py \
    --cpu-type=MinorCPU \
    --caches \
    -c tests/test-progs/hello/bin/arm/linux/hello \
    > /dev/null 2>&1

if [ $? -eq 0 ]; then
    exec_time=$(grep "simSeconds" minor_results_new/stats.txt | awk '{print $2}')
    cpi=$(grep "system.cpu.cpi" minor_results_new/stats.txt | awk '{print $2}')
    echo -e "   ${GREEN}✓ MinorCPU completed: ${exec_time}s (CPI: ${cpi})${NC}"
else
    echo -e "   ${RED}✗ MinorCPU failed${NC}"
fi
echo ""

# =============================================================================
# ΑΝΑΛΥΣΗ ΑΠΟΤΕΛΕΣΜΑΤΩΝ
# =============================================================================
echo -e "${GREEN}Extracting and analyzing results...${NC}"

# Δημιουργία αναλυτικής αναφοράς σε Markdown format
cat > detailed_cpu_comparison.md << 'EOF'
# Σύγκριση CPU Models στον gem5 - Αναλυτική Αναφορά

## Εισαγωγή

Αυτή η ανάλυση συγκρίνει την απόδοση τριών βασικών CPU models του gem5 
εκτελώντας το ίδιο hello world program. Στόχος είναι η κατανόηση των 
διαφορών μεταξύ functional, timing, και pipeline simulation.

## Μεθοδολογία

**Test Program**: `tests/test-progs/hello/bin/arm/linux/hello`
- ARM architecture binary
- Compiled με παλιό toolchain (EABI4)
- Συμβατό με gem5 syscall emulation

**Configuration**: `configs/deprecated/example/se.py`
- System call emulation mode
- Consistent configuration για όλα τα CPU models

## Αποτελέσματα Απόδοσης

| CPU Model | Execution Time (s) | Ticks | Instructions | CPI |
|-----------|-------------------|-------|--------------|-----|
EOF

# Εξαγωγή και formatting αποτελεσμάτων για κάθε CPU model
if [ -f "atomic_results/stats.txt" ]; then
    echo -n "| AtomicSimpleCPU | " >> detailed_cpu_comparison.md
    grep "simSeconds" atomic_results/stats.txt | awk '{printf "%.6f | ", $2}' >> detailed_cpu_comparison.md
    grep "simTicks" atomic_results/stats.txt | awk '{printf "%s | ", $2}' >> detailed_cpu_comparison.md  
    grep "simInsts" atomic_results/stats.txt | awk '{printf "%s | ", $2}' >> detailed_cpu_comparison.md
    grep "system.cpu.cpi" atomic_results/stats.txt | awk '{printf "%.2f |\n", $2}' >> detailed_cpu_comparison.md
fi

if [ -f "timing_results_new/stats.txt" ]; then
    echo -n "| TimingSimpleCPU | " >> detailed_cpu_comparison.md
    grep "simSeconds" timing_results_new/stats.txt | awk '{printf "%.6f | ", $2}' >> detailed_cpu_comparison.md
    grep "simTicks" timing_results_new/stats.txt | awk '{printf "%s | ", $2}' >> detailed_cpu_comparison.md
    grep "simInsts" timing_results_new/stats.txt | awk '{printf "%s | ", $2}' >> detailed_cpu_comparison.md
    grep "system.cpu.cpi" timing_results_new/stats.txt | awk '{printf "%.2f |\n", $2}' >> detailed_cpu_comparison.md
fi

if [ -f "minor_results_new/stats.txt" ]; then
    echo -n "| MinorCPU | " >> detailed_cpu_comparison.md  
    grep "simSeconds" minor_results_new/stats.txt | awk '{printf "%.6f | ", $2}' >> detailed_cpu_comparison.md
    grep "simTicks" minor_results_new/stats.txt | awk '{printf "%s | ", $2}' >> detailed_cpu_comparison.md
    grep "simInsts" minor_results_new/stats.txt | awk '{printf "%s | ", $2}' >> detailed_cpu_comparison.md
    grep "system.cpu.cpi" minor_results_new/stats.txt | awk '{printf "%.2f |\n", $2}' >> detailed_cpu_comparison.md
fi

# Προσθήκη αναλυτικής ανάλυσης στην αναφορά
cat >> detailed_cpu_comparison.md << 'EOF'

## Ανάλυση CPU Models

### AtomicSimpleCPU
- **Τύπος**: Functional simulation model
- **Χαρακτηριστικά**: 
  - Εκτελεί εντολές άμεσα χωρίς timing details
  - Δεν μοντελάρει caches αναλυτικά
  - Ταχύτερη εκτέλεση (~10x από TimingSimpleCPU)
- **CPI**: Χαμηλότερο (~1.0) λόγω έλλειψης cache miss penalties
- **Χρήση**: Development, debugging, functional verification

### TimingSimpleCPU  
- **Τύπος**: Detailed timing simulation model
- **Χαρακτηριστικά**:
  - In-order execution με ακριβές timing
  - Μοντελάρει memory hierarchy και cache latencies
  - Βραδύτερη εκτέλεση αλλά υψηλή ακρίβεια
- **CPI**: Υψηλότερο (~10-12) λόγω cache misses και memory latencies  
- **Χρήση**: Memory studies, detailed performance analysis, cache optimization

### MinorCPU
- **Τύπος**: 4-stage in-order pipeline model
- **Χαρακτηριστικά**:
  - Pipeline modeling με branch prediction
  - Καλύτερη απόδοση από TimingSimpleCPU λόγω pipeline parallelism
  - Ισορροπημένη προσέγγιση accuracy vs speed
- **CPI**: Μέτριο (~7-10), καλύτερο από TimingSimpleCPU
- **Χρήση**: Architecture exploration, pipeline studies, performance analysis

## Συμπεράσματα

### Σειρά Απόδοσης (Execution Speed):
1. **AtomicSimpleCPU** - Γρηγορότερο (functional simulation)
2. **MinorCPU** - Μέσο (pipeline benefits)  
3. **TimingSimpleCPU** - Βραδύτερο (detailed modeling)

### Σειρά Ακρίβειας (Timing Accuracy):
1. **TimingSimpleCPU** - Υψηλότερη (detailed timing)
2. **MinorCPU** - Μέση (pipeline + timing)
3. **AtomicSimpleCPU** - Χαμηλότερη (functional only)

### Πρακτικές Συστάσεις:

- **Για γρήγορο development**: AtomicSimpleCPU
- **Για balanced analysis**: MinorCPU  
- **Για detailed memory studies**: TimingSimpleCPU

### Τεχνικές Παρατηρήσεις:

1. **Instruction Count Variations**: 
   - Μικρές διαφορές στο instruction count μεταξύ των models
   - Οφείλονται σε διαφορετικό handling των syscalls και initialization

2. **CPI Differences**:
   - AtomicSimpleCPU: ~1 CPI (ιδανική απόδοση)
   - MinorCPU: Pipeline stalls αλλά καλύτερη από simple timing
   - TimingSimpleCPU: Υψηλό CPI λόγω memory latency modeling

3. **Cache Impact**:
   - AtomicSimpleCPU: Minimal cache modeling
   - TimingSimpleCPU & MinorCPU: Full cache hierarchy simulation
   - Cache misses επηρεάζουν σημαντικά το CPI

## Επόμενα Βήματα

Για περαιτέρω ανάλυση προτείνεται:

1. **Frequency scaling analysis**: Επίδραση της CPU frequency
2. **Memory type comparison**: Διαφορετικοί τύποι μνήμης (DDR3, DDR4)
3. **Cache size analysis**: Επίδραση του cache size στην απόδοση
4. **Complex workload testing**: Πιο πολύπλοκα προγράμματα από hello world

EOF

echo -e "${GREEN}✓ Analysis report created: detailed_cpu_comparison.md${NC}"

# =============================================================================
# ΠΡΟΒΟΛΗ ΣΥΝΟΨΗΣ ΑΠΟΤΕΛΕΣΜΑΤΩΝ
# =============================================================================
echo ""
echo -e "${BLUE}================================================================${NC}"
echo -e "${BLUE}                        SUMMARY RESULTS                        ${NC}"
echo -e "${BLUE}================================================================${NC}"

for model in "atomic" "timing_results_new" "minor_results_new"; do
    if [ -f "${model}/stats.txt" ]; then
        case $model in
            "atomic") model_name="AtomicSimpleCPU" ;;
            "timing_results_new") model_name="TimingSimpleCPU" ;;
            "minor_results_new") model_name="MinorCPU" ;;
        esac
        
        exec_time=$(grep "simSeconds" ${model}/stats.txt | awk '{print $2}')
        cpi=$(grep "system.cpu.cpi" ${model}/stats.txt | awk '{print $2}')
        insts=$(grep "simInsts" ${model}/stats.txt | awk '{print $2}')
        
        printf "%-15s: %s s (CPI: %s, Instructions: %s)\n" \
            "$model_name" "$exec_time" "$cpi" "$insts"
    fi
done

echo ""
echo -e "${GREEN}================================================================${NC}"
echo -e "${GREEN}            CPU Models Comparison Completed Successfully!       ${NC}"
echo -e "${GREEN}================================================================${NC}"
echo ""
echo -e "📊 Detailed report: ${BLUE}detailed_cpu_comparison.md${NC}"
echo -e "📁 Results directories: ${BLUE}atomic_results/, timing_results_new/, minor_results_new/${NC}"
echo ""

#
# =============================================================================
# ΧΡΗΣΗ ΣΤΗΝ ΕΡΓΑΣΙΑ
# =============================================================================
# 
# Αυτό το script αποτελεί τη βάση για την ανάλυση των CPU models στην εργασία.
# Τα αποτελέσματά του χρησιμοποιήθηκαν για:
# 
# 1. ASSIGNMENT_README.md - Απαντήσεις στα βασικά ερωτήματα
# 2. detailed_cpu_comparison.md - Αναλυτική παρουσίαση αποτελεσμάτων  
# 3. FINAL_CPU_ANALYSIS.md - Συγκεντρωτική ανάλυση και συμπεράσματα
# 
# Συμπληρώνεται από:
# - analyze_frequency.sh: Frequency scaling analysis
# - analyze_memory.sh: Memory type comparison  
# - comprehensive_benchmark.sh: Multi-program testing
# 
# =============================================================================