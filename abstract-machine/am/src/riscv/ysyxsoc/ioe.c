#include <am.h>
#include <klib-macros.h>
#include <riscv/riscv.h>

void __am_timer_init();

void __am_timer_rtc(AM_TIMER_RTC_T *);
void __am_timer_uptime(AM_TIMER_UPTIME_T *);
void __am_input_keybrd(AM_INPUT_KEYBRD_T *);

static void __am_timer_config(AM_TIMER_CONFIG_T *cfg) { cfg->present = true; cfg->has_rtc = true; }
static void __am_input_config(AM_INPUT_CONFIG_T *cfg) { cfg->present = true;  }
static void __am_uart_config(AM_UART_CONFIG_T *cfg) { cfg->present = true; }
//test
static void __am_audio_config(AM_AUDIO_CONFIG_T *cfg) {cfg->present = false; }
//test
//
static void __am_uart_rx(AM_UART_RX_T *rec) {rec->data = getch(); }

static void __am_gpu_config(AM_GPU_CONFIG_T *cfg)
{
  cfg->present = true;
  cfg->has_accel = false;
  cfg->width = 640;
  cfg->height = 480;
  cfg->vmemsz = 640 * 460 * 4;
}
static void __am_gpu_status(AM_GPU_STATUS_T *st)
{
  st->ready = true;
}
static void __am_gpu_fbdraw(AM_GPU_FBDRAW_T *ctl)
{
  volatile uint32_t *fb = (volatile uint32_t*)0x21000000;
  int sw = io_read(AM_GPU_CONFIG).width;
  int x = ctl->x;
  int y = ctl->y;
  int w = ctl->w;
  int h = ctl->h;
  for(int i = x; i < x + w; i ++)
  {
	for(int j = y; j < y + h; j ++)
	  fb[j * sw + i] = ((uint32_t*)ctl->pixels)[(j - y) * w + (i - x)];
  }
}

static void __am_gpu_init()
{
  int w = io_read(AM_GPU_CONFIG).width;
  int h = io_read(AM_GPU_CONFIG).height;
  volatile uint32_t *fb = (volatile uint32_t*)0x21000000;
  for(int i = 0; i < w; i ++)
	for(int j = 0; j < h; j ++)
	  fb[i * w + j] = 0;
}


typedef void (*handler_t)(void *buf);
static void *lut[128] = {
  [AM_TIMER_CONFIG] = __am_timer_config,
  [AM_TIMER_RTC   ] = __am_timer_rtc,
  [AM_TIMER_UPTIME] = __am_timer_uptime,
  [AM_INPUT_CONFIG] = __am_input_config,
  [AM_INPUT_KEYBRD] = __am_input_keybrd,
  [AM_UART_CONFIG]  = __am_uart_config,
  [AM_UART_RX     ] = __am_uart_rx,
  [AM_AUDIO_CONFIG] = __am_audio_config,
  [AM_GPU_CONFIG  ] = __am_gpu_config,
  [AM_GPU_STATUS  ] = __am_gpu_status,
  [AM_GPU_FBDRAW  ] = __am_gpu_fbdraw,
};

static void fail(void *buf) { panic("access nonexist register"); }

bool ioe_init() {
  for (int i = 0; i < LENGTH(lut); i++)
    if (!lut[i]) lut[i] = fail;
  __am_timer_init();
  __am_gpu_init();
  return true;
}

void ioe_read (int reg, void *buf) { ((handler_t)lut[reg])(buf); }
void ioe_write(int reg, void *buf) { ((handler_t)lut[reg])(buf); }
