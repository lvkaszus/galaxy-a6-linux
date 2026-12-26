# 4. Changing the Stage 1 Configuration Without Rebuilding the Package

## 4.1. Introduction

The Stage 1 initramfs settings (the emergency shell, USB networking, DHCP, telnet, the root partition, the Stage 2 image paths - the full list is in chapter [3. Stage 1 Configuration](../build-and-install/05-building-linux-system/06-initramfs/03-stage1-configuration.md)) can be changed directly on the phone, without rebuilding any package and without manually unpacking `boot.img`. The `stage1_config` file, which `init` reads on every boot, is installed on the phone as a normal, editable file, in the same tree that `galaxy-a6-update-bootimg` packs into the Stage 1 ramdisk:

```bash
/usr/lib/galaxy-a6/stage1/root/stage1_config
```

> ⚠️ **WARNING!** The `rd.stage1.*` parameters on the kernel command line (section 3.3 of the part about Stage 1), despite being described as a way to override `stage1_config` without rebuilding the package, **don't currently work**. This phone's bootloader doesn't pass the cmdline stored in `boot.img` on to the kernel (i.e. the `CMDLINE` variable from `/etc/galaxy-a6/bootimg.conf`) - it always injects its own, predetermined cmdline into the kernel, regardless of the image's contents. The kernel in this project ignores the cmdline from the bootloader anyway (`CONFIG_CMDLINE_FORCE`). The only reliable way to change the Stage 1 settings without rebuilding the package is editing the file described in this chapter.

The `galaxy-a6-stage1` package has `stage1_config` in the `backup` array of its `PKGBUILD` (chapter [4. The galaxy-a6-stage1 Package](../build-and-install/05-building-linux-system/06-initramfs/04-galaxy-a6-stage1-package.md)), so `pacman` won't overwrite a manual change without a warning - if you ever rebuild and install a new `galaxy-a6-stage1` package, and the file differs from the originally installed version, the new version will land as `/usr/lib/galaxy-a6/stage1/root/stage1_config.pacnew`, and your change will stay in place. If you want to change the default value permanently, for all future images built from your repository, do it a different way: edit `src/initramfs/stage1_config` on your computer and rebuild the `galaxy-a6-stage1` package ([section 3.4](../build-and-install/05-building-linux-system/06-initramfs/03-stage1-configuration.md#34-changing-the-default-values-in-the-package) of the part about Stage 1).

## 4.2. Editing the File on the Phone

Edit the file directly on the phone:

```bash
sudo nano /usr/lib/galaxy-a6/stage1/root/stage1_config
```

Change only the values after the `=` sign, e.g. to disable `telnetd` in Stage 1:

```bash
export INITRAMFS_TELNET_SERVER=0
```

A description of all the variables is in [section 3.2](../build-and-install/05-building-linux-system/06-initramfs/03-stage1-configuration.md#32-overview-of-individual-variables) of the part about Stage 1.

## 4.3. Rebuilding and Writing the Image

Changing the file alone doesn't do anything yet - `boot.img` has to be reassembled and written to the `BOOT` partition by manually calling the updater (editing the file, unlike installing a package, doesn't trigger the `pacman` hook from chapter [4. The pacman Hook](../build-and-install/05-building-linux-system/09-boot-image/04-pacman-hook.md)):

```bash
sudo galaxy-a6-update-bootimg
```

A successful run ends with the message `boot image written to ... and verified`.

> ⚠️ **WARNING!** If writing or verification fails, you'll see the message `DO NOT reboot before this is fixed` - in that case, **don't restart the phone** (see the section [What to Do if the New boot.img Doesn't Work](02-updating-the-system.md#what-to-do-if-the-new-bootimg-doesnt-work) in the chapter about updating the system). Fix the cause and run the script again.

If the write succeeds, restart the phone for the new Stage 1 configuration to take effect.
