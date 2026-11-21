CC      = riscv64-unknown-elf-gcc
OBJCOPY = riscv64-unknown-elf-objcopy
CFLAGS  = -march=rv32im_zicsr -mabi=ilp32 -O2 -nostdlib -ffreestanding

firmware.hex: start.S main.c link.ld
	$(CC) $(CFLAGS) -T link.ld start.S main.c -lgcc -o firmware.elf
	$(OBJCOPY) -O binary firmware.elf firmware.bin
	od -An -tx4 -w4 -v firmware.bin > firmware.hex

clean:
	rm -f firmware.elf firmware.bin firmware.hex
