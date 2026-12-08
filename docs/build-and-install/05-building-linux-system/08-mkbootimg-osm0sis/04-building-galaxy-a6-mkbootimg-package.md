# 4. Building the galaxy-a6-mkbootimg Package

## 4.1. Prerequisites

Before building, make sure that:

- the mkbootimg-osm0sis sources are fetched (chapter 2 of this part) and that the musl cross-toolchain is available in `toolchains/aarch64-linux-musl-cross` (chapter 3),
- you have `makepkg` and the `BUILDDIR` and `PKGDEST` variables set (chapter 1 of the part on build environment setup), and the current directory is the project's root directory,
- you have ARM64 emulation configured (chapter 2 of the same part), needed to run the tools in section 4.4.

---

## 4.2. Building

```bash
cd packages/galaxy-a6-mkbootimg
CARCH=aarch64 makepkg -f -d
cd ../..
```

`CARCH=aarch64` and `-d` are explained in section 1.6 of the part on environment setup. The build takes a few seconds. Example, correct output:

```
[galaxy-a6-linux@builder galaxy-a6-linux]$ cd packages/galaxy-a6-mkbootimg
[galaxy-a6-linux@builder galaxy-a6-mkbootimg]$ CARCH=aarch64 makepkg -f -d
==> Making package: galaxy-a6-mkbootimg 2022.11.09-1 (Sun Dec  6 20:57:53 2026)
==> WARNING: Skipping dependency checks.
==> Retrieving sources...
==> Extracting sources...
==> Starting prepare()...
==> Removing existing $pkgdir/ directory...
==> Starting build()...
make CFLAGS="-ffunction-sections -O3" LDFLAGS="-Wl,--gc-sections -s -static"
make[1]: Entering directory '/home/galaxy-a6-linux/galaxy-a6-linux/build/pacman/galaxy-a6-mkbootimg/src/mkbootimg'
aarch64-linux-musl-gcc -o mkbootimg.o -ffunction-sections -O3 -c mkbootimg.c -I. -Werror
make CFLAGS="-ffunction-sections -O3" -C libmincrypt
make[2]: Entering directory '/home/galaxy-a6-linux/galaxy-a6-linux/build/pacman/galaxy-a6-mkbootimg/src/mkbootimg/libmincrypt'
aarch64-linux-musl-gcc -o dsa_sig.o -ffunction-sections -O3 -c dsa_sig.c -I.. -Werror
aarch64-linux-musl-gcc -o p256.o -ffunction-sections -O3 -c p256.c -I.. -Werror
aarch64-linux-musl-gcc -o p256_ec.o -ffunction-sections -O3 -c p256_ec.c -I.. -Werror
aarch64-linux-musl-gcc -o p256_ecdsa.o -ffunction-sections -O3 -c p256_ecdsa.c -I.. -Werror
aarch64-linux-musl-gcc -o rsa.o -ffunction-sections -O3 -c rsa.c -I.. -Werror
aarch64-linux-musl-gcc -o sha.o -ffunction-sections -O3 -c sha.c -I.. -Werror
aarch64-linux-musl-gcc -o sha256.o -ffunction-sections -O3 -c sha256.c -I.. -Werror
aarch64-linux-musl-ar rc libmincrypt.a dsa_sig.o p256.o p256_ec.o p256_ecdsa.o rsa.o sha.o sha256.o
cp libmincrypt.a ..
make[2]: Leaving directory '/home/galaxy-a6-linux/galaxy-a6-linux/build/pacman/galaxy-a6-mkbootimg/src/mkbootimg/libmincrypt'
aarch64-linux-musl-gcc -o mkbootimg mkbootimg.o libmincrypt.a -L. -lmincrypt -Wl,--gc-sections -s -static
aarch64-linux-musl-gcc -o unpackbootimg.o -ffunction-sections -O3 -c unpackbootimg.c -I. -Werror
aarch64-linux-musl-gcc -o unpackbootimg unpackbootimg.o -Wl,--gc-sections -s -static
make[1]: Leaving directory '/home/galaxy-a6-linux/galaxy-a6-linux/build/pacman/galaxy-a6-mkbootimg/src/mkbootimg'
==> Entering fakeroot environment...
==> Starting package()...
==> Tidying install...
  -> Removing libtool files...
  -> Removing static library files...
  -> Purging unwanted files...
  -> Compressing man and info pages...
==> Checking for packaging issues...
==> Creating package "galaxy-a6-mkbootimg"...
  -> Generating .PKGINFO file...
  -> Generating .BUILDINFO file...
  -> Generating .MTREE file...
  -> Compressing package...
==> Leaving fakeroot environment.
==> Finished making: galaxy-a6-mkbootimg 2022.11.09-1 (Sun Dec  6 20:57:55 2026)

[galaxy-a6-linux@builder galaxy-a6-mkbootimg]$ cd ../..

[galaxy-a6-linux@builder galaxy-a6-linux]$
```

