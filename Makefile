NASM ?= nasm
CC = gcc
LD = ld
CARGO ?= cargo
PYTHON ?= python3
QEMU ?= qemu-system-i386
BUILD = build
RUST_TARGET = i686-unknown-linux-gnu
RUST_LIB = $(BUILD)/cargo/$(RUST_TARGET)/release/libpaizos_coop.a
CFLAGS := -std=c11 -m32 -march=i686 -mno-mmx -mno-sse -mno-sse2 -msoft-float \
          -Os -ffreestanding -fno-builtin -fno-pic -fno-pie -fno-stack-protector \
          -fno-unwind-tables -fno-asynchronous-unwind-tables -ffunction-sections -fdata-sections \
          -Wall -Wextra -Werror -I src/include -I generated -MMD -MP
LDFLAGS := -m elf_i386 -nostdlib --gc-sections --build-id=none -T src/arch/x86/linker.ld
CSRC := $(sort $(wildcard src/*/*.c src/arch/x86/*.c generated/assets.c))
COBJ := $(addprefix $(BUILD)/obj/,$(CSRC:.c=.o))
ASMOBJ := $(BUILD)/obj/boot.o $(BUILD)/obj/assets.o
GENERATED := generated/glyphs.bin generated/ramdisk.bin generated/text_ids.h generated/assets.c

.PHONY: all iso elf run test test-rust smoke clean regenerate check-assets panic-iso no-video-iso verify
all: iso
iso: $(BUILD)/paizos.iso
elf: $(BUILD)/paizos.bin
panic-iso: $(BUILD)/paizos-panic.iso
no-video-iso: $(BUILD)/paizos-no-video.iso

$(BUILD)/obj/%.o: %.c $(GENERATED) Makefile
	@mkdir -p $(@D)
	$(CC) $(CFLAGS) -c $< -o $@

$(BUILD)/obj/boot.o: src/arch/x86/boot.asm
	@mkdir -p $(@D)
	$(NASM) -f elf32 $< -o $@

$(BUILD)/obj/assets.o: src/arch/x86/assets.asm generated/glyphs.bin generated/ramdisk.bin
	@mkdir -p $(@D)
	$(NASM) -f elf32 $< -o $@

$(RUST_LIB): rust/Cargo.toml rust/Cargo.lock $(wildcard rust/src/*.rs) Makefile
	RUSTFLAGS='-C relocation-model=static -C default-linker-libraries=no -C target-feature=-sse,-sse2' \
	  $(CARGO) build --offline --locked --release --target $(RUST_TARGET) --manifest-path rust/Cargo.toml --target-dir $(BUILD)/cargo

$(BUILD)/paizos.bin: $(ASMOBJ) $(COBJ) $(RUST_LIB) src/arch/x86/linker.ld
	$(LD) $(LDFLAGS) -Map=$(BUILD)/paizos.map $(ASMOBJ) $(COBJ) $(RUST_LIB) -o $@
	grub-file --is-x86-multiboot2 $@

$(BUILD)/paizos.iso: BOOTARG =
$(BUILD)/paizos-panic.iso: BOOTARG = panic-test
$(BUILD)/paizos-no-video.iso: BOOTARG = no-video-test
$(BUILD)/paizos.iso $(BUILD)/paizos-panic.iso $(BUILD)/paizos-no-video.iso: $(BUILD)/paizos.bin tools/grub.cfg.in
	@mkdir -p $(BUILD)/iso/$(@F)/boot/grub
	cp $< $(BUILD)/iso/$(@F)/boot/paizos.bin
	sed 's/@BOOTARG@/$(BOOTARG)/' tools/grub.cfg.in > $(BUILD)/iso/$(@F)/boot/grub/grub.cfg
	grub-mkrescue -o $@ $(BUILD)/iso/$(@F)

run: $(BUILD)/paizos.iso
	$(QEMU) -machine pc -m 64M -vga std -boot d -cdrom $< -serial stdio

verify: $(BUILD)/paizos.bin
	grub-file --is-x86-multiboot2 $<
	@test -z "`nm -u $<`"
	readelf -hW -lW $<

test-rust:
	$(CARGO) test --offline --locked --manifest-path rust/Cargo.toml --target-dir $(BUILD)/cargo

smoke: iso panic-iso no-video-iso
	$(PYTHON) tests/qemu_smoke.py --qemu $(QEMU)

test: verify test-rust smoke

regenerate:
	$(PYTHON) tools/make_assets.py

check-assets:
	$(PYTHON) tools/make_assets.py --check

clean:
	rm -rf $(BUILD)

-include $(COBJ:.o=.d)
