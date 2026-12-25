# 1. Dependencies for Building the Linux Kernel

## 1.1. Introduction

Before we move on to configuring and cross-compiling the Linux kernel for the ARM64 architecture, we need to properly prepare the build environment - that is, install the set of tools and libraries the kernel build process itself requires. These are tools run **on the build machine**, not code that ends up in the final kernel image. This means we install them through the package manager of the system the build will run on, and we do not compile them from source.

Some of these dependencies are always required (e.g. the C compiler, `make`), while others only apply to specific kernel configuration options (e.g. `libssl-dev` when module signing is enabled) - the list below covers the set needed for all the typical build scenarios in this project.

We build the kernel as a `pacman` package named **`galaxy-a6`**, with the `make pacman-pkg` command, which the kernel source tree itself provides (the `scripts/package/PKGBUILD` file). So besides the build tools, you also need `makepkg` and the `BUILDDIR` and `PKGDEST` variables, which chapter [1. Build Tools and Variables](../01-build-environment-setup/01-build-tools-and-variables.md) of the build environment setup part prepares.

> 💡 **Important!**
>
> **To compile the Linux kernel itself we use the classic GCC cross-toolchain based on the glibc library (`aarch64-linux-gnu-`). We are not yet using the musl toolchain (`aarch64-linux-musl-`) at this stage. It will only be used in later stages of this project!** (to build the BusyBox and e2fsprogs system tool sets, which enable interaction with ext4 filesystems)
>
> The Linux kernel does not link against any userspace C library (libc), so the choice between glibc and musl has no practical significance here - using musl to compile the kernel itself would bring no benefit, and would only needlessly complicate the build process.

---

## 1.2. Dependencies Overview

| Package / Dependency          | What is it for?                                                                                                                                                                                         |
| ------------------------------| ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| `aarch64-linux-gnu-gcc`       | Cross-compiler GCC generating machine code for the target ARM64 (aarch64) architecture, run on the x86-64 host - this is what actually compiles the kernel                                             |
| `aarch64-linux-gnu-binutils`  | Set of binary tools (assembler, linker, `objcopy`, `objdump`, etc.) for the target ARM64 architecture, required together with the cross-compiler                                                       |
| `gcc` / `build-essential`     | Native C compiler and basic build tools (including `make`, `ld`) required to compile the kernel's helper tools (e.g. `fixdep`, `kconfig`) run on the host during the build                             |
| `make`                        | Tool controlling the entire kernel build process based on `Makefile` files                                                                                                                              |
| `bison` and `flex`            | Parser generators used by the kernel's configuration system (`Kconfig`) to process configuration files                                                                                                  |
| `libncurses-dev`              | Library required by the kernel's interactive configuration interface, `make menuconfig`                                                                                                                  |
| `libssl-dev`                  | Library required when generating keys and signing kernel modules (the `CONFIG_MODULE_SIG` option and certificate generation)                                                                           |
| `libelf-dev`                  | Library required by `objtool` and for handling the BTF (BPF Type Format) format, used, among other things, for kernel debugging                                                                        |
| `bc`                          | Command-line calculator used by kernel build scripts for calculations during configuration                                                                                                              |
| `git`                         | Required to fetch the kernel sources and to apply any patches with `git apply`                                                                                                                          |
| `python3`                     | Required by some of the kernel's helper scripts (including the generation of certain configuration files and diagnostic tools)                                                                         |
| `perl`                        | Required by some kernel build scripts (including version header generation)                                                                                                                             |
| `rsync`                       | Used during kernel header installation (`make headers_install`)                                                                                                                                          |
| `xz-utils` / `zstd` / `lz4`   | Compression tools used optionally when generating compressed kernel images, depending on the chosen compression method. `zstd` is also used by `makepkg` to compress the finished package               |
| `makepkg`                     | Assembles the kernel into a `pacman` package (`.pkg.tar.zst`). Installed and verified in chapter 1 of the build environment setup part                                                                  |
| `gettext`, `kmod`, `pahole` (the `dwarves` package on Fedora), `tar` | Tools listed in the `makedepends` field of the `PKGBUILD` shipped with the kernel. Some of them are only used by optional packages (kernel headers, debug symbols) that we don't build, but we install them as a precaution so the build doesn't stop on an unusual configuration |

---

## 1.3. Installing the Dependencies

