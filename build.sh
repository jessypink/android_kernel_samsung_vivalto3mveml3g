#!/usr/bin/env bash
# Сборка: tg@spvcxzzzz
set -euo pipefail
repo=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
jobs=${1:-2}
[[ $jobs =~ ^[1-9][0-9]*$ ]] || { echo "Usage: bash build.sh [jobs]"; exit 2; }
export ARCH=arm
export CROSS_COMPILE=${CROSS_COMPILE:-arm-eabi-}
for tool in make gcc g++ bc perl python3 sha256sum file tar gzip; do
    command -v "$tool" >/dev/null || { echo "Missing dependency: $tool"; exit 3; }
done
for tool in gcc ld as objcopy readelf; do
    command -v "${CROSS_COMPILE}$tool" >/dev/null || { echo "Missing ARM tool: ${CROSS_COMPILE}$tool"; exit 3; }
done
"${CROSS_COMPILE}gcc" -dumpversion | grep -q '^4\.8' || { echo "This recipe requires the verified GCC 4.8 toolchain."; exit 4; }
run=$(mktemp -d "${BUILD_ROOT:-${TMPDIR:-/tmp}}/g318h-kernel17.XXXXXXXX")
mkdir "$run/out" "$run/artifacts" "$run/config-audit"
exec > >(tee "$run/build.log") 2>&1
echo "Build directory: $run"
trap 'rc=$?; echo "Build finished with exit $rc. Log: $run/build.log"' EXIT
export LC_ALL=C KBUILD_BUILD_USER='tg@spvcxzzzz' KBUILD_BUILD_HOST=G318H
export KBUILD_BUILD_TIMESTAMP=${KBUILD_BUILD_TIMESTAMP:-'Thu Dec 3 00:00:00 UTC 2026'}
export KBUILD_BUILD_VERSION=1
df -h "$run"
free -h
for tool in gcc ld as objcopy; do "${CROSS_COMPILE}$tool" --version | head -n 1; done
sha256sum "$(command -v "${CROSS_COMPILE}gcc")"
cd "$repo"
sha256sum -c publication/source.sha256
make O="$run/config-audit" HOSTCFLAGS='-O2 -Wall -fcommon' cyanogen_core33g_defconfig
cp publication/kernel17.config "$run/out/.config"
make O="$run/out" HOSTCFLAGS='-O2 -Wall -fcommon' olddefconfig
python3 publication/compare_config.py "$run/config-audit/.config" "$run/out/.config" > "$run/defconfig-differences.txt"
cmp publication/kernel17.config "$run/out/.config" || { echo "Kconfig changed the verified Kernel17 config. Review before continuing."; exit 5; }
printf 'int probe;\n' | "${CROSS_COMPILE}gcc" -x c -c -o "$run/compiler-probe.o" -
"${CROSS_COMPILE}readelf" -h "$run/compiler-probe.o"
make O="$run/out" HOSTCFLAGS='-O2 -Wall -fcommon' -j"$jobs" zImage
test -s "$run/out/arch/arm/boot/zImage"
"${CROSS_COMPILE}readelf" -h "$run/out/vmlinux" | tee "$run/artifacts/elf-header.txt"
grep -q 'Machine:.*ARM' "$run/artifacts/elf-header.txt"
cp "$run/out/arch/arm/boot/zImage" "$run/out/.config" "$run/out/System.map" "$run/artifacts/"
grep -aq 'sr352_poweron OK' "$run/out/vmlinux"
grep -aq 'SR352 N' "$run/out/vmlinux"
grep -q ' sci_volumedownkey_isr$' "$run/out/System.map"
file "$run/artifacts/zImage"
python3 - "$run/artifacts/zImage" <<'PY'
import pathlib, struct, sys
b = pathlib.Path(sys.argv[1]).read_bytes()
magic, start, end = struct.unpack_from('<III', b, 0x24)
assert magic == 0x016f2818 and end - start == len(b), 'Invalid ARM zImage header'
print('ARM zImage bytes', len(b))
PY
sha256sum -c publication/source.sha256
(cd "$run/artifacts"; find . -type f ! -name SHA256SUMS -print0 | sort -z | xargs -0 sha256sum > SHA256SUMS)
echo "Build successful. Artifacts: $run/artifacts"
