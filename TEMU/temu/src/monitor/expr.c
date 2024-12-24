#include "temu.h"
#include <stdlib.h>
#include "monitor.h"
/* We use the POSIX regex functions to process regular expressions.
 * Type 'man regex' for more information about POSIX regex functions.
 */
#include <sys/types.h>
#include <regex.h>
//const char *regfile[] = {"$zero", "ra", "$tp", "$sp", "a0", "$a1", "$a2", "$a3", "$a4", "$a5", "$a6", "$a7", "$t0", "$t1", "$t2", "$t3", "$t4", "$t5", "$t6", "$t7", "$t8", "$x", "$fp", "$s0", "$s1", "$s2", "$s3", "$s4", "$s5", "$s6", "$s7", "$s8"};

int max(int a,int b)
{
	return (a>b)?a:b;
}
enum {
	NOTYPE = 256, 
	EQ = 1,
	HEXNUM = 2,
	NUM = 3,
	REGNAME = 4,
	NOTEQ = 5,
	AND = 6, 
	OR = 7,
	NEG = 8,
	DEREF = 9,
	/* TODO: Add more token types */

};

static struct rule {
	char *regex;
	int token_type;
} rules[] = {

	/* TODO: Add more rules.
	 * Pay attention to the precedence level of different rules.
	 */

	{" +",	NOTYPE},				// spaces	

	{"\\+", '+'},					// plus
	{"\\-", '-'},
	{"\\*",'*'},
	{"\\/",'/'},

	{"\\(",'('},
	{"\\)",')'},

	{"\\=\\=", EQ},					// equal
	{"\\!\\=",NOTEQ},

	{"\\|\\|",OR},
	{"\\&\\&",AND},
	{"\\!",'!'},

	{"\\$[a-zA-Z]*[0-9]*",REGNAME},
	{"0[xX][0-9a-fA-F]+",HEXNUM},
	{"[0-9]*",NUM},

};

#define NR_REGEX (sizeof(rules) / sizeof(rules[0]) )

static regex_t re[NR_REGEX];

/* Rules are used for many times.
 * Therefore we compile them only once before any usage.
 */
void init_regex() {
	int i;
	char error_msg[128];
	int ret;

	for(i = 0; i < NR_REGEX; i ++) {
		ret = regcomp(&re[i], rules[i].regex, REG_EXTENDED);
		if(ret != 0) {
			regerror(ret, &re[i], error_msg, 128);
			Assert(ret == 0, "regex compilation failed: %s\n%s", error_msg, rules[i].regex);
		}
	}
}

typedef struct token {
	int type;
	char str[32];
} Token;

Token tokens[32];
int nr_token;

