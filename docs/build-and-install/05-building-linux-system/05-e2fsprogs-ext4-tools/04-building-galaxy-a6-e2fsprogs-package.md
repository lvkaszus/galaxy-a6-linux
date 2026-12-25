# 4. Building the galaxy-a6-e2fsprogs Package

## 4.1. Prerequisites

Before building, make sure that:

- the e2fsprogs sources are fetched (chapter 2 of this part) and that the musl cross-toolchain is available in `toolchains/aarch64-linux-musl-cross` (chapter 3),
- you have `makepkg` and the `BUILDDIR` and `PKGDEST` variables set (chapter 1 of the part on build environment setup), and the current directory is the project's root directory,
- you have ARM64 emulation configured (chapter 2 of the same part), needed to run the built tools in section 4.4.

---

## 4.2. Building

```bash
cd packages/galaxy-a6-e2fsprogs
CARCH=aarch64 makepkg -f -d
cd ../..
```

`CARCH=aarch64` and `-d` are explained in section 1.6 of the part on environment setup. The build takes a dozen or so seconds. `./configure` and `make` print several hundred lines, so the middle part is omitted in the example below (`[...]`):

```
galaxy-a6-linux@builder:~/galaxy-a6-linux$ cd packages/galaxy-a6-e2fsprogs
galaxy-a6-linux@builder:~/galaxy-a6-linux/packages/galaxy-a6-e2fsprogs$ CARCH=aarch64 makepkg -f -d
==> Making package: galaxy-a6-e2fsprogs 1.47.4-1 (Sun Dec  6 20:32:24 2026)
==> WARNING: Skipping dependency checks.
==> Retrieving sources...
==> Extracting sources...
==> Starting prepare()...
==> Removing existing $pkgdir/ directory...
==> Starting build()...
checking for aarch64-linux-musl-gcc... aarch64-linux-musl-gcc
[...]
config.status: creating lib/config.h
config.status: executing po-directories commands
config.status: creating po/POTFILES
config.status: creating po/Makefile
[...]
make docs
make[1]: Entering directory '/home/galaxy-a6-linux/galaxy-a6-linux/build/pacman/galaxy-a6-e2fsprogs/src/e2fsprogs'
make[2]: Entering directory '/home/galaxy-a6-linux/galaxy-a6-linux/build/pacman/galaxy-a6-e2fsprogs/src/e2fsprogs/doc'
	MAKEINFO libext2fs.info
make[2]: Leaving directory '/home/galaxy-a6-linux/galaxy-a6-linux/build/pacman/galaxy-a6-e2fsprogs/src/e2fsprogs/doc'
make[1]: Leaving directory '/home/galaxy-a6-linux/galaxy-a6-linux/build/pacman/galaxy-a6-e2fsprogs/src/e2fsprogs'
==> Entering fakeroot environment...
==> Starting package()...
==> Tidying install...
  -> Removing libtool files...
  -> Removing static library files...
  -> Purging unwanted files...
  -> Compressing man and info pages...
==> Checking for packaging issues...
==> Creating package "galaxy-a6-e2fsprogs"...
  -> Generating .PKGINFO file...
  -> Generating .BUILDINFO file...
  -> Generating .MTREE file...
  -> Compressing package...
==> Leaving fakeroot environment.
==> Finished making: galaxy-a6-e2fsprogs 1.47.4-1 (Sun Dec  6 20:32:33 2026)

galaxy-a6-linux@builder:~/galaxy-a6-linux/packages/galaxy-a6-e2fsprogs$ cd ../..

galaxy-a6-linux@builder:~/galaxy-a6-linux$
```

> 💡 **Important!** The `MAKEINFO libext2fs.info` line only appears when `texinfo` is present on the computer. Without it, `./configure` prints `Makeinfo is missing. Info documentation will not be built.`, and the build finishes just as successfully (see section 1.2). The `Skipping dependency checks` warning is a result of the `-d` option and is expected here.

---

## 4.3. Verifying the Package Contents

```bash
bsdtar -tvf out/pacman/galaxy-a6-e2fsprogs-*-aarch64.pkg.tar.zst | grep -v "\.\(BUILDINFO\|MTREE\|PKGINFO\)"
```

Example, correct output:

