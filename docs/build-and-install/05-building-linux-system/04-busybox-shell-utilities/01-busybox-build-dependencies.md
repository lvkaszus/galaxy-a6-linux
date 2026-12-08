# 1. Dependencies for Building the BusyBox Toolset

## 1.1. Introduction

**BusyBox** is a single executable that combines trimmed-down, but fully functional implementations of dozens of basic Unix system tools (`ls`, `cp`, `mount`, `sh`, `mkdir`, `grep`, and many others) - instead of dozens of separate executables, we get one static file, to which the other names refer via symbolic/hard links. It's this file that, once compiled, ends up in the preliminary boot image (**initramfs**), providing the basic shell environment needed during the early stage of the device's boot.

> 💡 **Important!**
>
> **BusyBox uses exactly the same build system (Kbuild) as the Linux kernel** - the same `make menuconfig` interface, the same `Kconfig` file format, and a very similar source directory structure. If you've already gone through chapter [2. Linux Kernel](../02-linux-kernel/01-kernel-build-dependencies.md) of this documentation, much of the process below will already be familiar to you.
>
> To compile BusyBox itself we'll use the **musl cross-toolchain** (`aarch64-linux-musl-`), set up in the previous documentation part - [3. musl Cross-Toolchain for ARM64](../03-musl-arm64-cross-toolchain/01-cross-toolchain-dependencies.md). We don't install it again in this chapter (see section 1.2 below) - the rest of the dependency list covers only **additional** tools specific to the BusyBox build process itself, which we haven't had a chance to install yet.

---

## 1.2. Dependencies Overview

| Package / Dependency      | What is it for?                                                                                                                                                                                                                                                                               |
| ---------------------------| -----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| `aarch64-linux-musl-gcc`  | The cross-compiler that will compile BusyBox as a fully static executable for the target ARM64 architecture - **already set up** in chapter [3. musl Cross-Toolchain for ARM64](../03-musl-arm64-cross-toolchain/01-cross-toolchain-dependencies.md), we don't install it again in this chapter |
| `gcc` / `build-essential` | Native C compiler and basic build tools, required to compile a few Kbuild helper tools run on the host during configuration                                                                                                                                                                  |
| `make`                    | Tool controlling the entire build process based on `Makefile` files, exactly as with the Linux kernel                                                                                                                                                                                         |
| `bison` and `flex`        | Parser generators used by the `Kconfig` configuration system (the same mechanism as in the Linux kernel) to process configuration files                                                                                                                                                      |
| `libncurses-dev`          | Library required by the interactive `make menuconfig` configuration interface                                                                                                                                                                                                                 |
| `perl`                    | Used by BusyBox's internal build scripts, among other things to process the help text of individual applets before embedding it into the final binary                                                                                                                                       |
| `bzip2`                   | Command-line tool used, when the `CONFIG_FEATURE_COMPRESS_USAGE` option is enabled, to compress the built-in help text (`--help`) embedded directly into the BusyBox binary                                                                                                                  |

> 💡 **Important!**
>
> **Why does a native `gcc` show up here, if we use the musl cross-toolchain to compile BusyBox?**
>
> These two compilers shouldn't be confused - they play completely different roles:
> - **`aarch64-linux-musl-gcc`** (the cross-toolchain from the previous chapter) compiles BusyBox's **target executable** for the ARM64 architecture, which will end up on the phone.
> - The **native `gcc`** (the one in the table above) compiles only **Kbuild's own helper tools** (e.g. the `mconf`/`conf` engine responsible for `make menuconfig`), which need to run directly on your build machine (x86-64) during configuration - they never end up on the target device.
>
> This is exactly the same situation you already encountered in chapter [1. Dependencies for Building the Linux Kernel](../02-linux-kernel/01-kernel-build-dependencies.md) - there too, `aarch64-linux-gnu-gcc` (the cross-compiler, for the kernel itself) appeared alongside the native `gcc`/`build-essential` (for helper tools like `fixdep`, `kconfig`). BusyBox, sharing the same build infrastructure as the kernel, has exactly the same need.

> 💡 **Important!**
>
> Dependencies such as `git` or `wget`, needed respectively to fetch the sources (via a git submodule) and the musl cross-toolchain, were already installed in earlier parts of this documentation and are not repeated here.
>
> We build BusyBox as a `pacman` package, so you also need `makepkg` and the `BUILDDIR` and `PKGDEST` variables, set up by chapter [1. Build Tools and Variables](../01-build-environment-setup/01-build-tools-and-variables.md) in the build environment setup part. They are not repeated here.

