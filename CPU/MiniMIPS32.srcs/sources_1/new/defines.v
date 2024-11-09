`timescale 1ns / 1ps

/*------------------- ȫ�ֲ��� -------------------*/
`define RST_ENABLE      1'b0                // ��λ�ź���Ч  RST_ENABLE
`define RST_DISABLE     1'b1                // ��λ�ź���Ч
`define ZERO_WORD       32'h00000000        // 32λ����ֵ0
`define ZERO_DWORD      64'b0               // 64λ����ֵ0
`define WRITE_ENABLE    1'b1                // ʹ��д
`define WRITE_DISABLE   1'b0                // ��ֹд
`define READ_ENABLE     1'b1                // ʹ�ܶ�
`define READ_DISABLE    1'b0                // ��ֹ��
`define ALUOP_BUS       7 : 0               // ����׶ε����aluop_o�Ŀ���
`define SHIFT_ENABLE    1'b1                // ��λָ��ʹ�� 
`define ALUTYPE_BUS     2 : 0               // ����׶ε����alutype_o�Ŀ���  
`define TRUE_V          1'b1                // �߼�"��"  
`define FALSE_V         1'b0                // �߼�"��"  
`define CHIP_ENABLE     1'b1                // оƬʹ��  
`define CHIP_DISABLE    1'b0                // оƬ��ֹ  
`define WORD_BUS        31: 0               // 32λ��
`define DOUBLE_REG_BUS  63: 0               // ������ͨ�üĴ����������߿���
`define RT_ENABLE       1'b1                // rtѡ��ʹ��
`define SIGNED_EXT      1'b1                // ������չʹ��
`define IMM_ENABLE      1'b1                // ������ѡ��ʹ��
`define UPPER_ENABLE    1'b1                // ��������λʹ��
`define MREG_ENABLE     1'b1                // д�ؽ׶δ洢�����ѡ���ź�
`define BSEL_BUS        3 : 0               // ���ݴ洢���ֽ�ѡ���źſ���
`define PC_INIT         32'h80000000        // PC��ʼֵ

/*------------------- ָ���ֲ��� -------------------*/
`define INST_ADDR_BUS   31: 0               // ָ��ĵ�ַ����
`define INST_BUS        31: 0               // ָ������ݿ���

// ��������alutype
`define NOP             3'b000
`define ARITH           3'b001
`define LOGIC           3'b010
`define MOVE            3'b011
`define SHIFT           3'b100

    // �ڲ�������aluop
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

//LOONGARCH32��14��ָ�level2��
`define LOONGARCH32_ADDIW           8'h01
`define LOONGARCH32_ADDW            8'h02
`define LOONGARCH32_PCADDU12I       8'h04
//�������ָ��1��
`define LOONGARCH32_SLTI            8'h08
//
`define LOONGARCH32_ANDI            8'h10
`define LOONGARCH32_ORI             8'h20
`define LOONGARCH32_LU12IW          8'h40
`define LOONGARCH32_OR              8'h80
`define LOONGARCH32_XOR             8'h03
//���ָ��1��
`define LOONGARCH32_SRAW            8'h06
//
`define LOONGARCH32_LDB             8'h0C
`define LOONGARCH32_STB             8'h18
`define LOONGARCH32_LDW             8'h30
`define LOONGARCH32_STW             8'h60

/*------------------- ͨ�üĴ����Ѳ��� -------------------*/
`define REG_BUS         31: 0               // �Ĵ������ݿ���
`define REG_ADDR_BUS    4 : 0               // �Ĵ����ĵ�ַ����
`define REG_NUM         32                  // �Ĵ�������32��
`define REG_NOP         5'b00000            // ��żĴ���