Note that `libmincrypt.a` is built first (see section [1.2. Overview of Individual Dependencies](01-mkbootimg-osm0sis-build-dependencies.md#12-overview-of-individual-dependencies)), and only then is `mkbootimg` linked against it, and that every compilation command has `-Werror`. There **should be** no compiler warnings in the output.

---

## 4.3. Verifying the Package Contents

```bash
bsdtar -tvf out/pacman/galaxy-a6-mkbootimg-2022.11.09-1-aarch64.pkg.tar.zst | grep -v "\.\(BUILDINFO\|MTREE\|PKGINFO\)"
pacman -Qip out/pacman/galaxy-a6-mkbootimg-2022.11.09-1-aarch64.pkg.tar.zst
```

Example, correct output (the most important fields from `pacman -Qip` are shown):

```
[galaxy-a6-linux@builder galaxy-a6-linux]$ bsdtar -tvf out/pacman/galaxy-a6-mkbootimg-2022.11.09-1-aarch64.pkg.tar.zst | grep -v "\.\(BUILDINFO\|MTREE\|PKGINFO\)"
drwxr-xr-x  0 root   root        0 Dec  6 20:57 usr/
drwxr-xr-x  0 root   root        0 Dec  6 20:57 usr/lib/
drwxr-xr-x  0 root   root        0 Dec  6 20:57 usr/lib/galaxy-a6/
drwxr-xr-x  0 root   root        0 Dec  6 20:57 usr/lib/galaxy-a6/bin/
-rwxr-xr-x  0 root   root    71744 Dec  6 20:57 usr/lib/galaxy-a6/bin/mkbootimg
-rwxr-xr-x  0 root   root    51272 Dec  6 20:57 usr/lib/galaxy-a6/bin/unpackbootimg

[galaxy-a6-linux@builder galaxy-a6-linux]$ pacman -Qip out/pacman/galaxy-a6-mkbootimg-2022.11.09-1-aarch64.pkg.tar.zst
Name            : galaxy-a6-mkbootimg
Version         : 2022.11.09-1
Description     : mkbootimg and unpackbootimg (osm0sis) for assembling the boot image of the Samsung Galaxy A6 2018
Architecture    : aarch64
Licenses        : Apache-2.0  BSD-3-Clause
[...]

[galaxy-a6-linux@builder galaxy-a6-linux]$
```

There should be two files with `-rwxr-xr-x` permissions and `root root` ownership. The sizes may differ slightly on your machine.

---

## 4.4. Verifying That the Tools Work

Extract the tools from the package and check their type and whether they run:

```bash
mkdir -p build/mkbootimg-check
bsdtar -xpf out/pacman/galaxy-a6-mkbootimg-2022.11.09-1-aarch64.pkg.tar.zst -C build/mkbootimg-check usr
file build/mkbootimg-check/usr/lib/galaxy-a6/bin/*
build/mkbootimg-check/usr/lib/galaxy-a6/bin/mkbootimg 2>&1 | head -5
build/mkbootimg-check/usr/lib/galaxy-a6/bin/unpackbootimg 2>&1 | head -4
```

Example, correct output:

```
[galaxy-a6-linux@builder galaxy-a6-linux]$ file build/mkbootimg-check/usr/lib/galaxy-a6/bin/*
build/mkbootimg-check/usr/lib/galaxy-a6/bin/mkbootimg:     ELF 64-bit LSB pie executable, ARM aarch64, version 1 (SYSV), static-pie linked, stripped
build/mkbootimg-check/usr/lib/galaxy-a6/bin/unpackbootimg: ELF 64-bit LSB pie executable, ARM aarch64, version 1 (SYSV), static-pie linked, stripped

[galaxy-a6-linux@builder galaxy-a6-linux]$ build/mkbootimg-check/usr/lib/galaxy-a6/bin/mkbootimg 2>&1 | head -5
error: no output filename specified
usage: mkbootimg
	[ --kernel <filename> ]
	[ --ramdisk <filename> | --vendor_ramdisk <filename> ]
	[ --second <filename> ]

[galaxy-a6-linux@builder galaxy-a6-linux]$ build/mkbootimg-check/usr/lib/galaxy-a6/bin/unpackbootimg 2>&1 | head -4
usage: unpackbootimg
	-i|--input <filename>
	[ -o|--output <directory> ]
	[ -p|--pagesize <size-in-hexadecimal> ]

[galaxy-a6-linux@builder galaxy-a6-linux]$
```

The correct result is `ARM aarch64`, `static-pie linked` and `stripped` for both files, along with usage messages (that's proof they run as ARM64 binaries through the emulator).

> 💡 **Important!** We'll run the full test of both tools, assembling an image from the kernel, ramdisk and DTB, and breaking it back down with `unpackbootimg`, in chapter [9. Boot Image](../09-boot-image/01-boot-image-components.md), once you have all the components.

---

## 4.5. Rebuilding

After changing `PKGBUILD` (e.g. the flags from section 3.3), build the package again with the command from section 4.2, and increase `pkgrel` if the new version is to go onto a device with `galaxy-a6-mkbootimg` already installed (`pacman` only updates packages when the release number is higher).

---

**The mkbootimg-osm0sis part is complete. The `galaxy-a6-mkbootimg` package is ready in `out/pacman/`.**
