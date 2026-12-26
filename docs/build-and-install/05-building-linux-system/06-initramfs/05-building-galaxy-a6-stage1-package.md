# 5. Building the galaxy-a6-stage1 Package

## 5.1. Prerequisites

Before building, make sure you have `makepkg` and the `BUILDDIR` and `PKGDEST` variables set (chapter 1 of the part on build environment setup), and that the current directory is the project's root directory. The package is of type `any`, so you **don't need** `CARCH=aarch64` or the cross-toolchain.

---

## 5.2. Building

```bash
cd packages/galaxy-a6-stage1
makepkg -f -d
cd ../..
```

The build takes a fraction of a second. Example, correct output:

```
galaxy-a6-linux@builder:~/galaxy-a6-linux$ cd packages/galaxy-a6-stage1
galaxy-a6-linux@builder:~/galaxy-a6-linux/packages/galaxy-a6-stage1$ makepkg -f -d
==> Making package: galaxy-a6-stage1 1.0.1-1 (Sat Dec 26 03:20:19 2026)
==> WARNING: Skipping dependency checks.
==> Retrieving sources...
==> Extracting sources...
==> Removing existing $pkgdir/ directory...
==> Entering fakeroot environment...
==> Starting package()...
==> Tidying install...
  -> Removing libtool files...
  -> Removing static library files...
  -> Purging unwanted files...
  -> Stripping unneeded symbols from binaries and libraries...
  -> Compressing man and info pages...
==> Checking for packaging issues...
==> Creating package "galaxy-a6-stage1"...
  -> Generating .PKGINFO file...
  -> Generating .BUILDINFO file...
  -> Generating .MTREE file...
  -> Compressing package...
==> Leaving fakeroot environment.
==> Finished making: galaxy-a6-stage1 1.0.1-1 (Sat Dec 26 03:20:20 2026)

galaxy-a6-linux@builder:~/galaxy-a6-linux/packages/galaxy-a6-stage1$ cd ../..

galaxy-a6-linux@builder:~/galaxy-a6-linux$
```

> 💡 **Important!** The `-d` option skips dependency checking (`galaxy-a6-busybox`, `galaxy-a6-e2fsprogs`) on the build computer, so you don't need to install them here, hence the `Skipping dependency checks` warning. The lines about `libtool`, `man` and symbols are `makepkg`'s standard cleanup, which has nothing to do for a package consisting of scripts.

---

## 5.3. Verifying the Package Contents

```bash
bsdtar -tvf out/pacman/galaxy-a6-stage1-*-any.pkg.tar.zst | grep -v "\.\(BUILDINFO\|MTREE\|PKGINFO\)"
pacman -Qip out/pacman/galaxy-a6-stage1-*-any.pkg.tar.zst
```

Example, correct output (the most important fields from `pacman -Qip` are shown):

```
galaxy-a6-linux@builder:~/galaxy-a6-linux$ bsdtar -tvf out/pacman/galaxy-a6-stage1-*-any.pkg.tar.zst | grep -v "\.\(BUILDINFO\|MTREE\|PKGINFO\)"
drwxr-xr-x  0 root   root        0 Dec 26 03:20 usr/
drwxr-xr-x  0 root   root        0 Dec 26 03:20 usr/lib/
drwxr-xr-x  0 root   root        0 Dec 26 03:20 usr/lib/galaxy-a6/
drwxr-xr-x  0 root   root        0 Dec 26 03:20 usr/lib/galaxy-a6/stage1/
drwxr-xr-x  0 root   root        0 Dec 26 03:20 usr/lib/galaxy-a6/stage1/root/
drwxr-xr-x  0 root   root        0 Dec 26 03:20 usr/lib/galaxy-a6/stage1/root/bin/
drwxr-xr-x  0 root   root        0 Dec 26 03:20 usr/lib/galaxy-a6/stage1/root/boot/
drwxr-xr-x  0 root   root        0 Dec 26 03:20 usr/lib/galaxy-a6/stage1/root/dev/
drwxr-xr-x  0 root   root        0 Dec 26 03:20 usr/lib/galaxy-a6/stage1/root/etc/
-rwxr-xr-x  0 root   root     3889 Dec 26 03:20 usr/lib/galaxy-a6/stage1/root/init
-rw-r--r--  0 root   root    24781 Dec 26 03:20 usr/lib/galaxy-a6/stage1/root/init_functions
drwxr-xr-x  0 root   root        0 Dec 26 03:20 usr/lib/galaxy-a6/stage1/root/lib/
drwxr-xr-x  0 root   root        0 Dec 26 03:20 usr/lib/galaxy-a6/stage1/root/proc/
drwxr-xr-x  0 root   root        0 Dec 26 03:20 usr/lib/galaxy-a6/stage1/root/run/
drwxr-xr-x  0 root   root        0 Dec 26 03:20 usr/lib/galaxy-a6/stage1/root/sbin/
-rw-r--r--  0 root   root     2208 Dec 26 03:20 usr/lib/galaxy-a6/stage1/root/stage1_config
drwxr-xr-x  0 root   root        0 Dec 26 03:20 usr/lib/galaxy-a6/stage1/root/sys/
drwxr-xr-x  0 root   root        0 Dec 26 03:20 usr/lib/galaxy-a6/stage1/root/sysroot/
drwxrwxrwt  0 root   root        0 Dec 26 03:20 usr/lib/galaxy-a6/stage1/root/tmp/

galaxy-a6-linux@builder:~/galaxy-a6-linux$ pacman -Qip out/pacman/galaxy-a6-stage1-*-any.pkg.tar.zst
Name            : galaxy-a6-stage1
Version         : 1.0.1-1
Description     : Stage 1 initramfs scripts and directory skeleton for the Samsung Galaxy A6 2018
Architecture    : any
Licenses        : MIT
Depends On      : galaxy-a6-busybox  galaxy-a6-e2fsprogs
[...]

galaxy-a6-linux@builder:~/galaxy-a6-linux$
```

