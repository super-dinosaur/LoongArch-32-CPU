`include "defines.v"
module MiniMIPS32_SYS(
    input wire sys_clk_200M_p,
    input wire sys_clk_200M_n,
    input wire sys_rst_n
    );

    wire                  cpu_clk_50M;
    wire [`INST_ADDR_BUS] iaddr;
    wire                  ice;
    wire [`INST_BUS     ] inst;
    
    wire [`INST_ADDR_BUS]  debug_wb_pc;       // ������ʹ�õ�PCֵ���ϰ����ʱ���ɾ�����ź�
    wire                   debug_wb_rf_wen;   // ������ʹ�õ�PCֵ���ϰ����ʱ���ɾ�����ź�
    wire [`REG_ADDR_BUS  ] debug_wb_rf_wnum;  // ������ʹ�õ�PCֵ���ϰ����ʱ���ɾ�����ź�
    wire [`WORD_BUS      ] debug_wb_rf_wdata;  // ������ʹ�õ�PCֵ���ϰ����ʱ���ɾ�����ź�
    wire [`REG_BUS      ]    debug_id_src1_o;//
    wire [`REG_BUS      ]    debug_id_src2_o;//
    wire [11:0]              debug_imm1;//
    wire [19:0]              debug_imm2;//
    
    wire                  dce;
    wire [`INST_ADDR_BUS] daddr;
    wire [`BSEL_BUS      ] we;
    wire [`INST_BUS     ] din;
    wire [`INST_BUS     ] dout;
    
    clkdiv clocking
   (
    // Clock out ports
    .cpu_clk(cpu_clk_50M),     // output cpu_clk
   // Clock in ports
   
    .clk_in1_p(sys_clk_200M_p),    // input clk_in1_p
    .clk_in1_n(sys_clk_200M_n)     // input clk_in1_n
    
    //.clk_in1(sys_clk_100M)
    );    
    
    inst_rom inst_rom0 (
      .clka(cpu_clk_50M),    // input wire clka
      .ena(ice),      // input wire ena
      .addra(iaddr[12:2]),  // input wire [10 : 0] addra
      .douta(inst)  // output wire [31 : 0] douta
    );

    MiniMIPS32 minimips32 (
        .cpu_clk_50M(cpu_clk_50M),
        .cpu_rst_n(sys_rst_n),
        .iaddr(iaddr),
        .ice(ice),
        .inst(inst),
        .dce(dce),
        .daddr(daddr),
        .we(we),
        .din(din),
        .dm(dout),
        .debug_wb_pc(debug_wb_pc),            // ������ʹ�õ�PCֵ���ϰ����ʱ���ɾ�����ź�
        .debug_wb_rf_wen(debug_wb_rf_wen),    // ������ʹ�õ�PCֵ���ϰ����ʱ���ɾ�����ź�
        .debug_wb_rf_wnum(debug_wb_rf_wnum),  // ������ʹ�õ�PCֵ���ϰ����ʱ���ɾ�����ź�
        .debug_wb_rf_wdata(debug_wb_rf_wdata), // ������ʹ�õ�PCֵ���ϰ����ʱ���ɾ�����ź�
        .debug_id_src1_o(debug_id_src1_o),
        .debug_id_src2_o(debug_id_src2_o),
        .debug_imm1(debug_imm1),
        .debug_imm2(debug_imm2)
    );
    
    data_ram data_ram0 (
        .clka(cpu_clk_50M),    // input wire clka
        .ena(dce),      // input wire ena
        .wea(we),      // input wire [3 : 0] wea
        .addra(daddr[12:2]),  // input wire [10 : 0] addra
        .dina(din),    // input wire [31 : 0] dina
        .douta(dout)  // output wire [31 : 0] douta
    );
endmodule
