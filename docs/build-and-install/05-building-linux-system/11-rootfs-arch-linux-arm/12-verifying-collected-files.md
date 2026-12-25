# 12. Verifying the Collected Files

## 12.1. Introduction

The `out/images/rootfs.img` file, prepared in chapter [11. Preparing the Output Files](11-preparing-output-files.md), is now a fully finished filesystem image. Before it moves on to the next stages (flashing onto the device), it's worth verifying it once more, as the final artifact this time - an error caught now costs a few minutes in the terminal; the same error caught only after flashing the phone costs much more time and nerves.

> 💡 **Important!**
>
> All the commands in sections 12.2-12.4 are **purely read-only** - `debugfs` without the `-w` flag opens the image read-only, modifying nothing. The full, optional mount in section 12.5 also uses `ro` mode.

---

## 12.2. Checking the File's Format and Size

```bash
file out/images/rootfs.img
ls -lh out/images/rootfs.img
```

Example, correct output of the above commands:

```
galaxy-a6-linux@builder:~/galaxy-a6-linux$ file out/images/rootfs.img
out/images/rootfs.img: Linux rev 1.0 ext4 filesystem data, UUID=ddf4e2b4-2da7-4062-a2be-d2619d671cd8, volume name "linux-rootfs" (extents) (64bit) (large files) (huge files)

galaxy-a6-linux@builder:~/galaxy-a6-linux$ ls -lh out/images/rootfs.img
-rw-r--r-- 1 galaxy-a6-linux galaxy-a6-linux 3.0G Dec  6 22:41 out/images/rootfs.img

galaxy-a6-linux@builder:~/galaxy-a6-linux$
```

---

## 12.3. Previewing the Image's Contents Without Mounting

`debugfs` from chapter [5. Dependencies for Building the e2fsprogs Toolset](../05-e2fsprogs-ext4-tools/01-e2fsprogs-build-dependencies.md) lets you browse an ext4 image's contents without any `mount`. It's another of the five binaries in `build/e2fsprogs-host/usr/lib/galaxy-a6/stage1/root/sbin/`, alongside the `mke2fs`/`e2fsck` already used in chapter 10 of this part - no new host dependency is needed, it works through the same `qemu-user-static`/`binfmt_misc` mechanism from chapter 1:

```bash
build/e2fsprogs-host/usr/lib/galaxy-a6/stage1/root/sbin/debugfs -R 'ls -l /' out/images/rootfs.img
build/e2fsprogs-host/usr/lib/galaxy-a6/stage1/root/sbin/debugfs -R 'ls -l /boot' out/images/rootfs.img
```

Example, correct (shortened) output of the above commands:

