
`include "defines.v"

module scu(
    input  wire             cpu_rst_n,

    input  wire             stallreg_id,

    output wire [`BSEL_BUS] stall
    );

    assign stall = (cpu_rst_n == `RST_ENABLE) ? 4'b0000 :
                   (stallreg_id  == `STOP   ) ? 4'b0111 : 4'b0000;

endmodule

