#include "helper.h"
#include "monitor.h"
#include "reg.h"

extern uint32_t instr;
extern char assembly[80];
extern char golden_trace[128];
/* decode I12-type instrucion with unsigned immediate */
static void decode_ui12_type(uint32_t instr) {

	op_src1->type = OP_TYPE_REG;
	op_src1->reg = (instr >> 5) & 0x0000001F;
	op_src1->val = reg_w(op_src1->reg);

	op_src2->type = OP_TYPE_IMM;
	op_src2->imm = (instr >> 10) & 0x00000FFF;
	op_src2->val = op_src2->imm;

	op_dest->type = OP_TYPE_REG;
	op_dest->reg = instr & 0x0000001F;
}
make_helper(ori) {

	decode_ui12_type(instr);
	reg_w(op_dest->reg) = op_src1->val | op_src2->val;
	sprintf(assembly, "ori\t%s,\t%s,\t0x%03x", REG_NAME(op_dest->reg), REG_NAME(op_src1->reg), op_src2->imm);
 sprintf(golden_trace, "%s    0x%08x", REG_NAME(op_dest->reg), reg_w(op_dest->reg));
 }

make_helper(addiw) {
	decode_ui12_type(instr);
	int result = (op_src2->val >> 11) == 0 ? op_src2->val : op_src2->val | 0xFFFFF000;
	reg_w(op_dest->reg) = op_src1->val + result;
	sprintf(assembly, "addiw\t%s,\t%s,\t0x%03x", REG_NAME(op_dest->reg), REG_NAME(op_src1->reg), op_src2->imm);
sprintf(golden_trace, "%s    0x%08x", REG_NAME(op_dest->reg), reg_w(op_dest->reg));
}

make_helper(andi) {
	decode_ui12_type(instr);
	reg_w(op_dest->reg) = op_src1->val & op_src2->val;
	sprintf(assembly, "andi\t%s,\t%s,\t0x%03x", REG_NAME(op_dest->reg), REG_NAME(op_src1->reg), op_src2->imm);
sprintf(golden_trace, "%s    0x%08x", REG_NAME(op_dest->reg), reg_w(op_dest->reg));

}

make_helper(ldb){
	decode_ui12_type(instr);
	int signExtend = (op_src2->val >> 11) == 1 ? op_src2->val | 0xFFFFF000 : op_src2->val;
	int addr = signExtend + op_src1->val;
	addr = addr & 0x1FFFFFFF;
	int result = mem_read(addr, 1);
	result = (result >> 7) == 0? result : result | 0xFFFFFF00;
	reg_w(op_dest->reg) = result;
	sprintf(assembly, "ldb\t%s,\t%s,\t0x%03x", REG_NAME(op_dest->reg), REG_NAME(op_src1->reg), op_src2->imm);
sprintf(golden_trace, "%s    0x%08x", REG_NAME(op_dest->reg), reg_w(op_dest->reg));
}
make_helper(ldw){
	decode_ui12_type(instr);	
	int signExtend = (op_src2->val >> 11) == 1 ? op_src2->val | 0xFFFFF000 : op_src2->val;
	int addr = signExtend + op_src1->val;
	addr = addr & 0x1FFFFFFF;
	reg_w(op_dest->reg) = mem_read(addr, 4);
	sprintf(assembly, "ldw\t%s,\t%s,\t0x%03x", REG_NAME(op_dest->reg), REG_NAME(op_src1->reg), op_src2->imm);
sprintf(golden_trace, "%s    0x%08x", REG_NAME(op_dest->reg), reg_w(op_dest->reg));
}
make_helper(stb){
	decode_ui12_type(instr);	
	int signExtend = (op_src2->val >> 11) == 1 ? op_src2->val | 0xFFFFF000 : op_src2->val;
	int addr = signExtend + op_src1->val;
	op_dest->val = reg_w(op_dest->reg);
	addr = addr & 0x1FFFFFFF;
	//mem_write(addr,1,(op_dest->val & 0xFF000000) >> 24);
	mem_write(addr, 1, op_dest->val & 0xFF);
	sprintf(assembly, "stb\t%s,\t%s,\t0x%03x", REG_NAME(op_dest->reg), REG_NAME(op_src1->reg), op_src2->imm);
sprintf(golden_trace, "%s    0x%08x", REG_NAME(op_dest->reg), reg_w(op_dest->reg));
}
make_helper(stw){
	decode_ui12_type(instr);	
	int signExtend = (op_src2->val >> 11) == 1 ? op_src2->val | 0xFFFFF000 : op_src2->val;
	int addr = signExtend + op_src1->val;
	addr = addr & 0x1FFFFFFF;
	op_dest->val = reg_w(op_dest->reg);
	mem_write(addr,4,op_dest->val);
	sprintf(assembly, "stw\t%s,\t%s,\t0x%03x", REG_NAME(op_dest->reg), REG_NAME(op_src1->reg), op_src2->imm);
sprintf(golden_trace, "%s    0x%08x", REG_NAME(op_dest->reg), reg_w(op_dest->reg));
}