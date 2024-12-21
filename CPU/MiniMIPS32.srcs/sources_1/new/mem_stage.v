`include "defines.v"

module mem_stage (

    // 从执行阶段获得的信息
    input  wire [`ALUOP_BUS     ]       mem_aluop_i,
    input  wire [`REG_ADDR_BUS  ]       mem_wa_i,
    input  wire                         mem_wreg_i,
    input  wire [`REG_BUS       ]       mem_wd_i,
    
    input  wire                         mem_mreg_i,//mreg要送出去，din不需要送出去了
    input  wire [`REG_BUS       ]       mem_din_i,//
    
    input  wire [`INST_ADDR_BUS]        mem_debug_wb_pc,  // 供调试使用的PC值，上板测试时务必删除该信号
    
    // 送至写回阶段的信息
    output wire [`REG_ADDR_BUS  ]       mem_wa_o,
    output wire                         mem_wreg_o,
    output wire [`REG_BUS       ]       mem_dreg_o,
    
    output wire                         mem_mreg_o,//
    output wire [`BSEL_BUS      ]       dre,//
    
    output wire                         dce,//
    output wire [`INST_ADDR_BUS ]       daddr,//
    output wire [`BSEL_BUS      ]       we,//
    output wire [`REG_BUS       ]       din,//
    
    output wire [`INST_ADDR_BUS] 	    debug_wb_pc  // 供调试使用的PC值，上板测试时务必删除该信号
    );

    // 如果当前不是访存指令，则只需要把从执行阶段获得的信息直接输出
    assign mem_wa_o     = mem_wa_i;
    assign mem_wreg_o   = mem_wreg_i;
    assign mem_dreg_o   = mem_wd_i;
    assign mem_mreg_o   = mem_mreg_i;
    
    //确定当前访存指令
    wire ldb = (mem_aluop_i == `LOONGARCH32_LDB);
    wire ldw = (mem_aluop_i == `LOONGARCH32_LDW);
    wire stb = (mem_aluop_i == `LOONGARCH32_STB);
    wire stw = (mem_aluop_i == `LOONGARCH32_STW);
    
    //获得dre数据存储器读字节使能信号
    assign dre[3] = ((ldb | stb) & (mem_wd_i[1:0] == 2'b00)) | ldw | stw;//
    assign dre[2] = ((ldb | stb) & (mem_wd_i[1:0] == 2'b01)) | ldw | stw;//
    assign dre[1] = ((ldb | stb) & (mem_wd_i[1:0] == 2'b10)) | ldw | stw;//3
    assign dre[0] = ((ldb | stb) & (mem_wd_i[1:0] == 2'b11)) | ldw | stw;//4
    
    //数据存储器使能信号，这4个访存指令都要dce = 1
    assign dce = (ldb | ldw | stb | stw);
    
    assign daddr = mem_wd_i;
    
    //写字节使能信号,stb和stw两个指令需要
    assign we[3] = (stb | stw) ? dre[3] : 1'b0;
    assign we[2] = (stb | stw) ? dre[2] : 1'b0;
    assign we[1] = (stb | stw) ? dre[1] : 1'b0;
    assign we[0] = (stb | stw) ? dre[0] : 1'b0;
    
    //待写入数据存储器的数据
    wire [`WORD_BUS] din_reverse = {mem_din_i[7:0], mem_din_i[15:8], mem_din_i[23:16], mem_din_i[31:24]};//按小端序存进数据存储器
    wire [`WORD_BUS] din_byte    = {mem_din_i[7:0], mem_din_i[7:0], mem_din_i[7:0], mem_din_i[7:0]};
    
    assign din = (we == 4'b1111           ) ? din_reverse :
                  (we == 4'b1000           ) ? din_byte : 
                  (we == 4'b0100           ) ? din_byte :
                  (we == 4'b0010           ) ? din_byte :
                  (we == 4'b0001           ) ? din_byte : `ZERO_WORD;
                  
    assign debug_wb_pc = mem_debug_wb_pc;    // 上板测试时务必删除该语句 

endmodule