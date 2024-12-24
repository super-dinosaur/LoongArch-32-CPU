#include "trap.h"    
    .org 0x0
    .text
    .global _start
_start:
    lu12i.w     $a0,-0x7fc00    # a0 = 0x80400000
    addi.w      $a1, $a0, 0x7ff    #a1 = 0x804007ff
    addi.w      $a2, $a0, -0x7ff   #a2 = 0x803ff801
    add.w       $t0, $a1, $a2      #t0 = 0x00800000  
    pcaddu12i   $s0, 0x00fff       #s0 = 0x80fff010
    andi        $a3, $a1, 0x88a    #a3 = 0x0000008a
    xor         $a4, $a1, $a2      #a4 = 0x007ffffe
    addi.w      $a2, $a0, 0x7ff    #a2 = 0x804007ff = a1
    beq         $a1, $a2, 0x0004   #pc = 0x8000002c
    bne         $a1, $a3, 0x0004   #pc = 0x8000002c
    andi        $t1, $a1, 0x88a    #t1 = 0x0000008a
    bgeu        $a0, $t0, 0x0004   #下一条应该直接指向addi.w，无符号数a0>t0，有符号数a0<t0
    andi        $t1, $a1, 0x88a    #过渡,不会跑这一条指令
    addi.w      $a2, $a0, 0x7ff    #a2 = 0x804007ff = a1
    st.w        $a0, $s4, 0x7ff    
    st.b        $a1, $s4, 0x001
    ld.w        $s5, $s4, 0x7ff    #s5 = 0x80400000
    ld.b        $s6, $s4, 0x001    #s6 = 0x000000ff
    sltu        $s7, $a1, $t0      #无符号数a1>t0，所以s7 = 0
    sltu        $s7, $t0, $s0      #s7变成1
    sra.w       $s3, $a0, $s7      #s3 = 0xc0200000
    HIT_GOOD_TRAP
