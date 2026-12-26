# 1. Project Packages Overview

## 1.1. Introduction

Everything specific to this phone is packed into `pacman` packages (`.pkg.tar.zst`), the same format Arch Linux ARM uses to deliver its entire system. Thanks to this:

- a single `pacman -U` in the rootfs is enough to copy files, set ownership, enable services, and run hooks (e.g. building the boot image),
- `pacman` remembers which file belongs to which package, so on update it removes files that the new version no longer has,
- the same packages are installed on a running phone, so a later update is a single command (`pacman -U`).

The tools for building packages (`makepkg`, `fakeroot`, the `BUILDDIR` and `PKGDEST` variables, the `-f -d` options, and `CARCH`) are described in chapter [1. Build Tools and Variables](../01-build-environment-setup/01-build-tools-and-variables.md) of the build environment setup part, so we won't repeat it here.

---

## 1.2. All the Project's Packages

Eleven packages make up the system. You've already built most of them in previous parts, and in this part you build the last four (highlighted in the table):

| Package                      | What it contains                                                                                           | Where it's built                                    |
| ----------------------------| -------------------------------------------------------------------------------------------------------------| -----------------------------------------------------|
| `galaxy-a6`                 | the kernel, modules, and Device Tree files                                                                     | chapter 2 (Linux Kernel)                            |
| `galaxy-a6-busybox`         | static BusyBox for Stage 1                                                                                   | chapter 4                                          |
| `galaxy-a6-e2fsprogs`       | static e2fsprogs tools for Stage 1                                                                          | chapter 5                                          |
| `galaxy-a6-stage1`          | the `init` scripts and the Stage 1 directory skeleton                                                        | chapter 6                                          |
| `galaxy-a6-dtbtool-exynos`  | the DTB file merging tool                                                                                    | chapter 7                                          |
| `galaxy-a6-mkbootimg`       | `mkbootimg` and `unpackbootimg`                                                                              | chapter 8                                          |
| `galaxy-a6-bootimg`         | the boot image updater and hook                                                                             | chapter 9                                          |
| **`galaxy-a6-firmware`**    | the four WiFi and Bluetooth firmware files                                                                   | **this part, chapter 2**                           |
| **`galaxy-a6-system`**      | `systemd` services, scripts, zram and `mkinitcpio` configuration                                             | **this part, chapter 3**                           |
| **`galaxy-a6-base`**        | a meta-package: a single `pacman -U` installs the whole base system                                         | **this part, chapter 4**                           |
| **`galaxy-a6-audio`**       | a meta-package: sound through PipeWire (optional)                                                            | **this part, chapter 4**                           |

The `firmware`, `system`, `base`, and `audio` packages only contain files and shell scripts (architecture `any`), so they're built on the x86-64 machine **without** `CARCH=aarch64` and without the cross-toolchain.

> 💡 **Important!** The build-time system requirements (`gcc`, the cross-toolchain, etc.) are described in earlier parts. For the packages in this part, you don't need anything beyond `makepkg` from the build environment setup part.

---

## 1.3. Build Order and Versions

You build the packages independently of each other, but **install them together** in the rootfs with a single command (the rootfs part). All the project's packages built in this documentation land in a single directory, `out/pacman/`, so **keep only one version of each package in it**. If you build a package after changing the version number in `PKGBUILD`, and the old file stays in the directory, installing all the files at once (`pacman -U out/pacman/*.pkg.tar.zst`) will fail, because `pacman` will get two versions of the same package:

```
error: 'out/pacman/galaxy-a6-firmware-1.0.0-1-any.pkg.tar.zst': duplicate target
```

Before installing, remove any outdated files from `out/pacman/`. You'll see them by listing the directory's contents: `ls out/pacman/`.

Two variables in `PKGBUILD` set a package's version number: `pkgver` (the version, e.g. `1.0.0`) and `pkgrel` (the release number of that version, e.g. `1`). The full version is `pkgver-pkgrel`, e.g. `1.0.0-1`. When you change a package's contents, bump `pkgrel` so `pacman` updates the installed package (`pacman` only updates when the version is higher).

The commands in this documentation use `*` in place of the version, e.g. `galaxy-a6-stage1-*-any.pkg.tar.zst`, so they keep working after a package gets a new version. Version numbers you see in example outputs and in the quoted `PKGBUILD` excerpts are only illustrations, yours will differ.

---

**You now know the full set of packages. Let's start with the firmware package.**
