`include "defines.v"


module MCU(
    input  wire [`ALUOP_BUS	    ] 	mcu_aluop_i,
    input  wire [`REG_BUS 		] 	mcu_wd_i,
    
    output wire [3 : 0]   mcu_dre,
    output wire           mcu_rom_dce,
    output wire           mcu_ram_dce,
    output wire [3 : 0]   mcu_we,
    output wire           mcu_stallreg,
    output wire           mcu_ein,
    output wire           mcu_eout
    );
    assign mcu_rom_dce = (mcu_aluop_i == `LOONGARCH32_LD_W && mcu_wd_i[31 : 16] >= 16'h8000 && mcu_wd_i[31 : 16] <= 16'h803F) ? 1 : 
                         (mcu_aluop_i == `LOONGARCH32_LD_B && mcu_wd_i[31 : 16] >= 16'h8000 && mcu_wd_i[31 : 16] <= 16'h803F) ? 1 : 0;
    assign mcu_ram_dce = (mcu_aluop_i == `LOONGARCH32_LD_W && mcu_wd_i[31 : 16] >= 16'h8040 && mcu_wd_i[31 : 16] <= 16'h807F) ? 1 : 
                         (mcu_aluop_i == `LOONGARCH32_ST_W && mcu_wd_i[31 : 16] >= 16'h8040 && mcu_wd_i[31 : 16] <= 16'h807F) ? 1 :
                         (mcu_aluop_i == `LOONGARCH32_LD_B && mcu_wd_i[31 : 16] >= 16'h8040 && mcu_wd_i[31 : 16] <= 16'h807F) ? 1 : 
                         (mcu_aluop_i == `LOONGARCH32_ST_B && mcu_wd_i[31 : 16] >= 16'h8040 && mcu_wd_i[31 : 16] <= 16'h807F) ? 1 : 0;
    assign mcu_dre[3] = (mcu_aluop_i == `LOONGARCH32_LD_B) & (mcu_wd_i[1 : 0] == 2'b00) | (mcu_aluop_i == `LOONGARCH32_LD_W);
    assign mcu_dre[2] = (mcu_aluop_i == `LOONGARCH32_LD_B) & (mcu_wd_i[1 : 0] == 2'b01) | (mcu_aluop_i == `LOONGARCH32_LD_W);
    assign mcu_dre[1] = (mcu_aluop_i == `LOONGARCH32_LD_B) & (mcu_wd_i[1 : 0] == 2'b10) | (mcu_aluop_i == `LOONGARCH32_LD_W);
    assign mcu_dre[0] = (mcu_aluop_i == `LOONGARCH32_LD_B) & (mcu_wd_i[1 : 0] == 2'b11) | (mcu_aluop_i == `LOONGARCH32_LD_W);
    assign mcu_we[3] = (mcu_aluop_i == `LOONGARCH32_ST_B) & (mcu_wd_i[1 : 0] == 2'b00) | (mcu_aluop_i == `LOONGARCH32_ST_W);
    assign mcu_we[2] = (mcu_aluop_i == `LOONGARCH32_ST_B) & (mcu_wd_i[1 : 0] == 2'b01) | (mcu_aluop_i == `LOONGARCH32_ST_W);
    assign mcu_we[1] = (mcu_aluop_i == `LOONGARCH32_ST_B) & (mcu_wd_i[1 : 0] == 2'b10) | (mcu_aluop_i == `LOONGARCH32_ST_W);
    assign mcu_we[0] = (mcu_aluop_i == `LOONGARCH32_ST_B) & (mcu_wd_i[1 : 0] == 2'b11) | (mcu_aluop_i == `LOONGARCH32_ST_W);
    
    assign mcu_stallreg = (mcu_rom_dce == 1) ? 1 : 0;
    
    assign mcu_ein  = (mcu_aluop_i == `LOONGARCH32_LD_W && mcu_wd_i[31 : 16] == 16'hBFD0) ? 1 : 
                      (mcu_aluop_i == `LOONGARCH32_LD_B && mcu_wd_i[31 : 16] == 16'hBFD0) ? 1 : 0;
    assign mcu_eout = (mcu_aluop_i == `LOONGARCH32_ST_W && mcu_wd_i[31 : 16] == 16'hBFD0) ? 1 : 
                      (mcu_aluop_i == `LOONGARCH32_ST_B && mcu_wd_i[31 : 16] == 16'hBFD0) ? 1 : 0;                 
                     
endmodule
