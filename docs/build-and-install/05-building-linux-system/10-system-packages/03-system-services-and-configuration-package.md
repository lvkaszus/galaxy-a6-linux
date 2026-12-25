# 3. The System Services and Configuration Package

## 3.1. Introduction

The `galaxy-a6-system` package contains everything specific to this phone that lives in the rootfs but doesn't come from any Arch Linux ARM package. The source files live in the repository under `src/rootfs/`, in a directory layout identical to the one that will exist on the device:

| File in the package                                      | What it's for                                                                                                        |
| -----------------------------------------------------| ------------------------------------------------------------------------------------------------------------------------ |
| `usr/bin/patch-wifi-mac`                             | A script that writes the real WiFi MAC address from the `efs` partition into the NVRAM file before the driver is loaded    |
| `usr/lib/systemd/system/patch-wifi-mac.service`      | A service that runs this script at boot, after the filesystems are mounted and before `systemd-udev-trigger`          |
| `usr/bin/set-bt-address`                             | A script that sets the Bluetooth address (the WiFi MAC address plus 1)                                                |
| `usr/lib/systemd/system/set-bt-address.service`      | A service that runs this script after `bluetooth.service`                                                                 |
| `usr/lib/systemd/system/stage1-cleanup.service`      | A service that terminates `telnetd` and `udhcpd` left behind by the Stage 1 initramfs                                             |
| `usr/lib/systemd/zram-generator.conf`                | The default zram configuration: swap in RAM, `ram / 2`                                                              |
| `etc/mkinitcpio.conf.d/galaxy-a6.conf`               | The list of `mkinitcpio` hooks for the Stage 2 initramfs (section 3.3)                                                     |
| `etc/mkinitcpio.d/galaxy-a6.preset`                  | The `mkinitcpio` preset for the `galaxy-a6` kernel: image paths in `/boot` (section 3.3)                                |

You'll find a description of what each service does when it's enabled, in chapter [6. System Configuration in the chroot](../11-rootfs-arch-linux-arm/06-system-configuration-in-chroot.md) of the rootfs part.

> 💡 **Important! Why do the scripts and services live in `/usr/bin` and `/usr/lib/systemd/system`, and not in `/usr/local/sbin` and `/etc/systemd/system`?**
>
> In Arch Linux, the `/usr/local` and `/etc` directories are reserved for the administrator. Packages install their files into `/usr`, and the administrator can later override them (e.g. a custom unit file in `/etc/systemd/system/` takes priority over the one in `/usr/lib/systemd/system/`). For the same reason, the default `zram-generator.conf` lives in `/usr/lib/systemd/`: `zram-generator` reads this location with the lowest priority, so your own `/etc/systemd/zram-generator.conf` always takes precedence over it. The exception is the two `mkinitcpio` files in `/etc`, because `mkinitcpio` reads its configuration from exactly there (see `backup` in section 3.2).

---

## 3.2. The PKGBUILD File

The recipe lives in `packages/galaxy-a6-system/PKGBUILD`:

```bash
pkgname=galaxy-a6-system
pkgver=1.0.0
pkgrel=1
pkgdesc="System services and defaults for Arch Linux ARM on the Samsung Galaxy A6 2018: WiFi MAC and Bluetooth address from EFS, Stage 1 cleanup, zram, initramfs preset"
arch=('any')
url="https://github.com/lvkaszus/galaxy-a6-linux"
license=('MIT')
depends=(
	'bluez'
	'bluez-utils'
	'coreutils'
	'grep'
	'mkinitcpio'
	'procps-ng'
	'sed'
	'systemd'
	'util-linux'
	'zram-generator'
)
backup=(
	'etc/mkinitcpio.conf.d/galaxy-a6.conf'
	'etc/mkinitcpio.d/galaxy-a6.preset'
)
install=galaxy-a6-system.install

# The files are installed exactly as they are laid out in src/rootfs/.
_rootfs="$startdir/../../src/rootfs"

package() {
	cp -a "$_rootfs/usr" "$pkgdir/usr"
	cp -a "$_rootfs/etc" "$pkgdir/etc"
}
```

