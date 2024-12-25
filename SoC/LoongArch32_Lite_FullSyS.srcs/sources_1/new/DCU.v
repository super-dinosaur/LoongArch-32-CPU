`timescale 1ns / 1ps
`include "defines.v"

module DCU(
    input  wire [16 : 0]         dcu_op17,
    input  wire [4 : 0]          dcu_ra1,
    input  wire [4 : 0]          dcu_ra2,
    input  wire [4 : 0]          dcu_exe2id_wa,
    input  wire                  dcu_exe2id_wreg,
    input  wire [4 : 0]          dcu_mem2id_wa,
    input  wire                  dcu_mem2id_wreg,
    input  wire [1 : 0]          dcu_equ,
    input  wire                  dcu_exe2id_mreg,
    input  wire                  dcu_mem2id_mreg,
    input  wire                  dcu_wbwreg,
    input  wire [`REG_ADDR_BUS ] dcu_wbwa,
    input  wire [`REG_BUS      ] dcu_wbwd,
    
    output wire                  dcu_wreg,
    output wire [2 : 0]          dcu_alutype,
    output wire [7 : 0]          dcu_aluop,
    output wire                  dcu_rreg1,
    output wire                  dcu_rreg2,
    output wire                  dcu_mreg,
    output wire                  dcu_immsel,
    output wire                  dcu_sext,
    output wire                  dcu_upper,
    output wire                  dcu_pcadd,
    output wire                  dcu_rdsel,
    output wire [1 : 0]          dcu_fwrd1,
    output wire [1 : 0]          dcu_fwrd2,
    output wire [1 : 0]          dcu_jtsel,
    output wire                  dcu_stallreg_id,
    
    output wire inst_2R12I_normal,
    output wire inst_addiw
    );
    /*-------------------- ��һ�������߼���ȷ����ǰ��Ҫ�����ָ��? --------------------*/
    // 3R��ָ��
    wire inst_3R = ~|dcu_op17[16:6];//���ʵ�ֵ�?3R��ָ��op�ֶθ�11λ��Ϊ0��������ȡ 
    wire inst_addw = inst_3R &  dcu_op17[5] & ~dcu_op17[4] & ~dcu_op17[3] & ~dcu_op17[2] & ~dcu_op17[1] & ~dcu_op17[0];
    wire inst_or   = inst_3R &  dcu_op17[5] & ~dcu_op17[4] &  dcu_op17[3] & ~dcu_op17[2] &  dcu_op17[1] & ~dcu_op17[0];
    wire inst_xor  = inst_3R &  dcu_op17[5] & ~dcu_op17[4] &  dcu_op17[3] & ~dcu_op17[2] &  dcu_op17[1] &  dcu_op17[0];
    wire inst_sraw = inst_3R &  dcu_op17[5] &  dcu_op17[4] & ~dcu_op17[3] & ~dcu_op17[2] & ~dcu_op17[1] & ~dcu_op17[0];
    
    // 2R12I��ָ��
    assign inst_2R12I_normal = ~|dcu_op17[16:11] & ~inst_3R;//���?2R12i��ָ���в�����ʵ��ָ��op�ֶθ�6λΪ0���м�
    assign inst_addiw = inst_2R12I_normal &  dcu_op17[10] & ~dcu_op17[9] &  dcu_op17[8] & ~dcu_op17[7];
    wire inst_slti = inst_2R12I_normal &  dcu_op17[10] & ~dcu_op17[9] &  ~dcu_op17[8] & ~dcu_op17[7];
    wire inst_andi  = inst_2R12I_normal &  dcu_op17[10] &  dcu_op17[9] & ~dcu_op17[8] &  dcu_op17[7];
    wire inst_ori   = inst_2R12I_normal &  dcu_op17[10] &  dcu_op17[9] &  dcu_op17[8] & ~dcu_op17[7];

    //ָ��lu12i.w��pacddu12i
    wire inst_20I = ~|dcu_op17[16:14] & ~inst_3R & ~inst_2R12I_normal;
    wire inst_lu12iw    = inst_20I &  dcu_op17[13] & ~dcu_op17[12] &  dcu_op17[11] &  ~dcu_op17[10];
    wire inst_pcaddu12i = inst_20I &  dcu_op17[13] &  dcu_op17[12] &  dcu_op17[11] &  ~dcu_op17[10];
    
    //2R12I�ͷô�ָ��
    wire inst_2R12I_mem = ~|dcu_op17[16:15] & (dcu_op17[14:11] == 4'b1010) & ~inst_3R & ~inst_2R12I_normal & ~inst_20I;
    wire inst_ldb   = inst_2R12I_mem & ~dcu_op17[10] & ~dcu_op17[9] & ~dcu_op17[8] & ~dcu_op17[7];
    wire inst_ldw   = inst_2R12I_mem & ~dcu_op17[10] & ~dcu_op17[9] &  dcu_op17[8] & ~dcu_op17[7];
    wire inst_stb   = inst_2R12I_mem & ~dcu_op17[10] &  dcu_op17[9] & ~dcu_op17[8] & ~dcu_op17[7];
    wire inst_stw   = inst_2R12I_mem & ~dcu_op17[10] &  dcu_op17[9] &  dcu_op17[8] & ~dcu_op17[7];
    
    // I16λ
    wire inst_beq   = ~dcu_op17[16] &  dcu_op17[15] & ~dcu_op17[14] &  dcu_op17[13] &  dcu_op17[12] & ~dcu_op17[11];
    wire inst_bne   = ~dcu_op17[16] &  dcu_op17[15] & ~dcu_op17[14] &  dcu_op17[13] &  dcu_op17[12] &  dcu_op17[11];
    wire inst_bgeu  = ~dcu_op17[16] &  dcu_op17[15] &  dcu_op17[14] & ~dcu_op17[13] &  dcu_op17[12] &  dcu_op17[11];
    /*------------------------------------------------------------------------------*/

    /*-------------------- �ڶ��������߼������ɾ�������ź�? --------------------*/
 // ��������alutype
    assign dcu_alutype[2] = inst_sraw;
    assign dcu_alutype[1] = inst_ori | inst_andi | inst_or | inst_xor ;
    assign dcu_alutype[0] = inst_addiw | inst_ldb | inst_ldw | inst_stb | inst_stw | inst_addw | inst_slti | inst_pcaddu12i | inst_lu12iw; 

    // �ڲ�������aluop
    assign dcu_aluop[7]   = inst_ldb | inst_ldw | inst_stb | inst_stw | inst_pcaddu12i;
    assign dcu_aluop[6]   = 1'b0;
    assign dcu_aluop[5]   = inst_slti; // inst_slti:0x27->0010 0111
    assign dcu_aluop[4]   = inst_sraw | inst_addw | inst_addiw | inst_or | inst_andi | inst_ori | inst_xor | inst_ldb | inst_ldw | inst_stb | inst_stw | inst_pcaddu12i;
    assign dcu_aluop[3]   = inst_addw | inst_addiw | inst_or | inst_andi | inst_ori | inst_xor | inst_stb | inst_stw | inst_pcaddu12i;
    assign dcu_aluop[2]   = inst_lu12iw | inst_andi | inst_ori | inst_xor | inst_slti;
    assign dcu_aluop[1]   = inst_sraw | inst_or | inst_xor | inst_slti | inst_ldw | inst_stw | inst_pcaddu12i;
    assign dcu_aluop[0]   = inst_lu12iw | inst_addiw | inst_ori | inst_slti | inst_pcaddu12i;
    
    // дͨ�üĴ���ʹ���ź�
    assign dcu_wreg       = ~inst_stb & ~inst_stw & ~inst_beq & ~inst_bne & ~inst_bgeu;
    
    // ��λʹ��ָ��
    wire shift = 0;
    //Ӧ�ò���Ҫ��λʹ�ܣ�

    //ȷ���ڶ�����������Դ���źţ��Ĵ���or��������
    assign dcu_immsel = inst_2R12I_normal | inst_2R12I_mem | inst_20I;
    //1Ϊ������
    
    //ȷ��Ŀ�ļĴ�����rt����rd���ź�
    assign dcu_rdsel = inst_stw | inst_stb | inst_beq | inst_bne | inst_bgeu;
    //����ź���ԭ��ܹ��ܲ�ͬ

    //�����������з�����չ��������չ���ź�
    assign dcu_sext = inst_addiw | inst_ldb | inst_ldw | inst_stb | inst_stw; 
    //sextΪ1ʱ�Ƿ�����չ
    
    //���ظ߰���ʹ���ź�
    assign dcu_upper = inst_lu12iw | inst_pcaddu12i;

    // �洢�����Ĵ���ʹ���ź�
    assign dcu_mreg = inst_ldb | inst_ldw;

    // ��ͨ�üĴ����Ѷ˿�1ʹ���ź�
    assign dcu_rreg1 = inst_3R | inst_2R12I_normal | inst_2R12I_mem | inst_beq | inst_bne | inst_bgeu;
    
    // ��ͨ�üĴ����Ѷ��˿�2ʹ���ź�
    assign dcu_rreg2 = inst_3R | inst_stb | inst_stw | inst_beq | inst_bne | inst_bgeu;

    //���pcaddu12iָ����ź�?
    assign dcu_pcadd = inst_pcaddu12i;
    
    //����ǰ�ƼĴ����ж�
    assign dcu_fwrd1 = (dcu_rreg1 == 0) ? 2'b00 :
                       (dcu_ra1 == dcu_exe2id_wa && dcu_exe2id_wreg == `WRITE_ENABLE && dcu_exe2id_mreg == `READ_DISABLE) ? 2'b01 : 
                       (dcu_ra1 == dcu_mem2id_wa && dcu_mem2id_wreg == `WRITE_ENABLE && dcu_mem2id_mreg == `READ_DISABLE) ? 2'b10 :
                       (dcu_ra1 == dcu_wbwa      && dcu_wbwreg      == `WRITE_ENABLE ) ? 2'b11 : 2'b00;
    assign dcu_fwrd2 = (dcu_rreg2 == 0) ? 2'b00 :
                       (dcu_ra2 == dcu_exe2id_wa && dcu_exe2id_wreg == `WRITE_ENABLE && dcu_exe2id_mreg == `READ_DISABLE) ? 2'b01 : 
                       (dcu_ra2 == dcu_mem2id_wa && dcu_mem2id_wreg == `WRITE_ENABLE && dcu_mem2id_mreg == `READ_DISABLE) ? 2'b10 :
                       (dcu_ra2 == dcu_wbwa      && dcu_wbwreg      == `WRITE_ENABLE ) ? 2'b11 : 2'b00;
    
    //��ת�����趨
    assign dcu_jtsel = (inst_beq  == 1 && dcu_equ == `EQUAL) ? 1 : 
                       (inst_bne  == 1 && (dcu_equ == `GREATER || dcu_equ == `LESS)) ? 1 :
                       (inst_bgeu == 1 && (dcu_equ == `GREATER || dcu_equ == `EQUAL)) ? 1 : 0;

    //��ͣ�����趨
    assign dcu_stallreg_id = (dcu_ra1 == dcu_exe2id_wa && dcu_exe2id_wreg == `WRITE_ENABLE && dcu_exe2id_mreg == `READ_ENABLE) ? 1 : 
                             (dcu_ra1 == dcu_mem2id_wa && dcu_mem2id_wreg == `WRITE_ENABLE && dcu_mem2id_mreg == `READ_ENABLE) ? 1 :
                             (dcu_ra2 == dcu_exe2id_wa && dcu_exe2id_wreg == `WRITE_ENABLE && dcu_exe2id_mreg == `READ_ENABLE) ? 1 : 
                             (dcu_ra2 == dcu_mem2id_wa && dcu_mem2id_wreg == `WRITE_ENABLE && dcu_mem2id_mreg == `READ_ENABLE) ? 1 : 0;
    /*------------------------------------------------------------------------------*/
endmodule
