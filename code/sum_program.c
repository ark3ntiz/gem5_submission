/*
 * =============================================================================
 * ΠΡΟΓΡΑΜΜΑ ΥΠΟΛΟΓΙΣΜΟΥ ΑΘΡΟΙΣΜΑΤΟΣ - gem5 Architecture Assignment
 * =============================================================================
 * 
 * Αρχείο: sum_program.c
 * Σκοπός: Υπολογισμός αθροίσματος 1+2+...+N για benchmark testing στον gem5
 * Συγγραφέας: Δημήτρης
 * Ημερομηνία: Ιανουάριος 2026
 * Εργασία: Εισαγωγή στον Εξομοιωτή gem5 - Αρχιτεκτονική Υπολογιστών
 * 
 * =============================================================================
 * ΤΕΧΝΙΚΕΣ ΠΡΟΔΙΑΓΡΑΦΕΣ
 * =============================================================================
 * 
 * Compilation:
 *   armv7-unknown-linux-gnueabihf-gcc -o sum_program sum_program.c -static
 * 
 * gem5 Execution:
 *   ./build/ARM/gem5.opt configs/deprecated/example/se.py \
 *   --cpu-type=MinorCPU --caches --cmd=sum_program \
 *   --param 'system.cpu[0].workload[:].release = "5.15.0"'
 * 
 * ΣΗΜΑΝΤΙΚΟ: Το kernel override παράμετρο είναι απαραίτητη λόγω EABI mismatch
 * 
 * =============================================================================
 * ΠΡΟΒΛΗΜΑΤΑ ΠΟΥ ΑΝΤΙΜΕΤΩΠΙΣΤΗΚΑΝ
 * =============================================================================
 * 
 * 1. "FATAL: kernel too old" Error:
 *    - Αιτία: Νέοι ARM compilers (GCC 13.3.0) δημιουργούν EABI5 binaries
 *    - gem5 περιμένει παλιότερα EABI4 binaries
 *    - Λύση: armv7-unknown-linux-gnueabihf-gcc + kernel override
 * 
 * 2. Kernel Version Mismatch:
 *    - Νέα binaries: GNU/Linux 5.10.222+
 *    - gem5 expectation: GNU/Linux 2.6.16
 *    - Λύση: Manual release parameter override
 * 
 * 3. Configuration Script Issues:
 *    - Μερικά ARM-specific scripts είχαν compatibility issues
 *    - Λύση: Χρήση configs/deprecated/example/se.py
 * 
 * =============================================================================
 * ΑΝΑΛΥΣΗ BENCHMARK ΧΑΡΑΚΤΗΡΙΣΤΙΚΩΝ
 * =============================================================================
 * 
 * Γιατί είναι κατάλληλο για CPU benchmarking:
 * - Απλός αλγόριθμος με προβλέψιμη συμπεριφορά
 * - Γραμμικός αριθμός εντολών (O(N))
 * - Minimal I/O operations
 * - Intensive arithmetic operations
 * - Καλό για σύγκριση CPI μεταξύ CPU models
 * 
 * Αναμενόμενες μετρικές:
 * - AtomicSimpleCPU: Χαμηλό CPI (~1.0), γρήγορη εκτέλεση
 * - TimingSimpleCPU: Υψηλότερο CPI (~8-12), detailed timing
 * - MinorCPU: Μεσαίο CPI (~7-10), pipeline modeling
 * 
 * =============================================================================
 */

#include <stdio.h>
#include <stdlib.h>

/**
 * Κύρια συνάρτηση του προγράμματος benchmark
 * 
 * Υπολογίζει το άθροισμα των πρώτων N φυσικών αριθμών χρησιμοποιώντας
 * απλό iteration loop. Η επιλογή του αλγόριθμου έγινε για να δημιουργήσει
 * αρκετές εντολές για meaningful CPU performance analysis.
 * 
 * @param argc Αριθμός παραμέτρων command line
 * @param argv Πίνακας παραμέτρων - argv[1] περιέχει το N (προαιρετικό)
 * @return 0 σε επιτυχή εκτέλεση, 1 σε σφάλμα
 */
