# 1. Cloning the Project Repository

## 1.1. Introduction

The rest of this documentation assumes that you already have a local copy of this project's repository, and that you run commands from its root directory (or from the `build/` and `out/` subdirectories that get created inside it as you work). This is the first, one-time step before moving on to device identification.

> ⚠️ **WARNING!** This entire build process is developed and tested exclusively on **Linux** - building the kernel, the cross-toolchain, and every package in this project assumes a Linux build machine, and isn't supported on Windows or macOS. The same goes for flashing: every step in this documentation that writes to the device (Heimdall) is currently only verified from Linux. The built images themselves likely also flash fine from Windows, since nothing about them is Linux-specific, but this hasn't been tested yet - treat it as unverified until this warning is updated.

## 1.2. Installing git

You need `git` to clone the repository. Many fresh installations don't have it. If `git --version` already prints a version, skip to the next section.

<details markdown="1" open>
<summary><strong>Debian</strong></summary>

```bash
sudo apt update

sudo apt install -y git
```

</details>

<details markdown="1">
<summary><strong>Ubuntu</strong></summary>

```bash
sudo apt update

sudo apt install -y git
```

</details>

<details markdown="1">
<summary><strong>Fedora</strong></summary>

```bash
sudo dnf install -y git
```

</details>

<details markdown="1">
<summary><strong>Arch Linux</strong></summary>

```bash
sudo pacman -Syu --needed git
```

</details>

## 1.3. Cloning the Repository Together with Submodules

The repository has several submodules (the Linux kernel, BusyBox, e2fsprogs, and the boot image tools) - clone them together in a single command:

```bash
git clone --recurse-submodules https://github.com/lvkaszus/galaxy-a6-linux.git
cd galaxy-a6-linux
```

> ⚠️ **WARNING!** If you cloned the repository without `--recurse-submodules` (or downloaded it as a plain `.zip` archive from GitHub), the submodule directories (e.g. `external/kernel`) will be empty. Populate them in the already-cloned repository with:
>
> ```bash
> git submodule update --init --recursive
> ```

---

**With a local copy of the repository in place, let's move on to identifying your device.**
