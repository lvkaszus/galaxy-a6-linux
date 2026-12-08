# 1. Stage 1 Directory Structure

## 1.1. Introduction

After booting, the kernel unpacks a small, temporary filesystem into RAM, i.e. the **Stage 1 initramfs**. It runs the `/init` script from it, which locates the main system partition, checks it with the `e2fsck` program, mounts it and hands control over to the system stored on it (this is described in chapter 2 of this part). In this project the initramfs consists of **components supplied by separate packages**:

| Package                | What does it supply to the Stage 1 tree?                                                                |
| ----------------------| ---------------------------------------------------------------------------------------------------|
| `galaxy-a6-busybox`   | the static `busybox` in `/bin` (chapter [4. BusyBox Shell Utilities](../04-busybox-shell-utilities/01-busybox-build-dependencies.md)) |
| `galaxy-a6-e2fsprogs` | the static `e2fsck`, `mke2fs`, `tune2fs`, `debugfs` and `dumpe2fs` in `/sbin` (chapter [5. e2fsprogs ext4 Filesystem Tools](../05-e2fsprogs-ext4-tools/01-e2fsprogs-build-dependencies.md)) |
| `galaxy-a6-stage1`    | the `init`, `init_functions` and `stage1_config` scripts and the skeleton of empty directories (this part)  |

All three install their files into one shared directory, **`/usr/lib/galaxy-a6/stage1/root/`**, laid out the way they're meant to end up in an empty filesystem. The finished initramfs archive is only created after the packages are installed (in the chroot during the rootfs build, and on the device), when the boot image updater packs the contents of this directory (chapter [9. Boot Image](../09-boot-image/01-boot-image-components.md)). This way you can update each component with a separate package, and the boot image is assembled from whatever is currently installed.

> 💡 **Important!** This part **does not compile any code**: the `galaxy-a6-stage1` package contains only shell scripts and empty directories, so it's an `any` package and builds without `CARCH=aarch64`.

> 💡 **Important!** The `root/` directory mirrors the root filesystem (`/`) the way the `init` process sees it right after booting: `.../root/bin` becomes the `/bin` directory on the device, `.../root/dev` becomes `/dev`, and so on.

---

## 1.2. Required Directories

The `galaxy-a6-stage1` package creates the following directories:

| Directory    | What is it for?                                                                                                                                                                                          |
| ------------| ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| `/bin`     | BusyBox. Symbolic links to its applets (`ls`, `mount`, etc.) are created by the `init` script itself on every boot with the `/bin/busybox --install -s /bin` command.                                           |
| `/sbin`    | The static e2fsprogs executables. Traditionally "administrative" tools, hence the separation from `/bin`.                                                                                              |
| `/dev`     | Mount point for `devtmpfs`, mounted by `mount_core_filesystems()` at the start of `init`.                                                                                                            |
| `/proc`    | Mount point for `proc` (among other things the source of `/proc/cmdline`, read by `parse_kernel_cmdline()`).                                                                                                    |
| `/sys`     | Mount point for `sysfs`.                                                                                                                                                                                |
| `/run`     | Mount point for `tmpfs` holding runtime environment data (the standard location for working files).                                                                                                          |
| `/sysroot` | Target mount point for the device's main filesystem, and then the target of `switch_root`, which hands control over to Stage 2.                                                                         |
| `/tmp`     | Working space for the duration of Stage 1 (including the DHCP server's lease file and `pidfile`). It has `1777` permissions (with the sticky bit), as in any system.                                              |
| `/etc`     | The place where `start_dhcp_server()` writes the DHCP server's `/etc/udhcpd.conf` file during boot.                                                                                                 |
| `/lib`     | Reserved for possible early loading of kernel modules. No Stage 1 script currently uses it.                                                                                                 |
| `/boot`    | Reserved for compatibility with the standard directory layout. No Stage 1 script currently uses it.                                                                                               |

The two additional mount points, `/config` (ConfigFS for USB Gadget configuration) and `/dev/pts`, are created by the `init` script itself at boot time, so they are not included in the package.

> ⚠️ **WARNING!** There is no `/lib` with shared libraries in Stage 1. Unlike a typical initramfs built with `mkinitcpio` or `dracut` (with dynamically linked binaries), all executables in this project, BusyBox and e2fsprogs, are **fully static**.

> 💡 **Important!** This project deliberately does **not** use the "UsrMerge" layout (`/bin` and `/sbin` as links to `/usr/bin` and `/usr/sbin`). In such a small environment, unpacked atomically from a single archive, this would achieve nothing and would only add a level of nesting. `/bin` and `/sbin` are plain directories.

---

**You now know the Stage 1 directory layout. Time to learn about the scripts that run inside it.**
