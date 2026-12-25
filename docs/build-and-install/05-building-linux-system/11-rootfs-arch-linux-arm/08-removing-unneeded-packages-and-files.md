# 8. Removing Unneeded Packages and Files

## 8.1. Introduction

Up to this point, the rootfs contains several things that were only needed during the build in the chroot, or that were left there by the ALARM base image and shouldn't end up on the target device. In this chapter:

- we restore `/etc/pacman.conf` to a state without the workarounds introduced in chapter [5. Updating the System and Installing Packages in the chroot](05-updating-system-and-installing-packages-in-chroot.md)
- we clean up the package cache, logs, and command history
- we remove the default `alarm` user from the base image
- we check the state of `/etc/machine-id` and the SSH host keys
- we remove inactive `gpg-agent` sockets left over from initializing `pacman`'s keyring
- we remove firmware this phone doesn't need (about 990 MiB)

You perform all the following commands inside the chroot, just like in the previous chapters.

---

## 8.2. Restoring the Settings in `/etc/pacman.conf`

In chapter 5 of this part, we added two workarounds to `/etc/pacman.conf`, needed only for building in the chroot on the host - `DisableSandbox` (disabling the Landlock sandbox, which the host kernel didn't support in this context) and a commented-out `CheckSpace` (the free-space check, which doesn't work correctly for `ROOTFS_ROOT_DIR` as a subdirectory rather than a separate mount point). We revert both of these now, before the image ends up on the target device, where neither of these problems exists:

```bash
sed -i '/^DisableSandbox$/d' /etc/pacman.conf
sed -i 's/^#CheckSpace$/CheckSpace/' /etc/pacman.conf
```

Verify the result:

```bash
grep -n "DisableSandbox\|CheckSpace" /etc/pacman.conf
```

You should see `CheckSpace` uncommented and no standalone `DisableSandbox`:

```
35:CheckSpace
39:#DisableSandboxFilesystem
40:#DisableSandboxSyscalls
```

`#DisableSandboxFilesystem` and `#DisableSandboxSyscalls` are the default, always-commented-out lines in `pacman.conf`, unrelated to those workarounds - we didn't add them and there's no need to touch them. `DisableSandbox` (without either of these two suffixes, exactly the line we added in chapter 5 of this part) should be completely gone from the file, and `CheckSpace` should be back to its uncommented state - just as it is by default in an untouched `pacman.conf` from the ALARM base image.

---

## 8.3. Clearing the Package Cache

`pacman` keeps every downloaded package (including its `.sig` signature) in `/var/cache/pacman/pkg/`, even after it's installed - this allows reverting to an older package version without re-downloading it, but it has no value on the target device and just takes up space on the USERDATA partition:

```bash
pacman -Scc
```

Example, correct output:

```
[root@builder /]# pacman -Scc

Cache directory: /var/cache/pacman/pkg/
:: Do you want to remove ALL files from cache? [y/N] y
removing all files from cache...

Database directory: /var/lib/pacman/
:: Do you want to remove unused repositories? [Y/n] y
removing unused sync repositories...

[root@builder /]#
```

`pacman` will ask for confirmation twice (first for the cache of current versions, then for the cache of outdated ones) - confirm both with `y`.

Verify that the directory is empty:

```bash
ls -la /var/cache/pacman/pkg/
du -sh /var/cache/pacman/pkg/
```

Example, correct output:

```
[root@builder /]# ls -la /var/cache/pacman/pkg/
total 40
drwxr-xr-x 2 root root 32768 Dec  6 22:35 .
drwxr-xr-x 3 root root  4096 Aug  5 14:37 ..

[root@builder /]# du -sh /var/cache/pacman/pkg/
36K	/var/cache/pacman/pkg/

[root@builder /]#
```

---

## 8.4. Removing the `alarm` User

The ALARM base image has a built-in `alarm` account (UID/GID 1000), belonging to the `wheel` group. `/etc/sudoers.d/10-wheel` gives this group full `sudo` access (`%wheel ALL=(ALL:ALL) ALL`) - meaning `alarm` has full root access via `sudo`.

