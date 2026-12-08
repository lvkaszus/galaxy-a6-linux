# 1. Boot Image Components

## 1.1. Introduction

The boot image (`boot.img`) is a file that the Samsung bootloader (`S-Boot`) loads from the phone's `BOOT` partition and runs. It consists of the kernel, the initial RAM filesystem (Stage 1 initramfs), a merged Device Tree image, and a header with loading parameters.

In this project, **we do not assemble this image by hand** from files in the `out/` directory. The script **`galaxy-a6-update-bootimg`** from the `galaxy-a6-bootimg` package does that, and a `pacman` hook is responsible for running it. Every time you install or update the kernel, Stage 1, the Device Tree file, the image tools, or the image configuration, a new `boot.img` is produced **automatically**, from whatever is installed on the system. This happens in the chroot during the rootfs build, and later on the phone itself with every kernel update (there, the script also writes the image to the `BOOT` partition).

---

## 1.2. Where the Script Gets the Components From

| Component                          | Path on the system                                                              | Which package provides it?                                         |
| ----------------------------------| --------------------------------------------------------------------------------| -------------------------------------------------------------------|
| Kernel (raw `Image` file)         | `/usr/lib/modules/<version>/vmlinuz`                                            | `galaxy-a6` (kernel, chapter [2. Linux Kernel](../02-linux-kernel/01-kernel-build-dependencies.md)) |
| Phone's Device Tree               | `/usr/lib/modules/<version>/dtb/exynos/exynos7870-a6lte.dtb`                    | `galaxy-a6` (kernel)                                                |
| Stage 1 tree (initramfs)          | `/usr/lib/galaxy-a6/stage1/root/`                                               | `galaxy-a6-busybox`, `galaxy-a6-e2fsprogs`, `galaxy-a6-stage1` (chapters 4, 5, 6) |
| `dtbtool-exynos`                  | `/usr/lib/galaxy-a6/bin/dtbtool-exynos`                                         | `galaxy-a6-dtbtool-exynos` (chapter [7](../07-dtbtool-exynos/01-dtbtool-exynos-build-dependencies.md)) |
| `mkbootimg`                       | `/usr/lib/galaxy-a6/bin/mkbootimg`                                              | `galaxy-a6-mkbootimg` (chapter [8](../08-mkbootimg-osm0sis/01-mkbootimg-osm0sis-build-dependencies.md)) |
| Image parameters                  | `/etc/galaxy-a6/bootimg.conf`                                                   | `galaxy-a6-bootimg` (this chapter)                                    |

The script always takes the **newest** installed kernel version (according to `sort -V`), i.e. the one whose modules match under `/usr/lib/modules/<version>/`.

> ⚠️ **WARNING! The kernel must be a raw `Image` file.** S-Boot cannot run a compressed kernel (`Image.gz`). The kernel package in this documentation therefore installs an **uncompressed** `Image` as `vmlinuz` (that's why the kernel is built with `KBUILD_IMAGE=arch/arm64/boot/Image`, see chapter 2). A package configured this way passes the `file` check, which describes it as `Linux kernel ARM64 boot executable Image`.

> ⚠️ **WARNING! Size limit.** The `BOOT` partition is exactly 32 MiB (33554432 bytes), so the entire image must fit inside it. With the current components, the image is about 25 MB (kernel about 22.9 MB, ramdisk about 2.1 MB, DTB about 0.04 MB), leaving about 8 MB of headroom. The script refuses to write an image larger than the partition.

---

## 1.3. Dependencies

The boot image does not require any **new** tools beyond those from the previous parts. The `galaxy-a6-bootimg` package requires on the target system (installed by `pacman`): `coreutils`, `cpio`, `grep`, `gzip`, and `util-linux`, plus the packages from the previous parts (`galaxy-a6`, `galaxy-a6-stage1`, `galaxy-a6-dtbtool-exynos`, `galaxy-a6-mkbootimg`).

On the **build machine** you only need `cpio` and `gzip`, and only for the optional test in chapter 6 of this part, which runs the script without a physical phone.

<details markdown="1">
<summary><strong>Debian</strong></summary>

```bash
sudo apt update

sudo apt install -y cpio gzip
```

</details>

<details markdown="1">
<summary><strong>Ubuntu</strong></summary>

```bash
sudo apt update

sudo apt install -y cpio gzip
```

</details>

<details markdown="1">
<summary><strong>Fedora</strong></summary>

```bash
sudo dnf install -y cpio gzip
```

</details>

<details markdown="1" open>
<summary><strong>Arch Linux</strong></summary>

```bash
sudo pacman -Syu --needed cpio gzip
```

</details>

---

**You now know what the image is made of. The next step is its parameters.**
