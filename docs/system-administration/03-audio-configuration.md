# 3. Audio Configuration

## 3.1. Introduction

This phone has no working built-in audio (speakers, microphones, headphone jack) - the stock audio architecture in Samsung's downstream kernel code that this device's factory Android shipped with is heavily non-standard, and porting it to today's Linux kernel standards, skipping many versions forward in the process, takes a lot of time, so support for it is left for later (see [Status](../status.md)). Audio is possible right away, though, over Bluetooth or through an external USB sound card/headphones.

Both of these paths are handled by the `galaxy-a6-system` and `galaxy-a6-audio` packages (chapter [10. System Packages](../build-and-install/05-building-linux-system/10-system-packages/01-project-packages-overview.md)). `galaxy-a6-audio` is **optional** - it's not a dependency of `galaxy-a6-base`, so if you didn't install it while building the system, install it now:

```bash
sudo pacman -U galaxy-a6-audio-1.0.0-1-any.pkg.tar.zst
```

(or rebuild it from scratch if you don't already have a built file - chapter [4. The base and audio Meta Packages](../build-and-install/05-building-linux-system/10-system-packages/04-base-and-audio-meta-packages.md)).

The package installs the PipeWire stack (`pipewire`, `pipewire-alsa`, `pipewire-audio`, `pipewire-pulse`, `wireplumber`) and `alsa-utils`. `bluez` and `bluez-utils`, needed for pairing Bluetooth devices in the first place, are already installed independently of this package, as part of `galaxy-a6-system`.

## 3.2. Audio Over Bluetooth

Pairing and configuring audio over Bluetooth is a standard procedure on any Arch Linux system, not something specific to this phone - follow the official Arch Linux documentation:

- [Bluetooth](https://wiki.archlinux.org/title/Bluetooth) - pairing a device through `bluetoothctl`.
- [PipeWire#Bluetooth](https://wiki.archlinux.org/title/PipeWire#Bluetooth) - to get a paired device to show up as an audio output in PipeWire.

## 3.3. Audio Over USB

An external USB sound card or USB headphones with a built-in DAC should work right away once plugged in through a USB-OTG adapter - `alsa-utils` from the `galaxy-a6-audio` package will detect them, and PipeWire will automatically add them as another output device. Switching the default audio output (Bluetooth, USB, or between several devices connected at once) is described on the [PipeWire](https://wiki.archlinux.org/title/PipeWire) page on the Arch Wiki, in the section on `wpctl`/`pactl`.
