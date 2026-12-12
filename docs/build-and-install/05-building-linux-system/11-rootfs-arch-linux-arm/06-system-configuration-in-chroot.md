# 6. System Configuration in the chroot

## 6.1. Introduction

> ⚠️ **WARNING!** We perform this entire chapter **inside the chroot**, in the same session as the previous chapter.

Unlike the previous chapters of this part, most of the decisions here are **your own choice, not a technical necessity** - the hostname, username, locale, or timezone don't have one "correct" value. This documentation doesn't impose any particular one - set the variables below to your own preferences before moving on to the rest of the chapter.

## 6.2. Environment Variables

```bash
# Hostname of the target device
export ROOTFS_HOSTNAME="galaxy-a6"

# Primary, non-root user to create
export ROOTFS_USERNAME="your-username"

# Locale, exactly as a line looks in /etc/locale.gen (locale name + encoding)
export ROOTFS_LOCALE="en_US.UTF-8 UTF-8"

# Timezone, exactly as a path under /usr/share/zoneinfo
export ROOTFS_TIMEZONE="Europe/Warsaw"

# Console keymap, exactly as a filename (without extension) under /usr/share/kbd/keymaps/
export ROOTFS_KEYMAP="us"

# Country for the Wi-Fi regulatory domain, as a two-letter ISO 3166-1 code
export ROOTFS_WIFI_COUNTRY="PL"

# Optional: a WPA2 Wi-Fi network the device connects to by itself on boot.
# Leave both empty to skip subchapter 6.13.
export ROOTFS_WIFI_SSID=""
export ROOTFS_WIFI_PSK=""
```

> 💡 **Important!**
>
> You set these variables **inside the chroot**, not on the host - unlike the variables from the previous chapters (`ROOTFS_BUILD_DIR`, `ROOTFS_ROOT_DIR`, `ROOTFS_LABEL`), they aren't needed anywhere beyond this one chapter, so there's no need to carry them further.
>
> Want both of the two most common locales (e.g. English as the system one and Polish for everyday use)? Section 6.4 shows how to uncomment more than one line in `/etc/locale.gen` - `ROOTFS_LOCALE` still ends up as the one that goes into `/etc/locale.conf` as `LANG`.

---

## 6.3. Hostname

```bash
echo "$ROOTFS_HOSTNAME" > /etc/hostname
```

> 💡 **Writing to `/etc/hostname` won't change the prompt in your chroot session right now** - the fact that after `chroot` the prompt still shows your build machine's hostname, not your target device's, is normal and described in section 4.6 of the previous chapter (the UTS namespace isn't isolated here). This file only takes real effect at the device's first boot on this rootfs - that's when it sets the hostname.

We also add an entry to `/etc/hosts`, so that tools referring to `localhost` under its own hostname (some startup scripts, `sudo` when checking the hostname) don't have to wait for DNS:

```bash
cat >> /etc/hosts << EOF
127.0.1.1    $ROOTFS_HOSTNAME.localdomain    $ROOTFS_HOSTNAME
EOF
```

> 💡 The `127.0.0.1 localhost` and `::1 localhost` lines are already in `/etc/hosts` from the ALARM base image - we only add the hostname entry, to avoid duplicates. The format `127.0.1.1 <hostname>.localdomain <hostname>` (the full domain name first, the short name second) is a standard convention on Arch Linux - you can verify this with the `cat /etc/hosts` command on your build host.

---

## 6.4. Locale

The ALARM base image has all the locales in `/etc/locale.gen` commented out by default - we uncomment the one we want.

> 💡 **Not sure what value to put in `ROOTFS_LOCALE`?** The full list of supported locales (name + encoding) is already in the `/etc/locale.gen` file, one per line, commented out with `#` by default:
>
> ```bash
> cat /etc/locale.gen
> ```

```bash
sed -i "s/^#${ROOTFS_LOCALE}/${ROOTFS_LOCALE}/" /etc/locale.gen
```

Example, correct output verifying that the line was actually uncommented:

```
[root@builder /]# grep "^${ROOTFS_LOCALE}" /etc/locale.gen
en_US.UTF-8 UTF-8

[root@builder /]#
```

