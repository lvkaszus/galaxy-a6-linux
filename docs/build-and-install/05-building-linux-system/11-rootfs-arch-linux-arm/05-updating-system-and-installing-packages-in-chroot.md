# 5. Updating the System and Installing Packages in the chroot

## 5.1. Introduction

> ⚠️ **WARNING!** We perform this entire chapter **inside the chroot** - you're in the same session you opened in section 4.6 of the previous chapter (`chroot "$ROOTFS_ROOT_DIR" /bin/bash`). If you closed it, go back to chapter [4. Preparing the chroot](04-preparing-chroot.md) and repeat mounting the pseudo-filesystems and entering the chroot before continuing.

The ALARM base image already has `pacman` and a basic set of system packages installed, but **it does not yet have an initialized `pacman-key` keyring** - without this step, `pacman` will refuse to install any package, treating all signatures as untrusted. This chapter brings the chroot to a fully up-to-date state, ready for further configuration - initializing the keys, updating the whole system, removing the stock kernel, and then installing the project's packages (with the project's own kernel), where a single `pacman -U` command installs the entire system onto the target device.

> 💡 **Important!**
>
> Every `pacman` or `gpg` operation in this chapter actually runs a native ARM64 binary under `qemu-aarch64-static` (see chapter [2. ARM64 Emulation on the Build Host](../01-build-environment-setup/02-arm64-emulation-on-build-host.md)) - cryptographic operations (generating and importing GPG keys, verifying package signatures) are noticeably slower because of this than on native ARM64 hardware or even on the x86-64 host itself. A longer runtime for the following commands, sometimes even several minutes, is completely normal.

---

## 5.2. Initializing and Populating `pacman-key`

```bash
pacman-key --init
pacman-key --populate archlinuxarm
```

> 💡 **Important!**
>
> `pacman-key --init` creates a new GPG keyring in `/etc/pacman.d/gnupg` (inside the rootfs, not on the host) - this is a separate keyring, independent of the one you used, say, to verify the base image's signature in section 2.5 as a regular user on the host. `pacman-key --populate archlinuxarm` imports into it the default set of keys trusted by the Arch Linux ARM project, bundled in the `archlinuxarm-keyring` package (part of the base image).

Example, correct (shortened) output of the above commands:

```
[root@builder /]# pacman-key --init
gpg: /etc/pacman.d/gnupg/trustdb.gpg: trustdb created
gpg: no ultimately trusted keys found
[...]
==> Generating pacman master key. This may take some time.
gpg: Generating pacman keyring master key...
[...]
==> Updating trust database...
gpg: marginals needed: 3  completes needed: 1  trust model: pgp
gpg: depth: 0  valid:   1  signed:   0  trust: 0-, 0q, 0n, 0m, 0f, 1u

[root@builder /]# pacman-key --populate archlinuxarm
==> Appending keys from archlinuxarm.gpg...
==> Locally signing trusted keys in keyring...
  -> Locally signed 1 key.
==> Importing owner trust values...
gpg: inserting ownertrust of 4
==> Updating trust database...
gpg: marginals needed: 3  completes needed: 1  trust model: pgp
gpg: depth: 0  valid:   1  signed:   1  trust: 0-, 0q, 0n, 0m, 0f, 1u
gpg: depth: 1  valid:   1  signed:   0  trust: 0-, 0q, 0n, 1m, 0f, 0u

[root@builder /]#
```

> ⚠️ **WARNING!** If `pacman-key --init` returns an error related to `/dev/tty` or entropy (`Not enough random bytes available`), make sure `/dev` is correctly mounted via `--rbind` from the host (see section 4.2 of the previous chapter) - without access to the host's `/dev/random`/`/dev/urandom`, `gpg` has nowhere to get data from for generating keys.

---

## 5.3. Updating the Package Database and the System

```bash
pacman -Syu
```

