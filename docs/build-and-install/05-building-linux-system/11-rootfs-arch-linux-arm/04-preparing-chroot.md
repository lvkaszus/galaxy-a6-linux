# 4. Preparing the chroot

## 4.1. Introduction

A plain `chroot` only changes what a process sees as its filesystem root - by itself it doesn't set up any pseudo-filesystems or networking. However, `pacman` and packages' post-install scripts in the next chapter need, among other things, `/proc` (some software checks the number of CPUs or available memory through it), `/sys`, and working DNS resolution (downloading package databases and the packages themselves from the network). This chapter prepares all of this, before we actually enter the chroot in the last section.

> 💡 **Important!**
>
> The binaries inside `ROOTFS_ROOT_DIR` are native ARM64 binaries - it's `qemu-user-static` together with `binfmt_misc`, configured in chapter [2. ARM64 Emulation on the Build Host](../01-build-environment-setup/02-arm64-emulation-on-build-host.md) of the build environment setup part, that makes running them on an x86-64 host possible - `chroot` alone would accomplish nothing here without this mechanism. You don't need to configure anything extra in this chapter for this, as long as the verification in section 2.4 of that chapter was positive - it's just worth making sure the `F` flag is present in the output of `cat /proc/sys/fs/binfmt_misc/qemu-aarch64` (see section 4.5 of this chapter, where we come back to this topic).

We continue, being in the project's root directory, with the `ROOTFS_BUILD_DIR` and `ROOTFS_ROOT_DIR` variables from the previous chapters still set.

> ⚠️ **WARNING! We perform this entire chapter as actual root!**
>
> You stay in the same root session that you opened with `su -` (or `sudo -i`) in section 3.2 of the previous chapter, to unpack the base image - you don't leave it and go back to your regular user. Mounting `/proc`, `/sys`, `/dev`, and `/dev/pts` (section 4.2) requires root privileges just like unpacking in the previous chapter - for the same reasons (some operations related to `mount` and device nodes don't work correctly when the command is simply prefixed with `sudo`, see the warning in section 3.2). If you closed that session in the meantime, open a new one (`su -`) and re-set the `ROOTFS_BUILD_DIR` and `ROOTFS_ROOT_DIR` variables before continuing.

---

## 4.2. Mounting the Pseudo-Filesystems

We mount `/proc`, `/sys`, and `/dev` from the host (bind mount - we expose the host's existing devices inside the chroot, rather than creating them anew), and then `/dev/pts` as a separate, new mount point (needed for pseudoterminals to work, e.g. in `bash` or `gpg`):

```bash
mount -t proc /proc "$ROOTFS_ROOT_DIR/proc"
mount --rbind /sys "$ROOTFS_ROOT_DIR/sys"
mount --rbind /dev "$ROOTFS_ROOT_DIR/dev"
mount -t devpts devpts "$ROOTFS_ROOT_DIR/dev/pts"
```

> ⚠️ **WARNING! Remember these four mount points exactly!**
>
> You'll need them again, in reverse order, when safely leaving and unmounting the chroot (see chapter [9. Leaving and Safely Unmounting the chroot](09-leaving-and-safely-unmounting-chroot.md)) - a mistake when unmounting (e.g. confusing the host's `/dev` with `$ROOTFS_ROOT_DIR/dev`) could wipe out the host's `/dev` contents. This chapter is only about entering the chroot - we describe the exact, safe exit process separately, in chapter 9, once the whole system configuration is finished.

