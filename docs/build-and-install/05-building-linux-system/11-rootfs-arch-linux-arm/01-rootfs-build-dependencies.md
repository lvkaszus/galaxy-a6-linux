# 1. Dependencies for Building the Rootfs Image

## 1.1. Introduction

Unlike all the previous parts of this documentation, this chapter isn't about compiling from source - **the rootfs is created by unpacking a ready-made, official Arch Linux ARM (ALARM) base image for the aarch64 architecture, and then configuring it in a chroot**, directly on your build machine. For this process, regardless of your host's architecture (most likely x86-64), you need to be able to run native ARM64 binaries (including `pacman` itself from the base image) - this is made possible by `qemu-user-static` together with the Linux kernel's `binfmt_misc` mechanism, which you installed and verified in chapter [2. ARM64 Emulation on the Build Host](../01-build-environment-setup/02-arm64-emulation-on-build-host.md) of the build environment setup part.

> ⚠️ **WARNING!**
>
> This chapter only covers dependencies needed on the **build host** (your computer). Dependencies inside the chroot itself (e.g. `gnupg`, required by `pacman-key`) are already part of the ALARM base image and will be covered in the chapter on system configuration in the chroot.

To compile the kernel, BusyBox, and e2fsprogs, we used the musl cross-toolchain - it isn't needed here. The ALARM base image already contains ready-made, compiled ARM64 binaries, which we run directly on the host thanks to `qemu-user-static`, instead of compiling anything.

---

## 1.2. Overview of the Individual Dependencies

| Package / Dependency     | What it's for                                                                                                                                                                                                       |
| ------------------------| -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `bsdtar` (package `libarchive-tools` / `libarchive`) | Unpacks the ALARM base image archive while preserving extended attributes (`xattrs`), ACLs, and numeric owner IDs (`--numeric-owner`) - this is the tool officially recommended by the Arch Linux ARM project for this purpose. |
| `getfattr` (package `attr`) | Reads extended file attributes (`xattrs`). We use it to check that `security.capability`-type permissions (e.g. on `newuidmap`) survived unpacking the base image (chapter [3. Unpacking the Base Image](03-unpacking-base-image.md)) and made it into the finished `rootfs.img` image (chapter [10. Building the rootfs.img Image](10-building-rootfs-img.md)). |
| `gpg` (package `gnupg` / `gnupg2`) | Verifies the GPG signature of the ALARM base image (chapter [2. Fetching and Verifying the Base Image](02-fetching-and-verifying-base-image.md)). |

> 💡 **Important!**
>
> **Why `bsdtar` specifically, and not plain, native `tar` (GNU tar)?**
>
> The official Arch Linux ARM project website specifically recommends `bsdtar` (from the `libarchive` package) for unpacking the base image, in order to preserve extended attributes and ACLs - the command given there is `bsdtar -xpf ArchLinuxARM-aarch64-latest.tar.gz -C mountpoint`. In this documentation we add `--numeric-owner --xattrs --acls` to it explicitly, even though `-p` in newer versions of `bsdtar` already tries to restore these attributes on its own - the explicit flags don't change the end result, but they remove the dependency on a particular version's default configuration and clearly show what exactly is meant to be preserved. We're sticking to the proven, official unpacking method here, just spelled out explicitly.

