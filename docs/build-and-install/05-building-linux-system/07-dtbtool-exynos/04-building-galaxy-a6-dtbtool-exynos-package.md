# 4. Building the galaxy-a6-dtbtool-exynos Package

## 4.1. Prerequisites

Before building, make sure that:

- the tool's sources are fetched (chapter 2 of this part), and so are the kernel sources (`external/kernel`), since that's where `libfdt` comes from,
- the musl cross-toolchain is available in `toolchains/aarch64-linux-musl-cross` (chapter 3),
- you have `makepkg` and the `BUILDDIR` and `PKGDEST` variables set (chapter 1 of the part on build environment setup), and the current directory is the project's root directory,
- you have ARM64 emulation configured (chapter 2 of the same part), needed to run the tool in section 4.4.

---

## 4.2. Building

```bash
cd packages/galaxy-a6-dtbtool-exynos
CARCH=aarch64 makepkg -f -d
cd ../..
```

`CARCH=aarch64` and `-d` are explained in section 1.6 of the part on environment setup. Compilation takes a few seconds and prints nothing besides `makepkg`'s own messages. Example, correct output:

```
galaxy-a6-linux@builder:~/galaxy-a6-linux$ cd packages/galaxy-a6-dtbtool-exynos
galaxy-a6-linux@builder:~/galaxy-a6-linux/packages/galaxy-a6-dtbtool-exynos$ CARCH=aarch64 makepkg -f -d
==> Making package: galaxy-a6-dtbtool-exynos 1.1.0-1 (Sun Dec  6 20:50:12 2026)
==> WARNING: Skipping dependency checks.
==> Retrieving sources...
==> Extracting sources...
==> Starting prepare()...
==> Removing existing $pkgdir/ directory...
==> Starting build()...
==> Entering fakeroot environment...
==> Starting package()...
==> Tidying install...
  -> Removing libtool files...
  -> Removing static library files...
  -> Purging unwanted files...
  -> Compressing man and info pages...
==> Checking for packaging issues...
==> Creating package "galaxy-a6-dtbtool-exynos"...
  -> Generating .PKGINFO file...
  -> Generating .BUILDINFO file...
  -> Generating .MTREE file...
  -> Compressing package...
==> Leaving fakeroot environment.
==> Finished making: galaxy-a6-dtbtool-exynos 1.1.0-1 (Sun Dec  6 20:50:14 2026)

galaxy-a6-linux@builder:~/galaxy-a6-linux/packages/galaxy-a6-dtbtool-exynos$ cd ../..

galaxy-a6-linux@builder:~/galaxy-a6-linux$
```

---

## 4.3. Verifying the Package Contents

```bash
bsdtar -tvf out/pacman/galaxy-a6-dtbtool-exynos-*-aarch64.pkg.tar.zst | grep -v "\.\(BUILDINFO\|MTREE\|PKGINFO\)"
pacman -Qip out/pacman/galaxy-a6-dtbtool-exynos-*-aarch64.pkg.tar.zst
```

Example, correct output (the most important fields from `pacman -Qip` are shown):

```
galaxy-a6-linux@builder:~/galaxy-a6-linux$ bsdtar -tvf out/pacman/galaxy-a6-dtbtool-exynos-*-aarch64.pkg.tar.zst | grep -v "\.\(BUILDINFO\|MTREE\|PKGINFO\)"
drwxr-xr-x  0 root   root        0 Dec  6 20:50 usr/
drwxr-xr-x  0 root   root        0 Dec  6 20:50 usr/lib/
drwxr-xr-x  0 root   root        0 Dec  6 20:50 usr/lib/galaxy-a6/
drwxr-xr-x  0 root   root        0 Dec  6 20:50 usr/lib/galaxy-a6/bin/
-rwxr-xr-x  0 root   root    63560 Dec  6 20:50 usr/lib/galaxy-a6/bin/dtbtool-exynos

galaxy-a6-linux@builder:~/galaxy-a6-linux$ pacman -Qip out/pacman/galaxy-a6-dtbtool-exynos-*-aarch64.pkg.tar.zst
Name            : galaxy-a6-dtbtool-exynos
Version         : 1.1.0-1
Description     : dtbtool-exynos, merges the device tree blobs into the dtbh.img of the Samsung Galaxy A6 2018 boot image
Architecture    : aarch64
Licenses        : BSD-3-Clause  BSD-2-Clause
[...]

galaxy-a6-linux@builder:~/galaxy-a6-linux$
```

