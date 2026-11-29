BUILD=build
ISO=$(BUILD)/nightos.iso

.PHONY: all clean check
all: $(ISO)

$(BUILD):
	mkdir -p $(BUILD)

$(BUILD)/boot.o: src/boot.asm | $(BUILD)
	nasm -f elf64 $< -o $@

$(BUILD)/kernel.o: src/kernel.c | $(BUILD)
	gcc -std=gnu11 -O2 -Wall -Wextra -ffreestanding -fno-stack-protector \
	    -fno-pic -fno-pie -m64 -mno-red-zone -mcmodel=kernel \
	    -fno-asynchronous-unwind-tables -fno-unwind-tables -c $< -o $@

$(BUILD)/nightos.elf: $(BUILD)/boot.o $(BUILD)/kernel.o linker.ld
	ld -m elf_x86_64 -nostdlib -z max-page-size=0x1000 \
	   -T linker.ld $(BUILD)/boot.o $(BUILD)/kernel.o -o $@

check: $(BUILD)/nightos.elf
	grub-file --is-x86-multiboot2 $<

$(ISO): $(BUILD)/nightos.elf boot/grub/grub.cfg
	mkdir -p $(BUILD)/iso/boot/grub
	cp $(BUILD)/nightos.elf $(BUILD)/iso/boot/nightos.elf
	cp boot/grub/grub.cfg $(BUILD)/iso/boot/grub/grub.cfg
	grub-mkrescue -o $@ $(BUILD)/iso

clean:
	rm -rf $(BUILD)
