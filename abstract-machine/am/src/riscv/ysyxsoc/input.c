#include <am.h>

#define ak(key) AM_KEY_##key
const static uint8_t lut[] = 
{
  [0x76] = ak(ESCAPE),
  [0x05] = ak(F1),
  [0x06] = ak(F2),
  [0x04] = ak(F3),
  [0x0c] = ak(F4),
  [0x03] = ak(F5),
  [0x0b] = ak(F6),
  [0x83] = ak(F7),
  [0x0a] = ak(F8),
  [0x01] = ak(F9),
  [0x09] = ak(F10),
  [0x78] = ak(F11),
  [0x07] = ak(F12),

  [0x0e] = ak(GRAVE),
  [0x16] = ak(1),
  [0x1e] = ak(2),
  [0x26] = ak(3),
  [0x25] = ak(4),
  [0x2e] = ak(5),
  [0x36] = ak(6),
  [0x3d] = ak(7),
  [0x3e] = ak(8),
  [0x46] = ak(9),
  [0x45] = ak(0),
  [0x4e] = ak(MINUS),
  [0x55] = ak(EQUALS),
  [0x5d] = ak(BACKSLASH),
  [0x66] = ak(BACKSPACE),

  [0x0d] = ak(TAB),
  [0x15] = ak(Q),
  [0x1d] = ak(W),
  [0x24] = ak(E),
  [0x2d] = ak(R),
  [0x2c] = ak(T),
  [0x35] = ak(Y),
  [0x3c] = ak(U),
  [0x43] = ak(I),
  [0x44] = ak(O),
  [0x4d] = ak(P),
  [0x54] = ak(LEFTBRACKET),
  [0x5b] = ak(RIGHTBRACKET),

  [0x58] = ak(CAPSLOCK),
  [0x1c] = ak(A),
  [0x1b] = ak(S),
  [0x23] = ak(D),
  [0x2b] = ak(F),
  [0x34] = ak(G),
  [0x33] = ak(H),
  [0x3b] = ak(J),
  [0x42] = ak(K),
  [0x4b] = ak(L),
  [0x4c] = ak(SEMICOLON),
  [0x52] = ak(APOSTROPHE),
  [0x5a] = ak(RETURN),

  [0x12] = ak(LSHIFT),
  [0x1a] = ak(Z),
  [0x22] = ak(X),
  [0x21] = ak(C),
  [0x2a] = ak(V),
  [0x32] = ak(B),
  [0x31] = ak(N),
  [0x3a] = ak(M),
  [0x41] = ak(COMMA),
  [0x49] = ak(PERIOD),
  [0x4a] = ak(SLASH),
  [0x59] = ak(RSHIFT),

  [0x14] = ak(LCTRL),
  [0x11] = ak(LALT),
  [0x29] = ak(SPACE)
};

const static uint8_t e0_lut[] = 
{
  [0x11] = ak(RALT),
  [0x14] = ak(RCTRL),
  [0x2f] = ak(APPLICATION),
  [0x70] = ak(INSERT),
  [0x6c] = ak(HOME),
  [0x7d] = ak(PAGEUP),
  [0x71] = ak(DELETE),
  [0x69] = ak(END),
  [0x7a] = ak(PAGEDOWN),
  [0x75] = ak(UP),
  [0x72] = ak(DOWN),
  [0x6b] = ak(LEFT),
  [0x74] = ak(RIGHT),
};

void __am_input_keybrd(AM_INPUT_KEYBRD_T *kbd) {
  volatile uint8_t *kbd_base = (volatile uint8_t*)0x10011000;
  uint32_t key_code = *kbd_base;
  uint8_t counter = 10;
  bool e0 = false;
  bool f0 = false;
  if(key_code == 0xE0)
  {
	e0 = true;
	while(!(key_code = *kbd_base) && counter) counter --;
  }
  counter = 10;
  if(key_code == 0xF0) 
  {
	f0 = true;
	while(!(key_code = *kbd_base) && counter) counter --;
  }
  if(e0 && key_code >= sizeof(e0_lut)/sizeof(e0_lut[0]))
  {
	kbd->keydown = 0;
	kbd->keycode = 0;
	return;
  }
  if(!e0 && key_code >= sizeof(lut)/sizeof(lut[0]))
  {
	kbd->keydown = 0;
	kbd->keycode = 0;
	return;
  }
  kbd->keydown = !f0;
  kbd->keycode = e0 ? e0_lut[key_code]: lut[key_code];
}
