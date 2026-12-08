# Roadmap

## Hardware Support

- **Graphics acceleration**: current, active development goal.
- **Accelerometer and gyroscope**: next in line after graphics acceleration.
- **Built-in audio** (speakers, microphones, headphone jack): planned, but further down the line. Of these three items, it's the hardest, because the stock audio architecture in Samsung's downstream kernel code that this device's factory Android shipped with is heavily non-standard and extensive, and porting it to today's Linux kernel standards, skipping many versions forward in the process, takes a lot of time.

You'll find the full, up-to-date list of what works and what doesn't in [Status](status.md).

## Automation and Distribution

- **Windows support for building the project** - most likely through a container running a Linux-based build environment, rather than a full virtual machine, to avoid the extra resource overhead. This is planned and will actually be worked on in the near term, unlike the other two items below. Once building works on Windows, flashing the resulting images there via **Odin** will follow as well.
- **An automated project build system**, perhaps in Python, that would walk through the entire process described in [Build and install](build-and-install/01-cloning-repository.md) on its own, instead of running each step by hand.
- **Ready-made boot and system images for download**, without needing to compile everything yourself. They wouldn't include the proprietary WiFi/Bluetooth blobs, though - those would still need to be extracted from your own firmware, following [4. Extracting the WiFi and Bluetooth Blobs](build-and-install/04-extracting-wifi-bluetooth-blobs/01-dependencies.md).

The latter two are, for now, just ideas for the future, with no concrete timeline.

## Under Consideration

- Testing and formally confirming that it works on related model variants of the phone (e.g. `SM-A600F`, `SM-A600G`), which should theoretically already work, since it's the same platform - see the [FAQ](faq.md).
- The rest of the hardware support scope (camera, GPS, modem, NFC, and other sensors) isn't currently planned, but the project is under active development, so this may change.

## How to Follow Kernel Progress

The project keeps the kernel in its own fork, set up to track three independent Linux version lines (mainline / stable / LTS) - with a separate branch for each version and cherry-picks between lines, instead of flat `.patch` files. Right now only the stable line is actually tracked, but the whole fork structure is ready for the other two to be added. The details of this process for contributors are described in `KERNEL_WORKFLOW.md` in this fork: [lvkaszus/linux-exynos7870](https://github.com/lvkaszus/linux-exynos7870), which is the `external/kernel` submodule of this repository.
