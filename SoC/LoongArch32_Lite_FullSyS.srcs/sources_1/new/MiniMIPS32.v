`include "defines.v"

module MiniMIPS32(
    input  wire                  cpu_clk_50M,
    input  wire                  cpu_rst_n,
    
    // inst_rom
    output wire [`INST_ADDR_BUS] iaddr,
    output wire                  ice,
    input  wire [`INST_BUS]      inst,
    
    // mem2rom   new
    input  wire [`REG_BUS 		]  rom_dm,
    output wire                    mem_rom_dce_o,
    output wire [`REG_BUS 	     ] mem_wd_i,
    
    //外设访问   new
    output wire                    mem_ein_o,
    output wire                    mem_eout,
    input  wire [`REG_BUS 		]  data_i,
    output wire [`REG_BUS 		]  data_o,
    output wire                    finish1,
    output wire                    finish2,
    output wire [31:0]              number1,
//    //测试输出
//    output wire  [`REG_BUS] 	regs0,
//	output wire  [`REG_BUS] 	regs1,
//	output wire  [`REG_BUS] 	regs2,
//	output wire  [`REG_BUS] 	regs3,
//	output wire  [`REG_BUS] 	regs4,
//	output wire  [`REG_BUS] 	regs5,
//	output wire  [`REG_BUS] 	regs6,
//	output wire  [`REG_BUS] 	regs7,
//	output wire  [`REG_BUS] 	regs8,
//	output wire  [`REG_BUS] 	regs9,
//	output wire  [`REG_BUS] 	regs10,
//	output wire  [`REG_BUS] 	regs11,
//	output wire  [`REG_BUS] 	regs12,
//	output wire  [`REG_BUS] 	regs13,
//	output wire  [`REG_BUS] 	regs14,
//	output wire  [`REG_BUS] 	regs15,
//	output wire  [`REG_BUS] 	regs16,
//	output wire  [`REG_BUS] 	regs17,
//	output wire  [`REG_BUS] 	regs18,
//	output wire  [`REG_BUS] 	regs19,
//	output wire  [`REG_BUS] 	regs20,
//	output wire  [`REG_BUS] 	regs21,
//	output wire  [`REG_BUS] 	regs22,
//	output wire  [`REG_BUS] 	regs23,
//	output wire  [`REG_BUS] 	regs24,
//	output wire  [`REG_BUS] 	regs25,
//	output wire  [`REG_BUS] 	regs26,
//	output wire  [`REG_BUS] 	regs27,
//	output wire  [`REG_BUS] 	regs28,
//	output wire  [`REG_BUS] 	regs29,
//	output wire  [`REG_BUS] 	regs30,
//	output wire  [`REG_BUS] 	regs31,
	
