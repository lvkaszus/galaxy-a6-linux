# 2. ARM64 Emulation on the Build Host

## 2.1. Introduction

The phone has an ARM64 processor, while your computer is most likely x86-64. Even so, in several places in this documentation we run files built for the phone on the computer: we verify compiled tools (BusyBox, e2fsprogs, the boot image tools), and in the part on the rootfs we enter a `chroot` with the Arch Linux ARM system and run `pacman` and the whole configuration inside it.

This is made possible by **`qemu-user`**: an emulator that runs individual ARM64 programs on an x86-64 processor, together with the Linux kernel's **`binfmt_misc`** mechanism, which automatically hands off to it every ARM64 file you try to run. Thanks to this, such a file behaves exactly like a native one, just slower.

> 💡 **Important!** If your build computer already has an ARM64 processor itself, you can skip this chapter.

---

## 2.2. Dependencies Overview

| Package / Dependency                | What is it for?                                                                                                                                                                                                                         |
| ------------------------------------| ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `qemu-user-static`                  | Provides the `qemu-aarch64-static` emulator. Thanks to it, ARM64 binaries (including `pacman`, `bash` and others from the Arch Linux ARM base image) run transparently, even though the host is x86-64.                           |
| `binfmt-support` / `systemd-binfmt` | The mechanism that registers the `qemu-aarch64-static` interpreter in `binfmt_misc`. On Debian and Ubuntu it is installed and activated automatically along with `qemu-user-static`; on other distributions it may require a separate step (see section 2.3). |

---

## 2.3. Installing the Dependencies

<details markdown="1" open>
<summary><strong>Debian</strong></summary>

```bash
sudo apt update

sudo apt install -y qemu-user-static binfmt-support
```

> 💡 On Debian and Ubuntu, the `qemu-user-static` package registers itself in `binfmt_misc` on installation (through `binfmt-support`) - nothing extra needs to be activated.

</details>

<details markdown="1">
<summary><strong>Ubuntu</strong></summary>

```bash
sudo apt update

sudo apt install -y qemu-user-static binfmt-support
```

</details>

<details markdown="1">
<summary><strong>Fedora</strong></summary>

```bash
sudo dnf install -y qemu-user-static
```

> 💡 On Fedora, `qemu-user-static` registers itself in `binfmt_misc` through `systemd-binfmt` automatically after the package is installed.

</details>

<details markdown="1">
<summary><strong>Arch Linux</strong></summary>

```bash
sudo pacman -Syu --needed qemu-user-static-binfmt
```

> ⚠️ **WARNING!** On Arch Linux, `qemu-user-static` alone **is not enough** - you also need the `qemu-user-static-binfmt` package, which actually registers the interpreter in `binfmt_misc` (see the verification in section 2.4). Without it, ARM64 binaries won't run at all. The command above installs both packages, because `qemu-user-static-binfmt` depends on `qemu-user-static`.

</details>

---

## 2.4. Verifying the Installed Tools

First, check whether the emulator is available:

```bash
qemu-aarch64-static --version
```

Next, the most important verification in this chapter: whether `binfmt_misc` actually registered the interpreter for ARM64 files:

```bash
cat /proc/sys/fs/binfmt_misc/qemu-aarch64
```

Example, correct output of the above command:

```
galaxy-a6-linux@builder:~/galaxy-a6-linux$ cat /proc/sys/fs/binfmt_misc/qemu-aarch64
enabled
interpreter /usr/bin/qemu-aarch64-static
flags: POCF
offset 0
magic 7f454c460201010000000000000000000200b7
mask ffffffffffffff00fffffffffffffffeffffff

galaxy-a6-linux@builder:~/galaxy-a6-linux$
```

> 💡 The exact combination of letters in the `flags:` field differs between systems and `qemu-user-static` versions - on your machine it might be just `PF`, not `POCF` as here. The only thing that matters is the presence of the letter `F`, which is needed inside the `chroot` (see chapter [4. Preparing the chroot](../11-rootfs-arch-linux-arm/04-preparing-chroot.md) in the part on the rootfs, section 4.5).

> ⚠️ **WARNING!** If the command above returns a `No such file or directory` error, the interpreter has not been registered. Check whether `binfmt-support` or `systemd-binfmt` (Debian, Ubuntu, Fedora) actually started (`systemctl status systemd-binfmt`), or whether you installed `qemu-user-static-binfmt`, and not just `qemu-user-static` (Arch Linux). Without this step, nothing built for ARM64 will run on your computer.

---

**If the interpreter is registered (`enabled`), your computer is able to run ARM64 files and you can move on to building the first packages.**
