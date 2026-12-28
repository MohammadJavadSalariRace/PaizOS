# PaizOS 0.5 — Autumn Desktop

[فارسی](README.fa.md) · [Changelog / تغییرات](CHANGELOG.md) · [Verification / آزمون](docs/VERIFICATION.md)

PaizOS is a small, freestanding 32-bit x86 desktop prototype. The bootable BIOS ISO opens an autumn-colored desktop with exactly two apps: **File Explorer** and **Task Manager**. Press **F3** or click the language control to switch the entire interface between English (LTR) and Persian (RTL).

- **File Explorer:** follow the folder path, open folders, see item counts and actual UTF-8 byte sizes, and page through localized plain-text previews. The built-in volume is intentionally read-only; it does not mount host disks or USB drives.
- **Task Manager:** displays the real enabled/inactive state and cumulative dispatch counts of four cooperative kernel workers, along with timer-based uptime and the bootloader’s upper-memory report when available. It does not show CPU percentages or manage independent processes.
- **Desktop:** translucent rounded panels, cached autumn wallpaper, keyboard and PS/2 mouse support. Only one app is in the foreground at a time; switching away keeps the explorer’s position during this boot.

## Boot the supplied ISO in QEMU

From the extracted `PaizOS/` directory, with QEMU installed:

```sh
qemu-system-i386 -machine pc,accel=tcg -m 64M -vga std -boot d \
  -cdrom artifacts/paizos.iso -serial stdio
```

Attach `artifacts/paizos.iso` as a virtual CD. The file `artifacts/paizos.bin` is the freestanding Multiboot2 **ELF**, not a raw disk image; do not attach it as a disk or use `qemu -kernel` for the supported graphics boot path. Do not write either file over a disk.

## Build from source on x86-64 Ubuntu 22.04

This is the toolchain route used for the supplied artifacts. Install the i386 **Rust target** libraries; the host compiler runs on amd64. No Cargo registry dependencies are required. The checked-in text assets allow a stock build without Pillow or network access once the tools are installed.

```sh
sudo dpkg --add-architecture i386
sudo apt-get update
sudo apt-get install -y --no-install-recommends \
  build-essential nasm rustc cargo libstd-rust-dev:i386 \
  grub-pc-bin xorriso qemu-system-x86
make -j2 iso           # build/paizos.iso and build/paizos.bin
make verify            # confirms Multiboot2, ELF32, and no undefined symbols
make run               # boot the new ISO in a QEMU window
make -j2 test          # ELF verification, Rust unit tests, headless QEMU smoke tests
```

Use `make clean` for a fresh build. The headless tests do not need a display, KVM, or root. If using a rustup-managed compiler instead of Ubuntu’s compiler and i386 library package, install its matching target with `rustup target add i686-unknown-linux-gnu`; do not mix the two toolchains. On a Windows host, the ISO runs directly in a VM; build inside an x86-64 Ubuntu VM or a suitable Ubuntu WSL2 environment.

## Boot in VMware Workstation or Player — local check required

1. Extract the ZIP to a local folder. Create a new VM and choose **I will install the operating system later**. Choose **Other → Other (32-bit)** when offered. Use one vCPU and **128 MB** RAM. A hard disk is not needed; if the wizard insists on one, an empty virtual disk suffices and PaizOS will not use it.
2. In **VM → Settings → Options → Advanced**, set **Firmware type: BIOS**, not UEFI. Leave Secure Boot off if shown. In **Hardware → Display**, use the default virtual display and disable **Accelerate 3D graphics** for this check.
3. In **VM → Settings → Hardware → CD/DVD**, select **Use ISO image file** and choose `artifacts/paizos.iso` (or `build/paizos.iso` after building). Turn on **Connect at power on**. Power on; if it does not see the ISO, enter the BIOS boot menu and select the CD-ROM ahead of the hard disk.
4. Click inside the VM for input focus. Use **F1**, **F2** and **F3** even if mouse integration is unavailable. Follow the [local verification checklist](docs/VERIFICATION.md) before assuming input and video are fully supported. Optionally add a virtual **Serial Port → Output to file** to collect the COM1 diagnostics.

QEMU boot was checked with both its `std` VGA and its `vmware` VGA emulation. VMware Workstation/Player itself, UEFI, and physical hardware were **not** tested. GRUB needs a direct-color 24-bit or 32-bit framebuffer of at least 800×600 reachable below 4 GiB; the UI prefers 800×600 and centers itself in a larger supported mode.

## Controls

| Input | Action |
| --- | --- |
| F1 / F2 | Open File Explorer / Task Manager |
| F3 | Switch English and Persian without leaving the current view |
| Home | Return to the desktop |
| Tab, then Enter | Select and launch an app on the desktop |
| Up / Down, Enter | Select a row and open it in File Explorer |
| Up / Down, Page Up / Page Down | Scroll by a line or page in a text preview; Page Up/Down also jumps by rows in a folder |
| Escape / Backspace | Return from preview or go to parent folder; close at the volume root or in Task Manager |
| Left click | Use app cards, dock, language control, window buttons, and file rows |

## Project layout

```text
PaizOS/
├── README.md / README.fa.md / CHANGELOG.md
├── LICENSE / THIRD-PARTY-NOTICES.md / Makefile
├── artifacts/                # Prebuilt ISO, ELF, checksums and GRUB notices
├── assets/
│   ├── fonts/                # Vazirmatn and SIL OFL
│   ├── ramdisk/              # Folder manifest + English/Persian source files
│   └── ui.json               # English/Persian UI strings
├── docs/                     # Verification, developer notes, QEMU evidence
├── generated/                # Linked text masks, VFS data and indexing tables
├── rust/                     # Dependency-free no_std worker scheduler
├── src/
│   ├── arch/x86/             # NASM entry, GDT/IDT, PIC/PIT, linker script
│   ├── drivers/              # Validated framebuffer and PS/2 input
│   ├── kernel/               # Boot data, event loop, diagnostics, panic handling
│   ├── fs/                   # Bounded read-only VFS
│   ├── include/              # C types and interfaces
│   ├── ui/                   # Cached wallpaper, glass compositor, desktop
│   └── apps/                 # Only File Explorer and Task Manager
├── tests/                    # Headless QMP smoke test
└── tools/                    # GRUB template and bilingual asset generator
```

See [developer notes](docs/DEVELOPMENT.md) for the boot model, keyboard support, glyph pipeline, and platform limits. PaizOS source is MIT licensed; the included font and GRUB boot code use separate licenses.