> ⚠️ **WARNING! These mounts live at the kernel level, not in your terminal session!**
>
> Simply closing the terminal or leaving the `chroot` (e.g. `exit` in one of the following chapters) **does not unmount them** - they stay active, even if you come back to work only the next day in a new terminal window. The only thing that actually removes them is an explicit `umount` (chapter 9) or rebooting the whole machine - and you'll probably do the latter anyway between sessions (shutting the computer down). So never guess what state you'll find them in - before entering the chroot again in any following chapter, always check first whether they're already mounted:
>
> ```bash
> for d in dev proc sys dev/pts; do findmnt "$ROOTFS_ROOT_DIR/$d"; done
> ```
>
> If `dev`, `proc`, and `sys` each show up exactly once, and `dev/pts` shows up exactly **twice** (this is the correct state - `--rbind /dev` automatically pulls in the host's real `/dev/pts` too, alongside our own fresh `mount -t devpts` - see the note about `--rbind` below), just skip the `mount` command from this section - perform sections 4.3 (copying `resolv.conf`), 4.4 (copying the project packages), and 4.5 (verifying ARM64 binaries) normally, before moving on to `chroot "$ROOTFS_ROOT_DIR" /bin/bash` in section 4.6. Running the same `mount` commands again **won't return an error** - `mount` lets you stack another layer onto the same spot without a warning - it will just silently stack a duplicate mount, which complicates safely unmounting later in chapter 9. Only once the `findmnt` above returns nothing (e.g. after rebooting the machine), run the `mount` below again from scratch.

> 💡 **Important! Why `--rbind` for `/sys` and `/dev`, and not plain `--bind`?**
>
> `--rbind` (recursive bind mount) also carries into the chroot the mount points nested inside the host's `/sys` and `/dev` (e.g. `/sys/fs/cgroup`, or the host's real `/dev/pts`) - plain `--bind` would only carry over the root of these directories, without their nested contents. `/proc` doesn't need this treatment - we mount it as a completely new, own `proc` filesystem (`-t proc`), not as a bind mount from the host.

> ⚠️ **WARNING!** This is exactly the mechanism that makes `dev/pts` correctly show up **twice**, not once, in the `findmnt` from the previous warning - `--rbind /dev` pulls in the host's real `/dev/pts` as one entry, and `mount -t devpts devpts "$ROOTFS_ROOT_DIR/dev/pts"` adds a second, fresh one on top of it. This isn't a duplicated, erroneous mount - it's two different, legitimate mount points at the same path.

---

## 4.3. Copying `resolv.conf`

DNS resolution inside the chroot relies on the `/etc/resolv.conf` file. The ALARM base image has, at this location, **a symbolic link to `/run/systemd/resolve/resolv.conf`** (standard for systems with `systemd-resolved`) - but in a freshly unpacked rootfs, the `/run` directory is empty (`systemd-resolved` has never started in it), so this link is dead at this point.

> ⚠️ **WARNING!** A plain `cp -L /etc/resolv.conf "$ROOTFS_ROOT_DIR/etc/resolv.conf"` **will fail** with `cp: not writing through dangling symlink '[...]'` - `cp` deliberately refuses to write through a dead symlink, to avoid accidentally creating files in an unexpected place. So we first remove the link itself, and then copy a plain file from the host in its place:

```bash
rm -f "$ROOTFS_ROOT_DIR/etc/resolv.conf"
cp -L /etc/resolv.conf "$ROOTFS_ROOT_DIR/etc/resolv.conf"
```

> 💡 The `-L` flag with `cp` matters here regardless of the problem above - if `/etc/resolv.conf` on your **host** is also a symbolic link (the same, typical case with `systemd-resolved`), it ensures we copy the real, current contents of the target file, rather than the link itself, which would be equally useless inside the chroot.

---

## 4.4. Copying the Project Packages

From the previous parts, you have in `out/pacman/` the full set of **eleven** project packages, one version of each (chapter [10. System Packages](../10-system-packages/05-verifying-all-packages.md), chapter 5 checks this set): the kernel, the Stage 1 and boot image tools, firmware, system services, and the `base` and `audio` meta-packages. We copy them into `/tmp` in the rootfs, so that after entering the chroot we can install them with a single `pacman -U` command (section 5.5):

```bash
cp out/pacman/*.pkg.tar.zst "$ROOTFS_ROOT_DIR/tmp/"
```

> 💡 **Important!** The `patch-wifi-mac`, `set-bt-address`, and `stage1-cleanup` services are enabled by the `galaxy-a6-system` package itself during its installation in section 5.5.

---

## 4.5. Verifying ARM64 Binaries Work in the chroot

Before fully entering the chroot (section 4.6), a short, one-off test that running native ARM64 binaries actually works correctly on your host:

```bash
chroot "$ROOTFS_ROOT_DIR" /usr/bin/uname -m
```

Example, correct output of the above command:

```
[root@builder galaxy-a6-linux]# chroot "$ROOTFS_ROOT_DIR" /usr/bin/uname -m
aarch64

[root@builder galaxy-a6-linux]#
```

> ⚠️ **WARNING!** If you get an error like `exec format error` or `No such file or directory` (even though the `/usr/bin/uname` file physically exists inside `$ROOTFS_ROOT_DIR`), `binfmt_misc` isn't registered correctly - go back to section 2.4 of chapter [2. ARM64 Emulation on the Build Host](../01-build-environment-setup/02-arm64-emulation-on-build-host.md) and check the output of `cat /proc/sys/fs/binfmt_misc/qemu-aarch64` again.
>
> Only the **presence of the letter `F`** in the `flags:` field matters here - its exact combination with other flags (`P`, `O`, `C`) doesn't matter and differs between systems/versions of `qemu-user-static` (e.g. `PF` or `POCF` are equally fine, both contain `F`). If instead you see flags **without the letter `F`** (e.g. just `POC`), the `qemu-aarch64-static` interpreter is reopened on every launch of an ARM64 binary, from the perspective of the current mount namespace - meaning it has to physically exist at the same path **inside** the chroot, not just on the host. In that case, copy it there manually before repeating this test:
>
> ```bash
> mkdir -p "$ROOTFS_ROOT_DIR/usr/bin"
> cp /usr/bin/qemu-aarch64-static "$ROOTFS_ROOT_DIR/usr/bin/qemu-aarch64-static"
> ```

**If the above command returned `aarch64` without any error, ARM64 binaries work correctly in the chroot, and you can move on to actually entering it.**

---

## 4.6. Entering the chroot

```bash
chroot "$ROOTFS_ROOT_DIR" /bin/bash
```

From this point, you're inside a fresh Arch Linux ARM system - we perform all the following chapters of this part, up to and including chapter [9. Leaving and Safely Unmounting the chroot](09-leaving-and-safely-unmounting-chroot.md), in exactly this session:

```
[root@builder galaxy-a6-linux]# chroot "$ROOTFS_ROOT_DIR" /bin/bash
[root@builder /]#
```

> ⚠️ **WARNING! Your prompt will barely change - that doesn't mean `chroot` failed!**
>
> Unlike, say, an SSH login to another device, after entering the chroot the prompt looks **almost identical** to before - only the path changes (now `/`, the chroot's root, instead of the project directory), and the hostname in the prompt (`[root@<here>`) stays your build machine's hostname, not "Arch Linux ARM" or the target device's name. This is fully expected - `chroot` only changes the process's view of the filesystem root, not the UTS namespace (the kernel's hostname), which we don't explicitly isolate (`unshare -u` or similar). The only reliable confirmation that you're actually in the chroot, and not on the host, is the content of `/etc/os-release`:
>
> ```bash
> cat /etc/os-release
> ```
>
> Example, correct output of the above command:
>
> ```
> [root@builder /]# cat /etc/os-release
> NAME="Arch Linux ARM"
> PRETTY_NAME="Arch Linux ARM"
> ID=archarm
> ID_LIKE=arch
> BUILD_ID=rolling
> ANSI_COLOR="38;2;23;147;209"
> HOME_URL="https://archlinuxarm.org/"
> DOCUMENTATION_URL="https://archlinuxarm.org/wiki"
> SUPPORT_URL="https://archlinuxarm.org/forum"
> BUG_REPORT_URL="https://github.com/archlinuxarm/PKGBUILDs/issues"
> LOGO=archlinux-logo
>
> [root@builder /]#
> ```
>
> We'll set the target device's actual hostname deliberately, from inside, in chapter [6. System Configuration in the chroot](06-system-configuration-in-chroot.md) - this has no effect on the current prompt (see the explanation above), only on the rootfs's own `/etc/hostname` file.

**From here on, you're in a fully functional Arch Linux ARM environment, ready for updating the system and installing packages.**
