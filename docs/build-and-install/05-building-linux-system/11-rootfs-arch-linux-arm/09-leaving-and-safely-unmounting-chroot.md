# 9. Leaving and Safely Unmounting the chroot

## 9.1. Introduction

Configuring and cleaning up the rootfs in the chroot is now finished (chapters [6. System Configuration in the chroot](06-system-configuration-in-chroot.md), [7. Rebuilding the Stage 2 initramfs](07-rebuilding-stage2-initramfs.md), and [8. Removing Unneeded Packages and Files](08-removing-unneeded-packages-and-files.md)). In this chapter, we:

- leave the chroot,
- detach mount propagation and unmount `/proc`, `/sys`, `/dev`, and `/dev/pts`, mounted in section 4.2 of the previous chapter,
- verify that nothing is left of them.

> ⚠️ **WARNING! This chapter carries a real risk to your host, not just to the rootfs!**
>
> The `/proc`, `/sys`, and `/dev` from section 4.2 aren't isolated from your live system - they inherit its mount propagation. Unmounting them with the wrong command (see the warning in section 9.3) can affect the same, real mount points on your host, not just their copies in the chroot. Always give the full path with `$ROOTFS_ROOT_DIR` - the same command without this prefix would unmount the corresponding point on your host directly.

---

## 9.2. Leaving the chroot

```bash
exit
```

This just exits the `chroot` child process - you return to your root session on the host, with `ROOTFS_BUILD_DIR` and `ROOTFS_ROOT_DIR` still available. Verify that you're actually back on the host, not in the rootfs:

```bash
cat /etc/os-release
```

