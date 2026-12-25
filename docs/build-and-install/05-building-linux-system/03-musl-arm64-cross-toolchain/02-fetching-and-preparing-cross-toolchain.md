# 2. Fetching and Preparing the musl Cross-Toolchain

## 2.1. Introduction

**musl.cc** is a project providing ready-made, precompiled musl-based cross-toolchains for a very wide range of target architectures (ARM, MIPS, PowerPC, RISC-V, and many others). Unlike the glibc cross-toolchain (`aarch64-linux-gnu-`) used for the kernel build, which we installed directly from the distribution's repositories through the package manager, **Linux distributions generally don't package musl cross-toolchains** - so we fetch a ready-made archive directly from the project's website.

> 💡 **Important!**
>
> The fetched cross-toolchain is fully self-contained (it is itself built statically) - it requires no additional system libraries on the build machine, no matter how old or unusual your distribution might be. You just need to unpack it and start using it.

---

## 2.2. Fetching the Cross-Toolchain Archive

From the project's root directory, we create a dedicated directory for cross-toolchains and fetch the archive for the `aarch64` target architecture:

```bash
mkdir -p toolchains
cd toolchains

wget https://musl.cc/aarch64-linux-musl-cross.tgz
```

> 💡 **Important!**
>
> We place the cross-toolchain in a separate `toolchains/` directory at the project's root level (rather than, say, inside the `build/` directory), because - unlike the kernel sources or other components compiled from scratch - it will be used repeatedly by several independent parts of this project (BusyBox and e2fsprogs, described in later documentation parts). Keeping it outside the individual components' working directories prevents it from being accidentally deleted while cleaning (`make clean`/`make mrproper`) those components.

---

## 2.3. [OPTIONAL, RECOMMENDED] Verifying the Archive's Checksum

The musl.cc project provides a file with checksums of all published archives, allowing you to verify the integrity of the fetched file:

```bash
wget https://musl.cc/SHA512SUMS

sha512sum --ignore-missing -c SHA512SUMS
```

Example, correct output of the above command:

```
galaxy-a6-linux@builder:~/galaxy-a6-linux/toolchains$ sha512sum --ignore-missing -c SHA512SUMS
aarch64-linux-musl-cross.tgz: OK

galaxy-a6-linux@builder:~/galaxy-a6-linux/toolchains$
```

> 💡 **Important!**
>
> The `--ignore-missing` flag makes `sha512sum` verify only the files actually present in the current directory (that is, the fetched `aarch64-linux-musl-cross.tgz` file itself), ignoring the entries for the other, not-fetched archives for other architectures listed in the same `SHA512SUMS` file.

---

## 2.4. Unpacking the Archive

```bash
tar -xzf aarch64-linux-musl-cross.tgz
```

After unpacking, a new `aarch64-linux-musl-cross/` subdirectory will appear in `toolchains/`, containing among other things:

```
aarch64-linux-musl-cross/
├── bin/                        # Cross-toolchain executables (gcc, ld, objcopy, etc.)
├── aarch64-linux-musl/         # musl headers and libraries for the target architecture
├── lib/
└── libexec/
```

---

## 2.5. Cleaning Up After Unpacking

The `.tgz` archive itself and the `SHA512SUMS` file fetched in the previous, optional section are no longer needed once unpacking has succeeded - the whole cross-toolchain they contained is now in the `aarch64-linux-musl-cross/` directory. We can safely remove them:

```bash
rm -f aarch64-linux-musl-cross.tgz SHA512SUMS
```

---

## 2.6. Adding the Cross-Toolchain to the `PATH` Environment Variable

To be able to invoke the cross-toolchain's tools without giving the full path to the `bin/` directory every time, we add it to the `PATH` environment variable of the current terminal session. Still inside the `toolchains/` directory (from the previous sections), we use the `pwd` command so that, regardless of where on disk you cloned this project's repository, the command below always points to the correct, current location:

```bash
export PATH="$(pwd)/aarch64-linux-musl-cross/bin:$PATH"
```

