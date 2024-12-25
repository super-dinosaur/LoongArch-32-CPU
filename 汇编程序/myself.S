#include "inst_test.h"  

    .org 0x0
    .text
    .global _start
_start:
    beq         zero,zero,plus
    nop

info:
    .asciz "PlusLoop Finish."

    .p2align 2
feed:
    .asciz "All TEST PASS!"

    .p2align 2

feed3:
    .asciz "pass writeserial!"

    .p2align 2

plus:                         # +1 +2 +3 逐渐递进           
    addi.w      t0,zero,0x1   # t0 = 1
    addi.w      t1,zero,0x1   # t1 = 1
    lu12i.w     a0,-0x7fc00   # a0 = 0x80400000
    addi.w      a1,a0,0x100   # a1 = 0x80400100
loop0:
    add.w       t0,t0,t1      # t0 = t0+t1
    addi.w      t1,t1,0x1     # t1++
    st.w        t0,a0,0x0
    ld.w        t3,a0,0x0
    bne         t0,t3,end
    nop
    addi.w      a0,a0,0x4     # a0 += 4
    bne         a0,a1,loop0
    nop

WRITESERIAL:
    lu12i.w     s0,-0x40300    # s0 = 0xbfd00000
    la.local    s1,info
    ld.b        a0,s1,0x0      # 输出finish
loop1:
    addi.w      s1,s1,0x1
.TESTW:
    ld.b        t0,s0,0x3fc
    andi        t0,t0,0x001
    beq         t0,zero,.TESTW
    nop
    st.b        a0,s0,0x3F8
    ld.b        a0,s1,0x0
    bne         a0,zero,loop1
    nop
READSERIAL:
    # lui         s0,-0x40300
.TESTR:
    ld.b        t0,s0,0x3fc
    andi        t0,t0,0x002
    beq         t0,zero,.TESTR
    nop
    ld.b        a0,s0,0x3F8
    addi.w      t0,zero,0x55  # char 'U'
    bne         a0,t0,READSERIAL
    nop

WRITESERIAL1:
    lu12i.w     s0,-0x40300    # s0 = 0xbfd00000
    la.local    s1,feed3
    ld.b        a0,s1,0x0      # 输出pass writeserial
loop11:
    addi.w      s1,s1,0x1
.TESTW1:
    ld.b        t0,s0,0x3fc
    andi        t0,t0,0x001
    beq         t0,zero,.TESTW1
    nop
    st.b        a0,s0,0x3F8
    ld.b        a0,s1,0x0
    bne         a0,zero,loop11
    nop
    

RANDOMTEST:
    li.w        s0, 0x80400100 # s0 = 0x80400100
    li.w        s1, 0x0        # result
    ld.w        s2,s0,0x4      # selection
    ld.w        s3,s0,0x8      # random

main:
    andi        a0,a0,0x000      # a0 = 0x0
    lu12i.w     a0,-0x7fc00      # a0 = 0x80400000,a1 = 0x80400100
    pcaddu12i   a2, 0x11111      # a2 = 0x11111000+pc
    addi.w      t0,t0,0x004      # t0 = 0x58
    bne         t0,a0,L1
    beq         t0,a0,end
    nop
L1:
    addi.w      a3,a3,0x1aa      # a3 = 0x1aa
    andi        s0,s0,0x000      # s0 = 0x0
    addi.w      s0,s0,0x1bb      # s0 = 0x1bb
    addi.w      a5,s0,0x000      # a5 = 0x1bb
    andi        s1,s1,0x000      # s1 = 0x0
    beq         s0,a5,L2
    xor         s1,a5,a3         # s1 = 0x00000011(以下跳过)
    or          a2,a1,a0
    ori         a1,a2,0xbbb   
L2:
    andi        s2,s2,0x000      # s2 = 0x0
    # bne         s1,s2,end    
    xor         s1,a5,a3         # s1 = 0x00000011
    sltu        t1,a0,a1         # t1 = 0x1     
    st.w        a0,s4,0x7ff      # 0x7ff = a0 = 0x80400000
    st.b        a1,s4,0x001      # 0x001 = a1 = 0x00000100
    ld.w        s5,s4,0x7ff      # s5 = 0x80400000
    ld.b        s6,s4,0x001      # s6 = 0x00000100
    sltu        t5,s6,s5         # t5 = 0x1
    lu12i.w     t0,0x22222       # t0 = 0x22222000
    add.w       a6,t1,t5         # a6 = 0x2
    or          t2,a6,a3         # t2 = 0x000001aa
    beq         t2,a3,L4         # 跳过L3
    nop
L3:
    sra.w       t4,a0,a1
    ori         t5,t4,0x875
    st.w        t5,s4,0x472         
    ld.w        s5,s4,0x001      
    ld.b        s6,s4,0x472
    
L4:
    xor         t2,s5,s6         # t2 = 0x80400100
    pcaddu12i   t3,0x12345       # t3 = 0x12345000+pc
    ori         a1,s6,0x123      # a1 = 0x80400123
    lu12i.w     a0,0x22fcc       # a0 = 0x22fcc000
    # bgeu        a4,a0,end
    st.w        a0,s4,0x711      # 0x711 = a0 = 0x22fcc000
    st.b        a1,s4,0x111      # 0x111 = a1 = 0x80400123
    ld.w        s1,s4,0x711      # s1 = 0x22fcc000
    ld.b        s2,s4,0x111      # s2 = 0x123
    sltu        t5,s1,s2         # t5 = 0x0
    sra.w       t4,s1,s2         # t4 = 0x045f9800
    # beq         t1,t5,end
    bgeu        s1,t4,FEEDBACK   # 跳过L5
L5:
    lu12i.w     a4,0x77cc6       # a4 = 0x77cc6000
    # bne         a4,t4,L3
    nop

    lu12i.w     s0,-0x40300    # s0 = 0xbfd00000
READSERIAL1:
    # lui         s0,-0x40300
.TESTR1:
    ld.b        t0,s0,0x3fc
    andi        t0,t0,0x002
    beq         t0,zero,.TESTR1
    nop
    ld.b        a0,s0,0x3F8
    addi.w      t0,zero,0x54  # char 'T'
    bne         a0,t0,READSERIAL1
    nop

FEEDBACK:
    lu12i.w     s0,-0x40300    # s0 = 0xbfd00000
    la.local    s1,feed
    ld.b        a0,s1,0x0
loop2:
    addi.w      s1,s1,0x1
.TEST:
    ld.b        t0,s0,0x3fc
    andi        t0,t0,0x001
    beq         t0,zero,.TEST
    nop
    st.b        a0,s0,0x3F8
    ld.b        a0,s1,0x0
    bne         a0,zero,loop2
    nop


end:
    beq         zero,zero,end
    nop