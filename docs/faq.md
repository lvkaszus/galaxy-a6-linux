# FAQ

## Will this replace my Android?

No. This project **removes** Android from the phone and replaces it with a full-fledged Linux operating system (Arch Linux ARM). You can't install apps made for Android on it by default, and there's no Google Play Store. The phone stops being limited by Android and becomes a full-fledged pocket computer, with the same freedom to configure it as on a real Linux PC. The build process documented here installs console/SSH access only by default - a lightweight graphical environment (desktop, graphical terminal, file manager) is an optional step described in [section 5.8 of the Build and install part](build-and-install/05-building-linux-system/11-rootfs-arch-linux-arm/05-updating-system-and-installing-packages-in-chroot.md#58-optional-graphical-environment). GPU acceleration on this phone is only partially working (the Mali-T830 runs the mainline Panfrost driver, but the image is still shown through the bootloader's simple framebuffer, with no vsync, a CPU copy of every frame, and the xfwm4 compositor crashing, so compositing has to be disabled), which is why the recommendation is limited to something lightweight, not a full environment like GNOME or KDE Plasma. You'll find the current scope of hardware support in [Status](status.md).

## Will I lose the ability to make calls and send text messages?

The system described in this documentation currently has no support for the telephony stack (modem/RIL). If you need a phone for regular calls and texts, this project is **not** a good choice for you. See [Status](status.md) for the current scope of hardware support.

## Is this safe? Can I "brick" my phone?

Installing any custom operating system on a device requires unlocking the bootloader and overwriting the factory partitions, which immediately **voids the manufacturer's warranty** and carries real risk. The documentation walks through the process step by step with verification at every stage specifically to minimize that risk, but there's never a full guarantee. Follow the steps in the order given, and don't move on if any verification fails.

## What phones does this work on?

The project is developed and tested on the **Samsung Galaxy A6 (2018)**, model **SM-A600FN** (codename `a6lte`, Samsung Exynos 7870 SoC). Other model designations of the same phone (e.g. `SM-A600F`, `SM-A600G`, `SM-A600GN`, `SM-A600A`, differing by region or number of SIMs) are still the same platform under the hood, so they will most likely also boot and work normally, though there's no full guarantee of that, since not all of them have been tested. A completely different phone, e.g. the **Galaxy A6+ (2018)**, is a different model with a different SoC (Snapdragon, not Exynos 7870) and is not compatible with this project.

## Why do I need to extract WiFi/Bluetooth blobs from the stock firmware?

The drivers for this phone's WiFi and Bluetooth chips require closed binary files (firmware) that the manufacturer only ships with its stock software. The project doesn't redistribute these files - each person extracts them from their own, legally downloaded firmware, following the exact process described in [4. Extracting the WiFi and Bluetooth Blobs](build-and-install/04-extracting-wifi-bluetooth-blobs/01-dependencies.md).

## Will the built-in speaker and microphone work?

No, at least not yet. Built-in audio (speakers, microphones, headphone jack) isn't supported. As an alternative, you can use audio over Bluetooth, or headphones or a sound card connected over USB. You'll find the full list of what works and what doesn't in [Status](status.md).

## Will the camera and sensors (GPS, accelerometer, etc.) work?

No, none of them are supported for now (front and rear camera, GPS, accelerometer, gyroscope, magnetometer, Hall sensor, ambient light sensor, proximity sensor, fingerprint reader, NFC). See [Status](status.md) for details.

## Do I have to compile everything myself?

Yes, this documentation describes building your own kernel, cross-toolchain, initramfs, and all device-specific packages **from scratch**. There are no ready-made, prebuilt images to download (yet) - see [Roadmap](roadmap.md).

## Where can I report a problem or ask a question?

In the [project's repository](https://github.com/lvkaszus/galaxy-a6-linux) on GitHub, through an issue or a pull request. See also [Status](status.md) for the current scope of support and [Credits](credits.md) for the full list of components this project relies on.
