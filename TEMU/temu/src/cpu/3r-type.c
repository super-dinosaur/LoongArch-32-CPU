#include "helper.h"
#include "monitor.h"
#include "reg.h"

extern uint32_t instr;
extern char assembly[80];
extern char golden_trace[128];
/* decode 3R-type instrucion */
static void decode_3r_type(uint32_t instr) {

	op_src1->type = OP_TYPE_REG;
	op_src1->reg = (instr >> 5) & 0x0000001F;
	op_src1->val = reg_w(op_src1->reg);
	
	op_src2->type = OP_TYPE_REG;
	op_src2->imm = (instr >> 10) & 0x0000001F;
	op_src2->val = reg_w(op_src2->reg);

	op_dest->type = OP_TYPE_REG;
	op_dest->reg = instr & 0x0000001F;
}

make_helper(or) {
	decode_3r_type(instr);
	reg_w(op_dest->reg) = (op_src1->val | op_src2->val);
	sprintf(assembly, "or\t%s,\t%s,\t%s", REG_NAME(op_dest->reg), REG_NAME(op_src1->reg), REG_NAME(op_src2->reg));
    sprintf(golden_trace, "%s    0x%08x", REG_NAME(op_dest->reg), reg_w(op_dest->reg));
}
make_helper(add_w) {

	decode_3r_type(instr);
	uint64_t tmp, rs31, rt31;

	rs31 = ((op_src1->val) & 0x80000000) << 1;
	rt31 = ((op_src2->val) & 0x80000000) << 1;
	tmp = (rs31 | (uint64_t)(op_src1->val)) + (rt31 | (uint64_t)(op_src2->val));
	reg_w(op_dest->reg) = (uint32_t)(tmp & 0xffffffff);
	sprintf(assembly, "add.w\t%s,\t%s,\t%s", REG_NAME(op_dest->reg), REG_NAME(op_src1->reg), REG_NAME(op_src2->reg));
    sprintf(golden_trace, "%s    0x%08x", REG_NAME(op_dest->reg), reg_w(op_dest->reg));
}

make_helper(xor) {

	decode_3r_type(instr);
	reg_w(op_dest->reg) = (op_src1->val ^ op_src2->val);
	sprintf(assembly, "xor\t%s,\t%s,\t%s", REG_NAME(op_dest->reg), REG_NAME(op_src1->reg), REG_NAME(op_src2->reg));
sprintf(golden_trace, "%s    0x%08x", REG_NAME(op_dest->reg), reg_w(op_dest->reg));
}
make_helper(sraw) {

	decode_3r_type(instr);
	reg_w(op_dest->reg)=op_src1->val>>(op_src2->val&0x1f);
	sprintf(assembly, "sraw\t%s,\t%s,\t%s", REG_NAME(op_dest->reg), REG_NAME(op_src1->reg), REG_NAME(op_src2->reg));
sprintf(golden_trace, "%s    0x%08x", REG_NAME(op_dest->reg), reg_w(op_dest->reg));
}

make_helper(sltu)
{
	decode_3r_type(instr);
	reg_w(op_dest->reg)=op_src1->val<op_src2->val? 1:0;
	sprintf(assembly, "sltu\t%s,\t%s,\t%s", REG_NAME(op_dest->reg), REG_NAME(op_src1->reg), REG_NAME(op_src2->reg));
   sprintf(golden_trace, "%s    0x%08x", REG_NAME(op_dest->reg), reg_w(op_dest->reg));
}

make_helper(slti) {

	decode_3r_type(instr);
	int32_t rs31 = op_src1->val & 0x80000000;
	int32_t rt31 = op_src2->val & 0x80000000;

	if (rs31 == rt31) {
		if (op_src1->val < op_src2->val)
			reg_w(op_dest->reg) = 1;
		else reg_w(op_dest->reg) = 0;
	}
	else {
		if (rs31)		//rs<0, rt>=0
			reg_w(op_dest->reg) = 1;
		else reg_w(op_dest->reg) = 0;
	}
	sprintf(assembly, "slti\t%s,\t%s,\t0x%03x", REG_NAME(op_dest->reg), REG_NAME(op_src1->reg), op_src2->imm);
}