> ⚠️ **WARNING!** According to the official Arch Linux ARM installation instructions ([archlinuxarm.org/platforms/armv8/generic](https://archlinuxarm.org/platforms/armv8/generic)), the default password for the `alarm` account is the publicly known `alarm`. Leaving this account on a device where you've configured your own user in section 6.7 is a real security hole - anyone who knows this (publicly available) login/password pair gets full root access via `sudo`.

Remove the account together with its home directory:

```bash
userdel -r alarm
```

> 💡 `userdel` may report `alarm mail spool (/var/spool/mail/alarm) not found` while doing this - this is just information that this account never had a local mailbox, not an error. The account and home directory are removed regardless.

Verify:

```bash
grep alarm /etc/passwd /etc/shadow /etc/group
ls -la /home/
```

Example, correct output (the username depends on the `ROOTFS_USERNAME` you set in chapter 6 of this part):

```
[root@builder /]# grep alarm /etc/passwd /etc/shadow /etc/group
[root@builder /]# ls -la /home/
total 12
drwxr-xr-x  3 root          root          4096 Dec  6 22:35 .
dr-xr-xr-x 16 root          root          4096 Dec  6 22:10 ..
drwx------  2 your-username your-username 4096 Dec  6 22:32 your-username

[root@builder /]#
```

All three `grep`s should return nothing, and `/home/alarm` should no longer exist.

---

## 8.5. Clearing Logs and Command History

```bash
rm -f /var/log/pacman.log
rm -rf /var/log/journal/*
unset HISTFILE
> /root/.bash_history
```

> ⚠️ **WARNING! Why is `unset HISTFILE` essential here?** `bash` only writes the current session's history to the file named by `$HISTFILE` **when the shell exits**, i.e. at `exit` in chapter 9 of this part, after the file has already been cleared. Without `unset HISTFILE`, every command from this session, **together with the values of the variables you typed in chapter 6 of this part** (e.g. the Wi-Fi password from `ROOTFS_WIFI_PSK`, if you did the optional step 6.13), would come back into `/root/.bash_history` in the finished image. After `unset HISTFILE`, the shell won't write history on exit, and `> /root/.bash_history` leaves an empty file. You verify this in section 12.4.

> 💡 `/var/log/lastlog`, `/var/log/wtmp`, `/var/log/btmp`, and `/var/log/audit/` are already empty from the ALARM base image - there's no need to clean them. Root's empty history (`> /root/.bash_history`, instead of `rm`) is left as a zero-size file, since that's what a fresh system looks like where root has never logged in.

---

## 8.6. Verifying `/etc/machine-id` and the SSH Host Keys

These two things don't require any action on your part - it's enough to verify them, to make sure the image is actually in a state where every device will generate its own unique values at first boot, rather than copying the same ones as your build.

```bash
cat /etc/machine-id
ls /etc/ssh/ssh_host_* 2>&1
```

Example, correct output:

```
[root@builder /]# cat /etc/machine-id
[root@builder /]# ls /etc/ssh/ssh_host_* 2>&1
ls: cannot access '/etc/ssh/ssh_host_*': No such file or directory

[root@builder /]#
```

The first command should print nothing (the file exists, but is empty) - `systemd` fills it in automatically at the first boot (`systemd-machine-id-setup`, run as a dependency of many other `systemd` services). The second should return `No such file or directory` - the SSH host keys don't exist yet, because `sshdgenkeys.service` (pulled in as a `Wants=` dependency by `sshd.service`, which we enabled in section 6.9) only generates them via `ssh-keygen -A` at startup, conditionally, only if a given key file doesn't already exist. So every device gets its own, unique set of host keys at its first boot.

---

## 8.7. Removing Inactive `gpg-agent` Sockets

Initializing `pacman`'s keyring (chapter 5 of this part) started `gpg-agent`, which left behind socket files in `/etc/pacman.d/gnupg/`:

```bash
ls /etc/pacman.d/gnupg/S.*
```

Example, correct output:

```
[root@builder /]# ls /etc/pacman.d/gnupg/S.*
/etc/pacman.d/gnupg/S.gpg-agent          /etc/pacman.d/gnupg/S.gpg-agent.extra
/etc/pacman.d/gnupg/S.gpg-agent.browser  /etc/pacman.d/gnupg/S.gpg-agent.ssh

[root@builder /]#
```

These sockets no longer have any running `gpg-agent` process on the other end - remove them:

```bash
rm -f /etc/pacman.d/gnupg/S.*
```

> 💡 This doesn't affect the keyring data itself (`pubring.gpg`, `trustdb.gpg`, `private-keys-v1.d/`) - those are left untouched, because `pacman` still has to be able to verify package signatures on the target device. The sockets are just listening points, created fresh automatically every time `gpg-agent` starts - removing them doesn't affect the keys themselves.

---

## 8.8. Removing Unneeded Firmware Packages

The `linux-firmware` meta-package (pulled in by the ALARM base image) installs firmware for practically every piece of hardware: AMD, Nvidia, and Radeon graphics cards, Intel WiFi cards, Atheros and MediaTek adapters, and many more. This phone has none of these, and together they take up about **990 MiB** of space on the USERDATA partition. This device's own WiFi and Bluetooth blobs (chapter [10. Building the rootfs.img Image](10-building-rootfs-img.md)) come from Samsung's stock firmware, not from any of these packages.

We only keep `linux-firmware-realtek` (together with its dependency `linux-firmware-whence`): it contains firmware for popular Realtek USB Ethernet adapters (RTL8152 and related, see `rtl_nic/`), Realtek WiFi and Bluetooth, so nothing changes for a user plugging in such an adapter over USB OTG.

First, mark `linux-firmware-realtek` as explicitly installed. Without this, `pacman` would treat it as a dependency of the meta-package being removed and flag it as orphaned:

```bash
pacman -D --asexplicit linux-firmware-realtek
```

Example, correct output:

```
[root@builder /]# pacman -D --asexplicit linux-firmware-realtek
linux-firmware-realtek: install reason has been set to 'explicitly installed'

[root@builder /]#
```

Build the list of packages to remove - all the `linux-firmware*` packages except the two we're keeping - and check it before removing anything:

```bash
FIRMWARE_REMOVE="$(pacman -Qq | grep '^linux-firmware' | grep -vE '^linux-firmware-(realtek|whence)$')"
echo $FIRMWARE_REMOVE
```

Example, correct output:

```
[root@builder /]# echo $FIRMWARE_REMOVE
linux-firmware linux-firmware-amd linux-firmware-amdgpu linux-firmware-atheros linux-firmware-broadcom linux-firmware-cirrus linux-firmware-intel linux-firmware-mediatek linux-firmware-nvidia linux-firmware-other linux-firmware-radeon linux-firmware-ti

[root@builder /]#
```

The list should contain the `linux-firmware` meta-package itself and its subpackages (`amd`, `amdgpu`, `atheros`, `broadcom`, `cirrus`, `intel`, `mediatek`, `nvidia`, `other`, `radeon`, `ti`), 12 entries in total, and should not contain `realtek` or `whence`. The split of firmware packages in Arch Linux may change over time, so if you see different names, that's not an error - what matters is that `realtek` and `whence` are excluded.

For safety, run a dry run first, which removes nothing (`-p` only prints what would be removed):

```bash
pacman -R -p $FIRMWARE_REMOVE
```

Example, correct output (package versions depend on the day of the build):

```
[root@builder /]# pacman -R -p $FIRMWARE_REMOVE
linux-firmware-20261124-1
linux-firmware-ti-20261124-1
linux-firmware-radeon-20261124-1
linux-firmware-other-20261124-1
linux-firmware-nvidia-20261124-1
linux-firmware-mediatek-20261124-1
linux-firmware-intel-20261124-1
linux-firmware-cirrus-20261124-1
linux-firmware-broadcom-20261124-1
linux-firmware-atheros-20261124-1
linux-firmware-amdgpu-20261124-1
linux-firmware-amd-20261124-1

[root@builder /]#
```

If the list matches, remove the packages:

```bash
pacman -R $FIRMWARE_REMOVE
```

Example, correct (shortened) output:

```
[root@builder /]# pacman -R $FIRMWARE_REMOVE
checking dependencies...

Packages (12) linux-firmware-20261124-1  linux-firmware-amd-20261124-1
              linux-firmware-amdgpu-20261124-1  linux-firmware-atheros-20261124-1
              linux-firmware-broadcom-20261124-1  linux-firmware-cirrus-20261124-1
              linux-firmware-intel-20261124-1  linux-firmware-mediatek-20261124-1
              linux-firmware-nvidia-20261124-1  linux-firmware-other-20261124-1
              linux-firmware-radeon-20261124-1  linux-firmware-ti-20261124-1

Total Removed Size:  993.43 MiB

:: Do you want to remove these packages? [Y/n]
:: Processing package changes...
( 1/12) removing linux-firmware                              [################################] 100%
( 2/12) removing linux-firmware-ti                           [################################] 100%
[...]
(12/12) removing linux-firmware-amd                          [################################] 100%
:: Running post-transaction hooks...
(1/2) Arming ConditionNeedsUpdate...
(2/2) Updating linux initcpios...
==> Building image from preset: /etc/mkinitcpio.d/galaxy-a6.preset: 'default'
[...]
==> Initcpio image generation successful

[root@builder /]#
```

The `Updating linux initcpios...` hook rebuilds both initramfs images of the project's kernel along the way (the same as in section 5.5) - this is harmless, the images' contents don't change.

> 💡 **Important!** We don't use `-s` here (which would also remove unused dependencies), because the only dependency of these packages is `linux-firmware-whence`, which we want to keep. We remove the meta-package together with its subpackages in a single transaction, so `pacman` doesn't complain about broken dependencies.

> 💡 After this step, system updates on the device (`pacman -Syu`) only affect `linux-firmware-realtek` and `linux-firmware-whence` - the meta-package isn't installed, so `pacman` won't pull the rest back in. If you ever need firmware for a specific device (e.g. a USB WiFi adapter with a MediaTek or Atheros chip, or an Intel Bluetooth adapter), install just the relevant subpackage, e.g. `pacman -S linux-firmware-mediatek`.

Verify that two packages remain and that the firmware directory is now small:

```bash
pacman -Qq | grep '^linux-firmware'
du -sh /usr/lib/firmware
```

Example, correct output:

```
[root@builder /]# pacman -Qq | grep '^linux-firmware'
linux-firmware-realtek
linux-firmware-whence

[root@builder /]# du -sh /usr/lib/firmware
47M	/usr/lib/firmware

[root@builder /]#
```

**If all the above steps finished without errors - the rootfs is now cleaned of unneeded packages and files left over from the build and the base image. You can move on to leaving and safely unmounting the chroot.**
