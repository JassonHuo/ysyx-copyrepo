#include <stdio.h>
#ifdef CONFIG_NPC
#include <Vysyx_26060166.h>
#else
#include <VysyxSoCFull.h>
#endif
#include <verilated.h>
#include <stdint.h>
#include "svdpi.h"
#ifdef CONFIG_NPC
#include "Vysyx_26060166__Dpi.h"
#else
#include "VysyxSoCFull__Dpi.h"
#endif
#include <limits.h>
#include <fstream>
#include <cstring>
#include <iostream>	
#include <sstream>
#include <time.h>
#include <sys/time.h>
#include "sdb.h"
#include <capstone/capstone.h>
#include <verilated_vcd_c.h>
#ifdef CONFIG_NPC
#include "Vysyx_26060166___024root.h"
#else
#include "VysyxSoCFull___024root.h"
#include <nvboard.h>
#endif
#include <signal.h>

#define EBREAK 0x00100073 
#define GREEN "\033[32m"
#define RED "\033[31m"
#define BLUE "\033[34m"
#define YELLOW "\033[33m"
#define RESET "\033[0m"
#define IB_SIZE 16
#define MB_SIZE 100
#define FB_SIZE 300
#define BUFFER_IRING 0
#define BUFFER_MEMORY 1
#define BUFFER_FUNCTION 2

#define cat(a, b) a##b
#define CONCAT(x, y) cat(x, y)
#define CSRCAT(x) CONCAT(CSR_PUBLIC_PATH, x)
#ifdef CONFIG_NPC
#define CSR_PUBLIC_PATH top->rootp->ysyx_26060166__DOT__csr0__DOT__
#else
#define CSR_PUBLIC_PATH top->rootp->ysyxSoCFull__DOT__asic__DOT__cpu__DOT__cpu__DOT__csr0__DOT__
#endif

#define TRACE(a) CONFIG_##a##TRACE
#define CONFIG_TRACES  \
  defined(TRACE(I)) || \
  defined(TRACE(M)) || \
  defined(TRACE(F))

#define FT_DISPLAY do{\
  int p = 0;\
  p += sprintf(tmp, "%08x:-", pc);\
  for(int i = 0; i < layer; i ++) p += sprintf(tmp + p, "--");\
}while(0)

uint32_t mem[0xfff] = {0};
uint8_t flash[0x10000000] = {0};
uint8_t psram[4 * 1024 * 1024] = {0};
uint16_t sdram[4 * 4 * 8192 * 512] = {0};
uint32_t video_ram[640 * 480] = {0};

uint64_t cycle_num = 0;
uint64_t inst_num = 0;
uint64_t ifu_times = 0;
uint64_t lsu_times = 0;
uint64_t exu_times = 0;
uint64_t compute_times = 0;
uint64_t lsinst_times = 0;
uint64_t csr_times = 0;
uint64_t sys_times = 0;
uint64_t jmp_times = 0;
uint64_t branch_times = 0;
uint64_t lslayout_times = 0;
uint64_t iflayout_times = 0;
uint64_t ifbuswait_times = 0;
uint64_t ifvalidwait_times = 0;
uint64_t ifdonewait_times = 0;
uint64_t icache_miss_times = 0;

uint64_t icache_miss_layout = 0;
uint64_t icache_acc_layout = 0;

uint64_t compute_len = 0;
uint64_t lsinst_len = 0;
uint64_t csr_len = 0;
uint64_t sys_len = 0;
uint64_t jmp_len = 0;
uint64_t branch_len = 0;

uint64_t compute_running = 0;
uint64_t lsinst_running = 0;
uint64_t csr_running = 0;
uint64_t sys_running = 0;
uint64_t jmp_running = 0;
uint64_t branch_running = 0;

static VerilatedContext *contextp = new VerilatedContext;
static TOP_NAME *top = new TOP_NAME;
#ifndef CONFIG_NPC
void nvboard_bind_all_pins(TOP_NAME *top);
#endif
//static VysyxSoCFull *top = new VysyxSoCFull;
VerilatedVcdC* tfp = new VerilatedVcdC;

