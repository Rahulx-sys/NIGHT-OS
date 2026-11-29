# NIGHT-OS 0.1.0 — phone-buildable starter kernel

This is a tiny experimental x86_64 hobby OS starter. It includes:
- A freestanding C kernel (not Linux)
- NASM 32-bit Multiboot2 entry code that switches to long mode
- GRUB boot menu and ISO packaging
- A simple framebuffer desktop panel and keyboard-driven command prompt

It is intentionally a first milestone, not a production OS. It has no filesystem,
network stack, users, processes, memory manager, USB support, sound, or AI runtime yet.
The GUI is a fixed framebuffer desktop mock-up with a simple text command interface.
The bootloader is GRUB; the kernel itself is custom.

## Build on Android 16 (6 GB RAM)

1. Install Termux from the official project release:
   https://github.com/termux/termux-app/releases
2. Open Termux and run:
   ```sh
   pkg update && pkg upgrade -y
   pkg install proot-distro git
   termux-setup-storage
   proot-distro install debian
   proot-distro login debian
   ```
3. Inside Debian, install the build dependencies:
   ```sh
   apt update
   apt install -y build-essential gcc binutils nasm make grub-pc-bin grub-common xorriso mtools
   ```
4. Put this project folder somewhere accessible. If it is in Android shared storage:
   ```sh
   cp -r /sdcard/Download/NIGHT-OS ~/NIGHT-OS
   cd ~/NIGHT-OS
   ```
5. Build and verify the Multiboot2 ELF:
   ```sh
   make clean
   make
   make check
   ls -lh build/nightos.iso
   ```

The ISO should be far below 50 MB. The 50 MB figure is a maximum target, not a required size.
If `grub-mkrescue` reports missing xorriso or GRUB modules, check that the packages above
installed successfully.

## Testing

Best first test: use a PC/cloud x86_64 QEMU environment if available. On an Android ARM64
phone, x86_64 emulation can be very slow and some Android emulator builds do not support
the required 64-bit guest mode. Limbo/QEMU availability and options vary by release.

If using an Android QEMU frontend:
- Guest architecture: x86_64
- RAM: 512–1024 MiB
- CPU: 1 core initially
- Boot device: CD-ROM / ISO
- Select `build/nightos.iso`
- Enable a VGA/framebuffer display
- Attach a PS/2-compatible keyboard if the frontend supports it

If Limbo does not offer x86_64 guest architecture on your phone, do not assume the ISO is
broken. Use a browser-based x86_64 cloud VM or another QEMU frontend that explicitly
supports x86_64 emulation.

## Known limitations

- This starter targets GRUB Multiboot2 and a 32-bit GRUB-to-64-bit kernel handoff.
- Framebuffer support expects a 32-bit framebuffer tag.
- Keyboard input currently polls the legacy PS/2 controller; many phone virtual machines
  may not emulate this input device.
- No UEFI-only guarantee. Test the BIOS/GRUB boot path first.
- It has not been validated on physical hardware in this package.
- This is educational code; do not install it to a real device or overwrite storage.

## Commands in the kernel prompt

- `HELP`
- `ABOUT`
- `VERSION`
- `CLEAR`

The kernel accepts uppercase letters and digits from a PS/2 set-1 keyboard.


## Build without a PC or Termux: GitHub Actions from your phone

This repository includes `.github/workflows/build.yml`. You can build the ISO using
GitHub's cloud runner from the GitHub website on Android:

1. Sign in at https://github.com/ and create a new **public or private** repository
   named `NIGHT-OS` (do not add a README, license, or .gitignore).
2. On the repository page choose **Add file -> Upload files**.
3. Extract this ZIP on your phone first, then upload the *contents* of the
   `NIGHT-OS` folder, including the hidden `.github` folder. If the GitHub mobile
   page hides dot-folders, use the browser's **Desktop site** option.
4. Commit the uploaded files to the `main` branch.
5. Open the repository's **Actions** tab. Select **Build NIGHT-OS ISO**.
6. Tap **Run workflow**, choose `main`, and run it.
7. Wait for the workflow to finish with a green check. Open that run and scroll to
   **Artifacts**. Download `NIGHT-OS-ISO`; extract the downloaded artifact ZIP to
   get `nightos.iso`.
8. In Limbo, choose x86_64 (if available), CD-ROM as boot device, and select
   `nightos.iso`.

GitHub Actions availability and usage limits depend on your account/repository.
The workflow builds and checks the Multiboot2 ELF and packages an ISO; it does
not prove the ISO boots correctly in Limbo. If Limbo on your device does not offer
x86_64 guest emulation, this x86_64 ISO cannot be tested there.
