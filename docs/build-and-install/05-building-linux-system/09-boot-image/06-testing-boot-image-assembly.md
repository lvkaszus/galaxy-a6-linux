# 6. Testing the Boot Image Assembly

## 6.1. Introduction

This chapter is **optional**, but recommended: it lets you check the entire boot image mechanism **without a phone and without building the rootfs**. We'll unpack all the needed packages into a test directory, run the updater in `GALAXY_A6_ROOT` mode (section 3.1), which never writes to the partition, and inspect the result.

You need the built packages from chapters 2 (kernel), 4, 5, 6, 7, 8, and 9, ARM64 emulation (chapter 2 of the build environment setup part), and `cpio` and `gzip` on the machine (section 1.3). Run the commands in the project's root directory.

---

## 6.2. Unpacking the Packages into the Test Directory

```bash
export BOOTIMG_TEST_ROOT="$PWD/build/bootimg-test"
mkdir -p "$BOOTIMG_TEST_ROOT"

for p in out/pacman/galaxy-a6-[0-9]*.pkg.tar.zst out/pacman/galaxy-a6-{stage1,busybox,e2fsprogs,dtbtool-exynos,mkbootimg,bootimg}-*.pkg.tar.zst; do
	bsdtar -xpf "$p" -C "$BOOTIMG_TEST_ROOT" --exclude='.PKGINFO' --exclude='.BUILDINFO' --exclude='.MTREE'
done

ls "$BOOTIMG_TEST_ROOT"
```

The first pattern (`galaxy-a6-[0-9]*`) selects the kernel package, whose name after `galaxy-a6-` starts with a version number. `-p` preserves file permissions, and the three `--exclude` options skip package metadata that isn't part of the system.

Example, correct output:

```
[galaxy-a6-linux@builder galaxy-a6-linux]$ ls "$BOOTIMG_TEST_ROOT"
etc  usr

[galaxy-a6-linux@builder galaxy-a6-linux]$
```

---

## 6.3. Assembling the Image

Run the updater from the test directory:

```bash
GALAXY_A6_ROOT="$BOOTIMG_TEST_ROOT" "$BOOTIMG_TEST_ROOT/usr/bin/galaxy-a6-update-bootimg"
ls -l "$BOOTIMG_TEST_ROOT/boot"
```

Example, correct output (takes about a second; the path depends on where your project is located):

```
[galaxy-a6-linux@builder galaxy-a6-linux]$ GALAXY_A6_ROOT="$BOOTIMG_TEST_ROOT" "$BOOTIMG_TEST_ROOT/usr/bin/galaxy-a6-update-bootimg"
galaxy-a6-bootimg: building the boot image for kernel 7.2.15-exynos7870 ...
galaxy-a6-bootimg: wrote /home/galaxy-a6-linux/galaxy-a6-linux/build/bootimg-test/boot/galaxy-a6-boot.img (25065472 bytes)
galaxy-a6-bootimg: GALAXY_A6_ROOT is set, not writing to the BOOT partition

[galaxy-a6-linux@builder galaxy-a6-linux]$ ls -l "$BOOTIMG_TEST_ROOT/boot"
total 24480
-rw-r--r-- 1 galaxy-a6-linux galaxy-a6-linux 25065472 Dec  6 21:47 galaxy-a6-boot.img

[galaxy-a6-linux@builder galaxy-a6-linux]$
```

Your kernel version number and image size may differ. Check that the size is smaller than **33554432 bytes** (32 MiB, the size of the `BOOT` partition).

---

## 6.4. Reproducibility and the Previous Image's Copy

Run the updater a **second time**. The script will keep the previous image as `.old`, and two images assembled from the same packages should be identical (the Stage 1 archive is packed in a fixed order):

```bash
GALAXY_A6_ROOT="$BOOTIMG_TEST_ROOT" "$BOOTIMG_TEST_ROOT/usr/bin/galaxy-a6-update-bootimg"
ls -l "$BOOTIMG_TEST_ROOT/boot"
sha256sum "$BOOTIMG_TEST_ROOT"/boot/galaxy-a6-boot.img*
```

Example, correct output:

```
[galaxy-a6-linux@builder galaxy-a6-linux]$ ls -l "$BOOTIMG_TEST_ROOT/boot"
total 48960
-rw-r--r-- 1 galaxy-a6-linux galaxy-a6-linux 25065472 Dec  6 21:47 galaxy-a6-boot.img
-rw-r--r-- 1 galaxy-a6-linux galaxy-a6-linux 25065472 Dec  6 21:47 galaxy-a6-boot.img.old

[galaxy-a6-linux@builder galaxy-a6-linux]$ sha256sum "$BOOTIMG_TEST_ROOT"/boot/galaxy-a6-boot.img*
602555e4e34d2b14165d21a283e4310cd57a6b5fc570af714a47b957fe0d24ee  /home/galaxy-a6-linux/galaxy-a6-linux/build/bootimg-test/boot/galaxy-a6-boot.img
602555e4e34d2b14165d21a283e4310cd57a6b5fc570af714a47b957fe0d24ee  /home/galaxy-a6-linux/galaxy-a6-linux/build/bootimg-test/boot/galaxy-a6-boot.img.old

[galaxy-a6-linux@builder galaxy-a6-linux]$
```

