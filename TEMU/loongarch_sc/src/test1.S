#include "trap.h"    
    .org 0x0
    .text
    .global _start
_start:
    lu12i.w     $a0, 0x11111      # a0 = 0x11111000 
    ori         $a1, $a1, 0x1ff   # a1 = 0x1ff
    addi.w      $a3, $a3, 0x1aa   # a3 = 0x1aa
    pcaddu12i   $a4, 0x11111      # a4 = 0x11111000 + 0x8000000c = 0x9111100c
    addi.w      $a5, $a5, 0x1bb   # a5 = 0x1bb
    addi.w      $a6, $a6, 0x100   # a6 = 0x100
    andi        $a2, $a1, 0xfcc   # a2 = 0x1cc
    st.w        $a0, $s4, 0x7ff   # 0x7ff = a0 = 0x11111000 
    st.b        $a1, $s4, 0x001   # 0x001 = a1 = 0x1ff
    ld.w        $s5, $s4, 0x7ff   # s5 = 0x11111000
    ld.b        $s6, $s4, 0x001   # s6 = 0x1ff
    add.w       $a4, $a1, $a2     # a4 = 0x3cb
    xor         $t0, $a0, $a3     # t0 = 0x111111aa
    sltu        $t1, $a2, $a1     # t1 = 0x1
    sltu        $t3, $a1, $a2     # t3 = 0x0
    or          $t2, $s5, $a3     # t2 = 0x111111aa
    lu12i.w     $a0, 0x22fcc      # a0 = 0x22fcc000
    ori         $a1, $a2, 0xbbb   # a1 = 0xbff
    addi.w      $a3, $a5, 0x1aa   # a3 = 0x365
    ori         $a4, $a5, 0x1aa   # a4 = 0x1bb
    addi.w      $a5, $a5, 0x1bb   # a5 = 0x376
    st.w        $a0, $s4, 0x711   # 0x711 = a0 = 0x22fcc000
    st.b        $a1, $s4, 0x111   # 0x111 = a1 = 0xbff
    ld.w        $s1, $s4, 0x7ff   # s1 = 0x22fcc000
    ld.b        $s2, $s4, 0x001   # s2 = 0xbff
    sltu        $s3, $t3, $t1     # s3 = 0x1
    lu12i.w     $t4,-0x7fc00      # t4 = 0x80400000
    sra.w       $t5, $a0, $a1     # t5 = 0x45f9
    HIT_GOOD_TRAP
    
