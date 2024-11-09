`include "defines.v"

module id_stage(
    //����Ҫʹ���ź�
    // ��ȡָ�׶λ�õ�PCֵ
    input  wire [`INST_ADDR_BUS]    id_pc_i,
    input  wire [`INST_ADDR_BUS]    id_debug_wb_pc,  // ������ʹ�õ�PCֵ���ϰ����ʱ���ɾ�����ź�

    // ��ָ��洢��������ָ����
    input  wire [`INST_BUS     ]    id_inst_i,

    // ��ͨ�üĴ����Ѷ��������� 
    input  wire [`REG_BUS      ]    rd1,
    input  wire [`REG_BUS      ]    rd2,
      
    // ����ִ�н׶ε�������Ϣ
    output wire [`ALUTYPE_BUS  ]    id_alutype_o,
    output wire [`ALUOP_BUS    ]    id_aluop_o,
    output wire [`REG_ADDR_BUS ]    id_wa_o,//[4:0]����
    output wire                      id_wreg_o,
    output wire                      id_mreg_o,
    output wire [`REG_BUS ]         id_din_o,//�¼��������din = rd1 

    // ����ִ�н׶ε�Դ������1��Դ������2
    output wire [`REG_BUS      ]    id_src1_o,
    output wire [`REG_BUS      ]    id_src2_o,
      
    // ������ͨ�üĴ����Ѷ˿ڵ�ʹ�ܺ͵�ַ
    //output wire                     rreg1,
    output wire [`REG_ADDR_BUS ]    ra1,
    //output wire                     rreg2,
    output wire [`REG_ADDR_BUS ]    ra2,
    
    output       [`INST_ADDR_BUS] 	debug_wb_pc,// ������ʹ�õ�PCֵ���ϰ����ʱ���ɾ�����ź�
    output wire [`REG_BUS      ]    debug_id_src1_o,
    output wire [`REG_BUS      ]    debug_id_src2_o,
    output wire [11:0]              debug_imm1,
    output wire [19:0]              debug_imm2
    );
    
    // ����С��ģʽ��ָ֯����
    wire [`INST_BUS] id_inst = {id_inst_i[7:0], id_inst_i[15:8], id_inst_i[23:16], id_inst_i[31:24]};

    // ��ȡָ�����и����ֶε���Ϣ
//    wire [5 :0] op   = id_inst[31:26];
//    wire [5 :0] func = id_inst[5 : 0];
//    wire [4 :0] rd   = id_inst[15:11];
//    wire [4 :0] rs   = id_inst[25:21];
//    wire [4 :0] rt   = id_inst[20:16];
//    wire [4 :0] sa   = id_inst[10: 6];
//    wire [15:0] imm  = id_inst[15: 0]; 
    //loongarch��Ҫ����ָ���и����ֶε���Ϣ����mips��̫һ������Ҫʵ�ֵ�ֻ��3R��I12,I20����ָ��
    wire [5:0] op1 = id_inst[31:26];//ǰ6λ��������1,�����ж�1RI21-type��2RI16-type
    wire [3:0] op2 = id_inst[25:22];//ǰ10λ�ĺ�4λ��������2�������ж�2RI12-type
    wire [6:0] op3 = id_inst[21:15];//ǰ17λ��7λ�������ж�3R-type
    //wire [6:0] oplui = id_inst[31:25];//ǰ7λ�������ж�lui��pcaddu12i�����ǵ���λ����0�����Ը���ǰ��λ���жϾ͹���
    wire [4:0] rd = id_inst[4:0];
    wire [4:0] rj = id_inst[9:5];
    wire [4:0] rk = id_inst[14:10];
    wire [11:0] imm1 = id_inst[21:10];//I12���Ǽ�����
    wire [19:0] imm2 = id_inst[24:5];//I20����������lu12iw��pcaddu12i��
    
    /*-------------------- ��һ�������߼���ȷ����ǰ��Ҫ�����ָ�� --------------------*/
