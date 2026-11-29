#include <am.h>

void __am_input_keybrd(AM_INPUT_KEYBRD_T *kbd) {
  volatile uint8_t *kbd_base = (volatile uint8_t*)0x10011000;
  uint32_t key_code = *kbd_base;
  if(key_code == 0xF0 || key_code == 0) 
  {
	kbd->keydown = 0;
	key_code = *kbd_base;
  }
  else kbd->keydown = 1;
  kbd->keycode = key_code;
}
