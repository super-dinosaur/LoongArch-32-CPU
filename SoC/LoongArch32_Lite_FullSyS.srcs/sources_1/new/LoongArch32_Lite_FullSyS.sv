`timescale 1ns / 1ps

module LoongArch32_Lite_FullSyS(
    input sys_clk_25M,                          // 系统时钟25MHz
    input sys_rst_n,                            // 系统复位
    
    input        [7 : 0]    dip_sw,             // 拨动开关输入端
    input        [7 : 0]    btn_rc,             // 键盘阵列输入端
    input                   rxd,                // 串口接收端
    output logic            txd,                // 串口发送端
    output logic [3 : 0]    anL,                // 高位数码管使能段
    output logic [7 : 0]    a_to_gL,            // 高位数码管数据段
    output logic [3 : 0]    anH,                // 低位数码管使能段
    output logic [7 : 0]    a_to_gH,            // 高位数码管数据段
    output logic [7 : 0]    leds                // LED灯输出端
    );
    
    logic clk_out, locked, rst_n;
    
    logic [15 : 0] numberH, numberL;
    logic [ 3 : 0] btn_num, btn_num_buffer;
    logic [ 7 : 0] dip_sw_bits;
    logic [ 7 : 0] ext_uart_rx;
    logic [ 7 : 0] ext_uart_buffer, ext_uart_tx;
    logic ext_uart_ready, ext_uart_clear, ext_uart_busy;
    logic ext_uart_start, ext_uart_avai;
    logic [ 7 : 0] ext_uart_status;// 状态寄存器，bfd003fc
    wire [31: 0]          iaddr;
    wire                  ice;
    reg  [31: 0]          inst;
    reg                   ce;
    reg  [31: 0]          in_addr;
    wire [31: 0]          rom_out_data;
    wire [31: 0]          mem_wd_i;
    wire                  mem_ein_o;
    wire                  mem_eout;
    reg  [31: 0]          rom_dm;
    reg  [31: 0]          data_i;
    reg  [31: 0]          data_o;
    wire                  mem_rom_dce_o;
    reg                   rom_dce_o;
    wire                  finish1;
    wire                  finish2;
    wire [31 : 0]         data_out;
    wire [31 : 0]         number1;
    clk_sync clk_sync0
   (
    .clk_out(clk_out),     
    .resetn(sys_rst_n), 
    .locked(locked),       
    .clk_in(sys_clk_25M)); 
    
    inst_rom inst_rom0 (
      .clka(sys_clk_25M),    // input wire clka
      .ena(ce),      // input wire ena
      .addra(in_addr[12:2]),  // input wire [10 : 0] addra
      .douta(rom_out_data)  // output wire [31 : 0] douta
    );
    
    MiniMIPS32 minimips32_0(
    .cpu_clk_50M(sys_clk_25M),
    .cpu_rst_n(sys_rst_n),
    .iaddr(iaddr),
    .ice(ice),
    .inst(inst),
    .finish1(finish1),
    .finish2(finish2),
    .mem_rom_dce_o(mem_rom_dce_o),      //new
    .rom_dm(rom_dm),        //new
    .mem_wd_i(mem_wd_i),    //new
    .mem_ein_o(mem_ein_o),  //new
    .mem_eout(mem_eout),    //new
    .data_i(data_i),        //new
    .data_o(data_o),         //new
    .wb_wd_o(data_out),
    .number1(number1)
    );
    
    always @(posedge sys_clk_25M) begin
        if (sys_rst_n == 0) begin
            rom_dce_o <= 0;
        end
        else begin
            rom_dce_o <= mem_rom_dce_o;
        end
    end
    
    always @(*) begin
        if (mem_ein_o == 0 && mem_eout == 0) begin
            if ( mem_rom_dce_o == 1 )begin
                ce = mem_rom_dce_o;
                in_addr = mem_wd_i & 32'h7fffffff;
            end
            else begin
                ce = ice;
                in_addr = iaddr;
            end
            
        end
        else begin
        end
        if ( rom_dce_o == 1 )begin
            rom_dm = rom_out_data;
        end
        else begin
            inst = rom_out_data;
        end
        
    end
    
    // 将locked信号转为后级电路的复位信号rst_n
    always_ff @(posedge clk_out or negedge locked) begin
        if(~locked) rst_n = 1'b0; 
        else        rst_n = 1'b1;
    end
    
    // 注意：如下代码仅为拨动开关演示示例，请根据设计要求自行修改
    always_ff @(posedge sys_clk_25M or negedge sys_rst_n) begin
        if (~sys_rst_n) dip_sw_bits <= 0;
        else dip_sw_bits <= dip_sw; 
    end
    // 注意：如下代码仅为LED灯演示示例，请根据设计要求自行修改
    //assign leds = dip_sw_bits;
    assign leds[7:4] = (finish1 == 1'b1) ? 4'b1111 : 4'b0000;//斐波那契完了亮一半
    assign leds[3:0] = (finish2 == 1'b1) ? 4'b1111 : 4'b0000;//全完事了全亮
    // 注意：如下代码仅为键盘阵列演示示例，请根据设计要求自行修改
    btn_array btnA(.btn_rc(btn_rc), .btn_num(btn_num));
    
    always_ff @(posedge sys_clk_25M or negedge sys_rst_n) begin
        if (~sys_rst_n) btn_num_buffer <= 0;
        else btn_num_buffer <= btn_num; 
    end
    
    
     // 注意：如下代码仅为7端数码管演示示例，请根据设计要求自行修改
    x7seg segH(
        .sys_clk(sys_clk_25M), 
        .sys_rst_n(sys_rst_n), 
        .iDIGL(numberH[7 : 0]), 
        .iDIGH(numberH[15 : 8]), 
        .an(anH), 
        .a_to_g(a_to_gH)
    );
    
    x7seg segL(
        .sys_clk(sys_clk_25M), 
        .sys_rst_n(sys_rst_n), 
        .iDIGL(numberL[7 : 0]), 
        .iDIGH(numberL[15 : 8]), 
        .an(anL), 
        .a_to_g(a_to_gL)
    );
//    assign numberH = {2{ext_uart_buffer}};
//    assign numberL = {4{btn_num_buffer}};
//    assign numberH = data_out[31:16];
//    assign numberL = data_out[15:0];
//    assign numberH = 16'b0001001000110100;
//    assign numberL = 16'b0101011001111000;
//    always @(posedge sys_clk_25M) begin
//        if(~sys_rst_n && finish2 == 1'b0) begin
//            number1 <= number1 + 1'b1;
//        end
//    end
    assign numberH = (finish2 == 1'b1) ? 16'b0010010000100100 : number1[31:16];
    assign numberL = (finish2 == 1'b1) ? 16'b0110011001100110 : number1[15:0];
    // 如下代码仅为直连串口接收发送演示示例（即从直连串口收到的数据再发送回串口），请根据设计要求自行修改
    assign ext_uart_status ={6'b0, ext_uart_avai, ~ext_uart_busy};

    async_receiver #(.ClkFrequency(25000000),.Baud(9600)) //接收模块，9600无检验位
    ext_uart_r(
        .clk(sys_clk_25M),                       //外部时钟信号
        .RxD(rxd),                           //外部串行信号输入
        .RxD_data_ready(ext_uart_ready),  //数据接收到标志
        .RxD_clear(ext_uart_clear),       //清除接收标志
        .RxD_data(ext_uart_rx)             //接收到的一字节数据
    );

    assign ext_uart_clear = ext_uart_ready; //收到数据的同时，清除标志，因为数据已取到ext_uart_buffer中
    always @(posedge sys_clk_25M) begin //接收到缓冲区ext_uart_buffer
        if (~sys_rst_n) begin
            data_i <= 0;
            ext_uart_clear <= 1;
            ext_uart_avai <= 0;
        end
        else begin
            if ( ext_uart_ready == 0 )begin
//                ext_uart_clear <= 0;
            end
            if(ext_uart_ready && ext_uart_avai == 0)begin                                                 //串口输入
                ext_uart_buffer <= ext_uart_rx;
                ext_uart_avai <= 1;
//                ext_uart_clear <= ext_uart_ready;
            end
            else if(mem_wd_i == 32'hBFD003F8 && ext_uart_avai)begin 
                data_i <= {24'b0,ext_uart_buffer};
                ext_uart_avai <= 0;
            end
            
            if(!ext_uart_busy /*&& ext_uart_avai */&& mem_wd_i == 32'hBFD003F8 && data_o != 32'hffffffff)begin      //串口输出
                ext_uart_tx <= data_o[7 : 0];
                ext_uart_start <= 1;
            end else begin 
                ext_uart_start <= 0;
            end
            if(mem_wd_i == 32'hBFD003FC) begin
                data_i <= {24'b0,ext_uart_status};
            end
        end
    end

    async_transmitter #(.ClkFrequency(25000000),.Baud(9600)) //发送模块，9600无检验位
    ext_uart_t(
        .clk(sys_clk_25M),                  //外部时钟信号
        .TxD(txd),                      //串行信号输出
        .TxD_busy(ext_uart_busy),       //发送器忙状态指示
        .TxD_start(ext_uart_start),     //开始发送信号
        .TxD_data(ext_uart_tx)          //待发送的数据
    );
    
endmodule