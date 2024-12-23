## id_stage

`id_wreg_o`指示当前指令是否需要写入通用寄存器

`id_mreg_o`指示该指令是否要进行访存操作（load or store）

`id_din_o`：用于指示待写入寄存器的数据，根据forward1和forward2的值，选择合适的数据源（EXE的写回、MEM的写回数据或者是寄存器堆读出来的数据rd1）

`jtsel`: 跳转使能信号

```verilog
    assign jtsel = (beq) ? (id_src1_o == id_src2_o) :
                   (bne) ? (id_src1_o != id_src2_o) : 
                   (bgeu) ? (id_src1_o <=  id_src2_o):1'b0;
```

`id_wreg_o = (jtsel2id == 1)?0:~(stb | stw | bne | beq | bgeu);`如果是分支跳转、store的话一定不需要使能写寄存器

`exe2id_wa`：forwarding来的值放在现在这个指令阶段的哪个寄存器

`exe2id_wd`：刚从exe回来的结果，data

`id_din_o`：抽象数据结构，代表现在rd或者rk位置上推来的值，或者NULL