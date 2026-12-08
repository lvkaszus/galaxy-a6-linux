# About

## What Is This Project?

**Galaxy A6 Linux** is a full-fledged operating system for the Samsung Galaxy A6 (2018), built from scratch on **mainline Linux** and managed by **Arch Linux ARM** and `pacman`. It is not an Android fork, a launcher, or a ROM in the usual sense (like LineageOS), because Android doesn't run on the phone in any form. It's a fully separate operating system, built from scratch with its own kernel, its own initramfs, and its own device-specific packages.

Because of this, the phone stops being limited by Android and becomes a full-fledged pocket computer, with the same freedom to configure it as you'd have on a real Linux PC.

Instead of a long-unsupported, several-years-old Android, you get:

- An up-to-date Linux kernel (tracked as a fork with backported support for the Exynos 7870),
- A full Arch Linux ARM filesystem, updated with the standard `pacman -Syu`,
- Access via SSH or a local text console (through a USB OTG adapter + keyboard),
- An optional, lightweight graphical environment (desktop, graphical terminal, file manager) with an on-screen keyboard on the login screen.

## Who Is This Project For?

For people who:

- Have (or can get) a Samsung Galaxy A6 (2018), model **SM-A600FN** or a close variant of the same platform (e.g. `SM-A600F`, `SM-A600G`) - see the [FAQ](faq.md) for details,
- Are comfortable in a Linux terminal and understand the risk of unlocking a bootloader,
- Treat this as an environment for experimenting and having fun with old hardware, and **not** as a replacement for an Android smartphone - what exactly you do with it is up to you.

## What This Project Doesn't Do (Yet)

The system documented here defaults to a console only (local and over SSH) - a graphical environment is an optional, separate step (see [section 5.8 of the Build and install part](build-and-install/05-building-linux-system/11-rootfs-arch-linux-arm/05-updating-system-and-installing-packages-in-chroot.md#58-optional-graphical-environment)). Graphics acceleration doesn't work yet, so it runs on the CPU only (no GPU acceleration) - hence the recommendation for something lightweight (XFCE) rather than heavier environments like GNOME or KDE Plasma. The modem, camera, and some sensors are also not currently supported, nor are mobile (Android) apps. You'll find the exact, up-to-date scope of hardware support in the [Status](status.md) part, and future plans in the [Roadmap](roadmap.md) part.

## How Does It Work Under the Hood?

In short: the Linux kernel and the Stage 1 initramfs go together into a single `boot.img`, flashed onto the `BOOT` partition. After the phone starts, this image boots the kernel and runs the Stage 1 initramfs, which finds the correct partition, checks it, and hands control over (`switch_root`) to the full Arch Linux ARM system installed on the `USERDATA` partition - that is, Stage 2. A full diagram of this process, the phone's partition layout, and a list of all the project's packages are presented in the [Architecture](architecture/01-build-and-boot-pipeline.md) part.

## Why This Build Process?

The whole process, from downloading the stock firmware, through extracting the closed binary WiFi/Bluetooth blobs from it (required, because the drivers for these WiFi/Bluetooth chips aren't open source), to building the kernel, initramfs, and rootfs, is fully reproducible and described step by step in the [Build and install](build-and-install/01-cloning-repository.md) part. Thanks to this, no one has to guess how the working image was created, because they can build it themselves, from scratch.

## License

- The code in this repository (build scripts, initramfs, configuration) is licensed under the **MIT License**.
- The documentation (this site) is licensed under **Creative Commons Attribution 4.0 International (CC BY 4.0)**.
- External components (the Linux kernel, BusyBox, e2fsprogs, and others) have their own, separate licenses - see [Credits](credits.md).
