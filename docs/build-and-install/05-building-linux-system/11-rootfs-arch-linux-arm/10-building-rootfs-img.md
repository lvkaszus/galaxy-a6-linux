# 10. Building the rootfs.img Image

## 10.1. Introduction

In this chapter, we build the final `rootfs.img` image - an ext4 filesystem containing the entire contents of `$ROOTFS_ROOT_DIR`, ready to be flashed onto the device's USERDATA partition. The order of steps:

- we check that the rootfs has the WiFi/Bluetooth blobs extracted in part [4. Extracting the WiFi and Bluetooth Blobs](../../04-extracting-wifi-bluetooth-blobs/01-dependencies.md) (installed by the `galaxy-a6-firmware` package),
- we determine the image's size,
- we create the image file,
- we format it as ext4 and copy the entire rootfs contents into it with a single command,
- we verify the integrity and that the ownership, permissions, and extended attributes survived the copy.

You perform this on the host, outside the chroot - just like in chapter [9. Leaving and Safely Unmounting the chroot](09-leaving-and-safely-unmounting-chroot.md), with `ROOTFS_BUILD_DIR`, `ROOTFS_ROOT_DIR`, and `ROOTFS_LABEL` still available from chapter [3. Unpacking the Base Image](03-unpacking-base-image.md).

> ⚠️ **WARNING! We perform this entire chapter as actual root!** You stay in the same root session (`sudo -s` from section 3.2) as through all the previous chapters - `mke2fs -d` has to be able to read files with any owner from `$ROOTFS_ROOT_DIR`, and `mount -o loop` also requires root privileges. If you closed that session in the meantime, open a new one and re-export `ROOTFS_BUILD_DIR`, `ROOTFS_ROOT_DIR`, and `ROOTFS_LABEL` before continuing.

---

## 10.2. Checking the WiFi/Bluetooth Blobs in the Rootfs

