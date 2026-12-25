# 3. The galaxy-a6-dtbtool-exynos Package

## 3.1. Introduction

The package recipe lives in the repository at `packages/galaxy-a6-dtbtool-exynos/PKGBUILD`. The package contains one file: the static `dtbtool-exynos` for ARM64, in `/usr/lib/galaxy-a6/bin/`. The tool's sources (the `external/tools/dtbtool-exynos` submodule) and `libfdt` from the kernel tree (the `external/kernel` submodule) are **never modified in it**: `PKGBUILD` copies the needed files into its own working directory.

---

## 3.2. The PKGBUILD File

```bash
pkgname=galaxy-a6-dtbtool-exynos
pkgver=1.1.0
pkgrel=1
pkgdesc="dtbtool-exynos, merges the device tree blobs into the dtbh.img of the Samsung Galaxy A6 2018 boot image"
arch=('aarch64')
url="https://github.com/lvkaszus/galaxy-a6-linux"
license=('BSD-3-Clause' 'BSD-2-Clause')
# The tool is stripped in build() with the cross toolchain.
# !buildflags and !makeflags keep the x86-64 CFLAGS and MAKEFLAGS of the host's
# makepkg.conf away from this cross build.
options=(!strip !debug !buildflags !makeflags)

_repo="$startdir/../.."
_toolchain="$_repo/toolchains/aarch64-linux-musl-cross/bin"
# libfdt is built from the sources in the kernel tree (BSD-2-Clause option of
# its dual license), so the tool does not depend on any libfdt on the device.
_libfdt="$_repo/external/kernel/scripts/dtc/libfdt"

prepare() {
	if [ ! -x "$_toolchain/aarch64-linux-musl-gcc" ]; then
		error "missing the musl cross toolchain in $_toolchain"
		return 1
	fi

	rm -rf "$srcdir/build"
	mkdir -p "$srcdir/build/libfdt"
	cp "$_repo/external/tools/dtbtool-exynos/dtbtool-exynos.c" "$srcdir/build/"
	cp "$_libfdt"/*.c "$_libfdt"/*.h "$srcdir/build/libfdt/"
}

build() {
	cd "$srcdir/build"
	export PATH="$_toolchain:$PATH"

	aarch64-linux-musl-gcc -O2 -fomit-frame-pointer -Wall -static -Ilibfdt \
		-o dtbtool-exynos dtbtool-exynos.c \
		libfdt/fdt.c libfdt/fdt_ro.c libfdt/fdt_strerror.c
	aarch64-linux-musl-strip --strip-all dtbtool-exynos
}

package() {
	cd "$srcdir/build"
	# Kept out of /usr/bin so it can never clash with a package from the distribution.
	install -Dm755 dtbtool-exynos "$pkgdir/usr/lib/galaxy-a6/bin/dtbtool-exynos"
}
```

The header fields `_repo`, `_toolchain`, and `options` work the same way as in the BusyBox package (see chapter [3. The galaxy-a6-busybox Package](../04-busybox-shell-utilities/03-galaxy-a6-busybox-package.md)), so we don't repeat their description here. Below is only what's different here.

---

## 3.3. Why Don't We Use the Tool Repository's `Makefile`?

The `Makefile` bundled with the sources uses the default, native `cc` compiler and hard-links the tool against the system's `/usr/lib/libfdt.so` library. It doesn't suit this project's purposes:

- it links dynamically against the build computer's library, while we need a static file for ARM64, with no libraries at all,
- the `/usr/lib/libfdt.so` path doesn't exist on systems with a multiarch layout (Debian, Ubuntu),
- it names the output file `dtbTool-exynos` (capital T), inconsistently with the rest of the project.

`PKGBUILD` therefore compiles the source file directly with a single cross-compiler command and doesn't touch the `Makefile`.

---

## 3.4. The `prepare()` Function

Checks for the presence of the cross-toolchain, then assembles the full set of files to compile in the working directory `$srcdir/build`: the `dtbtool-exynos.c` file from the tool's submodule, and all the `.c` and `.h` files of the `libfdt` library from the kernel tree (`external/kernel/scripts/dtc/libfdt`). The files are copied, so both submodules stay untouched.

---

## 3.5. The `build()` Function

```bash
aarch64-linux-musl-gcc -O2 -fomit-frame-pointer -Wall -static -Ilibfdt \
	-o dtbtool-exynos dtbtool-exynos.c \
	libfdt/fdt.c libfdt/fdt_ro.c libfdt/fdt_strerror.c
```

| Fragment                                  | What does it do?                                                                                                                                              |
| -------------------------------------------| --------------------------------------------------------------------------------------------------------------------------------------------------------------|
| `-O2 -fomit-frame-pointer -Wall`          | The same optimization and warning flags that the tool's `Makefile` uses.                                                                          |
| `-static`                                 | Static linking: the file runs on the phone without any libraries.                                                                                 |
| `-Ilibfdt`                                | The directory with the `libfdt` headers, copied in `prepare()`.                                                                                              |
| `libfdt/fdt.c`, `fdt_ro.c`, `fdt_strerror.c` | The three `libfdt` files sufficient to read properties from `.dtb` files (parsing the structure, reading properties, translating error codes).    |

Then `aarch64-linux-musl-strip --strip-all` removes debug symbols. We do this manually, because `options` disables `makepkg`'s automatic `strip` (it would use the computer's own tool, not the cross-toolchain).

> 💡 **Important! Licenses.** The tool itself is under the BSD-3-Clause license. `libfdt` is dual-licensed (`GPL-2.0-or-later OR BSD-2-Clause`, visible in the SPDX header of each of its files), and `PKGBUILD` uses the BSD-2-Clause variant. That's why both BSD licenses appear in the `license` field.

---

## 3.6. The `package()` Function

```bash
install -Dm755 dtbtool-exynos "$pkgdir/usr/lib/galaxy-a6/bin/dtbtool-exynos"
```

The tool ends up in `/usr/lib/galaxy-a6/bin/`, **outside** `/usr/bin`, so it never collides with a package from the distribution. `mkbootimg` (chapter 8) is later installed into the same directory, and the boot image updater looks for both tools right there.

---

**Once you're familiar with the `PKGBUILD`, you can build the package.**
