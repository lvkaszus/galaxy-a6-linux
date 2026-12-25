# 1. Dependencies for Building the mkbootimg-osm0sis Tool

## 1.1. Introduction

**mkbootimg-osm0sis** is a fork of the classic, historical `mkbootimg` tool from the AOSP tree (`system/core`), maintained by a well-known XDA community developer, `osm0sis` (author of, among other things, AnyKernel). Unlike the modern, official `mkbootimg` from Google (written in Python, oriented exclusively toward newer `boot.img` header formats), this fork remains **written in C** and keeps support for the older, "Samsung" format variants, needed on this device. The repository provides **two** tools:

- `mkbootimg` assembles a boot image from the kernel, ramdisk and DTB,
- `unpackbootimg` does the opposite: it breaks a finished `boot.img` back down into its components (useful for inspecting images).

We build the tools as a `pacman` package named **`galaxy-a6-mkbootimg`**. It's invoked by the boot image updater (chapter [9. Boot Image](../09-boot-image/01-boot-image-components.md)) every time it assembles a new `boot.img`, in the chroot during the rootfs build and **on the phone itself** after a kernel update. Therefore, just like dtbtool-exynos (chapter [7. dtbtool-exynos Device Tree Blob Tool](../07-dtbtool-exynos/01-dtbtool-exynos-build-dependencies.md)), the tools are **cross-compiled** with the musl cross-toolchain, as fully static files for ARM64.

> 💡 **Important!** Just as with dtbtool-exynos, there is no configuration step here: it's a handful of C source files compiled with `make`, with no `./configure` and no `menuconfig`.

---

## 1.2. Overview of Individual Dependencies

| Package / Dependency        | What is it for?                                                                                                                                                                                                                                  |
| ---------------------------| -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| `aarch64-linux-musl-gcc`  | The cross-compiler that builds both tools as static files for ARM64. **Already prepared** in chapter [3. musl Cross-Toolchain for ARM64](../03-musl-arm64-cross-toolchain/01-cross-toolchain-dependencies.md).  |
| `make`                    | Drives the build based on the bundled `Makefile`. You already have it from earlier parts.                                                                                                                                                           |
| `makepkg`                 | Assembles the `pacman` package from the `PKGBUILD` file. Together with the `BUILDDIR` and `PKGDEST` variables, it is prepared by chapter [1. Build Tools and Variables](../01-build-environment-setup/01-build-tools-and-variables.md) of the part on environment setup. |

> 💡 **Important!**
>
> **Why don't we need any library, e.g. `libssl-dev`?** mkbootimg-osm0sis doesn't use an external system library. The checksums (`SHA1`, `SHA256`) embedded in the `boot.img` header are computed by its **own implementation, bundled with the sources**, of `libmincrypt` (the `libmincrypt/` directory, derived from AOSP's minimalist cryptographic library). The `Makefile` compiles it into a static `libmincrypt.a` library before building `mkbootimg`.

> 💡 **Important!** A native `gcc` isn't needed here: the cross-compiler compiles all the code. Dependencies such as `git`, needed to fetch the sources, were installed in earlier parts and are not repeated here.

---

## 1.3. Installing Dependencies

This part needs no system packages beyond `make` and the `makepkg` tools from chapter [1. Build Tools and Variables](../01-build-environment-setup/01-build-tools-and-variables.md). If you already installed them in earlier parts, skip the commands below. They are repeated here for readers who jump between chapters.

<details markdown="1" open>
<summary><strong>Debian</strong></summary>

```bash
sudo apt update

sudo apt install -y make makepkg pacman-package-manager fakeroot libarchive-tools
```

</details>

<details markdown="1">
<summary><strong>Ubuntu</strong></summary>

```bash
sudo apt update

sudo apt install -y make makepkg pacman-package-manager fakeroot libarchive-tools
```

</details>

<details markdown="1">
<summary><strong>Fedora</strong></summary>

```bash
sudo dnf install -y make pacman fakeroot bsdtar
```

</details>

<details markdown="1">
<summary><strong>Arch Linux</strong></summary>

```bash
sudo pacman -Syu --needed base-devel
```

</details>

The musl cross-toolchain is not a system package, you set it up in chapter [3. musl Cross-Toolchain for ARM64](../03-musl-arm64-cross-toolchain/01-cross-toolchain-dependencies.md).

---

## 1.4. Verification

Check that the cross-compiler is available (run the command from the project's root directory):

```bash
toolchains/aarch64-linux-musl-cross/bin/aarch64-linux-musl-gcc --version
```

Example, correct output:

```
galaxy-a6-linux@builder:~/galaxy-a6-linux$ toolchains/aarch64-linux-musl-cross/bin/aarch64-linux-musl-gcc --version
aarch64-linux-musl-gcc (GCC) 11.2.1 20211120
Copyright (C) 2021 Free Software Foundation, Inc.
This is free software; see the source for copying conditions.  There is NO
warranty; not even for MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.

galaxy-a6-linux@builder:~/galaxy-a6-linux$
```

**If the compiler returns a version, you can move on to fetching the mkbootimg-osm0sis sources.**
