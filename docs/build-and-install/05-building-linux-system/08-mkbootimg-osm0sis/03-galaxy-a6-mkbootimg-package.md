# 3. The galaxy-a6-mkbootimg Package

## 3.1. Introduction

The package recipe lives in the repository at `packages/galaxy-a6-mkbootimg/PKGBUILD`. The package contains two static files for ARM64, `mkbootimg` and `unpackbootimg`, in `/usr/lib/galaxy-a6/bin/`. The sources (the `external/tools/mkbootimg-osm0sis` submodule) are **never modified in it**: the build happens in a private copy, which `makepkg` creates in its working directory.

---

## 3.2. The PKGBUILD File

```bash
pkgname=galaxy-a6-mkbootimg
pkgver=2022.11.09
pkgrel=1
pkgdesc="mkbootimg and unpackbootimg (osm0sis) for assembling the boot image of the Samsung Galaxy A6 2018"
arch=('aarch64')
url="https://github.com/osm0sis/mkbootimg"
license=('Apache-2.0' 'BSD-3-Clause')
# Both tools are stripped by the Makefile (-s) with the cross toolchain.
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
	rm -rf "$srcdir/mkbootimg"
	cp -a "$_repo/external/tools/mkbootimg-osm0sis" "$srcdir/mkbootimg"
	rm -f "$srcdir/mkbootimg/.git"
}

build() {
	cd "$srcdir/mkbootimg"
	export PATH="$_toolchain:$PATH"
	make CROSS_COMPILE=aarch64-linux-musl- static
}

package() {
	cd "$srcdir/mkbootimg"
	# Kept out of /usr/bin so they can never clash with a package from the distribution.
	install -Dm755 mkbootimg "$pkgdir/usr/lib/galaxy-a6/bin/mkbootimg"
	install -Dm755 unpackbootimg "$pkgdir/usr/lib/galaxy-a6/bin/unpackbootimg"
}
```

The header fields `_repo`, `_toolchain`, `prepare()`, and `options` work the same way as in the BusyBox package (see chapter [3. The galaxy-a6-busybox Package](../04-busybox-shell-utilities/03-galaxy-a6-busybox-package.md)), so we don't repeat their description here. Below is only what's different here.

---

## 3.3. The `build()` Function

```bash
make CROSS_COMPILE=aarch64-linux-musl- static
```

| Fragment                          | What does it do?                                                                                                                                                                                          |
| -----------------------------------| -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| `CROSS_COMPILE=aarch64-linux-musl-` | The `Makefile` prepends this prefix to tool names, so instead of `gcc` and `ar` it uses `aarch64-linux-musl-gcc` and `aarch64-linux-musl-ar`. Note the trailing `-`.                  |
| `static`                          | A target provided by the `Makefile`: builds the same thing as `all`, but appends `-static` to the linker flags.                                                                                        |

The bundled `Makefile` does the rest: it appends `-ffunction-sections -O3`, links with `-Wl,--gc-sections -s` (removes unused code and **debug symbols**, so there's no separate `strip` step, and `options` has `!strip`), compiles `libmincrypt` into `libmincrypt.a` and builds `mkbootimg` and `unpackbootimg`. Each file is compiled with `-Werror`, meaning compiler warnings halt the build.

> ⚠️ **WARNING! The `!buildflags` option matters here.** The `Makefile` appends its own flags to the `CFLAGS` variable, so if `makepkg` passed the computer's own flags into the environment (e.g. `-march=x86-64`), they would reach the cross-compiler and the build would fail. See chapter [1. Build Tools and Variables](../01-build-environment-setup/01-build-tools-and-variables.md) for details.

> 💡 **Important! A known bug on newer GCC versions.** The `libmincrypt` code dates back to around 2013. Newer compilers (tested with native GCC 14 on the build computer) report a `-Wstringop-overflow` warning in the `RSA_verify()` function, which, with `-Werror`, halts the build:
>
> ```
> rsa.c: In function 'RSA_verify':
> rsa.c:283:16: error: writing 8 bytes into a region of size 4 [-Werror=stringop-overflow=]
>   283 |         buf[i] ^= *hash++;
>       |                ^~
> rsa.c:254:13: note: at offset 252 into destination object 'buf' of size 256
>   254 |     uint8_t buf[RSANUMBYTES];
>       |             ^~~
> cc1: all warnings being treated as errors
> ```
>
> This is a false alarm: the loop is bounded by a counter at runtime. **The cross-toolchain used in this documentation (GCC 11.2.1) does not report it**, so the default `PKGBUILD` works without a workaround. If you ever switch to a newer cross-toolchain and see this error, change the command in `build()` to the one below. It downgrades only this one category back to a plain warning, while `-Werror` remains for every other issue:
>
> ```bash
> make CROSS_COMPILE=aarch64-linux-musl- CFLAGS="-ffunction-sections -O3 -Wno-error=stringop-overflow" static
> ```
>
> The `CFLAGS` value from the command line **replaces** the `CFLAGS += ...` from the `Makefile` (command-line variables have higher priority in `make`), which is why `-ffunction-sections -O3` has to be repeated in it. This version of the command was tested with the project's cross-toolchain: it produces identical files.

---

## 3.4. The `package()` Function

```bash
install -Dm755 mkbootimg "$pkgdir/usr/lib/galaxy-a6/bin/mkbootimg"
install -Dm755 unpackbootimg "$pkgdir/usr/lib/galaxy-a6/bin/unpackbootimg"
```

Both files end up in `/usr/lib/galaxy-a6/bin/`, **outside** `/usr/bin`, so they never collide with a package from the distribution. `dtbtool-exynos` (chapter 7) is in the same directory, and the boot image updater looks for all three tools right there.

> 💡 **Important! Licenses.** `mkbootimg` comes from AOSP and is under the Apache-2.0 license. The `libmincrypt` library is under the BSD-3-Clause license. That's why both appear in the `license` field.

---

**Once you're familiar with the `PKGBUILD`, you can build the package.**
