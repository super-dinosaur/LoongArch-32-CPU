`include "defines.v"

module ifid_reg (
	input  wire 						cpu_clk_50M,
	input  wire 						cpu_rst_n,

	// 来自取指阶段的信息  
	input  wire [`INST_ADDR_BUS]       if_pc,
	input  wire [`INST_ADDR_BUS]       if_debug_wb_pc, // 供调试使用的PC值，上板测试时务必删除该信号
	
	input   wire [`BSEL_BUS    ]       stall,
	
	input   wire                       jtsel2reg,
	output  reg                       jtsel2id,
	
	// 送至译码阶段的信息  
	output reg  [`INST_ADDR_BUS]       id_pc,
	output reg  [`INST_ADDR_BUS] 	   id_debug_wb_pc  // 供调试使用的PC值，上板测试时务必删除该信号
	);

	always @(posedge cpu_clk_50M) begin
	    if (cpu_rst_n == `RST_ENABLE) begin
			id_pc 	<= `PC_INIT;
			id_debug_wb_pc <= `PC_INIT;   // 上板测试时务必删除该语句
			jtsel2id    <= 0;
		end
		if(stall[1] == `STOP && stall[2] == `NOSTOP) begin  //取指阶段暂停，译码阶段不暂停
		// 取指阶段暂停时pc为0
			id_pc 	     <= `ZERO_WORD; 
			id_debug_wb_pc <= `ZERO_WORD;
			jtsel2id   <= 0;
		end
		else if(stall[1] == `NOSTOP) begin
		// 将来自取指阶段的信息寄存并送至译码阶段
			id_pc	<=  if_pc;	
			id_debug_wb_pc <= if_debug_wb_pc;   // 上板测试时务必删除该语句
			jtsel2id    <=  jtsel2reg;
		end
	end

endmodule