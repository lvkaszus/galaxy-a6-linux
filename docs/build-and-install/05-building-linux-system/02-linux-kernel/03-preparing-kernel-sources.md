# 3. Preparing the Linux Kernel Sources

## 3.1. Entering the Kernel Source Directory

After fetching the Linux kernel sources as described on the previous documentation page, we move on to preparing them - that is, entering the source directory, setting the environment variables controlling the cross-compilation process, and cleaning the source tree before the actual configuration.

Regardless of which source-fetching option you chose on the previous page, the cloned kernel sources are located in the `external/kernel` directory. We move into it with the command:

```bash
cd external/kernel
```

From this point on, every subsequent command in this and the following documentation chapters is run from inside this directory.

---

## 3.2. Setting the Environment Variables

The kernel configuration and compilation process is controlled by several key environment variables. They are defined in `env.sh` in the project's root directory. Load them once, at the start of the terminal session, so you don't have to repeat them with every subsequent `make` command (the path is relative to `external/kernel`, where we are now):

```bash
source ../../env.sh
```

> 💡 **Important!**
>
> The variables below can be set in two ways:
> - **`export`** - the variable is set for the whole current terminal session, and applies to every subsequent `make` command until you close the terminal,
> - **As a prefix before the command** (e.g. `ARCH=arm64 make ...`) - the variable only applies to that one specific command.
>
> In this documentation we use `export` (that is what `env.sh` does), because we'll be using the same variables repeatedly over the following steps - this avoids mistakes caused by forgetting to set a variable for one of the commands.

Here is what each of the variables does.

**`ARCH`** - Specifies the target processor architecture the kernel is built for. The Samsung Galaxy A6 2018 device, based on the Samsung Exynos 7870 processor, runs on the ARM64 (aarch64) architecture, so `env.sh` sets it to `arm64`.

**`CROSS_COMPILE`** - The prefix of the cross-toolchain tool names, which we installed in chapter [1. Dependencies for Building the Linux Kernel](01-kernel-build-dependencies.md). The kernel build system will append this prefix to the names of individual tools (e.g. `gcc`, `ld`, `objcopy`), ultimately invoking `aarch64-linux-gnu-gcc`, `aarch64-linux-gnu-ld`, etc. instead of their native counterparts for the build platform. `env.sh` sets it to `aarch64-linux-gnu-`.

> ⚠️ **WARNING!** Pay attention to the `-` (hyphen) character at the very end of the `CROSS_COMPILE` variable's value! It is part of the prefix. If you ever change this value, don't drop it, or the kernel build system will fail to find the cross-toolchain tools correctly.

**`KBUILD_BUILD_USER`** and **`KBUILD_BUILD_HOST`** - Optional, but recommended variables that override the default "user" and "host" values visible later in the kernel information (`uname -a` and `/proc/version`) on the built system (by default the kernel build system would put your current username and the build machine's hostname here). `env.sh` sets them to `galaxy-a6-linux` and `builder`, and you can change them there if you prefer your own values.

**`LOCALVERSION`** - Optional variable preventing the automatic appending of a `-dirty` suffix to the kernel version number (visible later e.g. in `uname -a`). By default the kernel build system checks the state of the sources' git repository - if for any reason you change something in the `external/kernel` source tree without committing that change (e.g. while experimenting with your own configuration), it will be recognized as "dirty". Setting this variable to an empty string, which is what `env.sh` does, completely disables this mechanism, regardless of the repository's actual state.

After loading the variables, you can verify they're correct with the command:

```bash
echo "ARCH=$ARCH, CROSS_COMPILE=$CROSS_COMPILE, KBUILD_BUILD_USER=$KBUILD_BUILD_USER, KBUILD_BUILD_HOST=$KBUILD_BUILD_HOST, LOCALVERSION=$LOCALVERSION"
```

Example, correct output of the above command:

```
galaxy-a6-linux@builder:~/galaxy-a6-linux/external/kernel$ echo "ARCH=$ARCH, CROSS_COMPILE=$CROSS_COMPILE, KBUILD_BUILD_USER=$KBUILD_BUILD_USER, KBUILD_BUILD_HOST=$KBUILD_BUILD_HOST, LOCALVERSION=$LOCALVERSION"
ARCH=arm64, CROSS_COMPILE=aarch64-linux-gnu-, KBUILD_BUILD_USER=galaxy-a6-linux, KBUILD_BUILD_HOST=builder, LOCALVERSION=
galaxy-a6-linux@builder:~/galaxy-a6-linux/external/kernel$
```

> ⚠️ **WARNING!** Variables set via `export` apply only during the current terminal session. If you close the terminal or open a new terminal instance (e.g. a new tab), you'll need to load the environment variables again with `source ../../env.sh` (from `external/kernel`) - otherwise subsequent `make` commands may try to build the kernel for the host's native architecture (e.g. x86-64) instead of ARM64, which will end in errors or unexpected results.

---

## 3.3. Cleaning the Source Tree (`make mrproper`)

Before moving on to the actual kernel configuration, we run `make mrproper`, which cleans the source tree of all files generated during any earlier configuration or compilation attempts - including the `.config` file, any build artifacts, and temporary files.

```bash
make mrproper
```

> 💡 **Important!**
>
> Since the sources were just cloned and have never been configured or compiled before, running `make mrproper` may seem unnecessary - and in a sense, it indeed changes little here, since there's nothing to clean. It is, however, good practice worth making a habit of every time you start working on the kernel, regardless of the state of the sources:
> - it guarantees a fully clean, repeatable starting point, regardless of whether the sources have been modified in any way,
> - it protects against a situation where the kernel build system "complains" (reports errors or warnings) while trying to configure or compile the kernel based on outdated artifacts left over from earlier, unrelated build attempts,
> - it's especially important if, in the future, you'll be repeating the build process multiple times (e.g. after changing the kernel version, applying new patches), since it eliminates the risk of carrying outdated state between successive attempts.

---

## 3.4. Preparing the Build Directory (Out-of-Tree Mode)

We compile the kernel in **out-of-tree** mode - all files generated during configuration and compilation (`.config`, `.o` files, `vmlinux`, `Image`, modules) go into a separate build directory, instead of directly into the `external/kernel` source directory. The kernel submodule remains completely untouched - `exynos7870_defconfig` and `exynos7870-a6lte.dts` are already part of its source tree, nothing needs to be added to it.

We create the target build directory:

```bash
mkdir -p ../../build/kernel
```

The `build/kernel` directory stays empty for now - it will only fill up in chapter 4, where every `make` command will include the `O=../../build/kernel` flag, telling Kbuild where to put all the generated files.

---

**After completing the steps above, the kernel sources are fully cleaned and ready for the configuration and compilation stage.**
