# 2. Fetching and Verifying the Arch Linux ARM Base Image

## 2.1. Introduction

Unlike the kernel, BusyBox, or e2fsprogs, the Arch Linux ARM (ALARM) base image **is not tracked as a git submodule of this project** - it's a ready-made `tar.gz` package, rebuilt daily by the ALARM project, downloaded directly from their server on every rootfs build. No particular tag or commit matters here to pin - we're always interested in whatever the newest version happens to be on a given day.

> ⚠️ **WARNING!**
>
> The `os.archlinuxarm.org` server, from which we download the base image, only serves it over `http://`, not `https://` - this server's TLS certificate doesn't cover this domain. This isn't an oversight on our part; the official ALARM download page is the same way. This isn't a security problem in practice, provided you actually perform the checksum or GPG signature verification described in sections 2.4 and 2.5 of this chapter - it's those, not the connection itself, that guarantee the downloaded file is what it claims to be.

## 2.2. Environment Variables

The following variables will be used in this and all subsequent chapters of this part about building the rootfs - set them once, at the start of the terminal session you're working in:

> 💡 Reminder: make sure you're in the project's root directory - all paths in this and the following chapters of this part are given relative to it, just like in the rest of this documentation.

```bash
# URL of the official Arch Linux ARM generic AArch64 base image
export ALARM_TARBALL_URL="http://os.archlinuxarm.org/os/ArchLinuxARM-aarch64-latest.tar.gz"

# Local filename, kept identical to the remote one on purpose
export ALARM_TARBALL_NAME="$(basename "$ALARM_TARBALL_URL")"

# GPG key ID used by the Arch Linux ARM project to sign both packages and base images
export ALARM_SIGNING_KEY="68B3537F39A313B3E574D06777193F152BDBE6A6"

# Working directory for the whole rootfs build process, relative to the project's root directory
export ROOTFS_BUILD_DIR="build/rootfs"

# ext4 label of the root filesystem, must match what the initramfs looks for (LABEL=linux-rootfs by default)
export ROOTFS_LABEL="linux-rootfs"

mkdir -p "$ROOTFS_BUILD_DIR"
```

> ⚠️ **WARNING!**
>
> `ROOTFS_LABEL` must match what your initramfs actually looks for when mounting the root filesystem (`resolve_root_device()`, `LABEL=linux-rootfs` by default) - if you changed this setting for your own build, adjust this variable instead of copying the value from this documentation without checking. This single variable is used in two places, separated by several chapters: in `/etc/fstab` inside the chroot (chapter [6. System Configuration in the chroot](06-system-configuration-in-chroot.md)) and when actually creating the filesystem of the `rootfs.img` image (chapter [10. Building the rootfs.img Image](10-building-rootfs-img.md)) - both values must match, or the initramfs won't find the partition at boot.
>
> Since `ROOTFS_LABEL` is exported on the host **before** entering the chroot (chapter [4. Preparing the chroot](04-preparing-chroot.md)), it's automatically inherited by the chroot session - `chroot "$ROOTFS_ROOT_DIR" /bin/bash` is an ordinary `exec`, which carries over the entire previously exported environment of the calling process. You don't need to set it again after entering the chroot.

> 💡 **Important!**
>
> `ROOTFS_BUILD_DIR` is the directory where we're about to unpack the base image, and in the following chapters we'll chroot into it and configure the system there. This is **not** the same as the `out/` directory known from the parts about the kernel, BusyBox, or e2fsprogs - that's where only the final, finished output files go (see chapter [11. Preparing the Output Files](11-preparing-output-files.md) at the end of this part). `build/rootfs` is a fully working directory, which during the process will contain, among other things, the host's `/proc`, `/sys`, and `/dev` mounted into it (see chapter [4. Preparing the chroot](04-preparing-chroot.md)) - and which we'll safely remove at the very end of the whole process.
>
> The variable holds a **relative** path - exactly like the `build/...` paths used in the rest of this documentation. We stay in the project's root directory throughout this chapter (see section 2.3) and return to it with an explicit `cd` at the end of chapter [3. Unpacking the Base Image](03-unpacking-base-image.md), instead of switching into `ROOTFS_BUILD_DIR` and staying there for longer.

---

## 2.3. Downloading the Base Image and Verification Files

We download three files - the base image itself, the MD5 sum file, and the GPG signature file - straight into the working directory, without changing the current directory:

```bash
wget -P "$ROOTFS_BUILD_DIR" "$ALARM_TARBALL_URL"
wget -P "$ROOTFS_BUILD_DIR" "$ALARM_TARBALL_URL.md5"
wget -P "$ROOTFS_BUILD_DIR" "$ALARM_TARBALL_URL.sig"
```

Example, correct output of downloading the image itself (the `.md5` and `.sig` files are negligibly small; downloading them looks the same in the logs):

```
galaxy-a6-linux@builder:~/galaxy-a6-linux$ wget -P "$ROOTFS_BUILD_DIR" "$ALARM_TARBALL_URL"
--2026-11-08 12:00:00--  http://os.archlinuxarm.org/os/ArchLinuxARM-aarch64-latest.tar.gz
Resolving os.archlinuxarm.org (os.archlinuxarm.org)... 136.243.53.16
Connecting to os.archlinuxarm.org (os.archlinuxarm.org)|136.243.53.16|:80... connected.
HTTP request sent, awaiting response... 200 OK
Length: 581203245 (554M) [application/x-gzip]
Saving to: 'ArchLinuxARM-aarch64-latest.tar.gz'

ArchLinuxARM-aarch64-latest.tar.gz    100%[=========================================>] 554.37M  18.2MB/s    in 32s

2026-11-08 12:00:32 (17.3 MB/s) - 'ArchLinuxARM-aarch64-latest.tar.gz' saved [581203245/581203245]

galaxy-a6-linux@builder:~/galaxy-a6-linux$
```