static bool make_token(char *e) {
	int position = 0;
	int i;
	regmatch_t pmatch;
	
	nr_token = 0;

	while(e[position] != '\0') {
		/* Try all rules one by one. */
		for(i = 0; i < NR_REGEX; i ++) {
			if(regexec(&re[i], e + position, 1, &pmatch, 0) == 0 && pmatch.rm_so == 0) {
				char *substr_start = e + position;
				int substr_len = pmatch.rm_eo;

				Log("match rules[%d] = \"%s\" at position %d with len %d: %.*s", i, rules[i].regex, position, substr_len, substr_len, substr_start);
				position += substr_len;

				/* TODO: Now a new token is recognized with rules[i]. Add codes
				 * to record the token in the array `tokens'. For certain types
				 * of tokens, some extra actions should be performed.
				 */
				Token temp_token;
				switch(rules[i].token_type) {
					case 256: // NOTYPE
						break;
					case 1: //EQ
						tokens[nr_token].type = 1;
						strcpy(tokens[nr_token].str,"==");
						nr_token++;
						break;
					case 2: //HEXNUM
						tokens[nr_token].type = 2;
						strncpy(tokens[nr_token].str, &e[position - substr_len], substr_len);
                        nr_token ++;
                        break;
					case 3: //NUM
						tokens[nr_token].type = 3;
						strncpy(tokens[nr_token].str, &e[position - substr_len], substr_len);
                        nr_token ++;
                        break;
					case 4: //REGNAME
						tokens[nr_token].type = 4;
						strncpy(tokens[nr_token].str, &e[position - substr_len], substr_len);
                        nr_token ++;
                        break;
					case 5: //NOTEQ
						tokens[nr_token].type = 5;
						strcpy(tokens[nr_token].str,"!=");
						nr_token++;
						break;
					case 6: //AND
						tokens[nr_token].type = 6;
                        strcpy(tokens[nr_token].str, "&&");
                        nr_token++;
                        break;
					case 7: //OR
						tokens[nr_token].type = 7;
                        strcpy(tokens[nr_token].str, "||");
                        nr_token++;
                        break;
					case '+': 
						temp_token.type = '+';
						tokens[nr_token] = temp_token;
						nr_token++;
						break;
					case '-': 
						temp_token.type = '-';
						tokens[nr_token] = temp_token;
						nr_token++;
						break;
					case '*': 
						temp_token.type = '*';
						tokens[nr_token] = temp_token;
						nr_token++;
						break;
					case '/': 
						temp_token.type = '/';
						tokens[nr_token] = temp_token;
						nr_token++;
						break;
					case '(':
						temp_token.type = '(';
						tokens[nr_token] = temp_token;
						nr_token++;
						break;
					case ')':
						temp_token.type = ')';
						tokens[nr_token] = temp_token;
						nr_token++;
						break;
					case '!':
						temp_token.type = '!';
						tokens[nr_token] = temp_token;
						nr_token++;
						break;
					default: //panic("please implement me");
						printf("i = %d and No rules is com.\n", i);
                        break;
				}

				break;
			}
		}

		if(i == NR_REGEX) {
			printf("no match at position %d\n%s\n%*.s^\n", position, e, position, "");
			return false;
		}
	}


	return true; 
}

//括号匹配，判断是否为合法表达式
bool check_parentheses(int p, int q)
{
	//初始两端括号不匹配或没有括号
    if(tokens[p].type != '('  || tokens[q].type != ')')
        return false;
	//判断里面的内容括号是否匹配
    int l = p , r = q;
    while(l < r)
    {
        if(tokens[l].type == '(')
		{
            if(tokens[r].type == ')')
            {
                l ++ , r --;
                continue;
            }

            else
                r --;
        }
        else if(tokens[l].type == ')')
            return false;
        else l ++;
    }
    return true;
}

