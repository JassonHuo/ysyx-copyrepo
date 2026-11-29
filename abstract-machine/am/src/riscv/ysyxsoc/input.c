#include <am.h>

#define ak(key) AM_KEY_NAMES(key)

static uint8_t lut[] = 
{
  [0x76] = ak(ESCAPE)
};

void __am_input_keybrd(AM_INPUT_KEYBRD_T *kbd) {
  volatile uint8_t *kbd_base = (volatile uint8_t*)0x10011000;
  uint32_t key_code = *kbd_base;
  if(key_code == 0xF0 || key_code == 0) 
  {
	kbd->keydown = 0;
	key_code = *kbd_base;
  }
  else kbd->keydown = 1;
  kbd->keycode = lut[key_code];
}
