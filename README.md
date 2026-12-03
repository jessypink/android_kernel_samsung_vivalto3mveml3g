# Samsung Galaxy Ace 4 Neo SM-G318H — Kernel17

Linux 3.10.89 for Android 8.1.0 / LineageOS 15.1 on Samsung SM-G318H (vivalto3mveml3g). Built by tg@spvcxzzzz.

## Project and tested device

Kernel17 has been compiled and booted on a real Samsung Galaxy Ace 4 Neo SM-G318H. Runtime inspection confirmed the camera17 kernel release. Testing covers this model only. Camera opening still fails with HAL error -22. Offline charging display corruption remains under investigation.

## Specifications and features

- ARM 32-bit, Spreadtrum SCX35 / SCX30G, SMP with two configured CPUs.
- Samsung CORE3_W configuration adapted for the G318H.
- IST3026C touchscreen and corrected backlight GPIO 234.
- K2HH kernel driver.
- BCM4343 Wi-Fi driver with SDIO polling enabled by default.
- Broadcom Bluetooth rfkill and low power support.
- Dedicated volume-down GPIO interrupt handling.
- Android binder, hwbinder and vndbinder devices, plus CLOCK_BOOTTIME timerfd support.
- Kernel17 camera changes include the SR352 power sequence and G318H sensor driver.

Wi-Fi, Bluetooth and input/display behavior also depend on the Android system libraries, firmware and configuration. This repository provides kernel sources. Presence of a driver does not establish full Android HAL functionality.

## Requirements

Use Ubuntu 22.04 on x86-64 Linux or WSL2. Clone and build on the Linux filesystem, such as ~/src, to preserve case-sensitive Netfilter filenames.

Install host tools:

```sh
sudo apt-get update
sudo apt-get install build-essential bc bison flex libssl-dev libelf-dev python3 git curl ca-certificates file
```

The verified compiler family is AOSP ARM EABI GCC 4.8. The original build scripts downloaded the toolchain at the android-cts-8.1_r4 tag. It is distributed separately with its own license files.

```sh
mkdir -p "$HOME/toolchains"
git clone --depth 1 --branch android-cts-8.1_r4 \
  https://android.googlesource.com/platform/prebuilts/gcc/linux-x86/arm/arm-eabi-4.8 \
  "$HOME/toolchains/arm-eabi-4.8"
export PATH="$HOME/toolchains/arm-eabi-4.8/bin:$PATH"
export LD_LIBRARY_PATH="$HOME/toolchains/arm-eabi-4.8/lib64:$HOME/toolchains/arm-eabi-4.8/lib:${LD_LIBRARY_PATH:-}"
arm-eabi-gcc --version
arm-eabi-ld --version
arm-eabi-as --version
arm-eabi-objcopy --version
```

The exact binutils versions and toolchain commit of the existing local installation still require recording from WSL. The build script logs the executable versions and compiler SHA-256 for each new build.

## Download and build

```sh
mkdir -p "$HOME/src"
cd "$HOME/src"
git clone https://github.com/jessypink/android_kernel_samsung_vivalto3mveml3g.git
cd android_kernel_samsung_vivalto3mveml3g
bash build.sh 4
```

These cloning instructions apply after the prepared tree has been published to that repository.

The optional argument specifies parallel jobs. Use 1 or 2 on hosts with limited RAM. Build requirements and paths are checked before compilation.

The successful original Kernel17 recipe used ARCH=arm, CROSS_COMPILE=arm-eabi-, HOSTCFLAGS='-O2 -Wall -fcommon', olddefconfig followed by make -j4 zImage. It seeded .config from the successful Kernel15 configuration and changed LOCALVERSION to -g318h-oreo-camera17. This tree preserves the resulting complete Kernel17 configuration as publication/kernel17.config.

The publication wrapper uses that exact saved configuration. It additionally generates cyanogen_core33g_defconfig in a separate audit directory and writes a comparison to defconfig-differences.txt. The stock defconfig alone does not capture the verified G318H settings. Its original content is preserved.

The wrapper sets a fixed build timestamp and version for future reproducibility. The historical binary used a different timestamp, so its SHA-256 is a reference rather than a required hash for future builds. The wrapper itself has not yet been executed through compilation in the publication directory.

## Output

Each invocation creates a unique /tmp/g318h-kernel17.* directory, containing out/, artifacts/, build.log and the config comparison. BUILD_ROOT may point to another existing Linux directory with adequate free space.

Artifacts include zImage, .config, System.map, ELF architecture information and SHA256SUMS. The full vmlinux is kept in out/.

The historical successful zImage SHA-256 is recorded in publication/KNOWN_BUILD.sha256. The verified original recipe builds a standalone zImage. The tested Android boot image additionally used a pre-existing SPRD DT table and ramdisk. Creating a replacement table from the included Core33G DTS files has not been validated on this handset. DTS/DTSI files remain included for development.

## Publication status

This tree is prepared from the Linux Kernel17 source copy. Original sources and original build outputs are preserved. Export performs source hashes, checks required files, compares Kernel17 camera payloads, and scans for selected secret patterns and oversized files. Automated scanning is limited and cannot establish the absence of every possible secret.

The original broad scripts/* and firmware/* ignore rules were replaced for publication. The previous ignore file and legacy build script are retained as reference text in publication/. Build outputs, the compiler, local build logs and source-preparation markers are excluded from Git.

## License

The kernel is distributed under GPL version 2 as specified in the original COPYING file, subject to individual file notices and the syscall exception described there. Original copyright headers and firmware license notices must be retained. Firmware components have individual terms. Their complete redistribution review is pending before public release.

## Credits

Linus Torvalds and Linux kernel contributors, Samsung Electronics, Spreadtrum contributors, CyanogenMod and LineageOS contributors, and authors named in the original sources and CREDITS file. The legacy build script credits Remilia Scarlet (remilia15). G318H reference driver files were obtained from NotNoelChannel/android_kernel_samsung_sc7727s-common at commit 115904c9d427e8806f08f04d00c71de03139b32e.

G318H port build attribution — tg@spvcxzzzz. Original authors retain credit for their contributions.
