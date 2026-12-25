# 5. The galaxy-a6 Kernel Package

## 5.1. Introduction

In chapter 4 you built a `pacman` package named **`galaxy-a6`**. It contains the kernel, its modules, and the Device Tree files, laid out the way `mkinitcpio` and the boot image updater expect. This chapter shows exactly what's in the package, how to check it, and what happens once it's installed.

The recipe for the package is the `scripts/package/PKGBUILD` file from the kernel source tree, run by `make pacman-pkg`. **It is not part of the project's own files** (`packages/`), and you don't edit it: you only control it through the variables in the command from section 4.4.

---

## 5.2. Package Contents

Everything the package provides lives in the `/usr/lib/modules/<version>/` directory, where `<version>` is the kernel version (here `7.2.15-exynos7870`):

| Path in the package                                   | What is it?                                                                                                                                                                                  |
| -----------------------------------------------------| ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| `vmlinuz`                                            | The kernel as a **raw** ARM64 `Image`. The name `vmlinuz` is just a convention here (read by `mkinitcpio` and systemd), and the file is **not compressed**. The updater builds the boot image from it. |
| `pkgbase`                                            | A file containing the name `galaxy-a6`. `mkinitcpio` uses it to name the kernel and the initramfs images in `/boot`.                                                                        |
| `kernel/`                                            | The kernel modules (`.ko` files), stripped of debug symbols.                                                                                                                                 |
| `modules.builtin`, `modules.builtin.modinfo`, `modules.order` | Lists of built-in modules and the loading order, needed by the `depmod` and `modprobe` tools.                                                                                     |
| `dtb/exynos/*.dtb`                                   | Compiled Device Tree files for Exynos chips, including this phone's **`exynos7870-a6lte.dtb`**, which the updater merges into the `DTBH` image.                                            |

The package **does not contain** a `modules.dep` file (the dependencies between modules). This isn't a bug: the kernel's `PKGBUILD` doesn't run `depmod`; the file is created after installation by a `pacman` hook from the `kmod` package (on Arch Linux ARM this is `60-depmod.hook`).

---

## 5.3. Verifying the Contents

The package is located in `out/pacman/`. The commands below use a wildcard instead of the version number. Start with the metadata:

```bash
pacman -Qip out/pacman/galaxy-a6-[0-9]*-aarch64.pkg.tar.zst
```

> 💡 **Important!** On Debian, Ubuntu and Fedora this command normally fails with `failed to initialize alpm library (could not open database)`, because `/var/lib/pacman` doesn't exist there. A one-time fix:
>
> ```bash
> sudo install -d -o "$USER" /var/lib/pacman
> ```
>
> Alternatively, read the same metadata directly from the package without going through `pacman` at all:
>
> ```bash
> bsdtar -xOf out/pacman/galaxy-a6-[0-9]*-aarch64.pkg.tar.zst .PKGINFO
> ```

Example, correct output (the most important fields are shown, the version number will differ on your system):

```
galaxy-a6-linux@builder:~/galaxy-a6-linux$ pacman -Qip out/pacman/galaxy-a6-[0-9]*-aarch64.pkg.tar.zst
Name            : galaxy-a6
Version         : 7.2.15_exynos7870-2
Description     : The Upstream Linux kernel and modules
Architecture    : aarch64
URL             : https://www.kernel.org/
Licenses        : GPL-2.0-only
[...]
Compressed Size : 16.28 MiB
Installed Size  : 50.05 MiB
[...]

galaxy-a6-linux@builder:~/galaxy-a6-linux$
```

The name is `galaxy-a6` (set by `PACMAN_PKGBASE`), and the architecture is `aarch64`. The version `7.2.15_exynos7870-2` is made up of the kernel version (`7.2.15`), the `-exynos7870` suffix from the kernel configuration, and the release number (`-2`, section 4.4). `Depends On` is empty, because the kernel's `PKGBUILD` doesn't declare any dependencies.

Now the contents (modules, DTB files and package metadata have been omitted from the listing):

```bash
bsdtar -tvf out/pacman/galaxy-a6-[0-9]*-aarch64.pkg.tar.zst | grep -v "/kernel/\|/dtb/\|\.\(BUILDINFO\|MTREE\|PKGINFO\)"
bsdtar -tf out/pacman/galaxy-a6-[0-9]*-aarch64.pkg.tar.zst | grep -c '\.ko$'
bsdtar -tf out/pacman/galaxy-a6-[0-9]*-aarch64.pkg.tar.zst | grep -c '\.dtb$'
bsdtar -tvf out/pacman/galaxy-a6-[0-9]*-aarch64.pkg.tar.zst | grep a6lte
```