//    wire inst_reg  = ~|op;
//    wire inst_and  = inst_reg& func[5]&~func[4]&~func[3]& func[2]&~func[1]&~func[0];
    wire inst_reg1 = ~|op1;//ֻ��op1ȫ0��ʱ��inst_reg1����1��Ҳ����˵reg1�������ж�ǰ6λȫ0�Ĳ������
    wire inst_reg2 = ~|op2;//ǰ10λ��4λȫ0��inst_reg2������1
    wire inst_reg3 = op1[1] & op1[3] & ~op1[0] & ~op1[2] & ~op1[4] & ~op1[5];//st��ldָ��ǰ6λ��6'b001010��1��3λ��1����������0��reg3��1˵����������ָ��
//addi.w: 000000 1010   i12
    wire addi_w = inst_reg1 & ~op2[0] & op2[1] & ~op2[2] & op2[3];
//add.w:  000000 0000 010 0000   3r
    wire add_w = inst_reg1 & inst_reg2 & ~|op3[3:0] & ~op3[4] & op3[5] & ~op3[6];
//pcaddu12i: 000111   i20
    wire pcaddu12i = op1[0] & op1[1] & op1[2] & ~op1[3] & ~op1[4] & ~op1[5];
//slti: 000000 0000 010 0100   3r
    wire slti = inst_reg1 & inst_reg2 & ~op3[0] & ~op3[1] & op3[2] & ~op3[3] & ~op3[4] & op3[5] & ~op3[6];
//andi: 000000 1101   i12
    wire andi = inst_reg1 & op2[0] & ~op2[1] & op2[2] & op2[3];
//ori: 000000 1110   i12
    wire ori = inst_reg1 & ~op2[0] & op2[1] & op2[2] & op2[3];
//lu12iw: 000101   i20
    wire lu12iw = op1[0] & ~op1[1] & op1[2] & ~op1[3] & ~op1[4] & ~op1[5];
//or: 000000 0000 010 1010   3r
    wire inst_or = inst_reg1 & inst_reg2 & ~op3[0] & op3[1] & ~op3[2] & op3[3] & ~op3[4] & op3[5] & ~op3[6];
//xor: 000000 0000 010 1011   3r
    wire inst_xor = inst_reg1 & inst_reg2 & op3[0] & op3[1] & ~op3[2] & op3[3] & ~op3[4] & op3[5] & ~op3[6];
//sraw: 000000 0000 011 0000   3r
    wire sraw = inst_reg1 & inst_reg2 & ~|op3[3:0] & op3[4] & op3[5] & ~op3[6];
//ldb: 001010 0000   i12
    wire ldb = inst_reg3 & inst_reg2;
//stb: 001010 0100   i12
    wire stb = inst_reg3 & ~op2[0] & ~op2[1] & op2[2] & ~op2[3];
//ldw: 001010 0010   i12
    wire ldw = inst_reg3 & ~op2[0] & op2[1] & ~op2[2] & ~op2[3];
//stw: 001010 0110   i12
    wire stw = inst_reg3 & ~op2[0] & op2[1] & op2[2] & ~op2[3];

   
    /*------------------------------------------------------------------------------*/

    /*-------------------- �ڶ��������߼������ɾ�������ź� --------------------*/
    // ��������alutype
    //alutype��0λ��������1λ���߼���2λ����λ
//    assign id_alutype_o[2] = 1'b0;
//    assign id_alutype_o[1] = inst_and;
//    assign id_alutype_o[0] = 1'b0;
    assign id_alutype_o[0] = (addi_w | add_w | pcaddu12i | slti) | (ldb | stb | ldw | stw);
    assign id_alutype_o[1] = (andi | ori | lu12iw | inst_or | inst_xor);
    assign id_alutype_o[2] = sraw;
    //�ô�ָ����ʱ��������������
    // �ڲ�������aluop
