#include <am.h>

void __am_input_keybrd(AM_INPUT_KEYBRD_T *kbd) {
  volatile uint8_t *kbd_base = (volatile uint8_t*)0x10011000;
//  uint32_t key_code;
  kbd->keydown = 0;
  kbd->keycode = *kbd_base;
}
