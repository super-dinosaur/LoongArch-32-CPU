## FORWARDING

**0. 考虑以下场景：**

```assembly
ADD R1, R2, R2 // R1 = R2 + R3
SUB R4, R1, R5 // R4 = R1 - R5
```

为了性能，我们让盼望R1的结果在写回前，把值给到SUB，但上述汇编中SUB高度依赖ADD，于是引发了数据冒险。如何提前把R1的值给到SUB，同时不发生数据冒险，是定向前推要解决的事情。

如果对id_stage中部分变量仍感困惑，可见12.22提交的repo/id_stage.md. 

*注：exe2id_wd应该是在SUB中前推到哪个寄存器*

---

**id_src1_o, id_src2_o的取值 **

一共只有I20，I12，3R三种场景需要考虑

**1.第一种情况I12（addi.w)**

![addi.w](E:\LAB\2024.10\MIPS\loongarch-lite\repo\img\addiw.png)

immsel1 = 1, id_src1_o = imm1_1, 这里面的imm1_1是sext后的imm1

immsel2 = 0, id_src2_o = rj前推来的值

**2.第二种情况I20(lu12iw)**

![lu12i.w](E:\LAB\2024.10\MIPS\loongarch-lite\repo\img\lu12iw.png)

immsel1 = 0, id_src1_o = rd || rk || 0, 如果是lu12i.w的话就是不需要值，因为直接rd=[{imm2_1}...0]

immsel2 = 1, id_src2_o = imm2_1

**3.第三种情况3R(and)**

![and](E:\LAB\2024.10\MIPS\loongarch-lite\repo\img\and.png)

immsel1 = 0, id_src1_o = rd || rk || 0, 如果是and的话，就可能会是rk，表示exe的结果被前推到rk上了

immsel2 = 0, id_src2_o = rj || 0, 如果是and的话，就可能会是rj，表示exe的结果被前推到rj上了