//    assign id_aluop_o[7]   = 1'b0;
//    assign id_aluop_o[6]   = 1'b0;
//    assign id_aluop_o[5]   = 1'b0;
//    assign id_aluop_o[4]   = inst_and;
//    assign id_aluop_o[3]   = inst_and;
//    assign id_aluop_o[2]   = inst_and;
//    assign id_aluop_o[1]   = 1'b0;
//    assign id_aluop_o[0]   = 1'b0;
    assign id_aluop_o[7]   = inst_or;
    assign id_aluop_o[6]   = lu12iw | stw;
    assign id_aluop_o[5]   = ori | stw | ldw;
    assign id_aluop_o[4]   = andi | stb | ldw;
    assign id_aluop_o[3]   = slti | ldb | stb;
    assign id_aluop_o[2]   = pcaddu12i | sraw | ldb;
    assign id_aluop_o[1]   = add_w | inst_xor | sraw;
    assign id_aluop_o[0]   = addi_w | inst_xor;

    // дͨ�üĴ���ʹ���ź�
    //assign id_wreg_o       = inst_and;
    /*always @(*)begin
    if(id_aluop_o == 8'b00001100 || id_aluop_o == 8'b00000110)begin
        id_wreg_o <= 0;
     end
     else begin
        id_wreg_o <= 1;
     end
     end*/
    assign id_wreg_o = ~(stb | stw);
    assign id_mreg_o = ldb | ldw;
    // ��ͨ�üĴ����Ѷ˿�1ʹ���ź�
    //assign rreg1 = `READ_ENABLE;
    
    // ��ͨ�üĴ����Ѷ��˿�2ʹ���ź�
    //assign rreg2 = `READ_ENABLE;
    /*------------------------------------------------------------------------------*/

    // ��ͨ�üĴ����Ѷ˿�1�ĵ�ַΪrs�ֶΣ����˿�2�ĵ�ַΪrt�ֶ�
    // dest = 1ʱra1��rd��0ʱ��rk��ֻ��st��ʱ��destΪ1
    //assign dest = stb | stw;
    assign ra1   =  id_wreg_o ? rk : rd;
    assign ra2   =  rj;
    /*assign rd1 = regs[ra1];
    assign rd2 = regs[ra2];*/
                                            
    // ��ô�д��Ŀ�ļĴ����ĵ�ַ��rt��rd��
    assign id_wa_o  = rd;
    assign id_din_o = rd1;
    //������ʹ���ź�
    wire immsel1 = addi_w | andi | ori | ldb | stb | ldw | stw;
    wire immsel2 = pcaddu12i | lu12iw;
    wire sext = addi_w | ldb | stb | ldw | stw;
    //assign upper = pcaddu12i | lu12iw;
    //assign immsel = addi_w | andi | ori | ldb | stb | ldw | stw | pcaddu12i | lu12iw;
    
   //����������
    wire [31:0] imm1_temp1 = {20'b0,imm1[11:0]};
    wire [31:0] imm1_temp2 = {{20{imm1[11]}},imm1[11:0]};
    wire [31:0] imm2_1 = {imm2,12'b0};
    wire [31:0] imm1_1 = sext ? imm1_temp2 : imm1_temp1;
    
    // ���Դ������1�����shift�ź���Ч����Դ������1Ϊ��λλ��������Ϊ�Ӷ�ͨ�üĴ����Ѷ˿�1��õ�����
    assign id_src1_o = (immsel1 ) ? imm1_1 : rd1 ;
        
    // ���Դ������2�����immsel�ź���Ч����Դ������1Ϊ������������Ϊ�Ӷ�ͨ�üĴ����Ѷ˿�2��õ�����
    assign id_src2_o = (immsel2 ) ? imm2_1 : rd2 ;           
    
    assign debug_id_src1_o = id_src1_o;
    assign debug_id_src2_o = id_src2_o;
    assign debug_imm1 = imm1;
    assign debug_imm2 = imm2;
    assign debug_wb_pc = id_debug_wb_pc;    // �ϰ����ʱ���ɾ�������      

endmodule