There should be one file with `-rwxr-xr-x` permissions, `root root` ownership, and a size of around 63 KB.

---

## 4.4. Verifying That the Tool Works

Extract the tool from the package and check its type:

```bash
mkdir -p build/dtbtool-check
bsdtar -xpf out/pacman/galaxy-a6-dtbtool-exynos-*-aarch64.pkg.tar.zst -C build/dtbtool-check usr
file build/dtbtool-check/usr/lib/galaxy-a6/bin/dtbtool-exynos
build/dtbtool-check/usr/lib/galaxy-a6/bin/dtbtool-exynos
```

Run without arguments, the tool prints a usage message. Example, correct output:

```
galaxy-a6-linux@builder:~/galaxy-a6-linux$ file build/dtbtool-check/usr/lib/galaxy-a6/bin/dtbtool-exynos
build/dtbtool-check/usr/lib/galaxy-a6/bin/dtbtool-exynos: ELF 64-bit LSB pie executable, ARM aarch64, version 1 (SYSV), static-pie linked, stripped

galaxy-a6-linux@builder:~/galaxy-a6-linux$ build/dtbtool-check/usr/lib/galaxy-a6/bin/dtbtool-exynos
error: no output filename specified
usage: dtbtool
      -o|--output <filename>
      [ -s|--pagesize <pagesize> ]
      [ --platform <hex platform code> ]
      [ --subtype <hex subtype code> ]
      [ -d|--dtb <dtb path> ]...
      [ <dtb file> ]...

galaxy-a6-linux@builder:~/galaxy-a6-linux$
```

The correct result is `ARM aarch64`, `static-pie linked` and `stripped`. The usage message confirms that the tool actually runs as an ARM64 binary (through the emulator).

---

## 4.5. [OPTIONAL] Testing on a Real DTB File

If you've already built the kernel package (chapter 2), you can test the tool on a real Device Tree file for the phone. Substitute your own path to the package, and read the kernel version number used in the path inside the package from `bsdtar -tf` (`usr/lib/modules/<version>/dtb/exynos/exynos7870-a6lte.dtb`):

```bash
mkdir -p build/dtbtool-check/dtb
bsdtar -xOf out/pacman/galaxy-a6-<version>-aarch64.pkg.tar.zst usr/lib/modules/<version>/dtb/exynos/exynos7870-a6lte.dtb > build/dtbtool-check/dtb/exynos7870-a6lte.dtb
build/dtbtool-check/usr/lib/galaxy-a6/bin/dtbtool-exynos -o build/dtbtool-check/dtbh.img -s 2048 -d build/dtbtool-check/dtb/
ls -l build/dtbtool-check/dtbh.img
head -c 8 build/dtbtool-check/dtbh.img | od -c
```

The `-s 2048` flag is the page size of the boot image. The image updater invokes the tool in exactly the same way. Example, correct output:

```
galaxy-a6-linux@builder:~/galaxy-a6-linux$ build/dtbtool-check/usr/lib/galaxy-a6/bin/dtbtool-exynos -o build/dtbtool-check/dtbh.img -s 2048 -d build/dtbtool-check/dtb/
List of files:
############################################. : skipped
.. : skipped
exynos7870-a6lte.dtb
End list of files
#######################################
=> Found compatible entry: samsung,a6lte
    (chip: 7870, hw_rev: 0, hw_rev_end: 255)

galaxy-a6-linux@builder:~/galaxy-a6-linux$ ls -l build/dtbtool-check/dtbh.img
-rw-r--r-- 1 galaxy-a6-linux galaxy-a6-linux 38912 Dec  6 20:50 build/dtbtool-check/dtbh.img

galaxy-a6-linux@builder:~/galaxy-a6-linux$ head -c 8 build/dtbtool-check/dtbh.img | od -c
0000000   D   T   B   H 002  \0  \0  \0
0000010

galaxy-a6-linux@builder:~/galaxy-a6-linux$
```

The correct result is a `samsung,a6lte` entry and a file starting with the string `DTBH`. The `skipped` lines refer to the directory's `.` and `..` entries, not to your file.

---

## 4.6. Rebuilding

After changing `PKGBUILD`, build the package again with the command from section 4.2, and increase `pkgrel` if the new version is to go onto a device with `galaxy-a6-dtbtool-exynos` already installed (`pacman` only updates packages when the release number is higher).

---

**The dtbtool-exynos part is complete. The `galaxy-a6-dtbtool-exynos` package is ready in `out/pacman/`.**