```
galaxy-a6-linux@builder:~/galaxy-a6-linux$ bsdtar -tvf out/pacman/galaxy-a6-[0-9]*-aarch64.pkg.tar.zst | grep -v "/kernel/\|/dtb/\|\.\(BUILDINFO\|MTREE\|PKGINFO\)"
drwxr-xr-x  0 root   root        0 Dec  6 20:02 usr/
drwxr-xr-x  0 root   root        0 Dec  6 20:02 usr/lib/
drwxr-xr-x  0 root   root        0 Dec  6 20:02 usr/lib/modules/
drwxr-xr-x  0 root   root        0 Dec  6 20:02 usr/lib/modules/7.2.15-exynos7870/
-rw-r--r--  0 root   root     9309 Dec  6 20:02 usr/lib/modules/7.2.15-exynos7870/modules.builtin
-rw-r--r--  0 root   root   123378 Dec  6 20:02 usr/lib/modules/7.2.15-exynos7870/modules.builtin.modinfo
-rw-r--r--  0 root   root     7781 Dec  6 20:02 usr/lib/modules/7.2.15-exynos7870/modules.order
-rw-r--r--  0 root   root       10 Dec  6 20:02 usr/lib/modules/7.2.15-exynos7870/pkgbase
-rw-r--r--  0 root   root 22902792 Dec  6 20:02 usr/lib/modules/7.2.15-exynos7870/vmlinuz

galaxy-a6-linux@builder:~/galaxy-a6-linux$ bsdtar -tf out/pacman/galaxy-a6-[0-9]*-aarch64.pkg.tar.zst | grep -c '\.ko$'
229

galaxy-a6-linux@builder:~/galaxy-a6-linux$ bsdtar -tf out/pacman/galaxy-a6-[0-9]*-aarch64.pkg.tar.zst | grep -c '\.dtb$'
22

galaxy-a6-linux@builder:~/galaxy-a6-linux$ bsdtar -tvf out/pacman/galaxy-a6-[0-9]*-aarch64.pkg.tar.zst | grep a6lte
-rw-r--r--  0 root   root    36376 Dec  6 20:02 usr/lib/modules/7.2.15-exynos7870/dtb/exynos/exynos7870-a6lte.dtb

galaxy-a6-linux@builder:~/galaxy-a6-linux$
```

The numbers of modules and DTB files depend on the configuration and kernel version, so they may differ for you. The `exynos7870-a6lte.dtb` file **must** be present, and `vmlinuz` must be around 20-25 MB in size (stripped, uncompressed `Image`).

The most important verification: whether `vmlinuz` is a **raw** image, not a compressed one. Extract it from the package and check its type:

```bash
mkdir -p build/kernel-check
bsdtar -xpf out/pacman/galaxy-a6-[0-9]*-aarch64.pkg.tar.zst -C build/kernel-check usr/lib/modules
file build/kernel-check/usr/lib/modules/*/vmlinuz
cat build/kernel-check/usr/lib/modules/*/pkgbase
```

```
galaxy-a6-linux@builder:~/galaxy-a6-linux$ file build/kernel-check/usr/lib/modules/7.2.15-exynos7870/vmlinuz
build/kernel-check/usr/lib/modules/7.2.15-exynos7870/vmlinuz: Linux kernel ARM64 boot executable Image, little-endian, 4K pages

galaxy-a6-linux@builder:~/galaxy-a6-linux$ cat build/kernel-check/usr/lib/modules/7.2.15-exynos7870/pkgbase
galaxy-a6

galaxy-a6-linux@builder:~/galaxy-a6-linux$
```

The correct result is `Linux kernel ARM64 boot executable Image`. If `file` returns `gzip compressed data`, you omitted `KBUILD_IMAGE=arch/arm64/boot/Image` in the command from section 4.4: build the package again with that flag, since a boot image with a compressed kernel will not boot.

---

## 5.4. What Happens After the Package Is Installed

We install the package into the rootfs (the rootfs part) and on the phone with the `pacman -U` command. After installation, three `pacman` hooks run:

- the `kmod` hook (`60-depmod`) creates `modules.dep` and the other module indexes,
- the `mkinitcpio` hook (from the system package) builds the Stage 2 initramfs, later loaded by Stage 1 (the rootfs part describes its configuration),
- the boot image hook (chapter 9) assembles a new `boot.img`, and on the phone writes it to the `BOOT` partition.

> ⚠️ **WARNING!** The Arch Linux ARM system also has a default kernel package, `linux-aarch64`, which must be removed **before** installing the `galaxy-a6` package. The rootfs part describes this.

---

**The kernel part is complete. The `galaxy-a6` package is ready in `out/pacman/`.**
