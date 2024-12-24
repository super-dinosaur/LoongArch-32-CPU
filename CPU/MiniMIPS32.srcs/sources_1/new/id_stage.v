`include "defines.v"
module id_stage(
    //不需要使能信号
    // 从取指阶段获得的PC值
    input  wire [`INST_ADDR_BUS]    id_pc_i,
    input  wire [`INST_ADDR_BUS]    id_debug_wb_pc,  // 供调试使用的PC值，上板测试时务必删除该信号

    // 从指令存储器读出的指令字
    input  wire [`INST_BUS     ]    id_inst_i,

    // 从通用寄存器堆读出的数据 
    input  wire [`REG_BUS      ]    rd1,
    input  wire [`REG_BUS      ]    rd2,
    
    // 从执行阶段获得的写回信号，定向前推
    input  wire                     exe2id_wreg,
    input  wire [`REG_ADDR_BUS ]    exe2id_wa,
    input  wire [`INST_BUS     ]    exe2id_wd,

    // 从访存阶段获得的写回信号，定向前推
    input  wire                     mem2id_wreg,
    input  wire [`REG_ADDR_BUS ]    mem2id_wa,
    input  wire [`INST_BUS     ]    mem2id_wd1,
    input  wire [`INST_BUS     ]    mem2id_wd2,
    
    input  wire                 jtsel2id,
    
    // 送至执行阶段的译码信息
    output wire [`ALUTYPE_BUS  ]    id_alutype_o,
    output wire [`ALUOP_BUS    ]    id_aluop_o,
    output wire [`REG_ADDR_BUS ]    id_wa_o,//[4:0]宽度
    output wire                      id_wreg_o,
    output wire                      id_mreg_o,
    output wire [`REG_BUS ]         id_din_o,//新加入变量，din = rd1 

    // 送至执行阶段的源操作数1、源操作数2
    output wire [`REG_BUS      ]    id_src1_o,
    output wire [`REG_BUS      ]    id_src2_o,
      
    // 送至读通用寄存器堆端口的使能和地址
    //output wire                     rreg1,
    output wire [`REG_ADDR_BUS ]    ra1,
    //output wire                     rreg2,
    output wire [`REG_ADDR_BUS ]    ra2,
    
    
    
    output       [`INST_ADDR_BUS] 	debug_wb_pc,// 供调试使用的PC值，上板测试时务必删除该信号
    output wire [`REG_BUS      ]    debug_id_src1_o,
    output wire [`REG_BUS      ]    debug_id_src2_o,
    output wire [11:0]              debug_imm1,
    output wire [19:0]              debug_imm2,
    
    // 转移信号
    output wire [`INST_ADDR_BUS]    jump_addr,
    output wire                     jtsel,
    
    //流水线暂停
    input  wire                     exe2id_mreg,
    input  wire                     mem2id_mreg,
    // 译码阶段暂停信号
    output wire                     stallreg_id
    );
    
    // 根据小端模式组织指令字
    wire [`INST_BUS] id_inst = {id_inst_i[7:0], id_inst_i[15:8], id_inst_i[23:16], id_inst_i[31:24]};

    // 提取指令字中各个字段的信息
//    wire [5 :0] op   = id_inst[31:26];
//    wire [5 :0] func = id_inst[5 : 0];
//    wire [4 :0] rd   = id_inst[15:11];
//    wire [4 :0] rs   = id_inst[25:21];
//    wire [4 :0] rt   = id_inst[20:16];
//    wire [4 :0] sa   = id_inst[10: 6];
//    wire [15:0] imm  = id_inst[15: 0]; 
    //loongarch需要更改指令中各个字段的信息，和mips不太一样，需要实现的只有3R，I12,I20三种指令
    wire [5:0] op1 = id_inst[31:26];//前6位，操作数1,可以判断1RI21-type，2RI16-type
    wire [3:0] op2 = id_inst[25:22];//前10位的后4位，操作数2，可以判断2RI12-type
    wire [6:0] op3 = id_inst[21:15];//前17位后7位，可以判断3R-type
    //wire [6:0] oplui = id_inst[31:25];//前7位，用来判断lui和pcaddu12i，但是第七位都是0，所以根据前六位来判断就够了
    wire [4:0] rd = id_inst[4:0];
    wire [4:0] rj = id_inst[9:5];
    wire [4:0] rk = id_inst[14:10];
    wire [11:0] imm1 = id_inst[21:10];//I12的那几个数
    wire [19:0] imm2 = id_inst[24:5];//I20的两个数（lu12iw和pcaddu12i）
    wire [15:0] imm3 = id_inst[25:10]; //I16(beq\bne\bgeu)
    
    /*-------------------- 第一级译码逻辑：确定当前需要译码的指令 --------------------*/
