# 2. Updating the System

## 2.1. Introduction

The phone runs Arch Linux ARM, so most of the system is updated just like on any other device running this distribution. There is, however, an important exception: **this project's packages** (`galaxy-a6`, `galaxy-a6-busybox`, `galaxy-a6-stage1`, and the rest from chapter [10. System Packages](../build-and-install/05-building-linux-system/10-system-packages/01-project-packages-overview.md)) don't come from any `pacman` repository - they got onto the phone via `pacman -U` from a file built locally on your computer. So `pacman` has nowhere to pull a newer version of them from on its own.

## 2.2. Updating Standard Arch Linux ARM Packages

A regular system update works without any surprises:

```bash
sudo pacman -Syu
```

This covers everything that comes from the official Arch Linux ARM repositories (`core`, `extra`) - it does **not** cover the system kernel, because on the phone the distribution kernel is removed (chapter [5. Updating the System and Installing Packages in the Chroot](../build-and-install/05-building-linux-system/11-rootfs-arch-linux-arm/05-updating-system-and-installing-packages-in-chroot.md)) in favor of the project's own `galaxy-a6` kernel package.

Arch Linux ARM is, at its core, the same Arch Linux, just recompiled for ARM - so all the general system maintenance knowledge from the [official Arch Linux documentation](https://wiki.archlinux.org/title/System_maintenance#Upgrading_the_system) also applies to this phone. If you're ever in doubt about the update process itself (frequency, reading the [Arch Linux News](https://archlinux.org/news/) before major updates, what to do when `pacman` reports file conflicts, etc.) - follow that page, not this documentation.

## 2.3. Updating the Project's Repository and Submodules

Before rebuilding any of this project's own packages, first update the `galaxy-a6-linux` repository itself on your computer, together with the submodules under `external/` (the kernel, BusyBox, e2fsprogs, dtbtool-exynos, mkbootimg-osm0sis) - a new version of a package only makes sense if you build it from current sources, not from the state as of the original build.

```bash
git pull
git submodule update --init --recursive
```

> 💡 **Important!** This is **not** the same as `git submodule update --remote` - that second command would pull the latest state from each submodule's upstream branch, ignoring the commit pinned by this project. `git submodule update --init --recursive` sets the submodules to the commit that the `galaxy-a6-linux` maintainers have already tested and pinned (e.g. with their own kernel patches) - that's exactly the state you want.

## 2.4. Which Packages Are "Foreign" and Need Manual Updating

You can list this project's own packages with `pacman -Qm` ("foreign" packages, i.e. ones installed from outside the configured repositories):

```bash
pacman -Qm
```

Example output (your version numbers will differ):

```
[your-username@galaxy-a6 ~]$ pacman -Qm
galaxy-a6 7.2.15_exynos7870-2
galaxy-a6-audio 1.0.0-1
galaxy-a6-base 1.0.0-1
galaxy-a6-bootimg 1.0.0-1
galaxy-a6-busybox 1.36.1-1
galaxy-a6-dtbtool-exynos 1.1.0-1
galaxy-a6-e2fsprogs 1.47.4-1
galaxy-a6-firmware 1.0.0-1
galaxy-a6-mkbootimg 2022.11.09-1
galaxy-a6-stage1 1.0.0-1
galaxy-a6-system 1.0.0-1
```

None of these will change under `pacman -Syu`. To update any of them (e.g. after changing the kernel configuration or switching to a new BusyBox version), you have to rebuild it from scratch on your computer, the same way as during the original system build (the relevant chapter of part [5. Building the Linux System](../build-and-install/05-building-linux-system/01-build-environment-setup/01-build-tools-and-variables.md)), copy the new `.pkg.tar.zst` file onto the phone, and install it with the same command as originally:

```bash
sudo pacman -U galaxy-a6-package-name-new-version.pkg.tar.zst
```

## 2.5. Updating the Kernel and Stage 1 Doesn't Require Reflashing Through TWRP

The packages tied to the boot image (`galaxy-a6`, `galaxy-a6-busybox`, `galaxy-a6-e2fsprogs`, `galaxy-a6-stage1`, `galaxy-a6-dtbtool-exynos`, `galaxy-a6-mkbootimg`, `galaxy-a6-bootimg`) are special: their files go into `boot.img`, not just into the main filesystem. The `pacman` hook described in chapter [4. The pacman Hook](../build-and-install/05-building-linux-system/09-boot-image/04-pacman-hook.md) runs automatically after every install or update of these packages **directly on the phone** and assembles and writes the new `boot.img` to the `BOOT` partition itself, using the `dtbtool-exynos` and `mkbootimg` installed on the device.

In practice, this means updating the kernel looks like this:

1. Update the repository and submodules (section 2.3).
2. Recompile the kernel from scratch, starting from chapter [4. Configuring and Building the Linux Kernel](../build-and-install/05-building-linux-system/02-linux-kernel/04-kernel-configuration-and-build.md) - updating the submodule alone doesn't rebuild the kernel, you have to do that by hand - and finally build the package in chapter [5. The galaxy-a6 Kernel Package](../build-and-install/05-building-linux-system/02-linux-kernel/05-galaxy-a6-kernel-package.md).
3. Copy the resulting `.pkg.tar.zst` file onto the phone.
4. On the phone: `sudo pacman -U galaxy-a6-new-version.pkg.tar.zst`.
5. The hook will build and write the new `boot.img` on its own - you'll see messages prefixed `galaxy-a6-bootimg:` in `pacman`'s output.
6. Restart the phone to boot into the new kernel.
7. After the restart, check `uname -r` and compare it to the version before the update - this confirms the phone actually came up on the new kernel, and not on the old one for some reason.

There's no need to go back to TWRP or to a computer with a USB cable - the whole operation happens on the phone itself.

The rest of the project's own packages (`galaxy-a6-busybox`, `galaxy-a6-e2fsprogs`, `galaxy-a6-stage1`, `galaxy-a6-dtbtool-exynos`, `galaxy-a6-mkbootimg`) work practically the same way: updating the submodule alone doesn't rebuild anything, you need to start from the chapter with the actual compilation in the relevant part (not straight from the chapter with just the `pacman` package, as with the kernel), then copy the new `.pkg.tar.zst` file onto the phone and install it with `pacman -U` - these packages are also on the hook's target list from chapter 4, so `boot.img` will be rebuilt automatically the same way as during a kernel update.

> ⚠️ **WARNING!** Just like during the original build (chapter 4 of the part about the pacman hook), if the hook fails, `pacman` will show a warning, but the package will remain installed. Read the script's message - if it contains `DO NOT reboot before this is fixed`, don't restart the phone until you've fixed the cause and run the updater again by hand (`sudo galaxy-a6-update-bootimg`).

> ⚠️ **WARNING!** This project doesn't install any automatic update mechanism (a timer, unattended-upgrades, or anything similar) - the whole process is fully manual, deliberately. Don't automate `pacman -Syu` or `pacman -U` for packages tied to the boot image yourself. Without someone watching the terminal at that moment, you have no way of noticing the `DO NOT reboot before this is fixed` message before the phone reboots on its own into a potentially non-working `boot.img`.

## 2.6. What to Do if the New boot.img Doesn't Work

The hook writes the new `boot.img` to the `BOOT` partition with no automatic backup of the old one - if the phone stops booting after it's rebuilt, you no longer have a way to call `pacman` on it to fix things. What you can do depends on which stage something went wrong at.

**If the hook fails during the package installation itself** (i.e. you still see it in the terminal, before the reboot) - you're in the safest situation: the old `boot.img` is still on the `BOOT` partition, you haven't broken anything yet. If the message contains `DO NOT reboot before this is fixed`, follow that literally. You now have two options, both performed on the still-working phone: either fix the cause of the error and run the updater again by hand (`sudo galaxy-a6-update-bootimg`), or just roll back to the old version of the package from `pacman`'s cache (`/var/cache/pacman/pkg/`), before rebooting:

```bash
ls /var/cache/pacman/pkg/ | grep galaxy-a6
sudo pacman -U /var/cache/pacman/pkg/galaxy-a6-old-version.pkg.tar.zst
```

**If the hook finished without an error, but the phone actually doesn't boot after the restart** - that's a different situation, since you no longer have a working system to call anything from. The only way back is flashing the old, working `boot.img` from your computer through TWRP (as in chapter 3 of part [6. Flashing the System to the Phone](../build-and-install/06-flashing-the-system/03-flashing-boot-and-recovery-images.md)) - but only if you kept a copy of it. For this reason, before updating any package tied to the boot image, it's worth making a backup of the current `boot.img` directly from the `BOOT` partition, referring to it by its name from the partition table (PIT), the same way Heimdall does in chapter 3 of the part about flashing the system, rather than by the `mmcblk0pN` number, which can differ between phone variants:

```bash
sudo dd if=/dev/disk/by-partlabel/BOOT of=~/boot-backup.img bs=4M
```

and copy it to your computer (`scp`), before starting the update. If you don't have such a backup, the only option left is recreating the old kernel version from scratch: rebuilding it from an older, known-good commit (`git checkout`, instead of `git pull`) and flashing the resulting `boot.img` through TWRP the same way as during the original system install.

Packages unrelated to the boot image (`galaxy-a6-firmware`, `galaxy-a6-system`, `galaxy-a6-base`, `galaxy-a6-audio`) update with a regular `pacman -U`, with no extra step - they only go into the root filesystem on the `USERDATA` partition.

## 2.7. Clearing the pacman Cache

Every update (both of standard packages and of the project's own packages) leaves the old version of the package in `/var/cache/pacman/pkg/` - that's exactly what makes the rollback described in section 2.5 possible. The phone has limited storage, though, and kernel or BusyBox packages can pile up there after a few updates.

If you want to keep only the most recently installed version and one previous version of each package (i.e. always have the option of one rollback, without filling up the `USERDATA` partition with older versions):

```bash
sudo pacman -Sc
```

If instead you want to remove **all** packages from the cache that aren't currently installed (i.e. keep no rollback option at all):

```bash
sudo pacman -Scc
```

> ⚠️ **WARNING!** After `pacman -Scc`, rolling back to an old package version from the cache, as described in the "What to Do if the New boot.img Doesn't Work" section (section 2.5), is no longer possible - you'd have to rebuild it from scratch. If you've just updated the kernel or another package tied to the boot image and haven't yet verified that the new version works correctly, don't clear the cache before that verification.
