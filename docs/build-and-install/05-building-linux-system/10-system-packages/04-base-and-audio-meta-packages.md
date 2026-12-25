# 4. The base and audio Meta-Packages

## 4.1. Introduction

A **meta-package** contains no files at all. Its only job is to **depend on other packages**, so that a single command installs the whole set of them. This project has two such packages:

| Package            | What it pulls in                                                                                                                                                                      |
| ------------------| --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| `galaxy-a6-base`  | the project's packages (`galaxy-a6`, `galaxy-a6-bootimg`, `galaxy-a6-firmware`, `galaxy-a6-system`) plus networking and remote access: `iw`, `networkmanager`, `openssh`, `sudo`, `wireless-regdb`, `wpa_supplicant` |
| `galaxy-a6-audio` | sound through PipeWire: `alsa-utils`, `pipewire`, `pipewire-alsa`, `pipewire-audio`, `pipewire-pulse`, `wireplumber`. **Optional**, not a dependency of `galaxy-a6-base`                  |

Thanks to them, a single `pacman -U` on a handful of `.pkg.tar.zst` files from `out/pacman/` is enough in the rootfs, and `pacman` pulls in the rest from the Arch Linux ARM repositories on its own. The `base` meta-package **doesn't bundle everything into one package**: system configuration (e.g. the user, `fstab`, network settings) remains a separate, explicit step in the rootfs chapter, so each of them can be changed independently.

---

## 4.2. The PKGBUILD Files

`packages/galaxy-a6-base/PKGBUILD`:

```bash
pkgname=galaxy-a6-base
pkgver=1.0.0
pkgrel=1
pkgdesc="Meta package: the base system of Arch Linux ARM on the Samsung Galaxy A6 2018 (kernel, boot image, firmware, services, network and SSH)"
arch=('any')
url="https://github.com/lvkaszus/galaxy-a6-linux"
license=('MIT')
depends=(
	# The packages of this project.
	'galaxy-a6'
	'galaxy-a6-bootimg'
	'galaxy-a6-firmware'
	'galaxy-a6-system'
	# Network, remote access and administration.
	'iw'
	'networkmanager'
	'openssh'
	'sudo'
	'wireless-regdb'
	'wpa_supplicant'
)
optdepends=(
	'galaxy-a6-audio: sound through USB sound cards and Bluetooth speakers or headsets'
	'nano: simple text editor'
	'usbutils: lsusb, to inspect devices connected through USB OTG'
)

# This package contains no files, it only pulls in the packages above.
package() {
	:
}
```

`packages/galaxy-a6-audio/PKGBUILD`:

```bash
pkgname=galaxy-a6-audio
pkgver=1.0.0
pkgrel=1
pkgdesc="Meta package: PipeWire sound stack for USB sound cards and Bluetooth audio on the Samsung Galaxy A6 2018"
arch=('any')
url="https://github.com/lvkaszus/galaxy-a6-linux"
license=('MIT')
depends=(
	'alsa-utils'
	'pipewire'
	'pipewire-alsa'
	'pipewire-audio'
	'pipewire-pulse'
	'wireplumber'
)

# This package contains no files, it only pulls in the packages above.
package() {
	:
}
```

What matters here:

- `depends=()` is the list of packages `pacman` **must** install together with the meta-package. Dependencies from this project's own packages (`galaxy-a6` etc.) must already be available (e.g. given in the same `pacman -U` command), and `pacman` fetches the rest from the repositories.
- `optdepends=()` are **hints**: `pacman` displays them after installation, but doesn't install or require any of them itself. This is what makes `nano`, `usbutils`, and sound (`galaxy-a6-audio`) optional.
- `package()` is empty (`:` is a shell command that does nothing), because the package contains no files.

---

## 4.3. Building the Packages

The `BUILDDIR` and `PKGDEST` variables from chapter 1 of the build environment setup part must still be set. Both packages are of type `any`:

```bash
cd packages/galaxy-a6-base
makepkg -f -d
cd ../galaxy-a6-audio
makepkg -f -d
cd ../..
```

Example, correct output for `galaxy-a6-base` (the same for `galaxy-a6-audio`, with a different name and version):

```
galaxy-a6-linux@builder:~/galaxy-a6-linux$ cd packages/galaxy-a6-base
galaxy-a6-linux@builder:~/galaxy-a6-linux/packages/galaxy-a6-base$ makepkg -f -d
==> Making package: galaxy-a6-base 1.0.0-1 (Sun Dec  6 21:46:34 2026)
==> WARNING: Skipping dependency checks.
==> Retrieving sources...
==> Extracting sources...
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
==> Creating package "galaxy-a6-base"...
  -> Generating .PKGINFO file...
  -> Generating .BUILDINFO file...
  -> Generating .MTREE file...
  -> Compressing package...
==> Leaving fakeroot environment.
==> Finished making: galaxy-a6-base 1.0.0-1 (Sun Dec  6 21:46:34 2026)

galaxy-a6-linux@builder:~/galaxy-a6-linux/packages/galaxy-a6-base$ cd ../galaxy-a6-audio
galaxy-a6-linux@builder:~/galaxy-a6-linux/packages/galaxy-a6-audio$ makepkg -f -d
[...]

galaxy-a6-linux@builder:~/galaxy-a6-linux/packages/galaxy-a6-audio$ cd ../..

galaxy-a6-linux@builder:~/galaxy-a6-linux$
```

