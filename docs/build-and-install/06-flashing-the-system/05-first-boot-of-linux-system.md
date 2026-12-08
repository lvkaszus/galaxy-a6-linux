# 5. First Boot of the Linux System

## 5.1. Introduction

After rebooting from TWRP, the phone boots from the boot image flashed in chapter 3: the kernel starts Stage 1, which finds the partition labeled `linux-rootfs` and hands control over to the system on `USERDATA`. The first boot takes longer than subsequent ones, so wait about a minute.

---

## 5.2. Connecting to the Phone

You have two options, depending on whether you already have a network configured.

<details markdown="1" open>
<summary><strong>You have Wi-Fi pre-configured (section 6.13 of the rootfs part)</strong></summary>

The phone will connect to it on its own. Check the phone's IP address in the device list in your router's panel (the hostname is `galaxy-a6`), then connect via SSH as the user created in chapter 6 of the rootfs part:

```bash
ssh your-username@<PHONE_IP_ADDRESS>
```

</details>

<details markdown="1">
<summary><strong>You don't have a network configured (or for some reason can't connect via SSH)</strong></summary>

The phone doesn't have a convenient keyboard, but it does have a working screen that displays the local text console - you just need a **USB OTG** adapter with a USB keyboard connected through it.

1. Connect the OTG adapter to the phone, and a USB keyboard to the adapter.
2. The phone's screen should show a login screen (`login:`) - log in with the same user you created in chapter 6 of the rootfs part.
3. If you need a Wi-Fi connection, set it up now from the keyboard with the `nmtui` command (described in section 6.13 of the rootfs part) - or just continue locally, without a network, if you don't need one for further work with the phone.

</details>

---

## 5.3. Checking That the System Works

> 💡 **Important!** None of this project's packages install `fastfetch` or similar tools - if you want something like that, install it yourself (`sudo pacman -S fastfetch`). For the verification itself, the tools already on the system are enough.

After logging in (via SSH or locally), check basic system information:

```bash
uname -a
cat /etc/os-release
```

Example, correct output:

```
[your-username@galaxy-a6 ~]$ uname -a
Linux galaxy-a6 7.2.15-exynos7870 #2 SMP PREEMPT Sun Dec  6 20:03:57 CET 2026 aarch64 GNU/Linux

[your-username@galaxy-a6 ~]$ cat /etc/os-release
NAME="Arch Linux ARM"
PRETTY_NAME="Arch Linux ARM"
ID=archarm
ID_LIKE=arch
BUILD_ID=rolling
ANSI_COLOR="38;2;23;147;209"
HOME_URL="https://archlinuxarm.org/"
DOCUMENTATION_URL="https://archlinuxarm.org/wiki"
SUPPORT_URL="https://archlinuxarm.org/forum"
BUG_REPORT_URL="https://github.com/archlinuxarm/PKGBUILDs/issues"
LOGO=archlinux-logo

[your-username@galaxy-a6 ~]$
```

Check that no service has failed:

```bash
systemctl --failed --no-pager
```

Example, correct output:

```
[your-username@galaxy-a6 ~]$ systemctl --failed --no-pager
  UNIT LOAD ACTIVE SUB DESCRIPTION

0 loaded units listed.

[your-username@galaxy-a6 ~]$
```

Also check that the services that set the Wi-Fi and Bluetooth MAC addresses from the `/efs` partition worked:

```bash
journalctl -b -u patch-wifi-mac -u set-bt-address --no-pager
```