Both sums are the same. Your sum will be different, since it depends on the version and build dates of your packages, but **two runs on your machine must produce the same sum**.

---

## 6.5. Checking the Image

First, the file type, which reads the load addresses from the header:

```bash
file "$BOOTIMG_TEST_ROOT/boot/galaxy-a6-boot.img"
```

```
[galaxy-a6-linux@builder galaxy-a6-linux]$ file "$BOOTIMG_TEST_ROOT/boot/galaxy-a6-boot.img"
/home/galaxy-a6-linux/galaxy-a6-linux/build/bootimg-test/boot/galaxy-a6-boot.img: Android bootimg, kernel (0x10008000), ramdisk (0x11000000), page size: 2048, cmdline (androidboot.selinux=permissive)

[galaxy-a6-linux@builder galaxy-a6-linux]$
```

The addresses `0x10008000` and `0x11000000` are `KERNEL_BASE + KERNEL_OFFSET` and `KERNEL_BASE + RAMDISK_OFFSET` from chapter 2 of this part. Now we break the image back down into its components with the `unpackbootimg` tool (chapter 8):

```bash
mkdir -p build/bootimg-unpacked
"$BOOTIMG_TEST_ROOT/usr/lib/galaxy-a6/bin/unpackbootimg" -i "$BOOTIMG_TEST_ROOT/boot/galaxy-a6-boot.img" -o build/bootimg-unpacked
```

```
[galaxy-a6-linux@builder galaxy-a6-linux]$ "$BOOTIMG_TEST_ROOT/usr/lib/galaxy-a6/bin/unpackbootimg" -i "$BOOTIMG_TEST_ROOT/boot/galaxy-a6-boot.img" -o build/bootimg-unpacked
ANDROID! magic found at: 0
BOARD_KERNEL_CMDLINE androidboot.selinux=permissive
BOARD_KERNEL_BASE 0x10000000
BOARD_NAME
BOARD_PAGE_SIZE 2048
BOARD_HASH_TYPE sha1
BOARD_KERNEL_OFFSET 0x00008000
BOARD_RAMDISK_OFFSET 0x01000000
BOARD_SECOND_OFFSET 0x00f00000
BOARD_TAGS_OFFSET 0x00000100
BOARD_DT_SIZE 38912

[galaxy-a6-linux@builder galaxy-a6-linux]$
```

The values must match `bootimg.conf` (chapter 2 of this part), and `BOARD_DT_SIZE` is the size of the `DTBH` image (the size for a single DTB file from dtbtool-exynos came out exactly the same in the test from chapter 7). The kernel in the image should be byte-for-byte identical to `vmlinuz` in the package, and the ramdisk should contain the full set of Stage 1 files:

```bash
cmp build/bootimg-unpacked/galaxy-a6-boot.img-kernel "$BOOTIMG_TEST_ROOT"/usr/lib/modules/*/vmlinuz && echo "kernel in the image is identical to vmlinuz"
zcat build/bootimg-unpacked/galaxy-a6-boot.img-ramdisk | cpio -t --quiet
```

```
[galaxy-a6-linux@builder galaxy-a6-linux]$ cmp build/bootimg-unpacked/galaxy-a6-boot.img-kernel "$BOOTIMG_TEST_ROOT"/usr/lib/modules/*/vmlinuz && echo "kernel in the image is identical to vmlinuz"
kernel in the image is identical to vmlinuz

[galaxy-a6-linux@builder galaxy-a6-linux]$ zcat build/bootimg-unpacked/galaxy-a6-boot.img-ramdisk | cpio -t --quiet
.
bin
bin/busybox
boot
dev
etc
init
init_functions
lib
proc
run
sbin
sbin/debugfs
sbin/dumpe2fs
sbin/e2fsck
sbin/mke2fs
sbin/tune2fs
stage1_config
sys
sysroot
tmp

[galaxy-a6-linux@builder galaxy-a6-linux]$
```

The ramdisk contains exactly what chapter 1 of the Stage 1 part described: `init`, `init_functions`, `stage1_config`, BusyBox in `bin/`, five e2fsprogs tools in `sbin/`, and empty mount points.

---

## 6.6. Testing Error Messages

The script ends with a readable error when a component is missing. The two simplest cases:

```bash
GALAXY_A6_ROOT=/nonexistent "$BOOTIMG_TEST_ROOT/usr/bin/galaxy-a6-update-bootimg"
```

```
[galaxy-a6-linux@builder galaxy-a6-linux]$ GALAXY_A6_ROOT=/nonexistent "$BOOTIMG_TEST_ROOT/usr/bin/galaxy-a6-update-bootimg"
galaxy-a6-bootimg: ERROR: missing /nonexistent/etc/galaxy-a6/bootimg.conf

[galaxy-a6-linux@builder galaxy-a6-linux]$
```

A missing kernel in a directory that only has the configuration produces the message `ERROR: no kernel found in <directory>/usr/lib/modules`.

---

**This concludes the boot image part. The `galaxy-a6-bootimg` and `galaxy-a6-stage1` packages, the tools, and the kernel come together into a correct `boot.img`.**