---

## 4.4. Verification

A meta-package has no files, so a listing of its contents (excluding metadata) is **empty**. So instead, we check its dependencies:

```bash
bsdtar -tvf out/pacman/galaxy-a6-base-*-any.pkg.tar.zst | grep -v "\.\(BUILDINFO\|MTREE\|PKGINFO\)"
pacman -Qip out/pacman/galaxy-a6-base-*-any.pkg.tar.zst
pacman -Qip out/pacman/galaxy-a6-audio-*-any.pkg.tar.zst
```

Example, correct output (with `pacman -Qip` showing the dependency fields):

```
galaxy-a6-linux@builder:~/galaxy-a6-linux$ bsdtar -tvf out/pacman/galaxy-a6-base-*-any.pkg.tar.zst | grep -v "\.\(BUILDINFO\|MTREE\|PKGINFO\)"

galaxy-a6-linux@builder:~/galaxy-a6-linux$ pacman -Qip out/pacman/galaxy-a6-base-*-any.pkg.tar.zst
Name            : galaxy-a6-base
Version         : 1.0.0-1
[...]
Depends On      : galaxy-a6  galaxy-a6-bootimg  galaxy-a6-firmware  galaxy-a6-system  iw  networkmanager  openssh  sudo  wireless-regdb  wpa_supplicant
Optional Deps   : galaxy-a6-audio: sound through USB sound cards and Bluetooth speakers or headsets
                  nano: simple text editor
                  usbutils: lsusb, to inspect devices connected through USB OTG
Conflicts With  : None
[...]

galaxy-a6-linux@builder:~/galaxy-a6-linux$ pacman -Qip out/pacman/galaxy-a6-audio-*-any.pkg.tar.zst
Name            : galaxy-a6-audio
Version         : 1.0.0-1
[...]
Depends On      : alsa-utils  pipewire  pipewire-alsa  pipewire-audio  pipewire-pulse  wireplumber
Optional Deps   : None
[...]

galaxy-a6-linux@builder:~/galaxy-a6-linux$
```

---

## 4.5. How pacman Behaves When Removing Packages

A meta-package is an ordinary package, so `pacman` enforces its dependencies. This has three consequences, which were checked on a dummy setup: two empty packages, `zz-meta` (depending on `zz-dep`), installed in an isolated directory. The behavior is the same for `galaxy-a6-base` and its dependencies, since it's about `pacman`'s dependency mechanism, not about specific packages.

**1. Removing one of the meta-package's dependencies is refused.** `pacman` won't remove a package that an installed package depends on, and **doesn't remove the meta-package or anything else** in the process:

Output of the `pacman -R zz-dep` command:

```
checking dependencies...
error: failed to prepare transaction (could not satisfy dependencies)
:: removing zz-dep breaks dependency 'zz-dep' required by zz-meta
```

**2. Removing the meta-package itself is safe.** The dependencies remain installed (they're ordinary packages), so after `pacman -R galaxy-a6-base` you can remove individual packages from its set (`iw`, `sudo`, etc.), which it previously required, without any error:

After `pacman -R zz-meta` (the confirmation prompt was omitted) and `pacman -Q`:

```
removing zz-meta...
zz-dep 1-1
```

**3. `pacman -Rs` removes the meta-package together with its dependencies**, which nobody else needs and which were installed as dependencies:

After `pacman -Rs zz-meta` (again without the confirmation prompt), both packages were removed:

```
removing zz-meta...
removing zz-dep...
```

> ⚠️ **WARNING!** Before running `pacman -Rs galaxy-a6-base`, read the list of packages to be removed that `pacman` prints before confirming. It will include the `galaxy-a6` kernel, `galaxy-a6-bootimg`, and `galaxy-a6-firmware`, among others - things needed to boot the phone.

> 💡 **Important!** If you want to remove one package from the set **while keeping the meta-package**, `pacman` won't allow it (point 1), unless you ignore the dependencies with the `-Rdd` option. Doing this for a dependency of `galaxy-a6-base` leaves the system in a state inconsistent with this meta-package, so it's better to remove the meta-package first (point 2).

---

**All four packages of this part are ready. All that remains is to check the whole set.**
