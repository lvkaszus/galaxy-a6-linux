# 1. Introduction to System Administration

After building and flashing the system (part [Build and install](../build-and-install/02-device-identification.md)), the phone runs a regular Arch Linux ARM system. Administering it is no different from administering any other Arch Linux device - it's still `pacman`, `systemd`, the same `/etc`, the same filesystem structure. There's no phone-specific layer here that you'd need to learn from scratch.

For that reason, this part **doesn't repeat** the general Arch Linux documentation. If you're looking for something about the system itself (managing services, users, networking, the firewall, systemd, etc.), go straight to the [Arch Wiki](https://wiki.archlinux.org/) - specifically the [General recommendations](https://wiki.archlinux.org/title/General_recommendations) page if you don't know where to start.

This part only covers the topics where the phone **actually differs** from a regular Arch Linux system, because they concern things specific to this project or to the device itself:

- [2. Updating the System](02-updating-the-system.md) - this project's packages (the kernel, Stage 1, and the rest) don't come from any `pacman` repository, so they update differently from the rest of the system, and updating some of them automatically rebuilds the boot image.
- [3. Audio Configuration](03-audio-configuration.md) - the phone has no working built-in audio, so sound requires Bluetooth or a USB sound card/headphones.
- [4. Changing the Stage 1 Configuration Without Rebuilding the Package](04-changing-stage1-configuration.md) - the early-boot (Stage 1 initramfs) settings can be changed directly on the phone, without rebuilding any packages, unlike anything you'd do on a regular Arch Linux system.

Everything else is just Arch Linux.
