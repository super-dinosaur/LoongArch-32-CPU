#include "helper.h"
#include "monitor.h"
#include "reg.h"

extern uint32_t instr;
extern char assembly[80];

/* decode 3R-type instrucion */
static void decode_3r_type(uint32_t instr) {

	op_src1->type = OP_TYPE_REG;
	op_src1->reg = (instr >> 5) & 0x0000001F;//源操作寄存器1：rj
	op_src1->val = reg_w(op_src1->reg);
	
	op_src2->type = OP_TYPE_REG;
	op_src2->imm = (instr >> 10) & 0x0000001F;//源操作寄存器1：rk
	op_src2->val = reg_w(op_src2->reg);

	op_dest->type = OP_TYPE_REG;
	op_dest->reg = instr & 0x0000001F;//
}

void outputfile()
{
	FILE *fp;
	fp = fopen("Gloden trace","a");
	fprintf(fp,"%08x\t%s\t\t\t\t%08x\t\n",cpu.pc,REG_NAME(op_dest->reg),reg_w(op_dest->reg));
	fflush(fp);
	return;
}

make_helper(or) 
{
	decode_3r_type(instr);
	reg_w(op_dest->reg) = (op_src1->val | op_src2->val);
	sprintf(assembly, "or\t%s,\t%s,\t%s", REG_NAME(op_dest->reg), REG_NAME(op_src1->reg), REG_NAME(op_src2->reg));
	outputfile();
}
//增加指令add.w,xor,
make_helper(add_w)
{
	decode_3r_type(instr);
	reg_w(op_dest->reg) = (op_src1->val + op_src2->val);
	sprintf(assembly, "add.w\t%s,\t%s,\t%s", REG_NAME(op_dest->reg), REG_NAME(op_src1->reg), REG_NAME(op_src2->reg));
	outputfile();
}

make_helper(xor)
{
	decode_3r_type(instr);
	reg_w(op_dest->reg) = (op_src1->val ^ op_src2->val);
	sprintf(assembly, "xor\t%s,\t%s,\t%s", REG_NAME(op_dest->reg), REG_NAME(op_src1->reg), REG_NAME(op_src2->reg));
	outputfile();
}

make_helper(sltu)
{
	decode_3r_type(instr);
	//无符号数比较，rj地址里存的数小于rk的，就返回1
	reg_w(op_dest->reg) = (op_src1->val < op_src2->val) ? 1 : 0;
	sprintf(assembly, "sltu\t%s,\t%s,\t%s", REG_NAME(op_dest->reg), REG_NAME(op_src1->reg), REG_NAME(op_src2->reg));
	outputfile();
}

make_helper(sra_w)
{
	decode_3r_type(instr);
	uint32_t temp = op_src2->val & 0x0000001F;
	int32_t temp1 = (int32_t)op_src1->val;
	reg_w(op_dest->reg) = (temp1) >> temp;
	sprintf(assembly, "sra.w\t%s,\t%s,\t%s", REG_NAME(op_dest->reg), REG_NAME(op_src1->reg), REG_NAME(op_src2->reg));
	outputfile();
}