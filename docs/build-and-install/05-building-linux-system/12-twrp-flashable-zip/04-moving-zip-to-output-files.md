# 4. Moving the Zip to the Output Files

## 4.1. Copying the Zip

```bash
cp -p galaxy-a6-rootfs-flash.zip ../../out/images/galaxy-a6-rootfs-flash.zip
```

> 💡 Just like in chapter [11. Arch Linux ARM Rootfs](../11-rootfs-arch-linux-arm/01-rootfs-build-dependencies.md) - the `-p` flag preserves the owner, permissions, and timestamp. You performed this entire part as a regular user (not root), so this matters less here than it did for `rootfs.img`, but we keep the same convention for consistency.

## 4.2. Verification

```bash
ls -lh ../../out/images/
```

Example, correct output:

```
galaxy-a6-linux@builder:~/galaxy-a6-linux/build/images$ ls -lh ../../out/images/
total 1.5G
-rw-r--r-- 1 galaxy-a6-linux galaxy-a6-linux  24M Dec  6 22:42 boot.img
-rw-r--r-- 1 galaxy-a6-linux galaxy-a6-linux 379M Dec  6 23:00 galaxy-a6-rootfs-flash.zip
-rw-r--r-- 1 galaxy-a6-linux galaxy-a6-linux 3.0G Dec  6 22:41 rootfs.img
galaxy-a6-linux@builder:~/galaxy-a6-linux/build/images$
```

---

**`galaxy-a6-rootfs-flash.zip` is ready in `out/images/`. Flash it onto the phone through TWRP, like any other flashable zip, e.g. via ADB Sideload - a detailed description of the flashing process itself (together with `boot.img` and the first boot) is found later in this documentation.**
