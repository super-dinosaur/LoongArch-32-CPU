`include "defines.v"

module id_stage(
    //添加传入寄存器的时钟和复位信号
    input  wire 						cpu_clk_50M,
	input  wire 						cpu_rst_n,
    
    // 从取指阶段获得的PC值
    input  wire [`INST_ADDR_BUS]    id_pc_i,

    // 从指令存储器读出的指令字
    input  wire [`INST_BUS     ]    id_inst_i,
    
    //删除了input rd1和rd2
    //添加了由wb阶段传到寄存器的信号
    input  wire                     id_wbwreg_i,        //new
    input  wire [`REG_ADDR_BUS ]    id_wbwa_i,          //new
    input  wire [`REG_BUS      ]    id_wbwd_i,          //new
    
    //添加了定向前推用管脚
    input  wire [4 : 0]             id_exe2id_wa_i,     //new
    input  wire                     id_exe2id_wreg_i,   //new
    input  wire [4 : 0]             id_mem2id_wa_i,     //new
    input  wire                     id_mem2id_wreg_i,   //new
    input  wire [`REG_BUS      ]    id_exe2id_wd_i,     //new
    input  wire [`REG_BUS      ]    id_mem2id_wd_i,     //new
    input  wire                     id_exe2id_mreg_i,   //new
    input  wire                     id_mem2id_mreg_i,   //new
    input  wire [3 : 0]             stall,              //new
    
    // 送至执行阶段的译码信息
    output wire [`ALUTYPE_BUS  ]    id_alutype_o,
    output wire [`ALUOP_BUS    ]    id_aluop_o,
    output wire [`REG_ADDR_BUS ]    id_wa_o,
    output wire                     id_wreg_o,

    // 送至执行阶段的源操作数1、源操作数2
    output wire [`REG_BUS      ]    id_src1_o,
    output wire [`REG_BUS      ]    id_src2_o,
    output wire                     id_mreg_o,       //new
    output wire [`REG_BUS      ]    id_din_o,        //new
    output wire [1 : 0]             id_jtsel_o,      //new
    output wire [`INST_ADDR_BUS]    id_pc_o,         //new
    output wire                     id_stallreg_o    //new
    
    //删除了output rreg1 ra1 rrg2 ra2
    );
    
    // 根据小端模式组织指令字
    wire [`INST_BUS] id_inst = {id_inst_i[7:0], id_inst_i[15:8], id_inst_i[23:16], id_inst_i[31:24]};
    
    // 送至读通用寄存器堆端口的使能和地址
    wire                     rreg1;
    wire [`REG_ADDR_BUS ]    ra1;
    wire                     rreg2;
    wire [`REG_ADDR_BUS ]    ra2;
    wire [`INST_BUS     ]    inst;
    wire [16:0]              op17;
    // 提取指令字中各个字段的信息
    assign  op17  = inst[31:15];
    wire [4 :0] rd    = inst[4 : 0];
    wire [4 :0] rj    = inst[9 : 5];
    wire [4 :0] rk    = inst[14:10];
    wire [11:0] imm12 = inst[21:10];
    wire [15:0] imm16 = inst[25:10];
    wire [19:0] imm20 = inst[24: 5];

    wire immsel;
    wire sext;
    wire upper;
    wire pcadd;
    wire rdsel;
    wire [1:0] fwrd1;
    wire [1:0] fwrd2;
    wire [1:0] equ;
    
    
    reg [`INST_BUS     ] last_inst;
    reg [3:0]            last_stall;
    
    always @(posedge cpu_clk_50M) begin
        if (cpu_rst_n == `RST_ENABLE) begin
            last_inst  <= id_inst;
            last_stall <= 4'b0000;
        end
        else begin
            last_stall <= stall;
            if ( last_stall[1] == 0 ) begin
                last_inst  <= id_inst;
            end
            else begin
            end
        end
    end
    
    assign inst = ( last_stall[1] == 1 ) ? last_inst : id_inst;

    DCU DCU0(.dcu_op17(op17),
    .dcu_ra1(ra1),
    .dcu_ra2(ra2),
    .dcu_exe2id_wa(id_exe2id_wa_i),
    .dcu_exe2id_wreg(id_exe2id_wreg_i),
    .dcu_mem2id_wa(id_mem2id_wa_i),
    .dcu_mem2id_wreg(id_mem2id_wreg_i),
    .dcu_equ(equ),
    .dcu_exe2id_mreg(id_exe2id_mreg_i),
    .dcu_mem2id_mreg(id_mem2id_mreg_i),
    .dcu_wbwreg(id_wbwreg_i),
    .dcu_wbwa(id_wbwa_i),
    .dcu_wbwd(id_wbwd_i),
    
    .dcu_wreg(id_wreg_o),
    .dcu_alutype(id_alutype_o),
    .dcu_aluop(id_aluop_o),
    .dcu_rreg1(rreg1),
    .dcu_rreg2(rreg2),
    .dcu_mreg(id_mreg_o),
    .dcu_immsel(immsel),
    .dcu_sext(sext),
    .dcu_upper(upper),
    .dcu_pcadd(pcadd),
    .dcu_rdsel(rdsel),
    .dcu_fwrd1(fwrd1),
    .dcu_fwrd2(fwrd2),
    .dcu_jtsel(id_jtsel_o),
    .dcu_stallreg_id(id_stallreg_o)
    );

    // 从通用寄存器堆读出的数据 
    wire [`REG_BUS      ]    rd1;
    wire [`REG_BUS      ]    rd2;
    
    // 读通用寄存器堆端口1的地址为rj字段，读端口2的地址为rk字段
    assign ra1   = rj;
    assign ra2   = (rdsel == 1) ? rd : rk;
    
    regfile regfile0(.cpu_clk_50M(cpu_clk_50M), .cpu_rst_n(cpu_rst_n),
        .we(id_wbwreg_i), .wa(id_wbwa_i), .wd(id_wbwd_i),
        .re1(rreg1), .ra1(ra1), .rd1(rd1),
        .re2(rreg2), .ra2(ra2), .rd2(rd2)
    );
    

                                            
    // 获得待写入目的寄存器的地址（rt或rd）
    assign id_wa_o      = rd;

    // 获得源操作数1。如果shift信号有效，则源操作数1为移位位数；否则根据定向前推判断从读通用寄存器堆端口1获得的数据
    //LoongArch32应该没有移位数？
    //针对pcaddu12i指令
    assign id_src1_o = (pcadd == `TRUE_V) ? id_pc_i            : 
                       (fwrd1 == 2'b00  ) ? rd1                :
                       (fwrd1 == 2'b01  ) ? id_exe2id_wd_i     :
                       (fwrd1 == 2'b10  ) ? id_mem2id_wd_i     :
                       (fwrd1 == 2'b11  ) ? id_wbwd_i          :   rd1;
    
    //获得位移后立即数，如果upper有效则选择左移，如果upper无效且sext有效则符号拓展，如果upper无效且sext无效则零拓展
    wire [31:0] imm32;
    assign imm32 = (upper == `TRUE_V) ? ({imm20,12'b0}) : 
                   (sext  == `TRUE_V) ? ({ {20{imm12[11]}} , imm12}) : ({20'b0,imm12});
    
    // 获得源操作数2。如果immsel信号有效，则源操作数2为立即数；否则根据定向前推判断从读通用寄存器堆端口2获得的数据
    assign id_src2_o = (immsel == `TRUE_V) ? imm32             : 
                       (fwrd2 == 2'b00  ) ? rd2                :
                       (fwrd2 == 2'b01  ) ? id_exe2id_wd_i     :
                       (fwrd2 == 2'b10  ) ? id_mem2id_wd_i     :   
                       (fwrd2 == 2'b11  ) ? id_wbwd_i          :   rd2;
    
    //获得写存储器时地址
    assign id_din_o =  (fwrd2 == 2'b00  ) ? rd2                :
                       (fwrd2 == 2'b01  ) ? id_exe2id_wd_i     :
                       (fwrd2 == 2'b10  ) ? id_mem2id_wd_i     :   
                       (fwrd2 == 2'b11  ) ? id_wbwd_i          :   rd2;
    
    //分支条件判断
    assign equ = (id_src1_o == id_src2_o) ? `EQUAL : 
                 (id_src1_o >  id_src2_o) ? `GREATER :
                 (id_src1_o <  id_src2_o) ? `LESS : 2'b11;
                 
    //跳转地址计算
    assign id_pc_o = { {14{imm16[15]}},imm16,2'b00} + id_pc_i;

endmodule
