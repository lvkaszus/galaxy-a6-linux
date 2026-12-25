# 5. The galaxy-a6-bootimg Package

## 5.1. The PKGBUILD File

The script, the hook, and the boot image configuration are provided by the **`galaxy-a6-bootimg`** package. The recipe lives in the repository at `packages/galaxy-a6-bootimg/PKGBUILD`. The package doesn't compile anything (it's a shell script, a configuration file, and a hook file), so it's of type `any`:

```bash
pkgname=galaxy-a6-bootimg
pkgver=1.0.0
pkgrel=1
pkgdesc="Builds the boot image of the Samsung Galaxy A6 2018 from the installed packages and writes it to the BOOT partition"
arch=('any')
url="https://github.com/lvkaszus/galaxy-a6-linux"
license=('MIT')
depends=(
	'coreutils'
	'cpio'
	'galaxy-a6'
	'galaxy-a6-dtbtool-exynos'
	'galaxy-a6-mkbootimg'
	'galaxy-a6-stage1'
	'grep'
	'gzip'
	'util-linux'
)
backup=('etc/galaxy-a6/bootimg.conf')

_src="$startdir/../../src/bootimg"

package() {
	install -Dm755 "$_src/galaxy-a6-update-bootimg" "$pkgdir/usr/bin/galaxy-a6-update-bootimg"
	install -Dm644 "$_src/90-galaxy-a6-bootimg.hook" "$pkgdir/usr/share/libalpm/hooks/90-galaxy-a6-bootimg.hook"
	install -Dm644 "$_src/bootimg.conf" "$pkgdir/etc/galaxy-a6/bootimg.conf"
}
```

| Fragment                 | What it does                                                                                                                                                                                       |
| -------------------------| -----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| `arch=('any')`           | The package only contains a script, a hook, and configuration, so it doesn't depend on the architecture. It builds without `CARCH=aarch64`.                                                                              |
| `depends`                | The tools the script uses (`cpio`, `gzip`, `grep`, `coreutils`, `util-linux`), and the packages providing the image components: the `galaxy-a6` kernel, `galaxy-a6-stage1` (which in turn requires BusyBox and e2fsprogs), and `dtbtool-exynos` and `mkbootimg`. This means it's impossible to install the updater without everything needed to assemble the image. |
| `backup`                 | Marks `/etc/galaxy-a6/bootimg.conf` as a configuration file that `pacman` doesn't overwrite after your changes (section 2.4).                                                               |
| `install -Dm755 ...`     | The script goes to `/usr/bin` with the executable bit set.                                                                                                                                              |
| `install -Dm644 ... .hook` | The hook goes to `/usr/share/libalpm/hooks/`, from where `pacman` reads it.                                                                                                                          |
| `install -Dm644 ... .conf` | The configuration goes to `/etc/galaxy-a6/`.                                                                                                                                                    |

> 💡 **Important!** `galaxy-a6` is the name of the **kernel** package (built in chapter 2). The kernel's `pkgbase` is set to `galaxy-a6`, so it's this package that provides `vmlinuz`, the modules, and the DTB.

---

## 5.2. Build

Before building, make sure you have `makepkg` and the `BUILDDIR` and `PKGDEST` variables set (chapter 1 of the build environment setup part), and that you're in the project's root directory. The package is of type `any`, so you **don't need** `CARCH=aarch64`:

```bash
cd packages/galaxy-a6-bootimg
makepkg -f -d
cd ../..
```

Example, correct output:

```
galaxy-a6-linux@builder:~/galaxy-a6-linux$ cd packages/galaxy-a6-bootimg
galaxy-a6-linux@builder:~/galaxy-a6-linux/packages/galaxy-a6-bootimg$ makepkg -f -d
==> Making package: galaxy-a6-bootimg 1.0.0-1 (Sun Dec  6 21:47:12 2026)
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
==> Creating package "galaxy-a6-bootimg"...
  -> Generating .PKGINFO file...
  -> Generating .BUILDINFO file...
  -> Generating .MTREE file...
  -> Compressing package...
==> Leaving fakeroot environment.
==> Finished making: galaxy-a6-bootimg 1.0.0-1 (Sun Dec  6 21:47:13 2026)

galaxy-a6-linux@builder:~/galaxy-a6-linux/packages/galaxy-a6-bootimg$ cd ../..

galaxy-a6-linux@builder:~/galaxy-a6-linux$
```

---

## 5.3. Verifying the Package Contents

```bash
bsdtar -tvf out/pacman/galaxy-a6-bootimg-*-any.pkg.tar.zst | grep -v "\.\(BUILDINFO\|MTREE\|PKGINFO\)"
pacman -Qip out/pacman/galaxy-a6-bootimg-*-any.pkg.tar.zst
```

Example, correct output (with `pacman -Qip` showing only the most important fields):

```
galaxy-a6-linux@builder:~/galaxy-a6-linux$ bsdtar -tvf out/pacman/galaxy-a6-bootimg-*-any.pkg.tar.zst | grep -v "\.\(BUILDINFO\|MTREE\|PKGINFO\)"
drwxr-xr-x  0 root   root        0 Dec  6 21:47 etc/
drwxr-xr-x  0 root   root        0 Dec  6 21:47 etc/galaxy-a6/
-rw-r--r--  0 root   root      539 Dec  6 21:47 etc/galaxy-a6/bootimg.conf
drwxr-xr-x  0 root   root        0 Dec  6 21:47 usr/
drwxr-xr-x  0 root   root        0 Dec  6 21:47 usr/bin/
-rwxr-xr-x  0 root   root     4357 Dec  6 21:47 usr/bin/galaxy-a6-update-bootimg
drwxr-xr-x  0 root   root        0 Dec  6 21:47 usr/share/
drwxr-xr-x  0 root   root        0 Dec  6 21:47 usr/share/libalpm/
drwxr-xr-x  0 root   root        0 Dec  6 21:47 usr/share/libalpm/hooks/
-rw-r--r--  0 root   root      393 Dec  6 21:47 usr/share/libalpm/hooks/90-galaxy-a6-bootimg.hook

galaxy-a6-linux@builder:~/galaxy-a6-linux$ pacman -Qip out/pacman/galaxy-a6-bootimg-*-any.pkg.tar.zst
Name            : galaxy-a6-bootimg
Version         : 1.0.0-1
Description     : Builds the boot image of the Samsung Galaxy A6 2018 from the installed packages and writes it to the BOOT partition
Architecture    : any
Licenses        : MIT
Depends On      : coreutils  cpio  galaxy-a6  galaxy-a6-dtbtool-exynos  galaxy-a6-mkbootimg  galaxy-a6-stage1  grep  gzip  util-linux
[...]

galaxy-a6-linux@builder:~/galaxy-a6-linux$
```

In particular, check that `galaxy-a6-update-bootimg` has `-rwxr-xr-x` (executable), and that the hook and the configuration have `-rw-r--r--`.

---

## 5.4. Rebuilding

After changing the script, the hook, or the configuration in `src/bootimg/`, rebuild the package with the command from section 5.2, and bump `pkgrel` if the new version is going to a device that already has `galaxy-a6-bootimg` installed (`pacman` only updates packages when the release number is higher). Updating the package changes the files on the hook's `Target` list (including `bootimg.conf`), so the boot image will then be assembled anew.

---

**The package is ready. All that remains is to check that the whole mechanism works.**
