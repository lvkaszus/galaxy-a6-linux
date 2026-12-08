# 1. Dependencies

## 1.1. Introduction

This part, like [3. Downloading the Stock Firmware](../03-downloading-stock-firmware/01-dependencies.md), takes place entirely on the host, without any contact with the device itself - but this time, instead of downloading files, we will be unpacking and browsing the contents of the `vendor` partition image, extracted from the stock firmware downloaded in the previous part.

## 1.2. Overview of the individual dependencies

| Package / Dependency | What it's for |
| --- | --- |
| `lz4` | Decompressing `vendor.img.lz4` (provides the `unlz4` binary) |
| `android-tools` (Arch, Fedora) / `android-sdk-libsparse-utils` (Debian, Ubuntu) | Converting the `vendor.img` image from the Android sparse image format to a regular, "flat" ext4 image (provides the `simg2img` binary) |
| `e2fsprogs` | Browsing and extracting files from an ext4 image without mounting it (provides the `debugfs` binary) |

> 💡 **Important!** `e2fsprogs` here is a **host** (x86-64) dependency - not to be confused with the `e2fsprogs` binary built from scratch for the ARM64 architecture in part [5. Building the Linux System](../05-building-linux-system/01-build-environment-setup/01-build-tools-and-variables.md) - the `vendor.img` image is browsed directly on the host, not inside the chroot.

> 💡 **Important!** `tar` was not included in the table above - it's a standard tool, present on every Linux system without a separate installation.

## 1.3. Installing dependencies

<details markdown="1" open>
<summary><strong>Debian</strong></summary>

```bash
sudo apt update

sudo apt install -y lz4 android-sdk-libsparse-utils e2fsprogs
```

</details>

<details markdown="1">
<summary><strong>Ubuntu</strong></summary>

```bash
sudo apt update

sudo apt install -y lz4 android-sdk-libsparse-utils e2fsprogs
```

</details>

<details markdown="1">
<summary><strong>Fedora</strong></summary>

```bash
sudo dnf install -y lz4 android-tools e2fsprogs
```

</details>

<details markdown="1">
<summary><strong>Arch Linux</strong></summary>

```bash
sudo pacman -Syu --needed lz4 android-tools e2fsprogs
```

</details>

> ⚠️ **WARNING!** The `e2fsprogs` package is already installed by default on most distributions (it's a standard system component responsible, among other things, for handling `/boot` in ext4 format) - the installation commands above include it anyway, for certainty and completeness.

---

**With all dependencies installed, let's move on to explaining what we're doing in this part and why.**
