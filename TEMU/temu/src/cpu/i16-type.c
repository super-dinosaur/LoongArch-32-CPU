#include "helper.h"
#include "monitor.h"
#include "reg.h"

extern uint32_t instr;
extern char assembly[80];
extern char golden_trace[128];
/* decode I12-type instrucion with unsigned immediate */
static void decode_ui16_type(uint32_t instr) {

	op_src1->type = OP_TYPE_REG;
	op_src1->reg = (instr >> 5) & 0x0000001F;
	op_src1->val = reg_w(op_src1->reg);

	op_src2->type = OP_TYPE_IMM;
	op_src2->imm = (instr >> 10) & 0x0000FFFF;
	op_src2->val = op_src2->imm;

	op_dest->type = OP_TYPE_REG;
	op_dest->reg = instr & 0x0000001F;
	op_dest->val = reg_w(op_dest->reg);
}

uint32_t sign_extend(uint32_t imm) {
	int32_t imm_sign = imm & 0x8000;
	if (imm_sign) {
		return imm | 0xffff0000;
	}
	else return imm | 0x00000000;
}

make_helper(beq) {

	decode_ui16_type(instr);
	int32_t offset = sign_extend(op_src2->val) << 2;

	if (op_src1->val == op_dest->val)
		cpu.pc += offset;
	sprintf(assembly, "beq\t%s,\t%s,\t0x%03x", REG_NAME(op_dest->reg), REG_NAME(op_src1->reg), op_src2->imm);
	sprintf(golden_trace, "%s    0x%08x ", REG_NAME(op_dest->reg), 0);
}

make_helper(bne) {

	decode_ui16_type(instr);
	int32_t offset = sign_extend(op_src2->val) << 2;

	if (op_src1->val != op_dest->val)
		cpu.pc += offset;
	sprintf(assembly, "bne\t%s,\t%s,\t0x%03x", REG_NAME(op_dest->reg), REG_NAME(op_src1->reg), op_src2->imm);
	sprintf(golden_trace, "%s    0x%08x ", REG_NAME(op_dest->reg), 0);
}

//  BLTU 将通用寄存器rj和通用寄存器rd的值视作无符号数进行比较，如果前者小于后者则跳转到目标
// 地址，否则不跳转。
// BLTU:
//  if unsigned(GR[rj]) < unsigned(GR[rd]) :
//  PC = PC + SignExtend({offs16, 2'b0}, 32
// make_helper(bgeu) {
//     pass
// }

make_helper(bgeu) {
	op_src2->type = OP_TYPE_IMM;
	op_src2->imm = (instr >> 10) & 0x0000FFFF;
	op_src2->val = op_src2->imm;

	op_dest->type = OP_TYPE_REG;
	op_dest->reg = instr & 0x0000001F;
	op_dest->val = reg_w(op_dest->reg);
	if(op_dest->val == op_src1->val) return;
	int result = (op_src2->val >> 15) == 0 ? op_src2->val << 2: op_src2->val <<2 | 0xFFFC0000;
 	pc = pc  + result;
	pc = pc & 0x1FFFFFFF;
	sprintf(assembly, "bgeu\t%s,\t%s,\t0x%03x", REG_NAME(op_dest->reg), REG_NAME(op_src1->reg), op_src2->imm);
}

