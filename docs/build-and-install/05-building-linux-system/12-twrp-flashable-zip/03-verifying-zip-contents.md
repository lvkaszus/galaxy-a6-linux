# 3. Verifying the Zip Contents

## 3.1. File Contents and Sizes in the Zip

```bash
unzip -l galaxy-a6-rootfs-flash.zip
```

Example, correct output:

```
galaxy-a6-linux@builder:~/galaxy-a6-linux/build/images$ unzip -l galaxy-a6-rootfs-flash.zip
Archive:  galaxy-a6-rootfs-flash.zip
  Length      Date    Time    Name
---------  ---------- -----   ----
397212817  2026-12-06 23:00   rootfs.img.gz
       11  2026-12-06 23:00   rootfs.img.size
       77  2026-12-06 23:00   rootfs.img.sha256
        0  2026-12-06 23:00   META-INF/
        0  2026-12-06 23:00   META-INF/com/
        0  2026-12-06 23:00   META-INF/com/google/
        0  2026-12-06 23:00   META-INF/com/google/android/
      146  2026-12-06 23:00   META-INF/com/google/android/updater-script
     3842  2026-12-06 23:00   META-INF/com/google/android/update-binary
---------                     -------
397216893                     9 files

galaxy-a6-linux@builder:~/galaxy-a6-linux/build/images$
```

Check that:

- `rootfs.img.gz` has exactly the same size (`Length`) as the `rootfs.img.gz` from section 1.6,
- all nine files are on the list (`rootfs.img.gz`, `rootfs.img.size`, `rootfs.img.sha256`, the four `META-INF/...` directories, and two files at the end).

## 3.2. rootfs.img.gz Without Additional Compression

```bash
unzip -lv galaxy-a6-rootfs-flash.zip | grep rootfs.img
```

Example, correct output:

```
galaxy-a6-linux@builder:~/galaxy-a6-linux/build/images$ unzip -lv galaxy-a6-rootfs-flash.zip | grep rootfs.img
397212817  Stored 397212817   0% 2026-12-06 23:00 54706e2c  rootfs.img.gz
      11  Stored       11   0% 2026-12-06 23:00 b3ee71e4  rootfs.img.size
      77  Stored       77   0% 2026-12-06 23:00 df8f8658  rootfs.img.sha256

galaxy-a6-linux@builder:~/galaxy-a6-linux/build/images$
```

> ⚠️ **WARNING!** If you see `Defl:N` instead of `Stored` for `rootfs.img.gz`, something went wrong in section 2.1 (the zip was added without the `-0` flag) - this isn't a critical error by itself (`unzip -p` correctly unpacks `Defl:N` too), but it means an unnecessary, second layer of compression was applied on top of an already compressed file, with no benefit. You can fix this, but you don't have to - there's no risk of writing unreadable data onto the partition, because `update-binary` reads the file through `gunzip` anyway.

## 3.3. Size of the Whole Zip

```bash
ls -lh galaxy-a6-rootfs-flash.zip
```

Example, correct output:

```
galaxy-a6-linux@builder:~/galaxy-a6-linux/build/images$ ls -lh galaxy-a6-rootfs-flash.zip
-rw-r--r-- 1 galaxy-a6-linux galaxy-a6-linux 379M Dec  6 23:00 galaxy-a6-rootfs-flash.zip
galaxy-a6-linux@builder:~/galaxy-a6-linux/build/images$
```

> 💡 Under 2 GiB (see the warning in section 1.1 about the `adb sideload` limit) - usually with a large margin, thanks to the compression from section 1.6. If your result is closer to this limit, see the note in section 1.6.

---

**The zip is verified and ready. The last step - we copy it to the output files, together with the rest of this project's output files.**