Check three things in particular: `init` has `-rwxr-xr-x` (executable), `init_functions` and `stage1_config` have `-rw-r--r--`, and `tmp` has `drwxrwxrwt` (the sticky bit at the end).

---

## 5.4. The Combined Stage 1 Tree

The best test is to unpack all three Stage 1 packages into a single directory: this is how the boot image updater will combine them later. Note the `-p`, which preserves permissions (without it, the computer's umask would strip the sticky bit from `tmp`):

```bash
mkdir -p build/stage1-check
for p in out/pacman/galaxy-a6-{busybox,e2fsprogs,stage1}-*.pkg.tar.zst; do
	bsdtar -xpf "$p" -C build/stage1-check usr
done
tree -p --noreport build/stage1-check/usr/lib/galaxy-a6/stage1/root
```

Example, correct output:

```
galaxy-a6-linux@builder:~/galaxy-a6-linux$ tree -p --noreport build/stage1-check/usr/lib/galaxy-a6/stage1/root
build/stage1-check/usr/lib/galaxy-a6/stage1/root
|-- [drwxr-xr-x]  bin
|   `-- [-rwxr-xr-x]  busybox
|-- [drwxr-xr-x]  boot
|-- [drwxr-xr-x]  dev
|-- [drwxr-xr-x]  etc
|-- [-rwxr-xr-x]  init
|-- [-rw-r--r--]  init_functions
|-- [drwxr-xr-x]  lib
|-- [drwxr-xr-x]  proc
|-- [drwxr-xr-x]  run
|-- [drwxr-xr-x]  sbin
|   |-- [-rwxr-xr-x]  debugfs
|   |-- [-rwxr-xr-x]  dumpe2fs
|   |-- [-rwxr-xr-x]  e2fsck
|   |-- [-rwxr-xr-x]  mke2fs
|   `-- [-rwxr-xr-x]  tune2fs
|-- [-rw-r--r--]  stage1_config
|-- [drwxr-xr-x]  sys
|-- [drwxr-xr-x]  sysroot
`-- [drwxrwxrwt]  tmp

galaxy-a6-linux@builder:~/galaxy-a6-linux$
```

This is exactly the layout the kernel will see after unpacking the initramfs: BusyBox in `/bin`, the five e2fsprogs tools in `/sbin`, the scripts at the root, and empty mount points.

> 💡 **Important!** The `tree` command isn't installed by default on every distribution. If you don't have it, use `find build/stage1-check/usr/lib/galaxy-a6/stage1/root | sort` instead.

---

## 5.5. Changing the Scripts or Configuration and Rebuilding

After changing anything in `src/initramfs/`, build the package again with the command from section 5.2. If the new version is to go onto a device with `galaxy-a6-stage1` already installed, increase `pkgrel` in `PKGBUILD` (e.g. from `1` to `2`), because `pacman` only updates packages when the release number is higher.

---

**The Stage 1 part is complete. The `galaxy-a6-stage1` package is ready in `out/pacman/`.**
