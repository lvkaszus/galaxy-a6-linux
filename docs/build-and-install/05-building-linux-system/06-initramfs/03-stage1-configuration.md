# 3. Stage 1 Configuration

## 3.1. Introduction

The `stage1_config` file is the **central place for controlling Stage 1 behavior**. It lets you enable and disable individual services (the emergency shell, USB networking, DHCP, telnet), specify the main system partition and the paths of the Stage 2 initramfs images from which the actual system boots. Configuration changes don't require modifying the code of the `init` and `init_functions` scripts. The file is a plain shell script loaded by `init`, and each line exports one variable with the `export VARIABLE=value` command.

You can change the values in two ways:

- **in the `src/initramfs/stage1_config` file** (section 3.4), which requires rebuilding the package and changes the default values permanently,
- **with the `rd.stage1.*` parameter on the kernel command line** (section 3.3) - the mechanism is implemented and correct, but on this particular phone **it cannot actually be used** (see the warning in section 3.3).

> 💡 **Important!** The default values are set up for a standard boot on the Samsung Galaxy A6 2018. In most cases **you don't need to change anything**. It's still worth reading this chapter to know what each variable controls.

---

## 3.2. Overview of Individual Variables

**`INITRAMFS_EMERGENCY_SHELL`** (`1` or `0`, default `1`) - Enables and disables the emergency shell that Stage 1 falls into on a serious error (e.g. a corrupted root filesystem). Setting `0` means Stage 1 will **never** stop at an interactive shell: after an error it halts the processor, and the phone has to be force-restarted (Volume Down + Power for 15 seconds). Disabling it only makes sense during final device hardening, once you're absolutely confident in boot reliability. It **also disables `telnetd`** (see below).

**`INITRAMFS_USB_NETWORKING`** (`1` or `0`, default `1`) - Enables and disables the entire USB Gadget configuration (ConfigFS, networking over USB). Without a network interface there's nothing to connect to, so the DHCP server and `telnetd` don't make sense then.

**`INITRAMFS_DHCP_SERVER`** (`1` or `0`, default `1`) - Enables and disables the DHCP server (`udhcpd`) on the USB interface. Disable it if you'd rather set the IP address manually on the computer's side instead of relying on automatic assignment.

**`INITRAMFS_TELNET_SERVER`** (`1` or `0`, default `1`) - Enables and disables the `telnetd` server on port 23. `telnetd` only starts when the emergency shell is also enabled. The service **has no authentication at all**: anyone who connects to the phone's USB interface gets a root shell without a password. Disabling it is the simplest way to limit this risk, at the cost of remote access to Stage 1.

**`INITRAMFS_ROOT_PARTITION`** (text, default `LABEL=linux-rootfs`) - How Stage 1 should find the main system partition. The accepted formats are `UUID=<identifier>`, `LABEL=<label>` or a device path (`/dev/...`).

**`INITRAMFS_STAGE2_DEFAULT_IMAGE_PATH`** (default `/boot/initramfs-galaxy-a6.img`) and **`INITRAMFS_STAGE2_FALLBACK_IMAGE_PATH`** (default `/boot/initramfs-galaxy-a6-fallback.img`) - Paths (relative to the mounted root partition, see `/sysroot` in chapter 1 of this part) to the main and fallback Stage 2 image. If the file at the first path doesn't exist or can't be unpacked, Stage 1 uses the fallback variant. It's a good idea for the fallback image to be a proven, stable version in case of a failed update.

> ⚠️ **WARNING! Consistency with the root partition label**
>
> The `INITRAMFS_ROOT_PARTITION` value must exactly match the label (or UUID) given to the root partition when it was created. In the part on the rootfs, the image gets a label from the `ROOTFS_LABEL` variable (default `linux-rootfs`), and the TWRP installer writes this image unchanged onto the USERDATA partition, so the label stays as it was given when the image was created. An incorrect value has no other effect than **boot failure and the emergency shell every single time**. If you have no specific reason, **leave the default value**. If you change it, also change `ROOTFS_LABEL`, because both values must always stay consistent.

---

## 3.3. The `rd.stage1.*` Parameters on the Kernel Command Line

> ⚠️ **WARNING! This mechanism does not work on a real Samsung Galaxy A6 2018.** The code below is correct and does actually read these parameters from `/proc/cmdline` - the problem lies outside the kernel. This phone's bootloader doesn't pass the cmdline stored in `boot.img` on to the kernel (i.e. the `CMDLINE` variable from the `/etc/galaxy-a6/bootimg.conf` file, chapter [2. Boot Image Parameters](../09-boot-image/02-boot-image-parameters.md)): it always injects its own, predetermined cmdline into the kernel, regardless of the image's contents. The kernel in this project ignores the cmdline from the bootloader anyway (`CONFIG_CMDLINE_FORCE`), so these parameters can't reach it another way either (confirmed on a real device). The only reliable way to change Stage 1 settings without rebuilding the package is to directly edit the installed `stage1_config` on the phone, described in the [System administration](../../../system-administration/04-changing-stage1-configuration.md) part.

The `init` script reads the following parameters from `/proc/cmdline`, and they **override** the values from `stage1_config`:

| Parameter                              | Overrides                                | Values                          |
| --------------------------------------| -----------------------------------------| ----------------------------------|
| `rd.stage1.shell`                     | `INITRAMFS_EMERGENCY_SHELL`              | `1` (or the bare parameter), `0`       |
| `rd.stage1.usbnet`                    | `INITRAMFS_USB_NETWORKING`               | `1` (or the bare parameter), `0`       |
| `rd.stage1.dhcp`                      | `INITRAMFS_DHCP_SERVER`                  | `1` (or the bare parameter), `0`       |
| `rd.stage1.telnet`                    | `INITRAMFS_TELNET_SERVER`                | `1` (or the bare parameter), `0`       |
| `rd.stage1.root=<value>`            | `INITRAMFS_ROOT_PARTITION`               | `UUID=...`, `LABEL=...`, `/dev/...` |
| `rd.stage1.stage2.imagefile=<path>`          | `INITRAMFS_STAGE2_DEFAULT_IMAGE_PATH`  | path                       |
| `rd.stage1.stage2.imagefile.fallback=<path>` | `INITRAMFS_STAGE2_FALLBACK_IMAGE_PATH` | path                       |

The kernel command line is set by the `CMDLINE` variable in the `/etc/galaxy-a6/bootimg.conf` file, supplied by the boot image package (chapter [9. Boot Image](../09-boot-image/01-boot-image-components.md)). After changing it, the boot image updater builds a new image with the new command line, without rebuilding any package.

---

## 3.4. Changing the Default Values in the Package

If you want to change the default values permanently (for all images built from your repository), edit the source file:

```bash
nano src/initramfs/stage1_config
```

Change only the values after the `=` sign, e.g. `export INITRAMFS_TELNET_SERVER=0`. Then rebuild the package (chapter 5 of this part) with an increased `pkgrel`.

---

**Once you've set the values in `stage1_config`, you can build the package.**
