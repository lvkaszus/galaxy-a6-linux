<div align="center">

# Galaxy A6 Linux

**A full-fledged mainline Linux system (not Android) for the Samsung Galaxy A6 2018**
<br>
SM-A600FN · codename `a6lte` · SoC Exynos 7870

[![Code license: MIT](https://img.shields.io/badge/code%20license-MIT-blue.svg)](LICENSE)
[![Docs license: CC BY 4.0](https://img.shields.io/badge/docs%20license-CC%20BY%204.0-lightgrey.svg)](LICENSE-DOCS)

Independent, community project. Not affiliated with, endorsed by, or supported by Samsung Electronics. "Samsung" and "Galaxy" are trademarks of their respective owner.

<img src="assets/hero-light.png#gh-light-mode-only" alt="galaxy-a6-linux logo" width="300">
<img src="assets/hero-dark.png#gh-dark-mode-only" alt="galaxy-a6-linux logo" width="300">

<!-- <img src="assets/boot-screenshot.png" alt="Verbose boot on the device" width="500"> -->

[Documentation](https://lvkaszus.github.io/galaxy-a6-linux/) ·
[Status](https://lvkaszus.github.io/galaxy-a6-linux/status/) ·
[Architecture](https://lvkaszus.github.io/galaxy-a6-linux/architecture/01-build-and-boot-pipeline/) ·
[FAQ](https://lvkaszus.github.io/galaxy-a6-linux/faq/)

</div>

---

This project replaces the phone's stock, long-unsupported Android with a
system built from scratch: the latest practical mainline Linux kernel,
booted through a custom two-stage initramfs, running a full Arch Linux
ARM userspace managed by `pacman`. WiFi, Bluetooth, touch, buttons, the
battery and the display all work; see [Status](docs/status.md) for the
full, current picture.

This repository is also the build system that produces that image from
source: the kernel, the initramfs, and the rootfs.

## Documentation

Full, step-by-step documentation - from identifying your exact device
variant, through extracting firmware, building the kernel and rootfs, to
flashing the system - is available at **[lvkaszus.github.io/galaxy-a6-linux](https://lvkaszus.github.io/galaxy-a6-linux/)**.

The source for that site lives in [`docs/`](docs/README.md) and is built
with MkDocs - if you'd rather browse it locally instead:

```sh
pip install -r requirements-docs.txt
mkdocs serve
```

Then open `http://127.0.0.1:8000/` in a browser.

## External components

This repository pulls in several external projects as git submodules under
`external/`:

- `external/kernel` - a fork of the Linux kernel with device-specific
  patches (defconfig, DTS, drivers) for this device.
- `external/packages/busybox`
- `external/packages/e2fsprogs`
- `external/tools/dtbtool-exynos`
- `external/tools/mkbootimg-osm0sis`

Each of these is a separate repository with its own license, unaffected by
the license of this repository.

## License

The code in this repository (build scripts, initramfs scripts, configs)
is licensed under the MIT License, see `LICENSE`.

The documentation in this repository is licensed under the Creative
Commons Attribution 4.0 International License (CC BY 4.0), see
`LICENSE-DOCS`.

The patch under `src/patches/busybox/` modifies BusyBox's own source
and is licensed under GPL-2.0, same as BusyBox itself, not MIT.

Neither of these applies to the external components listed above. In
particular, `external/kernel` and `external/packages/busybox` are licensed
under GPL-2.0. Anyone redistributing a built image (which combines this
repository's code with the kernel and busybox) needs to also comply with
GPL-2.0 for those components.
