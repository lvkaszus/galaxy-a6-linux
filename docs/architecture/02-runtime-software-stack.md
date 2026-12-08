# 2. Layers of the Running System

The previous chapter showed how the system comes into being and boots. This one shows something else: what the phone looks like from underneath once it's already **running** - what hardware sits behind which kernel driver, and which system service uses that driver. Every entry below is read straight from the project's actual Device Tree (`external/kernel/arch/arm64/boot/dts/exynos/exynos7870-a6lte.dts`), not guessed at.

## 2.1. Hardware and Kernel Drivers

The phone's SoC is a Samsung Exynos 7870. The table below shows which `compatible` node in the DTS covers which piece of hardware, and whether it works (the full, always up-to-date state is in [Status](../status.md)).

| `compatible` node in DTS | Hardware / Driver | Status |
| ------------------------ | ------------------- | ------ |
| `zinitix,bt532` | Touchscreen controller | <span class="status-pill status-ok">Works</span> |
| `gpio-keys` | Volume and power buttons | <span class="status-pill status-ok">Works</span> |
| `regulator-haptic` | Vibration motor | <span class="status-pill status-ok">Works</span> |
| `samsung,s2mpu05-pmic` | Main power management chip (PMIC) | <span class="status-pill status-ok">Works</span> |
| `samsung,s2mu005-pmic` | Second PMIC, handles charging among other things | <span class="status-pill status-ok">Works</span> |
| `samsung,s2mu005-fuel-gauge` | Battery state measurement | <span class="status-pill status-ok">Works</span> |
| `samsung,s2mu005-muic`, `usb-b-connector` | USB connector mode detection (charging / OTG / data) | <span class="status-pill status-ok">Works</span> |
| `samsung,s2mu005-flash` | Flashlight LED | <span class="status-pill status-ok">Works</span> |
| `simple-framebuffer` | Display, without GPU-side graphics acceleration | <span class="status-pill status-partial">Partial</span> |
| `brcm,bcm43456-fmac` (`brcmfmac` driver) | WiFi card | <span class="status-pill status-ok">Works</span> |
| `brcm,bcm4345c5` | Bluetooth controller | <span class="status-pill status-ok">Works</span> |

> 💡 **Important!** This isn't a complete list of all DTS nodes, only those responsible for the hardware features listed in [Status](../status.md). Hardware that doesn't work (camera, GPS, modem, NFC, motion sensors) currently has no driver connected or working in this project's kernel.

## 2.2. The System Services Layer

The kernel drivers alone only give raw access to the hardware (e.g. `/dev/input/eventX` for touch, the `wlan0` network interface for WiFi). It's the systemd services on the running system (Arch Linux ARM, reached through the whole chain described in chapter [1. Building and Booting the System](01-build-and-boot-pipeline.md)) that tie this into something usable:

| Service | What It Does | Where It's Described |
| ------ | -------- | -------------- |
| `patch-wifi-mac.service` | Sets the real WiFi card MAC address (read from the `efs` partition) in the NVRAM file, before `brcmfmac` is loaded. | [6. System Configuration in the Chroot](../build-and-install/05-building-linux-system/11-rootfs-arch-linux-arm/06-system-configuration-in-chroot.md) |
| `set-bt-address.service` | Sets the Bluetooth address of the BCM4345C5 controller (which has no address of its own from the factory), derived from the WiFi MAC address. | [6. System Configuration in the Chroot](../build-and-install/05-building-linux-system/11-rootfs-arch-linux-arm/06-system-configuration-in-chroot.md) |
| `NetworkManager.service` | Manages WiFi connections (`wlan0`) and the USB networking configured in Stage 1/Stage 2. | [6. System Configuration in the Chroot](../build-and-install/05-building-linux-system/11-rootfs-arch-linux-arm/06-system-configuration-in-chroot.md) |
| `bluetooth.service` (BlueZ) | The userspace Bluetooth stack, started before `set-bt-address.service`. | [6. System Configuration in the Chroot](../build-and-install/05-building-linux-system/11-rootfs-arch-linux-arm/06-system-configuration-in-chroot.md) |
| `sshd.service` | Remote shell access, since the phone has no convenient keyboard. | [6. System Configuration in the Chroot](../build-and-install/05-building-linux-system/11-rootfs-arch-linux-arm/06-system-configuration-in-chroot.md) |
| PipeWire (`galaxy-a6-audio` package, optional) | Audio over Bluetooth or USB, since the built-in audio doesn't work. | [3. Audio Configuration](../system-administration/03-audio-configuration.md) |

## 2.3. Example: How WiFi and Bluetooth Actually Talk to Each Other

1. The kernel loads the `brcmfmac` driver for the `brcm,bcm43456-fmac` node - but the WiFi card starts up with a **generic** MAC address, the same on every unit of the phone.
2. Before that happens, `patch-wifi-mac.service` mounts the `efs` partition read-only, reads the real, unique MAC address written there at the factory, and writes it into the NVRAM file that `brcmfmac` reads the address from during initialization.
3. The BCM4345C5 Bluetooth controller has no address stored at all, and reports the same generic address every time it starts - the kernel then treats it as unconfigured.
4. `set-bt-address.service`, started after `bluetooth.service` comes up, reads the same real WiFi MAC address from `efs`, adds 1 to it, and sets it on the Bluetooth controller with the `btmgmt public-addr` command.
5. From that point on, `NetworkManager` (WiFi) and BlueZ (Bluetooth) see hardware with real, unique addresses and manage it normally - e.g. `nmcli`/`nmtui` to connect to WiFi networks, `bluetoothctl` to pair Bluetooth devices.

A detailed description of both services, along with their code and error handling, is in [6. System Configuration in the Chroot](../build-and-install/05-building-linux-system/11-rootfs-arch-linux-arm/06-system-configuration-in-chroot.md).

## 2.4. Why This Is Hard at All

Putting a modern, mainline Linux kernel on a phone designed for a completely different, long-unsupported system (stock Android, on a kernel now over a decade old) is more than just rewriting a config file. Every driver from section 2.1 that works here had to be built from code Samsung wrote once, long ago, for one specific phone model and one Android version - not with the idea that someone would ever port it to a kernel a decade newer.

- **Vendor (downstream) code isn't written for long-term maintenance.** It's written under a short release deadline for one specific model, with no attention to style, structure, or readability - which is exactly why, for example, this phone's stock audio architecture (described in [Status](../status.md) and [Roadmap](../roadmap.md)) is so heavily non-standard and extensive, and why porting it to today's kernel standards, skipping many versions forward in the process, takes so much time.
- **There's no public documentation of the registers** for most of the chips on this board (the `s2mu005`/`s2mpu05` PMICs, the `zinitix,bt532` touch controller, and others, section 2.1). The only available source of knowledge about what a given register write actually does is that same old vendor code - often without a single comment explaining why, just ready-made magic numbers.
- **Some interfaces aren't just undocumented, but entirely closed.** This phone's modem (status: not working) talks to the rest of the system over a closed, Samsung-specific protocol - with no vendor documentation, recreating it would require painstaking decoding of the communication itself, command by command, which is one of the reasons this support isn't currently planned.
- As a result, every piece of hardware that **does** work in this project went through the same repeatable process: read the old, undocumented vendor code, understand what it actually does, and rewrite it in a form a modern mainline kernel will accept - not simply flip the right option in a config file.