> ⚠️ **WARNING! The first run downloads the entire package databases from scratch!**
>
> The `/var/lib/pacman/sync` directory in a freshly unpacked base image is empty - ALARM doesn't distribute this tarball together with already-downloaded package databases (they'd take up extra space, unnecessary in most cases). So the first `pacman -Syu` immediately downloads the full databases (`core`, `extra`, etc.) for the `aarch64` architecture, before updating anything at all - this is fully expected and only applies to this one, first run.

> ⚠️ **WARNING! If you get a Landlock-related error, read below before trying again!**
>
> `pacman` 7 and later, by default, run the file download process in a sandbox using Landlock (a Linux kernel LSM). If, when trying to synchronize the package databases, you get exactly this error:
>
> ```
> [root@builder /]# pacman -Syu
> :: Synchronizing package databases...
> error: restricting filesystem access failed because Landlock is not supported by the kernel!
> error: switching to sandbox user 'alpm' failed!
> error: failed to synchronize all databases (failed to retrieve some files)
>
> [root@builder /]#
> ```
>
> then your **build host's** kernel, not the Exynos7870's kernel, doesn't support (or doesn't have active) Landlock. Even though you're working inside the rootfs for the Galaxy A6, `pacman` under `qemu-aarch64-static` still makes syscalls directly to the host's kernel - this has **no** connection to whether the Exynos7870 kernel has `CONFIG_SECURITY_LANDLOCK=y` (it does - this was already verified in section 1.5 of chapter [1. Dependencies for Building the Rootfs Image](01-rootfs-build-dependencies.md)). On the target device, this same sandbox will work normally.
>
> Disable the sandbox **only for the duration of the build**, by adding one line to the `[options]` section in `/etc/pacman.conf`, and then repeat `pacman -Syu`:
>
> ```bash
> sed -i '/^\[options\]/a DisableSandbox' /etc/pacman.conf
> ```
>
> ⚠️ **Remember that you added this line!** `DisableSandbox` has to be **removed** from `/etc/pacman.conf` before building the final `rootfs.img` image - this setting only exists to work around your build host's kernel limitation, not the target device's. Leaving it in the final image would permanently disable a real security feature of `pacman` on your phone, where Landlock works correctly. You remove it in chapter [8. Removing Unneeded Packages and Files](08-removing-unneeded-packages-and-files.md).
>
> If `pacman -Syu` worked right away, without a Landlock error, your host kernel supports it and you don't need to do anything from the above.

> ⚠️ **WARNING! A second possible error - a false lack of disk space!**
>
> After a successful database sync and confirming the installation (`[Y/n]`), you might run into this error:
>
> ```
> :: Proceed with installation? [Y/n] y
> error: could not determine cachedir mount point /var/cache/pacman/pkg
> error: failed to commit transaction (not enough free disk space)
> Errors occurred, no packages were upgraded.
> ```
>
> This **is not** a real lack of space - `pacman`'s available-space check (the `CheckSpace` option) tries to map the cachedir path to a specific mount point through `/proc/self/mountinfo`. However, `ROOTFS_ROOT_DIR` is just a plain subdirectory on your host's `/`, not a separate mount point - in this setup the mapping doesn't match, `pacman` can't determine the available space, and for safety assumes there isn't any, even though there are actually tens of free gigabytes on disk. This is the same kind of problem as the Landlock sandbox above - an artifact of building in a chroot, not something relevant to the target device (where `rootfs.img` is mounted as a real, standalone `/` mount point, not a subdirectory of something else).
>
> We disable this check, **only for the duration of the build**, the same way as with Landlock:
>
> ```bash
> sed -i 's/^CheckSpace/#CheckSpace/' /etc/pacman.conf
> ```
>
> > ⚠️ **Remember this together with `DisableSandbox` above!** We revert both changes to `/etc/pacman.conf` together in chapter [8. Removing Unneeded Packages and Files](08-removing-unneeded-packages-and-files.md), before building the final `rootfs.img` image - on the target device, `CheckSpace` should work normally and genuinely warn before the USERDATA partition fills up.
>
> Repeat `pacman -Syu` after this change. If you didn't run into this error, skip this block - there's nothing to change.

