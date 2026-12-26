# Galaxy A6 Linux

**Galaxy A6 Linux** is a **mainline Linux** (not Android!) operating system project for the **Samsung Galaxy A6 (2018)** phone, model **SM-A600FN**, codename **a6lte**, with a **Samsung Exynos 7870** SoC. Close variants of the same model (other regional designations, like `SM-A600F` or `SM-A600G`) will most likely also work, since it's the same platform - see the [FAQ](faq.md) for details.

<p align="center">
  <img src="assets/hero-light.png" alt="Galaxy A6 Linux" width="260" class="hero-logo hero-logo-light">
  <img src="assets/hero-dark.png" alt="Galaxy A6 Linux" width="260" class="hero-logo hero-logo-dark">
</p>

Instead of the factory, long-unsupported Android, the phone runs its own, built-from-scratch environment using the newest possible version of the Linux kernel, with a system built on the **Arch Linux ARM** distribution - managed by the same `pacman` package system as "grown-up" Arch Linux.

## Before You Start

> ⚠️ **WARNING!** Installing your own operating system requires an unlocked bootloader and overwriting the factory partitions (`BOOT`, `RECOVERY`, `USERDATA`). This immediately **voids the manufacturer's warranty** and, if you make a mistake at an earlier stage, can end with a phone that won't boot (a "brick"). Follow the steps exactly in the order given, and don't move on if any verification fails.

> ⚠️ **WARNING!** The entire build process is developed and tested exclusively on **Linux**, and isn't supported on Windows or macOS - see [1. Cloning the Project Repository](build-and-install/01-cloning-repository.md) for details before you start.

The project is licensed under MIT (code) and CC BY 4.0 (documentation). See [Credits](credits.md) for details.

## What's Here

This documentation walks you step by step through the whole process: from identifying your phone variant, through downloading the stock firmware and extracting the binary WiFi/Bluetooth blobs from it, and building the Linux kernel and the entire operating system from scratch, all the way to flashing it onto the phone and the first boot.

A simplified diagram of this process:

<div class="flow-grid">
  <div class="flow-row flow-row-3">
    <div class="flow-tile">1. Cloning the Repository</div>
    <div class="flow-tile">2. Device Identification</div>
    <div class="flow-tile">3. Downloading the Stock Firmware</div>
  </div>
  <div class="flow-row flow-row-3">
    <div class="flow-tile">4. Extracting the WiFi and Bluetooth Blobs</div>
    <div class="flow-tile">5. Building the Kernel, initramfs and rootfs</div>
    <div class="flow-tile">6. Flashing and First Boot</div>
  </div>
</div>

- **[About](about.md)**: what this project is, and isn't, and who it's for.
- **[Architecture](architecture/01-build-and-boot-pipeline.md)**: how the system comes together as a whole, the project's packages, the phone's partition layout, and the layers of the running system.
- **[Status](status.md)**: what currently works on the phone, and what doesn't yet.
- **[Build and install](build-and-install/01-cloning-repository.md)**: a full, technical guide to building and installing the system, from identifying the phone to the first boot of Linux.
- **[System administration](system-administration/01-overview.md)**: system administration with a focus on how the phone differs from a clean Arch Linux install. It explains exactly what to do in specific cases: updating the project's own packages (the kernel and Stage 1) together with the automatic boot image rebuild, setting up audio over Bluetooth or a USB sound card, changing the Stage 1 configuration without rebuilding the package, etc.
- **[Troubleshooting](troubleshooting/01-kg-state-oem-unlock-bypass.md)**: fixes for problems you may run into along the way, such as a KG State lock with OEM unlocking unavailable, returning the phone to stock firmware, `adb sideload` failing on a large zip, etc.
- **[FAQ](faq.md)**: answers to the most frequently asked questions.
- **[Roadmap](roadmap.md)**: what's planned for the project's further development.
- **[Credits](credits.md)**: the projects and tools this project is built on.
