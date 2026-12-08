# 3. The galaxy-a6-e2fsprogs Package

## 3.1. Introduction

We build the e2fsprogs tools as a `pacman` package named **`galaxy-a6-e2fsprogs`**. It contains five static ARM64 executables that end up in the shared Stage 1 tree at `/usr/lib/galaxy-a6/stage1/root/sbin/`. Together with BusyBox and the `init` scripts, the boot image updater assembles the initial RAM filesystem (initramfs) from this tree.

The package recipe lives in the repository at `packages/galaxy-a6-e2fsprogs/PKGBUILD`. The sources (the `external/packages/e2fsprogs` submodule, chapter 2 of this part) are **never modified in it**: the build happens in a private copy, which `makepkg` creates in its working directory. This keeps the submodule clean and we don't need separate out-of-tree build mechanisms.

---

## 3.2. The PKGBUILD File

```bash
pkgname=galaxy-a6-e2fsprogs
pkgver=1.47.4
pkgrel=1
pkgdesc="Static e2fsprogs tools for the Stage 1 initramfs of the Samsung Galaxy A6 2018"
arch=('aarch64')
url="https://e2fsprogs.sourceforge.net"
license=('GPL-2.0-only')
# The binaries are stripped in package() with the cross toolchain.
# !buildflags and !makeflags keep the x86-64 CFLAGS and MAKEFLAGS of the host's
# makepkg.conf away from this cross build.
options=(!strip !debug !buildflags !makeflags)

_repo="$startdir/../.."
_toolchain="$_repo/toolchains/aarch64-linux-musl-cross/bin"
_tools=(e2fsck/e2fsck misc/mke2fs misc/tune2fs debugfs/debugfs misc/dumpe2fs)

prepare() {
	if [ ! -x "$_toolchain/aarch64-linux-musl-gcc" ]; then
		error "missing the musl cross toolchain in $_toolchain"
		return 1
	fi

	# Build in a private copy so the submodule in external/ stays clean.
	rm -rf "$srcdir/e2fsprogs"
	cp -a "$_repo/external/packages/e2fsprogs" "$srcdir/e2fsprogs"
	rm -f "$srcdir/e2fsprogs/.git"
}

build() {
	cd "$srcdir/e2fsprogs"
	export PATH="$_toolchain:$PATH"

	export CROSS_COMPILE=aarch64-linux-musl-
	export CC=${CROSS_COMPILE}gcc
	export AR=${CROSS_COMPILE}ar
	export RANLIB=${CROSS_COMPILE}ranlib
	export CFLAGS="-Os -static"
	export LDFLAGS="-static"
	export PKG_CONFIG=false

	./configure --host=aarch64-linux-musl --prefix=/usr --disable-nls --disable-uuidd --disable-imager
	make -j"$(nproc)"
}

package() {
	cd "$srcdir/e2fsprogs"
	export PATH="$_toolchain:$PATH"

	# Every Stage 1 package adds its files to this one tree, the boot image
	# updater packs it into the initramfs.
	local t
	for t in "${_tools[@]}"; do
		install -Dm755 "$t" "$pkgdir/usr/lib/galaxy-a6/stage1/root/sbin/${t##*/}"
		aarch64-linux-musl-strip --strip-all "$pkgdir/usr/lib/galaxy-a6/stage1/root/sbin/${t##*/}"
	done
}
```

The header fields `_repo`, `_toolchain`, and `options` work the same way as in the BusyBox package (see chapter [3. The galaxy-a6-busybox Package](../04-busybox-shell-utilities/03-galaxy-a6-busybox-package.md) in the part on BusyBox), so we don't repeat their description here. Below is only what's different here.

---

## 3.3. The `prepare()` Function

