# 4. Linux Kernel Configuration and Build

## 4.1. Loading the Default Configuration (`defconfig`)

The kernel fork used in this project already contains a ready-made `arch/arm64/configs/exynos7870_defconfig` file - a set of configuration options (`CONFIG_*`) chosen for the Samsung Exynos 7870 platform. The defconfig file itself is not yet an active kernel configuration - we need to load it so that the build system generates the actual `.config` file from it, which the rest of the configuration and compilation process uses.

All commands in this chapter use the relative path `O=../../build/kernel`, so they must be run from inside the kernel source directory:

```bash
cd external/kernel
```

```bash
make O=../../build/kernel exynos7870_defconfig
```

> 💡 **Important!** The target name passed to `make` corresponds exactly to the name of the file placed in `arch/arm64/configs/` - this is the standard Kbuild convention for all defconfig files in the Linux kernel.
>
> The `.config` file generated from this target will land in `build/kernel/.config`, not in the source directory - following the out-of-tree mode set up in section 3.4.

---

## 4.2. Updating the Configuration to the Current Kernel Version (`make olddefconfig`)

The `exynos7870_defconfig` file is committed together with the specific kernel version the `external/kernel` submodule is pinned to - under normal conditions it is therefore already fully up to date. This step matters mainly when you locally switch the submodule's source to a different version (see section 2.4) - new configuration options appear between kernel versions, and old ones are sometimes removed or renamed. To fill in the `.config` file with default values for any options that might be missing, we run:

```bash
make O=../../build/kernel olddefconfig
```

> 💡 **Important!** The `make olddefconfig` command automatically accepts default values for every configuration option absent from the loaded defconfig. This is a recommended step, always performed right after loading any defconfig, regardless of whether you actually changed the kernel version or not.

---

## 4.3. [OPTIONAL] Manually Editing the Configuration (`make menuconfig`)

If you want to manually review or adjust any of the kernel's configuration options (e.g. enable an additional driver, a debugging module, or change how a given feature is built in - compiled in permanently or as a dynamically loaded module), you can use the interactive, text-based configuration interface:

```bash
make O=../../build/kernel menuconfig
```

> ⚠️ **WARNING!** This step is entirely optional, and intended for people who deliberately want to modify the kernel configuration beyond what `exynos7870_defconfig` provides. If you have no specific reason to change anything, you can safely skip this step and move straight to compilation - the default configuration from the defconfig is fully sufficient to build a working kernel for this device.

---

## 4.4. Building the Kernel Package (`make pacman-pkg`)

After preparing the `.config` file, we compile the kernel and immediately assemble it into a `pacman` package with a single command. The kernel source tree contains a ready-made `scripts/package/PKGBUILD` file for this purpose: `make pacman-pkg` copies it into the build directory (`build/kernel`), compiles the kernel, the modules and the DTB files, and then runs `makepkg`. Before running this, make sure that in your current terminal session you have the variables from chapter 3 set (`ARCH`, `CROSS_COMPILE`, `KBUILD_BUILD_USER`, `KBUILD_BUILD_HOST`, `LOCALVERSION`), as well as `PKGDEST` from chapter 1 of the build environment setup part (the absolute path to `out/pacman`):

```bash
PACMAN_PKGBASE=galaxy-a6 PACMAN_EXTRAPACKAGES= MAKEPKGOPTS="-f -d" \
	make O=../../build/kernel -j$(nproc) KBUILD_IMAGE=arch/arm64/boot/Image pacman-pkg
```

| Fragment                                | What does it do?                                                                                                                                                                                                 |
| -----------------------------------------| ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| `PACMAN_PKGBASE=galaxy-a6`              | The name of the kernel package. By default it would be `linux-upstream`. The project's other packages reference the `galaxy-a6` package (e.g. the boot image updater), and `mkinitcpio` uses this name to name the kernel in `/boot`. |
| `PACMAN_EXTRAPACKAGES=`                 | Empty: we **don't** build the additional packages (by default `headers`, `api-headers` and `debug`), since they're not needed on the phone, and `api-headers` would conflict with the system's `linux-api-headers` package. |
| `MAKEPKGOPTS="-f -d"`                   | Options passed to `makepkg`: `-f` overwrites the existing package, `-d` skips checking build dependencies on the computer (section 1.6 of the build environment setup part).                                  |
| `O=../../build/kernel`                  | The build directory (out-of-tree mode, section 3.4). The kernel's `PKGBUILD` file and `makepkg`'s working directory also end up there.                                                                          |
| `-j$(nproc)`                            | Parallel compilation, using as many threads as your computer has logical cores. If you run out of RAM, replace `$(nproc)` with a smaller number (e.g. `-j4`).                                                  |
| `KBUILD_IMAGE=arch/arm64/boot/Image`    | **Crucial.** Specifies which kernel file ends up in the package as `vmlinuz`. By default, on ARM64 this would be the compressed `Image.gz`, and this phone's bootloader **cannot** boot a compressed kernel (chapter 1 of the boot image part). The flag forces the raw `Image` file. |
| `pacman-pkg`                            | The `make` target that assembles the package.                                                                                                                                                                   |

