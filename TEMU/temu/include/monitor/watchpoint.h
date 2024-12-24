#ifndef __WATCHPOINT_H__
#define __WATCHPOINT_H__

#include "common.h"

typedef struct watchpoint {
	int NO;
	struct watchpoint *next;

	/* TODO: Add more members if necessary */
	bool flag; //判断是否使用中
    char expr[100];
    int old_value;//记录表达式前后的值
	int new_value;

} WP;

#endif
