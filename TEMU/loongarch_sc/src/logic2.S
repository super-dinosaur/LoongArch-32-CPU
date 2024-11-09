#include "trap.h"    
    .org 0x0
    .text
    .global _start
_start:
    # Load upper immediate and set $a0 to 0x80400000
    lu12i.w     $a0, -0x7FC00          # $a0 = 0x80400000
    ori         $a1, $a0, 0x100        # $a1 = $a0 | 0x100
    or          $s0, $a1, $t0          # $s0 = $a1 | $t0

    # Perform arithmetic and logical operations
    add.w       $s1, $t0, $zero        # $s1 = $t0 + 0
    xor         $s2, $a1, $t0          # $s2 = $a1 XOR $t0
    sra.w       $s3, $a0, $a1          # $s3 = $a0 >> $a1 (arithmetic shift)

    andi        $s1, $zero, 0x1FF      # $s1 = $zero & 0x1FF
    andi        $s2, $zero, 0x2FF      # $s2 = $zero & 0x2FF

    addi.w      $s4, $t0, 0x4FF        # $s4 = $t0 + 0x4FF
    andi        $t0, $zero, 0x3FF      # $t0 = $zero & 0x3FF

    # PC-relative address addition
    pcaddu12i   $a2, 0x00001           # $a2 = PC + (0x00001 << 12)

    # Memory load and store operations
    ld.w        $t1, $t0, 0x000        # Load word from memory
    ld.b        $t1, $t0, 0x001        # Load byte from memory
    st.w        $t1, $t0, 0x002        # Store word to memory
    st.b        $t1, $t0, 0x003        # Store byte to memory

    HIT_GOOD_TRAP