> ⚠️ **WARNING!** Omitting `KBUILD_IMAGE=arch/arm64/boot/Image` gives a package that builds without error, but contains a compressed kernel. A boot image assembled from such a kernel **will not boot** on the phone. Check in section 5.3 that `vmlinuz` in the package is a raw image.

> 💡 **Important!** The modules in the package are **stripped of debug symbols** (`INSTALL_MOD_STRIP=1` is set in the kernel's `PKGBUILD`), which shrinks the modules directory from around 137 MB to around 28 MB. This matters for the size of the Stage 2 initramfs (chapter 11 of the rootfs part).

> 💡 **Important! Message language.** The kernel build system doesn't pass `LC_ALL` through to `makepkg`, so `makepkg`'s messages use the language set in `LANG`. If you'd prefer English messages (e.g. to compare with the examples in this documentation), prepend `LANG=C` before the command.

Example, correct output (`LANG=C`). On a fresh tree the compilation prints thousands of lines of `CC`, `LD` and `AR`, so the middle part has been omitted from the example (`[...]`):

```
galaxy-a6-linux@builder:~/galaxy-a6-linux/external/kernel$ PACMAN_PKGBASE=galaxy-a6 PACMAN_EXTRAPACKAGES= MAKEPKGOPTS="-f -d" make O=../../build/kernel -j$(nproc) KBUILD_IMAGE=arch/arm64/boot/Image pacman-pkg
make[1]: Entering directory '/home/galaxy-a6-linux/galaxy-a6-linux/build/kernel'
BUILDDIR="/home/galaxy-a6-linux/galaxy-a6-linux/build/kernel/pacman" \
	CARCH="aarch64" \
	KBUILD_MAKEFLAGS="rR -j12 --jobserver-auth=fifo:/tmp/GMfifo748145 --no-print-directory -- O=../../build/kernel KBUILD_IMAGE=arch/arm64/boot/Image" \
	KBUILD_REVISION="3" \
	makepkg -f -d
==> Making package: galaxy-a6 7.2.15_exynos7870-3 (Sun Dec  6 21:26:01 2026)
==> WARNING: Skipping dependency checks.
==> Retrieving sources...
==> Extracting sources...
==> Removing existing $pkgdir/ directory...
==> Starting build()...
[...]
  LD      vmlinux.unstripped
  NM      System.map
  SORTTAB vmlinux.unstripped
  OBJCOPY vmlinux
  GEN     modules.builtin.modinfo
  GEN     modules.builtin
  OBJCOPY arch/arm64/boot/Image
==> Entering fakeroot environment...
==> Starting package_galaxy-a6()...
Installing boot image...
Installing modules...
[...]
  DEPMOD  /home/galaxy-a6-linux/galaxy-a6-linux/build/kernel/pacman/galaxy-a6/pkg/galaxy-a6/usr/lib/modules/7.2.15-exynos7870
Installing dtbs...
[...]
==> Tidying install...
  -> Removing libtool files...
  -> Removing static library files...
  -> Purging unwanted files...
  -> Compressing man and info pages...
==> Checking for packaging issues...
==> Creating package "galaxy-a6"...
  -> Generating .PKGINFO file...
  -> Generating .BUILDINFO file...
  -> Generating .MTREE file...
  -> Compressing package...
==> Leaving fakeroot environment.
==> Finished making: galaxy-a6 7.2.15_exynos7870-3 (Sun Dec  6 21:26:11 2026)
make[1]: Leaving directory '/home/galaxy-a6-linux/galaxy-a6-linux/build/kernel'

galaxy-a6-linux@builder:~/galaxy-a6-linux/external/kernel$
```

The finished package is in `out/pacman/` (the `PKGDEST` directory).

> ⚠️ **WARNING! The release number increases with every build.** The number after the hyphen in the package version (`7.2.15_exynos7870-3`) is a build counter stored in the `build/kernel/.version` file. **Every** run of `make pacman-pkg` increments it by one and creates a **new file** (`...-3-...`, then `...-4-...` etc.), even if you changed nothing. This has an upside: `pacman -U` on the phone always sees a newer version and updates the package. It also has a downside: old kernel packages pile up in `out/pacman/`. When commands in later parts use the `galaxy-a6-[0-9]*` wildcard, leave only the kernel package you want to install in that directory.

---

## 4.5. [OPTIONAL] Trial Compilation Without Packaging

If you want to check whether a change to the configuration or sources compiles, without assembling a package (and without incrementing the release number), you can invoke individual `make` targets separately. This is also useful when you want to rebuild just one component:

| Command                                        | What does it do?                                                                                                                                                                 |
| ------------------------------------------------| ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| `make O=../../build/kernel -j$(nproc) Image`   | Compiles only the kernel image itself (`build/kernel/arch/arm64/boot/Image`), without modules or DTB files.                                                                      |
| `make O=../../build/kernel -j$(nproc) modules` | Compiles only the kernel modules marked `M` in the configuration, without the kernel image itself.                                                                               |
| `make O=../../build/kernel -j$(nproc) dtbs`    | Compiles the Device Tree Blob (`.dtb`) files from the `.dts` files in the source tree - including `exynos7870-a6lte.dts`. |

> 💡 **Important!** Note that the resulting paths (e.g. `arch/arm64/boot/Image`) are relative to the **build directory** (`build/kernel/`), not to the source directory. The full path to the kernel image after compilation is `build/kernel/arch/arm64/boot/Image`. These commands do not create a package: the finished package is only produced by the command in section 4.4.

---

## 4.6. [OPTIONAL] Kernel Headers for Building Your Own Modules

By default, `make pacman-pkg` can build three additional packages (`headers`, `api-headers` and `debug`). In the command from section 4.4 we disabled them with the empty `PACMAN_EXTRAPACKAGES=` variable, since they're not needed on the phone. If you want to build your **own kernel modules out of tree** (e.g. drivers via DKMS), you need the `headers` package. You can build it by entering its name in that variable (run it from `external/kernel`, like the command in section 4.4):

```bash
PACMAN_PKGBASE=galaxy-a6 PACMAN_EXTRAPACKAGES="headers" MAKEPKGOPTS="-f -d" \
	make O=../../build/kernel -j$(nproc) KBUILD_IMAGE=arch/arm64/boot/Image pacman-pkg
```

This will produce **two** packages with the same version number in `PKGDEST`: `galaxy-a6-...` (the kernel) and `galaxy-a6-headers-...`. Example, correct `ls` output from the target directory:

```
galaxy-a6-linux@builder:~/galaxy-a6-linux$ ls -l out/pacman/galaxy-a6-*
-rw-r--r-- 1 galaxy-a6-linux galaxy-a6-linux 17075521 Dec  6 21:32 out/pacman/galaxy-a6-7.2.15_exynos7870-5-aarch64.pkg.tar.zst
-rw-r--r-- 1 galaxy-a6-linux galaxy-a6-linux 13622837 Dec  6 21:32 out/pacman/galaxy-a6-headers-7.2.15_exynos7870-5-aarch64.pkg.tar.zst

galaxy-a6-linux@builder:~/galaxy-a6-linux$
```

> 💡 The version in this example output will differ from yours.

The `galaxy-a6-headers` package contains the files needed to build a module: the `Makefile`, scripts, headers and `Module.symvers` in `/usr/lib/modules/<version>/build`, as well as the kernel's `System.map` and `.config`, and a `/usr/src/galaxy-a6` symlink. It's about 13 MB (around 55 MB once installed).

> ⚠️ **WARNING!** Install a **matching pair** of packages (kernel and headers) from the same build on the phone. A module built against the headers must match the running kernel. The kernel checks this with the `vermagic` field, which holds the kernel version and a few build options (in the example below `SMP preempt mod_unload aarch64`). Every `make pacman-pkg` also increments the release number (section 4.4) and rebuilds the kernel from scratch. The safest approach is therefore to keep headers from exactly the same build the installed kernel came from. This kernel's configuration doesn't have `CONFIG_MODVERSIONS` enabled, so the kernel doesn't compare symbol checksums, and the match is checked only via `vermagic`.

> 💡 **Important!** **Don't add** `api-headers` or `debug` to this variable unless you have a specific reason to. The `api-headers` package declares a conflict with the Arch Linux ARM system's `linux-api-headers` package and will make installation harder, while `debug` contains an unstripped `vmlinux` (dozens of megabytes), only needed for kernel debugging.

### 4.6.1. Verification and a Trial Module Build

The commands below are given relative to the project's root directory, not to `external/kernel` used in the rest of this chapter:

```bash
cd ../..
```

The script that adds the headers rebuilds the helper programs (`modpost`, `fixdep`) with the cross-compiler, so in the package they are files for **ARM64**, meant to be run on the phone. Unpack the package and check this:

```bash
mkdir -p build/kernel-headers-check
bsdtar -xpf out/pacman/galaxy-a6-headers-*-aarch64.pkg.tar.zst -C build/kernel-headers-check usr
file build/kernel-headers-check/usr/lib/modules/*/build/scripts/mod/modpost
```

```
galaxy-a6-linux@builder:~/galaxy-a6-linux$ file build/kernel-headers-check/usr/lib/modules/7.2.15-exynos7870/build/scripts/mod/modpost
build/kernel-headers-check/usr/lib/modules/7.2.15-exynos7870/build/scripts/mod/modpost: ELF 64-bit LSB pie executable, ARM aarch64, version 1 (SYSV), dynamically linked, interpreter /lib/ld-linux-aarch64.so.1, BuildID[sha1]=88041d02c0f6fca6[...]

galaxy-a6-linux@builder:~/galaxy-a6-linux$
```

> 💡 **Important!** The version in the example output above will differ from yours. The `*` wildcard in the commands works as long as only one kernel build is present under `build/kernel-headers-check` and `out/pacman`.

You can also build a trial module against these headers, **on the build computer** (cross-compilation). The tools from the package are dynamically linked ARM64 files, so they run in the ARM64 emulation from chapter 2 of the build environment setup part, and the emulator needs to know the ARM64 C library. You point it there with the `QEMU_LD_PREFIX` variable, set to the directory with the cross-compiler's ARM64 C library (`/usr/aarch64-linux-gnu` on Arch Linux, check where your distribution puts it). Example, minimal module:

```bash
mkdir -p build/hello-module
cat > build/hello-module/hello.c <<'EOF'
// SPDX-License-Identifier: GPL-2.0
#include <linux/module.h>
#include <linux/init.h>

static int __init hello_init(void)
{
	pr_info("hello from an out-of-tree module\n");
	return 0;
}

static void __exit hello_exit(void)
{
	pr_info("bye\n");
}

module_init(hello_init);
module_exit(hello_exit);
MODULE_LICENSE("GPL");
MODULE_DESCRIPTION("Out-of-tree module test");
EOF
printf 'obj-m += hello.o\n' > build/hello-module/Makefile

QEMU_LD_PREFIX=/usr/aarch64-linux-gnu make -C build/kernel-headers-check/usr/lib/modules/*/build M="$PWD/build/hello-module" ARCH=arm64 CROSS_COMPILE=aarch64-linux-gnu- modules
```

> 💡 The `*` in `.../usr/lib/modules/*/build` stands for the kernel version. It works as long as only one kernel build is present under `build/kernel-headers-check`.

Example, correct output (the paths depend on the project's location):

```
galaxy-a6-linux@builder:~/galaxy-a6-linux$ QEMU_LD_PREFIX=/usr/aarch64-linux-gnu make -C build/kernel-headers-check/usr/lib/modules/7.2.15-exynos7870/build M="$PWD/build/hello-module" ARCH=arm64 CROSS_COMPILE=aarch64-linux-gnu- modules
make: Entering directory '/home/galaxy-a6-linux/galaxy-a6-linux/build/kernel-headers-check/usr/lib/modules/7.2.15-exynos7870/build'
make[1]: Entering directory '/home/galaxy-a6-linux/galaxy-a6-linux/build/hello-module'
  CC [M]  hello.o
  MODPOST Module.symvers
  CC [M]  hello.mod.o
  CC [M]  .module-common.o
  LD [M]  hello.ko
make[1]: Leaving directory '/home/galaxy-a6-linux/galaxy-a6-linux/build/hello-module'
make: Leaving directory '/home/galaxy-a6-linux/galaxy-a6-linux/build/kernel-headers-check/usr/lib/modules/7.2.15-exynos7870/build'

galaxy-a6-linux@builder:~/galaxy-a6-linux$ file build/hello-module/hello.ko
build/hello-module/hello.ko: ELF 64-bit LSB relocatable, ARM aarch64, version 1 (SYSV), BuildID[sha1]=be82e0e02236fa0c28fa2451589e81a289d52846, with debug_info, not stripped

galaxy-a6-linux@builder:~/galaxy-a6-linux$
```

This produces the `hello.ko` module for ARM64. Its `vermagic` field (`7.2.15-exynos7870 SMP preempt mod_unload aarch64`) holds the kernel version and the build options listed in it, so a kernel with the same values will accept such a module. The `modinfo -F vermagic build/hello-module/hello.ko` command reads it from the file.

### 4.6.2. Loading the Module on the Phone

This step needs a phone that already runs Galaxy A6 Linux, so you can only do it after flashing the system (part [6. Flashing the System to the Phone](../../06-flashing-the-system/01-preparing-device-for-flashing.md)). Come back to it later.

Copy the module to the phone (substitute your own username and the phone's IP address, shown by `ip -br a`) and load it on the phone over SSH:

```bash
scp build/hello-module/hello.ko your-username@your-phone-ip-address:/tmp/
```

```bash
uname -r
sudo insmod /tmp/hello.ko
lsmod | grep hello
sudo dmesg | tail -5
sudo rmmod hello
sudo dmesg | tail -3
```

Example, correct output (the `dmesg` timestamps on your system will differ):

```
[your-username@galaxy-a6 ~]$ uname -r
7.2.15-exynos7870

[your-username@galaxy-a6 ~]$ sudo insmod /tmp/hello.ko

[your-username@galaxy-a6 ~]$ lsmod | grep hello
hello                  12288  0

[your-username@galaxy-a6 ~]$ sudo dmesg | tail -5
[   38.342593] NET: Registered PF_ALG protocol family
[ 5445.688945] hello: loading out-of-tree module taints kernel.
[ 5445.692421] hello from an out-of-tree module
[ 5445.938672] bye
[ 5749.572934] hello from an out-of-tree module

[your-username@galaxy-a6 ~]$ sudo rmmod hello

[your-username@galaxy-a6 ~]$ sudo dmesg | tail -3
[ 5445.938672] bye
[ 5749.572934] hello from an out-of-tree module
[ 5770.520034] bye

[your-username@galaxy-a6 ~]$
```

What this output means:

- `uname -r` returns `7.2.15-exynos7870`, the version the module was built for (its `vermagic`).
- `insmod` printed nothing: the module loaded successfully. `lsmod` shows it as `hello` (size 12288 B, 0 users).
- In `dmesg` there are messages from the `hello_init()` function (`hello from an out-of-tree module`) and, after `rmmod`, from `hello_exit()` (`bye`). The first `dmesg` command prints the last 5 lines, and the second the last 3, so two lines appear in both outputs.
- The `loading out-of-tree module taints kernel` line is a **normal warning** for any module from outside the kernel source tree, not an error. It means the kernel is from this point marked as "tainted" (until reboot), which is information for anyone analyzing crashes.

An `Invalid module format` error on `insmod` means the module was built for a different kernel version than the one running on the phone.

> ⚠️ **WARNING!** The kernel configuration has GCC plugins enabled (`CONFIG_GCC_PLUGINS=y`), and a comment in the headers script notes that the plugins won't work on the installed system. This doesn't matter for ordinary modules, but it might work against modules that require them.

> 💡 **Important!** Building kernel modules **on the phone itself** also works and has been tested. It needs a compiler, `make`, `base-devel` and other tools there, which take up some space in the rootfs. Cross-compiling on the computer is still the recommended way, because larger modules take much longer to build on the phone than on the computer.

---

**The `galaxy-a6` kernel package is built and sits in `out/pacman/`. In the next chapter we'll check its contents.**