> 💡 **Want more than one locale?** Repeat the `sed` above for each additional line, e.g.:
>
> ```bash
> sed -i "s/^#pl_PL.UTF-8/pl_PL.UTF-8/" /etc/locale.gen
> ```

We generate the chosen locale(s) and save the default one in `/etc/locale.conf`:

```bash
locale-gen

echo "LANG=${ROOTFS_LOCALE%% *}" > /etc/locale.conf
```

> 💡 `${ROOTFS_LOCALE%% *}` cuts off everything from the first space - from `en_US.UTF-8 UTF-8` (the `locale.gen` format), only `en_US.UTF-8` remains (the `LANG` format expected by `/etc/locale.conf`).

Example, correct output of `locale-gen`:

```
[root@builder /]# locale-gen
Generating locales...
  en_US.UTF-8... done
Generation complete.

[root@builder /]#
```

---

## 6.5. Timezone

```bash
ln -sf "/usr/share/zoneinfo/$ROOTFS_TIMEZONE" /etc/localtime
```

> ⚠️ **WARNING!** If you get a `No such file or directory` error, check the exact name and capitalization of your timezone - the full list of available values is simply the `/usr/share/zoneinfo` directory tree:
>
> ```bash
> find /usr/share/zoneinfo -type f -printf '%P\n' | sort
> ```
>
> `timedatectl list-timezones` won't work here - the chroot has no running `systemd` as PID 1 (nor `dbus`), so `timedatectl` has nothing to connect to.

> 💡 **Important!**
>
> We don't call `hwclock --systohc` (hardware clock sync) here - in the chroot you don't have access to the target device's real RTC clock, and on the device itself this step isn't needed anyway: `systemd-timesyncd` (part of `systemd`, already installed) will sync the time automatically on the first boot with network access.

---

## 6.6. Console Keyboard Layout (`vconsole.conf`)

This file sets the keyboard layout for the plain text console itself (e.g. when a USB keyboard is connected via OTG) - this is a completely different layer from the keyboard layout in a graphical environment, which you can install separately later on your own.

```bash
cat > /etc/vconsole.conf << EOF
KEYMAP=$ROOTFS_KEYMAP
EOF
```

> 💡 If you don't know what value to put in `ROOTFS_KEYMAP`, the full list of available layouts is the file names (without the `.map.gz` extension) anywhere under `/usr/share/kbd/keymaps/` - `loadkeys`/`systemd-vconsole-setup` search this tree recursively, you don't need to give the full path:
>
> ```bash
> find /usr/share/kbd/keymaps -iname "*.map.gz" -printf '%f\n' | sed 's/\.map\.gz$//' | sort
> ```

> ⚠️ **WARNING!** The `sd-vconsole` hook in `mkinitcpio` puts the keyboard layout into the Stage 2 initramfs. The image built during the package installation in section 5.5 was created **before** this file existed, which is why `mkinitcpio` reported `"/etc/vconsole.conf" not found, will use default values` at the time (the default layout is `us`). For the layout chosen here to make it into the image, **you'll rebuild the Stage 2 initramfs in chapter [7. Rebuilding the Stage 2 initramfs](07-rebuilding-stage2-initramfs.md)**, after performing all the steps of this chapter.

---

## 6.7. User and `sudo` Privileges

```bash
useradd -m -G wheel,audio -s /bin/bash "$ROOTFS_USERNAME"
passwd "$ROOTFS_USERNAME"
```

> 💡 `-G wheel,audio` adds the user to two groups. `wheel` is the standard group on Arch Linux (and ALARM) authorized for `sudo`, provided this group is actually granted that privilege (see further down in this section). `audio` gives access to sound devices (`/dev/snd/*`), e.g. an external USB sound card: a user logged in locally, on the console, gets them automatically from `udev`, but an SSH session doesn't, so without this group `PipeWire` won't open the sound card over SSH. Sound over Bluetooth doesn't need this group. `-m` creates the home directory, `-s /bin/bash` sets `bash` as the default shell (instead of `/bin/sh`, the default in some `useradd` configurations).
>
> `passwd "$ROOTFS_USERNAME"` will ask you for the password twice (setting + confirming) - this is normal `passwd` behavior, not an error:
>
> ```
> [root@builder /]# passwd your-username
> New password:
> Retype new password:
> passwd: password updated successfully
>
> [root@builder /]#
> ```

