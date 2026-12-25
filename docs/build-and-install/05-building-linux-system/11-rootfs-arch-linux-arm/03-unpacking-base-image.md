# 3. Unpacking the Base Image

## 3.1. Introduction

We unpack the base image verified in the previous chapter into a separate subdirectory inside `ROOTFS_BUILD_DIR`, rather than directly into it. This way, the downloaded `ArchLinuxARM-aarch64-latest.tar.gz` together with the `.md5`/`.sig` files stays separate from the unpacked content itself, which we'll keep working with.

> 💡 **Important!**
>
> From this chapter on, the contents of the new subdirectory are, one to one, the future root of your device's filesystem - `ROOTFS_ROOT_DIR/etc` is destined to be `/etc` on the phone, `ROOTFS_ROOT_DIR/usr/bin` is destined to be `/usr/bin`, and so on. Think of it this way when interpreting paths in all the following chapters of this part.

The directory is defined in `env.sh` as `ROOTFS_ROOT_DIR`, nested one level inside `ROOTFS_BUILD_DIR`, the same way `build/initramfs/root/` is nested inside `build/initramfs/`. Create it:

```bash
mkdir -p "$ROOTFS_ROOT_DIR"
```

> ⚠️ **WARNING!**
>
> `ROOTFS_ROOT_DIR` is a variable used from this point on in all the following chapters of this part, including the chroot (chapter [4. Preparing the chroot](04-preparing-chroot.md)) and the eventual removal of the entire working directory after the image is built (chapter [9. Leaving and Safely Unmounting the chroot](09-leaving-and-safely-unmounting-chroot.md)). Load it at the start of every terminal session, together with the other variables, with `source ./env.sh` (section 2.2 of the previous chapter).

---

## 3.2. Unpacking the Archive

