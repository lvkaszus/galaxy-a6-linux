# 2. Dependencies and Files to Flash

## 2.1. Introduction

In this part, you flash onto the phone what you built in part [5. Building the Linux System](../05-building-linux-system/01-build-environment-setup/01-build-tools-and-variables.md). The phone will get, in order:

1. The **boot image** (`boot.img`) onto the `BOOT` partition and the **TWRP environment** onto the `RECOVERY` partition, with a single Heimdall command in **Download Mode** (chapter 3),
2. **TWRP configuration** (allowing modifications, formatting `/data`) and the **filesystem** (`rootfs.img`) onto the `USERDATA` partition, via a zip installed from TWRP using the **ADB Sideload** method (chapter 4),
3. After the restart, **Linux** boots (chapter 5).

> ⚠️ **WARNING! This is the step after which the phone stops booting Android.**
>
> Overwriting the `BOOT` partition with the image from this documentation and writing the filesystem to `USERDATA` replace the factory system. From this point on, the phone will no longer boot Android, unless you flash back the factory firmware downloaded in part [3. Downloading the Stock Firmware](../03-downloading-stock-firmware/01-dependencies.md). So keep those files if you want a way back. Before flashing, also make sure the bootloader is unlocked and the Google and Samsung accounts are signed out (chapter [1. Preparing the Device for Flashing](01-preparing-device-for-flashing.md) of this part).

On the computer you don't need any cross-toolchain or build tools, just ready-made programs to communicate with the phone.

---

## 2.2. Overview of the Individual Dependencies

| Package / Dependency          | What is it for?                                                                                                                                                                                      |
| ------------------------------| ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| `heimdall`                   | An open-source, cross-platform tool for flashing Samsung firmware. Communicates with the phone in **Download Mode** and flashes images onto the selected partitions (`BOOT`, `RECOVERY`).                        |
| `adb` (Android Debug Bridge) | Communicates with the phone in **Recovery** mode. We use it to send the system zip via the **ADB Sideload** mechanism (the `adb sideload` command).                                                |
| `wget`                       | Downloading files from the terminal (the TWRP image).                                                                                                                                                |

> 💡 **Important!** Heimdall is only needed while the phone is in **Download Mode** (chapter 3). From the first TWRP boot onward, all further communication happens via **ADB Sideload**.

---

## 2.3. Installing Dependencies

Use the section matching the distribution on the computer you'll be flashing the phone from.

> 💡 **Important!** Package names may differ slightly between versions and derivatives of the distributions listed. If the given command returns an error about a missing package, check its exact name in your distribution's repository.

<details markdown="1" open>
<summary><strong>Debian</strong></summary>

```bash
sudo apt update

sudo apt install -y wget heimdall-flash adb
```

</details>

<details markdown="1">
<summary><strong>Ubuntu</strong></summary>

```bash
sudo apt update

sudo apt install -y wget heimdall-flash adb
```

</details>

<details markdown="1">
<summary><strong>Fedora</strong></summary>

```bash
sudo dnf install -y wget heimdall android-tools
```

</details>

<details markdown="1">
<summary><strong>Arch Linux</strong></summary>

```bash
sudo pacman -Syu --needed wget heimdall android-tools
```

</details>

---

## 2.4. Verifying the Installed Tools

```bash
heimdall version
adb version
wget --version
```

Example, correct output (version numbers may differ; for `wget --version` only the first line is shown):

```
galaxy-a6-linux@builder:~/galaxy-a6-linux$ heimdall version
v2.2.2

galaxy-a6-linux@builder:~/galaxy-a6-linux$ adb version
Android Debug Bridge version 1.0.41
Version 37.0.0p1-android-tools
Installed as /usr/bin/adb
Running on Linux 7.3.6-zen1-2-zen (x86_64)

galaxy-a6-linux@builder:~/galaxy-a6-linux$ wget --version
GNU Wget 1.25.0 built on linux-gnu.
[...]

galaxy-a6-linux@builder:~/galaxy-a6-linux$
```

**If each command returns a version number, and not an error like `command not found`, the tools are ready.**

---

## 2.5. Files You'll Be Flashing

You need three files. Two of them you built in part 5, and you'll download the TWRP image in section 2.6:

| File                                        | Where from?                                                                                             | Where does it go?                     |
| ---------------------------------------------| ---------------------------------------------------------------------------------------------------------| --------------------------------------|
| `out/images/boot.img`                       | extracted from `rootfs.img` in section [11.6 of the rootfs part](../05-building-linux-system/11-rootfs-arch-linux-arm/11-preparing-output-files.md) | the `BOOT` partition (chapter 3)      |
| `out/images/twrp.img`                       | downloaded in section 2.6                                                                                | the `RECOVERY` partition (chapter 3)  |
| `out/images/galaxy-a6-rootfs-flash.zip`     | built in chapter [12. TWRP Flashable Zip](../05-building-linux-system/12-twrp-flashable-zip/01-preparing-files.md) | the `USERDATA` partition (chapter 4)  |

