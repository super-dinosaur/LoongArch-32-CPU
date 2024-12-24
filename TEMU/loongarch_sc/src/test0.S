#include "trap.h"    
    .org 0x0
    .text
    .global _start
_start:
    addi.w      $a0, $a0, 0x1     # a0 = 0x1
    addi.w      $a1, $a1, 0x2     # a1 = 0x2
    addi.w      $t0, $t0, 0x3     # t0 = 0x3
    addi.w      $t1, $t1, 0x4     # t0 = 0x4
    addi.w      $t2, $t2, 0x5     # t2 = 0x5
    andi        $a2, $a0, 0xfff   # a2 = 0x1
    add.w       $a3, $a0, $a1     # a3 = 0x3 
    pcaddu12i   $a4, 0x11111      # a4 = 0x11111000 + 0x8000001c = 0x9111101c
    st.w        $a0, $s4, 0x7ff   # 0x7ff = a0 = 0x1
    st.b        $a1, $s4, 0x001   # 0x001 = a1 = 0x2
    ld.w        $s5, $s4, 0x7ff   # s5 = 0x1
    ld.b        $s6, $s4, 0x001   # s6 = 0x2
    andi        $t0, $a3, 0xccc   # t0 = 0x0  
    add.w       $t1, $a1, $a3     # t1 = 0x4
    xor         $t2, $a0, $a3     # t2 = 0x2
    lu12i.w     $s1, 0x77777      # s1 = 0x77777000
    sltu        $t3, $s5, $s6     # t3 = 0x1
    addi.w      $s3, $a0, 0x1aa   # s3 = 0x1ab
    xor         $a5, $a1, $a4     # a5 = 0x9111101e 
    sltu        $t4, $t1, $t2     # t4 = 0x0
    sra.w       $t5, $s1, $a1     # t5 = 0x1ddddc00
    or          $s0, $t2, $t3     # s0 = 0x3
    ori         $s2, $s0, 0xbbb   # s2 = 0xbbb
    st.w        $t1, $s4, 0x711   # 0x711 = t1 = 0x4
    st.b        $t2, $s4, 0x111   # 0x111 = t2 = 0x2
    ld.w        $s1, $s4, 0x7ff   # s1 = 0x4
    ld.b        $s2, $s4, 0x001   # s2 = 0x2
    sltu        $s5, $t3, $s3     # s5 = 0x0
    
    HIT_GOOD_TRAP
