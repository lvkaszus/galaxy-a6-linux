# 6. Cleaning Up the build Directory

## 6.1. Introduction

The whole build process, from downloading the factory firmware to the TWRP flashable zip, leaves behind a `build/` directory full of intermediate artifacts: the downloaded and extracted factory firmware, the Arch Linux ARM chroot, `makepkg` working directories for each package, and various `*-check` and `*-test` directories created only for one-off verification in individual chapters of this documentation. None of these files are needed once the build is finished - all the finished output files (`boot.img`, `rootfs.img`, the `.pkg.tar.zst` packages, the flashable zip) go straight into a separate `out/` directory, never into `build/`.

In practice, `build/` grows to quite large sizes. Example output of `du -sh */` in this directory after going through the whole documentation:

```
galaxy-a6-linux@builder:~/galaxy-a6-linux/build$ du -sh */ | sort -rh
7,7G    stock-firmware/
3,1G    rootfs/
1,7G    kernel-pacman/
1,6G    kernel/
758M    images/
482M    proprietary-blobs/
110M    pacman/
103M    bootimg-test/
84M     packages/
75M     kernel-headers-check/
24M     bootimg-unpacked/
22M     kernel-check/
9,8M    initramfs/
2,7M    e2fsprogs-host/
2,3M    tools/
896K    bt-test/
440K    hello-module/
```

The exact numbers and list of directories will be different for you (they depend on which chapters you went through and how), but the order of magnitude is similar - it can be a dozen or more gigabytes.

---

## 6.2. What's Safe to Delete, and What's Worth Keeping

Before deleting the whole `build/` directory, make sure you already have everything you need in `out/images/` (`boot.img`, `rootfs.img`, `galaxy-a6-rootfs-flash.zip`) and that the phone works correctly after flashing (sections 5.3 and 5.4) - once `build/` is deleted, going back to any earlier stage of the build process requires repeating it from scratch.

Roughly speaking, this splits into three groups:

- **Always safe to delete** - the per-package `makepkg` working directories (`build/pacman/`, `build/kernel-pacman/`, `build/packages/`, `build/tools/`), the extracted rootfs chroot (`build/rootfs/`), the `build/images/` directory (this is just where the boot image is assembled before being copied to `out/`), and all directories used only once for verification in individual chapters (`build/*-check`, `build/*-test`, `build/bootimg-unpacked`, `build/hello-module`, `build/initramfs`). None of them are an input to any other step - all of them can be recreated from scratch by repeating the relevant chapter.
- **Worth keeping if you're planning a rebuild** - `build/stock-firmware/` and `build/proprietary-blobs/`, so you don't have to download and extract the WiFi/Bluetooth blobs again (parts 3 and 4), and `build/kernel/`, so you don't have to clone and patch the kernel sources again if you intend to change its configuration or code.
- **Never delete** - the `out/` directory in the main repository. It's a separate location, independent of `build/`, where the finished output files already live.

---

## 6.3. Full Cleanup

If you're not planning to rebuild anything in the near future, the simplest approach is to delete the whole directory at once:

```bash
sudo rm -rf build/
```

The `out/` directory with the finished output files stays untouched, since it lives entirely outside of `build/`.

---

## 6.4. Partial Cleanup, Keeping the Firmware and Kernel Sources

If you want to keep the downloaded factory firmware and extracted blobs (parts 3 and 4) as well as the prepared kernel sources (chapter 2 of the Building the Linux System part), so you can rebuild the system faster without repeating these longest steps, delete only the rest:

```bash
sudo find build/ -maxdepth 1 -mindepth 1 \
  ! -name stock-firmware \
  ! -name proprietary-blobs \
  ! -name kernel \
  -exec rm -rf {} +
```

After this cleanup, only `stock-firmware/`, `proprietary-blobs/`, and `kernel/` remain in `build/` - you can start right from the relevant chapter of the Building the Linux System part, without repeating the firmware download or blob extraction.

**The `build/` directory is no longer needed for anything once flashing is finished - cleaning it up is the last step of this documentation.**