> ⚠️ **WARNING! This step requires a root shell, not `sudo` in front of the command!**
>
> The [Arch Linux ARM installation instructions](https://archlinuxarm.org/platforms/armv8/generic) say to extract the base image "as the root user (not via sudo)". They don't explain why, but the archive contains extended attributes and device nodes, which are safest to restore in a root shell. Open one with `sudo -s` as shown below and stay in it for the rest of this chapter. Section 3.3 checks that the extended attributes survived.

Switch to a root session in the current directory (the project's root directory), load the build environment variables and unpack the archive:

```bash
sudo -s
source ./env.sh

bsdtar -xpf "$ROOTFS_BUILD_DIR/$ALARM_TARBALL_NAME" \
    --numeric-owner --xattrs --acls \
    -C "$ROOTFS_ROOT_DIR"
```

> 💡 **Important!** `sudo -s` keeps your current directory, but the root shell may start with a clean environment, so variables set earlier as a regular user can be missing. That's why every root session starts with `source ./env.sh`.

> ⚠️ **WARNING!** The unpacked base image takes up considerably more space than the compressed tarball itself - expect to need on the order of several gigabytes of free space in `ROOTFS_BUILD_DIR` at this stage.

Unpacking the large archive takes a moment and (unlike `wget` in the previous chapter) doesn't print any progress - no output at all while the command runs is completely normal here.

---

## 3.3. Verifying the Unpacked Contents

Still as root, we check the basic directory structure:

```bash
ls "$ROOTFS_ROOT_DIR"
```

Example, correct output of the above command:

```
root@builder:/home/galaxy-a6-linux/galaxy-a6-linux# ls "$ROOTFS_ROOT_DIR"
bin  boot  dev  etc  home  lib  mnt  opt  proc  root  run  sbin  srv  sys  tmp  usr  var

root@builder:/home/galaxy-a6-linux/galaxy-a6-linux#
```

> 💡 **Important!**
>
> Unlike the working directory of the Stage 1 initramfs (see section [1.2. Required Directories](../06-initramfs/01-stage1-directory-structure.md#12-required-directories) in the Stage 1 part), here `/bin`, `/sbin`, and `/lib` are already symbolic links to the corresponding directories in `/usr` - Arch Linux ARM, unlike this project, uses the "UsrMerge" layout. We don't change this - it's already the finished, expected structure of the distribution, and we'll work with it as it is.

Next, we confirm that the extended attributes were indeed preserved - for example `security.capability` on the `newuidmap` binary (part of the `shadow` package, requiring `cap_setuid` to map UIDs when creating user namespaces without root privileges). This is one of only two files in the entire ALARM base image (together with the analogous `newgidmap`) carrying this attribute - unlike some other distributions, `ping` in this particular ALARM tarball does **not** have the capability baked in as a file xattr, so it doesn't work as an example here:

```bash
getfattr -m - -d "$ROOTFS_ROOT_DIR/usr/bin/newuidmap"
```

> ⚠️ **WARNING! Don't skip the `-m -` flag in the above command!**
>
> By default, `getfattr` only prints attributes from the `user.*` namespace (the default pattern is `^user\.`, as its own `man` page confirms) - `security.capability` lives in a completely different namespace (`security.*`), and without `-m -` (which enables all namespaces) it will be silently filtered out, even though it's actually present on the file. Empty output from `getfattr -d` alone (without `-m -`) **says nothing** about whether extended attributes were preserved or not.

Example, correct output of the above command:

```
root@builder:/home/galaxy-a6-linux/galaxy-a6-linux# getfattr -m - -d "$ROOTFS_ROOT_DIR/usr/bin/newuidmap"
getfattr: Removing leading '/' from absolute path names
# file: home/galaxy-a6-linux/galaxy-a6-linux/build/rootfs/root/usr/bin/newuidmap
security.capability=0sAQAAAoAAAAAAAAAAAAAAAAAAAAA=

root@builder:/home/galaxy-a6-linux/galaxy-a6-linux#
```

> ⚠️ **WARNING!** If `getfattr` isn't installed on your distribution, install the `attr` package, as in the dependencies chapter. If the above command **with `-m -`** returns empty output (no `security.capability=...` line), the extended attributes **were indeed not preserved** - check whether you ran `bsdtar` with the flags and in the root session from section 3.2.
>
> If you want to check for yourself which files in the downloaded tarball carry `security.capability` (e.g. after updating ALARM to a newer base image version, where the set of such files could change), you can inspect the archive's pax headers directly, without unpacking it:
>
> ```bash
> python3 -c "
> import tarfile
> t = tarfile.open('$ROOTFS_BUILD_DIR/$ALARM_TARBALL_NAME')
> for m in t:
>     if m.pax_headers.get('SCHILY.xattr.security.capability'):
>         print(m.name)
> "
> ```

---

## 3.4. Checking and Fixing the Root Directory's Owner and Permissions

The ALARM tarball contains its own `./` entry (the archive's root directory) with its own recorded ownership and permissions - `bsdtar --numeric-owner` from section 3.2 restores them literally, overwriting the `ROOTFS_ROOT_DIR` directory you unpacked the archive into with them. Let's check exactly what it overwrote them with:

```bash
stat "$ROOTFS_ROOT_DIR"
```

Example, **incorrect** output of the above command (exactly what you'll run into if you haven't fixed this yet):

```
root@builder:/home/galaxy-a6-linux/galaxy-a6-linux# stat "$ROOTFS_ROOT_DIR"
  File: /home/galaxy-a6-linux/galaxy-a6-linux/build/rootfs/root
  Size: 4096          Blocks: 8          IO Block: 4096   directory
Access: (0555/dr-xr-xr-x)  Uid: ( 1000/   alarm)   Gid: ( 1000/   alarm)
[...]

root@builder:/home/galaxy-a6-linux/galaxy-a6-linux#
```

> 💡 Only the number (`1000`) matters here, not the name in parentheses - `stat` translates the UID/GID into a name via the **host's** `/etc/passwd`, not via anything recorded in the tarball. If your own account on the host also has UID `1000` (a common default for the first user on many distributions), you'll see your own username here, not `alarm` - this doesn't change anything about the problem itself; it's still the same, incorrect UID `1000` inherited from the tarball.

> ⚠️ **WARNING! This is a real, serious problem - don't skip this section!**
>
> The root directory in the ALARM tarball has ownership of `alarm:alarm` (UID/GID `1000`, the base image's default, unprivileged user) baked in, along with `0555` permissions (read and enter, **no write permission even for the owner**). After entering the chroot (chapter [4. Preparing the chroot](04-preparing-chroot.md)), this directory becomes the `/` root as seen from inside - and while `root` inside the chroot does bypass this lack of write permission thanks to its own privileges, tools that check the **ownership** of paths (e.g. `systemd-tmpfiles`, run automatically as a `pacman` hook in chapter [5. Updating the System and Installing Packages in the chroot](05-updating-system-and-installing-packages-in-chroot.md)) refuse to run when they see `/` belonging to a regular user instead of root - reporting masses of `Detected unsafe path transition` and aborting with an error as a result.

We fix this right away, before moving on:

```bash
chown root:root "$ROOTFS_ROOT_DIR"
chmod 0755 "$ROOTFS_ROOT_DIR"
```

Example, correct output verifying the fix:

```
root@builder:/home/galaxy-a6-linux/galaxy-a6-linux# stat "$ROOTFS_ROOT_DIR"
  File: /home/galaxy-a6-linux/galaxy-a6-linux/build/rootfs/root
  Size: 4096          Blocks: 8          IO Block: 4096   directory
Access: (0755/drwxr-xr-x)  Uid: (    0/   root)   Gid: (    0/   root)
[...]

root@builder:/home/galaxy-a6-linux/galaxy-a6-linux#
```

> 💡 If you ran into this only **after** entering the chroot and running `pacman -Syu` (rather than before, as described here), nothing is lost - you can run the same two commands from inside the chroot as well, as `chown root:root /` and `chmod 0755 /` (they physically change the owner and permissions of the same directory on the host), and then manually repeat the failed `systemd-tmpfiles --create` step, to finish what couldn't be created on the first, failed attempt.

**If the directory structure matches section 3.3, `security.capability` is present on `newuidmap`, and the root directory's owner and permissions are now correct (`root:root`, `0755`) - the base image is properly unpacked and ready for preparing the chroot.**