> 💡 The exact file size changes from day to day with each new rebuild of the image on the ALARM project's side - the value above is just an example, don't expect an identical byte count on your end.

---

## 2.4. Verifying the MD5 Checksum

Still in the project's root directory, we reference the downloaded files through `$ROOTFS_BUILD_DIR`:

```bash
md5sum "$ROOTFS_BUILD_DIR/$ALARM_TARBALL_NAME"
cat "$ROOTFS_BUILD_DIR/$ALARM_TARBALL_NAME.md5"
```

> ⚠️ **WARNING!**
>
> We don't use `md5sum -c` here. This variant only works correctly when the file name recorded inside `ArchLinuxARM-aarch64-latest.tar.gz.md5` exactly matches the file's path on disk, and the exact format of this file (just the sum, or the sum together with the file name) isn't assumed here. Instead, we compare both printed values **visually** - this approach works regardless of the internal format of the `.md5` file.

Example, correct output:

```
galaxy-a6-linux@builder:~/galaxy-a6-linux$ md5sum "$ROOTFS_BUILD_DIR/$ALARM_TARBALL_NAME"
a1b2c3d4e5f6a1b2c3d4e5f6a1b2c3d4  build/rootfs/ArchLinuxARM-aarch64-latest.tar.gz

galaxy-a6-linux@builder:~/galaxy-a6-linux$ cat "$ROOTFS_BUILD_DIR/$ALARM_TARBALL_NAME.md5"
a1b2c3d4e5f6a1b2c3d4e5f6a1b2c3d4  ArchLinuxARM-aarch64-latest.tar.gz

galaxy-a6-linux@builder:~/galaxy-a6-linux$
```

> 💡 Only the checksum string itself on the left matters here - the path or file name printed after it (`build/rootfs/ArchLinuxARM-aarch64-latest.tar.gz` in the first command, `ArchLinuxARM-aarch64-latest.tar.gz` in the second) naturally differs, because `md5sum` prints exactly the path it was given, and the `.md5` file has its own baked in. This is another reason we compare the sums visually rather than through `md5sum -c`.

> ⚠️ **WARNING!** If the two checksum values differ, **don't move on**. Delete the downloaded file and download it again from scratch - if the mismatch happens again, don't continue the build with this file, and check your connection and the URL in the `ALARM_TARBALL_URL` variable.

---

## 2.5. [OPTIONAL] Verifying the GPG Signature

The MD5 checksum from the previous section only protects against accidental file corruption during transfer - not against a deliberate swap of the file together with its checksum (e.g. in a server compromise or a man-in-the-middle attack on the unsecured `http://`). A stronger guarantee comes from verifying the cryptographic GPG signature, with which the ALARM project signs the image using the same key as its packages.

Import the ALARM project's key (if you don't already have it in your keyring from earlier work with Arch Linux ARM packages):

```bash
gpg --keyserver keyserver.ubuntu.com --recv-keys "$ALARM_SIGNING_KEY"
```

Then verify the signature:

```bash
gpg --verify "$ROOTFS_BUILD_DIR/$ALARM_TARBALL_NAME.sig" "$ROOTFS_BUILD_DIR/$ALARM_TARBALL_NAME"
```

Example, correct output of the above command:

```
galaxy-a6-linux@builder:~/galaxy-a6-linux$ gpg --verify build/rootfs/ArchLinuxARM-aarch64-latest.tar.gz.sig build/rootfs/ArchLinuxARM-aarch64-latest.tar.gz
gpg: Signature made Wed Aug  5 14:41:42 2026 CEST
gpg:                using RSA key 68B3537F39A313B3E574D06777193F152BDBE6A6
gpg: Good signature from "Arch Linux ARM Build System <builder@archlinuxarm.org>" [unknown]
gpg: WARNING: This key is not certified with a trusted signature!
gpg:          There is no indication that the signature belongs to the owner.
Primary key fingerprint: 68B3 537F 39A3 13B3 E574  D067 7719 3F15 2BDB E6A6

galaxy-a6-linux@builder:~/galaxy-a6-linux$
```

> 💡 **Important!**
>
> The message `WARNING: This key is not certified with a trusted signature!` is **expected here and is not an error** - it only means you haven't signed this key with your own, trusted key (i.e. you haven't personally built a "web of trust" around it), not that the signature itself is invalid. What matters is the `Good signature from...` line, and that the printed fingerprint matches the value of the `ALARM_SIGNING_KEY` variable set in section 2.2. If you want to get rid of this warning for the future, you can locally sign this key with your own (`gpg --lsign-key "$ALARM_SIGNING_KEY"`) - but that's just a matter of convenience, it doesn't affect the verification itself.

> ⚠️ **WARNING!** If you get `BAD signature`, stop here - **don't unpack or use this file**. This means the file doesn't match the signature, regardless of whether the MD5 checksum from section 2.4 matched or not.

**If the MD5 checksum matches (section 2.4), optionally additionally confirmed by a good GPG signature (section 2.5) - the downloaded base image is verified and ready to be unpacked.**