static struct timeval tv;
static uint8_t *serial_base = NULL;
static uint64_t start_time;
static uint32_t before_pc;
static bool done = false;

void sdb_mainloop();
char *march_func(uint32_t addr);
#ifdef CONFIG_DIFFTEST
void difftest_step();
void init_difftest();
#endif
int NPC_state = NPC_STOP;
bool to_device = false;
uint32_t skip_pc = 0;

void sigint_handler(int sig)
{
  NPC_state = NPC_INTERUPT;
}

#ifdef CONFIG_TRACES

#define INQUE(a, b) do{\
  memcpy(a##_buffer[b##_tail], str, 100);\
  b##_tail = (b##_tail + 1) % b##_SIZE;\
  if(b##_tail == b##_head)\
  b##_head = (b##_head + 1) % b##_SIZE;\
}while(0)

#define DISPLAY(a, b) do{\
  for(int i = b##_head; i != b##_tail;)\
  {\
	if(i == (b##_tail - 1 + b##_SIZE) % b##_SIZE)\
		printf(RED " -->");\
	printf("%s" RESET "\n", a##_buffer[i]);\
	i = (i + 1) % b##_SIZE;\
  }\
}while(0)

#endif

#ifdef CONFIG_ITRACE
static char iring_buffer[IB_SIZE][100];
static int IB_head = 0; 
static int IB_tail = 0;

static void ib_inQue(char *str)
{
  INQUE(iring, IB);
}

static void display_ib()
{
  DISPLAY(iring, IB);
}
#endif

#ifdef CONFIG_MTRACE
static char memory_buffer[MB_SIZE][100];
static int MB_head = 0;
static int MB_tail = 0;

static void mb_inQue(char *str)
{
 /*
  memcpy(memory_buffer[mb_tail], str, 100);
  mb_tail = (mb_tail + 1) % MB_SIZE;
  */
  INQUE(memory, MB);
}

static void display_mb()
{
  /*
  for(int i = mb_head; i != mb_tail; i ++)
  {
	printf("%s\n", memory_buffer[i]);
	i = (i + 1) % MB_SIZE;
  }
  */
  DISPLAY(memory, MB);
}
#endif

#ifdef CONFIG_FTRACE
static char function_buffer[FB_SIZE][500];
static int FB_head = 0;
static int FB_tail = 0;
static int layer = 0;
static void fb_inQue(char *str)
{
  INQUE(function, FB);
}

static void display_fb()
{
//  DISPLAY(function, FB);
  for(int i = FB_head; i != FB_tail; )
  {
	printf("%s\n", function_buffer[i]);
	i = (i + 1) % FB_SIZE;
  }
}
#endif


void init_disasm();
extern "C" void do_quitcheck();

static void init_file(char *args);
static void init_batch_mode(char *args);
void init_elf(char *args);

int batch_mode_open();
uint32_t c_get_Pc();
uint32_t c_get_Reg(int idx);

FILE *fp = NULL;


static struct {
  const char *signal;
  int arg_num;
  void (*init)(char *);
} arg_table[] = {
  {"-f", 1, init_file},
  {"-b", 0, init_batch_mode},
  {"-e", 1, init_elf},
};

int ARG_SIZE = ARR_SIZE(arg_table);

void read_arg(int argc, char **args)
{
  if(argc == 1)
  {
	printf("Arg num Error\n");
	exit(1);
  }
  for(int i = 1; i < argc; i++)
  {
	/*
	for(int m = 0; m < argc; m ++)
	  printf("%s\n", args[m]);
	  */
	for(int j = 0; j < ARG_SIZE; j++)
	{
	  if(!strcmp(args[i], arg_table[j].signal))
	  {

		char *arg_arr = NULL;
		if(arg_table[j].arg_num)
		  arg_arr = (char*)malloc(arg_table[j].arg_num * 200 * sizeof(char));
		int p = 0;
//		printf("%d %d\n", i, j);
//		printf("%s %s\n", args[i], arg_table[j].signal);
		for(int k = i + 1; k <= i + arg_table[j].arg_num; k++)
		{
//		  printf("%d\n", i);
//		  printf("%d\n", k);
		  p += sprintf(arg_arr, "%s,", args[k]);
		}
		arg_table[j].init(arg_arr);
		free(arg_arr);
		i += arg_table[j].arg_num;
		break;
	  }
	}
  }
}

void init_file(char *args)
{
  char *file_name = strtok(args, ",");
  fp = fopen(file_name, "rb");
  if(fp == NULL)
  {
	printf("File open Error %s\n", file_name);
	exit(1);
  }
  int mem_top = 0;
//  while(fread(mem + mem_top++, 4, 1, fp));
  while(fread((uint32_t*)flash + mem_top++, 4, 1, fp));
}

void init_batch_mode(char *args)
{
//  int batch_mode_open();
  fflush(stdout);
  batch_mode_open();
}


void ebreak()
{
//  ebreak_happened = true;
  /*
  printf("[%s:%d %s] npc: ", __FILE__, __LINE__, __func__);
  if(!top->a0)
	printf(GREEN "HIT GOOD TRAP " RESET);
  else
	printf(RED "HIT BAD TRAP " RESET);
  printf("at pc = %08x\n", top->pc);
  */
  NPC_state = NPC_END;
}

static inline void time_init()
{
  gettimeofday(&tv, NULL);
  start_time = tv.tv_sec * 1000000 + tv.tv_usec;
}

static inline uint64_t get_time()
{
  gettimeofday(&tv, NULL);
  return tv.tv_sec * 1000000 + tv.tv_usec - start_time;
}

extern "C" void flash_read(int32_t addr, int32_t *data) { *data = *(int32_t*)(flash + addr);}
extern "C" void mrom_read(int32_t addr, int32_t *data) { *data = mem[(addr - 0x20000000) >> 2]; }

extern "C" void TO_device()
{
  to_device = true;
  skip_pc = c_get_Pc();
}

static void check_axi()
{
}

extern "C" int pmem_read(int addr)
{
#ifdef CONFIG_MTRACE
  char tmp[100];
#ifdef MTRACE_RANGE
  if(addr >= MTRACE_MIN && addr <= MTRACE_MAX)
  {
#endif
  sprintf(tmp, "\t0x%08x: pmem_read  at %08x", c_get_Pc(), addr);
  mb_inQue(tmp);
#ifdef MTRACE_RANGE
  }
#endif
#endif

  if(addr == 0x02000000) {to_device = true; skip_pc = c_get_Pc(); return 0;}
  else if(addr == 0x10000048) {to_device = true;skip_pc = c_get_Pc(); return (uint32_t)get_time();}
  else if(addr == 0x1000004c){to_device = true;  skip_pc = c_get_Pc(); return get_time() >> 32;}
  else if(addr >= 0x80000000 && addr <= 0x87ffffff) return ((uint32_t*)flash)[((uint32_t)addr - 0x80000000) >> 2];
  else 
  {
#ifdef CONFIG_MTRACE
	display_mb();
#endif
	printf("read: %08x out of range\n", addr);
	NPC_state = NPC_ABORT;
	return 1;
  }
}

extern "C" void pmem_write(int waddr, int wdata, char wmask)
{
  //if(top->clock)
  {
#ifdef CONFIG_MTRACE
	char tmp[100];
#ifdef MTRACE_RANGE
	if(waddr >= MTRACE_MIN && waddr <= MTRACE_MAX)
	{
#endif
	sprintf(tmp, "\t0x%08x: pmem_write at %08x", c_get_Pc(), waddr);
	mb_inQue(tmp);
#ifdef MTRACE_RANGE
	}
#endif
#endif
	if(waddr == 0x10000048) {to_device = true; skip_pc = c_get_Pc(); return;}
	else if(waddr == 0x1000004c) {to_device = true; skip_pc = c_get_Pc(); return;}
	else if(waddr == 0x10000000)
	{
	  to_device = true;
      putchar(wdata);
	  skip_pc = c_get_Pc(); 
	  fflush(stdout);
	}
	else if(waddr >= 0x80000000 && waddr <= 0x87ffffff)
	{
	  uint32_t tmp = ((uint32_t*)flash)[((uint32_t)waddr - 0x80000000) >> 2];
	  uint32_t byte_mask = 0;
	  uint32_t mask = 0;
	  /*
	  for (int byte = 0; byte < 4; byte ++)
	  {
		byte_mask = wmask % 2;
		wmask /= 2;
		if(byte_mask)
		  mask = mask | 0xFF << byte * 8;
	  }
	  uint32_t tmp_mask = mask;
	  while(tmp_mask % 2 == 0)
	  {
		if(!tmp_mask)
		  break;
		tmp_mask = tmp_mask >> 4;
	  }
	  wdata = wdata & tmp_mask;
	  while(tmp_mask != mask)
	  {
		tmp_mask = tmp_mask << 4;
		wdata = wdata << 4;
	  }
	  */
	  if(wmask % 2) mask |= 0xFF;
	  wmask /= 2;
	  if(wmask % 2) mask |= 0xFF00;
	  wmask /= 2;
	  if(wmask % 2) mask |= 0xFF0000;
	  wmask /= 2;
	  if(wmask % 2) mask |= 0xFF000000;
	  tmp = (tmp & ~mask) | (wdata & mask);
	  ((uint32_t*)flash)[((uint32_t)waddr - 0x80000000) >> 2] = tmp;
	}
	else
	{
#ifdef CONFIG_MTRACE
	  display_mb();
#endif
	  printf("write: %08x out of range\n", waddr);
	  NPC_state = NPC_ABORT;
	  tfp->close();
	}
  }
}

extern "C" int psram_read(int addr)
{
  uint32_t read_num = *(uint32_t*)(psram + addr);
//  printf("read data: %08x from %08x\n", read_num, addr);
  return read_num;
}

extern "C" void psram_write(int addr, int data)
{
//  printf("write data: %08x at %08x\n", data, addr);
  psram[addr] = (uint8_t)data;
}

extern "C" int sdram_read(int addr, int chip_no)
{
  uint32_t read_num = (uint32_t)sdram[chip_no * 4 * 8192 * 512 + addr];
//  printf("addr %08x: %08x\n", addr, read_num);
  return read_num;
}

extern "C" void sdram_write(int addr, int data, int mask, int chip_no)
{
  uint16_t dqm = (uint16_t)(mask & 0x3);
  uint16_t local_mask = 0;
  if((dqm & 0x1) == 0) local_mask |= 0x00FF;
  if((dqm & 0x2) == 0) local_mask |= 0xFF00;
  uint16_t tmp = sdram[chip_no * 4 * 8192 * 512 + addr];
  sdram[chip_no * 4 * 8192 * 512 + addr] = (tmp & ~local_mask) | ((uint16_t)data & local_mask);
//  printf("addr %08x, before %08x, after %08x\n", addr, tmp, sdram[addr]);
}

extern "C" int vm_read(int addr)
{
  return video_ram[addr >> 2];
}

extern "C" void vm_write(int addr, int data, int mask)
{
  uint32_t tmp = video_ram[addr >> 2];
//  printf("write %08x at %08x\n", data, addr >> 2);
  video_ram[addr >> 2] = (tmp & ~mask) | (data & mask);
}

extern "C" void do_quitcheck()
{
  double icache_acc_persent = (double)(ifu_times - icache_miss_times) / (double)ifu_times;
  double icache_miss_persent = (double)icache_miss_times / (double)ifu_times;
  double acc_time = (double)icache_acc_layout / (double)ifu_times;
  double miss_time = (double)icache_miss_layout / (double)icache_miss_times;
  double AMAT = acc_time + (icache_miss_persent * miss_time);
  printf("\n===================Performance Report====================\n");
  printf("All cycle: %ld, Inst num: %ld, IPC: %lf\n", cycle_num, inst_num, (double)inst_num / (double)cycle_num);
  printf("IFU: %ld,       LSU: %ld,      EXU: %ld\n", ifu_times, lsu_times, exu_times);
  printf("\nInst: \n");
  printf("Compute   Inst: %10ld(%%%7.4lf) Average Cycle: %7.4lf\n", compute_times, 100 * (double)compute_times / (double)inst_num, (double)compute_len / (double)compute_times);
  printf("LoadStore Inst: %10ld(%%%7.4lf) Average Cycle: %7.4lf\n", lsinst_times, 100 * (double)lsinst_times / (double)inst_num, (double)lsinst_len / (double)lsinst_times);
  printf("Jump      Inst: %10ld(%%%7.4lf) Average Cycle: %7.4lf\n", jmp_times, 100 * (double)jmp_times / (double)inst_num, (double)jmp_len / (double)jmp_times);
  printf("Branch    Inst: %10ld(%%%7.4lf) Average Cycle: %7.4lf\n", branch_times, 100 * (double)branch_times / (double)inst_num, (double)branch_len / (double)branch_times);
  printf("Csr       Inst: %10ld(%%%7.4lf) Average Cycle: %7.4lf\n", csr_times, 100 * (double)csr_times / (double)inst_num, (double)csr_len / (double)csr_times);
  printf("System    Inst: %10ld(%%%7.4lf) Average Cycle: %7.4lf\n", sys_times, 100 * (double)sys_times / (double)inst_num, (double)sys_len / (double)sys_times);
  printf("\nAverage Layout: \n");
  printf("LS WAITDATA: %10lf\n", (double)lslayout_times / (double)lsinst_times);
  printf("IF WAITDATA: %10lf\n", (double)iflayout_times / (double)inst_num);
  printf("IF BUS     : %10lf\n", (double)ifbuswait_times / (double)inst_num);
  printf("IF AFTER   : %10lf\n", (double)ifvalidwait_times / (double)inst_num);
  printf("IF WAITDONE: %10lf\n", (double)ifdonewait_times / (double)inst_num);
  printf("\nicache AMAT: \n");
  printf("access     : %10ld(%%%7.4lf), %ld\n", ifu_times - icache_miss_times, 100 * icache_acc_persent);
  printf("miss       : %10ld(%%%7.4lf), %ld\n", icache_miss_times, 100 * icache_miss_persent);
  printf("acc layout : %10ld\n", (uint64_t)acc_time);
  printf("miss layout: %10ld\n", (uint64_t)miss_time);
  printf("AMAT:      : %10ld\n", (uint64_t)AMAT);
  printf("=========================================================\n");
	
  printf("[%s:%d %s] npc: ", __FILE__, __LINE__, __func__);
  if(NPC_state == NPC_ABORT)
  {
	printf(RED "ABORT " RESET);
  }
  else if(NPC_state == NPC_INTERUPT)
	printf(YELLOW "INTERUPT " RESET);
  else if(!c_get_Reg(10))
	printf(GREEN "HIT GOOD TRAP " RESET);
  else
	printf(RED "HIT BAD TRAP " RESET);
  printf("at pc = %08x\n", before_pc);
//  if(NPC_state == NPC_ABORT)
//	exit(1);
}

extern "C" void npc_abort()
{
  NPC_state = NPC_ABORT;
}

extern "C" void out_done(svLogic npc_done)
{
  done = npc_done;
}

extern "C" void ifu_plusOne()
{
  ifu_times ++;
}

extern "C" void lsu_plusOne()
{
  lsu_times ++;
}

extern "C" void exu_plusOne()
{
  exu_times ++;
}

extern "C" void compute_plusOne()
{
  compute_times ++;
  compute_running = cycle_num;
}

extern "C" void lsinst_plusOne()
{
  lsinst_times ++;
  lsinst_running = cycle_num;
}

extern "C" void csr_plusOne()
{
  csr_times ++;
  csr_running = cycle_num;
}

extern "C" void branch_plusOne()
{
  branch_times ++;
  branch_running = cycle_num;
}

extern "C" void jmp_plusOne()
{
  jmp_times ++;
  jmp_running = cycle_num;
}

extern "C" void sys_plusOne()
{
  sys_times ++;
  sys_running = cycle_num;
}

extern "C" void ls_layplusOne()
{
  lslayout_times ++;
}

extern "C" void if_layplusOne()
{
  iflayout_times ++;
}

extern "C" void if_buswait_plusOne()
{
  ifbuswait_times ++;
}

extern "C" void if_validwait_plusOne()
{
  ifvalidwait_times ++;
}

extern "C" void if_donewait_plusOne()
{
  ifdonewait_times ++;
}

extern "C" void icache_miss_plusOne()
{
  icache_miss_times ++;
}

extern "C" void icache_miss_layout_plusOne()
{
  icache_miss_layout ++;
}

extern "C" void icache_acc_layout_plusOne()
{
  icache_acc_layout ++;
}

uint32_t hex2num(std::string &hex)
{
  return std::stoul(hex, nullptr, 16);
}


uint32_t c_get_Reg(int idx)
{
  /*
  extern int get_Reg(int idx);
  assert(top != NULL);
  assert(svGetScopeFromName("TOP") != NULL);
  svSetScope(svGetScopeFromName("TOP.top.gpr0.Gpr"));
  return (uint32_t)get_Reg(idx);
  */
  if(idx >= 0 && idx <= 15)
#ifdef CONFIG_NPC
	return top->rootp->ysyx_26060166__DOT__gpr0__DOT__Gpr__DOT__rf[idx];
#else
	return top->rootp->ysyxSoCFull__DOT__asic__DOT__cpu__DOT__cpu__DOT__gpr0__DOT__Gpr__DOT__rf[idx];
#endif
  return 0;
}

uint32_t c_get_Inst()
{
  /*
  extern int get_Inst();
  svSetScope(svGetScopeFromName("TOP.top.idu0"));
  return (uint32_t)get_Inst();
  */
#ifdef CONFIG_NPC
  return top->rootp->ysyx_26060166__DOT__ifu0__DOT__inst;
#else
  return top->rootp->ysyxSoCFull__DOT__asic__DOT__cpu__DOT__cpu__DOT__ifu0__DOT__inst;
#endif
}

uint32_t c_get_Pc()
{
  /*
  extern int get_Pc();
  svSetScope(svGetScopeFromName("TOP.top.ifu0.pc0"));
  return (uint32_t)get_Pc();
  */
#ifdef CONFIG_NPC
  return top->rootp->ysyx_26060166__DOT__ifu0__DOT__pc0__DOT__pc;
#else
  return top->rootp->ysyxSoCFull__DOT__asic__DOT__cpu__DOT__cpu__DOT__ifu0__DOT__pc0__DOT__pc;
#endif
}

uint32_t c_get_Csr(int idx)
{
  /*
  extern int get_Csr(int idx);
  svSetScope(svGetScopeFromName("TOP.top.csr0"));
  return (uint32_t)get_Csr(idx);
  */
  if(idx == 0xf11)
	return CSRCAT(mvendorid);
  else if(idx == 0xf12)
	return CSRCAT(marchid);
  else if(idx == 0x341)
	return CSRCAT(mepc);
  else if(idx == 0x342)
	return CSRCAT(mcause);
  else if(idx == 0x300)
	return CSRCAT(mstatus);
  else if(idx == 0x305)
	return CSRCAT(mtvec);
  else
	return 0;
}

void run_cycle(uint64_t n)
{
  bool output_pc = false;
  if(n != (uint64_t)-1)
	output_pc = true;
#ifdef CONFIG_NPC
  for(uint64_t i = 0; i < n && NPC_state != NPC_END; i ++)
#else
  for(uint64_t i = 0; i < n && NPC_state != NPC_END && nvboard_update(); i ++)
#endif
  {
#ifdef CONFIG_ITRACE
	uint32_t isa_inst = c_get_Inst();
	uint32_t pc = c_get_Pc();
	int p = 0;
	uint8_t* inst = (uint8_t*)&isa_inst;
	void disassemble(char *str, int size, uint64_t pc, uint8_t *code, int nbyte);
	char inst_str[90];
	char tmp[100];
	p += sprintf(inst_str, "0x%08x: ", pc);
	if(isa_inst)
	  disassemble(inst_str + p, 100, (uint64_t)pc, inst, 4);
	for(int i = 3; i >= 0; i --)
	  p += sprintf(inst_str + strlen(inst_str), "%02x ", inst[i]);
	sprintf(tmp, "\t%s", inst_str);
//	if(top->rootp->ysyxSoCFull__DOT__asic__DOT__cpu__DOT__cpu__DOT__wbu0__DOT__done)
	if(done)
	  ib_inQue(tmp);
	if(output_pc)
	  printf("%s\n", inst_str);
#endif

#ifdef CONFIG_FTRACE
	uint32_t full_inst;
#ifdef CONFIG_ITRACE
	full_inst = isa_inst;
#else
	full_inst = c_get_Inst();
	uint32_t pc = c_get_Pc();
#endif
	uint8_t opcode = full_inst & 0x7f;
	if(opcode == 0x6f || opcode == 0x67)
	{
	  uint8_t rd = (full_inst >> 7) & 0x1f;
	  uint8_t rs1 = (full_inst >> 15) & 0x1f;
	  int32_t imm;
	  char tmp[500];
	  if(opcode == 0x6f && rd == 1)
	  {
		imm = (((int32_t)full_inst >> 30) << 20) | 
		  (((full_inst >> 12) & 0xff) << 12) | 
		  (((full_inst >> 20) & 0x1) <<11) | 
		  (((full_inst >> 21) & 0x3ff) << 1);
		uint32_t tar_addr = pc + imm;
		char *func_name = march_func(tar_addr);
		int p = 0;
		p += sprintf(tmp, "%08x:-", pc);
		for(int i = 0; i < layer; i ++) p += sprintf(tmp + p, "--");
		sprintf(tmp + p, "call[%s@%08x]", func_name, tar_addr);
		free(func_name);
		layer ++;
		fb_inQue(tmp);
	  }
	  else if(opcode == 0x67)
	  {
		imm = (int32_t)full_inst >> 20;
		if(imm == 0 && rd == 0 && rs1 == 1)
		{
		  uint32_t tar_addr = c_get_Reg(rs1);
		  char *func_name = march_func(tar_addr);
		  layer--;
		  int p = 0;
		  p += sprintf(tmp, "%08x:-", pc);
		  for(int i = 0; i < layer; i ++) p += sprintf(tmp + p, "--");
		  sprintf(tmp + p, "ret[%08x]", tar_addr);
		  free(func_name);
		  fb_inQue(tmp);
		}
		else if(rd == 1)
		{
		  uint32_t tar_addr = c_get_Reg(rs1) + imm;
		  char *func_name = march_func(tar_addr);
		  int p = 0;
		  p += sprintf(tmp, "%08x:-", pc);
		  for(int i = 0; i < layer; i ++) p += sprintf(tmp + p, "--");
		  layer++;
		  sprintf(tmp + p, "call[%s@%08x]", func_name, tar_addr);
		  free(func_name);
		  fb_inQue(tmp);
		}
	  }
	}
#endif
	top->clock = 0;
	top->eval();
//	if(NPC_state == NPC_END || NPC_state == NPC_ABORT)break;
#ifdef CONFIG_WAVE
	tfp->dump(contextp->time());
	contextp->timeInc(1);
	tfp->flush();
#endif
	before_pc = c_get_Pc();
	top->clock = 1;
	top->eval();
#ifdef CONFIG_WAVE
	tfp->dump(contextp->time());
	contextp->timeInc(1);
	tfp->flush();
#endif
#ifdef CONFIG_DIFFTEST
//	static bool done;
//	static bool pre_done;
//	pre_done = done;
//	done = top->rootp->ysyxSoCFull__DOT__asic__DOT__cpu__DOT__cpu__DOT__wbu0__DOT__done;
	if(done)
	  difftest_step();
#endif
	cycle_num ++;
	if(done)
	{
	  inst_num ++;
	  if(compute_running)
		compute_len += cycle_num - compute_running;
	  else if(lsinst_running)
		lsinst_len += cycle_num - lsinst_running;
	  else if(csr_running)
		csr_len += cycle_num - csr_running;
	  else if(sys_running)
		sys_len += cycle_num - sys_running;
	  else if(jmp_running)
		jmp_len += cycle_num - jmp_running;
	  else if(branch_running)
		branch_len += cycle_num - branch_running;
      compute_running = 0;
      lsinst_running = 0;
      csr_running = 0;
      sys_running = 0;
      jmp_running = 0;
      branch_running = 0;
	}
	if(NPC_state != NPC_RUNNING)
	{
#ifdef CONFIG_ITRACE
	  display_ib();
#endif
	  return;
	}
  }
}

uint32_t char_test[] = {
  0x100007b7,
  0x04100713,
  0x00e78023,
  0x00a00713,
  0x00000513,
  0x00008067
};

int main(int argc, char** argv) {
#ifndef CONFIG_NPC
  nvboard_bind_all_pins(top);
  nvboard_init();
#endif
  struct sigaction sa;
  sa.sa_handler = sigint_handler;
  sigemptyset(&sa.sa_mask);
  sa.sa_flags = 0;
  sigaction(SIGINT, &sa, NULL);
//  for(uint32_t i = 0; i < sizeof(char_test) / sizeof(char_test[0]) / 4; i ++)
  /*
  for(int i = 0; i < sizeof(char_test) / sizeof(char_test[0]); i ++)
  {
	static uint32_t* p = (uint32_t*)flash;
	*(p++) = char_test[i];
  }
  */
  Verilated::commandArgs(argc, argv);
  /*
  printf(BLUE "Open physical memory area [0x80000000, 0x87ffffff]" RESET "\n");
  printf(BLUE "Open device serial at [0x10000000, 0x10000004]" RESET "\n");
  printf(BLUE "Open device rtc at [0x10000048, 0x1000004f]" RESET "\n");
  */
#ifdef CONFIG_WAVE
  Verilated::traceEverOn(true);
  top->trace(tfp, 99);
  tfp->open("wave.vcd");
  printf(BLUE "[%s %d %s] Open wave dump to wave.vcd" RESET "\n", __FILE__, __LINE__, __func__);
#endif

  read_arg(argc, argv);
  init_disasm();

  top->reset = 1;

  /*
  for(int p = 0; p < 0x1000; p += 4)
	*(volatile uint32_t*)(flash + p) = p + 0x30000000;
	*/

  for(int i = 0; i < 10; i ++)
  {
	top->clock = 0;
	top->eval();
#ifdef CONFIG_WAVE
	tfp->dump(contextp->time());
	contextp->timeInc(1);
	tfp->flush();
#endif
	top->clock = 1;
	top->eval();
#ifndef CONFIG_NPC
	nvboard_update();
#endif
#ifdef CONFIG_WAVE
	tfp->dump(contextp->time());
	contextp->timeInc(1);
	tfp->flush();
#endif
  }
  top->reset = 0;
  time_init();
#ifdef CONFIG_DIFFTEST
  init_difftest();
#endif
  sdb_mainloop();
  /*
  for(int i = 0; i < 10; i ++)
	printf("%08x\n", psram[i]);
	*/
#ifdef CONFIG_FTRACE
  display_fb();
#endif
#ifdef CONFIG_WAVE
  tfp->close();
#endif
#ifndef CONFIG_NPC
  nvboard_quit();
#endif // CONFIG_NPC
  if(NPC_state == NPC_QUIT)
	return 0;
  do_quitcheck();
//  printf("%04x\n", sdram[0]);
 // printf("%04x\n", sdram[1 * 8192 * 512]);
//  return c_get_Reg(10);
  return (NPC_state == NPC_ABORT | c_get_Reg(10));
}
