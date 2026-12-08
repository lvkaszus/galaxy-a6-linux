# 4. The galaxy-a6-stage1 Package

## 4.1. Introduction

The Stage 1 scripts and directory skeleton go into the **`galaxy-a6-stage1`** package. The recipe lives in the repository at `packages/galaxy-a6-stage1/PKGBUILD`. The package doesn't compile anything: it copies the ready-made files from `src/initramfs/` into the shared Stage 1 tree (`/usr/lib/galaxy-a6/stage1/root/`, see chapter 1 of this part).

---

## 4.2. The PKGBUILD File

```bash
pkgname=galaxy-a6-stage1
pkgver=1.0.0
pkgrel=1
pkgdesc="Stage 1 initramfs scripts and directory skeleton for the Samsung Galaxy A6 2018"
arch=('any')
url="https://github.com/lvkaszus/galaxy-a6-linux"
license=('MIT')
depends=(
	'galaxy-a6-busybox'
	'galaxy-a6-e2fsprogs'
)
backup=(
	'usr/lib/galaxy-a6/stage1/root/stage1_config'
)

_src="$startdir/../../src/initramfs"

package() {
	# Every Stage 1 package adds its files to this one tree, the boot image
	# updater packs it into the initramfs.
	local root="$pkgdir/usr/lib/galaxy-a6/stage1/root"

	install -dm755 "$root"/{bin,sbin,boot,dev,etc,lib,proc,run,sys,sysroot}
	install -dm1777 "$root/tmp"

	install -Dm755 "$_src/init" "$root/init"
	install -Dm644 "$_src/init_functions" "$root/init_functions"
	install -Dm644 "$_src/stage1_config" "$root/stage1_config"
}
```

| Fragment                         | What does it do?                                                                                                                                                                         |
| ---------------------------------| ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| `arch=('any')`                   | The package contains only scripts and empty directories, so it doesn't depend on the architecture. It builds without `CARCH=aarch64`.                                                                    |
| `depends`                        | Stage 1 needs BusyBox and e2fsprogs. This way `pacman` won't allow installing just the scripts without the tools they invoke, and the boot image always contains the full set.    |
| `backup`                         | `stage1_config` is the only Stage 1 file intended for manual editing on the phone (the [System administration](../../../system-administration/04-changing-stage1-configuration.md) part). Thanks to this array, `pacman` doesn't overwrite a manually modified file on the next package installation - instead it leaves the new version as `.pacnew`. |
| `_src`                           | The directory with the scripts: `$startdir` is the directory with `PKGBUILD`, and `../../src/initramfs` leads to the sources in the repository.                                                              |
| `install -dm755 ...`             | Creates the empty directories from chapter 1 with `0755` permissions.                                                                                                                      |
| `install -dm1777 ... /tmp`       | Creates `/tmp` with `1777` permissions (writable by everyone, with the sticky bit).                                                                                                     |
| `install -Dm755 ... init`        | Installs `init` with the executable bit, because the kernel runs it directly.                                                                                                       |
| `install -Dm644 ... init_functions`, `stage1_config` | Installs the other two files without the executable bit, because they are only loaded by `init` (chapter 2 of this part).                                                  |

> 💡 **Important!** The `galaxy-a6-busybox`, `galaxy-a6-e2fsprogs` and `galaxy-a6-stage1` packages have no files in common: each one adds its own files to the shared tree, so `pacman` installs them without conflicts in any order.

---

**Once you're familiar with the `PKGBUILD`, you can build the package.**
