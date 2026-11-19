.section entry, "ax"
.globl _start
.type _start, @function


.macro load
  beq a0, a1, out\@
  beq a2, x0, out\@
loop\@:
  lw t0, 0(a0)
  sw t0, 0(a1)
  addi a0, a0, 4
  addi a1, a1, 4
  addi a2, a2, -4
  bne a2, x0, loop\@
out\@:
.endm

.macro clear
  beq a2, x0, out\@
loop\@:
  sw x0, 0(a1)
  addi a1, a1, 4
  addi a2, a2, -4
  bne a2, x0, loop\@
out\@:
.endm


_start:
  mv s0, zero
  la sp, _stack_pointer

  la a0, _ssbl_load_start
  la a1, _ssbl_start
  la a2, _ssbl_size
  load
  #jal ra, _ssbl
  call _ssbl

  call _trm_init

.size _start, . - _start


.section ssbl, "ax"
.globl _ssbl
.type _ssbl, @function

_ssbl:
  la a0, _data_load_start
  la a1, _data_start
  la a2, _data_size
  load

  la a0, _text_load_start
  la a1, _text_start
  la a2, _text_size
  load

  la a0, _rodata_load_start
  la a1, _rodata_start
  la a2, _rodata_size
  load

  la a1, _bss_start
  la a2, _bss_size
  clear

  ret

.size _ssbl, . - _ssbl