> ⚠️ **WARNING! A third possible error - a flood of `Detected unsafe path transition` and `error: command failed to execute correctly` at the `Creating temporary files...` step!**
>
> This is a symptom of a different problem, whose source actually lies back in chapter [3. Unpacking the Base Image](03-unpacking-base-image.md) - the root directory (`ROOTFS_ROOT_DIR`, seen from inside the chroot as `/`) has the wrong owner and permissions after unpacking the ALARM tarball (`alarm:alarm`, `0555`), which `systemd-tmpfiles` (run here automatically as a `pacman` hook) treats as a potential security problem and refuses to proceed. If you've only noticed this now, go back to section [3.4. Checking and Fixing the Root Directory's Owner and Permissions](03-unpacking-base-image.md#34-checking-and-fixing-the-root-directorys-owner-and-permissions), apply the fix described there (`chown`/`chmod` on `/`), and then repeat this step manually:
>
> ```bash
> systemd-tmpfiles --create
> ```

> 💡 **Important! The remaining messages at this step are fully expected, you don't need to do anything about them:**
>
> - The `Skipped: Running in chroot.` lines (sysctl, reloading the system/device manager, queueing services, restarting `sshd`) - `systemd` detects on its own that it's running in a chroot and deliberately skips these steps, instead of (ineffectively) trying to affect a live system. They concern a running system, not the file contents on disk.
> - `(14/15) Updating linux initcpios...` - this is an automatic `pacman` hook, run after installing/updating the stock `linux-aarch64` kernel (see the warning in section 5.3 above). It generates an initramfs for that kernel under `/boot/initramfs-linux.img` - a file we never use and remove anyway together with the whole stock `/boot` in chapter [8. Removing Unneeded Packages and Files](08-removing-unneeded-packages-and-files.md).
>   - Notice the `==> ERROR: failed to detect root filesystem` line from the `autodetect` hook in the same log - this is actual, direct confirmation of the problem we mentioned when discussing the design of the Stage 2 initramfs: `autodetect` profiles the build machine (the host under `qemu-aarch64-static`), not the target device, and fails in this environment. This is exactly why, in chapter [7. Rebuilding the Stage 2 initramfs](07-rebuilding-stage2-initramfs.md), this hook is deliberately cut from both presets (`primary` and `fallback`) for the project's kernel.

Example, correct (shortened) output of the above command:

```
[root@builder /]# pacman -Syu
:: Synchronizing package databases...
 core                            251.6 KiB   148 KiB/s 00:02 [################################] 100%
 extra                            10.3 MiB  2.95 MiB/s 00:04 [################################] 100%
 alarm                            60.8 KiB  47.8 KiB/s 00:01 [################################] 100%
 aur                              10.3 KiB  10.4 KiB/s 00:01 [################################] 100%
:: Starting full system upgrade...
resolving dependencies...
looking for conflicting packages...

Packages (95) archlinux-keyring-20261204-1  audit-4.2.2-1  bash-5.3.20-1  [...]  linux-aarch64-7.3.8-1  [...]
              linux-firmware-20261124-1  [...]  mkinitcpio-42.2-1  [...]  openssh-10.6p2-1  [...]
              pacman-7.1.0.r9.g54d9411-4  [...]  vim-9.2.1453-1  [...]

Total Download Size:    422.62 MiB
Total Installed Size:  1830.80 MiB
Net Upgrade Size:       120.48 MiB

:: Proceed with installation? [Y/n] y
[...]

[root@builder /]#
```

> 💡 The exact number of packages, download sizes, and run time depend on exactly when you downloaded the base image relative to ALARM's current updates - the values above are just examples.

> ⚠️ **WARNING!** If `pacman -Syu` asks for a reboot (`warning: linux-aarch64: ...` when updating the kernel), **don't worry about this warning** - we remove the stock `linux-aarch64` kernel anyway in section 5.4, and we never run it. Confirm the update normally and move on.

---

## 5.4. Removing the Stock `linux-aarch64` Kernel

The ALARM base image has the stock `linux-aarch64` kernel installed, which we'll never run: the phone boots exclusively from the boot image, which the project's updater assembles from **its own** kernel (the `galaxy-a6` package, chapter 2). We remove it **before** installing the project's packages, so that the `mkinitcpio` hooks during this installation build images only for the project's kernel, and so that `/boot` doesn't end up with files from two kernels:

```bash
pacman -R linux-aarch64
```

Example, correct output:

```
[root@builder /]# pacman -R linux-aarch64
checking dependencies...
:: base optionally requires linux: bare metal support

Packages (1) linux-aarch64-7.3.8-1

Total Removed Size:  388.49 MiB

:: Do you want to remove these packages? [Y/n]
:: Processing package changes...
(1/1) removing linux-aarch64                                                            [###################################################] 100%
:: Running post-transaction hooks...
(1/3) Arming ConditionNeedsUpdate...
(2/3) Updating module dependencies...
(3/3) Updating linux initcpios...

[root@builder /]#
```

The `base optionally requires linux` line is just an informational note that the `base` package would recommend some kernel from the `linux` package. The project's own kernel comes from a separate package, so there's nothing to do about this.

> ⚠️ **WARNING!** Don't use `-Rns` here (as you would for ordinary removal of unused packages). `linux-aarch64` pulled in `mkinitcpio` and `mkinitcpio-busybox` as dependencies, so `pacman` would consider them "orphaned" and remove them together with the kernel, but they're needed to build the Stage 2 initramfs (chapter 7 of this part). Plain `-R` only removes the specified package.

---

## 5.5. Installing the Project Packages

In section 4.4, you copied all the packages from `out/pacman/` into `/tmp` (chapter [10. System Packages](../10-system-packages/01-project-packages-overview.md) describes the full set of eleven). You install them with **a single command**:

```bash
pacman -U /tmp/galaxy-a6-*.pkg.tar.zst
```

The `galaxy-a6-base` package depends on, among others, the project's packages, `networkmanager`, `openssh`, and `sudo`, and `galaxy-a6-audio` depends on the PipeWire stack. `pacman` pulls them all in from the Arch Linux ARM repositories, together with their own dependencies (92 packages in total in the example below).

> 💡 **Important!** The `/tmp/galaxy-a6-*` pattern also covers the optional **`galaxy-a6-audio`** package (sound over USB and Bluetooth). If you don't need sound, remove its file from `/tmp` before installing (`rm /tmp/galaxy-a6-audio-*.pkg.tar.zst`). The `galaxy-a6-base` package doesn't require it, only recommends it.

Example, correct output. The download lines (`Retrieving packages...`), most of the `installing` lines, and the lists of optional dependencies (`Optional dependencies for ...`), which `pacman` prints after installing some packages, have been omitted:

```
[root@builder /]# pacman -U /tmp/galaxy-a6-*.pkg.tar.zst
loading packages...
resolving dependencies...
looking for conflicting packages...

Packages (92) abseil-cpp-20260817.0-2  alsa-card-profiles-1:1.6.12-1  alsa-lib-1.2.16.1-1  alsa-topology-conf-1.2.5.1-4  alsa-ucm-conf-1.2.16.1-1
              alsa-utils-1.2.16-1  avahi-1:0.9rc5-2  bluez-5.88-1  bluez-libs-5.88-1  bluez-utils-5.88-1  cpio-2.15-3  dconf-51.0-1
              [...]
              wpa_supplicant-2:2.12-2  xcb-proto-1.17.0-4  xorgproto-2026.1-1  zeromq-4.3.5-3  zix-0.8.2-1  zram-generator-1.2.1-1
              galaxy-a6-7.2.15_exynos7870-2  galaxy-a6-audio-1.0.0-1  galaxy-a6-base-1.0.0-1  galaxy-a6-bootimg-1.0.0-1  galaxy-a6-busybox-1.36.1-1
              galaxy-a6-dtbtool-exynos-1.1.0-1  galaxy-a6-e2fsprogs-1.47.4-1  galaxy-a6-firmware-1.0.0-1  galaxy-a6-mkbootimg-2022.11.09-1
              galaxy-a6-stage1-1.0.0-1  galaxy-a6-system-1.0.0-1

Total Download Size:    37.24 MiB
Total Installed Size:  231.55 MiB

:: Proceed with installation? [Y/n]
:: Retrieving packages...
[...]
(92/92) checking keys in keyring                                                        [###################################################] 100%
(91/92) checking package integrity                                                      [###################################################] 100%
(91/92) loading package files                                                           [###################################################] 100%
(92/92) checking for file conflicts                                                     [###################################################] 100%
:: Processing package changes...
( 1/92) installing galaxy-a6                                                            [###################################################] 100%
[...]
(58/92) installing galaxy-a6-audio                                                      [###################################################] 100%
(59/92) installing cpio                                                                 [###################################################] 100%
(60/92) installing galaxy-a6-dtbtool-exynos                                             [###################################################] 100%
(61/92) installing galaxy-a6-mkbootimg                                                  [###################################################] 100%
(62/92) installing galaxy-a6-busybox                                                    [###################################################] 100%
(63/92) installing galaxy-a6-e2fsprogs                                                  [###################################################] 100%
(64/92) installing galaxy-a6-stage1                                                     [###################################################] 100%
(65/92) installing galaxy-a6-bootimg                                                    [###################################################] 100%
(66/92) installing galaxy-a6-firmware                                                   [###################################################] 100%
(67/92) installing bluez                                                                [###################################################] 100%
(68/92) installing bluez-utils                                                          [###################################################] 100%
(69/92) installing zram-generator                                                       [###################################################] 100%
(70/92) installing galaxy-a6-system                                                     [###################################################] 100%
Created symlink '/etc/systemd/system/multi-user.target.wants/patch-wifi-mac.service' -> '/usr/lib/systemd/system/patch-wifi-mac.service'.
Created symlink '/etc/systemd/system/multi-user.target.wants/set-bt-address.service' -> '/usr/lib/systemd/system/set-bt-address.service'.
Created symlink '/etc/systemd/system/multi-user.target.wants/stage1-cleanup.service' -> '/usr/lib/systemd/system/stage1-cleanup.service'.
[...]
(92/92) installing galaxy-a6-base                                                       [###################################################] 100%
Optional dependencies for galaxy-a6-base
    galaxy-a6-audio: sound through USB sound cards and Bluetooth speakers or headsets [installed]
    nano: simple text editor [installed]
    usbutils: lsusb, to inspect devices connected through USB OTG
:: Running post-transaction hooks...
( 1/13) Creating system user accounts...
[...]
( 8/13) Updating module dependencies...
( 9/13) Building the boot image of the Galaxy A6...
galaxy-a6-bootimg: building the boot image for kernel 7.2.15-exynos7870 ...
galaxy-a6-bootimg: wrote /boot/galaxy-a6-boot.img (25065472 bytes)
galaxy-a6-bootimg: this is not a Galaxy A6, the BOOT partition is left untouched
(10/13) Updating linux initcpios...
==> Building image from preset: /etc/mkinitcpio.d/galaxy-a6.preset: 'default'
==> Using default configuration file: '/etc/mkinitcpio.conf'
  -> -k /boot/vmlinuz-galaxy-a6 -g /boot/initramfs-galaxy-a6.img
==> Using drop-in configuration file: 'galaxy-a6.conf'
==> Starting build: '7.2.15-exynos7870'
  -> Running build hook: [base]
  -> Running build hook: [systemd]
  -> Running build hook: [modconf]
  -> Running build hook: [kms]
==> WARNING: No module containing the symbol 'drm_privacy_screen_register' found in: 'drivers/platform'
  -> Running build hook: [keyboard]
  -> Running build hook: [sd-vconsole]
==> WARNING: sd-vconsole: "/etc/vconsole.conf" not found, will use default values
  -> Running build hook: [block]
  -> Running build hook: [filesystems]
  -> Running build hook: [fsck]
==> Generating module dependencies
==> Creating gzip-compressed initcpio image: '/boot/initramfs-galaxy-a6.img'
  -> Early uncompressed CPIO image generation successful
==> Initcpio image generation successful
[...]
(13/13) Compiling GSettings XML schema files...

[root@builder /]#
```

The project packages' version numbers in the first lines (e.g. `galaxy-a6-7.2.15_exynos7870-2`, `galaxy-a6-bootimg-1.0.0-1`) will match whatever is in your `out/pacman/` directory (chapter 5 of the system packages part), and the number and versions of the packages from the repositories depend on the day you're installing.

What's happening here, step by step:

- **`Created symlink '/etc/systemd/system/multi-user.target.wants/...'`** is the `.install` script of the `galaxy-a6-system` package, enabling the `patch-wifi-mac`, `set-bt-address`, and `stage1-cleanup` services. The `Created symlink '/etc/systemd/user/...'` lines for `pipewire`, `wireplumber`, and `pipewire-pulse` enable (globally, for users) sound sockets and services that start on demand.
- **`(9/13) Building the boot image of the Galaxy A6...`** is the project's hook from chapter 9. In the chroot, it assembles `/boot/galaxy-a6-boot.img` from the installed packages (kernel, Stage 1, tools). The message **`this is not a Galaxy A6, the BOOT partition is left untouched`** is **expected** here: the script recognizes that it's not running on the phone, so it doesn't write the `BOOT` partition, and the image file itself stays in the rootfs. You'll extract it from the finished `rootfs.img` in chapter 11 and flash it onto the phone in the part about flashing images.
- **`(10/13) Updating linux initcpios...`** is the system's `mkinitcpio` hook. It builds the Stage 2 initramfs (`/boot/initramfs-galaxy-a6.img` and `-fallback.img`) according to the preset from the `galaxy-a6-system` package. Notice that the boot image hook (9) runs **before** `mkinitcpio` (10), because `pacman` sorts hooks alphabetically. This doesn't matter, because the boot image only contains Stage 1.
- **`WARNING: sd-vconsole: "/etc/vconsole.conf" not found`**: also expected. We only create the console configuration (`vconsole.conf`) in chapter 6 of this part, so this Stage 2 image is built without it. **We'll rebuild it in chapter 7 of this part**, once the file already exists.
- **`WARNING: No module containing the symbol 'drm_privacy_screen_register'`** (the `kms` hook): this hook searches the modules for display-related symbols. The Galaxy A6 has no hardware "privacy screen", so no module provides it, and nothing is missing here.

After installation, remove the package copies from `/tmp`, so they don't end up in the finished image (the firmware blobs are inside them):

```bash
rm /tmp/galaxy-a6-*.pkg.tar.zst
```

> 💡 **Important!** If `pacman` stops with a `duplicate target` error, there are two versions of the same package sitting in `/tmp` (chapter 10, section 1.3): remove the older one and repeat the command. A `conflicting files` error with a list of files means there are already files in the system that don't belong to any package (e.g. if you repeat this step in a rootfs where someone previously placed such files by hand): remove the listed files and repeat the installation. In a freshly unpacked rootfs, there won't be a conflict.

---

## 5.6. What the `galaxy-a6-base` Package Provides

The `galaxy-a6-base` package contains no files, only dependencies (chapter [4. The base and audio Meta-Packages](../10-system-packages/04-base-and-audio-meta-packages.md) of chapter 10). The table below describes the packages from the Arch Linux ARM repositories that ended up in the system thanks to it (and the `galaxy-a6-audio` package):

| Package            | What it's for                                                                                                                   |
| -------------------| ------------------------------------------------------------------------------------------------------------------------------------ |
| `networkmanager`  | Managing network connections (Wi-Fi, USB OTG Ethernet/tethering) - more convenient than manual configuration through `systemd-networkd`. |
| `wpa_supplicant`  | Required by `NetworkManager` for handling WPA/WPA2-secured Wi-Fi networks (WPA3 is only supported by an external USB card, this phone's built-in card doesn't support it). |
| `wireless-regdb`  | The Wi-Fi regulatory database (`regulatory.db`), from which the kernel (`cfg80211`) takes the rules for a given country. Without it, `dmesg` reports an error loading this database, and the kernel has no regulatory rules to use. |
| `iw`              | A command-line tool for Wi-Fi diagnostics and configuration (e.g. `iw reg get`, `iw dev wlan0 station dump`). Not required for networking to work, but very helpful for troubleshooting. |
| `openssh`         | Remote access to the device over SSH - a convenient way to work on the device without typing every command directly on the screen. |
| `sudo`            | Administrative privileges for the user we'll create in chapter [6. System Configuration in the chroot](06-system-configuration-in-chroot.md), without logging in directly as root. |
| `bluez`           | The Bluetooth stack (the `bluetoothd` daemon) - the drivers and hardware support for this port already work, this package provides the protocol handling itself. Required by `galaxy-a6-system`. |
| `bluez-utils`     | Bluetooth user utilities (`bluetoothctl` and others) - for pairing and managing devices without a graphical environment. Also contains `btmgmt`, used by the service that sets the Bluetooth address (section 6.9). Required by `galaxy-a6-system`. |
| `zram-generator`  | Creates compressed swap in RAM (zram) from a single configuration file, without separate services. The configuration is provided by `galaxy-a6-system`, and the settings are described in section 6.10. Required by `galaxy-a6-system`. |
| `pipewire`, `pipewire-audio`, `pipewire-alsa`, `pipewire-pulse`, `wireplumber`, `alsa-utils` | The sound stack from the `galaxy-a6-audio` package: the PipeWire sound server (mixes streams and routes them to a USB card or Bluetooth headphones and speaker), A2DP and ALSA card support, a PulseAudio replacement, the WirePlumber session manager (automatically connects new devices), and ALSA tools (`aplay -l`, `amixer`) for diagnostics. |

> 💡 **Important!** The audio packages prepare the system for the two sound sources this port supports: an **external USB sound card** (the `snd-usb-audio` kernel module) and **Bluetooth headphones and speakers**. The device's own internal sound (speaker, microphone, headphone jack) is not yet supported - the kernel has no driver for this SoC's codec, so nothing in the list above changes that.

---

## 5.7. [OPTIONAL] Additional Packages

The `galaxy-a6-base` package **recommends**, but doesn't require, two small extras: `nano` (a text editor for working directly on the device) was already in the base image (the `nano: ... [installed]` message in the output above), and `usbutils` (`lsusb`, for checking devices connected via USB OTG) was not. If you want it:

```bash
pacman -S --needed usbutils
```

Example, correct output:

```
[root@builder /]# pacman -S --needed usbutils
resolving dependencies...
looking for conflicting packages...

Packages (1) usbutils-020-1

Total Download Size:   0.11 MiB
Total Installed Size:  0.55 MiB

:: Proceed with installation? [Y/n]
:: Retrieving packages...
 usbutils-020-1-aarch64                 109.7 KiB  86.0 KiB/s 00:01 [######################################] 100%
(1/1) checking keys in keyring                                      [######################################] 100%
(1/1) checking package integrity                                    [######################################] 100%
(1/1) loading package files                                         [######################################] 100%
(1/1) checking for file conflicts                                   [######################################] 100%
:: Processing package changes...
(1/1) installing usbutils                                           [######################################] 100%
Optional dependencies for usbutils
    coreutils: for lsusb.py usage [installed]
    python: for lsusb.py usage
    sh: for usb-devices [installed]
:: Running post-transaction hooks...
(1/1) Arming ConditionNeedsUpdate...

[root@builder /]#
```

You can also install any other packages now that you already know you'll need. Just keep in mind the device's own limitations (the USERDATA partition's capacity, see the following chapters about building and flashing the image) when installing large packages.

---

## 5.8. [OPTIONAL] Graphical Environment

By default, after this whole process, the phone only has a console (locally and over SSH) - fully sufficient for using it as a computer, but inconvenient if you prefer a desktop, a graphical terminal, and a file manager. This step is entirely optional and doesn't affect any other part of this documentation - you can skip it and come back to it later, installing the same packages on the already-running phone with a plain `pacman -S` (see [System administration](../../../system-administration/01-overview.md)).

> 💡 **Important!** This phone has **only partial hardware graphics acceleration** (see [Status](../../../status.md)). The kernel has `CONFIG_DRM_SIMPLEDRM` enabled, which exposes the bootloader's framebuffer as an ordinary DRM/KMS device (`/dev/dri/card0`), and the GPU is driven by the mainline Panfrost driver (`/dev/dri/renderD128`). Thanks to this, Xorg handles the display right away, with its built-in `modesetting` driver, without installing any additional graphics driver, and OpenGL ES 3.1 / OpenGL 3.1 rendering can use the GPU. However, there is no dedicated display driver yet, so every frame is still copied by the CPU, there is no vsync, and parts of the screen may stay stale until a full refresh is forced. For this reason, the recommendation below deliberately skips heavier environments (GNOME, KDE Plasma) and relies on 2D composition without any compositor.

The recommended, lightweight set - just **XFCE** (desktop, panel, the `xfce4-terminal` graphical terminal, and the `Thunar` file manager, without extra "goodies") as the environment, **SDDM** as the login manager, because it officially supports an on-screen keyboard right on the login screen (`qt6-virtualkeyboard`), and **onboard** as the on-screen keyboard inside the XFCE session itself - all of this matters because the phone has no physical keyboard, and you'll need to type the password for the user created in section 6.7, among other things. Two tray applets complete the set, **network-manager-applet** (`nm-applet`) for Wi-Fi and **Blueman** for Bluetooth. Without a physical keyboard or any other graphical way to manage connections, you'd otherwise have to pair devices and join networks from the console. Everything below comes from the official Arch Linux ARM repositories (`core`/`extra`), no AUR:

```bash
pacman -S --needed xorg-server xfce4 sddm qt6-virtualkeyboard onboard network-manager-applet blueman
```

> ⚠️ **Warning!** With the Panfrost GPU driver active, the xfwm4 compositor crashes shortly after the session starts (`abort()` in libepoxy, `glXBindTexImageEXT`), leaving windows without frames. Disable compositing system-wide right now, before any user ever logs in, by dropping a default into `/etc/xdg` - `xfconf` picks up settings from there for every user who hasn't overridden them, so this works even though the user account itself isn't created until section 6.7:

```bash
mkdir -p /etc/xdg/xfce4/xfconf/xfce-perchannel-xml
cat > /etc/xdg/xfce4/xfconf/xfce-perchannel-xml/xfwm4.xml << 'EOF'
<?xml version="1.0" encoding="UTF-8"?>
<channel name="xfwm4" version="1.0">
  <property name="general" type="empty">
    <property name="use_compositing" type="bool" value="false"/>
  </property>
</channel>
EOF
```

Verify the file's contents:

```bash
cat /etc/xdg/xfce4/xfconf/xfce-perchannel-xml/xfwm4.xml
```

Example, correct output:

```
[root@builder /]# cat /etc/xdg/xfce4/xfconf/xfce-perchannel-xml/xfwm4.xml
<?xml version="1.0" encoding="UTF-8"?>
<channel name="xfwm4" version="1.0">
  <property name="general" type="empty">
    <property name="use_compositing" type="bool" value="false"/>
  </property>
</channel>
[root@builder /]#
```

> 💡 Touch is handled right away by the default `libinput` input driver (an `xorg-server` dependency) - "tap to click" is enabled by default in it, nothing needs to be configured separately.

Enabling the SDDM service and configuring the on-screen keyboard on the login screen is described in section [6.12. Graphical Environment](06-system-configuration-in-chroot.md#612-optional-graphical-environment) of the next chapter - these two steps always go together, so if you're installing a graphical environment, do that section right away too.

**If all the above commands finished without errors, the system in the chroot is up to date, has its own kernel, and all the project's packages - you can move on to configuring it further.**
