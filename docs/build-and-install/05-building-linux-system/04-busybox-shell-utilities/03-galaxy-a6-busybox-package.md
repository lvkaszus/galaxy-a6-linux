# 3. The galaxy-a6-busybox Package

## 3.1. Introduction

We build BusyBox as a `pacman` package named **`galaxy-a6-busybox`**. Its only content is the static `busybox` executable for ARM64, which lands in the shared Stage 1 tree at `/usr/lib/galaxy-a6/stage1/root/bin/busybox`. From this tree, together with the e2fsprogs tools and the `init` scripts, the boot image updater assembles the preliminary RAM filesystem (initramfs), which runs first after the kernel boots.

The recipe for the package lives in the repository at `packages/galaxy-a6-busybox/PKGBUILD`. The BusyBox sources (the `external/packages/busybox` submodule, chapter 2) are **never modified by it**: the build happens in a private copy, which `makepkg` creates in its own working directory.

---

## 3.2. The PKGBUILD File

```bash
pkgname=galaxy-a6-busybox
pkgver=1.36.1
pkgrel=1
pkgdesc="Static BusyBox for the Stage 1 initramfs of the Samsung Galaxy A6 2018"
arch=('aarch64')
url="https://busybox.net"
license=('GPL-2.0-only')
# The binary is stripped by BusyBox's own build with the cross toolchain.
# !buildflags and !makeflags keep the x86-64 CFLAGS and MAKEFLAGS of the host's
# makepkg.conf away from this cross build.
options=(!strip !debug !buildflags !makeflags)

_repo="$startdir/../.."
_toolchain="$_repo/toolchains/aarch64-linux-musl-cross/bin"

prepare() {
	if [ ! -x "$_toolchain/aarch64-linux-musl-gcc" ]; then
		error "missing the musl cross toolchain in $_toolchain"
		return 1
	fi

	# Build in a private copy so the submodule in external/ stays clean.
	rm -rf "$srcdir/busybox"
	cp -a "$_repo/external/packages/busybox" "$srcdir/busybox"
	cd "$srcdir/busybox"
	rm -f .git

	make mrproper
	cp "$_repo/src/configs/busybox.config" .config
	# Accept the default answer for options that are new in this BusyBox version.
	yes "" | make ARCH=arm64 CROSS_COMPILE=aarch64-linux-musl- oldconfig >/dev/null
}

build() {
	cd "$srcdir/busybox"
	export PATH="$_toolchain:$PATH"
	make ARCH=arm64 CROSS_COMPILE=aarch64-linux-musl- -j"$(nproc)"
}

package() {
	cd "$srcdir/busybox"
	# Every Stage 1 package adds its files to this one tree, the boot image
	# updater packs it into the initramfs.
	install -Dm755 busybox "$pkgdir/usr/lib/galaxy-a6/stage1/root/bin/busybox"
}
```

| Fragment                 | What does it do?                                                                                                                                                   |
| -------------------------| ------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `arch=('aarch64')`       | The package contains an ARM64 executable, so it's not an `any` package, and we build it with `CARCH=aarch64` (see section 1.6 of the build environment setup part). |
| `license=('GPL-2.0-only')` | BusyBox is licensed under GPL-2.0.                                                                                                                                |
| `_repo`, `_toolchain`    | `$startdir` is the directory containing the `PKGBUILD`, and `../..` leads to the project's root directory. This is how `makepkg` knows the location of the sources, the configuration, and the musl cross-toolchain. |
| `prepare()`              | Prepares a private copy of the sources and the configuration (section 3.3).                                                                                        |
| `build()`                | Compiles BusyBox with the musl cross-toolchain (section 3.4).                                                                                                       |
| `package()`              | Installs the executable into the package directory (section 3.5).                                                                                                   |

---

## 3.3. The `prepare()` Function