---

## 1.3. Installing the Dependencies

<details markdown="1" open>
<summary><strong>Debian</strong></summary>

```bash
sudo apt update

sudo apt install -y build-essential libncurses-dev bison flex perl bzip2
```

</details>

<details markdown="1">
<summary><strong>Ubuntu</strong></summary>

```bash
sudo apt update

sudo apt install -y build-essential libncurses-dev bison flex perl bzip2
```

</details>

<details markdown="1">
<summary><strong>Fedora</strong></summary>

```bash
sudo dnf install -y gcc make ncurses-devel bison flex perl bzip2
```

</details>

<details markdown="1">
<summary><strong>Arch Linux</strong></summary>

```bash
sudo pacman -Syu --needed base-devel ncurses bison flex perl bzip2
```

</details>

---

## 1.4. Verifying the Installed Tools

After installing all the dependencies, it's worth verifying that the key tools are correctly available on the system, and checking their versions:

```bash
gcc --version
make --version
perl --version
bzip2 --version
```

Example, correct output of the commands above should look similar to the one below:

```
galaxy-a6-linux@builder:~/galaxy-a6-linux$ gcc --version
gcc (Debian 14.2.0-19) 14.2.0
Copyright (C) 2024 Free Software Foundation, Inc.
This is free software; see the source for copying conditions.  There is NO
warranty; not even for MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.

galaxy-a6-linux@builder:~/galaxy-a6-linux$ make --version
GNU Make 4.4.1
Built for x86_64-pc-linux-gnu
Copyright (C) 1988-2023 Free Software Foundation, Inc.
License GPLv3+: GNU GPL version 3 or later <https://gnu.org/licenses/gpl.html>
This is free software: you are free to change and redistribute it.
There is NO WARRANTY, to the extent permitted by law.

galaxy-a6-linux@builder:~/galaxy-a6-linux$ perl --version

This is perl 5, version 40, subversion 1 (v5.40.1) built for x86_64-linux-gnu-thread-multi
(with 48 registered patches, see perl -V for more detail)

Copyright 1987-2025, Larry Wall

Perl may be copied only under the terms of either the Artistic License or the
GNU General Public License, which may be found in the Perl 5 source kit.

Complete documentation for Perl, including FAQ lists, should be found on
this system using "man perl" or "perldoc perl".  If you have access to the
Internet, point your browser at https://www.perl.org/, the Perl Home Page.

galaxy-a6-linux@builder:~/galaxy-a6-linux$ bzip2 --version
bzip2, a block-sorting file compressor.  Version 1.0.8, 13-Jul-2019.

   Copyright (C) 1996-2019 by Julian Seward.

   This program is free software; you can redistribute it and/or modify
   it under the terms set out in the LICENSE file, which is included
   in the bzip2 source distribution.

   This program is distributed in the hope that it will be useful,
   but WITHOUT ANY WARRANTY; without even the implied warranty of
   MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
   LICENSE file for more details.

galaxy-a6-linux@builder:~/galaxy-a6-linux$
```

> 💡 **Important!**
>
> It's also worth making sure the musl cross-toolchain from chapter [3. musl Cross-Toolchain for ARM64](../03-musl-arm64-cross-toolchain/01-cross-toolchain-dependencies.md) is still visible in the current terminal session (if you're opening a new terminal since setting it up, recall section [2.6. Adding the Cross-Toolchain to the `PATH` Environment Variable](../03-musl-arm64-cross-toolchain/02-fetching-and-preparing-cross-toolchain.md)):
>
> ```bash
> aarch64-linux-musl-gcc --version
> ```
>
> Example, correct output of the above command should look similar to the one below:
>
> ```
> galaxy-a6-linux@builder:~/galaxy-a6-linux$ aarch64-linux-musl-gcc --version
> aarch64-linux-musl-gcc (GCC) 11.2.1 20211120
> Copyright (C) 2021 Free Software Foundation, Inc.
> This is free software; see the source for copying conditions.  There is NO
> warranty; not even for MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.
>
> galaxy-a6-linux@builder:~/galaxy-a6-linux$
> ```

**If each of the commands above returns its version number without errors such as `command not found`, it means the environment is ready for the next step, which is choosing and fetching the BusyBox sources.**
