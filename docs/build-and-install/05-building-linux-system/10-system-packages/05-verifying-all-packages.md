# 5. Verifying All Packages

## 5.1. Introduction

Thanks to the `PKGDEST` variable set in chapter 1 of the build environment setup part, all the packages landed straight in the output directory, `out/pacman/`, so there's nothing to copy here. This chapter checks that you have the **full set** of packages, **one version** of each, before you install them in the rootfs.

---

## 5.2. Directory Contents

```bash
ls -lh out/pacman/
```

Example, correct output:

```
[galaxy-a6-linux@builder galaxy-a6-linux]$ ls -lh out/pacman/
total 19M
-rw-r--r-- 1 galaxy-a6-linux galaxy-a6-linux  17M Dec  6 20:04 galaxy-a6-7.2.15_exynos7870-2-aarch64.pkg.tar.zst
-rw-r--r-- 1 galaxy-a6-linux galaxy-a6-linux  22K Dec  6 21:54 galaxy-a6-audio-1.0.0-1-any.pkg.tar.zst
-rw-r--r-- 1 galaxy-a6-linux galaxy-a6-linux  22K Dec  6 21:46 galaxy-a6-base-1.0.0-1-any.pkg.tar.zst
-rw-r--r-- 1 galaxy-a6-linux galaxy-a6-linux  25K Dec  6 21:47 galaxy-a6-bootimg-1.0.0-1-any.pkg.tar.zst
-rw-r--r-- 1 galaxy-a6-linux galaxy-a6-linux 774K Dec  6 20:14 galaxy-a6-busybox-1.36.1-1-aarch64.pkg.tar.zst
-rw-r--r-- 1 galaxy-a6-linux galaxy-a6-linux  62K Dec  6 20:50 galaxy-a6-dtbtool-exynos-1.1.0-1-aarch64.pkg.tar.zst
-rw-r--r-- 1 galaxy-a6-linux galaxy-a6-linux 672K Dec  6 20:32 galaxy-a6-e2fsprogs-1.47.4-1-aarch64.pkg.tar.zst
-rw-r--r-- 1 galaxy-a6-linux galaxy-a6-linux 443K Dec  6 21:46 galaxy-a6-firmware-1.0.0-1-any.pkg.tar.zst
-rw-r--r-- 1 galaxy-a6-linux galaxy-a6-linux  76K Dec  6 20:57 galaxy-a6-mkbootimg-2022.11.09-1-aarch64.pkg.tar.zst
-rw-r--r-- 1 galaxy-a6-linux galaxy-a6-linux  32K Dec  6 21:47 galaxy-a6-stage1-1.0.0-1-any.pkg.tar.zst
-rw-r--r-- 1 galaxy-a6-linux galaxy-a6-linux  26K Dec  6 21:46 galaxy-a6-system-1.0.0-1-any.pkg.tar.zst

[galaxy-a6-linux@builder galaxy-a6-linux]$
```

There should be **eleven** files, one for each package from the table in chapter 1 of this part. The dates and version numbers (especially the kernel's, section 4.4 of the kernel part) will be different for you.

---

## 5.3. Name, Version, and Architecture of Each Package

The following loop prints the package name, version, and architecture from each file (`aarch64` for packages compiled for the phone, `any` for packages of plain files and scripts), and then counts names that appear more than once:

```bash
for p in out/pacman/*.pkg.tar.zst; do
	pacman -Qip "$p" | awk -F' *: ' '/^Name/{n=$2} /^Version/{v=$2} /^Architecture/{a=$2} END{printf "%-28s %-22s %s\n", n, v, a}'
done

for p in out/pacman/*.pkg.tar.zst; do
	pacman -Qip "$p" | awk -F' *: ' '/^Name/{print $2}'
done | sort | uniq -d | wc -l
```

Example, correct output:

```
[galaxy-a6-linux@builder galaxy-a6-linux]$ for p in out/pacman/*.pkg.tar.zst; do
	pacman -Qip "$p" | awk -F' *: ' '/^Name/{n=$2} /^Version/{v=$2} /^Architecture/{a=$2} END{printf "%-28s %-22s %s\n", n, v, a}'
done
galaxy-a6                    7.2.15_exynos7870-2    aarch64
galaxy-a6-audio              1.0.0-1                any
galaxy-a6-base               1.0.0-1                any
galaxy-a6-bootimg            1.0.0-1                any
galaxy-a6-busybox            1.36.1-1               aarch64
galaxy-a6-dtbtool-exynos     1.1.0-1                aarch64
galaxy-a6-e2fsprogs          1.47.4-1               aarch64
galaxy-a6-firmware           1.0.0-1                any
galaxy-a6-mkbootimg          2022.11.09-1           aarch64
galaxy-a6-stage1             1.0.0-1                any
galaxy-a6-system             1.0.0-1                any

[galaxy-a6-linux@builder galaxy-a6-linux]$ for p in out/pacman/*.pkg.tar.zst; do
	pacman -Qip "$p" | awk -F' *: ' '/^Name/{print $2}'
done | sort | uniq -d | wc -l
0

[galaxy-a6-linux@builder galaxy-a6-linux]$
```

The correct result is **eleven rows** in the first table (`aarch64` for the kernel, BusyBox, e2fsprogs, and both boot image tools, `any` for the rest), and **`0`** on the last line. A number greater than zero means two versions of the same package are sitting in the directory (section 1.3): remove the older one, or `pacman -U out/pacman/*.pkg.tar.zst` will fail with a `duplicate target` error.

> 💡 **Important!** The versions of two packages are "uneven" because they depend on different sources: `galaxy-a6-busybox`, `-e2fsprogs`, `-dtbtool-exynos`, and `-mkbootimg` have the version number of the program they package, the kernel has the kernel version number plus a build counter, and the remaining project packages (`galaxy-a6-firmware`, `-stage1`, `-bootimg`, `-system`, `-base`, and `-audio`) have their own project version number (`1.0.0`). The number has no effect on how they work.

---

## 5.4. Information About a Single Package

`pacman` can read the full metadata from a package file without installing it:

```bash
pacman -Qip out/pacman/galaxy-a6-system-1.0.0-1-any.pkg.tar.zst
```

Example, correct output:

```
[galaxy-a6-linux@builder galaxy-a6-linux]$ pacman -Qip out/pacman/galaxy-a6-system-1.0.0-1-any.pkg.tar.zst
Name            : galaxy-a6-system
Version         : 1.0.0-1
Description     : System services and defaults for Arch Linux ARM on the Samsung Galaxy A6 2018: WiFi MAC and Bluetooth address from EFS, Stage 1 cleanup, zram, initramfs preset
Architecture    : any
[...]
Licenses        : MIT
[...]
Depends On      : bluez  bluez-utils  coreutils  grep  mkinitcpio  procps-ng  sed  systemd  util-linux  zram-generator
Optional Deps   : None
[...]
Compressed Size : 25.41 KiB
Installed Size  : 6.31 KiB
[...]
Install Script  : Yes
[...]

[galaxy-a6-linux@builder galaxy-a6-linux]$
```

---

**This concludes the system packages part. You have the full set of eleven packages in `out/pacman/`.**