Example, correct output (the MAC addresses below are made up - don't share your own with anyone):

```
[your-username@galaxy-a6 ~]$ journalctl -b -u patch-wifi-mac -u set-bt-address --no-pager
Dec 07 01:11:36 galaxy-a6 systemd[1]: Starting Patch the WiFi NVRAM placeholder MAC with the real one from /efs before brcmfmac loads...
Dec 07 01:11:37 galaxy-a6 patch-wifi-mac[22530]: patch-wifi-mac: NVRAM macaddr changed from 00:90:4c:c5:12:38 to 02:ab:cd:ef:01:13
Dec 07 01:11:37 galaxy-a6 systemd[1]: Finished Patch the WiFi NVRAM placeholder MAC with the real one from /efs before brcmfmac loads.
Dec 07 01:11:43 galaxy-a6 systemd[1]: Starting Set the Bluetooth address from the WiFi MAC in /efs...
Dec 07 01:11:43 galaxy-a6 set-bt-address[22721]: set-bt-address: hci0 set to 02:ab:cd:ef:01:14
Dec 07 01:11:43 galaxy-a6 systemd[1]: Finished Set the Bluetooth address from the WiFi MAC in /efs.

[your-username@galaxy-a6 ~]$
```

Your MAC addresses will be different, since they come from your phone's `/efs` partition.

Finally, check that the Wi-Fi card shows up as a normal network interface (`wlan0`):

```bash
ip a
```

Example, correct output (the MAC and IP addresses below are made up):

```
[your-username@galaxy-a6 ~]$ ip a
1: lo: <LOOPBACK,UP,LOWER_UP> mtu 65536 qdisc noqueue state UNKNOWN group default qlen 1000
    link/loopback 00:00:00:00:00:00 brd 00:00:00:00:00:00
    inet 127.0.0.1/8 scope host lo
       valid_lft forever preferred_lft forever
    inet6 ::1/128 scope host noprefixroute
       valid_lft forever preferred_lft forever
2: usb0: <NO-CARRIER,BROADCAST,MULTICAST,UP> mtu 1500 qdisc pfifo_fast state DOWN group default qlen 1000
    link/ether 02:00:00:ab:cd:ef brd ff:ff:ff:ff:ff:ff
    inet 10.0.6.1/8 brd 10.255.255.255 scope global usb0
       valid_lft forever preferred_lft forever
3: wlan0: <BROADCAST,MULTICAST,UP,LOWER_UP> mtu 1500 qdisc pfifo_fast state UP group default qlen 1000
    link/ether 02:ab:cd:ef:01:13 brd ff:ff:ff:ff:ff:ff
    altname wlx02abcdef0113
    inet 10.30.1.100/24 brd 10.30.1.255 scope global dynamic noprefixroute wlan0
       valid_lft 85528sec preferred_lft 85528sec
    inet6 fe80::34a0:2086:5791:31cd/64 scope link noprefixroute
       valid_lft forever preferred_lft forever

[your-username@galaxy-a6 ~]$
```

`wlan0` with the `UP` state and an `inet` address means the Wi-Fi card is working and the phone has a network connection. `usb0` is the USB interface (OTG/tethering) from Stage 1 - its `DOWN` state here is normal if it isn't currently in use.

> 💡 **Important!** If you don't yet have a network configured (see section 5.2), you can connect to Wi-Fi from the keyboard with the `nmtui` command - a text interface for `NetworkManager`, described in section 6.13 of the rootfs part. It lets you pick a network and enter a password without editing any configuration files.

---

## 5.4. Verifying the Boot Image Write

Finally, make sure the `BOOT` partition contains exactly the image you flashed. On the phone, read as many bytes as `boot.img` has (check the size on the computer with `stat -c %s out/images/boot.img`), and compute the checksum:

```bash
sudo head -c 25065472 /dev/disk/by-partlabel/BOOT | sha256sum
```

The result must be identical to the checksum saved on the computer in section 2.5 (`sha256sum out/images/boot.img`).

```
[your-username@galaxy-a6 ~]$ sudo head -c 25065472 /dev/disk/by-partlabel/BOOT | sha256sum
8d936def87efd94f1e7220535cee06dd551fb7decc76a17aed3d3b7ed71d0135  -

[your-username@galaxy-a6 ~]$
```

> 💡 **Important!** `sha256sum` prints a dash (`-`) instead of a filename, because it's computing the checksum of data from a pipe (`stdin`), not from a file on disk - that's normal for this kind of invocation with `|`. What matters is the checksum itself, not what follows it.

> 💡 **Important!** The size `25065472` corresponds to the image from this documentation. If your `boot.img` has a different size, substitute your own value.

---

**Linux is running on the Samsung Galaxy A6 (2018).**
