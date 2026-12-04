CC      = riscv64-unknown-elf-gcc
OBJCOPY = riscv64-unknown-elf-objcopy
CFLAGS  = -march=rv32imc_zicsr -mabi=ilp32 -Os -nostdlib -ffreestanding

firmware.hex: start.S main.c link.ld
	$(CC) $(CFLAGS) -T link.ld start.S main.c -lgcc -o firmware.elf
	$(OBJCOPY) -O verilog firmware.elf firmware.hex
	riscv64-unknown-elf-size firmware.elf

clean:
	rm -f firmware.elf firmware.hex
