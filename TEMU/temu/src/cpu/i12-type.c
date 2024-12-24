#include "helper.h"
#include "monitor.h"
#include "reg.h"
#include "memory.h"

extern uint32_t instr;
extern char assembly[80];
void outputfile();
//void mem_write(uint32_t addr, size_t len, uint32_t data);
/*
#define COL_WIDTH 10
#define ROW_WIDTH 10
#define BANK_WIDTH 3
#define RANK_WIDTH (29 - COL_WIDTH - ROW_WIDTH - BANK_WIDTH)

#define HW_MEM_SIZE (1 << (COL_WIDTH + ROW_WIDTH + BANK_WIDTH + RANK_WIDTH))
*/
/* decode I12-type instrucion with unsigned immediate */
static void decode_ui12_type(uint32_t instr) {

	op_src1->type = OP_TYPE_REG;
	op_src1->reg = (instr >> 5) & 0x0000001F;//reg是算出来的，val是取出来的
	op_src1->val = reg_w(op_src1->reg); // rj是src1

	op_src2->type = OP_TYPE_IMM;
	op_src2->imm = (instr >> 10) & 0x00000FFF;
	op_src2->val = op_src2->imm; //立即数是src2

	op_dest->type = OP_TYPE_REG;
	op_dest->reg = instr & 0x0000001F; //rd是目的寄存器
}


make_helper(ori) 
{
	decode_ui12_type(instr);
	reg_w(op_dest->reg) = op_src1->val | op_src2->val;
	sprintf(assembly, "ori\t%s,\t%s,\t0x%08x", REG_NAME(op_dest->reg), REG_NAME(op_src1->reg), op_src2->imm);
	outputfile();
}
//增加指令addi.w,andi,st.w,ld.w,st.b,ld.b
make_helper(addi_w)
{
	decode_ui12_type(instr);
	uint32_t temp;
	if(op_src2->val >> 11)//符号位为1,符号扩展
		temp = op_src2->val + 0xFFFFF000;
	else
		temp = op_src2->val;
	//int32_t temp = (int32_t)op_src2->val;
	reg_w(op_dest->reg) = op_src1->val + temp;
	sprintf(assembly, "addi.w\t%s,\t%s,\t0x%08x", REG_NAME(op_dest->reg), REG_NAME(op_src1->reg), temp);
	outputfile();
}

make_helper(andi)
{
	decode_ui12_type(instr);
	reg_w(op_dest->reg) = op_src1->val & op_src2->val;
	sprintf(assembly, "andi\t%s,\t%s,\t0x%03x", REG_NAME(op_dest->reg), REG_NAME(op_src1->reg), op_src2->imm);
	outputfile();
}

make_helper(st_w)
{
	decode_ui12_type(instr);
	//要存放的地址是op_src1->val + op_src2->val的符号扩展
	uint32_t temp;
	if(op_src2->val >> 11)//符号扩展1
		temp = op_src2->val + 0xFFFFF000;
	else
		temp = op_src2->val;
	uint32_t vaddr = op_src1->val + temp;
	//检测地址合规性
	Assert(vaddr < HW_MEM_SIZE, "physical address %x is outside of the physical memory!", vaddr);
	//vaddr = vaddr & 0x7FFFFFFF;
	//现在不确定vaddr存放的是什么地址,如果是虚拟地址要存进物理地址，那需要+=0x80000000
	//memorystore
	mem_write(vaddr , 4 , reg_w(op_dest->reg));
	printf("vaddr:%08x,  mem_read():%08x\n",vaddr,mem_read(vaddr,4));
	sprintf(assembly,"st.w\t%s,\t%s,\t0x%03x", REG_NAME(op_dest->reg), REG_NAME(op_src1->reg), op_src2->imm);
}

make_helper(ld_w)
{
	decode_ui12_type(instr);
	//要存放的地址是op_src1->val + op_src2->val的符号扩展
	uint32_t temp;
	if(op_src2->val >> 11)//符号扩展1
		temp = op_src2->val + 0xFFFFF000;
	else
		temp = op_src2->val;
	uint32_t vaddr = op_src1->val + temp;
	//检测地址合规性
	Assert(vaddr < HW_MEM_SIZE, "physical address %x is outside of the physical memory!", vaddr);
	//地址转换
	//vaddr = vaddr & 0x7FFFFFFF;
	reg_w(op_dest->reg) = mem_read(vaddr,4);
	sprintf(assembly,"ld.w\t%s,\t%s,\t0x%03x", REG_NAME(op_dest->reg), REG_NAME(op_src1->reg), op_src2->imm);
	outputfile();
}

make_helper(st_b)
{
	decode_ui12_type(instr);
	//要存放的地址是op_src1->val + op_src2->val的符号扩展
	uint32_t temp;
	if(op_src2->val >> 11)//符号扩展1
		temp = op_src2->val + 0xFFFFF000;
	else
		temp = op_src2->val;
	uint32_t vaddr = op_src1->val + temp;
	//检测地址合规性
	Assert(vaddr < HW_MEM_SIZE, "physical address %x is outside of the physical memory!", vaddr);
	//vaddr = vaddr & 0x7FFFFFFF;
	//现在不确定vaddr存放的是什么地址,如果是虚拟地址要存进物理地址，那需要+=0x80000000
	//memorystore
	mem_write(vaddr , 1 , reg_w(op_dest->reg));
	printf("vaddr:%08x,  mem_read():%08x\n",vaddr,mem_read(vaddr,1));
	sprintf(assembly,"st.w\t%s,\t%s,\t0x%03x", REG_NAME(op_dest->reg), REG_NAME(op_src1->reg), op_src2->imm);
}

make_helper(ld_b)
{
	decode_ui12_type(instr);
	//要存放的地址是op_src1->val + op_src2->val的符号扩展
	uint32_t temp;
	if(op_src2->val >> 11)//符号扩展1
		temp = op_src2->val + 0xFFFFF000;
	else
		temp = op_src2->val;
	uint32_t vaddr = op_src1->val + temp;
	//检测地址合规性
	Assert(vaddr < HW_MEM_SIZE, "physical address %x is outside of the physical memory!", vaddr);
	//vaddr = vaddr & 0x7FFFFFFF;
	reg_w(op_dest->reg) = mem_read(vaddr,1);
	//outputfile();
	if(reg_w(op_dest->reg) >> 7)
	{
		reg_w(op_dest->reg) = reg_w(op_dest->reg) + 0xFFFFFF00;
	}
	sprintf(assembly,"ld.b\t%s,\t%s,\t0x%03x", REG_NAME(op_dest->reg), REG_NAME(op_src1->reg), op_src2->imm);
	outputfile();
}