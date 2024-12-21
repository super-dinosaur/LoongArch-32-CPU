`timescale 1ns / 1ps

/*------------------- 全局参数 -------------------*/
`define RST_ENABLE      1'b0                // 复位信号有效  RST_ENABLE
`define RST_DISABLE     1'b1                // 复位信号无效
`define ZERO_WORD       32'h00000000        // 32位的数值0
`define ZERO_DWORD      64'b0               // 64位的数值0
`define WRITE_ENABLE    1'b1                // 使能写
`define WRITE_DISABLE   1'b0                // 禁止写
`define READ_ENABLE     1'b1                // 使能读
`define READ_DISABLE    1'b0                // 禁止读
`define ALUOP_BUS       7 : 0               // 译码阶段的输出aluop_o的宽度
`define SHIFT_ENABLE    1'b1                // 移位指令使能 
`define ALUTYPE_BUS     2 : 0               // 译码阶段的输出alutype_o的宽度  
`define TRUE_V          1'b1                // 逻辑"真"  
`define FALSE_V         1'b0                // 逻辑"假"  
`define CHIP_ENABLE     1'b1                // 芯片使能  
`define CHIP_DISABLE    1'b0                // 芯片禁止  
`define WORD_BUS        31: 0               // 32位宽
`define DOUBLE_REG_BUS  63: 0               // 两倍的通用寄存器的数据线宽度
`define RT_ENABLE       1'b1                // rt选择使能
`define SIGNED_EXT      1'b1                // 符号扩展使能
`define IMM_ENABLE      1'b1                // 立即数选择使能
`define UPPER_ENABLE    1'b1                // 立即数移位使能
`define MREG_ENABLE     1'b1                // 写回阶段存储器结果选择信号
`define BSEL_BUS        3 : 0               // 数据存储器字节选择信号宽度
`define PC_INIT         32'h80000000        // PC初始值

/*------------------- 指令字参数 -------------------*/
`define INST_ADDR_BUS   31: 0               // 指令的地址宽度
`define INST_BUS        31: 0               // 指令的数据宽度

// 操作类型alutype
`define NOP             3'b000
`define ARITH           3'b001
`define LOGIC           3'b010
`define MOVE            3'b011
`define SHIFT           3'b100

`define STOP            1'b1                // 流水线暂停
`define NOSTOP          1'b0                // 流水线不暂停

    // 内部操作码aluop
//`define MINIMIPS32_LUI             8'h05
//`define MINIMIPS32_MFHI            8'h0C
//`define MINIMIPS32_MFLO            8'h0D
//`define MINIMIPS32_SLL             8'h11
//`define MINIMIPS32_MULT            8'h14
//`define MINIMIPS32_ADD             8'h18
//`define MINIMIPS32_ADDIU           8'h19
//`define MINIMIPS32_SUBU            8'h1B
//`define MINIMIPS32_AND             8'h1C
//`define MINIMIPS32_ORI             8'h1D
//`define MINIMIPS32_SLT             8'h26
//`define MINIMIPS32_SLTIU           8'h27
//`define MINIMIPS32_LB              8'h90
//`define MINIMIPS32_LW              8'h92
//`define MINIMIPS32_SB              8'h98
//`define MINIMIPS32_SW              8'h9A

//LOONGARCH32的14条指令（level2）
`define LOONGARCH32_ZERO            8'h00
`define LOONGARCH32_ADDIW           8'h01
`define LOONGARCH32_ADDW            8'h02
`define LOONGARCH32_PCADDU12I       8'h04
//随机算数指令1条
`define LOONGARCH32_SLTI            8'h08
//
`define LOONGARCH32_ANDI            8'h10
`define LOONGARCH32_ORI             8'h20
`define LOONGARCH32_LU12IW          8'h40
`define LOONGARCH32_OR              8'h80
`define LOONGARCH32_XOR             8'h03
//随机指令1条
`define LOONGARCH32_SRAW            8'h06
//
`define LOONGARCH32_LDB             8'h0C
`define LOONGARCH32_STB             8'h18
`define LOONGARCH32_LDW             8'h30
`define LOONGARCH32_STW             8'h60

/*------------------- 通用寄存器堆参数 -------------------*/
`define REG_BUS         31: 0               // 寄存器数据宽度
`define REG_ADDR_BUS    4 : 0               // 寄存器的地址宽度
`define REG_NUM         32                  // 寄存器数量32个
`define REG_NOP         5'b00000            // 零号寄存器