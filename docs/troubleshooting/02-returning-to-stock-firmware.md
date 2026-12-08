# 2. Returning to Stock Firmware

## 2.1. Introduction

This chapter is for two situations: something is seriously broken (the Linux system doesn't boot, a partition got corrupted, or you just want a clean slate to start the installation over), or you simply want the device back to a normal, stock Samsung phone - to use it as one again, or to sell it.

> ⚠️ **WARNING! This replaces the entire device software, the same way as the original installation did - just in the other direction.**
>
> Flashing stock firmware overwrites the `BOOTLOADER`, `BOOT`, `RECOVERY`, `SYSTEM`, `USERDATA`, and every other partition listed in the command in section 2.7, with the original Samsung software. After this procedure, the Linux system installed via this documentation is **completely gone** - there's no in-between state. If you want to reinstall Linux afterward, you'll need to go through this entire documentation again from the start.

> 💡 **Important! This does NOT undo the Knox warranty trip.**
>
> Flashing the custom `boot.img`/TWRP images back in part [6. Flashing the System to the Phone](../build-and-install/06-flashing-the-system/01-preparing-device-for-flashing.md) already permanently flipped the Knox warranty bit (`WARRANTY VOID: 0x1` in Download Mode) at that point - this is a one-way, physical fuse on the chip, and no amount of reflashing stock firmware afterward reverses it. Returning to stock restores a working, official Android system, but **not** the original warranty status.

---

## 2.2. Prerequisites

You need the exact same stock firmware files you already downloaded and saved in part [3. Downloading the Stock Firmware](../build-and-install/03-downloading-stock-firmware/01-dependencies.md) - specifically, the five `.tar.md5` files (`BL`, `AP`, `CP`, `CSC`, `HOME_CSC`) saved in `out/stock-firmware/` (see section 7 of that part).

> ⚠️ **WARNING!** If you don't have these files anymore (e.g. you only kept the Linux installation's output files and deleted `out/stock-firmware/` to save space), go back and download them now, before continuing. Make sure to download a version matching the **exact CSC** of your specific device (part [2. Device Identification](../build-and-install/02-device-identification.md), section 2.5) - flashing a CSC belonging to a different regional/carrier variant than what originally shipped on your device can cause network or carrier-branding issues, even if the rest of the firmware flashes successfully.

---

## 2.3. Installing Additional Dependencies

Besides `heimdall` (already installed if you've gone through part [6. Flashing the System to the Phone](../build-and-install/06-flashing-the-system/02-dependencies-and-files-to-flash.md)), you also need `lz4`, to decompress some of the images packed inside the firmware archives.

> 💡 **Important!** `tar` isn't listed below - it's a standard tool, present on every Linux system without a separate installation.

<details markdown="1" open>
<summary><strong>Debian</strong></summary>

```bash
sudo apt update

sudo apt install -y lz4 heimdall-flash
```

</details>

<details markdown="1">
<summary><strong>Ubuntu</strong></summary>

```bash
sudo apt update

sudo apt install -y lz4 heimdall-flash
```

</details>

<details markdown="1">
<summary><strong>Fedora</strong></summary>

```bash
sudo dnf install -y lz4 heimdall
```

</details>

<details markdown="1">
<summary><strong>Arch Linux</strong></summary>

```bash
sudo pacman -Syu --needed lz4 heimdall
```

</details>

---

## 2.4. Extracting the Firmware Archives

From the project's root directory, create a working directory and move into it:

```bash
mkdir -p build/stock-firmware-restore && cd build/stock-firmware-restore
```

Then unpack all five `.tar.md5` files from `out/stock-firmware/` into it:

```bash
for file in ../../out/stock-firmware/*.tar.md5; do tar -xvf "$file"; done
```

Some of the images inside are additionally compressed with LZ4 (`.img.lz4`, `.bin.lz4`) - decompress all of them in place:

```bash
lz4 -dm --rm *.lz4
```

> 💡 **Important!** Whether any files are LZ4-compressed at all depends on the specific firmware version - older packages may not use LZ4 compression for any of their images. If the command above reports that no `*.lz4` files were found, that's expected in that case - there's simply nothing to decompress, and you can move on to the next section.

---

## 2.5. Locating the PIT File

One of the extracted files, usually from the `CSC` or `HOME_CSC` archive, is the device's **PIT** (Partition Information Table) - a file describing the exact partition layout this specific firmware expects, named after the device and CSC (e.g. `A6LTE_EUR_OPEN.pit`).

```bash
ls *.pit
```

You can inspect its contents (the full list of partitions and their names) with:

```bash
heimdall print-pit --file <name>.pit
```

> 💡 **Important!** We flash with this specific PIT file (section 2.7), instead of relying on the one Heimdall would otherwise read live from the device, to guarantee every partition name resolves exactly the way this particular stock firmware expects it to - matching the two up precisely matters here, since we're writing to every partition on the device, not just `BOOT`/`RECOVERY` like in the original installation.

---

## 2.6. Preparing the Device for Flashing

> 💡 **Important!** Unlike the original installation, we can't assume the device currently has a working, responsive software layer to turn it off from (that may well be exactly the problem you're here to fix) - so, instead, we force a hardware power-off directly, regardless of whatever is currently happening on screen (frozen, boot-looping, or not booting at all):

