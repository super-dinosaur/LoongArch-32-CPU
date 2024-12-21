## FORWARDING

**0. 考虑以下场景：**

```assembly
ADD R1, R2, R2 // R1 = R2 + R3
SUB R4, R1, R5 // R4 = R1 - R5
```

为了性能，我们让盼望R1的结果在写回前，把值给到SUB，但上述汇编中SUB高度依赖ADD，于是引发了数据冒险。如何提前把R1的值给到SUB，同时不发生数据冒险，是定向前推要解决的事情。

如果对id_stage中部分变量仍感困惑，可见12.22提交的repo/id_stage.md.

**1. **