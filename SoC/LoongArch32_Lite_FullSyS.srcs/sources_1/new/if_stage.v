`include "defines.v"

module if_stage (
    input 	wire 					cpu_clk_50M,
    input 	wire 					cpu_rst_n,
    
    input   wire [3 : 0]            stall,
    
    //跳转指令用
    input   wire [1 : 0]            if_jtsel_i,  //new
    input   wire [`INST_ADDR_BUS]   if_idpc_i,   //new
    
    output  reg                     ice,
    output 	reg  [`INST_ADDR_BUS] 	pc,
    output 	     [`INST_ADDR_BUS]	iaddr,
    output  reg  [31:0]              number1 // number1传出去
    );
    
    wire [31:0] number_next;
    wire [`INST_ADDR_BUS] pc_next; 
    assign pc_next = (if_jtsel_i == 1) ? if_idpc_i : (pc + 4);                  // 计算下一条指令的地址
    assign number_next = number1 + 1;//用于计数
    always @(posedge cpu_clk_50M) begin
		if (cpu_rst_n == `RST_ENABLE) begin
			ice <= `CHIP_DISABLE;		      // 复位的时候指令存储器禁用  
		end else begin
			ice <= `CHIP_ENABLE; 		      // 复位结束后，指令存储器使能
		end
	end

    always @(posedge cpu_clk_50M) begin
        if (ice == `CHIP_DISABLE) begin
            pc <= `PC_INIT;                   // 指令存储器禁用的时候，PC保持初始值（MiniMIPS32中设置为0x00000000）
            number1 <= `ZERO_WORD;
        end
        else begin
            if ( stall[0] == 0 ) begin
                pc <= pc_next;                    // 指令存储器使能后，PC值每时钟周期加4 	
                //number1 <= number1 + 1'b1; //执行了一条指令，number1++
                number1 <= number_next;
            end
            else begin
            end
        end
    end
    
    // TODO：指令存储器的访问地址没有根据其所处范围进行进行固定地址映射，需要修改!!!
    assign iaddr = ((ice == `CHIP_DISABLE) ? `PC_INIT : pc ) & 32'h7fffffff;    // 获得访问指令存储器的地址

endmodule