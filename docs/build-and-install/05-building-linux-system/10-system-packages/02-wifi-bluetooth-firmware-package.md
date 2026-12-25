# 2. The WiFi and Bluetooth Firmware Package

## 2.1. Introduction

The `galaxy-a6-firmware` package contains four files that you extracted from the stock firmware in part [4. Extracting the WiFi and Bluetooth Blobs](../../04-extracting-wifi-bluetooth-blobs/01-dependencies.md), which live in `out/proprietary-blobs/`:

| File                           | What it's for                                      |
| -------------------------------| ------------------------------------------------------ |
| `brcmfmac43456-sdio.bin`       | Firmware for the BCM43456 WiFi chip                          |
| `brcmfmac43456-sdio.clm_blob`  | Regulatory data (CLM) for the WiFi chip                     |
| `brcmfmac43456-sdio.txt`       | Configuration (NVRAM) and calibration for the WiFi chip          |
| `BCM4345C5.hcd`                | Firmware patch for the BCM4345C5 Bluetooth chip              |

The package installs them, owned by `root:root`, into `/usr/lib/firmware/brcm/`, where the driver looks for them.

> ⚠️ **WARNING! This package must not be published or shared!**
>
> The files come from Samsung's and Broadcom's stock firmware, not from this project, and we have no right to redistribute them. That's why the package **doesn't download** anything from the internet - it reads files from `out/proprietary-blobs/`, which each reader fills in themselves, from their own firmware. The finished package contains these files inside it, so it stays with you, just like `rootfs.img`. The license in `PKGBUILD` is `LicenseRef-proprietary`.

---

## 2.2. The PKGBUILD File

The recipe for the package lives in `packages/galaxy-a6-firmware/PKGBUILD`:

```bash
pkgname=galaxy-a6-firmware
pkgver=1.0.0
pkgrel=1
pkgdesc="WiFi and Bluetooth firmware for the Samsung Galaxy A6 2018 (BCM43456 and BCM4345C5), extracted from the user's own stock firmware"
arch=('any')
url="https://github.com/lvkaszus/galaxy-a6-linux"
license=('LicenseRef-proprietary')

# The four files are not downloaded and not redistributable. They come from
# out/proprietary-blobs/, which the builder fills by extracting them from
# their own stock firmware (see the "Extracting the WiFi and Bluetooth
# blobs" part of the documentation).
_blobs="$startdir/../../out/proprietary-blobs"
_files=(
	brcmfmac43456-sdio.bin
	brcmfmac43456-sdio.clm_blob
	brcmfmac43456-sdio.txt
	BCM4345C5.hcd
)

prepare() {
	local f
	for f in "${_files[@]}"; do
		if [ ! -f "$_blobs/$f" ]; then
			error "missing $_blobs/$f, extract the blobs from the stock firmware first"
			return 1
		fi
	done
}

package() {
	local f
	for f in "${_files[@]}"; do
		install -Dm644 "$_blobs/$f" "$pkgdir/usr/lib/firmware/brcm/$f"
	done
}
```

What matters here:

- `arch=('any')` - the package doesn't contain programs, only files, so it works on any architecture.
- `$startdir` is the directory containing `PKGBUILD`, and `../../` leads to the project's root directory, so `_blobs` points to `out/proprietary-blobs/`.
- `prepare()` checks that all four files exist before anything is built. If one is missing, you get a clear message instead of a package without firmware.
- `package()` copies the files into `usr/lib/firmware/brcm/` with `0644` permissions.

---

## 2.3. Building the Package

Enter the package's directory, build it, and return to the project's root directory (the `BUILDDIR` and `PKGDEST` variables from chapter 1 of the build environment setup part must be set). The package is of type `any`, so `CARCH` isn't needed:

```bash
cd packages/galaxy-a6-firmware
makepkg -f -d
cd ../..
```

Example, correct output:

```
galaxy-a6-linux@builder:~/galaxy-a6-linux$ cd packages/galaxy-a6-firmware
galaxy-a6-linux@builder:~/galaxy-a6-linux/packages/galaxy-a6-firmware$ makepkg -f -d
==> Making package: galaxy-a6-firmware 1.0.0-1 (Sun Dec  6 21:46:31 2026)
==> WARNING: Skipping dependency checks.
==> Retrieving sources...
==> Extracting sources...
==> Starting prepare()...
==> Removing existing $pkgdir/ directory...
==> Entering fakeroot environment...
==> Starting package()...
==> Tidying install...
  -> Removing libtool files...
  -> Removing static library files...
  -> Purging unwanted files...
  -> Stripping unneeded symbols from binaries and libraries...
  -> Compressing man and info pages...
==> Checking for packaging issues...
==> Creating package "galaxy-a6-firmware"...
  -> Generating .PKGINFO file...
  -> Generating .BUILDINFO file...
  -> Generating .MTREE file...
  -> Compressing package...
==> Leaving fakeroot environment.
==> Finished making: galaxy-a6-firmware 1.0.0-1 (Sun Dec  6 21:46:32 2026)

galaxy-a6-linux@builder:~/galaxy-a6-linux/packages/galaxy-a6-firmware$ cd ../..

galaxy-a6-linux@builder:~/galaxy-a6-linux$
```

> 💡 **Important!** The `Skipping dependency checks` warning is a result of the `-d` option and is expected here. The lines about `libtool`, static libraries, and `man` are `makepkg`'s standard housekeeping, which has nothing to do for a package containing nothing but firmware files.

If one of the four files is missing from `out/proprietary-blobs/`, `makepkg` fails in `prepare()` with a message telling you what's missing (example for `brcmfmac43456-sdio.bin`):

```
==> Starting prepare()...
==> ERROR: missing /home/galaxy-a6-linux/galaxy-a6-linux/packages/galaxy-a6-firmware/../../out/proprietary-blobs/brcmfmac43456-sdio.bin, extract the blobs from the stock firmware first
==> ERROR: A failure occurred in prepare().
    Aborting...
```

---

## 2.4. Verifying the Package Contents

```bash
bsdtar -tvf out/pacman/galaxy-a6-firmware-*-any.pkg.tar.zst | grep -v "\.\(BUILDINFO\|MTREE\|PKGINFO\)"
```

Example, correct output:

```
galaxy-a6-linux@builder:~/galaxy-a6-linux$ bsdtar -tvf out/pacman/galaxy-a6-firmware-*-any.pkg.tar.zst | grep -v "\.\(BUILDINFO\|MTREE\|PKGINFO\)"
drwxr-xr-x  0 root   root        0 Dec  6 21:46 usr/
drwxr-xr-x  0 root   root        0 Dec  6 21:46 usr/lib/
drwxr-xr-x  0 root   root        0 Dec  6 21:46 usr/lib/firmware/
drwxr-xr-x  0 root   root        0 Dec  6 21:46 usr/lib/firmware/brcm/
-rw-r--r--  0 root   root    41681 Dec  6 21:46 usr/lib/firmware/brcm/BCM4345C5.hcd
-rw-r--r--  0 root   root   572844 Dec  6 21:46 usr/lib/firmware/brcm/brcmfmac43456-sdio.bin
-rw-r--r--  0 root   root     6508 Dec  6 21:46 usr/lib/firmware/brcm/brcmfmac43456-sdio.clm_blob
-rw-r--r--  0 root   root     2578 Dec  6 21:46 usr/lib/firmware/brcm/brcmfmac43456-sdio.txt

galaxy-a6-linux@builder:~/galaxy-a6-linux$
```

Four files in `usr/lib/firmware/brcm/`, all `root root` and `-rw-r--r--`. The sizes must match those you have in `out/proprietary-blobs/` (yours may be slightly different if your firmware is a different version).

---

**If `makepkg` finished with the message `Finished making` and the package contains four files - the first package is ready in `out/pacman/`. You can move on to the second one.**
