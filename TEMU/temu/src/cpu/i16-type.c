#include "helper.h"
#include "monitor.h"
#include "reg.h"

extern uint32_t instr;
extern char assembly[80];
//分支指令不需要输出
/* decode I20-type instrucion with signed immediate */
static void decode_i16_type(uint32_t instr) {

    op_src1->type = OP_TYPE_REG;
	op_src1->reg = (instr >> 5) & 0x0000001F;
	op_src1->val = reg_w(op_src1->reg); // rj是src1

	op_src2->type = OP_TYPE_IMM;
	op_src2->imm = (instr >> 10) & 0x0000FFFF;
	op_src2->val = op_src2->imm; //立即数是src2,offs16

	op_dest->type = OP_TYPE_REG;
	op_dest->reg = instr & 0x0000001F;//后5位是rd寄存器
    op_dest->val = reg_w(op_dest->reg); 
}

make_helper(beq)
{
    decode_i16_type(instr);
    if(op_src1->val == op_dest->val)
    {
        uint32_t temp;
        if(op_src2->val >> 15)//符号扩展1
            temp = (op_src2->val << 2) + 0xFFFC0000;
        else//符号扩展0
            temp = op_src2->val << 2; 
        cpu.pc = cpu.pc + temp;
    }
	sprintf(assembly, "beq\t%s,\t%s,\t0x%08x", REG_NAME(op_src1->reg), REG_NAME(op_dest->reg), op_src2->val);
}

make_helper(bne)
{
    decode_i16_type(instr);
    if(op_src1->val != op_dest->val)
    {
        uint32_t temp;
        if(op_src2->val >> 15)//符号扩展1
            temp = (op_src2->val << 2) + 0xFFFC0000;
        else//符号扩展0
            temp = op_src2->val << 2; 
        cpu.pc = cpu.pc + temp;
    }
	sprintf(assembly, "bne\t%s,\t%s,\t0x%08x", REG_NAME(op_src1->reg), REG_NAME(op_dest->reg), op_src2->val);
}

make_helper(bgeu)
{
     decode_i16_type(instr);
    if(op_src1->val >= op_dest->val)
    {
        uint32_t temp;
        if(op_src2->val >> 15)//符号扩展1
            temp = (op_src2->val << 2) + 0xFFFC0000;
        else//符号扩展0
            temp = op_src2->val << 2; 
        cpu.pc = cpu.pc + temp;
    }
	sprintf(assembly, "bgeu\t%s,\t%s,\t0x%08x", REG_NAME(op_src1->reg), REG_NAME(op_dest->reg), op_src2->imm);
}