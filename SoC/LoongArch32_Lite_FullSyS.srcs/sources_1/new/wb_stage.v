`include "defines.v"

module wb_stage(

    // 从访存阶段获得的信息
	input  wire [`REG_ADDR_BUS  ] wb_wa_i,
	input  wire                   wb_wreg_i,
	input  wire [`REG_BUS       ] wb_dreg_i,
	
	input  wire                   wb_mreg_i,     //new
	input  wire [`REG_BUS       ] wb_dm_i,       //new
	input  wire [3:0]             wb_dre_i,      //new
	input  wire [`REG_BUS       ] rom_dm_i,        //new
    input  wire [`REG_BUS       ] data_i,        //new
    input  wire                   wb_rom_dce_i,  //new
    input  wire                   wb_ein_i,      //new

    // 写回目的寄存器的数据
    output wire [`REG_ADDR_BUS  ] wb_wa_o,
	output wire                   wb_wreg_o,
    output wire [`WORD_BUS      ] wb_wd_o
    );
    wire [`REG_BUS       ] dm;
    wire [`REG_BUS       ] rom_dm;
    assign dm =  (wb_dre_i == 4'b1000) ? {24'b0, wb_dm_i[31:24]} :
                 (wb_dre_i == 4'b0100) ? {24'b0, wb_dm_i[23:16]} : 
                 (wb_dre_i == 4'b0010) ? {24'b0, wb_dm_i[15:8]}  :
                 (wb_dre_i == 4'b0001) ? {24'b0, wb_dm_i[7:0]}   : 
                 (wb_dre_i == 4'b0011) ? {16'b0, wb_dm_i[7:0],wb_dm_i[15:8]}  :
                 (wb_dre_i == 4'b1100) ? {16'b0, wb_dm_i[23:16],wb_dm_i[31:24]} :
                 (wb_dre_i == 4'b1111) ? {wb_dm_i[7:0],wb_dm_i[15:8],wb_dm_i[23:16],wb_dm_i[31:24]} : 32'b0;
    assign rom_dm =  (wb_dre_i == 4'b1000) ? {24'b0, rom_dm_i[31:24]} :
                     (wb_dre_i == 4'b0100) ? {24'b0, rom_dm_i[23:16]} : 
                     (wb_dre_i == 4'b0010) ? {24'b0, rom_dm_i[15:8]}  :
                     (wb_dre_i == 4'b0001) ? {24'b0, rom_dm_i[7:0]}   : 
                     (wb_dre_i == 4'b0011) ? {16'b0, rom_dm_i[7:0],rom_dm_i[15:8]}  :
                     (wb_dre_i == 4'b1100) ? {16'b0, rom_dm_i[23:16],rom_dm_i[31:24]} :
                     (wb_dre_i == 4'b1111) ? {rom_dm_i[7:0],rom_dm_i[15:8],rom_dm_i[23:16],rom_dm_i[31:24]} : 32'b0;
    assign wb_wa_o      = wb_wa_i;
    assign wb_wreg_o    = wb_wreg_i;
    assign wb_wd_o      = (wb_rom_dce_i == 1) ? rom_dm : 
                          (wb_ein_i == 1)     ? data_i : 
                          (wb_mreg_i == 1)    ? dm     : wb_dreg_i;
    
endmodule
