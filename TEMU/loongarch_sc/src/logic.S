#include "trap.h"    
    .org 0x0
    .text
    .global _start
_start:
    lu12i.w     $a0,-0x7fc00    # a0 = 0x80400000
    ori         $a1, $a0, 0x100
    ori		$t0, $zero, 0x0FF
    or		$s0, $a1, $t0
    
    add.w   $s1, $t0, $zero
    xor     $s2, $a1, $t0
    sra.w   $s3, $a0, $a1

    andi    $s1, $zero,0x1FF
    andi    $s2, $zero,0x2FF

    addi.w  $s4, $t0, 0x4FF
    andi    $t0, $zero,0x3FF
    slti    $t0, $a1, 0x007

    pcaddu12i   $a2 ,0x00001

    beq     $s3, $s4, ELSE
    ELSE: lu12i.w $a0,-0x7fc00;

    bne     $s3, $s4, EXIT
    EXIT: andi    $a0, $zero,0x3FF;

    bgeu    $s1, $zero,nop
    nop:  andi    $s1, $zero,0x2FF;

    ld.w    $t1, $t0, 0x000
    ld.b    $t1, $t0, 0x001
    st.w    $t1, $t0, 0x002
    st.b    $t1, $t0, 0x003

    HIT_GOOD_TRAP