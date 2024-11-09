#include "trap.h"    
    .org 0x0
    .text
    .global _start
_start:
    lu12i.w     $a0, -0x7fc00    # $a0 = 0x80400000
    ori         $a1, $a0, 0x100

    HIT_GOOD_TRAP









