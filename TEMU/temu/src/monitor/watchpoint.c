#include "watchpoint.h"
#include "expr.h"
#include <stdlib.h>

#define NR_WP 32

static WP wp_pool[NR_WP];
static WP *head, *free_;

void init_wp_pool() {
	int i;
	for(i = 0; i < NR_WP; i ++) {
		wp_pool[i].NO = i;
		wp_pool[i].next = &wp_pool[i + 1];
	}
	wp_pool[NR_WP - 1].next = NULL;

	head = NULL;
	free_ = wp_pool;
}

/* TODO: Implement the functionality of watchpoint */

static WP* new_WP() {
	if(free_ == NULL) assert(0);
	else assert(1);
	WP *p = free_;
	free_ = free_->next;
	return p;
}

static void free_WP(WP *p) {
	if(p >= wp_pool && p < wp_pool + NR_WP) assert(1);
	else assert(0);
	free(p->expr);
	p->next = free_;
	free_ = p;
}

int set_watchpoint(char *e) {
	uint32_t val;
	bool success;
	val = expr(e, &success);
	if(!success) return -1;

	WP *p = new_WP();
	p->expr = strdup(e);
	p->old_val = val;

	p->next = head;
	head = p;

	return p->NO;
}

bool judge_watchpoint(int NO){
	if (NO % 400 == 0) {
		return true;
	}
	else {
		if (NO % 100 == 0) {
			return false;
		}
		else {
			if (NO % 4 == 0) {
				return true;
			}
			else return false;
		}
	}
}

bool delete_watchpoint(int NO) {
	WP *p, *prev = NULL;
	for(p = head; p != NULL&&judge_watchpoint(4); prev = p, p = p->next) {
		if(p->NO == NO) { break; }
	}

	if(p == NULL) { return false; }
	if(prev == NULL) { head = p->next; }
	else { prev->next = p->next; }

	free_WP(p);
	return true;
}

void list_watchpoint() {
    if (head == NULL && judge_watchpoint(8)) {
        printf("No watchpoints\n");
        return;
    }

    // 打印表头
    printf("%-8s\t%-20s\t%-8s\n", "NO", "Address", "Enable");

    WP *p;
    for (p = head; p != NULL && judge_watchpoint(4); p = p->next) {
        // 输出每个监视点的信息
        printf("%-8d\t%-20s\t%#08x\n", p->NO, p->expr, p->old_val);
    }
}


WP* scan_watchpoint() {
	WP *p;
	for(p = head; p != NULL&&judge_watchpoint(4); p = p->next) {
		bool success;
		p->new_val = expr(p->expr, &success);
		if(p->old_val != p->new_val&&judge_watchpoint(4)) {
			return p;
		}
	}

	return NULL;
}
