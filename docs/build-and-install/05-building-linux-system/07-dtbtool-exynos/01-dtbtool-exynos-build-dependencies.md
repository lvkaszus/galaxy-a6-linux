# 1. Dependencies for Building the dtbtool-exynos Tool

## 1.1. Introduction

**dtbtool-exynos** is a small, standalone command-line tool (a fork of the original `dtbtool` from the Qualcomm/CodeAurora world, adapted for the Samsung Exynos SoC) that merges `.dtb` files into a single image with a `DTBH` header. This is the format understood by Samsung's bootloader (`S-Boot`), which uses it to select the Device Tree file matching the detected hardware revision of the motherboard (`hw_rev`).

We build the tool as a `pacman` package named **`galaxy-a6-dtbtool-exynos`**. It's invoked by the boot image updater (chapter [9. Boot Image](../09-boot-image/01-boot-image-components.md)) every time it assembles a new `boot.img`. This happens in the chroot during the rootfs build, as well as **on the phone itself** after a kernel update, so the tool must be a file for **ARM64**.

> ⚠️ **WARNING!** The tool is **cross-compiled** with the musl cross-toolchain, as a fully static file for ARM64, just like BusyBox and e2fsprogs. It isn't run on the build computer other than through the emulator (for verification).

> 💡 **Important!** This is the simplest component of this project in terms of build system: it uses neither Kbuild nor Autotools. It's a **single C source file**, which we compile directly with a single `gcc` command, with no configuration step.

---

## 1.2. Overview of Individual Dependencies

| Package / Dependency        | What is it for?                                                                                                                                                                                                                                  |
| ---------------------------| -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| `aarch64-linux-musl-gcc`  | The cross-compiler that builds the tool as a static file for ARM64. **Already prepared** in chapter [3. musl Cross-Toolchain for ARM64](../03-musl-arm64-cross-toolchain/01-cross-toolchain-dependencies.md).        |
| `makepkg`                 | Assembles the `pacman` package from the `PKGBUILD` file. Together with the `BUILDDIR` and `PKGDEST` variables, it is prepared by chapter [1. Build Tools and Variables](../01-build-environment-setup/01-build-tools-and-variables.md) of the part on environment setup. |
| Linux kernel sources        | From the kernel source tree (the `external/kernel` submodule, chapter [2. Linux Kernel](../02-linux-kernel/01-kernel-build-dependencies.md)) we take the code of the `libfdt` library (see below).                                                                                    |

> 💡 **Important!**
>
> **Why don't we need `libfdt-dev` or a native `gcc`?**
>
> dtbtool-exynos needs to **read** a few properties from each `.dtb` file (`model_info-chip`, `model_info-hw_rev`, `model_info-hw_rev_end`), in order to record in the `DTBH` header which hardware revision a given file supports. The **`libfdt`** library is used for parsing the Device Tree format. Instead of installing it system-wide, `PKGBUILD` **compiles it together with the tool** from three files (`fdt.c`, `fdt_ro.c`, `fdt_strerror.c`) from the kernel source tree. This way:
> - the library is statically linked, so the tool doesn't require any library on the phone,
> - you don't need the system's `libfdt` (or its headers) on the build computer,
> - the `libfdt` version always matches the Device Tree tree of the same kernel.
>
> A native `gcc` isn't needed, because the cross-compiler compiles all the code (the tool and `libfdt`).

> 💡 **Important!** Dependencies such as `git`, needed to fetch the sources, were installed in earlier parts and are not repeated here.

---

## 1.3. Installing Dependencies

This part needs no system packages beyond the `makepkg` tools from chapter [1. Build Tools and Variables](../01-build-environment-setup/01-build-tools-and-variables.md). If you already installed them there, skip the commands below. They are repeated here for readers who jump between chapters.

<details markdown="1" open>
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

<details markdown="1">
<summary><strong>Arch Linux</strong></summary>

```bash
sudo pacman -Syu --needed base-devel
```

</details>

The musl cross-toolchain is not a system package, you set it up in chapter [3. musl Cross-Toolchain for ARM64](../03-musl-arm64-cross-toolchain/01-cross-toolchain-dependencies.md). You fetch the kernel sources in chapter 2.

---

## 1.4. Verification

Check that the cross-compiler is available and that the `libfdt` sources are in place (run the commands from the project's root directory):

```bash
toolchains/aarch64-linux-musl-cross/bin/aarch64-linux-musl-gcc --version
ls external/kernel/scripts/dtc/libfdt/fdt.c external/kernel/scripts/dtc/libfdt/fdt_ro.c external/kernel/scripts/dtc/libfdt/fdt_strerror.c
```

Example, correct output:

```
galaxy-a6-linux@builder:~/galaxy-a6-linux$ toolchains/aarch64-linux-musl-cross/bin/aarch64-linux-musl-gcc --version
aarch64-linux-musl-gcc (GCC) 11.2.1 20211120
Copyright (C) 2021 Free Software Foundation, Inc.
This is free software; see the source for copying conditions.  There is NO
warranty; not even for MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.

galaxy-a6-linux@builder:~/galaxy-a6-linux$ ls external/kernel/scripts/dtc/libfdt/fdt.c external/kernel/scripts/dtc/libfdt/fdt_ro.c external/kernel/scripts/dtc/libfdt/fdt_strerror.c
external/kernel/scripts/dtc/libfdt/fdt.c
external/kernel/scripts/dtc/libfdt/fdt_ro.c
external/kernel/scripts/dtc/libfdt/fdt_strerror.c

galaxy-a6-linux@builder:~/galaxy-a6-linux$
```

The files will only appear once the kernel sources have been fetched in chapter 2. If `ls` reports `No such file or directory` and you haven't done that yet, come back to this chapter after finishing chapter 2.

**If the compiler returns a version, and all three files exist, you can move on to fetching the dtbtool-exynos sources.**