```
galaxy-a6-linux@builder:~/galaxy-a6-linux$ bsdtar -tvf out/pacman/galaxy-a6-e2fsprogs-*-aarch64.pkg.tar.zst | grep -v "\.\(BUILDINFO\|MTREE\|PKGINFO\)"
drwxr-xr-x  0 root   root        0 Dec  6 20:32 usr/
drwxr-xr-x  0 root   root        0 Dec  6 20:32 usr/lib/
drwxr-xr-x  0 root   root        0 Dec  6 20:32 usr/lib/galaxy-a6/
drwxr-xr-x  0 root   root        0 Dec  6 20:32 usr/lib/galaxy-a6/stage1/
drwxr-xr-x  0 root   root        0 Dec  6 20:32 usr/lib/galaxy-a6/stage1/root/
drwxr-xr-x  0 root   root        0 Dec  6 20:32 usr/lib/galaxy-a6/stage1/root/sbin/
-rwxr-xr-x  0 root   root   619056 Dec  6 20:32 usr/lib/galaxy-a6/stage1/root/sbin/debugfs
-rwxr-xr-x  0 root   root   406056 Dec  6 20:32 usr/lib/galaxy-a6/stage1/root/sbin/dumpe2fs
-rwxr-xr-x  0 root   root   703440 Dec  6 20:32 usr/lib/galaxy-a6/stage1/root/sbin/e2fsck
-rwxr-xr-x  0 root   root   510032 Dec  6 20:32 usr/lib/galaxy-a6/stage1/root/sbin/mke2fs
-rwxr-xr-x  0 root   root   497160 Dec  6 20:32 usr/lib/galaxy-a6/stage1/root/sbin/tune2fs

galaxy-a6-linux@builder:~/galaxy-a6-linux$
```

There should be exactly five files with `-rwxr-xr-x` permissions and `root root` ownership. The sizes may differ slightly on your machine.

---

## 4.4. Verifying That the Tools Work

Extract the files from the package into a working directory and check their type and versions (requires the ARM64 emulation from chapter 2 of the environment setup part):

```bash
mkdir -p build/e2fsprogs-check
bsdtar -xf out/pacman/galaxy-a6-e2fsprogs-*-aarch64.pkg.tar.zst -C build/e2fsprogs-check usr
cd build/e2fsprogs-check/usr/lib/galaxy-a6/stage1/root/sbin
file *
./e2fsck -V
./mke2fs -V
cd ../../../../../../../..
```

Example, correct output:

```
galaxy-a6-linux@builder:~/galaxy-a6-linux$ cd build/e2fsprogs-check/usr/lib/galaxy-a6/stage1/root/sbin

galaxy-a6-linux@builder:~/galaxy-a6-linux/build/e2fsprogs-check/usr/lib/galaxy-a6/stage1/root/sbin$ file *
debugfs:  ELF 64-bit LSB pie executable, ARM aarch64, version 1 (SYSV), static-pie linked, stripped
dumpe2fs: ELF 64-bit LSB pie executable, ARM aarch64, version 1 (SYSV), static-pie linked, stripped
e2fsck:   ELF 64-bit LSB pie executable, ARM aarch64, version 1 (SYSV), static-pie linked, stripped
mke2fs:   ELF 64-bit LSB pie executable, ARM aarch64, version 1 (SYSV), static-pie linked, stripped
tune2fs:  ELF 64-bit LSB pie executable, ARM aarch64, version 1 (SYSV), static-pie linked, stripped

galaxy-a6-linux@builder:~/galaxy-a6-linux/build/e2fsprogs-check/usr/lib/galaxy-a6/stage1/root/sbin$ ./e2fsck -V
e2fsck 1.47.4 (6-Mar-2025)
	Using EXT2FS Library version 1.47.4, 6-Mar-2025

galaxy-a6-linux@builder:~/galaxy-a6-linux/build/e2fsprogs-check/usr/lib/galaxy-a6/stage1/root/sbin$ ./mke2fs -V
mke2fs 1.47.4 (6-Mar-2025)
	Using EXT2FS Library version 1.47.4

galaxy-a6-linux@builder:~/galaxy-a6-linux/build/e2fsprogs-check/usr/lib/galaxy-a6/stage1/root/sbin$ cd ../../../../../../../..

galaxy-a6-linux@builder:~/galaxy-a6-linux$
```

The correct result is `ARM aarch64`, `static-pie linked` and `stripped` for all five files, and version `1.47.4` in both tools.

---

## 4.5. Changing Flags and Rebuilding

After changing the `./configure` flags in `PKGBUILD`, build the package again with the command from section 4.2. `makepkg` always starts from a clean copy of the sources, so there's nothing to clean up. If the new package is to go onto a device with `galaxy-a6-e2fsprogs` already installed, increase `pkgrel` in `PKGBUILD` (e.g. from `1` to `2`), because `pacman` only updates packages when the release number is higher.

---

**The e2fsprogs part is complete. The `galaxy-a6-e2fsprogs` package is ready in `out/pacman/`.**
