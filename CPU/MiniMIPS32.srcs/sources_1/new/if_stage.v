`include "defines.v"

module if_stage (
    input 	wire 					cpu_clk_50M,
    input 	wire 					cpu_rst_n,
    
    // 从译码阶段获得的跳转地址
    input   wire [`INST_ADDR_BUS]   jump_addr,//跳转地址
    input   wire                    jtsel,//跳转使能信号
    
    input   wire [`BSEL_BUS     ]   stall,//流水线暂停
    
    output  wire                    jtsel2id,
    output  wire                     ice,
    output 	reg  [`INST_ADDR_BUS] 	pc,
    output 	     [`INST_ADDR_BUS]	iaddr,
    output       [`INST_ADDR_BUS] 	debug_wb_pc  // 供调试使用的PC值，上板测试时务必删除该信号
    );
    
    wire [`INST_ADDR_BUS] pc_next; 
    //assign pc_next = pc + 4;                  // 计算下一条指令的地址
    assign pc_next = jtsel ? jump_addr : pc + 4;                  // 计算带跳转的下一条指令的地址
    
    reg ce;
    always @(posedge cpu_clk_50M) begin
		if (cpu_rst_n == `RST_ENABLE)
			ce <= `CHIP_DISABLE;		      // 复位的时候指令存储器禁用  
		else begin
			ce <= `CHIP_ENABLE; 		      // 复位结束后，指令存储器使能
		end
	end

    assign ice = (stall[1] == `TRUE_V) ? 0 : ce; // 当stall[1]不为0时，才能访问指令存储器
    
    always @(posedge cpu_clk_50M) begin
        if (ce == `CHIP_DISABLE)
            pc <= `PC_INIT;                   // 指令存储器禁用的时候，PC保持初始值（MiniMIPS32中设置为0x00000000）
        else if(stall[0] == `NOSTOP) begin     //stall[0] = 0
            pc <= pc_next;                    // 指令存储器使能后，PC值每时钟周期加4 	
        end
    end
    
    // TODO：指令存储器的访问地址没有根据其所处范围进行进行固定地址映射，需要修改!!!
    assign iaddr = ((ice == `CHIP_DISABLE) ? `PC_INIT :  pc) & 32'h7FFFFFFF;    // 获得访问指令存储器的地址
    assign jtsel2id = jtsel;
    //去掉最高位，虚拟地址->物理地址
    assign debug_wb_pc = pc;   // 上板测试时务必删除该语句

endmodule