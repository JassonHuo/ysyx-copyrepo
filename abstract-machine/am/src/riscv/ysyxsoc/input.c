#include <am.h>

void __am_input_keybrd(AM_INPUT_KEYBRD_T *kbd) {
  volatile uint32_t *kbd_base = (volatile uint32_t*)0x10011000;
  uint32_t key_code;
  if(*kbd_base) kbd->keydown = 1;
  else kbd->keydown = 0;
  if(*kbd_base == 0x15) key_code = 'q';

  kbd->keycode = key_code;
}