//    wire inst_reg  = ~|op;
//    wire inst_and  = inst_reg& func[5]&~func[4]&~func[3]& func[2]&~func[1]&~func[0];
    wire inst_reg1 = ~|op1;//只有op1全0的时候，inst_reg1才是1，也就是说reg1是用来判断前6位全0的操作码的
    wire inst_reg2 = ~|op2;//前10位后4位全0，inst_reg2才能是1
    wire inst_reg3 = op1[1] & op1[3] & ~op1[0] & ~op1[2] & ~op1[4] & ~op1[5];//st和ld指令前6位是6'b001010，1、3位是1，其他都是0，reg3是1说明是这四条指令
//addi.w: 000000 1010   i12
    wire addi_w = inst_reg1 & ~op2[0] & op2[1] & ~op2[2] & op2[3];
//add.w:  000000 0000 010 0000   3r
    wire add_w = inst_reg1 & inst_reg2 & ~|op3[3:0] & ~op3[4] & op3[5] & ~op3[6];
//pcaddu12i: 000111   i20
    wire pcaddu12i = op1[0] & op1[1] & op1[2] & ~op1[3] & ~op1[4] & ~op1[5];
//slti: 000000 1000    i12
    wire slti = inst_reg1 & ~op2[0] & ~op2[1] & ~op2[2] & op2[3];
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
    //beq: 01 0110  i16
    wire beq = ~op1[0] & op1[1] & op1[2] & ~op1[3] & op1[4] & ~op1[5];
//bne: 01 0111  i16
    wire bne = op1[0] & op1[1] & op1[2] & ~op1[3] & op1[4] & ~op1[5];
//bgeu: 01 1011  i16
    wire bgeu = op1[0] & op1[1] & ~op1[2] & op1[3] & op1[4] & ~op1[5];

   
    /*------------------------------------------------------------------------------*/

    /*-------------------- 第二级译码逻辑：生成具体控制信号 --------------------*/
    // 操作类型alutype
    //alutype：0位是算数，1位是逻辑，2位是移位
