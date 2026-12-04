# start.S - first code after reset (runs from flash at 0x0010_0000)
.section .text.start
.global _start
_start:
    li   sp, 0x1000          # stack at the top of the 4 KB SRAM

    la   a0, _data_load      # copy .data from flash to SRAM
    la   a1, _data_start
    la   a2, _data_end
1:  bge  a1, a2, 2f
    lw   a3, 0(a0)
    sw   a3, 0(a1)
    addi a0, a0, 4
    addi a1, a1, 4
    j    1b

2:  la   a1, _bss_start      # clear .bss to zero
    la   a2, _bss_end
3:  bge  a1, a2, 4f
    sw   zero, 0(a1)
    addi a1, a1, 4
    j    3b

4:  call main
5:  j    5b                  # stay here forever
