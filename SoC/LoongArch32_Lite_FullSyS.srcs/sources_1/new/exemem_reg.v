`include "defines.v"

module exemem_reg (
    input  wire 				cpu_clk_50M,
    input  wire 				cpu_rst_n,
    
    input  wire [3 : 0]         stall,        //new

    // 来自执行阶段的信息
    input  wire [`ALUOP_BUS   ] exe_aluop,
    input  wire [`REG_ADDR_BUS] exe_wa,
    input  wire                 exe_wreg,
    input  wire [`REG_BUS 	  ] exe_wd,
    
    input  wire  					exe_mreg,  //new
    input  wire [`REG_BUS 		]   exe_din,   //new
    
    // 送到访存阶段的信息 
    output reg  [`ALUOP_BUS   ] mem_aluop,
    output reg  [`REG_ADDR_BUS] mem_wa,
    output reg                  mem_wreg,
    output reg  [`REG_BUS 	  ] mem_wd,
    
    output reg  					    mem_mreg, //new
    output reg [`REG_BUS 		]       mem_din  //new
    );

    always @(posedge cpu_clk_50M) begin
    if (cpu_rst_n == `RST_ENABLE) begin
        mem_aluop              <= `LOONGARCH32_SLL;
        mem_wa 				   <= `REG_NOP;
        mem_wreg   			   <= `WRITE_DISABLE;
        mem_wd   			   <= `ZERO_WORD;
        mem_mreg               <= `READ_DISABLE;
        mem_din                <= `ZERO_WORD;
    end
    else begin
        if (stall[3] == 0) begin
            mem_aluop              <= exe_aluop;
            mem_wa 				   <= exe_wa;
            mem_wreg 			   <= exe_wreg;
            mem_wd 		    	   <= exe_wd;
            mem_mreg               <= exe_mreg;
            mem_din                <= exe_din;
        end
        else begin
        end
    end
  end

endmodule