# 3. The galaxy-a6-update-bootimg Script

## 3.1. Introduction

`galaxy-a6-update-bootimg` is a shell script (`sh`) that assembles the boot image from the installed packages and, **only on the phone**, writes it to the `BOOT` partition. Its source lives in the repository at `src/bootimg/galaxy-a6-update-bootimg`, and after the package is installed, at `/usr/bin/galaxy-a6-update-bootimg`. A `pacman` hook runs it (chapter 4 of this part), but you can also call it manually:

```bash
galaxy-a6-update-bootimg [--no-flash]
```

- The image always goes to **`/boot/galaxy-a6-boot.img`**. The previous image is kept as `/boot/galaxy-a6-boot.img.old`.
- The **`--no-flash`** option assembles the image but does not write it to the `BOOT` partition.
- The **`GALAXY_A6_ROOT`** environment variable points to a different root directory: the script prepends it to every path (configuration, kernel, tools, output). With this variable set, the script **never** writes to the partition. It's used for testing and for building the image outside of the phone (chapter 6 of this part).

---

## 3.2. How the Script Works

**1. Configuration and kernel selection.** The script loads `/etc/galaxy-a6/bootimg.conf` (chapter 2 of this part) and selects the newest kernel in `/usr/lib/modules/` (according to `sort -V`) that has a `vmlinuz` file. It then checks whether the following exist: the DTB file named by `DTB_NAME`, the Stage 1 tree (`init`, `bin/busybox`), and both tools (`dtbtool-exynos`, `mkbootimg`). If anything is missing, it exits with an error naming the missing file, e.g.:

```
galaxy-a6-bootimg: ERROR: no kernel found in /usr/lib/modules
```

**2. Stage 1 initramfs.** The script packs the entire `/usr/lib/galaxy-a6/stage1/root/` tree into a `cpio` archive in `newc` format and compresses it with `gzip`:

```bash
(cd "$STAGE1_ROOT" && find . | LC_ALL=C sort | cpio -o -H newc --quiet) | gzip -9 > "$tmp/ramdisk.cpio.gz"
```

The `newc` ("new ASCII") format is the one understood by the initramfs unpacking mechanism built into the Linux kernel. Sorting the names (`LC_ALL=C sort`) ensures that, given the same files, the result is always **the same** archive (chapter 6 of this part checks this). `gzip -t` then verifies that the archive is valid.

**3. Device Tree.** Only a copy of this phone's DTB file goes into an empty working directory, which `dtbtool-exynos` merges into a `DTBH` image (chapter 7):

```bash
"$TOOLS/dtbtool-exynos" -o "$tmp/dtbh.img" -s "$PAGE_SIZE" -d "$tmp/dtb/"
```

**4. Assembling the image.** `mkbootimg` combines the kernel, the ramdisk, and the `DTBH` image with the parameters from the configuration (chapter 2 of this part):

```bash
"$TOOLS/mkbootimg" \
	--kernel "${kdir}vmlinuz" \
	--ramdisk "$tmp/ramdisk.cpio.gz" \
	--dt "$tmp/dtbh.img" \
	--base "$KERNEL_BASE" \
	--kernel_offset "$KERNEL_OFFSET" \
	--ramdisk_offset "$RAMDISK_OFFSET" \
	--second_offset "$SECOND_OFFSET" \
	--tags_offset "$TAGS_OFFSET" \
	--pagesize "$PAGE_SIZE" \
	--header_version "$HEADER_VERSION" \
	--cmdline "$CMDLINE" \
	-o "$tmp/boot.img"
```

The script checks that the result starts with the string `ANDROID!`, keeps the previous image as `.old`, and writes the new one to `/boot/galaxy-a6-boot.img`. The write is two-stage (`.new`, then `mv`), so an interruption midway does not leave a corrupted file.

---

## 3.3. Writing to the BOOT Partition (Phone Only)

The script only attempts to write at all when **both** conditions are met:

1. `--no-flash` was not given and `GALAXY_A6_ROOT` is not set,
2. the file `/proc/device-tree/compatible` contains `samsung,a6lte`, meaning the script is running on a real Galaxy A6. In the chroot on the build machine, this file describes the build machine (or doesn't exist), so the script just prints `this is not a Galaxy A6, the BOOT partition is left untouched` and exits successfully.

On the phone, the script then looks in sysfs for a partition with `PARTNAME=BOOT` and checks that the image's size fits within that partition. If it cannot find the partition, or the image is too large, it **exits with an error and writes nothing**. Otherwise it writes the image with the `dd` command and **verifies the write**: it reads back as many bytes from the partition as the image has, and compares `sha256` sums. Only once the sums match does it finish with the message `boot image written to ... and verified`.

> ⚠️ **WARNING!** If the write or verification fails, the script exits with an error message of **`DO NOT reboot before this is fixed`** and points to the previous image (`/boot/galaxy-a6-boot.img.old`). **In that case, do not reboot the phone.** The `BOOT` partition may contain an incomplete image, and a phone with such an image will not boot the system. Fix the cause and run the script again, or write the previous image back manually.

---

## 3.4. Script Messages

All messages have the prefix `galaxy-a6-bootimg:`. With `GALAXY_A6_ROOT` set (chapter 6 of this part), a successful run looks like this (the image path starts with the directory given in `GALAXY_A6_ROOT`):

```
galaxy-a6-bootimg: building the boot image for kernel 7.2.15-exynos7870 ...
galaxy-a6-bootimg: wrote /home/galaxy-a6-linux/galaxy-a6-linux/build/bootimg-test/boot/galaxy-a6-boot.img (25065472 bytes)
galaxy-a6-bootimg: GALAXY_A6_ROOT is set, not writing to the BOOT partition
```

On the phone, the last line is replaced by messages about the write (`writing the image to /dev/... ...` and `boot image written to /dev/... and verified`). Error messages start with `ERROR:`.

---

**You now know how the script works. The next step is the hook that runs it.**
