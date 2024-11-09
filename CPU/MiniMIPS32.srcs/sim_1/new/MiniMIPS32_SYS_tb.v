`timescale 1ps / 1ps

module MiniMIPS32_SYS_tb();

    // Inputs
	reg sys_clk_200M_p;
	reg sys_clk_200M_n;
	reg sys_rst_n;
	
	wire [`INST_ADDR_BUS]  debug_wb_pc;       // 供调试使用的PC值，上板测试时务必删除该信号
    wire                   debug_wb_rf_wen;   // 供调试使用的PC值，上板测试时务必删除该信号
    wire [`REG_ADDR_BUS  ] debug_wb_rf_wnum;  // 供调试使用的PC值，上板测试时务必删除该信号
    wire [`WORD_BUS      ] debug_wb_rf_wdata;  // 供调试使用的PC值，上板测试时务必删除该信号
    wire [`REG_BUS      ]    debug_id_src1_o;//
    wire [`REG_BUS      ]    debug_id_src2_o;//
    wire [11:0]              debug_imm1;
    wire [19:0]              debug_imm2;
    
    wire soc_clk;
	
	MiniMIPS32_SYS SoC (
		.sys_clk_200M_p(sys_clk_200M_p),
		.sys_clk_200M_n(sys_clk_200M_n),
		.sys_rst_n(sys_rst_n)
	);
	
	initial begin
		// Initialize Inputs
		sys_clk_200M_p = 1'b0;
		sys_clk_200M_n = 1'b1;
		sys_rst_n = 0;
		
		#200_000;
		sys_rst_n = 1'b1;
		
		#2_000_000 $stop;
	end
	
	always #2500 sys_clk_200M_p = ~sys_clk_200M_p;     // 每隔2.5ns，sys_clk_200M_p信号翻转一次，所以一个周期是5ns，对应200MHz
	always #2500 sys_clk_200M_n = ~sys_clk_200M_n;     // 每隔2.5ns，sys_clk_200M_n信号翻转一次，所以一个周期是5ns，对应200MHz
	
	// 以下程序仅供调试使用
	assign soc_clk           = SoC.cpu_clk_50M;
	
	assign debug_wb_pc        = SoC.debug_wb_pc;       // 供调试使用的PC值，上板测试时务必删除该信号
	assign debug_wb_rf_wen    = SoC.debug_wb_rf_wen;   // 供调试使用的PC值，上板测试时务必删除该信号
	assign debug_wb_rf_wnum   = SoC.debug_wb_rf_wnum;  // 供调试使用的PC值，上板测试时务必删除该信号
	assign debug_wb_rf_wdata  = SoC.debug_wb_rf_wdata; // 供调试使用的PC值，上板测试时务必删除该信号
	assign debug_id_src1_o = SoC.debug_id_src1_o;
	assign debug_id_src2_o = SoC.debug_id_src2_o;
	assign debug_imm1 = SoC.debug_imm1;
	assign debug_imm2 = SoC.debug_imm2;
	
	always @(posedge soc_clk) begin
	   if(debug_wb_rf_wen && debug_wb_rf_wnum!=5'd0) begin
	       $display("--------------------------------------------------------------");
           $display("[%t]ns",$time/1000);
           $display("reference: PC = 0x%8h, wb_rf_wnum = 0x%2h, wb_rf_wdata = 0x%8h",
                      debug_wb_pc, debug_wb_rf_wnum, debug_wb_rf_wdata);
           $display("--------------------------------------------------------------");    
	   end
	end
    
    /*
    integer count;
	integer wait_;
    reg [31:0] pc;
    reg [31:0] last_pc;
    reg [7:0] aim_reg;
    reg [31:0] value;
    reg [255:0] line;
    integer file;
    initial begin
    file = $fopen("G:\\experiment2\\loongarch-lite-master\\TEMU\\Gloden trace", "r"); //golden trace文件位置
    count = 0;
    end
    */
    /*
    always @(posedge soc_clk) begin
    //自动化测试
        count = count + 1;
        if(count <= 1)begin
            $fgets(line, file);//trace第一行无数据
            last_pc = pc;
            wait_ = 0;
        end
        else begin
            if (debug_wb_pc != 32'h80000000 || debug_wb_rf_wnum != 8'h00)begin
                if (wait_ == 0)begin
                    $fgets(line, file);//正式开始计算了才开始读取比对
                    $sscanf(line,"%h %d %h",  pc, aim_reg, value);
                end
                if(debug_wb_pc != pc)begin
                    wait_ = 1;//由于有些指令不写入golden_trace，于是需要等待几个周期，直到debug_wb_pc和trace的pc一致后再比较
                end
                else begin 
                    wait_ = 0;
                    if (debug_wb_rf_wen && (debug_wb_rf_wnum != aim_reg || debug_wb_rf_wdata != value)) begin
                        $display("ERROR!!!!!!! compute: PC = 0x%8h, wb_rf_wnum = 0x%2h, wb_rf_wdata = 0x%8h, real: PC = 0x%8h,last_PC = 0x%8h, wb_rf_wnum = 0x%2h, wb_rf_wdata = 0x%8h",
                                debug_wb_pc, debug_wb_rf_wnum, debug_wb_rf_wdata, pc,last_pc, aim_reg, value);
                    end
                    else begin
                        $display("compute: PC = 0x%8h, wb_rf_wnum = 0x%2h, wb_rf_wdata = 0x%8h, real: PC = 0x%8h, wb_rf_wnum = 0x%2h, wb_rf_wdata = 0x%8h",
                                debug_wb_pc, debug_wb_rf_wnum, debug_wb_rf_wdata, pc, aim_reg, value);
                    end
                    last_pc = pc;
               end

            end
        end
        
    end*/
    

endmodule
