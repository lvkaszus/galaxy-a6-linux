# 2. Boot Image Parameters

## 2.1. Introduction

All boot image parameters live in a single configuration file, `/etc/galaxy-a6/bootimg.conf`, provided by the `galaxy-a6-bootimg` package. The file's source in the repository is `src/bootimg/bootimg.conf`. The `galaxy-a6-update-bootimg` script loads it like a shell script, so every line is a `VARIABLE=value` assignment.

```bash
# Parameters of the boot image of the Samsung Galaxy A6 2018, used by
# /usr/bin/galaxy-a6-update-bootimg.

KERNEL_BASE=0x10000000
KERNEL_OFFSET=0x00008000
RAMDISK_OFFSET=0x01000000
SECOND_OFFSET=0x00f00000
TAGS_OFFSET=0x00000100
PAGE_SIZE=2048
HEADER_VERSION=0

# Kernel command line.
CMDLINE="androidboot.selinux=permissive"

# Device tree of this phone, file name inside /usr/lib/modules/<version>/dtb/exynos/.
DTB_NAME=exynos7870-a6lte.dtb

# Name of the partition the image is written to (PARTNAME in sysfs).
BOOT_PARTITION_NAME=BOOT
```

---

## 2.2. Overview of the Variables

| Variable               | What it's for                                                                                                                                                                            |
| ----------------------| --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| `KERNEL_BASE`         | The base memory address relative to which the load addresses of the image components are calculated. Passed to `mkbootimg` as `--base`.                                           |
| `KERNEL_OFFSET`       | The kernel's offset relative to the base (`--kernel_offset`). The kernel lands at address `0x10000000 + 0x00008000 = 0x10008000`.                                                                     |
| `RAMDISK_OFFSET`      | The ramdisk's offset, i.e. the Stage 1 initramfs (`--ramdisk_offset`). The ramdisk lands at `0x11000000`.                                                                                      |
| `SECOND_OFFSET`       | The offset of the second boot stage (`--second_offset`). This image doesn't contain one, but the value still goes into the header.                                                                        |
| `TAGS_OFFSET`         | The offset of the area holding parameters passed to the kernel (`--tags_offset`).                                                                                                                 |
| `PAGE_SIZE`           | The image's page size in bytes (`--pagesize` in `mkbootimg` and `-s` in `dtbtool-exynos`). Both tools must get the same value, which is why there's a single variable.                              |
| `HEADER_VERSION`      | The image header version (`--header_version`). `0` means the classic format understood by this phone's bootloader.                                                                         |
| `CMDLINE`             | The command line passed to the kernel (`--cmdline`). See section 2.3.                                                                                                                      |
| `DTB_NAME`            | The file name of this phone's Device Tree inside `/usr/lib/modules/<version>/dtb/exynos/`. Only this one file goes into the merged `DTBH` image.                                           |
| `BOOT_PARTITION_NAME` | The name of the partition the script writes the image to on the phone. The script looks it up by the `PARTNAME` field in sysfs (`/sys/class/block/*/uevent`), so it doesn't depend on the partition number.               |

> ⚠️ **WARNING!** The address, offset, and `PAGE_SIZE` values were chosen for this phone's bootloader. **Do not change them** unless you know exactly what you're doing: a wrong value results in a phone that won't boot the kernel. You can check the addresses a built image has with the `file` command (chapter 6 of this part).

---

## 2.3. Kernel Command Line (`CMDLINE`)

> ⚠️ **WARNING! On a real Samsung Galaxy A6 2018, this variable does not reach the kernel.** `mkbootimg` writes it correctly into the `boot.img` header (you can check this with the `file` command, chapter 6 of this part), but this phone's bootloader doesn't read the cmdline from the image at all - it always injects its own, fixed cmdline into the kernel, regardless of the contents of `boot.img`. The `rd.stage1.*` parameters described below never reach `/proc/cmdline` and do not work (confirmed on a real device). To change Stage 1 settings without rebuilding the package, edit the installed `stage1_config` directly on the phone - part [System administration](../../../system-administration/04-changing-stage1-configuration.md).

`CMDLINE` is the most frequently changed variable. Besides ordinary kernel parameters, you can put `rd.stage1.*` parameters in it, which in theory override Stage 1 settings without rebuilding the package (full list in chapter [3. Stage 1 Configuration](../06-initramfs/03-stage1-configuration.md) of the Stage 1 part) - see the warning above. Example:

```bash
CMDLINE="androidboot.selinux=permissive rd.stage1.telnet=0"
```

Leave the default `androidboot.selinux=permissive` line in place and append new parameters after it, separated by a space.

---

## 2.4. Changing the Configuration

The package marks `/etc/galaxy-a6/bootimg.conf` as a configuration file (`backup` in `PKGBUILD`). This means **your changes survive a package update**: if you change the file and a new package version ships different content, `pacman` will not overwrite your file, but will save the new version alongside it as `bootimg.conf.pacnew`.

Editing the file does **not** trigger an image build by itself (the hook reacts to package installation and updates, chapter 4 of this part). After making a change, run the script manually (chapter 3 of this part):

```bash
sudo galaxy-a6-update-bootimg
```

If you're changing the default values permanently for all your images, edit `src/bootimg/bootimg.conf` in the repository and rebuild the package (chapter 5 of this part).

---

**You now know the image's parameters. The next step is the script that uses them.**