We grant the `wheel` group `sudo` privileges - through a separate file in `/etc/sudoers.d/`, rather than editing `/etc/sudoers` directly:

```bash
echo "%wheel ALL=(ALL:ALL) ALL" > /etc/sudoers.d/10-wheel
chmod 0440 /etc/sudoers.d/10-wheel
```

> ⚠️ **WARNING! Why a separate file in `/etc/sudoers.d/`, instead of `sed` or editing `/etc/sudoers` directly?**
>
> `visudo` (the standard tool for this) is interactive, so it's poorly suited to this kind of `echo`/`cat`. A syntax error directly in `/etc/sudoers` can completely lock `sudo` out for everyone, including root - a separate file in `/etc/sudoers.d/` with one simple line is much safer to create this way, and `sudo` reads the entire contents of this directory the same way it reads the main `/etc/sudoers` file. The `0440` permissions (read-only for root and the group) are required - `sudo` will refuse to read a file with other permissions.

**The root password.** You have two options here:

<details markdown="1" open>
<summary><strong>Lock the root password (recommended, login only through your own user + <code>sudo</code>)</strong></summary>

```bash
passwd -l root
```

Root technically still exists (and `sudo` can still act as it), but it can't be logged into with a password - neither locally nor over SSH.

</details>

<details markdown="1">
<summary><strong>Set a root password (if you want to keep the ability to log in directly as root)</strong></summary>

```bash
passwd root
```

> ⚠️ **WARNING!** If you stick with this option and plan to log in as root over SSH, keep in mind that the default `openssh` configuration on Arch Linux ARM (`PermitRootLogin prohibit-password`) still requires a key, not just a password - the root password is only enough for local login (the console on the device).

</details>

---

## 6.8. `/etc/fstab`

We mount the root filesystem by label (`LABEL=$ROOTFS_LABEL`, the same variable as in chapter [2. Fetching and Verifying the Arch Linux ARM Base Image](02-fetching-and-verifying-base-image.md)), matching what `resolve_root_device()` looks for in the Stage 1 initramfs (`src/initramfs/init_functions` in the project's main repository, outside this documentation):

```bash
cat >> /etc/fstab << EOF
LABEL=$ROOTFS_LABEL / ext4 rw,relatime,x-systemd.growfs 0 1
EOF
```

> ⚠️ **WARNING! `rw` is critical here!**
>
> The Stage 1 initramfs's `init` script (`src/initramfs/init` in the project's main repository) mounts the root filesystem as **read-only** (`mount -o ro "$ROOT_DEV" /sysroot`), before handing off control further. This mount stays `ro` throughout the rest of the boot process - the `boot_stage2_initramfs()` function (`src/initramfs/init_functions`) doesn't unmount it, it only moves it with `mount --move /sysroot "$target/sysroot"` (i.e. the same mount, the same flags, just a different place in the directory tree) into the Stage 2 initramfs's namespace, and the subsequent `switch_root` carries it over the same way again. Without an explicit `rw` in `/etc/fstab`, `systemd` on the device could leave `/` read-only even after taking over - it's exactly this entry in `fstab` that's responsible for remounting it correctly, with write permission.

> 💡 **Important! `x-systemd.growfs`**
>
> This option tells `systemd` to automatically grow the `/` filesystem to the size of the whole partition at boot (`systemd-growfs-root.service`), if the `rootfs.img` image is smaller than the USERDATA partition you flash it onto (and it will be - see chapter [10. Building the rootfs.img Image](10-building-rootfs-img.md)). The Stage 1 initramfs doesn't grow the filesystem - this is the only place in the whole process where that happens. We describe testing this mechanism after the first boot in later chapters.

---

## 6.9. Enabling Services

The project's three own services (`stage1-cleanup`, `patch-wifi-mac`, and `set-bt-address`) are already installed **and enabled** by the `galaxy-a6-system` package you installed in section [5.5. Installing the Project Packages](05-updating-system-and-installing-packages-in-chroot.md) - its `.install` script ran `systemctl enable` for you. Below we describe what each of them does, and we only manually enable the standard services.