//求值函数
uint32_t eval(int p, int q) {
	//printf("p = %d , q = %d\n",p,q);
    if (p > q) {
        /* Bad expression */
        //assert(0);  //捕捉逻辑错误
        return 0;
    }
    else if (p == q) {
        /* Single token.
         * For now this token should be a number.
         * Return the value of the number.
         */
		if(tokens[p].type == NUM || tokens[p].type == HEXNUM)
		{
			uint32_t temp;
			sscanf(tokens[p].str,"%d",&temp);
			return temp;
		}
		else if(tokens[p].type == REGNAME)
		{
			//printf("regname\n");
			int i;
			for(i = 0; i < 32 ; i ++) 
			{
				//printf("i = %d , %d\n",i,cpu.gpr[i]._32);
				if(!strcmp(tokens[p].str,regfile[i]))
				{
					return cpu.gpr[i]._32;
				}	
			}
			if(!strcmp(tokens[p].str,"$pc"))
			{
				return cpu.pc;
			}
		}
		return 0;
    }
    else if (check_parentheses(p, q) == true) {
        /* The expression is surrounded by a matched pair of parentheses.
         * If that is the case, just throw away the parentheses.
         */
        // printf("check p = %d, q = %d\n",p + 1 , q - 1);
        return eval(p + 1, q - 1);
    }
	//判断优先级得出主运算符再计算：
    else {
        int op = -1; // op = the position of 主运算符 in the token expression;
		int dom = -2;//优先级，用于确定哪个是主运算符，dom越小优先级越高
		int i;
        for(i = p ; i <= q ; i ++)
        {
			//如果有括号，优先级最高，先跳过整个括号
            if(tokens[i].type == '(')
            {
                while(tokens[i].type != ')')
                    i++;
            }

			//按优先级来判断：OR、AND、NOTEQ、EQ、+-、*/、(负号指针!)（从左往右优先级变大）
			//从左往右来看是优先级高的先算，所以从优先级低的开始递归，让优先级低的最后算
            if(tokens[i].type == 7 && dom <= 7)
			{ //OR
                op = max(op,i);
				dom = 7;
            }

            if(tokens[i].type == 6 && dom <= 6)
			{ //AND
                op = max(op,i);
				dom = 6;
            }

            if((tokens[i].type == 5 || tokens[i].type == 1)&& dom <= 5)
			{ //NOTEQ,EQ
                op = max(op,i);
				dom = 5;
            }

            if((tokens[i].type == '+' || tokens[i].type == '-') && dom <= 4)
			{
                op = max(op, i);
				dom = 4;
            }
            if((tokens[i].type == '*' || tokens[i].type == '/') && dom <= 3)
			{
                op = max(op, i);
				dom = 3;
            }
			if((tokens[i].type == NEG || tokens[i].type == DEREF || tokens[i].type == '!' || tokens[i].type == REGNAME) && dom <= 2)
			{
				op = max(op, i);
				dom = 2;
			}
        }
        //      printf("op position is %d\n", op);
        // if register return $register
        int  op_type = tokens[op].type;

        // 递归处理两边表达式
        uint32_t  val1 = eval(p, op - 1);
        uint32_t  val2 = eval(op + 1, q);
        //      printf("val1 = %d, val2 = %d \n", val1, val2);
        switch (op_type) {
			case NEG:
	    	    return -val2;
	        case DEREF: 
	    	    return mem_read(val2, 4);
			/*case REGNAME:
				for(i = 0; i < 32; i ++) {
					if(*tokens[op].str == *regfile[i])
						return cpu.gpr[i]._32;
				}
				return 0;*/
	        case '!': 
	    	    return !val2;
            case '+':
                return val1 + val2;
            case '-':
                return val1 - val2;
            case '*':
                return val1 * val2;
            case '/':
                if(val2 == 0){
					printf("division can't zero;\n");
                    return 0;
                }
                return val1 / val2;
            case 1:
                return val1 == val2;
            case 5:
                return val1 != val2;
            case 7: 
                return val1 || val2;
            case 6:
                return val1 && val2;
            default:
                printf("No Op type.");
                assert(0);
        }
    }
}

uint32_t expr(char *e, bool *success) 
{
	if(!make_token(e)) {
		*success = false;
		return 0;
	}

	/* TODO: Insert codes to evaluate the expression. */
	//panic("please implement me");
	*success = true;
	int i;
	for(i=0;i<nr_token;i++)
	{
		if(tokens[i].type == '*' && (i == 0 || (tokens[i - 1].type != NUM && tokens[i-1].type!= HEXNUM && tokens[i-1].type!= REGNAME && tokens[i-1].type!=')')) ) 
		{
			tokens[i].type = DEREF;//处理指针和乘号
		} 
		
        if(tokens[i].type == '-' && (i == 0 || (tokens[i - 1].type != NUM && tokens[i-1].type!= HEXNUM && tokens[i-1].type != REGNAME && tokens[i-1].type!=')')) ) 
        {
			tokens[i].type = NEG;//处理负数：若符号前是数字或寄存器或括号则为减号（减号则不必过多说明），否则为负号
		}    
	}		
	
	return eval(0,nr_token-1);
}