```
galaxy-a6-linux@builder:~/galaxy-a6-linux$ build/e2fsprogs-host/usr/lib/galaxy-a6/stage1/root/sbin/debugfs -R 'ls -l /' out/images/rootfs.img
debugfs 1.47.4 (6-Mar-2025)
      2   40755 (2)      0      0    4096  6-Dec-2026 22:39 .
      2   40755 (2)      0      0    4096  6-Dec-2026 22:39 ..
     11   40700 (2)      0      0   16384  6-Dec-2026 22:39 lost+found
     13  120777 (7)      0      0       7 19-Oct-2025 15:40 bin
     14   40755 (2)      0      0    4096  6-Dec-2026 22:37 boot
     19   40755 (2)      0      0    4096  5-Aug-2026 14:37 dev
     20   40755 (2)      0      0    4096  6-Dec-2026 22:36 etc
   1080   40755 (2)      0      0    4096  6-Dec-2026 22:35 home
   1085  120777 (7)      0      0       7 19-Oct-2025 15:40 lib
   1086   40755 (2)      0      0    4096 19-Oct-2025 15:40 mnt
   1087   40755 (2)      0      0    4096 19-Oct-2025 15:40 opt
   1088   40555 (2)      0      0    4096  5-Aug-2026 14:37 proc
   1089   40750 (2)      0      0    4096  6-Dec-2026 22:35 root
   1092   40755 (2)      0      0    4096  6-Dec-2026 22:24 run
   1123  120777 (7)      0      0       7 19-Oct-2025 15:40 sbin
   1124   40755 (2)      0      0    4096  5-Aug-2026 14:37 srv
   1127   40555 (2)      0      0    4096  5-Aug-2026 14:37 sys
   1128   41777 (2)      0      0    4096  6-Dec-2026 22:37 tmp
   1133   40755 (2)      0      0    4096  6-Dec-2026 22:36 usr
  44906   40755 (2)      0      0    4096  5-Aug-2026 14:37 var

galaxy-a6-linux@builder:~/galaxy-a6-linux$ build/e2fsprogs-host/usr/lib/galaxy-a6/stage1/root/sbin/debugfs -R 'ls -l /boot' out/images/rootfs.img
debugfs 1.47.4 (6-Mar-2025)
     14   40755 (2)      0      0    4096  6-Dec-2026 22:37 .
      2   40755 (2)      0      0    4096  6-Dec-2026 22:39 ..
     15  100644 (1)      0      0   25065472  6-Dec-2026 22:24 galaxy-a6-boot.img
     16  100600 (1)      0      0   19709439  6-Dec-2026 22:37 initramfs-galaxy-a6-fallback.img
     17  100600 (1)      0      0   19709439  6-Dec-2026 22:37 initramfs-galaxy-a6.img
     18  100644 (1)      0      0   22902792  6-Dec-2026 22:24 vmlinuz-galaxy-a6

galaxy-a6-linux@builder:~/galaxy-a6-linux$
```

`/boot` immediately confirms the presence of the four files from section 7.4: the boot image (`galaxy-a6-boot.img`, from which `boot.img` is made in section 11.6), both Stage 2 initramfs images, and the kernel (`vmlinuz-galaxy-a6`).

---

## 12.4. Verifying Critical Elements

### 12.4.1. Contents of `/etc/fstab`

```bash
build/e2fsprogs-host/usr/lib/galaxy-a6/stage1/root/sbin/debugfs -R 'cat /etc/fstab' out/images/rootfs.img
```

Example, correct output:

```
galaxy-a6-linux@builder:~/galaxy-a6-linux$ build/e2fsprogs-host/usr/lib/galaxy-a6/stage1/root/sbin/debugfs -R 'cat /etc/fstab' out/images/rootfs.img
debugfs 1.47.4 (6-Mar-2025)
# Static information about the filesystems.
# See fstab(5) for details.

# <file system> <dir> <type> <options> <dump> <pass>
LABEL=linux-rootfs / ext4 rw,relatime,x-systemd.growfs 0 1

galaxy-a6-linux@builder:~/galaxy-a6-linux$
```

The entry must contain `x-systemd.growfs` (section 6.8) and a label matching `$ROOTFS_LABEL`.

### 12.4.2. Absence of the `alarm` User

```bash
build/e2fsprogs-host/usr/lib/galaxy-a6/stage1/root/sbin/debugfs -R 'cat /etc/passwd' out/images/rootfs.img | grep alarm
```

Example, correct output - no result at all from `grep` (only the `debugfs` header):

```
galaxy-a6-linux@builder:~/galaxy-a6-linux$ build/e2fsprogs-host/usr/lib/galaxy-a6/stage1/root/sbin/debugfs -R 'cat /etc/passwd' out/images/rootfs.img | grep alarm
debugfs 1.47.4 (6-Mar-2025)

galaxy-a6-linux@builder:~/galaxy-a6-linux$
```

Confirms the removal of the `alarm` account from section 8.4.

### 12.4.3. Absence of `DisableSandbox` in `pacman.conf`

```bash
build/e2fsprogs-host/usr/lib/galaxy-a6/stage1/root/sbin/debugfs -R 'cat /etc/pacman.conf' out/images/rootfs.img | grep -n "DisableSandbox\|CheckSpace"
```