1. **Checking the cross-toolchain.** If `aarch64-linux-musl-gcc` is missing from `toolchains/aarch64-linux-musl-cross/bin`, the build ends with a clear error, instead of getting lost in compiler messages (chapter 3 prepares the cross-toolchain).
2. **A private copy of the sources.** `cp -a` copies the submodule into `$srcdir` (`makepkg`'s working directory inside `BUILDDIR`), and `rm -f .git` removes the pointer to the parent repository, which isn't needed for the build. This way the submodule in `external/` stays untouched, and `git status` shows no changes in it.
3. **`make mrproper`** cleans the source tree back to its initial state, so the build always starts from the same point.
4. **Configuration.** We copy the `src/configs/busybox.config` file, shipped with the project, as `.config`. It contains, among other things, `CONFIG_STATIC=y`, which forces static linking (BusyBox then needs no libraries on the phone, not even in the initramfs, where there are none), as well as a set of applets chosen for this project's needs.
5. **`make oldconfig`.** The configuration file might have been created against a different BusyBox version, and new options appear between versions. `oldconfig` is an interactive command: for every new option it asks whether to enable it, e.g.:

   ```
   scripts/kconfig/conf --oldconfig Config.in
   *
   * New feature or bug fix:
   *
   Support for compiling with -flto (EXPERIMENTAL_LTO) [N/y/?] (NEW)
   ```

   The `PKGBUILD` answers all such questions with the default answer (`yes ""` sends an empty line, i.e. pressing Enter), so the build is fully non-interactive, and `oldconfig`'s output is discarded (`>/dev/null`). If you want to deliberately choose values for new options, do it once, when changing the configuration (section [5. [OPTIONAL] Changing the BusyBox Configuration](05-optional-changing-busybox-configuration.md) of this chapter).

---

## 3.4. The `build()` Function

`build()` prepends the musl cross-toolchain to `PATH` and compiles BusyBox:

```bash
make ARCH=arm64 CROSS_COMPILE=aarch64-linux-musl- -j"$(nproc)"
```

`ARCH` specifies the target architecture, and `CROSS_COMPILE` the musl cross-toolchain's tool prefix (note the `-` at the end: without it the build system won't find the tools). The `-j"$(nproc)"` flag requests parallel compilation, using as many threads as your computer has. The `make` invocation itself also builds Kbuild's native helper tools (e.g. the `conf` engine) using the host's plain `gcc`, which is why its dependencies are listed in chapter 1.

> 💡 **Important!** BusyBox, unlike the kernel, produces **a single executable**. In its `Makefile`, the `busybox: busybox_unstripped` rule itself strips debug symbols using the `$(CROSS_COMPILE)strip` tool, so a separate strip step isn't needed. That's why `!strip` is in `options` (it disables `makepkg`'s automatic `strip`, which uses the tool for the host architecture, not ARM64).

---

## 3.5. The `package()` Function

```bash
install -Dm755 busybox "$pkgdir/usr/lib/galaxy-a6/stage1/root/bin/busybox"
```

`$pkgdir` is the directory whose contents end up in the package. The file lands at `/usr/lib/galaxy-a6/stage1/root/bin/busybox`, that is, in the **Stage 1 tree**: the shared directory where every initramfs component package (BusyBox, the e2fsprogs tools, the `init` scripts) places its files in the layout they should have in the empty filesystem. The boot image updater packs this entire tree into the `initramfs`. This way each component can be updated with a separate package, and the boot image is assembled from whatever is currently installed.

---

## 3.6. The `options` Entries and the `makepkg.conf` Flags

| Option        | Why?                                                                                                                                                    |
| --------------| ---------------------------------------------------------------------------------------------------------------------------------------------------------|
| `!strip`      | The file is already stripped by BusyBox's `Makefile` (section 3.4).                                                                                    |
| `!debug`      | We don't create a separate package with debug symbols.                                                                                                 |
| `!buildflags` | Disables passing the `CFLAGS`, `CXXFLAGS` and `LDFLAGS` variables from your computer's `/etc/makepkg.conf` into the build.                              |
| `!makeflags`  | Disables passing `MAKEFLAGS` from `/etc/makepkg.conf`.                                                                                                  |

The last two are essential here. `makepkg` sets the host compiler's flags in the environment, e.g. `-march=x86-64` and `-fcf-protection=full`, and BusyBox reads `CFLAGS` from the environment. The ARM64 cross-compiler doesn't recognize such flags, so without `!buildflags` the build ends in errors:

```
Assembler messages:
Error: unknown architecture `x86-64'

Error: unrecognized option -march=x86-64
cc1: error: unknown value 'x86-64' for '-march'
cc1: note: valid arguments are: armv8-a armv8.1-a armv8.2-a armv8.3-a armv8.4-a armv8.5-a armv8.6-a armv8-r
cc1: error: '-fcf-protection=full' is not supported for this target
```

---

**After reviewing the `PKGBUILD`, you can build the package.**
