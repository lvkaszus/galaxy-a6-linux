# 1. Preparing the Files

## 1.1. Introduction

In this chapter, we package `rootfs.img` (built in chapter [11. Arch Linux ARM Rootfs](../11-rootfs-arch-linux-arm/01-rootfs-build-dependencies.md)) into a zip that TWRP will install like any other flashable package - via `adb sideload` from a computer, or from the **Install** menu directly on the device, without manually looking up the partition by `by-name`.

The zip only deals with the **USERDATA** partition, i.e. `rootfs.img` itself. The **RECOVERY** (TWRP) and **BOOT** (`boot.img`) partitions have their own, separate flashing process through Heimdall - you flash TWRP and `boot.img` in part [6. Flashing the System to the Phone](../../06-flashing-the-system/01-preparing-device-for-flashing.md). This zip doesn't touch either of those two partitions.

> ⚠️ **WARNING! `adb sideload` has a historical file size limit - 2 GiB.** Older builds of `minadbd` (the ADB daemon used by recovery in sideload mode) counted the file size as a signed 32-bit integer, which truncates anything above `2147483647` bytes - attempting to sideload a larger file ends in immediate, silent failure (`Total xfer: 0.00x`, with no logs at all on the device's side). `rootfs.img` itself weighs several GB, so for `adb sideload` to have a chance of working, we compress it before packaging it (section 1.6) - compressed, it fits comfortably under this limit. If you hit this limit anyway, see [3. adb sideload Fails Right Away on a Large Zip](../../../troubleshooting/03-adb-sideload-fails-on-large-zip.md).

The source of the script that performs the flashing (`update-binary`) is located in the project's repository, under `src/twrp-zip/`:

```
src/twrp-zip/
└── META-INF/com/google/android/
    ├── update-binary      (the flashing script, executed by TWRP)
    └── updater-script     (a dummy file, all the logic is in update-binary)
```

The final zip will contain five files, in four groups:

- `rootfs.img.gz` - the image compressed with `gzip`, added to the zip **without additional compression** (`zip -0`), so that `update-binary` can stream it straight onto the partition (through `gunzip`) without writing anything to the device as an intermediate step,
- `rootfs.img.size` - the size of the **uncompressed** `rootfs.img` in bytes, for a sanity check before writing,
- `rootfs.img.sha256` - the checksum of the **uncompressed** `rootfs.img`, for verification after writing,
- `META-INF/com/google/android/` - the flashing script and the dummy file.

We prepare the three `rootfs.img.*` files in this chapter; the finished `META-INF/` is just copied, in the next chapter.

## 1.2. Installing the Tools

You need `zip` to build the archive, and `unzip` to check its contents in chapter 3. They are not installed by default on every system (a fresh Debian has neither, and the error looks like `bash: zip: command not found`). The other tools used in this chapter (`gzip`, `sha256sum`, `stat` and `awk`) are standard and normally already there.

<details markdown="1" open>
<summary><strong>Debian</strong></summary>

```bash
sudo apt update

sudo apt install -y zip unzip
```

</details>

<details markdown="1">
<summary><strong>Ubuntu</strong></summary>

```bash
sudo apt update

sudo apt install -y zip unzip
```

</details>

<details markdown="1">
<summary><strong>Fedora</strong></summary>

```bash
sudo dnf install -y zip unzip
```

</details>

<details markdown="1">
<summary><strong>Arch Linux</strong></summary>

```bash
sudo pacman -Syu --needed zip unzip
```

</details>

## 1.3. Working Directory

Being in the project's root directory, we create a working directory and move into it:

```bash
mkdir -p build/images
cd build/images
```

> 💡 The `build/images/` directory is only used to prepare the zip and isn't used by the earlier parts. If it already exists (e.g. from a previous attempt at building the zip), `mkdir -p` won't change anything, so **make sure it doesn't already contain old** `rootfs.img.gz`, `rootfs.img.size`, `rootfs.img.sha256`, or `galaxy-a6-rootfs-flash.zip` files. The following sections overwrite them, but `zip` would append new files to an **existing** archive instead of starting fresh.

## 1.4. Size of rootfs.img

We save the size of `rootfs.img` (from the `out/images/` directory, where it landed in chapter [11. Arch Linux ARM Rootfs](../11-rootfs-arch-linux-arm/01-rootfs-build-dependencies.md)) in bytes, to a file - `update-binary` will use it for a sanity check before writing to the partition:

```bash
stat -c %s ../../out/images/rootfs.img > rootfs.img.size
cat rootfs.img.size
```

Example, correct output:

```
galaxy-a6-linux@builder:~/galaxy-a6-linux/build/images$ stat -c %s ../../out/images/rootfs.img > rootfs.img.size

galaxy-a6-linux@builder:~/galaxy-a6-linux/build/images$ cat rootfs.img.size
3221225472

galaxy-a6-linux@builder:~/galaxy-a6-linux/build/images$
```

## 1.5. Checksum of rootfs.img

We compute `sha256sum` - `update-binary` will compare it against the checksum read back from the USERDATA partition after writing, before letting the device reboot:

```bash
sha256sum ../../out/images/rootfs.img | awk '{print $1"  rootfs.img"}' > rootfs.img.sha256
cat rootfs.img.sha256
```

> 💡 `awk` here replaces the `../../out/images/rootfs.img` path printed by `sha256sum` with just the name `rootfs.img` - that's the only name this file will exist under in the zip, so that's the only one that makes sense in this file.

Example, correct output (this may take a few seconds, `rootfs.img` is several GB):

```
galaxy-a6-linux@builder:~/galaxy-a6-linux/build/images$ sha256sum ../../out/images/rootfs.img | awk '{print $1"  rootfs.img"}' > rootfs.img.sha256

galaxy-a6-linux@builder:~/galaxy-a6-linux/build/images$ cat rootfs.img.sha256
fdc37dec49440fcf2d80241014a57bf5c5d7596c7c1a55a2440bc69092e2562c  rootfs.img

galaxy-a6-linux@builder:~/galaxy-a6-linux/build/images$
```

> ⚠️ **WARNING!** This checksum has to come from the exact same, final `rootfs.img` that landed in `out/images/` - if you rebuild `rootfs.img` again in [chapter 10](../11-rootfs-arch-linux-arm/10-building-rootfs-img.md) of the Arch Linux ARM rootfs part after this step (e.g. after some change), you have to come back to this section and compute the checksum again.

## 1.6. Compressing rootfs.img

```bash
gzip -c ../../out/images/rootfs.img > rootfs.img.gz
ls -lh rootfs.img.gz
```

> 💡 `rootfs.img` is mostly empty, never-written ext4 blocks (the whole image has a size fixed in advance in [chapter 10](../11-rootfs-arch-linux-arm/10-building-rootfs-img.md) of the Arch Linux ARM rootfs part, regardless of how much data it actually contains) - that's why it compresses very well, even though the data inside it (binaries, libraries) is already dense.

This may take a few minutes. `gzip` without any extra flags uses the default, level-six compression, which in testing gave a good balance between time and output size (the highest, level nine, compressed only slightly more, but took more than three times as long).

Example, correct output:

```
galaxy-a6-linux@builder:~/galaxy-a6-linux/build/images$ gzip -c ../../out/images/rootfs.img > rootfs.img.gz

galaxy-a6-linux@builder:~/galaxy-a6-linux/build/images$ ls -lh rootfs.img.gz
-rw-r--r-- 1 galaxy-a6-linux galaxy-a6-linux 379M Dec  6 23:00 rootfs.img.gz

galaxy-a6-linux@builder:~/galaxy-a6-linux/build/images$
```

> ⚠️ **WARNING!** If your `rootfs.img.gz` comes out closer to 2 GiB (e.g. after adding much larger packages in [chapter 10](../11-rootfs-arch-linux-arm/10-building-rootfs-img.md) of the Arch Linux ARM rootfs part) - that's a real risk for `adb sideload` (see the warning in section 1.1). In that case, consider uninstalling unused packages before building `rootfs.img`, or installing this zip from the **Install** menu on the device instead of via `adb sideload` - that path doesn't have this limit.

---

**With the size, checksum, and compressed image ready, we can package everything into the finished zip.**