> 💡 **Important!**
>
> **Why don't we use `arch-install-scripts` (`arch-chroot`, `pacstrap`)?**
>
> These tools (available natively on Arch Linux; for other distributions you'd have to install them from a separate source) automate mounting `/proc`, `/sys`, `/dev`, and entering the chroot with a single command. In this documentation, we prefer to spell out these steps manually, with individual `mount` commands - this way you can see exactly what's being mounted and from where, which matters directly when safely unmounting the chroot later (see chapter [9. Leaving and Safely Unmounting the chroot](09-leaving-and-safely-unmounting-chroot.md)). It's also the only approach guaranteed to be portable across all the host distributions supported in this documentation.

> 💡 **Important!**
>
> Dependencies like `wget`/`curl`, needed to download the base image in the next chapter, were already installed in an earlier part of this documentation (see chapter [1. Dependencies for Building the Linux Kernel](../02-linux-kernel/01-kernel-build-dependencies.md)) and aren't repeated here.

> 💡 **Important!**
>
> **Why isn't `e2fsprogs` listed here as a host dependency?**
>
> `mke2fs`, `e2fsck`, and `debugfs`, needed at the end of this part to assemble and verify the `rootfs.img` image (chapters [10. Building the rootfs.img Image](10-building-rootfs-img.md) and [12. Verifying the Collected Files](12-verifying-collected-files.md)), don't come from your host's package manager. We take them from the `galaxy-a6-e2fsprogs` package built in chapter [5. Dependencies for Building the e2fsprogs Toolset](../05-e2fsprogs-ext4-tools/01-e2fsprogs-build-dependencies.md) (section 1.5 below). This is the same version of `e2fsck` that goes into the Stage 1 initramfs and actually checks the `rootfs.img` filesystem at every device boot - it has to be identical to the one that created it, to avoid a situation where a newer host's `mke2fs` enables by default some ext4 filesystem feature that an older `e2fsck` on the device doesn't recognize. These are ARM64 binaries, which run on the host thanks to the emulation from chapter 2 of the build environment setup part.

---

## 1.3. Installing Dependencies

<details markdown="1" open>
<summary><strong>Debian</strong></summary>

```bash
sudo apt update

sudo apt install -y libarchive-tools attr gnupg
```

</details>

<details markdown="1">
<summary><strong>Ubuntu</strong></summary>

```bash
sudo apt update

sudo apt install -y libarchive-tools attr gnupg
```

</details>

<details markdown="1">
<summary><strong>Fedora</strong></summary>

```bash
sudo dnf install -y bsdtar attr gnupg2
```

</details>

<details markdown="1">
<summary><strong>Arch Linux</strong></summary>

```bash
sudo pacman -Syu --needed libarchive attr gnupg
```

</details>

---

## 1.4. Verifying the Installed Tools

After installing the dependencies, let's check the versions of all three tools:

```bash
bsdtar --version
getfattr --version
gpg --version | head -n 1
```

Example, correct output (version numbers may differ):

```
galaxy-a6-linux@builder:~/galaxy-a6-linux$ bsdtar --version
bsdtar 3.8.11 - libarchive 3.8.11 zlib/1.4 liblzma/5.8.4 bz2lib/1.0.8 liblz4/1.11.1 libzstd/1.6.0 libxml2/2.15.4 openssl/4.1.0 libb2/bundled libacl/2.4.0

galaxy-a6-linux@builder:~/galaxy-a6-linux$ getfattr --version
getfattr 2.6.0

galaxy-a6-linux@builder:~/galaxy-a6-linux$ gpg --version | head -n 1
gpg (GnuPG) 2.4.9

galaxy-a6-linux@builder:~/galaxy-a6-linux$
```

You already checked the ARM64 emulator (`qemu-user` with `binfmt_misc`) in chapter [2. ARM64 Emulation on the Build Host](../01-build-environment-setup/02-arm64-emulation-on-build-host.md) of the build environment setup part. If you've rebooted your computer since then, you can quickly confirm the interpreter is still registered: `cat /proc/sys/fs/binfmt_misc/qemu-aarch64` should start with the word `enabled`.

---

## 1.5. The e2fsprogs Tools from the Package

Extract the five executable files from the `galaxy-a6-e2fsprogs` package into a directory under `build/`. When unpacking, use `-p` to preserve permissions:

```bash
mkdir -p build/e2fsprogs-host
bsdtar -xpf out/pacman/galaxy-a6-e2fsprogs-*.pkg.tar.zst -C build/e2fsprogs-host usr
ls -l build/e2fsprogs-host/usr/lib/galaxy-a6/stage1/root/sbin/
```

Example, correct output:

```
galaxy-a6-linux@builder:~/galaxy-a6-linux$ ls -l build/e2fsprogs-host/usr/lib/galaxy-a6/stage1/root/sbin/
total 2684
-rwxr-xr-x 1 galaxy-a6-linux galaxy-a6-linux 619056 Dec  6 20:32 debugfs
-rwxr-xr-x 1 galaxy-a6-linux galaxy-a6-linux 406056 Dec  6 20:32 dumpe2fs
-rwxr-xr-x 1 galaxy-a6-linux galaxy-a6-linux 703440 Dec  6 20:32 e2fsck
-rwxr-xr-x 1 galaxy-a6-linux galaxy-a6-linux 510032 Dec  6 20:32 mke2fs
-rwxr-xr-x 1 galaxy-a6-linux galaxy-a6-linux 497160 Dec  6 20:32 tune2fs

galaxy-a6-linux@builder:~/galaxy-a6-linux$
```

In the following chapters of this part, we call these files by their full path, `build/e2fsprogs-host/usr/lib/galaxy-a6/stage1/root/sbin/<tool>`. If needed, check that they run through the emulator:

```bash
build/e2fsprogs-host/usr/lib/galaxy-a6/stage1/root/sbin/mke2fs -V
```

```
galaxy-a6-linux@builder:~/galaxy-a6-linux$ build/e2fsprogs-host/usr/lib/galaxy-a6/stage1/root/sbin/mke2fs -V
mke2fs 1.47.4 (6-Mar-2025)
	Using EXT2FS Library version 1.47.4

galaxy-a6-linux@builder:~/galaxy-a6-linux$
```

---

## 1.6. Verifying the Required Kernel Configuration Options

This rootfs is meant to work with your own kernel from chapter [2. Linux Kernel](../02-linux-kernel/01-kernel-build-dependencies.md), not with the `linux-aarch64` kernel from the ALARM repositories (we remove the latter in chapter [5. Updating the System and Installing Packages in the chroot](05-updating-system-and-installing-packages-in-chroot.md), section 5.4). Before going further, check in your kernel's configuration (the `.config` file in the build directory, see chapter [4. Linux Kernel Configuration and Build](../02-linux-kernel/04-kernel-configuration-and-build.md)) whether it has the options required by this part of the documentation enabled:

```bash
grep -E "CONFIG_SECURITY_LANDLOCK=|CONFIG_LSM=|CONFIG_FW_LOADER_COMPRESS=|CONFIG_FW_LOADER_COMPRESS_ZSTD=|CONFIG_EXT4_FS=" build/kernel/.config
```

Example, correct output of the above command:

```
galaxy-a6-linux@builder:~/galaxy-a6-linux$ grep -E "CONFIG_SECURITY_LANDLOCK=|CONFIG_LSM=|CONFIG_FW_LOADER_COMPRESS=|CONFIG_FW_LOADER_COMPRESS_ZSTD=|CONFIG_EXT4_FS=" build/kernel/.config
CONFIG_FW_LOADER_COMPRESS=y
CONFIG_FW_LOADER_COMPRESS_ZSTD=y
CONFIG_EXT4_FS=y
CONFIG_SECURITY_LANDLOCK=y
CONFIG_LSM="landlock,lockdown,yama,loadpin,safesetid,ipe,bpf"

galaxy-a6-linux@builder:~/galaxy-a6-linux$
```

> 💡 The order of the lines in `grep`'s output follows the order of the options in the `.config` file itself, not the order of the patterns given in the command - this is normal `grep` behavior and has no significance here.

| Option                                | What it's needed for                                                                                                                                                         |
| ---------------------------------------| ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `CONFIG_SECURITY_LANDLOCK=y`         | The file download sandbox in `pacman` 7 and later - without it, `pacman` on the target **device** (not the build host, see section 5.3 of chapter [5. Updating the System and Installing Packages in the chroot](05-updating-system-and-installing-packages-in-chroot.md)) won't be able to install any package. |
| `CONFIG_LSM=` (with `landlock` in the list) | `CONFIG_SECURITY_LANDLOCK=y` alone isn't enough - Landlock also has to be added to the list of active LSM modules in `CONFIG_LSM`, otherwise it's compiled in but inactive.          |
| `CONFIG_FW_LOADER_COMPRESS=y`        | The `linux-firmware` packages in Arch Linux ARM distribute firmware in compressed form, not raw. Of the whole set, we only keep `linux-firmware-realtek` in the rootfs (useful for devices connected via USB OTG, see chapter [8. Removing Unneeded Packages and Files](08-removing-unneeded-packages-and-files.md), section 8.8), and the kernel has to be able to load compressed files.                              |
| `CONFIG_FW_LOADER_COMPRESS_ZSTD=y`   | The specific compression algorithm `linux-firmware` uses - `CONFIG_FW_LOADER_COMPRESS=y` alone, without this option, doesn't cover zstd.                                              |
| `CONFIG_EXT4_FS=y`                   | The filesystem of the `rootfs.img` image (see chapter [10. Building the rootfs.img Image](10-building-rootfs-img.md)) - it has to be built into the kernel (`y`), not as a module (`m`), because the ext4 modules themselves sit on... an ext4 filesystem, which the kernel can't yet mount. |

> ⚠️ **WARNING!** If any of the above options is missing (or `CONFIG_EXT4_FS` is set to `m` instead of `y`), **stop here** - go back to chapter [2. Linux Kernel](../02-linux-kernel/01-kernel-build-dependencies.md), add the missing options to `.config`, and rebuild the kernel before moving on to building the rootfs. The following chapters assume all these options are already present.

**If all the tools from sections 1.4 and 1.5 returned their version without errors, and all the kernel options from the table above are confirmed - the environment is ready for the next step, which is fetching and verifying the Arch Linux ARM base image.**
