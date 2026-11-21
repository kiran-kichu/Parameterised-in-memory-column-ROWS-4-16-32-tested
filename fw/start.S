# start.S - the first instructions the CPU runs after reset
.section .text.start
.global _start
_start:
    li   sp, 0x2000        # stack at the top of RAM
    call main              # run the C program
    li   t0, 0x10000004    # tell the testbench we are finished
    sw   zero, 0(t0)
1:  j    1b                # stay here forever