Example, correct output:

```
galaxy-a6-linux@builder:~/galaxy-a6-linux$ build/e2fsprogs-host/usr/lib/galaxy-a6/stage1/root/sbin/debugfs -R 'cat /etc/pacman.conf' out/images/rootfs.img | grep -n "DisableSandbox\|CheckSpace"
debugfs 1.47.4 (6-Mar-2025)
35:CheckSpace
39:#DisableSandboxFilesystem
40:#DisableSandboxSyscalls

galaxy-a6-linux@builder:~/galaxy-a6-linux$
```

`CheckSpace` uncommented, with no standalone `DisableSandbox` line - `#DisableSandboxFilesystem`/`#DisableSandboxSyscalls` are unrelated, always-commented-out lines of `pacman.conf` (see section 8.2).

### 12.4.4. Empty `pacman` Cache

```bash
build/e2fsprogs-host/usr/lib/galaxy-a6/stage1/root/sbin/debugfs -R 'ls -l /var/cache/pacman/pkg' out/images/rootfs.img
```

Example, correct output - only `.` and `..`:

```
galaxy-a6-linux@builder:~/galaxy-a6-linux$ build/e2fsprogs-host/usr/lib/galaxy-a6/stage1/root/sbin/debugfs -R 'ls -l /var/cache/pacman/pkg' out/images/rootfs.img
debugfs 1.47.4 (6-Mar-2025)
  44911   40755 (2)      0      0    4096  6-Dec-2026 22:35 .
  44910   40755 (2)      0      0    4096  5-Aug-2026 14:37 ..

galaxy-a6-linux@builder:~/galaxy-a6-linux$
```

### 12.4.5. Empty `.bash_history`

```bash
build/e2fsprogs-host/usr/lib/galaxy-a6/stage1/root/sbin/debugfs -R 'cat /root/.bash_history' out/images/rootfs.img
```

Example, correct output - nothing but the `debugfs` header:

```
galaxy-a6-linux@builder:~/galaxy-a6-linux$ build/e2fsprogs-host/usr/lib/galaxy-a6/stage1/root/sbin/debugfs -R 'cat /root/.bash_history' out/images/rootfs.img
debugfs 1.47.4 (6-Mar-2025)

galaxy-a6-linux@builder:~/galaxy-a6-linux$
```

Confirms that the command history was cleared in section 8.5. If any commands show up here, check whether you typed `unset HISTFILE` before `exit` in chapter 9.

> ⚠️ **WARNING!** If any of the above points turns out different from what's described - it means `rootfs.img` was built from the state of `$ROOTFS_ROOT_DIR` **before** the corresponding step in chapter 6, 7, or 8 of this part, or that something overwrote this directory afterward. Go back to the appropriate chapter, fix the state in `$ROOTFS_ROOT_DIR`, and repeat building the image from chapter 10 of this part.

---

## 12.5. [OPTIONAL] Full Mount Test in an Isolated Directory

If you want to inspect the image even more thoroughly than `debugfs` allows (e.g. for more convenient browsing of many files at once), you can temporarily mount it read-only. `mount` requires root - unlike the rest of this chapter, a plain `sudo` is enough here, without going back to the full root session left in section 11.2 of the previous chapter:

```bash
mkdir -p /tmp/rootfs-verify
sudo mount -o loop,ro out/images/rootfs.img /tmp/rootfs-verify
ls -lh /tmp/rootfs-verify/
```

Example, correct output:

```
galaxy-a6-linux@builder:~/galaxy-a6-linux$ mkdir -p /tmp/rootfs-verify
galaxy-a6-linux@builder:~/galaxy-a6-linux$ sudo mount -o loop,ro out/images/rootfs.img /tmp/rootfs-verify
galaxy-a6-linux@builder:~/galaxy-a6-linux$ ls -lh /tmp/rootfs-verify/
total 72K
lrwxrwxrwx  1 root root    7 Oct 19  2025 bin -> usr/bin
drwxr-xr-x  2 root root 4.0K Dec  6 22:37 boot
drwxr-xr-x  2 root root 4.0K Aug  5 14:37 dev
drwxr-xr-x 57 root root 4.0K Dec  6 22:36 etc
drwxr-xr-x  3 root root 4.0K Dec  6 22:35 home
lrwxrwxrwx  1 root root    7 Oct 19  2025 lib -> usr/lib
drwx------  2 root root  16K Dec  6 22:39 lost+found
drwxr-xr-x  2 root root 4.0K Oct 19  2025 mnt
drwxr-xr-x  2 root root 4.0K Oct 19  2025 opt
dr-xr-xr-x  2 root root 4.0K Aug  5 14:37 proc
drwxr-x---  3 root root 4.0K Dec  6 22:35 root
drwxr-xr-x 14 root root 4.0K Dec  6 22:24 run
lrwxrwxrwx  1 root root    7 Oct 19  2025 sbin -> usr/bin
drwxr-xr-x  4 root root 4.0K Aug  5 14:37 srv
dr-xr-xr-x  2 root root 4.0K Aug  5 14:37 sys
drwxrwxrwt  6 root root 4.0K Dec  6 22:37 tmp
drwxr-xr-x  8 root root 4.0K Dec  6 22:36 usr
drwxr-xr-x 12 root root 4.0K Aug  5 14:37 var

galaxy-a6-linux@builder:~/galaxy-a6-linux$
```

An example of something more convenient to check with a real `mount` than with individual `debugfs` commands - the targets of the symlinks of the enabled `systemd` services (the project's own ones enabled by the package in section 5.5, the standard ones in 6.9) are visible here right away, without reading each one separately:

```bash
ls -la /tmp/rootfs-verify/etc/systemd/system/multi-user.target.wants/
```

Example output:

```
galaxy-a6-linux@builder:~/galaxy-a6-linux$ ls -la /tmp/rootfs-verify/etc/systemd/system/multi-user.target.wants/
total 8.0K
drwxr-xr-x 2 root root 4.0K Dec  6 22:32 .
drwxr-xr-x 8 root root 4.0K Dec  6 22:32 ..
lrwxrwxrwx 1 root root   46 Dec  6 22:32 NetworkManager.service -> /usr/lib/systemd/system/NetworkManager.service
lrwxrwxrwx 1 root root   46 Dec  6 22:24 patch-wifi-mac.service -> /usr/lib/systemd/system/patch-wifi-mac.service
lrwxrwxrwx 1 root root   40 Aug  5 14:37 remote-fs.target -> /usr/lib/systemd/system/remote-fs.target
lrwxrwxrwx 1 root root   46 Dec  6 22:24 set-bt-address.service -> /usr/lib/systemd/system/set-bt-address.service
lrwxrwxrwx 1 root root   36 Aug  5 14:38 sshd.service -> /usr/lib/systemd/system/sshd.service
lrwxrwxrwx 1 root root   46 Dec  6 22:24 stage1-cleanup.service -> /usr/lib/systemd/system/stage1-cleanup.service
lrwxrwxrwx 1 root root   48 Aug  5 14:38 systemd-networkd.service -> /usr/lib/systemd/system/systemd-networkd.service

galaxy-a6-linux@builder:~/galaxy-a6-linux$
```

When you're done inspecting, clean up:

```bash
sudo umount /tmp/rootfs-verify
rmdir /tmp/rootfs-verify
```

> ⚠️ **WARNING!** The `ro` flag is critical here - without it, an accidental change to anything in this directory would also change the final `out/images/rootfs.img` file, not some temporary copy.

**If all the above steps turned out as described - `out/images/rootfs.img` is a fully verified, ready filesystem image. The Arch Linux ARM rootfs build stage is thereby complete.**