Before we measure and package the contents of `$ROOTFS_ROOT_DIR`, let's make sure the rootfs has the four firmware files extracted in part [4. Extracting the WiFi and Bluetooth Blobs](../../04-extracting-wifi-bluetooth-blobs/01-dependencies.md). They're provided by the `galaxy-a6-firmware` package, which you installed in section 5.5, into `/usr/lib/firmware/brcm/` (that's where the driver looks for them, and `/lib` is a link to `/usr/lib`), as `root:root`.

```bash
ls -l "$ROOTFS_ROOT_DIR/usr/lib/firmware/brcm/"
```

Example, correct output:

```
root@builder:/home/galaxy-a6-linux/galaxy-a6-linux# ls -l "$ROOTFS_ROOT_DIR/usr/lib/firmware/brcm/"
total 616
-rw-r--r-- 1 root root  41681 Dec  6 21:46 BCM4345C5.hcd
-rw-r--r-- 1 root root 572844 Dec  6 21:46 brcmfmac43456-sdio.bin
-rw-r--r-- 1 root root   6508 Dec  6 21:46 brcmfmac43456-sdio.clm_blob
-rw-r--r-- 1 root root   2578 Dec  6 21:46 brcmfmac43456-sdio.txt

root@builder:/home/galaxy-a6-linux/galaxy-a6-linux#
```

> 💡 **Important!** The `brcm/` directory only has the project's four files, because the `linux-firmware-broadcom` package was removed in chapter [8. Removing Unneeded Packages and Files](08-removing-unneeded-packages-and-files.md) (section 8.8). The 43456 chip doesn't appear in that package anyway (see part 4, section 2.3).

---

## 10.3. Determining the Image's Size

Now that `$ROOTFS_ROOT_DIR` no longer has any mounted pseudo-filesystems (chapter 9 of this part), `du` shows the real size of the rootfs itself:

```bash
du -sx -B1 "$ROOTFS_ROOT_DIR"
```

Example output:

```
root@builder:/home/galaxy-a6-linux/galaxy-a6-linux# du -sx -B1 "$ROOTFS_ROOT_DIR"
1210961920      /home/galaxy-a6-linux/galaxy-a6-linux/build/rootfs/root

root@builder:/home/galaxy-a6-linux/galaxy-a6-linux#
```

We make the image larger than this value - ext4 needs room for the inode table, the journal, and reserves 5% of the blocks for root by default, and on top of that it's worth leaving some margin for any fixes before the first flash. The size in MiB is the `ROOTFS_IMG_SIZE_MB` variable, set in `env.sh` to 3072 by default. If you want a different size, change it there or export it again in the current session.

> 💡 The default 3072 MiB (3 GiB) gives a comfortable margin over the typical rootfs contents after this part of the documentation, with room for future packages installed even before the first flash, before `x-systemd.growfs` from section 6.8 fills in the rest up to the full USERDATA partition at the first boot. This isn't a strict rule - adjust this value to your actual `du` result and preferences. The only hard requirement: `ROOTFS_IMG_SIZE_MB` has to be clearly smaller than the actual size of your device's USERDATA partition - the USERDATA partition on the Galaxy A6 (2018) is usually over 20 GB, though this can vary depending on your unit's storage variant (32/64 GB depending on region), so it's worth verifying this on your own device, instead of assuming this value without checking.

> 💡 **Important!** The size above (about 1.1 GiB) is for the base system only, without a graphical environment or any extra packages. If you installed the graphical environment from section [5.8. Graphical Environment](05-updating-system-and-installing-packages-in-chroot.md#58-optional-graphical-environment) of chapter 5, the result is much larger: in a test with XFCE, SDDM and the on-screen keyboard it was about 2.5 GiB. With ext4's own overhead, that leaves little margin in a 3072 MiB image, so increase the size, for example:
>
> ```bash
> export ROOTFS_IMG_SIZE_MB=3900
> ```

> 💡 The image size does not limit the flashable package directly. The image is compressed before packaging, so the `adb sideload` size limit applies to the compressed zip, not to the image itself (see the warning in section [1.1](../12-twrp-flashable-zip/01-preparing-files.md) of the TWRP flashable zip chapter). The zip's size depends mainly on how much data is inside the image. In a test with the graphical environment, a 3900 MiB image was 764M after compressing with `gzip`. The image only has to stay clearly smaller than the USERDATA partition.

---

## 10.4. Creating the Image File

```bash
truncate -s "${ROOTFS_IMG_SIZE_MB}M" "$ROOTFS_IMG_PATH"
```

> 💡 `truncate` creates a sparse file - it reserves the given size, but the actual space used on the host's disk only grows as data is actually written, which happens in a moment, with `mke2fs -d`.

---

## 10.5. Creating the ext4 Filesystem and Copying the Contents

The e2fsprogs tools extracted from the package in section 1.5 are in the directory set in `env.sh` as `E2FSPROGS_DIR`. Create the filesystem and copy the rootfs contents into it:

```bash
"$E2FSPROGS_DIR/mke2fs" -t ext4 -L "$ROOTFS_LABEL" -d "$ROOTFS_ROOT_DIR" "$ROOTFS_IMG_PATH"
```

> 💡 **This is the only copying step in this chapter!** The `-d "$ROOTFS_ROOT_DIR"` flag does two things at once, in a single command: it creates the ext4 filesystem **and** copies the entire contents of the `$ROOTFS_ROOT_DIR` directory into it - together with each file's owner, permissions, and extended attributes (`xattr`), exactly as they are now in the directory. There's no need for any separate `cp`/`rsync` after this command - the verification in section 10.6 checks exactly the result of this one `mke2fs -d`, nothing else gets copied along the way.

> ⚠️ **WARNING!** We use `mke2fs` from the `galaxy-a6-e2fsprogs` package built in chapter [5. Dependencies for Building the e2fsprogs Toolset](../05-e2fsprogs-ext4-tools/01-e2fsprogs-build-dependencies.md) (extracted in section 1.5), not the host distribution's version - this isn't just caution "just in case". The Stage 1 initramfs (`src/initramfs/init` in the project's main repository) automatically runs `e2fsck -p` on the root filesystem at **every** boot, and this is the exact same `e2fsck` binary, built in chapter 5, that goes into the initramfs (chapter [6. Initial RAM Filesystem (initramfs)](../06-initramfs/01-stage1-directory-structure.md), chapter 2). If `mke2fs` from a newer host version enabled some ext4 feature by default that this particular `e2fsck` doesn't recognize, `init` would treat this as a serious error and you'd land in `emergency_shell` at every boot - this is why we build `rootfs.img` with the same version of `mke2fs` that comes from the same build as the `e2fsck` in the initramfs, not the host's own. This is an ARM64 binary (`static-pie`), run on the x86-64 host through the same `qemu-user-static`/`binfmt_misc` mechanism as the entire chroot session (chapter [2. ARM64 Emulation on the Build Host](../01-build-environment-setup/02-arm64-emulation-on-build-host.md) of the build environment setup part).

Example, correct output of the above command:

```
root@builder:/home/galaxy-a6-linux/galaxy-a6-linux# "$E2FSPROGS_DIR/mke2fs" -t ext4 -L "$ROOTFS_LABEL" -d "$ROOTFS_ROOT_DIR" "$ROOTFS_IMG_PATH"
mke2fs 1.47.4 (6-Mar-2025)
Discarding device blocks: done
Creating filesystem with 786432 4k blocks and 196608 inodes
Filesystem UUID: ddf4e2b4-2da7-4062-a2be-d2619d671cd8
Superblock backups stored on blocks:
        32768, 98304, 163840, 229376, 294912

Allocating group tables: done
Writing inode tables: done
Creating journal (16384 blocks): done
Copying files into the device: done
Writing superblocks and filesystem accounting information: done

root@builder:/home/galaxy-a6-linux/galaxy-a6-linux#
```

`-L "$ROOTFS_LABEL"` sets the filesystem label to the same value that the Stage 1 initramfs's `resolve_root_device()` (chapter [2. Fetching and Verifying the Arch Linux ARM Base Image](02-fetching-and-verifying-base-image.md)) and the entry in `/etc/fstab` (chapter [6. System Configuration in the chroot](06-system-configuration-in-chroot.md), section 6.8) look for.

---

## 10.6. Verifying the Image

Checking the filesystem's own integrity:

```bash
"$E2FSPROGS_DIR/e2fsck" -fn "$ROOTFS_IMG_PATH"
```

Just like with `mke2fs` above - we use the same `e2fsck` binary here that goes into the Stage 1 initramfs and actually checks this filesystem at every boot, not the host distribution's version.

Example, correct output of the above command (no errors reported):

```
root@builder:/home/galaxy-a6-linux/galaxy-a6-linux# "$E2FSPROGS_DIR/e2fsck" -fn "$ROOTFS_IMG_PATH"
e2fsck 1.47.4 (6-Mar-2025)
Pass 1: Checking inodes, blocks, and sizes
Pass 2: Checking directory structure
Pass 3: Checking directory connectivity
Pass 4: Checking reference counts
Pass 5: Checking group summary information
linux-rootfs: 45974/196608 files (0.1% non-contiguous), 304351/786432 blocks

root@builder:/home/galaxy-a6-linux/galaxy-a6-linux#
```

> 💡 `-f` forces a full check, even though `mke2fs` marks a freshly created filesystem as "clean" (without it, `e2fsck` wouldn't do anything). `-n` is the read-only variant - it answers "no" to every repair prompt, so if something is actually wrong, you'll see it in the output, instead of `e2fsck` modifying anything.

Checking that ownership, permissions, and extended attributes survived the copy by `mke2fs -d` in section 10.5 - using `newuidmap` as an example, which has a real `security.capability` in your rootfs (the `newuidmap`/`newgidmap` tool from the `shadow`/`util-linux` package uses a capability instead of the `setuid` bit, so regular users can map UIDs in their own namespaces):

```bash
mkdir -p /tmp/rootfs-img-check
mount -o loop "$ROOTFS_IMG_PATH" /tmp/rootfs-img-check
getfattr -d -m - /tmp/rootfs-img-check/usr/bin/newuidmap
ls -la /tmp/rootfs-img-check/usr/bin/newuidmap
umount /tmp/rootfs-img-check
rmdir /tmp/rootfs-img-check
```

Example, correct output of the above commands:

```
root@builder:/home/galaxy-a6-linux/galaxy-a6-linux# mkdir -p /tmp/rootfs-img-check

root@builder:/home/galaxy-a6-linux/galaxy-a6-linux# mount -o loop "$ROOTFS_IMG_PATH" /tmp/rootfs-img-check

root@builder:/home/galaxy-a6-linux/galaxy-a6-linux# getfattr -d -m - /tmp/rootfs-img-check/usr/bin/newuidmap
getfattr: Removing leading '/' from absolute path names
# file: tmp/rootfs-img-check/usr/bin/newuidmap
security.capability=0sAQAAAoAAAAAAAAAAAAAAAAAAAAA=

root@builder:/home/galaxy-a6-linux/galaxy-a6-linux# ls -la /tmp/rootfs-img-check/usr/bin/newuidmap
-rwxr-xr-x 1 root root 71464 Nov 29 13:21 /tmp/rootfs-img-check/usr/bin/newuidmap

root@builder:/home/galaxy-a6-linux/galaxy-a6-linux# umount /tmp/rootfs-img-check

root@builder:/home/galaxy-a6-linux/galaxy-a6-linux# rmdir /tmp/rootfs-img-check

root@builder:/home/galaxy-a6-linux/galaxy-a6-linux#
```

> 💡 The `getfattr: Removing leading '/' from absolute path names` line is just an informational `getfattr` message (it always appears when an absolute path is given) - not an error, you can ignore it.

The `security.capability` value and the owner/permissions should be identical to what you see in `$ROOTFS_ROOT_DIR/usr/bin/newuidmap`.

---

## 10.7. Restoring the Image File's Owner

You performed this entire part, from chapter 3 (`sudo -s`) on, as root, so `$ROOTFS_IMG_PATH` belongs to root too, even though nothing in further work with this file (moving it, committing it, flashing it) requires that. We give it back to the user who started the root session:

```bash
chown "$SUDO_UID:$SUDO_GID" "$ROOTFS_IMG_PATH"
ls -la "$ROOTFS_IMG_PATH"
```

Example, correct output (here with the example username `galaxy-a6-linux`, as in other parts of this documentation):

```
root@builder:/home/galaxy-a6-linux/galaxy-a6-linux# chown "$SUDO_UID:$SUDO_GID" "$ROOTFS_IMG_PATH"

root@builder:/home/galaxy-a6-linux/galaxy-a6-linux# ls -la "$ROOTFS_IMG_PATH"
-rw-r--r-- 1 galaxy-a6-linux galaxy-a6-linux 3221225472 Dec  6 22:41 /home/galaxy-a6-linux/galaxy-a6-linux/build/rootfs/rootfs.img

root@builder:/home/galaxy-a6-linux/galaxy-a6-linux#
```

> 💡 This only concerns `rootfs.img` - the output files of the other parts of this project (the kernel, BusyBox, e2fsprogs, the boot image) were built as a regular user from the very start, so this problem doesn't affect them.

**If `e2fsck` reported no errors, the `xattr`/ownership match the original, and the file now has the correct owner - the contents of `rootfs.img` are correct. The file itself, however, still only sits in `$ROOTFS_BUILD_DIR`, the working directory, not in `out/` together with the other output files from the other parts - we move it there in the next chapter.**