`stage1-cleanup.service` - the Stage 1 initramfs runs `telnetd` and `udhcpd` - for emergency access and networking over USB, before the real system is even ready. However, both processes carry over through `switch_root` into the final system as orphans, completely invisible to `systemd` as managed services - when shutting the device down, `systemd` still tries to terminate them one by one, waiting for each separately (`Waiting for process telnetd...`), which can add a minute or two to shutdown. `stage1-cleanup.service` kills both processes right after the final system starts, before this wait happens.

`patch-wifi-mac.service` - described in more detail in part [4. Extracting the WiFi and Bluetooth Blobs](../../04-extracting-wifi-bluetooth-blobs/01-dependencies.md) - replaces the WiFi card's template MAC address (see that part) with the real one, read from the device's `efs` partition. It does this in the NVRAM file before the `brcmfmac` driver loads, so the driver gets the correct address right from its first load.

`set-bt-address.service` - this device's Bluetooth chip (BCM4345C5) has no address of its own and reports the same template address, `43:45:c5:00:1f:ac`, on every start. In that state, the kernel considers the controller unconfigured and it can't be used until something sets it a real address. The service does this with the `btmgmt public-addr` command, deriving the address from the real WiFi MAC address read from the `efs` partition, plus 1 (e.g. `00:11:22:33:44:55` gives `00:11:22:33:44:56`). This makes the address unique to the device and the same after every restart, without the service needing any file to remember it in.

```bash
systemctl enable NetworkManager.service
systemctl enable sshd.service
systemctl enable bluetooth.service
```

Example, correct output of the above commands:

```
[root@builder /]# systemctl enable NetworkManager.service
Created symlink '/etc/systemd/system/multi-user.target.wants/NetworkManager.service' → '/usr/lib/systemd/system/NetworkManager.service'.
Created symlink '/etc/systemd/system/dbus-org.freedesktop.nm-dispatcher.service' → '/usr/lib/systemd/system/NetworkManager-dispatcher.service'.
Created symlink '/etc/systemd/system/network-online.target.wants/NetworkManager-wait-online.service' → '/usr/lib/systemd/system/NetworkManager-wait-online.service'.

[root@builder /]# systemctl enable sshd.service

[root@builder /]# systemctl enable bluetooth.service
Created symlink '/etc/systemd/system/dbus-org.bluez.service' → '/usr/lib/systemd/system/bluetooth.service'.
Created symlink '/etc/systemd/system/bluetooth.target.wants/bluetooth.service' → '/usr/lib/systemd/system/bluetooth.service'.

[root@builder /]#
```

Verify that `multi-user.target.wants` now contains both the standard services and the three project's own ones (which the package enabled in section 5.5):

```bash
ls -l /etc/systemd/system/multi-user.target.wants/
```

Example, correct output:

```
[root@builder /]# ls -l /etc/systemd/system/multi-user.target.wants/
total 0
lrwxrwxrwx 1 root root 46 Dec  6 22:32 NetworkManager.service -> /usr/lib/systemd/system/NetworkManager.service
lrwxrwxrwx 1 root root 46 Dec  6 22:24 patch-wifi-mac.service -> /usr/lib/systemd/system/patch-wifi-mac.service
lrwxrwxrwx 1 root root 40 Aug  5 14:37 remote-fs.target -> /usr/lib/systemd/system/remote-fs.target
lrwxrwxrwx 1 root root 46 Dec  6 22:24 set-bt-address.service -> /usr/lib/systemd/system/set-bt-address.service
lrwxrwxrwx 1 root root 36 Aug  5 14:38 sshd.service -> /usr/lib/systemd/system/sshd.service
lrwxrwxrwx 1 root root 46 Dec  6 22:24 stage1-cleanup.service -> /usr/lib/systemd/system/stage1-cleanup.service
lrwxrwxrwx 1 root root 48 Aug  5 14:38 systemd-networkd.service -> /usr/lib/systemd/system/systemd-networkd.service

[root@builder /]#
```

> 💡 **Important!**
>
> `systemctl enable` works correctly in the chroot without any tricks - even though there's no running `systemd` as PID 1 here (see "Skipped: Running in chroot." from the previous chapter for other operations), enabling a service is just creating symlinks in `/etc/systemd/system/`, which doesn't require a live `systemd` process. If for some reason `systemctl` returns an error (e.g. `Failed to connect to bus`), an alternative is manually creating the same symlinks with `ln -sf`, matching the output above.
>
> Notice that `systemctl enable sshd.service` didn't print any symlink - `sshd.service` in ALARM is already enabled by default (the symlink has existed since the `openssh` package was installed), so `systemctl enable` has nothing to do here and finishes without a message.

