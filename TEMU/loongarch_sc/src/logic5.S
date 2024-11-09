#include "trap.h"    
    .org 0x0
    .text
    .global _start
_start:
    # Load upper immediate and set $a0 to 0x80400000
    lu12i.w     $a0, -0x7FCF0          # $a0 = 0x80400000
    pcaddu12i   $a1, 0x00001           # $a1 = PC + (0x00001 << 12)

    # Perform arithmetic and logical operations
    add.w       $s1, $t0, $zero        # $s1 = $t0 + 0
    sra.w       $s3, $a0, $a1          # $s3 = $a0 >> $a1 (arithmetic shift)
    andi        $s2, $s3, 0x2FF      # $s2 = $zero & 0x2FF

    andi        $s2, $zero, 0x2FF      # $s2 = $zero & 0x2FF
    xor         $s2, $a1, $t0          # $s2 = $a1 XOR $t0
    addi.w      $s4, $t0, 0x4FF        # $s4 = $t0 + 0x4FF
    andi        $t0, $zero, 0x3FF      # $t0 = $zero & 0x3FF

    # PC-relative address addition
    pcaddu12i   $a1, 0x00001           # $a1 = PC + (0x00001 << 12)
    xor         $s3, $a1, $t0          # $s2 = $a1 XOR $t0

    # Memory load and store operations
    ld.w        $t1, $t0, 0x000        # Load word from memory
    pcaddu12i   $a1, 0x00701           # $a1 = PC + (0x00001 << 12)

    HIT_GOOD_TRAP