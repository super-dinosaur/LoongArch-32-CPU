`include "defines.v"

module mem_stage (
    input  wire 					    cpu_clk_50M, //new
    input  wire 					    cpu_rst_n,   //new

    // 从执行阶段获得的信息
    input  wire [`ALUOP_BUS     ]       mem_aluop_i,
    input  wire [`REG_ADDR_BUS  ]       mem_wa_i,
    input  wire                         mem_wreg_i,
    input  wire [`REG_BUS       ]       mem_wd_i,
    
    input  wire  					    mem_mreg_i, //new
    input  wire [`REG_BUS 		]       mem_din_i,  //new
    
    // 送至写回阶段的信息
    output wire [`REG_ADDR_BUS  ]       mem_wa_o,
    output wire                         mem_wreg_o,
    output wire [`REG_BUS       ]       mem_dreg_o,
    
    
    output wire  					    mem_mreg_o,  //new
    output wire [`REG_BUS       ]       mem_dm_o,   //new
    output wire [3 : 0]                 mem_dre_o,  //new
    output wire [`REG_ADDR_BUS  ]       mem_mem2id_wa_o,     //new
    output wire                         mem_mem2id_wreg_o,   //new
    output wire [`REG_BUS       ]       mem_mem2id_wd_o,     //new
    output wire                         mem_mem2id_mreg_o,   //new
    output wire                         mem_rom_dce_o,       //new
    output wire                         mem_stallreg_o,      //new
    output wire                         mem_ein_o,           //new
    output wire                         mem_eout,            //new
    output reg  [`REG_BUS       ]       data_o               //new
    );
    wire [`REG_BUS       ] daddr;
    wire                   ram_dce;
    wire [`REG_BUS       ] dm;
    wire [`REG_BUS 		 ] din_reverse;
    wire [3 : 0]           we;
    // 如果当前不是访存指令，则只需要把从执行阶段获得的信息直接输出
    assign mem_wa_o     = mem_wa_i;
    assign mem_wreg_o   = mem_wreg_i;
    assign mem_dreg_o   = mem_wd_i;
    assign mem_mreg_o   = mem_mreg_i;
    assign din_reverse = {mem_din_i[7:0],mem_din_i[15:8],mem_din_i[23:16],mem_din_i[31:24]};
    
    MCU MCU0(.mcu_aluop_i(mem_aluop_i),
    .mcu_wd_i(mem_wd_i),
    .mcu_dre(mem_dre_o),
    .mcu_rom_dce(mem_rom_dce_o),
    .mcu_ram_dce(ram_dce),
    .mcu_we(we),
    .mcu_stallreg(mem_stallreg_o),
    .mcu_ein(mem_ein_o),
    .mcu_eout(mem_eout)
    );
    
    data_ram data_ram0 (
        .clka(cpu_clk_50M),         // input wire clka
        .ena(ram_dce),              // input wire ena
        .wea(we),                   // input wire [3 : 0] wea
        .addra(mem_wd_i[12:2]),     // input wire [10 : 0] addra
        .dina(din_reverse),         // input wire [31 : 0] dina
        .douta(dm)                  // output wire [31 : 0] douta
    );
    assign mem_dm_o = dm;
    
    assign mem_mem2id_wa_o = mem_wa_i;
    assign mem_mem2id_wreg_o = mem_wreg_i;
    assign mem_mem2id_wd_o = mem_wd_i;
    assign mem_mem2id_mreg_o = mem_mreg_i;

    always @(*) begin
        if ( mem_eout == 0 ) begin
            data_o = 32'hffffffff;
        end
        else begin
            if ( we == 4'b1000 ) begin
                data_o = {24'b0,din_reverse[31:24]};
            end
            else if ( we == 4'b0100 ) begin
                data_o = {24'b0,din_reverse[23:16]};
            end
            else if ( we == 4'b0010 ) begin
                data_o = {24'b0,din_reverse[15:8]};
            end
            else if ( we == 4'b0001 ) begin
                data_o = {24'b0,din_reverse[7:0]};
            end
            else if ( we == 4'b1111 ) begin
                data_o = din_reverse;
            end
        end
    end
    
endmodule