> ⚠️ **WARNING!**
>
> The command above **must** be run from directly inside the `toolchains/` directory (created in section 2.2) - `$(pwd)` returns the path of the current working directory at the moment the command runs, not some previously remembered location. If you change your working directory before running this command, substitute `$(pwd)` with the full, manually typed path to the `toolchains/` directory in your copy of the project.
>
> Just like the variables described in chapter [3. Preparing the Linux Kernel Sources](../02-linux-kernel/03-preparing-kernel-sources.md), the `PATH` change above only applies during the current terminal session. If you close the terminal or open a new instance of it, you'll need to run the command above again - otherwise the system won't find the `aarch64-linux-musl-*` tools when you try to invoke them in later chapters of this documentation (BusyBox, e2fsprogs).
>
> If you want to avoid repeating this command in every new terminal session, you can add it permanently to your `~/.bashrc` file (or your shell's equivalent, e.g. `~/.zshrc`). **However, don't copy the command with `$(pwd)` above into it verbatim** - in a new terminal, `$(pwd)` would point to a completely different, current working directory at login time, not to the `toolchains/` directory. Instead, while still inside the `toolchains/` directory, first print its full, absolute path:
>
> ```bash
> pwd
> ```
>
> and then add a line to `~/.bashrc` with this already-resolved, fixed path (example):
>
> ```bash
> export PATH="/home/your-username/galaxy-a6-linux/toolchains/aarch64-linux-musl-cross/bin:$PATH"
> ```

---

## 2.7. Verifying the Cross-Toolchain Works Correctly

First we check whether the cross-compiler is correctly visible on the system:

```bash
aarch64-linux-musl-gcc --version
```

Example, correct output of the above command:

```
galaxy-a6-linux@builder:~/galaxy-a6-linux/toolchains$ aarch64-linux-musl-gcc --version
aarch64-linux-musl-gcc (GCC) 11.2.1 20211120
Copyright (C) 2021 Free Software Foundation, Inc.
This is free software; see the source for copying conditions.  There is NO
warranty; not even for MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.

galaxy-a6-linux@builder:~/galaxy-a6-linux/toolchains$
```

Simply printing the version only confirms that the cross-compiler runs - it doesn't yet confirm that it's able to correctly generate a **fully static** executable, which is the main reason we're reaching for musl instead of glibc in the first place (see section 1.1). Let's run a short practical test.

We create a minimal C source file:

```bash
cd /tmp

cat > hello.c << 'EOF'
#include <stdio.h>

int main(void) {
	printf("Hello from a statically-linked musl binary!\n");
	return 0;
}
EOF
```

We compile it with the cross-compiler, explicitly forcing static linking with the `-static` flag:

```bash
aarch64-linux-musl-gcc -static -o hello hello.c
```

We check the type of the resulting executable using the `file` tool:

```bash
file hello
```

Example, correct output of the above command:

```
galaxy-a6-linux@builder:~/tmp$ file hello
hello: ELF 64-bit LSB pie executable, ARM aarch64, version 1 (SYSV), static-pie linked, not stripped

galaxy-a6-linux@builder:~/tmp$
```

> 💡 **Important! Why `pie` / `static-pie` instead of a plain `statically linked`?**
>
> Newer versions of GCC compile executables as **PIE (Position Independent Executable)** by default - meaning they can be loaded at any address in memory (a mechanism supporting ASLR, making potential exploits harder) - this happens even with the `-static` flag explicitly given. The result is a hybrid `static-pie` file: fully static (zero dependency on shared libraries), while also carrying a minimal, self-contained relocation mechanism instead of being linked against a fixed address.
>
> Functionally this makes no difference for this project's purposes - the kernel will run such a file directly, exactly like a traditional static file, with no need for any external loader. This project deliberately **leaves PIE enabled** for files headed into the initramfs, treating it as an extra, practically free layer of hardening.
>
> If for some reason you wanted a traditional, "plain" static file without PIE, you can force it with the additional `-no-pie` flag (`aarch64-linux-musl-gcc -static -no-pie -o hello hello.c`) - this is, however, neither required nor recommended for this project.

You can additionally confirm the absence of dynamic dependencies with the `ldd` tool:

```bash
ldd hello
```

Example, correct output of the above command:

```
galaxy-a6-linux@builder:~/tmp$ ldd hello
	not a dynamic executable

galaxy-a6-linux@builder:~/tmp$
```

> 💡 **Important!**
>
> The key fragments of the output above are **`ARM aarch64`** (confirming the correct target architecture), **`static-pie linked`**, and `ldd`'s answer **`not a dynamic executable`** (both confirming the absence of any dependencies on shared `.so` libraries) - exactly what we expect from executables that will later end up in the initramfs image. If instead you saw the phrase `dynamically linked` in `file`'s output, and `ldd` printed a list of `.so` libraries, it would mean the `-static` flag was omitted during compilation.

Finally, we remove the temporary test files:

```bash
rm hello.c hello
```

**If the output of the `file` command confirmed the executable as static (`statically linked` or `static-pie linked`) for the `ARM aarch64` architecture, and `ldd` confirmed the absence of dynamic dependencies, the musl cross-toolchain is fully ready to use in the project's later build stages.**

> 💡 **What's next?**
>
> In later parts of this documentation (BusyBox, e2fsprogs) we'll be setting the `CC=aarch64-linux-musl-gcc` variable (instead of the `aarch64-linux-gnu-gcc` used for the kernel), along with the `-static` flag, so that both of these components get compiled as fully static executables, ready to be packed into the `initramfs.cpio.gz` image.

**The musl cross-toolchain is fetched, unpacked, and verified as fully functional. You can move on to the next stages of the project's build, which use this cross-toolchain for the static compilation of BusyBox and e2fsprogs.**
