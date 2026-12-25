# 3. Unpacking the vendor Partition

## 3.1. Working directory

From the project's root directory, create a working directory and move into it:

```bash
mkdir -p build/proprietary-blobs && cd build/proprietary-blobs
```

## 3.2. Extracting the vendor.img.lz4 image from the AP package

The `vendor` partition image we need is in the packed `AP_*.tar.md5` file, downloaded in part [3. Downloading the Stock Firmware](../03-downloading-stock-firmware/01-dependencies.md). Let's check its exact name:

```bash
ls -lh ../../out/stock-firmware/
```

Example, correct output:

```
galaxy-a6-linux@builder:~/galaxy-a6-linux/build/proprietary-blobs$ ls -lh ../../out/stock-firmware/
total 4.2G
-rw-r--r-- 1 galaxy-a6-linux galaxy-a6-linux 3.3G Feb 26  2022 AP_A600FNXXU9CVB1_CL20847361_QB49025693_REV00_user_low_ship_meta_OS10.tar.md5
-rw-r--r-- 1 galaxy-a6-linux galaxy-a6-linux 1.4M Feb 26  2022 BL_A600FNXXU9CVB1_CL20847361_QB49025693_REV00_user_low_ship.tar.md5
-rw-r--r-- 1 galaxy-a6-linux galaxy-a6-linux  25M Feb 26  2022 CP_A600FNXXU9CVB1_CP21644140_CL20847361_QB49025693_REV00_user_low_ship.tar.md5
-rw-r--r-- 1 galaxy-a6-linux galaxy-a6-linux 412M Feb 26  2022 CSC_OMC_OXM_A600FNOXM9CVB1_CL20847361_QB49025693_REV00_user_low_ship.tar.md5
-rw-r--r-- 1 galaxy-a6-linux galaxy-a6-linux 412M Feb 26  2022 HOME_CSC_OMC_OXM_A600FNOXM9CVB1_CL20847361_QB49025693_REV00_user_low_ship.tar.md5

galaxy-a6-linux@builder:~/galaxy-a6-linux/build/proprietary-blobs$
```

Let's check exactly what the `AP_*.tar.md5` file contains (using its specific, full name, without wildcards - if more than one archive starting with `AP_` were in the directory, the command with `*` would expand to several files at once):

```bash
tar tf ../../out/stock-firmware/AP_A600FNXXU9CVB1_CL20847361_QB49025693_REV00_user_low_ship_meta_OS10.tar.md5
```

Example, correct output:

```
galaxy-a6-linux@builder:~/galaxy-a6-linux/build/proprietary-blobs$ tar tf ../../out/stock-firmware/AP_A600FNXXU9CVB1_CL20847361_QB49025693_REV00_user_low_ship_meta_OS10.tar.md5
boot.img.lz4
recovery.img.lz4
system.img.lz4
vendor.img.lz4
userdata.img.lz4
meta-data/
meta-data/fota.zip

galaxy-a6-linux@builder:~/galaxy-a6-linux/build/proprietary-blobs$
```

We're only interested in `vendor.img.lz4` - we extract it, without unpacking the entire archive:

```bash
tar xf ../../out/stock-firmware/AP_A600FNXXU9CVB1_CL20847361_QB49025693_REV00_user_low_ship_meta_OS10.tar.md5 vendor.img.lz4
```

## 3.3. LZ4 decompression

```bash
file vendor.img.lz4
```

Example, correct output:

```
galaxy-a6-linux@builder:~/galaxy-a6-linux/build/proprietary-blobs$ file vendor.img.lz4
vendor.img.lz4: LZ4 compressed data (v1.4+)

galaxy-a6-linux@builder:~/galaxy-a6-linux/build/proprietary-blobs$
```

```bash
unlz4 vendor.img.lz4 vendor.img
```

Example, correct output:

```
galaxy-a6-linux@builder:~/galaxy-a6-linux/build/proprietary-blobs$ unlz4 vendor.img.lz4 vendor.img
vendor.img.lz4                 : decoded 211341472 bytes

galaxy-a6-linux@builder:~/galaxy-a6-linux/build/proprietary-blobs$
```

## 3.4. Converting from the Android sparse image format

```bash
file vendor.img
```

Example, correct output:

```
galaxy-a6-linux@builder:~/galaxy-a6-linux/build/proprietary-blobs$ file vendor.img
vendor.img: Android sparse image, version: 1.0, Total of 153600 4096-byte output blocks in 11 input chunks.

galaxy-a6-linux@builder:~/galaxy-a6-linux/build/proprietary-blobs$
```

> 💡 **Important!** "Android sparse image" is a container format used by Android to store partition images in a space-saving way (empty blocks are not physically written in it) - this is **not** yet an ext4 filesystem image ready for browsing, just its "packed" form. It first has to be converted to a regular, "flat" image using `simg2img`.

```bash
simg2img vendor.img vendor_raw.img
```

```bash
file vendor_raw.img
```

Example, correct output:

```
galaxy-a6-linux@builder:~/galaxy-a6-linux/build/proprietary-blobs$ simg2img vendor.img vendor_raw.img

galaxy-a6-linux@builder:~/galaxy-a6-linux/build/proprietary-blobs$ file vendor_raw.img
vendor_raw.img: Linux rev 1.0 ext2 filesystem data, UUID=177d706a-6727-589c-82e9-5941de8f9ee4, volume name "vendor" (extents) (large files) (huge files)

galaxy-a6-linux@builder:~/galaxy-a6-linux/build/proprietary-blobs$
```

`vendor_raw.img` is now a ready-to-use, regular ext4 filesystem image (shown by `file` as "ext2" - this is just a historical name, the tool doesn't distinguish between ext versions here), which we can browse in the next chapter. Just to be sure, let's check all three files at once:

```bash
ls -lh
```

Example, correct output:

```
galaxy-a6-linux@builder:~/galaxy-a6-linux/build/proprietary-blobs$ ls -lh
total 481M
-rw-r--r-- 1 galaxy-a6-linux galaxy-a6-linux 202M Feb  8  2022 vendor.img
-rw-r--r-- 1 galaxy-a6-linux galaxy-a6-linux 102M Feb  8  2022 vendor.img.lz4
-rw-r--r-- 1 galaxy-a6-linux galaxy-a6-linux 600M Dec  5 22:08  vendor_raw.img

galaxy-a6-linux@builder:~/galaxy-a6-linux/build/proprietary-blobs$
```

> 💡 The size of `vendor_raw.img` (600M) is larger than the actual `vendor` partition from the phone (211 MB after LZ4 decompression, see section 3.3) - this is normal, `simg2img` also recreates all the empty blocks that aren't physically written in the Android sparse image format.

---

**Now that we have the vendor partition image unpacked and ready to browse, let's move on to extracting the WiFi blobs from it.**
