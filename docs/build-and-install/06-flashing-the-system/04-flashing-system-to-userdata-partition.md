# 4. Flashing the System to the USERDATA Partition

## 4.1. Introduction

**TWRP (Team Win Recovery Project)** is a popular, open-source, custom recovery that replaces Samsung's factory Recovery mode. Besides the standard features (backups, formatting partitions), it provides the **ADB Sideload** mechanism, which lets you send and install any zip from the computer. That's exactly how we'll flash the filesystem, in the second half of this chapter (section 4.5 onward). Before we do that, we need to allow modifications in TWRP and format the `/data` partition.

---

## 4.2. Allowing Modification of the System Partition

Once TWRP boots, on the first startup it will ask whether to keep the system partition read-only. Drag the bottom slider (**Swipe to Allow Modifications**) to allow modification.

---

## 4.3. Formatting the User Data Partition (`/data`)

The factory `/data` partition is encrypted with Android's encryption mechanism (FBE, File-Based Encryption), which TWRP by default can't decrypt without the password or screen lock code set in Android. For TWRP to be able to mount this partition correctly, we format it, which irreversibly removes the encryption along with all user data.

1. On the TWRP main screen, tap **"Wipe"**, then **"Format Data"**.
2. TWRP will ask for confirmation: type `yes` into the text field and confirm with the blue button on the on-screen keyboard.

> ⚠️ **WARNING!** This operation **irreversibly deletes all user data** from the `/data` partition (apps, photos, contacts, messages, etc.). If there's anything on the phone you want to keep, back it up **before** this step.

---

## 4.4. Rebooting into Recovery Mode

Once TWRP finishes formatting:

1. Go back to the TWRP main screen and select **"Reboot"**.
2. Select **"Recovery"**, to reboot the phone into Recovery mode (instead of into the system).
3. TWRP may ask whether to install the TWRP app into the system: tap **"Do Not Install"**.
4. After rebooting, TWRP will again ask for permission to modify the system partition: drag the bottom slider (**Swipe to Allow Modifications**), just like in section 4.2.

> 💡 **Important!** We don't install the TWRP app into the system, since it isn't needed for the next steps and would only take up space.

---

## 4.5. Flashing the System onto the USERDATA Partition

The filesystem (`rootfs.img`) is written to the **USERDATA** partition using the `galaxy-a6-rootfs-flash.zip` zip (chapter [12. TWRP Flashable Zip](../05-building-linux-system/12-twrp-flashable-zip/01-preparing-files.md)). We install it from TWRP using the **ADB Sideload** method: the computer sends the zip over the USB cable, and the script inside it (`update-binary`) unpacks the image and writes it directly to the partition, without an intermediate copy on the device.

At the end, the script **reads the partition back and compares its `sha256` checksum** against the one stored in the zip, only then reporting success. This way you know whether the write succeeded before you reboot the phone.

> ⚠️ **WARNING!** The system zip contains everything you entered in chapter 6 of the rootfs part, including any Wi-Fi password from the optional step 6.13. Don't share it with anyone.

---

## 4.6. Starting ADB Sideload in TWRP

1. With the phone running TWRP, on the TWRP main screen tap **"Advanced"**, then **"ADB Sideload"**, and drag the bottom slider (**Swipe to Start Sideload**) to start listening for an incoming zip.
2. On the computer, check whether the phone is visible to ADB:

```bash
adb devices
```

