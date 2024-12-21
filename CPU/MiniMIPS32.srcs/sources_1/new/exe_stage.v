`include "defines.v"

module exe_stage (

    // 从译码阶段获得的信息
    input  wire [`ALUTYPE_BUS	] 	exe_alutype_i,
    input  wire [`ALUOP_BUS	    ] 	exe_aluop_i,
    input  wire [`REG_BUS 		] 	exe_src1_i,
    input  wire [`REG_BUS 		] 	exe_src2_i,
    input  wire [`REG_ADDR_BUS 	] 	exe_wa_i,
    input  wire 					exe_wreg_i,
    input  wire 					exe_mreg_i,
    input  wire [`REG_BUS 		] 	exe_din_i,
    input  wire [`INST_ADDR_BUS]    exe_debug_wb_pc,  // 供调试使用的PC值，上板测试时务必删除该信号

    
    // 送至执行阶段的信息
    output wire [`ALUOP_BUS	    ] 	exe_aluop_o,
    output wire [`REG_ADDR_BUS 	] 	exe_wa_o,
    output wire 					exe_wreg_o,
    output wire [`REG_BUS 		] 	exe_wd_o,
    output wire 					exe_mreg_o,
    output wire [`REG_BUS 		] 	exe_din_o,
    output wire [`INST_ADDR_BUS] 	debug_wb_pc  // 供调试使用的PC值，上板测试时务必删除该信号
    );

    // 直接传到下一阶段
    assign exe_aluop_o = exe_aluop_i;
    assign exe_wreg_o = exe_wreg_i;
    assign exe_mreg_o = exe_mreg_i;
    assign exe_din_o = exe_din_i;
    assign exe_wa_o = exe_wa_i;
    
    wire [`REG_BUS       ]      logicres;       // 保存逻辑运算的结果
    wire [`REG_BUS       ]      shiftres;       // 保存移位运算结果
    wire [`REG_BUS       ]      arithres;       // 保存算术操作的结果
    
    // 根据内部操作码aluop进行逻辑运算
    assign logicres = (exe_aluop_i == `LOONGARCH32_ANDI )  ? (exe_src1_i & exe_src2_i) : 
                      (exe_aluop_i == `LOONGARCH32_ORI )  ? (exe_src1_i | exe_src2_i) : 
                      (exe_aluop_i == `LOONGARCH32_LU12IW )  ? exe_src2_i : 
                      (exe_aluop_i == `LOONGARCH32_OR )  ? (exe_src1_i | exe_src2_i) :
                      (exe_aluop_i == `LOONGARCH32_XOR )  ? (exe_src1_i ^ exe_src2_i):`ZERO_WORD;
                      
    assign shiftres = (exe_aluop_i == `LOONGARCH32_SRAW )  ? (exe_src2_i >>> exe_src1_i[4:0]) : `ZERO_WORD;
    
    assign arithres = (exe_aluop_i == `LOONGARCH32_ADDIW )  ? (exe_src1_i + exe_src2_i) :
                       (exe_aluop_i == `LOONGARCH32_ADDW )  ? (exe_src1_i + exe_src2_i) :
                       (exe_aluop_i == `LOONGARCH32_PCADDU12I )  ? (exe_src2_i + exe_debug_wb_pc):
                       (exe_aluop_i == `LOONGARCH32_SLTI )  ? (($signed(exe_src2_i) < $signed(exe_src1_i)) ? 32'b1 : 32'b0) :
                       (exe_aluop_i == `LOONGARCH32_LDB)  ? (exe_src1_i + exe_src2_i) :
                       (exe_aluop_i == `LOONGARCH32_STB )  ? (exe_src1_i + exe_src2_i) :
                       (exe_aluop_i == `LOONGARCH32_LDW )  ? (exe_src1_i + exe_src2_i) :
                       (exe_aluop_i == `LOONGARCH32_STW )  ? (exe_src1_i + exe_src2_i) : `ZERO_WORD;
    
    // 根据操作类型alutype确定执行阶段最终的运算结果（既可能是待写入目的寄存器的数据，也可能是访问数据存储器的地址）
    assign exe_wd_o = (exe_alutype_i == `LOGIC    ) ? logicres  : 
                       (exe_alutype_i == `SHIFT    ) ? shiftres  : 
                       (exe_alutype_i == `ARITH    ) ? arithres  : `ZERO_WORD;
                       
    
    assign debug_wb_pc = exe_debug_wb_pc;    // 上板测试时务必删除该语句 

endmodule