# 3. Flashing the BOOT and RECOVERY Images

## 3.1. Introduction

Both images, `boot.img` (the kernel, Stage 1 initramfs, and Device Tree, chapter [9. Boot Image](../05-building-linux-system/09-boot-image/01-boot-image-components.md)) and the TWRP image, are flashed with **a single Heimdall command** in a single **Download Mode** session. The first goes onto the **BOOT** partition, the second onto the **RECOVERY** partition.

> ⚠️ **WARNING!** After this step, the phone **will no longer boot Android** (see the warning in section 2.1). Don't interrupt the flashing, either with the cable or the buttons, until Heimdall prints the `upload successful` messages for both partitions.

---

## 3.2. Entering Download Mode

1. If the phone is on, turn it off: hold the **Power** button, and once the power options appear, tap **Power off** and confirm again.
2. Wait for the phone to fully turn off.
3. Hold both the **Volume Up (+)** and **Volume Down (-)** buttons together and simultaneously connect the phone to the computer with a USB cable to enter **Download Mode**.
4. When the warning screen `Warning - A custom OS can cause critical problems in phone [...]` appears, press the **Volume Up (+)** button to continue booting into Download Mode.

---

## 3.3. Flashing Both Images via Heimdall

If you're not sure whether the computer even sees the phone over USB, check this independently of Heimdall:

```bash
lsusb
```

Look for a line similar to this one (among the other USB devices connected to the computer):

```
Bus 008 Device 011: ID 04e8:685d Samsung Electronics Co., Ltd GT-I9100 Phone [Galaxy S II] (Download mode)
```

> 💡 **Important!** The name `GT-I9100 Phone [Galaxy S II]` is not an error or a mislabeled model - it's a generic USB descriptor that many Samsung phones (regardless of model) report while in Download Mode. What matters is that a device with this ID (`04e8:685d`) shows up in the list at all - that means the phone is correctly detected at the USB level.

While in the project's root directory, with the phone in Download Mode connected via USB cable, run:

```bash
sudo heimdall flash --no-reboot --BOOT out/images/boot.img --RECOVERY out/images/twrp.img
```

> 💡 **Important!** `--BOOT` and `--RECOVERY` are partition names from the phone's partition table (PIT), which Heimdall retrieves from the device at the start of the session. The `--no-reboot` option disables the automatic restart of the phone - we use it deliberately, to have time to get ready for the button combination in the next section, instead of racing a phone that would start rebooting on its own right after Heimdall finishes.

Example, correct output:

```
galaxy-a6-linux@builder:~/galaxy-a6-linux$ sudo heimdall flash --no-reboot --BOOT out/images/boot.img --RECOVERY out/images/twrp.img
Heimdall v2.2.2

Copyright (c) 2010-2017 Benjamin Dobell, Glass Echidna https://glassechidna.com.au
Copyright (c) 2021-2024 Henrik Grimler
This software is provided free of charge. Copying and redistribution is encouraged.

Initialising connection...
Detecting device...
Claiming interface...
Initialising protocol...
Protocol initialisation successful.

Beginning session...

Some devices may take up to 2 minutes to respond.
Please be patient!

Session begun.

Downloading device's PIT file...
PIT file download successful.

Uploading BOOT
100%
BOOT upload successful

Uploading RECOVERY
100%
RECOVERY upload successful

Ending session...
Releasing device interface...

galaxy-a6-linux@builder:~/galaxy-a6-linux$
```

> ⚠️ **WARNING! Don't go by the phone's screen - go by Heimdall's output on the computer.**
>
> During the flashing, the phone's screen shows `Downloading...` with a white progress bar. The bar will reach 100% **before** Heimdall finishes working on the computer side - that's just the state of the transfer itself, not the end of the whole operation. Don't move on to the next section until you see **both** `upload successful` lines in the terminal on the computer (`BOOT upload successful` and `RECOVERY upload successful`), followed by `Ending session...` and `Releasing device interface...` - just like in the example above.

> ⚠️ **WARNING! What to do if Heimdall reports `ERROR: Failed to send handshake!` or another error?**
>
> ```
> galaxy-a6-linux@builder:~/galaxy-a6-linux$ sudo heimdall flash --no-reboot --BOOT out/images/boot.img --RECOVERY out/images/twrp.img
> Heimdall v2.2.2
>
> Copyright (c) 2010-2017 Benjamin Dobell, Glass Echidna https://glassechidna.com.au
> Copyright (c) 2021-2024 Henrik Grimler
> This software is provided free of charge. Copying and redistribution is encouraged.
>
> Initialising connection...
> Detecting device...
> Claiming interface...
> Initialising protocol...
> ERROR: Failed to send handshake!
> ERROR: Protocol initialisation failed!
>
> Releasing device interface...
>
> galaxy-a6-linux@builder:~/galaxy-a6-linux$
> ```
>
> `lsusb` already confirmed that the phone is visible over USB - this error occurs one level higher, in the actual data transmission to the device. It's usually a connection issue:
>
> 1. Check that the cable isn't loose at either end - unplug it and plug it back in firmly.
> 2. Try a different cable that you know for certain is fully functional and meant for data transfer (not just charging).
> 3. Connect the phone directly to a USB port on the computer, without using any USB hubs.
> 4. If none of the above helps, restart the phone into Download Mode from scratch: hold **Volume Down (-) + Power** for about 7 seconds, and as soon as the screen goes black, immediately hold **Volume Up (+) + Volume Down (-)**, until the screen with the `Warning - A custom OS [...]` message appears again.
>
> After steps 1-3 the phone stays in Download Mode - just try the same Heimdall command again. After step 4 the phone enters Download Mode again from scratch, and only then should you run the command again.

---

## 3.4. Forcing an Immediate Boot into Recovery Mode

> ⚠️ **WARNING! This step is critical!**
>
> 1. Once Heimdall finishes successfully (see section 3.3), hold the **Volume Down (-)** and **Power** buttons together for about 7 seconds, to exit Download Mode.
> 2. When the phone's screen goes black (restart), **IMMEDIATELY** hold **Volume Up (+) + Power**, to force the phone to boot into the Recovery mode we just flashed.
>
> This is necessary because, after flashing the `BOOT` image, a normal phone startup now boots directly into Linux, and the filesystem isn't flashed yet. Stage 1 then waits up to 30 seconds for a partition labeled `linux-rootfs`, doesn't find it, and drops into an emergency shell (or, with the emergency shell disabled, into a halted state). Entering Recovery right after the restart avoids this problem.

> 💡 **Important! What to do if you missed the moment and the phone started booting Linux instead of Recovery?**
>
> Nothing is lost - you don't need to go back to Download Mode and reflash from scratch:
>
> 1. While Linux is booting, hold **Volume Down (-) + Power** for about 10 seconds, until the phone restarts.
> 2. When the screen suddenly goes black, **IMMEDIATELY** hold **Volume Up (+) + Power**, just like in step 2 above.
> 3. If it doesn't work, keep repeating - the phone goes back to the start of the boot process each time, so you get another chance to catch the moment.

---

**If the phone booted into TWRP, move on to configuring it.**
