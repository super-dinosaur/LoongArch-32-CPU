#include "trap.h"    
    .org 0x0
    .text
    .global _start
_start:
    addi.w      $a0, $a0, 0x1aa   # a0 = 0x000001aa
    addi.w      $a1, $a1, 0x1cc   # a1 = 0xfffff1cc
    ori         $a3, $a3, 0x1ff   # a3 = 0x000001ff
    pcaddu12i   $a4, 0x11111      # a4 = 0x11111000 + 0x8000000c = 0x9111100c
    addi.w      $a5, $a5, 0x1bb   # a5 = 0x1bb
    addi.w      $a6, $a6, 0x100   # a6 = 0x100
    andi        $a2, $a1, 0xfcc   # a2 = 0x000001cc
    st.w        $a0, $s4, 0x7ff   # 0x7ff = a0 = 0x000001aa
    st.b        $a1, $s4, 0x001   # 0x001 = a1 = 0xfffff1cc
    ld.w        $s5, $s4, 0x7ff   # s5 = 0x000001aa
    ld.b        $s6, $s4, 0x001   # s6 = 0xfffff1cc
    lu12i.w     $t0, 0x11111      # t0 = 0x11111000
    add.w       $a4, $a1, $a2     # a4 = 0xfffff398
    xor         $s0, $a0, $a3     # s0 = 0x00000055
    or          $s2, $s5, $a3     # s2 = 0x00000055
    sltu        $t1, $s6, $a1     # t1 = 0x0
    sltu        $t2, $a1, $a2     # t2 = 0x1
    xor         $s1, $a0, $a3     # s1 = 0x00000055
    lu12i.w     $a0, 0x22fcc      # a0 = 0x22fcc000
    ori         $a1, $a2, 0xbbb   # a1 = 0x00000bff
    addi.w      $a3, $a5, 0x4aa   # a3 = 0x00000665
    ori         $a4, $a5, 0x1aa   # a4 = 0x1bb
    addi.w      $a5, $a5, 0x1bb   # a5 = 0x376
    st.w        $a0, $s4, 0x711   # 0x711 = a0 = 0x22fcc000
    st.b        $a1, $s4, 0x111   # 0x111 = a1 = 0x00000bff
    ld.w        $s1, $s4, 0x7ff   # s1 = 0x22fcc000
    ld.b        $s2, $s4, 0x001   # s2 = 0x00000bff
    sra.w       $t5, $a0, $a1     # t5 = 0x45f9
    sltu        $s3, $t1, $t2     # s3 = 0x1
    lu12i.w     $t4,-0x7fc00      # t4 = 0x80400000
    HIT_GOOD_TRAP
    
