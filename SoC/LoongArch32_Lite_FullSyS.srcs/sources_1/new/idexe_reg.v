`include "defines.v"

module idexe_reg (
    input  wire 				  cpu_clk_50M,
    input  wire 				  cpu_rst_n,
    
    input  wire [3 : 0]           stall,    //new

    // 来自译码阶段的信息
    input  wire [`ALUTYPE_BUS  ]  id_alutype,
    input  wire [`ALUOP_BUS    ]  id_aluop,
    input  wire [`REG_BUS      ]  id_src1,
    input  wire [`REG_BUS      ]  id_src2,
    input  wire [`REG_ADDR_BUS ]  id_wa,
    input  wire                   id_wreg,
    
    input  wire                   id_mreg,   //new
    input  wire [`REG_BUS      ]  id_din,    //new
    
    // 送至执行阶段的信息
    output reg  [`ALUTYPE_BUS  ]  exe_alutype,
    output reg  [`ALUOP_BUS    ]  exe_aluop,
    output reg  [`REG_BUS      ]  exe_src1,
    output reg  [`REG_BUS      ]  exe_src2,
    output reg  [`REG_ADDR_BUS ]  exe_wa,
    output reg                    exe_wreg,
    
    output reg  				  exe_mreg, //new
    output reg [`REG_BUS 		] exe_din  //new
    );

    always @(posedge cpu_clk_50M) begin
        // 复位的时候将送至执行阶段的信息清0
        if (cpu_rst_n == `RST_ENABLE) begin
            exe_alutype 	   <= `NOP;
            exe_aluop 		   <= `LOONGARCH32_SLL;
            exe_src1 		   <= `ZERO_WORD;
            exe_src2 		   <= `ZERO_WORD;
            exe_wa 			   <= `REG_NOP;
            exe_wreg    	   <= `WRITE_DISABLE;
            exe_mreg           <= `READ_DISABLE;
            exe_din            <= `ZERO_WORD;
        end
        // 将来自译码阶段的信息寄存并送至执行阶段
        else begin
            if ( stall[2] == 0 ) begin
                exe_alutype 	   <= id_alutype;
                exe_aluop 		   <= id_aluop;
                exe_src1 		   <= id_src1;
                exe_src2 		   <= id_src2;
                exe_wa 			   <= id_wa;
                exe_wreg		   <= id_wreg;
                exe_mreg           <= id_mreg;
                exe_din            <= id_din;
            end
            else if ( stall[2] == 1 && stall[3] == 0 ) begin
                exe_alutype 	   <= `NOP;
                exe_aluop 		   <= `LOONGARCH32_ANDI;
                exe_src1 		   <= 32'b0;
                exe_src2 		   <= 32'b0;
                exe_wa 			   <= 5'b0;
                exe_wreg		   <= `WRITE_DISABLE;
                exe_mreg           <= `READ_DISABLE;
                exe_din            <= 32'b0;
            end
            else begin
            end
        end
    end

endmodule