#!/bin/bash


# =============================================================================
# Linux for Samsung Galaxy A6 2018 - Build Environment Variables
# =============================================================================
#
# Source this file instead of re-exporting the same variables by hand in
# every terminal session, including each root session opened while building
# the rootfs:
#
#   source ./env.sh
#
# PROJECT_ROOT is derived from this file's location, so it does not depend
# on the current directory.
#
# This file only sets variables and does not create any files or directories,
# so it is safe to source in a root session without leaving root-owned
# files behind.
#
# =============================================================================


PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"


# =============================================
# Environment Variables
# =============================================

# Build environment (chapter 1 of the build environment setup part)

# Working directory for makepkg (absolute, see chapter 1: makepkg changes
# into the package's own directory before using these paths)
export BUILDDIR="$PROJECT_ROOT/build/pacman"
export PKGDEST="$PROJECT_ROOT/out/pacman"

# Package extension, makepkg on non-Arch distributions may fall back to
# .pkg.tar.gz (requires zstd)
export PKGEXT=".pkg.tar.zst"


# Linux kernel (chapter 2 of the "Building the Linux System" part)

export ARCH=arm64
export CROSS_COMPILE=aarch64-linux-gnu-

# User and host shown in `uname -a` and /proc/version
export KBUILD_BUILD_USER=galaxy-a6-linux
export KBUILD_BUILD_HOST=builder

# Empty, so the kernel version does not get a "-dirty" suffix
export LOCALVERSION=""


# Arch Linux ARM rootfs (chapter 11 of the same part)

export ALARM_TARBALL_URL="http://os.archlinuxarm.org/os/ArchLinuxARM-aarch64-latest.tar.gz"
ALARM_TARBALL_NAME="$(basename "$ALARM_TARBALL_URL")"
export ALARM_TARBALL_NAME
export ALARM_SIGNING_KEY="68B3537F39A313B3E574D06777193F152BDBE6A6"

export ROOTFS_BUILD_DIR="$PROJECT_ROOT/build/rootfs"
export ROOTFS_ROOT_DIR="$ROOTFS_BUILD_DIR/root"

# ext4 label of the root filesystem, must match what the initramfs looks for
export ROOTFS_LABEL="linux-rootfs"

# Size of the rootfs.img image in MiB. Adjust to your actual `du` result
# (see chapter 10, section 10.3 of the Arch Linux ARM rootfs part)
export ROOTFS_IMG_SIZE_MB=3072

export ROOTFS_IMG_PATH="$ROOTFS_BUILD_DIR/rootfs.img"
export E2FSPROGS_DIR="$PROJECT_ROOT/build/e2fsprogs-host/usr/lib/galaxy-a6/stage1/root/sbin"
