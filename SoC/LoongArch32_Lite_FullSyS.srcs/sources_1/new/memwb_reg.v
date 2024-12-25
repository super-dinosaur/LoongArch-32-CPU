`include "defines.v"

module memwb_reg (
    input  wire                     cpu_clk_50M,
	input  wire                     cpu_rst_n,

	// 来自访存阶段的信息
	input  wire [`REG_ADDR_BUS  ]   mem_wa,
	input  wire                     mem_wreg,
	input  wire [`REG_BUS       ] 	mem_dreg,
	
	input  wire  					mem_mreg,  //new
	input  wire [3:0]               mem_dre,   //new
	input  wire  					mem_rom_dce,  //new
    input  wire  					mem_ein,      //new

	// 送至写回阶段的信息 
	output reg  [`REG_ADDR_BUS  ]   wb_wa,
	output reg                      wb_wreg,
	output reg  [`REG_BUS       ]   wb_dreg,
	
	output reg                      wb_mreg, //new
	output reg [3:0]                wb_dre,   //new
	output reg  					wb_rom_dce,  //new
    output reg  					wb_ein      //new
    );

    always @(posedge cpu_clk_50M) begin
		// 复位的时候将送至写回阶段的信息清0
		if (cpu_rst_n == `RST_ENABLE) begin
			wb_wa                 <= `REG_NOP;
			wb_wreg               <= `WRITE_DISABLE;
			wb_dreg               <= `ZERO_WORD;
			wb_mreg               <= `READ_DISABLE;
			wb_dre                <= 4'b0000;
			wb_rom_dce            <= 0;
			wb_ein                <= 0;
		end
		// 将来自访存阶段的信息寄存并送至写回阶段
		else begin
			wb_wa 	              <= mem_wa;
			wb_wreg               <= mem_wreg;
			wb_dreg               <= mem_dreg;
			wb_mreg               <= mem_mreg;
			wb_dre                <= mem_dre;
			wb_rom_dce            <= mem_rom_dce;
			wb_ein                <= mem_ein;
		end
	end

endmodule