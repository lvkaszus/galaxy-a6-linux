# 4. The pacman Hook

## 4.1. Introduction

A **hook** is a file in `/usr/share/libalpm/hooks/` that tells the package manager: "when one of these files changes, run this command". Thanks to the hook, you don't have to remember to build the boot image yourself. All you need to do is install or update the kernel (or any other image component), and `pacman` will build and write a new `boot.img` on its own.

The hook lives in the repository at `src/bootimg/90-galaxy-a6-bootimg.hook` and reaches the system with the `galaxy-a6-bootimg` package.

---

## 4.2. The Hook File

```ini
[Trigger]
Type = Path
Operation = Install
Operation = Upgrade
Target = usr/lib/modules/*/vmlinuz
Target = usr/lib/modules/*/dtb/exynos/exynos7870-a6lte.dtb
Target = usr/lib/galaxy-a6/stage1/*
Target = usr/lib/galaxy-a6/bin/*
Target = etc/galaxy-a6/bootimg.conf

[Action]
Description = Building the boot image of the Galaxy A6...
When = PostTransaction
Exec = /usr/bin/galaxy-a6-update-bootimg
```

| Fragment                                  | What it means                                                                                                                                                                  |
| -------------------------------------------| -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| `Type = Path`                             | The hook reacts to changes in **files** (not to the installation of a specific package).                                                                                                  |
| `Operation = Install` and `Upgrade`         | Run after installation and after upgrade. Removing a package does not trigger the hook.                                                                                              |
| `Target = ...`                            | Paths **without a leading `/`**, with `*` wildcards. The first two are the kernel and the DTB, the third is the Stage 1 tree, the fourth is the tools (`dtbtool-exynos`, `mkbootimg`), and the last is the image configuration. A change to any of these files means the image has to be rebuilt. |
| `When = PostTransaction`                  | Run **after the whole transaction finishes**, i.e. once all packages from a single `pacman` command are already installed. This way, when several packages are installed at once, the hook runs **once**, not after every package. |
| `Exec = /usr/bin/galaxy-a6-update-bootimg` | The command to run: the script from chapter 3 of this part (without `--no-flash`, so on the phone it also writes the `BOOT` partition).                                                           |

> 💡 **Important!** `pacman` runs hooks **alphabetically by file name** (without the `.hook` extension). The project's `90-galaxy-a6-bootimg` hook therefore runs after hooks with lower numbers (e.g. `60-depmod`), but **before** `90-mkinitcpio-install`, which builds the Stage 2 initramfs. The order of these two doesn't matter: the boot image only contains Stage 1, while Stage 2 lives in `/boot` on the root filesystem and is only loaded by Stage 1 during boot.

---

## 4.3. What Happens During Package Installation

When you run `pacman -U` with a kernel package in the chroot (during the rootfs build) or on the phone, `pacman` does the following in order: it installs the package's files (including `vmlinuz` and the DTB, which match the hook's `Target`), and once the transaction finishes, it runs the hooks (including `mkinitcpio`, which builds the Stage 2 initramfs in `/boot/`, and the project's hook), of which the latter builds `/boot/galaxy-a6-boot.img` and, on the phone, writes it to the `BOOT` partition. In `pacman`'s messages, you'll see at this point the description from the `Description` field: `Building the boot image of the Galaxy A6...`, followed by the script's messages with the `galaxy-a6-bootimg:` prefix (section 3.4).

> ⚠️ **WARNING!** If the hook (i.e. the script) fails, `pacman` will show a warning about the failed hook, but the packages **remain installed**. Read the script's message: if it contains `DO NOT reboot before this is fixed`, do not reboot the phone (section 3.3).

---

**You now know the whole mechanism. Time to build the package that delivers it.**