Check that the boot image and the zip exist in `out/images/` (run the command from the project's root directory):

```bash
ls -lh out/images/boot.img out/images/galaxy-a6-rootfs-flash.zip
```

Example, correct output:

```
galaxy-a6-linux@builder:~/galaxy-a6-linux$ ls -lh out/images/boot.img out/images/galaxy-a6-rootfs-flash.zip
-rw-r--r-- 1 galaxy-a6-linux galaxy-a6-linux  24M Dec  6 22:42 out/images/boot.img
-rw-r--r-- 1 galaxy-a6-linux galaxy-a6-linux 379M Dec  6 23:00 out/images/galaxy-a6-rootfs-flash.zip

galaxy-a6-linux@builder:~/galaxy-a6-linux$
```

While you're at it, save the boot image's checksum, since it'll be useful for verifying the write in chapter 5:

```bash
sha256sum out/images/boot.img
```

Example output:

```
galaxy-a6-linux@builder:~/galaxy-a6-linux$ sha256sum out/images/boot.img
8d936def87efd94f1e7220535cee06dd551fb7decc76a17aed3d3b7ed71d0135  out/images/boot.img

galaxy-a6-linux@builder:~/galaxy-a6-linux$
```

---

## 2.6. Downloading the TWRP Image

This project doesn't distribute its own TWRP - we use an old, but still working, unofficial build for `a6lte` (Samsung Galaxy A6 2018) from 2018, created by **salvo_giangri**, announced in the thread [\[RECOVERY\]\[UNOFFICIAL\] TWRP 3.2.3.0 for Galaxy A6 (International)](https://xdaforums.com/t/recovery-unofficial-twrp-3-2-3-0-for-galaxy-a6-international.3819741/) on XDA (device tree contributors on GitHub: **BlackMesa123**, **Dyneteve**). If you have an issue with this particular build, or want to check whether the link is still current, that thread is the right place to ask - not this documentation.

Download the image directly from the GitHub release linked in the same thread, straight into `out/images/` under a shorter name (while in the project's root directory):

```bash
wget -O out/images/twrp.img https://github.com/TwrpBuilder/android_device_samsung_a6ltexx/releases/download/TWRP-3.2.3-TwrpBuilder-2018-11-26_20-43/TWRP-3.2.3-TwrpBuilder-a6ltexx-2018-11-26_20-43.img
```

Example, correct output:

```
galaxy-a6-linux@builder:~/galaxy-a6-linux$ wget -O out/images/twrp.img https://github.com/TwrpBuilder/android_device_samsung_a6ltexx/releases/download/TWRP-3.2.3-TwrpBuilder-2018-11-26_20-43/TWRP-3.2.3-TwrpBuilder-a6ltexx-2018-11-26_20-43.img
--2026-12-06 23:56:06--  https://github.com/TwrpBuilder/android_device_samsung_a6ltexx/releases/download/TWRP-3.2.3-TwrpBuilder-2018-11-26_20-43/TWRP-3.2.3-TwrpBuilder-a6ltexx-2018-11-26_20-43.img
Resolving github.com (github.com)... 140.82.121.4
Connecting to github.com (github.com)|140.82.121.4|:443... connected.
HTTP request sent, awaiting response... 302 Found
Location: https://release-assets.githubusercontent.com/[...] [following]
[...]
HTTP request sent, awaiting response... 200 OK
Length: 26683392 (25M) [application/octet-stream]
Saving to: 'out/images/twrp.img'

     0K .......... .......... .......... .......... ..........  0%  891K 29s
    50K .......... .......... .......... .......... ..........  0% 1.76M 22s
[...]
 26000K .......... .......... .......... .......... .......... 99%  176M 0s
 26050K ........                                              100% 14.9T=1.4s

2026-12-06 23:56:08 (18.1 MB/s) - 'out/images/twrp.img' saved [26683392/26683392]

galaxy-a6-linux@builder:~/galaxy-a6-linux$
```

> 💡 GitHub redirects the download to a signed, temporary link (`release-assets.githubusercontent.com`) - that's normal, `wget` follows the redirect automatically. The final file size is `26683392` bytes.

> ⚠️ **WARNING!**
>
> Make sure the TWRP image you're downloading is intended **exactly** for the `a6ltexx`/`a6lte` variant (Samsung Galaxy A6 2018). Images intended for other variants or models, even very similarly named ones, may fail to boot correctly or damage the Recovery partition.

---

**If the tools work and all three files are in place, you can move on to flashing the images onto the phone.**
