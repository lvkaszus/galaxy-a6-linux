# 1. Build Tools and Variables

## 1.1. Introduction

We build every component of this project (the kernel, BusyBox, e2fsprogs, the boot image tools, system services and firmware) as **`pacman` packages** (`.pkg.tar.zst`), the same format Arch Linux ARM uses to ship its entire system. Each package has a `PKGBUILD` file in the `packages/` directory of the project repository (the kernel uses the `PKGBUILD` shipped with its sources), and is built with a single `makepkg` command. We then install the packages into the rootfs, and update them on the running phone with a plain `pacman -U`.

This chapter sets up everything shared by the build of every one of these packages, so later parts refer back here instead of repeating the same explanations.

---

## 1.2. Tools Overview

| Tool       | What is it for?                                                                                                                                                          |
| -----------| ------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `makepkg`  | Reads a `PKGBUILD` file and assembles it into a `.pkg.tar.zst` package. Part of the `pacman` project.                                                                   |
| `fakeroot` | Lets `makepkg` record `root:root` ownership inside the package without running the whole process as root. This way, the files from the package belong to root once installed. |
| `bsdtar`   | Packs and unpacks archives (part of `libarchive`), used by `makepkg`. We also use it to inspect the contents of finished packages (`bsdtar -tvf`).                      |

---

## 1.3. Installing the Tools

> ⚠️ **WARNING!** We verified building packages in this documentation **only on Arch Linux** (`makepkg` version 7.1.0). The `makepkg` package also exists in the Debian (bookworm 6.0.2, trixie 7.0.0), Ubuntu (24.04: 6.0.2) and Fedora (`pacman` 7.1.0) repositories, but the commands for those distributions **were not tested by us**, and Debian 12 and Ubuntu 24.04 ship an older version of `makepkg` than the one we built with.

<details markdown="1" open>
<summary><strong>Arch Linux</strong></summary>

```bash
sudo pacman -Syu --needed base-devel
```

The `base-devel` group contains `pacman` with `makepkg`, `fakeroot`, and the build tools.

</details>

<details markdown="1">
<summary><strong>Debian</strong></summary>

```bash
sudo apt update

sudo apt install -y makepkg pacman-package-manager fakeroot libarchive-tools
```

</details>

<details markdown="1">
<summary><strong>Ubuntu</strong></summary>

```bash
sudo apt update

sudo apt install -y makepkg pacman-package-manager fakeroot libarchive-tools
```

</details>

<details markdown="1">
<summary><strong>Fedora</strong></summary>

```bash
sudo dnf install -y pacman fakeroot bsdtar
```

</details>

---

## 1.4. Verifying the Installed Tools

```bash
makepkg --version
```

Example, correct output (the version number may differ):

```
[galaxy-a6-linux@builder galaxy-a6-linux]$ makepkg --version
makepkg (pacman) 7.1.0
Copyright (c) 2006-2025 Pacman Development Team <pacman-dev@lists.archlinux.org>.
Copyright (C) 2002-2006 Judd Vinet <jvinet@zeroflux.org>.

[galaxy-a6-linux@builder galaxy-a6-linux]$
```

---

## 1.5. Working and Output Directories

Following this documentation's convention, working files go into `build/`, and the finished results into `out/`. `makepkg` reads these locations from the environment variables `BUILDDIR` (the working directory) and `PKGDEST` (where the finished package lands). These must be **absolute paths**, because `makepkg` changes into the package's directory before using them, so a relative path would point to the wrong place. Set them from the project's root directory:

```bash
export BUILDDIR="$PWD/build/pacman"
export PKGDEST="$PWD/out/pacman"

mkdir -p "$BUILDDIR" "$PKGDEST"
```

> 💡 **Important!** These variables apply only to the current terminal session. If you close it, set them again from the project's root directory before building the next package - without them, `makepkg` would leave the working files and the finished package inside the directory that holds the `PKGBUILD`, within the repository.

---

## 1.6. `makepkg` Options Used in This Documentation

We build packages with the `makepkg -f -d` command, and packages for the ARM64 architecture additionally with `CARCH=aarch64`:

```bash
makepkg -f -d                    # "any" packages (just files and scripts)
CARCH=aarch64 makepkg -f -d      # packages compiled for the phone (ARM64)
```

- **`-f`** overwrites an already-built package of the same version.
- **`-d`** (`--nodeps`) skips checking runtime dependencies (the `depends` field in the `PKGBUILD`) on the build host. By default `makepkg` checks them even when the package will never be run here, and without `-d` it would stop, for instance, on a package you don't have on your computer:

  ```
  ==> Checking runtime dependencies...
  ==> Missing dependencies:
    -> zram-generator
  ==> ERROR: Could not resolve all dependencies.
  ```

  `pacman` will check these dependencies only once the package is installed into the rootfs.

- **`CARCH=aarch64`** tells `makepkg` that you're building a package for the `aarch64` architecture. Packages compiled for the phone have `arch=('aarch64')` in their `PKGBUILD`, while your computer is `x86_64`, so without this variable `makepkg` refuses:

  ```
  ==> ERROR: galaxy-a6-busybox is not available for the 'x86_64' architecture.
  ```

  The `CARCH` variable also sets the architecture recorded in the finished package (`Architecture : aarch64`). The `-A` (`--ignorearch`) option would work around this error, but it would mark the package as `x86_64`, so we don't use it.

> 💡 **Important!** Packages with `arch=('any')` (services, scripts, firmware, Stage 1 files) contain only files and shell scripts, so they build without `CARCH`. The same `pacman -U` will later install them into the ARM64 rootfs.

---

## 1.7. Compiler Flags from `makepkg.conf`

`makepkg` sets the build environment's compiler flags from your computer's `/etc/makepkg.conf` (`CFLAGS`, `CXXFLAGS`, `LDFLAGS`, `MAKEFLAGS`), e.g. `-march=x86-64`. During cross-compilation for ARM64 this breaks the build (the `aarch64` compiler doesn't know `-march=x86-64`), which is why the `PKGBUILD` of every package compiled for the phone has `!buildflags` and `!makeflags` entries in `options`, which don't pass these flags through. Details and an example error are in the chapter on the BusyBox package.

---

**If `makepkg --version` returns a version number, and the `BUILDDIR` and `PKGDEST` variables are set - you can move on to configuring ARM64 emulation.**
