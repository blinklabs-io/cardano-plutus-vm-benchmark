#!/bin/sh
# Usage: check-elf-arch.sh <arch|host> <file>...
#
# Exits non-zero unless every file is a 64-bit little-endian ELF whose machine
# is <arch> (amd64, arm64, x86_64 or aarch64; "host" means `uname -m`). The
# Dockerfile runs it in each stage that compiles native code with $TARGETARCH,
# and the runners run it with "host" before they execute their binary.
# Exit status: 0 all match, 1 a file is for another architecture or not an
# ELF, 2 a file is missing or the arguments are wrong.
set -eu

if [ "$#" -lt 2 ]; then
    echo "usage: check-elf-arch.sh <arch|host> <file>..." >&2
    exit 2
fi
want=$1
shift
if [ "$want" = host ]; then
    want=$(uname -m)
fi
case "$want" in
    amd64 | x86_64) want=amd64 want_machine=62 ;;
    arm64 | aarch64) want=arm64 want_machine=183 ;;
    *)
        echo "check-elf-arch: unsupported architecture '${want}' (BuildKit sets TARGETARCH; build with docker buildx or DOCKER_BUILDKIT=1)" >&2
        exit 2
        ;;
esac

status=0
for file in "$@"; do
    if [ ! -f "$file" ]; then
        echo "check-elf-arch: ${file}: no such file" >&2
        exit 2
    fi
    # e_ident (16 bytes): magic, class, data; then e_type and e_machine.
    hdr=$(od -An -tu1 -N20 "$file" | tr -s ' \n' ' ')
    # shellcheck disable=SC2086  # split the od output into bytes
    set -- $hdr
    if [ "$#" -lt 20 ] || [ "$1" != 127 ] || [ "$2" != 69 ] || [ "$3" != 76 ] || [ "$4" != 70 ]; then
        echo "check-elf-arch: ${file}: not an ELF file" >&2
        status=1
        continue
    fi
    class=$5 data=$6 machine=$((${19} + ${20} * 256))
    if [ "$class" != 2 ] || [ "$data" != 1 ] || [ "$machine" != "$want_machine" ]; then
        echo "check-elf-arch: ${file}: ELF class ${class} (1=32-bit, 2=64-bit), machine ${machine}; expected a 64-bit ${want} binary (machine ${want_machine})" >&2
        status=1
    fi
done
exit "$status"