//	//记得删除
//	output wire [`WORD_BUS      ] pc,
//	output wire [`REG_BUS       ] wb_wd_o,
//	output wire [`REG_BUS       ]      arithres,
//	output wire [`REG_BUS 	     ] id_src1_o,
//	output wire [`REG_BUS      ]    rd1,
//	output wire inst_2R12I_normal,
//	output wire inst_addiw,
//	output wire [16:0] op17,
//	output wire [`ALUOP_BUS     ] id_aluop_o,
//	output wire [`REG_BUS 		]  mem_din_i,
//	output wire [`REG_BUS       ] dm,
//	output wire [3 : 0]           mem_dre_o
    output  wire [`REG_BUS       ] wb_wd_o
    );

    wire [`WORD_BUS      ] pc;

    // 连接IF/ID模块与译码阶段ID模块的变量 
    wire [`WORD_BUS      ] id_pc_i;
    
    // 连接译码阶段ID模块与通用寄存器Regfile模块的变量 
//    wire 				   re1;
//    wire [`REG_ADDR_BUS  ] ra1;
//    wire [`REG_BUS       ] rd1;
//    wire 				   re2;
//    wire [`REG_ADDR_BUS  ] ra2;
//    wire [`REG_BUS       ] rd2;
    
    wire [`ALUOP_BUS     ] id_aluop_o;
    wire [`ALUTYPE_BUS   ] id_alutype_o;
    wire [`REG_BUS 	     ] id_src1_o;
    wire [`REG_BUS 	     ] id_src2_o;
    wire 				   id_wreg_o;
    wire [`REG_ADDR_BUS  ] id_wa_o;
    wire                   id_mreg_o;  //new
    wire [`REG_BUS      ]  id_din_o;   //new
    wire [1 : 0]           id_jtsel_o;  //new
    wire [`INST_ADDR_BUS]  id_pc_o;     //new
    
    wire [4 : 0]           exe2id_wa;     //new
    wire                   exe2id_wreg;   //new
    wire [4 : 0]           mem2id_wa;     //new
    wire                   mem2id_wreg;   //new
    wire [`REG_BUS      ]  exe2id_wd;     //new
    wire [`REG_BUS      ]  mem2id_wd;     //new
    wire                   exe2id_mreg;   //new
    wire                   mem2id_mreg;   //new
    wire                   stallreg_id;   //new
    
    wire [`ALUOP_BUS     ] exe_aluop_i;
    wire [`ALUTYPE_BUS   ] exe_alutype_i;
    wire [`REG_BUS 	     ] exe_src1_i;
    wire [`REG_BUS 	     ] exe_src2_i;
    wire 				   exe_wreg_i;
    wire [`REG_ADDR_BUS  ] exe_wa_i;
    wire  				   exe_mreg_i; //new
    wire [`REG_BUS 		]  exe_din_i;  //new

    wire [`REG_BUS 	     ] exe_hi_i;
    wire [`REG_BUS 	     ] exe_lo_i;
    
    wire [`ALUOP_BUS     ] exe_aluop_o;
    wire 				   exe_wreg_o;
    wire [`REG_ADDR_BUS  ] exe_wa_o;
    wire [`REG_BUS 	     ] exe_wd_o;
    wire  				   exe_mreg_o;  //new
    wire [`REG_BUS 		]  exe_din_o;   //new
    wire [`ALUOP_BUS     ] mem_aluop_i;
    wire 				   mem_wreg_i;
    wire [`REG_ADDR_BUS  ] mem_wa_i;
    wire  				   mem_mreg_i; //new
    wire [`REG_BUS 		]  mem_din_i;  //new

    wire 				   mem_wreg_o;
    wire [`REG_ADDR_BUS  ] mem_wa_o;
    wire [`REG_BUS 	     ] mem_dreg_o;
    wire  				   mem_mreg_o;  //new
    wire [`REG_BUS       ]mem_dm_o;   //new
    wire [3:0]            mem_dre_o;   //new
    wire                  stallreg_mem; //new
    
    wire 				   wb_wreg_i;
    wire [`REG_ADDR_BUS  ] wb_wa_i;
    wire [`REG_BUS       ] wb_dreg_i;
    wire                   wb_mreg_i;    //new
	wire [`REG_BUS       ] wb_dm_i;      //new
	wire [3:0]             wb_dre_i;     //new
	wire                   wb_rom_dce_i; //new
	wire                   wb_ein_i;     //new

    wire 				   wb_wreg_o;
    wire [`REG_ADDR_BUS  ] wb_wa_o;
    //wire [`REG_BUS       ] wb_wd_o;
    
    wire [3:0]             stall;
    
    assign finish1 = (pc >= 32'h80000090) ? 1 : 0;//斐波那契数列完成，finish1 = 1 //80000058
    assign finish2 = (pc >= 32'h800001f8) ? 1 : 0;//全部完成，finish2 = 1；       //80000bc4
    if_stage if_stage0(.cpu_clk_50M(cpu_clk_50M), .cpu_rst_n(cpu_rst_n),
        .stall(stall),            //new
        .pc(pc), .ice(ice), .iaddr(iaddr),
        
        .if_jtsel_i(id_jtsel_o),  //new
        .if_idpc_i(id_pc_o),       //new
        .number1(number1)
    );
    
    ifid_reg ifid_reg0(.cpu_clk_50M(cpu_clk_50M), .cpu_rst_n(cpu_rst_n),
        .stall(stall),            //new
        .if_pc(pc),.id_pc(id_pc_i)
    );

    id_stage id_stage0(.cpu_clk_50M(cpu_clk_50M), .cpu_rst_n(cpu_rst_n),
        .id_pc_i(id_pc_i), 
        .id_inst_i(inst),
        .id_exe2id_wa_i(exe2id_wa),     //new
        .id_exe2id_wreg_i(exe2id_wreg), //new
        .id_mem2id_wa_i(mem2id_wa),     //new
        .id_mem2id_wreg_i(mem2id_wreg), //new
        .id_exe2id_wd_i(exe2id_wd),     //new
        .id_mem2id_wd_i(mem2id_wd),     //new
        .id_exe2id_mreg_i(exe2id_mreg), //new
        .id_mem2id_mreg_i(mem2id_mreg), //new
        .stall(stall),
        //.rd1(rd1), .rd2(rd2),
        //.rreg1(re1), .rreg2(re2), 	  
        //.ra1(ra1), .ra2(ra2), 
        .id_aluop_o(id_aluop_o), .id_alutype_o(id_alutype_o),
        .id_src1_o(id_src1_o), .id_src2_o(id_src2_o),
        .id_wa_o(id_wa_o), .id_wreg_o(id_wreg_o),
        .id_mreg_o(id_mreg_o),   //new
        .id_din_o(id_din_o),     //new
        .id_wbwreg_i(wb_wreg_o), 
        .id_wbwa_i(wb_wa_o),
        .id_wbwd_i(wb_wd_o),
        .id_jtsel_o(id_jtsel_o),  //new
        .id_pc_o(id_pc_o),     //new
        .id_stallreg_o(stallreg_id)   //new
    );
    
    //该寄存器被移动至id_stage
//    regfile regfile0(.cpu_clk_50M(cpu_clk_50M), .cpu_rst_n(cpu_rst_n),
//        .we(wb_wreg_o), .wa(wb_wa_o), .wd(wb_wd_o),
//        .re1(re1), .ra1(ra1), .rd1(rd1),
//        .re2(re2), .ra2(ra2), .rd2(rd2)
//    );
    
    idexe_reg idexe_reg0(.cpu_clk_50M(cpu_clk_50M), .cpu_rst_n(cpu_rst_n),
        .stall(stall), //new
        .id_alutype(id_alutype_o), .id_aluop(id_aluop_o),
        .id_src1(id_src1_o), .id_src2(id_src2_o),
        .id_wa(id_wa_o), .id_wreg(id_wreg_o),
        .id_mreg(id_mreg_o),.id_din(id_din_o),  //new
        .exe_alutype(exe_alutype_i), .exe_aluop(exe_aluop_i),
        .exe_src1(exe_src1_i), .exe_src2(exe_src2_i), 
        .exe_wa(exe_wa_i), .exe_wreg(exe_wreg_i),
        .exe_mreg(exe_mreg_i),.exe_din(exe_din_i)  //new
    );
    
    exe_stage exe_stage0(
        .exe_alutype_i(exe_alutype_i), .exe_aluop_i(exe_aluop_i),
        .exe_src1_i(exe_src1_i), .exe_src2_i(exe_src2_i),
        .exe_wa_i(exe_wa_i), .exe_wreg_i(exe_wreg_i),
        .exe_mreg_i(exe_mreg_i), //new
        .exe_din_i(exe_din_i),   //new
        .exe_aluop_o(exe_aluop_o),
        .exe_wa_o(exe_wa_o), .exe_wreg_o(exe_wreg_o), .exe_wd_o(exe_wd_o),
        .exe_mreg_o(exe_mreg_o),  //new
        .exe_din_o(exe_din_o),    //new
        .exe_exe2id_wa_o(exe2id_wa),     //new
        .exe_exe2id_wreg_o(exe2id_wreg), //new
        .exe_exe2id_wd_o(exe2id_wd),     //new
        .exe_exe2id_mreg_o(exe2id_mreg)  //new
    );
        
    exemem_reg exemem_reg0(.cpu_clk_50M(cpu_clk_50M), .cpu_rst_n(cpu_rst_n),
        .stall(stall), //new
        .exe_aluop(exe_aluop_o),
        .exe_wa(exe_wa_o), .exe_wreg(exe_wreg_o), .exe_wd(exe_wd_o),
        .exe_mreg(exe_mreg_o),.exe_din(exe_din_o), //new
        .mem_aluop(mem_aluop_i),
        .mem_wa(mem_wa_i), .mem_wreg(mem_wreg_i), .mem_wd(mem_wd_i),
        .mem_mreg(mem_mreg_i),.mem_din(mem_din_i) //new
    );

    mem_stage mem_stage0(.cpu_clk_50M(cpu_clk_50M),.cpu_rst_n(cpu_rst_n),   //new
        .mem_aluop_i(mem_aluop_i),
        .mem_wa_i(mem_wa_i), .mem_wreg_i(mem_wreg_i), .mem_wd_i(mem_wd_i),
        .mem_mreg_i(mem_mreg_i), //new
        .mem_din_i(mem_din_i),   //new
        .mem_wa_o(mem_wa_o), .mem_wreg_o(mem_wreg_o), .mem_dreg_o(mem_dreg_o),
        .mem_mreg_o(mem_mreg_o),  //new
        .mem_dm_o(mem_dm_o),      //new
        .mem_dre_o(mem_dre_o),    //new
        .mem_mem2id_wa_o(mem2id_wa),     //new
        .mem_mem2id_wreg_o(mem2id_wreg), //new
        .mem_mem2id_wd_o(mem2id_wd),     //new
        .mem_mem2id_mreg_o(mem2id_mreg), //new
        .mem_rom_dce_o(mem_rom_dce_o),   //new
        .mem_stallreg_o(stallreg_mem),   //new
        .mem_ein_o(mem_ein_o),           //new
        .mem_eout(mem_eout),             //new
        .data_o(data_o)                  //new
    );
    	
    memwb_reg memwb_reg0(.cpu_clk_50M(cpu_clk_50M), .cpu_rst_n(cpu_rst_n),
        .mem_wa(mem_wa_o), .mem_wreg(mem_wreg_o), .mem_dreg(mem_dreg_o),
        .mem_mreg(mem_mreg_o), //new
        .mem_dre(mem_dre_o),   //new
        .mem_rom_dce(mem_rom_dce_o),  //new
        .mem_ein(mem_ein_o),          //new
        .wb_wa(wb_wa_i), .wb_wreg(wb_wreg_i), .wb_dreg(wb_dreg_i),
        .wb_mreg(wb_mreg_i),   //new
        .wb_dre(wb_dre_i),     //new
        .wb_rom_dce(wb_rom_dce_i),  //new
        .wb_ein(wb_ein_i)           //new
    );

    wb_stage wb_stage0(
        .wb_wa_i(wb_wa_i), .wb_wreg_i(wb_wreg_i), .wb_dreg_i(wb_dreg_i),
        .wb_mreg_i(wb_mreg_i),  //new
	    .wb_dm_i(mem_dm_o),      //new
	    .wb_dre_i(wb_dre_i),     //new
        .rom_dm_i(rom_dm),      //new
        .data_i(data_i),        //new
        .wb_rom_dce_i(wb_rom_dce_i),  //new
        .wb_ein_i(wb_ein_i),          //new
        .wb_wa_o(wb_wa_o), .wb_wreg_o(wb_wreg_o), .wb_wd_o(wb_wd_o)
    );
    
    SCU SCU0(
        .cpu_clk_50M(cpu_clk_50M),
        .cpu_rst_n(cpu_rst_n),
    
        .stallreg_id(stallreg_id),
        .stallreg_mem(stallreg_mem),
    
        .stall(stall)
    );

endmodule
