#include <am.h>
#include <klib-macros.h>
#include <riscv/riscv.h>
#include <klib.h>

extern char _heap_start;
extern char _heap_end;

/*
extern char _data_start[];
extern char _data_load_start[];
extern char _data_end[];
extern char _data_size[];

extern char _bss_start[];
extern char _bss_end[];

extern char _text_start[];
extern char _text_end[];
extern char _text_size[];
extern char _text_load_start[];

extern char _rodata_start[];
extern char _rodata_end[];
extern char _rodata_size[];
extern char _rodata_load_start[];

void data_copy()
{
  
  if((uintptr_t)_data_start != (uintptr_t)_data_load_start)
	memcpy(_data_start, _data_load_start, (size_t)_data_size);
  printf("data copy end\n");
  if((uintptr_t)_text_start != (uintptr_t)_text_load_start)
	memcpy(_text_start, _text_load_start, (size_t)_text_size);
  printf("code copy end\n");
  if((uintptr_t)_rodata_start != (uintptr_t)_rodata_load_start)
	memcpy(_rodata_start, _rodata_load_start, (size_t)_rodata_size);
  printf("read only data copy end\n");
}

void clear_bss()
{
  volatile char *p = NULL;
  for(p = _bss_start; p <= _bss_end; p ++)
	*p = 0;
}
*/

int main(const char *args);

extern char _pmem_start;
//#define PMEM_SIZE (128 * 1024 * 1024)
#define PMEM_SIZE (8 * 1024)
#define PMEM_END  ((uintptr_t)&_pmem_start + PMEM_SIZE)

/*
#define RED "\033[31m"
#define GREEN "\033[32m"
#define RESET "\033[0m"
*/

//Area heap = RANGE(&_heap_start, PMEM_END);
Area heap = RANGE(&_heap_start, &_heap_end);
static const char mainargs[MAINARGS_MAX_LEN] = TOSTRING(MAINARGS_PLACEHOLDER); // defined in CFLAGS

void putch(char ch) {
  volatile uint8_t* base = (volatile uint8_t*)0x10000000;
  uint8_t LSR = base[5];
  while(~LSR & 0x20) LSR = base[5];
  outb(0x10000000,ch);
}

char getch()
{
  volatile uint8_t* uart = (volatile uint8_t*)0x10000000;
  if (uart[5] & 0x01) return uart[0];
  else return 0xff;
}

void halt(int code) {
  asm volatile("mv a0, %0; ebreak": :"r"(code));
  while(1);
}

void _trm_init() {
  /*
  data_copy();
  clear_bss();
  */
  uint8_t LCR = 0;
  volatile uint8_t* base = (volatile uint8_t *)0x10000000;
  LCR = base[3];
  base[3] = LCR | 0x80;
  base[0] = 1;
  base[1] = 0;
  base[3] = LCR;

  volatile uint32_t* seg = (volatile uint32_t*)0x10002008;
  /*
  volatile uint32_t* sw = (volatile uint32_t*)0x10002004;
  volatile uint32_t* led = (volatile uint32_t*)0x10002000;
  */
  uint32_t ysyx_ascii = 0;
  uint32_t ysyx_idcode = 0;
  asm volatile ("csrrs %0, 0xf11, x0": "=r"(ysyx_ascii));
  asm volatile ("csrrs %0, 0xf12, x0": "=r"(ysyx_idcode));
  printf("YSYX ASCII : %08x\n", ysyx_ascii);
  printf("YSYX IDCODE: %08x\n", ysyx_idcode);
  *seg = ysyx_idcode;
//  while(*sw != 0xf3) *led = *sw;

  int ret = main(mainargs);
  halt(ret);
}