int main(int argc, char* argv[]) {
    int N;                  // Άνω όριο για το άθροισμα
    long long sum = 0;      // Μεταβλητή αποθήκευσης - long long για μεγάλα N
    
    // Parsing εισόδου με error checking
    if (argc > 1) {
        N = atoi(argv[1]);
        if (N <= 0) {
            printf("Error: N must be a positive integer\n");
            return 1;
        }
    } else {
        N = 100;            // Default value για consistent testing
    }
    
    // Εκκίνηση benchmark
    printf("Starting sum calculation from 1 to %d\n", N);
    
    /*
     * Βασικός υπολογιστικός βρόχος
     * 
     * Χρησιμοποιούμε for loop αντί για τον τύπο Gauss (N*(N+1)/2) επίτηδες
     * για να δημιουργήσουμε αρκετές CPU εντολές για benchmark analysis.
     * 
     * Κάθε iteration εκτελεί:
     * - 1 load (i)
     * - 1 comparison (i <= N) 
     * - 1 branch instruction
     * - 1 addition (sum += i)
     * - 1 increment (i++)
     * - 1 store (sum)
     * 
     * Συνολικά: ~6 εντολές * N iterations = 6N εντολές
     */
    for (int i = 1; i <= N; i++) {
        sum += i;
    }
    
    // Εκτύπωση αποτελέσματος
    printf("Sum from 1 to %d = %lld\n", N, sum);
    
    // Επαλήθευση με τον τύπο του Gauss (για debugging)
    long long expected = (long long)N * (N + 1) / 2;
    if (sum == expected) {
        printf("Verification: PASSED (Gauss formula match)\n");
    } else {
        printf("Verification: FAILED (expected %lld)\n", expected);
        return 1;
    }
    
    return 0;
}

/*
 * =============================================================================
 * ΑΠΟΤΕΛΕΣΜΑΤΑ ΣΤΟΝ GEM5 (για N=100)
 * =============================================================================
 * 
 * CPU Model        | Sim Ticks  | Instructions | CPI   | Χαρακτηριστικά
 * -----------------|------------|--------------|-------|-------------------
 * AtomicSimpleCPU  | 5,119,000  | 8,845       | 1.16  | Functional sim
 * MinorCPU         | 34,186,500 | 8,849       | 7.73  | Pipeline model
 * TimingSimpleCPU  | 39,334,000 | 8,849       | 8.89  | Detailed timing
 * 
 * Παρατηρήσεις:
 * - AtomicSimpleCPU: 6.7x speedup (no timing details)
 * - MinorCPU: Balanced accuracy/performance  
 * - TimingSimpleCPU: Βραδύτερο αλλά ακριβέστερο modeling
 * 
 * =============================================================================
 * ΧΡΗΣΗ ΣΤΗ ΜΕΓΑΛΥΤΕΡΗ ΕΡΓΑΣΙΑ
 * =============================================================================
 * 
 * Αυτό το πρόγραμμα χρησιμοποιήθηκε για:
 * 
 * 1. Σύγκριση βασικών CPU models (AtomicSimpleCPU, TimingSimpleCPU, MinorCPU)
 * 2. Frequency scaling analysis (500MHz - 4GHz)
 * 3. Memory subsystem impact testing
 * 4. Cache performance analysis
 * 5. Pipeline efficiency measurements
 * 
 * Scripts που το χρησιμοποιούν:
 * - run_cpu_comparison.sh: Βασική σύγκριση CPU models
 * - analyze_frequency.sh: Frequency scaling analysis
 * - analyze_memory.sh: Memory type comparison
 * - comprehensive_benchmark.sh: Ολοκληρωμένη ανάλυση
 * 
 * Αναφορές στα αποτελέσματα:
 * - ASSIGNMENT_README.md: Κύριες απαντήσεις εργασίας
 * - detailed_cpu_comparison.md: Αναλυτικά αποτελέσματα
 * - FINAL_CPU_ANALYSIS.md: Τελικά συμπεράσματα
 * 
 * =============================================================================
 */