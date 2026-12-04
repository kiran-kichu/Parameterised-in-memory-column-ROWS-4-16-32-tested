/* link.ld - program in SPI flash, data and stack in the 4 KB SRAM */
MEMORY {
  FLASH (rx)  : ORIGIN = 0x00100000, LENGTH = 1M
  RAM   (rwx) : ORIGIN = 0x00000000, LENGTH = 4K
}
SECTIONS {
  .text : { *(.text.start) *(.text*) *(.rodata*) *(.srodata*) } > FLASH
  _data_load = LOADADDR(.data);
  .data : { _data_start = .; *(.data*) *(.sdata*) _data_end = .; } > RAM AT > FLASH
  .bss  : { _bss_start  = .; *(.bss*) *(.sbss*) *(COMMON) _bss_end = .; } > RAM
}