Below are ready-made install commands for various Linux distributions, covering both the native tools and the `aarch64-linux-gnu-*` cross-toolchain. Use the section matching the distribution currently running on your build machine.

> 💡 **Important!**
>
> Package names may differ slightly between versions and derivatives of the distributions listed (e.g. Linux Mint, Pop!_OS based on Ubuntu, or Manjaro based on Arch Linux) - if the given command returns an error about a missing package, check its exact name in your distribution's repository.

---

<details markdown="1" open>
<summary><strong>Debian</strong></summary>

```bash
sudo apt update

sudo apt install -y build-essential libncurses-dev bison flex libssl-dev libelf-dev bc git python3 perl rsync xz-utils zstd lz4 gettext kmod pahole tar gcc-aarch64-linux-gnu binutils-aarch64-linux-gnu
```

</details>

<details markdown="1">
<summary><strong>Ubuntu</strong></summary>

```bash
sudo apt update

sudo apt install -y build-essential libncurses-dev bison flex libssl-dev libelf-dev bc git python3 perl rsync xz-utils zstd lz4 gettext kmod pahole tar gcc-aarch64-linux-gnu binutils-aarch64-linux-gnu
```

</details>

<details markdown="1">
<summary><strong>Fedora</strong></summary>

```bash
sudo dnf install -y gcc make ncurses-devel bison flex openssl-devel elfutils-libelf-devel bc git python3 perl rsync xz zstd lz4 gettext kmod dwarves tar gcc-aarch64-linux-gnu binutils-aarch64-linux-gnu
```

</details>

<details markdown="1">
<summary><strong>Arch Linux</strong></summary>

```bash
sudo pacman -Syu --needed base-devel ncurses bison flex openssl libelf bc git python perl rsync xz zstd lz4 gettext kmod pahole tar aarch64-linux-gnu-gcc aarch64-linux-gnu-binutils
```

</details>

---

## 1.4. Verifying the Installed Tools

After installing all the dependencies, it's worth verifying that the key tools are correctly available on the system, and checking their versions:

```bash
gcc --version
make --version
git --version
python3 --version
aarch64-linux-gnu-gcc --version
makepkg --version
```

Example, correct output of the commands above should look similar to the one below (the version numbers on your system will differ):

```
galaxy-a6-linux@builder:~/galaxy-a6-linux$ gcc --version
gcc (GCC) 16.2.1 20260810
Copyright (C) 2026 Free Software Foundation, Inc.
This is free software; see the source for copying conditions.  There is NO
warranty; not even for MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.

galaxy-a6-linux@builder:~/galaxy-a6-linux$ make --version
GNU Make 4.4.1
Built for x86_64-pc-linux-gnu
Copyright (C) 1988-2023 Free Software Foundation, Inc.
License GPLv3+: GNU GPL version 3 or later <https://gnu.org/licenses/gpl.html>
This is free software: you are free to change and redistribute it.
There is NO WARRANTY, to the extent permitted by law.

galaxy-a6-linux@builder:~/galaxy-a6-linux$ git --version
git version 2.56.1

galaxy-a6-linux@builder:~/galaxy-a6-linux$ python3 --version
Python 3.14.10

galaxy-a6-linux@builder:~/galaxy-a6-linux$ aarch64-linux-gnu-gcc --version
aarch64-linux-gnu-gcc (GCC) 16.2.0
Copyright (C) 2026 Free Software Foundation, Inc.
This is free software; see the source for copying conditions.  There is NO
warranty; not even for MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.

galaxy-a6-linux@builder:~/galaxy-a6-linux$ makepkg --version
makepkg (pacman) 7.1.0
Copyright (c) 2006-2025 Pacman Development Team <pacman-dev@lists.archlinux.org>.
Copyright (C) 2002-2006 Judd Vinet <jvinet@zeroflux.org>.

galaxy-a6-linux@builder:~/galaxy-a6-linux$
```

The last command (`aarch64-linux-gnu-gcc --version`) is especially important. If it returns the currently installed version without errors, it means the cross-toolchain was installed correctly and can be used later in the build by setting the `CROSS_COMPILE=aarch64-linux-gnu-` variable during kernel configuration and compilation.

**If each of the commands above returns its version number without errors such as `command not found`, it means the environment is ready for the next step, which is choosing and fetching the Linux kernel sources.**
