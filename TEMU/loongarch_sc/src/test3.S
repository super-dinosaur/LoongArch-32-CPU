#include "trap.h"    
    .org 0x0
    .text
    .global _start
_start:
    lu12i.w     $a0,-0x7fc00      # a0 = 0x80400000
    pcaddu12i   $a1, 0x11111      # a1 = 0x11111000+0x80000004 = 0x91111004
    ori         $a2, $a2, 0x1ff   # a2 = 0x000001ff
    addi.w      $a3, $a3, 0x1aa   # a3 = 0x000001aa 
    addi.w      $a4, $a4, 0x1cc   # a4 = 0x000001cc
    andi        $s0, $a0, 0xfcc   # s0 = 0x0
    st.w        $a0, $s4, 0x7ff   # 0x7ff = a0 = 0x80400000
    st.b        $a1, $s4, 0x001   # 0x001 = a1 = 0x91111004
    ld.w        $s5, $s4, 0x7ff   # s5 = 0x80400000
    ld.b        $s6, $s4, 0x001   # s6 = 0x91111004
    sltu        $t1, $a1, $a2     # t1 = 0x1
    lu12i.w     $t0, 0x11111      # t0 = 0x11111000
    add.w       $a4, $a1, $a2     # a4 = 0x91111004
    or          $s2, $s5, $a3     # s2 = 0x804001aa
    sltu        $t3, $s6, $s5     # t3 = 0x0
    xor         $s1, $s0, $t1     # s1 = 0x1
    lu12i.w     $a0, 0x22fcc      # a0 = 0x22fcc000
    ori         $a1, $a2, 0xbbb   # a1 = 0xbff
    ori         $t4, $t4, 0x1aa   # t4 = 0x1aa
    addi.w      $t5, $t5, 0x1bb   # t5 = 0x1bb
    addi.w      $a3, $a2, 0x4aa   # a3 = 0x6a9
    st.w        $a0, $s4, 0x711   # 0x711 = a0 = 0x22fcc000
    st.b        $a1, $s4, 0x111   # 0x111 = a1 = 0x00000bff
    ld.w        $s1, $s4, 0x7ff   # s1 = 0x22fcc000
    ld.b        $s2, $s4, 0x001   # s2 = 0x00000bff
    sra.w       $t4, $a0, $a1     # t4 = 0x45f9
    sltu        $s3, $t3, $t1     # s3 = 0x1
    HIT_GOOD_TRAP
    
