ENTRY(_start)
PHDRS { text PT_LOAD; data PT_LOAD; bss PT_LOAD; rodata PT_LOAD; entry PT_LOAD;}

MEMORY {
  mrom : ORIGIN = 0x20000000, LENGTH = 4K
  sram : ORIGIN = 0x0f000000, LENGTH = 8K
  flash : ORIGIN = 0x30000000, LENGTH = 256M
  psram : ORIGIN = 0x80000000, LENGTH = 4M
}

SECTIONS {
  /* _pmem_start and _entry_offset are defined in LDFLAGS */
  . = _pmem_start + _entry_offset;
  entry : {
	*(entry)
  } > flash AT > flash : entry

  . = ORIGIN(sram);
  .text : {
	_text_start = .;
/*    *(entry)*/
    *(.text*)
	_text_end = .;
  } > sram AT > flash : text
  _text_load_start = LOADADDR(.text);
  _text_size = _text_end - _text_start;
  etext = .;
  _etext = .;
  .rodata : {
  _rodata_start = .;
  *(.rodata*)
  *(.srodata*)
  _rodata_end = .;
  } > sram AT > flash : rodata
  _rodata_load_start = LOADADDR(.rodata);
  _rodata_size = _rodata_end - _rodata_start;
  .data : {
	_data_start = .;
    *(.data*)
	*(.sdata)
	*(.sdata*)
	_data_end = .;
  } > sram AT > flash : data
  _data_load_start = LOADADDR(.data);
  _data_size = _data_end - _data_start;
  edata = .;
  _data = .;
  .bss : {
	_bss_start = .;
    *(.bss*)
    *(.sbss*)
    *(.scommon)
	*(COMMON)
	_bss_end = .;
  } > sram : bss
  _bss_size = _bss_end - _bss_start;
/*  . = ORIGIN(sram);*/
  end = .;
  _end = .;
  /*
  _heap_start = ALIGN(0x1000);
  . = _heap_start + 0x800;
  _heap_end = .;
  */
  _stack_top = ALIGN(0x1000);
  . = 0x0f001fff;
  _stack_pointer = ALIGN(0x1000);
  /*
  end = .;
  _end = .;
  _heap_start = ALIGN(0x1000);
  */
/*  . = _data_end;*/
  . = ORIGIN(psram);
  _heap_start = ALIGN(0x1000);
  . = 0x803fffff;
  _heap_end = .;
}
