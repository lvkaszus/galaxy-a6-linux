# 6. Preparing the Output Files

## 6.1. Copying files to out/

As with all other parts of this documentation, the verified output files go to the `out/` directory - in this case to a new `out/proprietary-blobs/` subdirectory. We're still in `build/proprietary-blobs/` (from the previous chapters):

```bash
mkdir -p ../../out/proprietary-blobs

cp -p extracted/brcmfmac43456-sdio.bin extracted/brcmfmac43456-sdio.clm_blob extracted/brcmfmac43456-sdio.txt extracted/BCM4345C5.hcd ../../out/proprietary-blobs/
```

> 💡 **Important!** We're only copying the four files that have already been renamed (sections 4.5 and 5.3) - not the entire `extracted/` directory, which still contains the original files under the names `bcmdhd_*`/`bcm4345C5_*`, not needed in the rest of the documentation.

> 💡 These commands produce no output when executed successfully.

## 6.2. Verification

```bash
ls -lh ../../out/proprietary-blobs/
```

Example, correct output:

```
galaxy-a6-linux@builder:~/galaxy-a6-linux/build/proprietary-blobs$ ls -lh ../../out/proprietary-blobs/
total 616K
-rw-r--r-- 1 galaxy-a6-linux galaxy-a6-linux  41K Dec  5 22:12 BCM4345C5.hcd
-rw-r--r-- 1 galaxy-a6-linux galaxy-a6-linux 560K Dec  5 22:11 brcmfmac43456-sdio.bin
-rw-r--r-- 1 galaxy-a6-linux galaxy-a6-linux 6.4K Dec  5 22:11 brcmfmac43456-sdio.clm_blob
-rw-r--r-- 1 galaxy-a6-linux galaxy-a6-linux 2.6K Dec  5 22:11 brcmfmac43456-sdio.txt

galaxy-a6-linux@builder:~/galaxy-a6-linux/build/proprietary-blobs$
```

Check that you see all four files with reasonable sizes, matching what you saw in chapters 4 and 5.

---

**The WiFi and Bluetooth blobs are now safely extracted and saved in `out/proprietary-blobs/`. They will be used later, when building the `rootfs.img` image in part [5. Building the Linux System](../05-building-linux-system/01-build-environment-setup/01-build-tools-and-variables.md) - they will go into the `/lib/firmware/brcm/` directory in the target Linux system's filesystem.**