Example, correct output (the phone's serial number will be different):

```
galaxy-a6-linux@builder:~/galaxy-a6-linux$ adb devices
List of devices attached
5200xxxxxxxx952f	sideload

galaxy-a6-linux@builder:~/galaxy-a6-linux$
```

The **`sideload`** status means TWRP is waiting for the zip.

---

## 4.7. Sending the Zip

While in the project's root directory, run:

```bash
adb sideload out/images/galaxy-a6-rootfs-flash.zip
```

On the computer, `adb` prints the transfer progress (`serving: '...' (~NN%)`). On the phone's screen, TWRP shows the script's logs: a banner with a penguin, the name of the found `USERDATA` partition, the image and partition sizes, and then the following stages:

```
Updating partition details...
...done
Full SELinux support is present.
MTP Enabled
Starting ADB sideload feature...
Installing zip file '/sideload/package.zip'

+-------------+        .--.
|             |       |o_o |
|   Samsung   |       |:_/ |
|   Exynos    |      //   \ \
|    7870     |     (|     | )
|             |    /'\_   _/`\
+-------------+    \___)=(___/

Galaxy A6 Linux - rootfs.img Flasher

Made with <3 by Lukasz Lebiedzinski (@lvkaszus)

GitHub: https://github.com/lvkaszus/galaxy-a6-linux

USERDATA partition: /dev/block/platform/13540000.
dwmmc0/by-name/USERDATA
rootfs.img size: 3221225472 bytes
USERDATA size: 25153241088 bytes

Writing rootfs.img to USERDATA, this will take a
few minutes...
Write finished, verifying checksum...

Checksum matches - rootfs.img was written correctly.
Done!
```

What the script does:

1. **`Writing rootfs.img to USERDATA, this will take a few minutes...`**: writing the image. Takes a few minutes.
2. **`Write finished, verifying checksum...`**: reading the partition back and computing the `sha256` checksum. **This takes longer than the write itself**, since the script reads the whole 3 GiB. On the computer, `adb` may already look finished at this point, while the phone is still working, so **wait for the message on the phone's screen**, not for the prompt on the computer.
3. **`Checksum matches - rootfs.img was written correctly.`** and **`Done!`**: the write succeeded, you can reboot the phone.

> 💡 **Important!** The script refuses to start the write if the size of `rootfs.img` is not a multiple of 1 MiB, and stops with `ERROR: rootfs.img size is not a multiple of 1 MiB! Aborting before writing anything.` An image built as described in chapter 10 of the rootfs part always meets this condition, because its size is set in MiB.

> ⚠️ **WARNING!** If you see the message **`ERROR: USERDATA checksum does not match rootfs.img from the zip! DO NOT reboot the device - try flashing the zip again.`**, **do NOT reboot the phone!** The message itself doesn't say what caused it and the script only knows that the checksum doesn't match. Just before it, the script prints both checksums, `Expected checksum:` (from the zip) and `Actual checksum:` (read back from the partition). One possible cause is that `rootfs.img.sha256` in the zip comes from a different `rootfs.img` than the one in `rootfs.img.gz`, for example when you rebuilt the image after computing the checksum (see section [1.5](../05-building-linux-system/12-twrp-flashable-zip/01-preparing-files.md#15-checksum-of-rootfsimg) of the TWRP flashable zip chapter). Another is a transfer that was interrupted midway (e.g. an `adb: failed to read command: Success` message somewhere in the middle of the progress). To try again:
>
> 1. Go back to the TWRP main screen and start **ADB Sideload** again (section 4.6), then send the zip again (section 4.7).
> 2. If that doesn't help, or `adb devices` doesn't see the phone in the `sideload` state at all, kill and restart the ADB daemon, then check the device list again:
>
> ```bash
> adb kill-server
> adb devices
> ```
>
> and only then send the zip again (section 4.7).
> 3. If the error keeps happening, check the zip on the computer:
>
> ```bash
> unzip -t out/images/galaxy-a6-rootfs-flash.zip
> ```
>
> This command checks the CRC checksums of all the files inside the zip. If it returns an error, the zip is corrupted - build it again (chapter [12. TWRP Flashable Zip](../05-building-linux-system/12-twrp-flashable-zip/01-preparing-files.md)).

---

## 4.8. Rebooting

After the `Done!` message:

1. Tap **"Reboot System"** in TWRP.
2. If TWRP asks about installing the TWRP app into the system, tap **"Do Not Install"**.

The phone now boots from the boot image flashed in chapter 3, and Stage 1 finds the filesystem on `USERDATA`.

---

**The filesystem is flashed and verified. All that's left is the first boot of Linux.**