What matters here:

- `package()` simply copies the `src/rootfs/usr` and `src/rootfs/etc` trees into the package, so what lives in the repository is exactly what ends up on the device.
- `depends` lists the packages the scripts and services need: `bluez-utils` provides `btmgmt` (used by `set-bt-address`), `util-linux` provides `mount` and `umount`, `procps-ng` provides `pkill` (used in `stage1-cleanup.service`), `zram-generator` reads the project's configuration file, `mkinitcpio` builds the Stage 2 initramfs according to the project's preset, and the rest are standard shell tools. `pacman` installs them automatically along with the package.
- `backup=()` marks both files in `/etc` as configuration: if you change them, `pacman` **won't overwrite** your changes when the package is updated, but will save the new version alongside it as a `.pacnew` file.
- `install=` points to the file with scripts run during package installation and removal.

The file `packages/galaxy-a6-system/galaxy-a6-system.install`:

```bash
post_install() {
	systemctl enable patch-wifi-mac.service set-bt-address.service stage1-cleanup.service
}

pre_remove() {
	systemctl disable patch-wifi-mac.service set-bt-address.service stage1-cleanup.service
}
```

After the package is installed, `pacman` enables the three services itself, and disables them when the package is removed.

---

## 3.3. `mkinitcpio` Configuration (Stage 2 initramfs)

Stage 1 (chapter 6) doesn't start the system right away: it first loads a second, larger initramfs from the root partition, the so-called **Stage 2**, built by `mkinitcpio`. Two files from the package tell `mkinitcpio` how to build it.

**`/etc/mkinitcpio.conf.d/galaxy-a6.conf`** sets the list of hooks:

```bash
HOOKS=(base systemd modconf kms keyboard sd-vconsole block filesystems fsck)
```

Two hooks from the default Arch Linux ARM configuration were dropped, for the reasons recorded in a comment in the file. `autodetect` would limit the image to the modules needed by **the computer `mkinitcpio` is running on**, and the image is built on x86-64 under qemu (and later on the phone), never on the hardware it's meant for. `microcode` only handles microcode for x86 processors.

**`/etc/mkinitcpio.d/galaxy-a6.preset`** tells `mkinitcpio` where to save the images and what to call the kernel:

```bash
ALL_kver="/boot/vmlinuz-galaxy-a6"

PRESETS=('default' 'fallback')

default_image="/boot/initramfs-galaxy-a6.img"

fallback_image="/boot/initramfs-galaxy-a6-fallback.img"
```

The system's `mkinitcpio` hook runs after the `galaxy-a6` kernel package is installed or updated, copies the kernel to `/boot/vmlinuz-galaxy-a6`, and builds both images. The names `initramfs-galaxy-a6.img` and `initramfs-galaxy-a6-fallback.img` are **exactly the ones Stage 1 looks for** (the `INITRAMFS_STAGE2_DEFAULT_IMAGE_PATH` and `INITRAMFS_STAGE2_FALLBACK_IMAGE_PATH` variables, chapter 3 of the Stage 1 part). If you change the names in the preset, change these variables too.

---

## 3.4. Building the Package

The `BUILDDIR` and `PKGDEST` variables from chapter 1 of the build environment setup part must still be set:

```bash
cd packages/galaxy-a6-system
makepkg -f -d
cd ../..
```

Example, correct output:

```
galaxy-a6-linux@builder:~/galaxy-a6-linux$ cd packages/galaxy-a6-system
galaxy-a6-linux@builder:~/galaxy-a6-linux/packages/galaxy-a6-system$ makepkg -f -d
==> Making package: galaxy-a6-system 1.0.0-1 (Sun Dec  6 21:46:32 2026)
==> WARNING: Skipping dependency checks.
==> Retrieving sources...
==> Extracting sources...
==> Removing existing $pkgdir/ directory...
==> Entering fakeroot environment...
==> Starting package()...
==> Tidying install...
  -> Removing libtool files...
  -> Removing static library files...
  -> Purging unwanted files...
  -> Stripping unneeded symbols from binaries and libraries...
  -> Compressing man and info pages...
==> Checking for packaging issues...
==> Creating package "galaxy-a6-system"...
  -> Generating .PKGINFO file...
  -> Generating .BUILDINFO file...
  -> Adding install file...
  -> Generating .MTREE file...
  -> Compressing package...
==> Leaving fakeroot environment.
==> Finished making: galaxy-a6-system 1.0.0-1 (Sun Dec  6 21:46:33 2026)

galaxy-a6-linux@builder:~/galaxy-a6-linux/packages/galaxy-a6-system$ cd ../..

galaxy-a6-linux@builder:~/galaxy-a6-linux$
```

The `Adding install file...` line confirms that the `.install` script made it into the package.

---

## 3.5. Verifying the Package Contents

```bash
bsdtar -tvf out/pacman/galaxy-a6-system-*-any.pkg.tar.zst | grep -v "\.\(BUILDINFO\|MTREE\|PKGINFO\)"
```

Example, correct output:

```
galaxy-a6-linux@builder:~/galaxy-a6-linux$ bsdtar -tvf out/pacman/galaxy-a6-system-*-any.pkg.tar.zst | grep -v "\.\(BUILDINFO\|MTREE\|PKGINFO\)"
-rw-r--r--  0 root   root      212 Dec  6 21:46 .INSTALL
drwxr-xr-x  0 root   root        0 Dec  6 21:46 etc/
drwxr-xr-x  0 root   root        0 Dec  6 21:46 etc/mkinitcpio.conf.d/
-rw-r--r--  0 root   root      487 Dec  6 21:46 etc/mkinitcpio.conf.d/galaxy-a6.conf
drwxr-xr-x  0 root   root        0 Dec  6 21:46 etc/mkinitcpio.d/
-rw-r--r--  0 root   root      443 Dec  6 21:46 etc/mkinitcpio.d/galaxy-a6.preset
drwxr-xr-x  0 root   root        0 Dec  6 21:46 usr/
drwxr-xr-x  0 root   root        0 Dec  6 21:46 usr/bin/
-rwxr-xr-x  0 root   root     2175 Dec  6 21:46 usr/bin/patch-wifi-mac
-rwxr-xr-x  0 root   root     2561 Dec  6 21:46 usr/bin/set-bt-address
drwxr-xr-x  0 root   root        0 Dec  6 21:46 usr/lib/
drwxr-xr-x  0 root   root        0 Dec  6 21:46 usr/lib/systemd/
drwxr-xr-x  0 root   root        0 Dec  6 21:46 usr/lib/systemd/system/
-rw-r--r--  0 root   root      314 Dec  6 21:46 usr/lib/systemd/system/patch-wifi-mac.service
-rw-r--r--  0 root   root      211 Dec  6 21:46 usr/lib/systemd/system/set-bt-address.service
-rw-r--r--  0 root   root      245 Dec  6 21:46 usr/lib/systemd/system/stage1-cleanup.service
-rw-r--r--  0 root   root       28 Dec  6 21:46 usr/lib/systemd/zram-generator.conf

galaxy-a6-linux@builder:~/galaxy-a6-linux$
```

The scripts have `-rwxr-xr-x` permissions (executable), the units and configuration have `-rw-r--r--`, and everything belongs to `root root`. The scripts' sizes may differ slightly if their comments changed in the repository.

---

**If `makepkg` finished with the message `Finished making`, and the package contains `.INSTALL`, two files in `etc/`, two scripts in `usr/bin/`, three units, and `zram-generator.conf` - the second package is ready in `out/pacman/`.**
