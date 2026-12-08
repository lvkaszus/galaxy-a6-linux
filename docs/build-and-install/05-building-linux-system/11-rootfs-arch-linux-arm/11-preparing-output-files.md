# 11. Preparing the Output Files

## 11.1. Introduction

Chapter [10. Building the rootfs.img Image](10-building-rootfs-img.md) built `rootfs.img` inside the working directory `$ROOTFS_BUILD_DIR` (`build/rootfs/`), not in `out/`, together with the other output files of the project's remaining parts. In this short chapter, we move it to its proper place and verify that it arrived there intact.

---

## 11.2. Output Directory Structure

```bash
mkdir -p out/images
```

Unlike the parts that compile source code (the Linux kernel, BusyBox, e2fsprogs), there's no split here into `bin/`/`debug/`/`config/` - `rootfs.img` is a single, standalone image file, not a set of binaries. It goes into `out/images/`, the same directory into which we'll extract `boot.img` in section 11.6 - the complete set of flashable files in one place.

---

## 11.3. Copying the rootfs.img Image

```bash
cp -p "$ROOTFS_IMG_PATH" out/images/rootfs.img
```

`cp` prints nothing when it succeeds - we verify the copy itself precisely in section 11.5, after leaving the root session.

> 💡 The `-p` flag preserves the source file's owner, permissions, and timestamps - without it, even though `$ROOTFS_IMG_PATH` already has the correct owner after section 10.7, a plain `cp` run as root would still create a new copy belonging to root (a new file inherits its owner from the process that creates it, not from the source file).

---

## 11.4. Leaving the Root Session

Since section 3.2 (`su -`/`sudo -i`), root was needed for mounting, chrooting, and building the image - from now on, after the `chown` in section 10.7 and the `cp -p` above, it no longer is. We leave this session:

```bash
exit
whoami
```

Example, correct output of the above commands:

```
[root@builder galaxy-a6-linux]# exit
logout

[galaxy-a6-linux@builder galaxy-a6-linux]$ whoami
galaxy-a6-linux

[galaxy-a6-linux@builder galaxy-a6-linux]$
```

> 💡 The only exception further on is the optional `mount` in section 12.5 - if you want to use it, a plain `sudo` before that one command is enough, without going back to a full root session.

---

## 11.5. Verifying the Collected Files

> ⚠️ **WARNING!** `$ROOTFS_IMG_PATH` was only set in the root session you just left - it no longer exists here. So we refer to `build/rootfs/rootfs.img` directly, by its relative path (just as `ROOTFS_BUILD_DIR="build/rootfs"` was defined from the start).

```bash
ls -lh build/rootfs/rootfs.img out/images/rootfs.img
```

Example, correct output of the above command:

```
[galaxy-a6-linux@builder galaxy-a6-linux]$ ls -lh build/rootfs/rootfs.img out/images/rootfs.img
-rw-r--r-- 1 galaxy-a6-linux galaxy-a6-linux 3.0G Dec  6 22:41 build/rootfs/rootfs.img
-rw-r--r-- 1 galaxy-a6-linux galaxy-a6-linux 3.0G Dec  6 22:41 out/images/rootfs.img
[galaxy-a6-linux@builder galaxy-a6-linux]$
```

Both files should have an identical size and the same, correct (not `root`) owner - this confirms that `cp -p` copied the image in full, preserving ownership. We do the further, full verification of the contents of `out/images/rootfs.img` itself (the filesystem format, critical elements) in the next chapter.

---

## 11.6. Extracting the Boot Image from `rootfs.img`

The boot image (`boot.img`), which you'll flash onto the `BOOT` partition, **isn't created in a separate step** - it was assembled by the `pacman` hook during the package installation (section 5.5) and sits inside the finished `rootfs.img` as `/boot/galaxy-a6-boot.img`. We extract it from there with the `debugfs` tool from the `galaxy-a6-e2fsprogs` package, which reads the filesystem directly from the image file, without mounting it and without root privileges:

```bash
build/e2fsprogs-host/usr/lib/galaxy-a6/stage1/root/sbin/debugfs -R 'dump /boot/galaxy-a6-boot.img out/images/boot.img' out/images/rootfs.img
ls -l out/images/boot.img
file out/images/boot.img
sha256sum out/images/boot.img
```

Example, correct output:

```
[galaxy-a6-linux@builder galaxy-a6-linux]$ build/e2fsprogs-host/usr/lib/galaxy-a6/stage1/root/sbin/debugfs -R 'dump /boot/galaxy-a6-boot.img out/images/boot.img' out/images/rootfs.img
debugfs 1.47.4 (6-Mar-2025)

[galaxy-a6-linux@builder galaxy-a6-linux]$ ls -l out/images/boot.img
-rw-r--r-- 1 galaxy-a6-linux galaxy-a6-linux 25065472 Dec  6 22:42 out/images/boot.img

[galaxy-a6-linux@builder galaxy-a6-linux]$ file out/images/boot.img
out/images/boot.img: Android bootimg, kernel (0x10008000), ramdisk (0x11000000), page size: 2048, cmdline (androidboot.selinux=permissive)

[galaxy-a6-linux@builder galaxy-a6-linux]$ sha256sum out/images/boot.img
8d936def87efd94f1e7220535cee06dd551fb7decc76a17aed3d3b7ed71d0135  out/images/boot.img

[galaxy-a6-linux@builder galaxy-a6-linux]$
```

The correct result is a file smaller than 33554432 B (32 MiB, the size of the `BOOT` partition), which `file` recognizes as `Android bootimg` with the addresses from chapter 2 of the boot image part. Your `sha256` sum will be different, since it depends on the packages you built. **Remember it**: it will come in handy when checking the write to the phone.

**If the sizes in 11.5 match, and `out/images/boot.img` is recognized as a boot image - both output files, `rootfs.img` and `boot.img`, are in place in `out/images/`. You can move on to the final verification of the collected files.**