Checks for the presence of the musl cross-toolchain (with a readable error if it's missing), copies the submodule into the private `$srcdir` directory and removes the `.git` pointer from the copy. e2fsprogs has no equivalent of `make mrproper` or `oldconfig` here, because it doesn't use Kbuild: all configuration happens later, in a single `./configure` call.

---

## 3.4. The `build()` Function: Environment Variables

e2fsprogs (GNU Autotools) **does not understand** a single `CROSS_COMPILE` variable the way Kbuild does. Instead of one prefix, `./configure` expects **separate** `CC`, `AR` and `RANLIB` variables, pointing directly at the cross-toolchain tools. `PKGBUILD` sets them based on `CROSS_COMPILE`, so the prefix doesn't need to be repeated manually:

| Variable                        | Value                         | What for?                                                                                                                                                                                                             |
| -------------------------------| --------------------------------| ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `CC`, `AR`, `RANLIB`           | `aarch64-linux-musl-gcc`, etc.   | The specific musl cross-toolchain tools. `./configure` reads them from the environment, so we don't pass them as arguments.                                                                                         |
| `CFLAGS`                       | `-Os -static`                   | Optimization for size and static linking. In BusyBox this is done by the `CONFIG_STATIC` option in `.config`, and e2fsprogs has no such option, so we force staticness with flags.                                      |
| `LDFLAGS`                      | `-static`                       | As above, for the linker. Static files work in the initramfs, where there are no libraries at all.                                                                                                                       |
| `PKG_CONFIG`                   | `false`                         | Disables detection of the system's `pkg-config`, so that `./configure` doesn't use the computer's native (x86-64) `.pc` libraries.                                                                                              |

---

## 3.5. The `build()` Function: `./configure` Flags

```bash
./configure --host=aarch64-linux-musl --prefix=/usr --disable-nls --disable-uuidd --disable-imager
```

**`--host=aarch64-linux-musl`** - The so-called *triplet* of the target platform. It is this flag, not the `CC`, `AR` and `RANLIB` variables themselves, that tells Autotools we're doing **cross-compilation**: the build machine (`--build`, auto-detected as your x86-64) differs from the machine the program is meant to run on (`--host`, i.e. ARM64). Without it, `./configure` would assume you're building a program for the computer you're working on.

**`--prefix=/usr`** - The standard installation base path for Autotools. The package doesn't use `make install`, it copies the selected files itself, so this flag doesn't affect the location of the files in the package.

**`--disable-nls`** - Disables message translation support (*Native Language Support*). Eliminates the dependency on `gettext` and unnecessary translation data in the executables.

**`--disable-uuidd`** - Disables building `uuidd`, a daemon generating UUIDs on request. The tools can generate UUIDs on their own (e.g. `mke2fs` when creating a filesystem), so the daemon isn't needed.

**`--disable-imager`** - Disables building `e2image`, a tool for creating an image of filesystem metadata. Unused in this project.

You can display the full list of options with the `./configure --help` command in the source directory. If you change the flags, increase `pkgrel` in `PKGBUILD` (section 4.5).

After `./configure`, `build()` runs `make -j"$(nproc)"`, i.e. a parallel compilation on as many threads as your computer has.

---

## 3.6. The `package()` Function

Unlike BusyBox (a single file), e2fsprogs produces **many** executables, scattered across source subdirectories (`e2fsck/`, `misc/`, `debugfs/`, `resize/`, etc.). The package contains **five** of them, listed in the `_tools` array:

| File      | What is it used for in the initramfs?                                                                                                  |
| ----------| ---------------------------------------------------------------------------------------------------------------------------------------|
| `e2fsck`  | The `init` script runs it automatically (`e2fsck -p`) on every boot, before the rootfs partition is mounted.       |
| `mke2fs`  | For manual use from the Stage 1 rescue shell, e.g. to recreate a filesystem.                                             |
| `tune2fs` | For manual use from the rescue shell: changing the parameters of an existing filesystem.                                         |
| `debugfs` | For manual use from the rescue shell: data rescue and inspecting filesystem structures.                                    |
| `dumpe2fs`| For manual use from the rescue shell: printing information from the filesystem header.                                        |

The `for` loop installs each of them into `$pkgdir/usr/lib/galaxy-a6/stage1/root/sbin/` under its bare filename (`${t##*/}` strips the directory part from `e2fsck/e2fsck`) and immediately strips debug symbols with the `aarch64-linux-musl-strip` tool. We do this manually, because `./configure` and `make` don't produce a stripped version, and `makepkg`'s automatic `strip` is disabled with the `!strip` option (it would use the computer's own tool, not the cross-toolchain). The remaining compiled files (e.g. `resize2fs`, `badblocks`, `chattr`) don't end up in the package.

> 💡 **Important!** To create the `rootfs.img` image on the build computer, the part on the rootfs needs `mke2fs` and `e2fsck` in exactly the same version as on the phone. We then pull them directly from this package (they are ARM64 binaries, run through the emulator from chapter [2. ARM64 Emulation on the Build Host](../01-build-environment-setup/02-arm64-emulation-on-build-host.md)), instead of using the version from the computer's package manager.

---

**Once you're familiar with the `PKGBUILD`, you can build the package.**
