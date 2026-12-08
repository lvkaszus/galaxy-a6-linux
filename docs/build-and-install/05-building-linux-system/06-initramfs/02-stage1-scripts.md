# 2. Stage 1 Scripts

## 2.1. Introduction

Stage 1 consists of three related files, located in the `src/initramfs/` directory in the project repository:

| File              | Role                                                                                                                                                                                                   |
| -------------------| -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| `init`            | **The main initialization script.** The only file the kernel **runs directly** as PID 1 right after unpacking the initramfs. It must sit exactly at the root of the archive (`/init`) and have the executable bit set. |
| `init_functions`  | A library of helper functions (mounting filesystems, logging, USB network configuration, DHCP and telnet handling, unpacking Stage 2, etc.), loaded by `init` with the `. ./init_functions` command. |
| `stage1_config`   | The configuration file (enabling and disabling services, choosing the root partition, Stage 2 image paths), loaded by `init` with the `. ./stage1_config` command. Described in chapter 3.                          |

> 💡 **Important!**
>
> **Why does only `init` have execute permission?** `init_functions` and `stage1_config` aren't run directly, they're only **loaded into the current shell** with the `.` command (equivalent to `source`), which requires only read permission. The only file actually executed (by the kernel) is `init`. The package therefore sets `init` to `0755`, and the other two files to `0644`.

---

## 2.2. What `init` Does

The order of operation of the `init` script:

1. It loads `init_functions` and `stage1_config`, sets `PATH` to `/bin:/sbin` and creates symbolic links to all the BusyBox applets with the `/bin/busybox --install -s /bin` command.
2. `mount_core_filesystems()` mounts `/proc`, `/sys`, `/dev` (`devtmpfs`), `/run`, ConfigFS and `/dev/pts`.
3. `parse_kernel_cmdline()` reads the `rd.stage1.*` parameters from `/proc/cmdline`, which override the settings from `stage1_config` (section 3.3).
4. `initialize_usb_network()`, `start_dhcp_server()` and `start_telnetd()` bring up networking over USB, a DHCP server for a computer connected by cable, and `telnetd` on port 23 (you enable or disable each of these services in the configuration, chapter 3 of this part). `telnetd` starts on every boot, provided the emergency shell is enabled, and gives an `sh` shell **without authentication**.
5. `resolve_root_device()` waits up to 30 seconds for the root partition specified in `INITRAMFS_ROOT_PARTITION`. If it doesn't appear, the emergency shell starts.
6. `e2fsck -p` checks and repairs the root filesystem. Serious errors (exit code mask `4|8|16|32|128`) end in the emergency shell, while minor repairs only produce a warning in the log.
7. The root partition is mounted at `/sysroot` **read-only**, and `boot_stage2_initramfs()` unpacks the Stage 2 image from it (the main one, or the backup if it fails) into RAM and performs `switch_root`. If both images fail, it tries to boot the system without Stage 2 (`plain`), and if that also fails, it starts the emergency shell.

> 💡 **Important! The emergency shell.** When booting stops, `emergency_shell()` prints the current values of the `rd.stage1.*` parameters, the detected root device and the `blkid` result to the console, and then starts `sh` with BusyBox and `e2fsck`, `mke2fs`, `tune2fs`, `debugfs` and `dumpe2fs` for manual repair. If the emergency shell is disabled (`INITRAMFS_EMERGENCY_SHELL=0`), Stage 1 halts the processor instead (`halt_forever()`), and the phone must be force-restarted: hold **Volume Down (-)** and **Power** for 15 seconds.

---

## 2.3. Changing the Scripts

The scripts are plain shell (`sh`) text files, so you can edit them in `src/initramfs/` and build the package again (chapter 5 of this part). You can check their syntax with the `sh -n` command, which executes nothing, only parses the script:

```bash
sh -n src/initramfs/init
sh -n src/initramfs/init_functions
sh -n src/initramfs/stage1_config
```

No output at all means the syntax is correct. After making changes, increase `pkgrel` in `packages/galaxy-a6-stage1/PKGBUILD`, so that `pacman` updates the installed package (section 5.4).

---

**You now know the role of the Stage 1 scripts. The next step is configuration.**
