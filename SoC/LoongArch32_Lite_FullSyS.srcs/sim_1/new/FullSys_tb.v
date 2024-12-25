`timescale 1ns / 1ps
///////////////////////////
module FullSys_tb();
    reg sys_clk_25M;
    reg sys_rst_n;
    reg rxd;
    LoongArch32_Lite_FullSyS loongArch32(
        .sys_clk_25M(sys_clk_25M),                          // 系统时钟25MHz
        .sys_rst_n(sys_rst_n),                            // 系统复位
        
        .dip_sw(dip_sw),             // 拨动开关输入端
        .btn_rc(btn_rc),             // 键盘阵列输入端
        .rxd(rxd),                // 串口接收端
        .txd(txd),                // 串口发送端
        .anL(anL),                // 高位数码管使能段
        .a_to_gL(a_to_gL),            // 高位数码管数据段
        .anH(anH),                // 低位数码管使能段
        .a_to_gH(a_to_gH),            // 高位数码管数据段
        .leds(leds)                // LED灯输出端
        );
    
    initial begin
		// Initialize Inputs
		sys_clk_25M = 1'b0;
		sys_rst_n = 0;
		rxd = 1;
		#20;
		sys_rst_n = 1'b1;
		
		
		#200_000_000 $stop;
	end
	
	always #5 sys_clk_25M = ~sys_clk_25M;     // 每隔2.5ns，sys_clk_200M_p信号翻转一次，所以一个周期是5ns，对应200MHz
	always #10 rxd = ~rxd;
endmodule