1. Hold **Volume Down (-) + Power** together for about **7-10 seconds**, until the screen goes black (a forced power-off, which works regardless of the current software state) - if the phone was already off, this step simply does nothing extra.
2. As soon as the screen goes black, **IMMEDIATELY** hold both the **Volume Up (+)** and **Volume Down (-)** buttons together, and simultaneously connect the phone to the computer with a USB cable, to force it straight into **Download Mode**.
3. When the warning screen `Warning - A custom OS can cause critical problems in phone [...]` appears, press the **Volume Up (+)** button to continue booting into Download Mode.

> ⚠️ **WARNING!** If you miss the moment and the phone boots normally (or keeps boot-looping) instead of entering Download Mode, nothing is lost - just repeat step 1 and try catching the moment again. This button combination always takes priority over whatever is happening in software, precisely because it's meant to work even when the software layer is completely broken.

---

## 2.7. Flashing the Full Stock Firmware via Heimdall

With the phone in Download Mode, connected via USB, from the `build/stock-firmware-restore/` directory:

```bash
sudo heimdall flash --pit <name>.pit --BOOT boot.img --RECOVERY recovery.img --SYSTEM system.img --USERDATA userdata.img --VENDOR vendor.img --CM cm.bin --PARAM param.bin --BOOTLOADER sboot.bin --RADIO modem.bin --CACHE cache.img --HIDDEN hidden.img --ODM odm.img --OMR omr.img
```

> 💡 **Important!** Unlike the command in part 6 (section 3.3), there's no `--no-reboot` here - once Heimdall finishes, the phone reboots on its own straight into the freshly flashed stock Android, which is exactly what we want this time (there's no custom Stage 1/Recovery dance to coordinate).

> ⚠️ **WARNING!** This flashes **every** partition listed above in a single session - don't disconnect the cable or interrupt the phone until Heimdall prints `upload successful` for all of them, followed by `Ending session...` and `Releasing device interface...`, exactly like in the single-partition flash in part 6 (section 3.3). Interrupting a multi-partition flash midway is far riskier than interrupting the `BOOT`/`RECOVERY`-only flash from the original installation, since it can leave critical partitions like `BOOTLOADER` in a half-written state.

> ⚠️ **WARNING!** If Heimdall reports a connection error (e.g. `Failed to send handshake!`), see the troubleshooting steps for the same error in part 6 (section 3.3) - the cause and the fix are identical.

---

## 2.8. First Boot and Initial Setup

The phone reboots automatically once Heimdall finishes. The first boot after a full stock restore takes noticeably longer than usual (a stock `Optimizing apps` / `Android is starting` screen) - this is normal, since the `CSC` archive triggers a full factory-reset-equivalent wipe of `USERDATA`. Afterward, the phone starts the regular Samsung Setup Wizard, exactly as it would out of the box.

> 💡 **Important! If you're planning to reinstall Linux later, read this now.**
>
> A full stock restore counts as one of the events that resets the **KG State** counter back to **Prenormal** (see [1. Working Around a KG State Lock When OEM Unlocking Is Unavailable](01-kg-state-oem-unlock-bypass.md), section 1.1 - "installing official Samsung software" is explicitly listed there as one of the triggers). If you go through this chapter and then decide to reinstall Linux, expect to go through that KG State bypass procedure again, before `OEM unlocking` becomes available in Developer options.

---

## 2.9. [OPTIONAL] Re-locking the Bootloader

If you're returning to stock to sell the device, or simply want it to look and behave as close to factory-original as possible, you can re-lock the bootloader:

1. Repeat the steps from part [6. Flashing the System to the Phone](../build-and-install/06-flashing-the-system/01-preparing-device-for-flashing.md), section 1.4 ("Enabling Developer Options"), to re-unlock the hidden **Developer options** menu (it's always hidden by default on a fresh/reset system, regardless of bootloader state).
2. Go to **Developer options** and turn the **OEM unlocking** toggle **off**.

> 💡 **Important!** This re-locks the bootloader itself (the `OEM LOCK` value in Download Mode goes back to **ON**), but, as mentioned in section 2.1, does **not** reset the Knox warranty bit - `WARRANTY VOID` stays at **0x1** permanently, regardless of the current lock state of the bootloader.

---

**The device is now back to a fully working, stock Samsung Android system.**
