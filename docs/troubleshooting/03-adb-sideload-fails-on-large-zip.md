# 3. `adb sideload` Fails Right Away on a Large Zip

## 3.1. Symptom

You send the zip with `adb sideload` (section [4.7. Sending the Zip](../build-and-install/06-flashing-the-system/04-flashing-system-to-userdata-partition.md) of the flashing part), and the command ends at once, without any error message that would say what went wrong. All you see is:

```
Total xfer: 0.00x
```

Nothing is written to the log on the phone's side either.

---

## 3.2. Cause

Older builds of `minadbd`, the ADB daemon that recovery uses in sideload mode, keep the file size in a signed 32-bit number. Anything above `2147483647` bytes (2 GiB) doesn't fit in it, so the transfer breaks off at the very start. The limit applies to the **zip file**, not to the `rootfs.img` image inside it.

---

## 3.3. What to Do

1. Check the size of the zip on the computer:

    ```bash
    ls -lh out/images/galaxy-a6-rootfs-flash.zip
    ```

    If it is 2 GiB or more, this is the cause.

2. The zip is mostly the compressed `rootfs.img.gz`, so its size depends on how much data is in the image, not on the size you chose for the image. For example, a 4096 MiB image with a graphical environment came out at 866M after `gzip`. Make sure the zip was built with the compressed image, as described in section [1.6. Compressing rootfs.img](../build-and-install/05-building-linux-system/12-twrp-flashable-zip/01-preparing-files.md#16-compressing-rootfsimg), and not with the raw `rootfs.img`.

3. If the compressed image is still too large, remove packages you don't need in the rootfs part (chapter [8. Removing Unneeded Packages and Files](../build-and-install/05-building-linux-system/11-rootfs-arch-linux-arm/08-removing-unneeded-packages-and-files.md)), then build the image and the zip again.

More about this limit is in the warning in section [1.1](../build-and-install/05-building-linux-system/12-twrp-flashable-zip/01-preparing-files.md) of the chapter about the TWRP flashable zip.
