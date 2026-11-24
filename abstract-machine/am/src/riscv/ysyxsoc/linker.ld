ENTRY(_start)
PHDRS { 
  text PT_LOAD; 
  data PT_LOAD; 
  bss PT_LOAD; 
  entry PT_LOAD; 
  ssbl PT_LOAD;
}

MEMORY {
  mrom : ORIGIN = 0x20000000, LENGTH = 4K
  sram : ORIGIN = 0x0f000000, LENGTH = 8K
  flash : ORIGIN = 0x30000000, LENGTH = 256M
  psram : ORIGIN = 0x80000000, LENGTH = 4M
  sdram : ORIGIN = 0xa0000000, LENGTH = 32M
}

SECTIONS {
  /* _pmem_start and _entry_offset are defined in LDFLAGS */
  . = _pmem_start + _entry_offset;
  entry : {
	*(entry)
  } > flash AT > flash : entry

  . = ORIGIN(sdram);
  .text : {
	_text_start = .;
    *(.text*)
	. = ALIGN(0x1000);
	_text_end = .;
  } > flash AT > flash : text
  _text_load_start = LOADADDR(.text);
  _text_size = _text_end - _text_start;
  etext = .;
  _etext = .;
  .rodata : {
	_rodata_start = .;
	*(.rodata*)
	*(.srodata*)
	. = ALIGN(0x1000);
	_rodata_end = .;
  } > sdram AT > flash : data
  _rodata_load_start = LOADADDR(.rodata);
  _rodata_size = _rodata_end - _rodata_start;
  erodata = .;
  _erodata = .;

  /*
  .data.extra : {
	_data_extra_start = .;
	__fsymtab_start = .;
    KEEP(*(FSymTab))
    __fsymtab_end = .;
    . = ALIGN(8);
    __vsymtab_start = .;
    KEEP(*(VSymTab))
    __vsymtab_end = .;
    . = ALIGN(8);

    . = ALIGN(8);
    __rt_init_start = .;
    KEEP(*(SORT(.rti_fn*)))
    __rt_init_end = .;
    . = ALIGN(8);

    __rt_utest_tc_tab_start = .;
    KEEP(*(UtestTcTab))
    __rt_utest_tc_tab_end = .;

    . = ALIGN(8);
    __am_apps_data_start = .;
    *(__am_apps.data*)
    *(__am_apps.sdata*)
    __am_apps_data_end = .;
    . = ALIGN(8);
	_data_extra_end = .;
  } > psram AT > flash : data

  _data_extra_load_start = LOADADDR(.data.extra);
  _data_extra_size = _data_extra_end - _data_extra_start;
  */

  . = ALIGN(8);
  .data : {
	_data_start = .;
	/*section information for finsh shell*/
    __fsymtab_start = .;
    KEEP(*(FSymTab))
    __fsymtab_end = .;
    . = ALIGN(8);
    __vsymtab_start = .;
    KEEP(*(VSymTab))
    __vsymtab_end = .;
    . = ALIGN(8);

     /*section information for initial.*/
    . = ALIGN(8);
    __rt_init_start = .;
    KEEP(*(SORT(.rti_fn*)))
    __rt_init_end = .;
    . = ALIGN(8);

    __rt_utest_tc_tab_start = .;
    KEEP(*(UtestTcTab))
    __rt_utest_tc_tab_end = .;

    . = ALIGN(8);
    __am_apps_data_start = .;
    *(__am_apps.data*)
    *(__am_apps.sdata*)
    __am_apps_data_end = .;
    . = ALIGN(8);

    *(.data*)
	*(.sdata)
	*(.sdata*)
	. = ALIGN(0x1000);
	_data_end = .;
  } > sdram AT > flash : data
  _data_load_start = LOADADDR(.data);
  _data_size = _data_end - _data_start;
  edata = .;
  _data = .;

  /*
  . = ALIGN(8);
  .bss.extra (NOLOAD) : {
	_bss_extra_start = .;
    . = ALIGN(8);
    __am_apps_bss_start = .;
    *(__am_apps.bss*)
    *(__am_apps.sbss*)
    *(__am_apps.scommon*)
    __am_apps_bss_end = .;
    . = ALIGN(8);
	_bss_extra_end = .;
  } > psram : bss
  _bss_extra_load_start = LOADADDR(.bss.extra);
  _bss_extra_size = _bss_extra_end - _bss_extra_start;
  */

  . = ALIGN(8);
  .bss (NOLOAD): {
	_bss_start = .;

	. = ALIGN(8);
    __am_apps_bss_start = .;
    *(__am_apps.bss*)
    *(__am_apps.sbss*)
    *(__am_apps.scommon*)
    __am_apps_bss_end = .;
    . = ALIGN(8);

    *(.bss*)
    *(.sbss*)
    *(.scommon)
	*(COMMON)
	. = ALIGN(0x1000);
	_bss_end = .;
  } > sdram : bss
  _bss_size = _bss_end - _bss_start;
/*  . = ORIGIN(sram);*/
  end = .;
  _end = .;
  _heap_start = ALIGN(0x1000);
  . = 0x803fffff;
  _heap_end = .;

  . = ORIGIN(sram);
  ssbl : {
	_ssbl_start = .;
	*(ssbl)
	. = ALIGN(0x1000);
	_ssbl_end = .;
  } > sram AT > flash : ssbl
  _ssbl_size = _ssbl_end - _ssbl_start;
  _ssbl_load_start = LOADADDR(ssbl);

  _stack_top = ALIGN(0x1000);
  . = 0x0f001fff;
  _stack_pointer = ALIGN(0x1000);
}
