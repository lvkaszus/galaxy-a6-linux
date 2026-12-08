# Credits

This project exists only thanks to the work of many other people and teams. Below is the full list of external components and tools it relies on.

## Kernel and System

| Project | Author / Team | Role in the Project |
| ------- | --------------- | ------------------ |
| [Linux kernel](https://github.com/lvkaszus/linux-exynos7870) | the Linux community, fork with backports for the Exynos 7870 | system kernel, Device Tree, phone-specific drivers |
| [Mainline support for the Exynos 7870](https://lore.kernel.org/linux-samsung-soc/20250501-exynos7870-v7-0-bb579a27e5eb@disroot.org/) | Kaustabh Chakraborty and the [Exynos Mainline](https://wiki.postmarketos.org/wiki/Samsung_Exynos_7870_Octa) community | bringup of the Exynos 7870 SoC on mainline Linux (SoC, PMU, chipid, clocks, I2C, UART, DWC3 USB, `s2mu005` PMIC), which this project is built on |
| [Arch Linux ARM](https://archlinuxarm.org/) | the Arch Linux ARM team | base filesystem image and `pacman` package infrastructure |
| [BusyBox](https://busybox.net/) | Denys Vlasenko and the community | shell utility suite in the Stage 1 initramfs |
| [e2fsprogs](https://e2fsprogs.sourceforge.net/) | Theodore Ts'o and the community | ext4 filesystem tools in Stage 1 |

## musl Cross-Toolchain

| Project | Author | Role in the Project |
| ------- | ----- | ------------------ |
| [musl libc](https://musl.libc.org/) | Rich Felker and the community | C library that `BusyBox` and `e2fsprogs` in the Stage 1 image are statically linked against |
| [musl.cc](https://musl.cc/) | an unofficial project, publicly unnamed | ready-made, precompiled musl cross-toolchain (`aarch64-linux-musl-`), used to build the above |

## Boot Image Tools

| Project | Author | Role in the Project |
| ------- | ----- | ------------------ |
| [dtbtool-exynos](https://github.com/dsankouski/dtbtool-exynos) | dsankouski | merging Device Tree (DTB) files into a single DTBH image |
| [mkbootimg (osm0sis fork)](https://github.com/osm0sis/mkbootimg) | osm0sis | assembling and unpacking the Android boot image (`boot.img`) |

## Downloading the Stock Firmware

| Project | Author | Role in the Project |
| ------- | ----- | ------------------ |
| [samloader-rs](https://github.com/topjohnwu/samloader-rs) | topjohnwu | downloading stock firmware from Samsung's servers |
| [samfw.com](https://samfw.com/) | samfw.com | alternative, browser-based source of stock firmware |

## Flashing

| Project | Author | Role in the Project |
| ------- | ----- | ------------------ |
| [Heimdall](https://github.com/Benjamin-Dobell/Heimdall) | Benjamin Dobell / Glass Echidna | flashing BOOT and RECOVERY images through Download Mode |
| [TWRP for a6ltexx](https://xdaforums.com/t/recovery-unofficial-twrp-3-2-3-0-for-galaxy-a6-international.3819741/) | BlackMesa123, Dyneteve (contributors per XDA:DevDB), salvo_giangri (thread author on XDA), based on the [Team Win Recovery Project](https://twrp.me/) (TeamWin), built using the [TwrpBuilder](https://github.com/TwrpBuilder/android_device_samsung_a6ltexx) project | custom recovery used to flash the system onto the USERDATA partition |

## Licenses

Each of the projects above has its own, independent license, not covered by this repository's license. In particular, the Linux kernel, BusyBox, and e2fsprogs are licensed mainly under **GPL-2.0**: anyone redistributing the built image (combining this repository's code with these components) must meet GPL-2.0's requirements for them. `musl libc` is under the permissive MIT license, so it carries no analogous obligations. Details of this repository's own license (code under MIT, documentation under CC BY 4.0) can be found in the `LICENSE` and `LICENSE-DOCS` files.