> 💡 `stage1-cleanup.service` is of type `oneshot` with `RemainAfterExit=yes` - it runs once, right after transitioning into `multi-user.target`, kills `telnetd`/`udhcpd` if they're still alive (the `-` prefix before `ExecStart` ignores the error if `pkill` finds no process to kill - this is normal, not every boot necessarily has both active), and stays marked as "active" permanently, instead of going back to "inactive (dead)".

> 💡 `patch-wifi-mac.service` is also of type `oneshot` with `RemainAfterExit=yes`, and also enabled for every boot - but in practice it does real work (mounting `efs` read-only and replacing the address in the NVRAM file) only once in the device's lifetime. On every subsequent boot, the script compares the address in NVRAM with the one from `efs`, sees they already match, and finishes without any extra operation.
>
> The service is ordered to start after the filesystems are remounted writable (`After=systemd-remount-fs.service`), and before `systemd-udev-trigger.service` (`Before=`), i.e. before `udev` loads the `brcmfmac` module for the detected WiFi card. This doesn't block or delay loading the driver in any other way: if the script fails for some reason, `brcmfmac` still loads, just with the template MAC address.

> 💡 `set-bt-address.service` is of type `oneshot` with `RemainAfterExit=yes` and starts after `bluetooth.service`. Unlike `patch-wifi-mac.service`, it **does real work on every start**, because the chip reverts to the template address every time it's powered on, so it's set anew. The script works like this:
>
> 1. it waits up to 30 seconds for the kernel to register the controller (`hci0`),
> 2. it checks via `btmgmt config` whether the controller is unconfigured (missing the `public-address` option), and if not, it finishes without any changes,
> 3. it reads the WiFi MAC address from the `efs` partition (the same method as `patch-wifi-mac`: a read-only mount), adds 1, and sets it as the controller's address,
> 4. if the kernel rejects the change, it retries for about 20 seconds. Right after the system starts, the first attempt sometimes gets rejected while the next one succeeds, so usually a single retry is enough.
>
> If the `efs` partition can't be read, or the WiFi address is invalid (all zeros, a group address, or doesn't look like a MAC address), the service changes nothing and Bluetooth stays unconfigured, while WiFi keeps working unchanged. Each of these outcomes leaves a message in the system log, so after a possible failure it's enough to run:
>
> ```bash
> journalctl -u set-bt-address.service
> ```
>
> A successful address set leaves a log message of the form `set-bt-address: hci0 set to 00:11:22:33:44:56` (with your device's address). `patch-wifi-mac.service` leaves similar messages with the `patch-wifi-mac:` prefix.

---

## 6.10. Swap in RAM (zram)

The device has little RAM, and swap on a plain file or partition would wear out the built-in eMMC storage. Instead, we use **zram**: a compressed block device living in RAM itself, onto which the system holds pages it has pushed out of memory. The `zram-generator` package (section 5.6) creates such a device at boot from a single configuration file, so there's no need to write your own service or enable anything with `systemctl enable`. The default configuration (half of the RAM) is provided by the `galaxy-a6-system` package from section 5.5 as `/usr/lib/systemd/zram-generator.conf`, so there's nothing for you to create. Verify the file's contents:

```bash
cat /usr/lib/systemd/zram-generator.conf
```

Example, correct output:

```
[root@builder /]# cat /usr/lib/systemd/zram-generator.conf
[zram0]
zram-size = ram / 2

[root@builder /]#
```

> 💡 **Important!** The file lives in `/usr/lib/systemd/`, because that's where `zram-generator` reads configuration provided by packages, with the lowest priority. If you want to change the zram size, don't edit this file (the package will overwrite it on update), but instead create your own `/etc/systemd/zram-generator.conf` with the same `[zram0]` section - the file in `/etc` always wins.

> 💡 **Important!** `zram-size = ram / 2` is the **upper limit on the amount of uncompressed data** that fits on the device, not the amount of memory zram occupies right away. It occupies as much RAM as the compressed data on it actually takes up (usually several times less than the source data), and an empty zram takes up almost nothing. The compression algorithm is `zstd`, the default in our kernel (`CONFIG_ZRAM_DEF_COMP="zstd"`), so there's no need to set it separately. You can change the value to suit your own needs, e.g. to `ram` or `ram * 0.75`.

---

## 6.11. Wi-Fi Regulatory Country

The allowed channels, transmit power, and DFS rules in Wi-Fi depend on the country. Without any setting, the country comes from the card's NVRAM file (`ccode=GB` in our `brcmfmac43456-sdio.txt`), and the kernel's global domain is `00` (world). We set our own country via a `cfg80211` module option, which takes effect as soon as it's loaded, even before `brcmfmac`:

```bash
echo "options cfg80211 ieee80211_regdom=$ROOTFS_WIFI_COUNTRY" > /etc/modprobe.d/cfg80211-regdom.conf
```

Verify the file's contents:

```bash
cat /etc/modprobe.d/cfg80211-regdom.conf
```

Example, correct output:

```
[root@builder /]# cat /etc/modprobe.d/cfg80211-regdom.conf
options cfg80211 ieee80211_regdom=PL

[root@builder /]#
```

> 💡 **Important!** The kernel takes the rules for a given country from the `regulatory.db` database, provided by the `wireless-regdb` package (section 5.6). The `brcmfmac` driver also passes the chosen country to the card's own firmware, so this setting really does change which channels are available, not just a record in the system. After booting the device, you can check this with the `iw reg get` command: the `global` section shows the chosen country. The `phy#0` section always shows `country 99` - this is the driver's own, built-in description of the card and is completely normal.

Example, correct output on the already running device (after the first boot, not in the chroot):

```
[your-username@galaxy-a6 ~]$ iw reg get | head -3
global
country PL: DFS-ETSI
    (2400 - 2483 @ 40), (N/A, 20), (N/A)
[your-username@galaxy-a6 ~]$
```

---

## 6.12. [OPTIONAL] Graphical Environment

If you installed the packages from section [5.8. Graphical Environment](05-updating-system-and-installing-packages-in-chroot.md#58-optional-graphical-environment) of the previous chapter (`xorg-server`, `xfce4`, `sddm`, `qt6-virtualkeyboard`, `onboard`), perform these three steps as well - without them, `sddm` won't start, the login screen won't have an on-screen keyboard, and there'll be no way to type anything once inside the XFCE desktop itself.

Enable the `sddm` service, the same way as the other services in section 6.9:

```bash
systemctl enable sddm.service
```

Configure `sddm` to show the on-screen keyboard from the `qt6-virtualkeyboard` package on the login screen:

```bash
mkdir -p /etc/sddm.conf.d
cat > /etc/sddm.conf.d/virtualkeyboard.conf << 'EOF'
[General]
InputMethod=qtvirtualkeyboard
EOF
```

Verify the file's contents:

```bash
cat /etc/sddm.conf.d/virtualkeyboard.conf
```

Example, correct output:

```
[root@builder /]# cat /etc/sddm.conf.d/virtualkeyboard.conf
[General]
InputMethod=qtvirtualkeyboard

[root@builder /]#
```

> 💡 **Important!** This on-screen keyboard only covers the `sddm` login screen itself (login and password). It does **not** carry over into the XFCE desktop after logging in - the next step sets up a separate on-screen keyboard for that.

Make `onboard` start automatically with every XFCE session, by adding a system-wide autostart entry (necessary, since there's no physical keyboard to launch it manually otherwise):

```bash
mkdir -p /etc/xdg/autostart
cat > /etc/xdg/autostart/onboard.desktop << 'EOF'
[Desktop Entry]
Type=Application
Name=Onboard
Exec=onboard
EOF
```

Verify the file's contents:

```bash
cat /etc/xdg/autostart/onboard.desktop
```

Example, correct output:

```
[root@builder /]# cat /etc/xdg/autostart/onboard.desktop
[Desktop Entry]
Type=Application
Name=Onboard
Exec=onboard

[root@builder /]#
```

> ⚠️ **WARNING! At the login screen, pick the X11 session, not Wayland.** `sddm`'s session menu may offer both an `Xfce Session` (X11) and a Wayland variant - only the X11 one actually works on this device, the Wayland session crashes on login. This follows directly from the lack of a dedicated display driver mentioned in section 5.8: Xorg's `modesetting` driver works fine on top of the `CONFIG_DRM_SIMPLEDRM` framebuffer, but Wayland compositors additionally expect GBM/EGL buffer allocation, which a plain framebuffer device doesn't provide - even though the Panfrost GPU driver itself works.

---

## 6.13. [OPTIONAL!] Pre-configured Wi-Fi Network

The phone doesn't have a convenient keyboard, so without this step, after the first boot you'd have to connect a keyboard through an OTG adapter to pick a network in `nmtui`, or use the graphical environment (if you installed it earlier) with the on-screen keyboard and pick a network in the network manager. Instead, you can save your network's profile into the rootfs right now. `NetworkManager` loads all the profiles from `/etc/NetworkManager/system-connections/` at startup and connects to the network that has `autoconnect` enabled, as soon as the `wlan0` interface appears.

> ⚠️ **WARNING! The network password will be stored as plain text in `rootfs.img`!**
>
> A `NetworkManager` profile keeps the password (`psk=`) in a plain text file. It will therefore end up in `rootfs.img`, in the compressed `rootfs.img.gz`, and in the flashable zip from the TWRP part. **Don't publish or send these files to anyone** if you perform this step. If you plan to share the image, skip this section (leave `ROOTFS_WIFI_SSID` and `ROOTFS_WIFI_PSK` empty) and connect to the network manually after booting the device.

If you set `ROOTFS_WIFI_SSID` and `ROOTFS_WIFI_PSK` in section 6.2, generate the profile. `nmcli --offline` works without a running `NetworkManager` daemon, so it's suitable for the chroot, and instead of talking to the service, it prints the finished profile to standard output:

```bash
nmcli --offline connection add type wifi con-name "$ROOTFS_WIFI_SSID" ssid "$ROOTFS_WIFI_SSID" \
    wifi-sec.key-mgmt wpa-psk wifi-sec.psk "$ROOTFS_WIFI_PSK" connection.autoconnect yes \
    > /etc/NetworkManager/system-connections/preconfigured-wifi.nmconnection

chmod 600 /etc/NetworkManager/system-connections/preconfigured-wifi.nmconnection
```

> ⚠️ **WARNING! The file must belong to root and have `0600` permissions!**
>
> For security reasons, `NetworkManager` ignores profile files that other users besides root can read or write. Since you run the commands as root in the chroot, the file already belongs to `root:root` right away, and `chmod 600` removes access for everyone else.

Verify the file's contents. Below is an example for a network named `Example-SSID` and an example password (the `uuid` is random, yours will be different):

```bash
cat /etc/NetworkManager/system-connections/preconfigured-wifi.nmconnection
```

```
[root@builder /]# cat /etc/NetworkManager/system-connections/preconfigured-wifi.nmconnection
[connection]
id=Example-SSID
uuid=4618f93d-b767-4502-80a0-739074c87bb9
type=wifi

[wifi]
mode=infrastructure
ssid=Example-SSID

[wifi-security]
key-mgmt=wpa-psk
psk=example-password-123

[ipv4]
method=auto

[ipv6]
addr-gen-mode=default
method=auto

[proxy]

[root@builder /]#
```

> 💡 **Important!** This has been tested for WPA2 Personal (`wpa-psk`) networks. This phone's built-in Wi-Fi card doesn't support WPA3, so you can only connect to a network secured exclusively with WPA3 through an external USB network card that supports it (for mixed WPA2/WPA3 networks, WPA2 is enough). Hidden networks and enterprise networks (802.1X) require different profile parameters and haven't been tested in this documentation. After booting the device, you'll see the profile in `nmcli connection show`, and you can add and change other networks normally through `nmtui` or `nmcli`.

**If all the above steps finished without errors - the system in the chroot already has its hostname, locale, timezone, a working user with `sudo`, a correct `fstab`, enabled services, configured RAM swap, the Wi-Fi regulatory country, and (optionally) a pre-configured network set. You can move on to installing your own kernel's modules and generating the Stage 2 initramfs.**
