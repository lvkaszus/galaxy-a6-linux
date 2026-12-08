# 1. Dependencies for Preparing the musl Cross-Toolchain

## 1.1. Introduction

Chapter [1. Dependencies for Building the Linux Kernel](../02-linux-kernel/01-kernel-build-dependencies.md) already mentioned that to compile the kernel itself we use a GCC cross-toolchain based on the **glibc** library (`aarch64-linux-gnu-`), and that a separate cross-toolchain based on the **musl** library (`aarch64-linux-musl-`) would only be used in later stages of this project - that moment has now arrived.

> 💡 **Why do we even need a second, separate cross-toolchain?**
>
> The Linux kernel doesn't link against any userspace C library, so the choice between glibc and musl didn't matter there. The situation is completely different for tools such as **BusyBox** and **e2fsprogs**, described in later parts of this documentation - these are ordinary userspace programs, which **must** be linked against some C library in order to run at all.
>
> These programs will ultimately end up in the **initramfs** image - a minimal filesystem loaded directly into RAM by the kernel at a very early stage of boot, before the device's actual filesystem is even mounted. At this stage we cannot assume the presence of any shared library (`.so`) on disk - we need **fully static** binaries, independent of anything except the kernel itself.
>
> The **glibc** library technically allows static linking, but historically this hasn't been its strong point (among other things, issues with the NSS mechanism and functions using `dlopen()` in static binaries, as well as noticeably larger resulting executables). The **musl** library was designed from the ground up with clean, fully static linking in mind, and produces much smaller binaries - which makes it the natural choice for tools headed into the space-constrained initramfs image.

At this stage we don't need any build tools or compilers - unlike the Linux kernel, the musl cross-toolchain itself is **not compiled from scratch by us**. Instead, we'll fetch a ready-made, precompiled tool set from the **musl.cc** project, described in detail in the next chapter.

---

## 1.2. Dependencies Overview

| Package / Dependency | What is it for?                                                                                                                      |
| ---------------------| --------------------------------------------------------------------------------------------------------------------------------------|
| `wget`               | Command-line tool to fetch the cross-toolchain archive directly from the terminal, without needing a browser                        |
| `tar`                | Tool to unpack the fetched `.tgz` archive (a `gzip`-compressed tar archive)                                                           |
| `file`               | Diagnostic tool used later in this documentation to verify that the compiled files are fully static                                 |

> 💡 **Important!**
>
> Unlike the dependencies from the Linux kernel chapter, the tools above are in the vast majority of cases already present by default in your distribution's standard install (these are very basic system tools). The installation section below is therefore mostly a formality, meant to confirm their presence rather than to actually install anything new in most cases.

---

## 1.3. Installing the Dependencies

<details markdown="1" open>
<summary><strong>Debian</strong></summary>

```bash
sudo apt update

sudo apt install -y wget tar file
```

</details>

<details markdown="1">
<summary><strong>Ubuntu</strong></summary>

```bash
sudo apt update

sudo apt install -y wget tar file
```

</details>

<details markdown="1">
<summary><strong>Fedora</strong></summary>

```bash
sudo dnf install -y wget tar file
```

</details>

<details markdown="1">
<summary><strong>Arch Linux</strong></summary>

```bash
sudo pacman -Syu --needed wget tar file
```

</details>

---

## 1.4. Verifying the Installed Tools

After installing all the dependencies, it's worth verifying that the key tools are correctly available on the system, and checking their versions:

```bash
wget --version
tar --version
file --version
```

Example, correct output of the commands above should look similar to the one below:

```
galaxy-a6-linux@builder:~/galaxy-a6-linux$ wget --version
GNU Wget 1.25.0 built on linux-gnu.

[...]

Copyright (C) 2015 Free Software Foundation, Inc.
License GPLv3+: GNU GPL version 3 or later
<http://www.gnu.org/licenses/gpl.html>.
This is free software: you are free to change and redistribute it.
There is NO WARRANTY, to the extent permitted by law.

Originally written by Hrvoje Niksic <hniksic@xemacs.org>.
Please send bug reports and questions to <bug-wget@gnu.org>.

galaxy-a6-linux@builder:~/galaxy-a6-linux$ tar --version
tar (GNU tar) 1.35
Copyright (C) 2023 Free Software Foundation, Inc.
License GPLv3+: GNU GPL version 3 or later <https://gnu.org/licenses/gpl.html>.
This is free software: you are free to change and redistribute it.
There is NO WARRANTY, to the extent permitted by law.

galaxy-a6-linux@builder:~/galaxy-a6-linux$ file --version
file-5.46
magic file from /etc/magic:/usr/share/misc/magic

galaxy-a6-linux@builder:~/galaxy-a6-linux$
```

**If each of the commands above returns its version number without errors such as `command not found`, it means the environment is ready for the next step, which is fetching and preparing the musl cross-toolchain.**