Example output (you'll see your host distribution's own description here, what matters is that it's **not** `Arch Linux ARM`, as in the chroot):

```
root@builder:/home/galaxy-a6-linux/galaxy-a6-linux# cat /etc/os-release
NAME="Arch Linux"
PRETTY_NAME="Arch Linux"
ID=arch
BUILD_ID=rolling
ANSI_COLOR="38;2;23;147;209"
HOME_URL="https://archlinux.org/"
DOCUMENTATION_URL="https://wiki.archlinux.org/"
SUPPORT_URL="https://bbs.archlinux.org/"
BUG_REPORT_URL="https://gitlab.archlinux.org/groups/archlinux/-/issues"
PRIVACY_POLICY_URL="https://terms.archlinux.org/docs/privacy-policy/"
LOGO=archlinux-logo

root@builder:/home/galaxy-a6-linux/galaxy-a6-linux#
```

---

## 9.3. Unmounting the Pseudo-Filesystems

> ⚠️ **WARNING! Never unmount this with `umount -l`/`--lazy`, and don't try to work around `target is busy` in any other way!**
>
> The mounts from section 4.2 of the previous chapter (`/proc`, `/sys`, `/dev`, `/dev/pts`) inherit your host's default `shared` propagation (a typical setting on `systemd` systems) - so they're in the same `shared` group as the corresponding points on **your host's live system**, not just in the chroot. `--rbind` for `/dev` additionally automatically pulls in the host's real `/dev/pts` as a nested mount (you'll see this as two entries for `dev/pts` in `/proc/self/mountinfo` - one pulled in from the host, the other the fresh `devpts` explicitly mounted on top of it in section 4.2; this is normal, not an error).
>
> According to the kernel documentation (`Documentation/filesystems/sharedsubtree.rst`, the *"Unmount semantics"* section), unmounting something under a `shared` mount propagates the same operation to **all the other mounts in that peer group** - meaning also to the host's real `/sys`/`/dev`/`/proc`. A plain `umount` in this situation will return `target is busy` - this protects you from that propagation, it is not an obstacle to work around. `-l`/`--lazy` forces the unmount despite `busy`, **together with propagation to the host** - unmounting, say, `sys/fs/cgroup` this way can genuinely cut off the host's `systemd`/`systemd-udevd` from cgroup access, with a catastrophic effect on your running desktop (`udev` failures, device failures, audio failures - this isn't a theoretical warning, it actually happened while writing this chapter).
>
> Instead, **detach the propagation before unmounting**, by turning all four mounts in the chroot into `private` (not propagating any events in either direction):
>
> ```bash
> mount --make-rprivate "$ROOTFS_ROOT_DIR/proc"
> mount --make-rprivate "$ROOTFS_ROOT_DIR/sys"
> mount --make-rprivate "$ROOTFS_ROOT_DIR/dev"
> ```
>
> `--make-rprivate` (the recursive version of `--make-private`) also covers everything mounted inside - `sys/fs/cgroup` and all the stacked `dev/pts` entries pulled in together with `/dev` and `/sys` (you may have more or fewer of them than in the example below). Verify that the propagation is actually gone before continuing:
>
> ```bash
> grep "rootfs/root/dev \|rootfs/root/dev/pts \|rootfs/root/sys \|rootfs/root/sys/fs/cgroup \|rootfs/root/proc " /proc/self/mountinfo
> ```
>
> Example, correct output (the path depends on where you keep the project):
>
> ```
> root@builder:/home/galaxy-a6-linux/galaxy-a6-linux# grep "rootfs/root/dev \|rootfs/root/dev/pts \|rootfs/root/sys \|rootfs/root/sys/fs/cgroup \|rootfs/root/proc " /proc/self/mountinfo
> 71 44 0:53 / /home/galaxy-a6-linux/galaxy-a6-linux/build/rootfs/root/proc rw,relatime - proc /proc rw
> 375 44 0:27 / /home/galaxy-a6-linux/galaxy-a6-linux/build/rootfs/root/sys rw,nosuid,nodev,noexec,relatime - sysfs sysfs rw
> 387 375 0:31 / /home/galaxy-a6-linux/galaxy-a6-linux/build/rootfs/root/sys/fs/cgroup rw,nosuid,nodev,noexec,relatime - cgroup2 cgroup2 rw,nsdelegate,memory_recursiveprot,memory_hugetlb_accounting
> 695 44 0:9 / /home/galaxy-a6-linux/galaxy-a6-linux/build/rootfs/root/dev rw,nosuid - devtmpfs devtmpfs rw,size=4096k,nr_inodes=4021345,mode=755,inode64,huge=advise
> 697 695 0:29 / /home/galaxy-a6-linux/galaxy-a6-linux/build/rootfs/root/dev/pts rw,nosuid,noexec,relatime - devpts devpts rw,gid=5,mode=600,ptmxmode=000
> 698 697 0:76 / /home/galaxy-a6-linux/galaxy-a6-linux/build/rootfs/root/dev/pts rw,relatime - devpts devpts rw,mode=600,ptmxmode=000
> 699 698 0:67 / /home/galaxy-a6-linux/galaxy-a6-linux/build/rootfs/root/dev/pts rw,relatime - devpts devpts rw,mode=600,ptmxmode=000
> 700 699 0:78 / /home/galaxy-a6-linux/galaxy-a6-linux/build/rootfs/root/dev/pts rw,relatime - devpts devpts rw,mode=600,ptmxmode=000
> 835 700 0:65 / /home/galaxy-a6-linux/galaxy-a6-linux/build/rootfs/root/dev/pts rw,relatime - devpts devpts rw,mode=600,ptmxmode=000
>
> root@builder:/home/galaxy-a6-linux/galaxy-a6-linux#
> ```
>
> For comparison, the same `cgroup2` mount on the host itself (`/sys/fs/cgroup`) **has** a `shared:7` field - it's exactly this difference that protects it from being unmounted together with the copy in the chroot. In the chroot copy (the line with `387`), the `shared:` field is already gone.
>
> None of the listed lines should have `shared:` or `master:` anymore - only then is the unmounting below safe.

```bash
umount -R "$ROOTFS_ROOT_DIR/dev"
umount -R "$ROOTFS_ROOT_DIR/sys"
umount "$ROOTFS_ROOT_DIR/proc"
```

`-R`/`--recursive` unmounts the whole, already privatized subtree with a single command (`dev` together with both `dev/pts` entries, `sys` together with `sys/fs/cgroup`) - safely, without propagation to the host.

---

## 9.4. Verification

```bash
for d in dev proc sys dev/pts; do findmnt "$ROOTFS_ROOT_DIR/$d"; done
```

Example, correct output (i.e. no output at all):

```
root@builder:/home/galaxy-a6-linux/galaxy-a6-linux# for d in dev proc sys dev/pts; do findmnt "$ROOTFS_ROOT_DIR/$d"; done

root@builder:/home/galaxy-a6-linux/galaxy-a6-linux#
```

None of the four calls should return anything - if any of them does, go back to section 9.3, check whether you actually detached the propagation (the `grep` on `/proc/self/mountinfo`) before unmounting, and try again.

**If all four mount points are gone - the rootfs is now ready as a plain directory on your host, with no active mounts. You can move on to building the `rootfs.img` image.**