//    assign id_alutype_o[2] = 1'b0;
//    assign id_alutype_o[1] = inst_and;
//    assign id_alutype_o[0] = 1'b0;
    assign id_alutype_o[0] = (addi_w | add_w | pcaddu12i | slti) | (ldb | stb | ldw | stw);
    assign id_alutype_o[1] = (andi | ori | lu12iw | inst_or | inst_xor);
    assign id_alutype_o[2] = sraw;
    //访存指令暂时搁在算数运算中
    // 内部操作码aluop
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

    
    // 写通用寄存器使能信号
    //assign id_wreg_o       = inst_and;
    /*always @(*)begin
    if(id_aluop_o == 8'b00001100 || id_aluop_o == 8'b00000110)begin
        id_wreg_o <= 0;
     end
     else begin
        id_wreg_o <= 1;
     end
     end*/
    wire dest = ~(stb | stw | bne | beq | bgeu);
    assign id_wreg_o = (jtsel2id == 1) ? 0 : ~(stb | stw | bne | beq | bgeu);
    assign id_mreg_o = (jtsel2id == 1) ? 0 :  (ldb | ldw);
    // 读通用寄存器堆端口1使能信号
    //assign rreg1 = `READ_ENABLE;
    
    // 读通用寄存器堆读端口2使能信号
    //assign rreg2 = `READ_ENABLE;
    /*------------------------------------------------------------------------------*/
    
    // 读通用寄存器堆端口1的地址为rs字段，读端口2的地址为rt字段
    // dest = 1时ra1是rd，0时是rk，只有st的时候dest为1
    //assign dest = stb | stw;
    // 获得待写入目的寄存器的地址（rk或rd）
    assign ra1   =  dest ? rk : rd;
    assign ra2   =  rj;
    assign id_wa_o  = (jtsel2id == 1)? 5'b00000 :rd;
    /*assign rd1 = regs[ra1];
    assign rd2 = regs[ra2];*/
    
    //forward1用来判断是从哪传回来的信号，exe是01，mem是10，否则就是00                                        
    wire [1:0] forward1 = (exe2id_wreg == `WRITE_ENABLE && exe2id_wa == rd) ? 2'b01:
                           (mem2id_wreg == `WRITE_ENABLE && mem2id_wa == rd) ? 2'b10 : 2'b00;
    wire [1:0] forward2 = (exe2id_wreg == `WRITE_ENABLE && exe2id_wa == rk) ? 2'b01:
                           (mem2id_wreg == `WRITE_ENABLE && mem2id_wa == rk) ? 2'b10 : 2'b00;
    wire [1:0] forward3 = (exe2id_wreg == `WRITE_ENABLE && exe2id_wa == rj) ? 2'b01:
                           (mem2id_wreg == `WRITE_ENABLE && mem2id_wa == rj) ? 2'b10 : 2'b00;
    //assign id_din_o = rd1;//不支持定向前推的写法，定向前推需要根据forward判断是否需要定向前推
    assign id_din_o = (forward1 == 2'b01 || forward2 == 2'b01) ? exe2id_wd :
                      (forward1 == 2'b10 || forward2 == 2'b10) ? (id_mreg_o == 1 ? mem2id_wd2 : mem2id_wd1) :
                      (forward1 == 2'b00 && forward2 == 2'b00) ? rd1 : `ZERO_WORD;
    
    //获得相关使能信号
    wire immsel1 = addi_w | andi | ori | slti | ldb | stb | ldw | stw;
    wire immsel2 = pcaddu12i | lu12iw;
    wire sext = addi_w | slti | ldb | stb | ldw | stw;
    //assign upper = pcaddu12i | lu12iw;
    //assign immsel = addi_w | andi | ori | ldb | stb | ldw | stw | pcaddu12i | lu12iw;
    
   //处理立即数
    wire [31:0] imm1_temp1 = {20'b0,imm1[11:0]}; // i12的0扩展
    wire [31:0] imm1_temp2 = {{20{imm1[11]}},imm1[11:0]}; //i12的符号扩展
    wire [31:0] imm2_1 = {imm2,12'b0}; //
    wire [31:0] imm1_1 = sext ? imm1_temp2 : imm1_temp1;
    
    // 获得源操作数1。如果shift信号有效，则源操作数1为移位位数；否则为从读通用寄存器堆端口1获得的数据
    assign id_src1_o = (immsel1 ) ? imm1_1 : id_din_o;
//                       (forward1 == 2'b01 || forward2 == 2'b01) ? exe2id_wd : 
//                       (forward1 == 2'b10 || forward2 == 2'b10) ? mem2id_wd :
//                       (forward1 == 2'b00 && forward2 == 2'b00) ? rd1 : `ZERO_WORD;
        
    // 获得源操作数2。如果immsel信号有效，则源操作数1为立即数；否则为从读通用寄存器堆端口2获得的数据
    assign id_src2_o = (immsel2 ) ? imm2_1 : 
                       (forward3 == 2'b01) ? exe2id_wd :
                       (forward3 == 2'b10) ? (id_mreg_o == 1 ? mem2id_wd2 : mem2id_wd1) :
                       (forward3 == 2'b00) ? rd2 : `ZERO_WORD;
    
    assign debug_id_src1_o = id_src1_o;
    assign debug_id_src2_o = id_src2_o;
    assign debug_imm1 = imm1;
    assign debug_imm2 = imm2;
    assign debug_wb_pc = id_debug_wb_pc;    // 上板测试时务必删除该语句     
    
    // 获得转移地址
    assign jump_addr = id_pc_i + 4 + {{14{imm3[15]}},imm3,2'b0} ; 
    // 获得跳转使能信号
    assign jtsel = (beq) ? (id_src1_o == id_src2_o) :
                   (bne) ? (id_src1_o != id_src2_o) : 
                   (bgeu) ? (id_src1_o <=  id_src2_o):1'b0;
                   
    assign stallreg_id = (((exe2id_wreg == `WRITE_ENABLE && exe2id_wa == ra1 ) || 
                         (exe2id_wreg == `WRITE_ENABLE && exe2id_wa == ra2 )) && (exe2id_mreg == `TRUE_V)) ? `STOP : 
                         (((mem2id_wreg == `WRITE_ENABLE && mem2id_wa == ra1 ) || 
                         (mem2id_wreg == `WRITE_ENABLE && mem2id_wa == ra2 )) && (mem2id_mreg == `TRUE_V)) ? `STOP : `NOSTOP;

endmodule
