# 1. Building and Booting the System

This chapter shows how the project's individual pieces come together into a single path: from building the kernel on your computer, through assembling and flashing the boot image, all the way to logging into the running phone. You'll find the build details for each piece in the corresponding chapters of [Build and install](../build-and-install/02-device-identification.md); here there's just a map of how they connect.

## 1.1. From Build to a Working Phone

<div class="flow-grid">
  <div class="flow-row flow-row-3">
    <div class="flow-tile">Kernel + Stage 1 initramfs<br>(BusyBox, e2fsprogs, init scripts)</div>
    <div class="flow-tile">boot.img<br>(mkbootimg + pacman hook)</div>
    <div class="flow-tile">Flashed to BOOT,<br>bootloader starts the kernel</div>
  </div>
  <div class="flow-row flow-row-3">
    <div class="flow-tile">Stage 1: init looks for the<br>linux-rootfs partition, checks it with e2fsck, mounts it</div>
    <div class="flow-tile">switch_root: Stage 2<br>Arch Linux ARM on USERDATA</div>
    <div class="flow-tile">System ready,<br>console, SSH, optionally GUI</div>
  </div>
</div>

1. The Linux kernel (part [5. Building the Linux System](../build-and-install/05-building-linux-system/02-linux-kernel/01-kernel-build-dependencies.md), the chapter on the kernel) is built together with the Stage 1 initramfs - a minimal boot environment made of custom `init`/`init_functions` scripts and static BusyBox and e2fsprogs tools (chapters [4. BusyBox](../build-and-install/05-building-linux-system/04-busybox-shell-utilities/01-busybox-build-dependencies.md) and [5. e2fsprogs](../build-and-install/05-building-linux-system/05-e2fsprogs-ext4-tools/01-e2fsprogs-build-dependencies.md)).
2. `mkbootimg` (chapter [8. mkbootimg-osm0sis](../build-and-install/05-building-linux-system/08-mkbootimg-osm0sis/01-mkbootimg-osm0sis-build-dependencies.md)) merges the kernel, Device Tree files, and Stage 1 initramfs into a single `boot.img` image. On the phone, the same step is performed by the `galaxy-a6-update-bootimg` script, called automatically by a `pacman` hook after a kernel or Stage 1 update (chapter [9. Boot Image](../build-and-install/05-building-linux-system/09-boot-image/01-boot-image-components.md)).
3. The finished `boot.img` lands on the phone's `BOOT` partition (part [6. Flashing the System to the Phone](../build-and-install/06-flashing-the-system/01-preparing-device-for-flashing.md)). Samsung's bootloader loads the kernel from it and starts it with its own, predetermined command line (part [System administration](../system-administration/01-overview.md), the chapter on changing the Stage 1 configuration - it also explains why the cmdline from `boot.img` never reaches the kernel).
4. The kernel starts Stage 1: the `init` script looks for the root partition (by default, by the `linux-rootfs` label), checks its filesystem with `e2fsck`, and mounts it at `/sysroot` (chapter [6. Initramfs](../build-and-install/05-building-linux-system/06-initramfs/01-stage1-directory-structure.md)).
5. `init` performs a `switch_root` into Stage 2 - the full Arch Linux ARM system built and flashed onto the `USERDATA` partition (chapter [11. Arch Linux ARM Rootfs](../build-and-install/05-building-linux-system/11-rootfs-arch-linux-arm/01-rootfs-build-dependencies.md)). `systemd` takes over from there.
6. The system is ready to use - logging in locally on the console or over SSH, optionally also through a lightweight graphical environment (section [5.8](../build-and-install/05-building-linux-system/11-rootfs-arch-linux-arm/05-updating-system-and-installing-packages-in-chroot.md#58-optional-graphical-environment) of part [5. Building the Linux System](../build-and-install/05-building-linux-system/02-linux-kernel/01-kernel-build-dependencies.md)), networking over WiFi or USB, and the rest just like on regular Arch Linux (part [System administration](../system-administration/01-overview.md)).

## 1.2. Phone Partitions

| Partition | What's On It |
| -------- | ---------------- |
| `BOOT` | `boot.img`: the kernel, Device Tree files (`DTBH`), and the Stage 1 initramfs, assembled together by `mkbootimg`. |
| `RECOVERY` | TWRP, used to flash the built system onto the `USERDATA` partition. |
| `USERDATA` | The actual system, i.e. Stage 2: the full Arch Linux ARM rootfs on a partition labeled `linux-rootfs`. |
| `EFS` | The factory partition holding data specific to the individual device unit (including the IMEI and the real WiFi MAC address). The project only ever **reads** from it - `patch-wifi-mac.service` (section [6.9](../build-and-install/05-building-linux-system/11-rootfs-arch-linux-arm/06-system-configuration-in-chroot.md#69-enabling-services) of part [5. Building the Linux System](../build-and-install/05-building-linux-system/02-linux-kernel/01-kernel-build-dependencies.md)) reads the real WiFi card MAC address from there, instead of the generic one from NVRAM. Nothing is ever written or overwritten here. |

## 1.3. The Boot Image Format, as Samsung Designed It

Before the kernel can even start running, Samsung's bootloader (`S-Boot`) has to boot it from `boot.img`. The format of this image is the basic, classic Android format (`header_version = 0`, magic `ANDROID!`) extended by Samsung with its own additions, specific to this SoC family:

- **The kernel must be a raw, uncompressed `Image` file.** `S-Boot` can't decompress it itself - hence the requirement to build with `KBUILD_IMAGE=arch/arm64/boot/Image`, rather than the default `Image.gz` (chapter [1. Boot Image Components](../build-and-install/05-building-linux-system/09-boot-image/01-boot-image-components.md)).
- **Each component lands at a predetermined address in memory** (the kernel at `0x10008000`, the ramdisk at `0x11000000`), baked into the image header as offsets relative to a base address - `S-Boot` copies them there before handing control to the kernel.
- **The Device Tree doesn't go into the image as a single `.dtb` file, but as Samsung's own format: `DTBH`.** This is a container into which `dtbtool-exynos` (a fork of a tool from the Qualcomm world, adapted for Exynos, chapter [7. dtbtool-exynos](../build-and-install/05-building-linux-system/07-dtbtool-exynos/01-dtbtool-exynos-build-dependencies.md)) can fit multiple `.dtb` files at once, each tagged with `model_info-chip`, `model_info-hw_rev`, and `model_info-hw_rev_end` properties read from it. `S-Boot` detects the mainboard's hardware revision and picks the matching `.dtb` from the `DTBH` itself - letting a single firmware support several PCB variants of the same phone model. This project puts only one file into its `DTBH` (`exynos7870-a6lte.dtb`), since it only supports this one variant.
- **The `BOOT` partition is exactly 32 MiB and not a byte more** - the image has to fit into it entirely, there's no dynamic expansion of any kind.
- **The `cmdline` field in the header exists, but `S-Boot` doesn't read it.** Confirmed directly on the phone (part [System administration](../system-administration/04-changing-stage1-configuration.md)): the bootloader always injects its own, much longer cmdline into the kernel, full of `androidboot.*` and `sec_debug.*` parameters from this device's stock Android, completely ignoring whatever `mkbootimg` wrote there. This happens at the bootloader level, before the kernel even starts running - it can't be worked around with any kernel configuration, including this project's own `CONFIG_CMDLINE_FORCE=y` (described in chapter [9. Boot Image](../build-and-install/05-building-linux-system/09-boot-image/02-boot-image-parameters.md)): that option only makes the kernel ignore whatever it's given from outside and always use its compiled-in command line - but since `boot.img`'s `cmdline` never reaches the kernel anyway (the bootloader swaps it out along the way), `CONFIG_CMDLINE_FORCE` doesn't matter here either way.

A full description of all the fields and their values is in chapter [2. Boot Image Parameters](../build-and-install/05-building-linux-system/09-boot-image/02-boot-image-parameters.md).

## 1.4. Why Booting Happens in Multiple Stages

### The Problem: 32 MiB Isn't Enough for the Whole System

The `BOOT` partition is exactly **32 MiB** (33,554,432 bytes, section 1.3) - a limit inherited from the stock Android, since this partition only ever held a small boot image (kernel + a short-lived Android `ramdisk`), never the whole system. For comparison, this project's own filesystem image alone (`rootfs.img`) is **exactly 3 GiB** (3,221,225,472 bytes - a figure from the logs in chapter [4. Flashing the System to the USERDATA Partition](../build-and-install/06-flashing-the-system/04-flashing-system-to-userdata-partition.md)), which is exactly 96 times larger than would fit on `BOOT`, even without the kernel or anything else. The whole of Arch Linux ARM with all its packages **physically has no chance of fitting** on this partition.

So it's written somewhere else: on the **`USERDATA`** partition, which is **~23.4 GiB** (25,153,241,088 bytes). This is Android's factory `/data` partition, enormous compared to `BOOT`, because on the stock system it held all the apps and user data. Here, it holds the entire rootfs.

Stock Android has one more partition that might seem like a natural candidate: **`SYSTEM`** - where Android's own core system files used to live. However, it's only about **3-4 GB**, barely more than this project's own `rootfs.img` **already is** - it would quickly fill up after installing anything more. That's why the project doesn't bother splitting things across two partitions (e.g. `/` on `SYSTEM` and `/home` on `USERDATA`, as is sometimes done on computers) - the entire rootfs, without exception, lives only on `USERDATA`, which is the only one with any real spare room.

### The Solution: a Minimal Intermediate System That Just Hands Off Control

Since the kernel can only boot what fits on `BOOT`, and the actual filesystem lives somewhere completely different (`USERDATA`), something is needed in between - a system small enough to fit on `BOOT` along with the kernel, but capable enough to find, check, and mount `USERDATA`, and then hand control off to it. That's exactly what the **Stage 1 initramfs** does, and it's exactly the same job an initramfs has in any regular Linux distribution (e.g. `mkinitcpio`, `dracut`) - the only difference is the **reason**: usually an initramfs exists to decrypt a disk or assemble a RAID array before mounting root, but here? To work around a hard size limit on a single partition.

And here's the crux of why Stage 1 isn't just a convenience, but a **necessity**: even the **standard Arch Linux ARM initramfs** (`mkinitcpio`, the same one that normally boots the system straight from the root partition) is large enough that **it alone wouldn't fit on `BOOT` either**, despite being relatively small compared to the whole rootfs. The built Stage 2 image (chapter [7. Rebuilding the Stage 2 Initramfs](../build-and-install/05-building-linux-system/11-rootfs-arch-linux-arm/07-rebuilding-stage2-initramfs.md)) weighs in at **about 18.8 MiB** (19,709,439 bytes) - together with the kernel (about 22.9 MB) and the Device Tree file (about 0.04 MB), that would come to **about 41.7 MB, more than the entire `BOOT` partition** (32 MiB). That's why the standard Arch Linux initramfs doesn't go into `boot.img` - instead, a separate, much smaller Stage 1 (about 2.1 MB of compressed ramdisk) does - the only initramfs that actually fits on `BOOT` together with the kernel, with about 8 MB to spare (chapter [1. Boot Image Components](../build-and-install/05-building-linux-system/09-boot-image/01-boot-image-components.md)).

So booting has, in practice, **three** levels, not two - Stage 1 doesn't hand control straight to the actual system, but to a **second initramfs**, Stage 2:

| | Stage 1 | Stage 2 | The Actual System |
| - | ------- | ------- | ---------------- |
| Where it lives | inside `boot.img`, on the `BOOT` partition | an image file (`/boot/initramfs-galaxy-a6.img`) **on the `USERDATA` partition** | the same `rootfs.img` on `USERDATA`, about 3 GiB |
| What it is | custom, written from scratch for this project | a regular `mkinitcpio` initramfs, just like in a standard Arch Linux ARM install | full Arch Linux ARM: `systemd`, `pacman`, all the project's packages and regular ALARM packages |
| What it's made of | static BusyBox + static e2fsprogs + custom `init`/`init_functions` shell scripts (chapter [6. Initramfs](../build-and-install/05-building-linux-system/06-initramfs/01-stage1-directory-structure.md)) | dynamically linked, built on `systemd` (hooks `base systemd modconf kms keyboard sd-vconsole block filesystems fsck`) | a regular, fully installed operating system |
| Its only job | find the root partition, check it with `e2fsck`, mount it **read-only**, extract the Stage 2 image from it, and hand control off to it | load the rest of the kernel modules, mount the same partition **this time for writing**, and hand control further along | be the actual, working system |

### A Detailed Walkthrough

1. **Stage 1 is already in RAM before any disk driver is even needed.** `galaxy-a6-update-bootimg` packs the entire `/usr/lib/galaxy-a6/stage1/root/` tree into a `cpio` archive (`newc` format), compresses it with `gzip`, and inserts it straight into `boot.img` as the ramdisk (chapter [3. The galaxy-a6-update-bootimg Script](../build-and-install/05-building-linux-system/09-boot-image/03-galaxy-a6-update-bootimg-script.md)). `S-Boot` copies this ramdisk to the `RAMDISK_OFFSET` address (`0x11000000`) before the kernel even starts - the kernel unpacks it into memory by itself as its initial root, without touching any partition on the eMMC.
2. **Stage 1 has no shared libraries at all.** BusyBox and e2fsprogs are fully static (no `/lib` with `.so` files), so `init` can immediately run `busybox mount`, `e2fsck`, and so on, without a dynamic linker and without any mounted disk - everything it needs is already in RAM.
3. **`init` mounts `/proc`, `/sys`, `devtmpfs`, reads `/proc/cmdline`** (chapter [6. Initramfs](../build-and-install/05-building-linux-system/06-initramfs/01-stage1-directory-structure.md)), and only now, with access to `/dev`, looks for the partition labeled `linux-rootfs` on `USERDATA` (`blkid`), and checks it with `e2fsck`.
4. **The root partition is mounted at `/sysroot`, but strictly read-only** - Stage 1 has no intention of using it as the actual system, only of extracting the `/boot/initramfs-galaxy-a6.img` file from it (or the backup one, if the first attempt fails). This is a separate, regular initramfs generated by `mkinitcpio` while building the rootfs (chapter [7. Rebuilding the Stage 2 Initramfs](../build-and-install/05-building-linux-system/11-rootfs-arch-linux-arm/07-rebuilding-stage2-initramfs.md)) - it unpacks it into RAM and performs a `switch_root` into it.
5. **Only Stage 2 (dynamically linked, built on `systemd`) loads the rest of the kernel modules and itself mounts the same `USERDATA` partition a second time** - this time for writing, as the real, final root. This is the standard mechanism of every `mkinitcpio`/`dracut`-built initramfs, nothing specific to this project: Stage 1 only exists to get there.
6. Stage 2 hands control further on to `systemd`, now already running from the real, writable rootfs - from this point on, the phone is a regular, working system, and both initramfses (Stage 1 and Stage 2) stop existing, freeing the memory they occupied.

If both Stage 2 images (`primary` and `fallback`) fail, Stage 1 tries to boot the system straight from `/sysroot` with no Stage 2 at all (`plain`) - a full description of this and of the emergency shell is in chapter [6. Initramfs](../build-and-install/05-building-linux-system/06-initramfs/02-stage1-scripts.md).

## 1.5. Project Packages

Everything specific to this phone is packaged as `pacman` packages, installed with a single command (`pacman -U`), both in the chroot during the build and later on the running phone during updates.

| Package | What It Contains | Where It's Described |
| ------ | ---------- | -------------- |
| `galaxy-a6` | The kernel, modules, and Device Tree files. | [5. The galaxy-a6 Kernel Package](../build-and-install/05-building-linux-system/02-linux-kernel/05-galaxy-a6-kernel-package.md) |
| `galaxy-a6-busybox` | Static BusyBox for Stage 1. | [3. The galaxy-a6-busybox Package](../build-and-install/05-building-linux-system/04-busybox-shell-utilities/03-galaxy-a6-busybox-package.md) |
| `galaxy-a6-e2fsprogs` | Static e2fsprogs tools for Stage 1. | [3. The galaxy-a6-e2fsprogs Package](../build-and-install/05-building-linux-system/05-e2fsprogs-ext4-tools/03-galaxy-a6-e2fsprogs-package.md) |
| `galaxy-a6-stage1` | The `init` scripts and the Stage 1 directory skeleton. | [4. The galaxy-a6-stage1 Package](../build-and-install/05-building-linux-system/06-initramfs/04-galaxy-a6-stage1-package.md) |
| `galaxy-a6-dtbtool-exynos` | The tool that merges Device Tree files into a single DTBH image. | [3. The galaxy-a6-dtbtool-exynos Package](../build-and-install/05-building-linux-system/07-dtbtool-exynos/03-galaxy-a6-dtbtool-exynos-package.md) |
| `galaxy-a6-mkbootimg` | `mkbootimg` and `unpackbootimg`. | [3. The galaxy-a6-mkbootimg Package](../build-and-install/05-building-linux-system/08-mkbootimg-osm0sis/03-galaxy-a6-mkbootimg-package.md) |
| `galaxy-a6-bootimg` | The updater and pacman hook that assembles the boot image. | [5. The galaxy-a6-bootimg Package](../build-and-install/05-building-linux-system/09-boot-image/05-galaxy-a6-bootimg-package.md) |
| `galaxy-a6-firmware` | Four WiFi and Bluetooth firmware files. | [2. The WiFi and Bluetooth Firmware Package](../build-and-install/05-building-linux-system/10-system-packages/02-wifi-bluetooth-firmware-package.md) |
| `galaxy-a6-system` | systemd services, scripts, zram and mkinitcpio configuration. | [3. The System Services and Configuration Package](../build-and-install/05-building-linux-system/10-system-packages/03-system-services-and-configuration-package.md) |
| `galaxy-a6-base` | A meta package: one `pacman -U` installs the entire base system. | [4. The base and audio Meta Packages](../build-and-install/05-building-linux-system/10-system-packages/04-base-and-audio-meta-packages.md) |
| `galaxy-a6-audio` | A meta package: audio over PipeWire (optional, for external audio over Bluetooth/USB). | [4. The base and audio Meta Packages](../build-and-install/05-building-linux-system/10-system-packages/04-base-and-audio-meta-packages.md) |

You'll find a full description of the package build order and versioning in [1. Overview of the Project's Packages](../build-and-install/05-building-linux-system/10-system-packages/01-project-packages-overview.md).
