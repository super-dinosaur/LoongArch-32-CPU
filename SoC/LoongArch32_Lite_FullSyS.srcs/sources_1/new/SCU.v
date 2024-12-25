`include "defines.v"

module SCU(
    input  wire         cpu_clk_50M,
    input  wire         cpu_rst_n,
    
    input  wire         stallreg_id,
    input  wire         stallreg_mem,
    
    output wire [3 : 0]  stall
    );
    
    reg [3 : 0]  _stall;
//    always @(posedge cpu_clk_50M) begin
//		if (cpu_rst_n == `RST_ENABLE) begin
//			_stall <= `STALL_DISABLE;		      // 复位的时候流水线暂停禁用  
//		end
//		else begin
//		end

//	end
	
	always @(*) begin
	   _stall = (stallreg_id == 1 || stallreg_mem == 1) ? 4'b0111 : 4'b0000;
	end
	
	assign stall = _stall;
    
endmodule
