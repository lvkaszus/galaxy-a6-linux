# 2. Building the Zip

## 2.1. Adding rootfs.img.gz Without Additional Compression

We add `rootfs.img.gz` (together with `rootfs.img.size` and `rootfs.img.sha256` from the previous chapter) to a new zip, with the `-0` flag (no additional compression):

```bash
zip -0 -X galaxy-a6-rootfs-flash.zip rootfs.img.gz rootfs.img.size rootfs.img.sha256
```

> 💡 **Why no additional compression?**
>
> `rootfs.img.gz` is already compressed with `gzip` (section 1.6) - trying to compress it again with `zip` would accomplish nothing (the data is already dense), and would additionally introduce a second layer of compression that `update-binary` would have to unpack on the phone, before even reaching the actual `gunzip`. The `-0` flag is simply unnecessary overhead avoided.
>
> The `-X` flag skips extra Unix metadata (owner, permissions) - not needed here, and `zip` stores it by default.

Example, correct output:

```
galaxy-a6-linux@builder:~/galaxy-a6-linux/build/images$ zip -0 -X galaxy-a6-rootfs-flash.zip rootfs.img.gz rootfs.img.size rootfs.img.sha256
  adding: rootfs.img.gz (stored 0%)
  adding: rootfs.img.size (stored 0%)
  adding: rootfs.img.sha256 (stored 0%)

galaxy-a6-linux@builder:~/galaxy-a6-linux/build/images$
```

> 💡 `(stored 0%)` for each file confirms that nothing was compressed - exactly as intended.

## 2.2. Adding the Flashing Script

We copy `META-INF/` from `src/twrp-zip/` in the project's repository into the working directory, and add it to the same zip:

```bash
cp -r ../../src/twrp-zip/META-INF .
zip -X -r galaxy-a6-rootfs-flash.zip META-INF
```

Example, correct output:

```
galaxy-a6-linux@builder:~/galaxy-a6-linux/build/images$ cp -r ../../src/twrp-zip/META-INF .

galaxy-a6-linux@builder:~/galaxy-a6-linux/build/images$ zip -X -r galaxy-a6-rootfs-flash.zip META-INF
  adding: META-INF/ (stored 0%)
  adding: META-INF/com/ (stored 0%)
  adding: META-INF/com/google/ (stored 0%)
  adding: META-INF/com/google/android/ (stored 0%)
  adding: META-INF/com/google/android/updater-script (deflated 9%)
  adding: META-INF/com/google/android/update-binary (deflated 56%)

galaxy-a6-linux@builder:~/galaxy-a6-linux/build/images$
```

> 💡 This time you see `deflated`, not `stored` - `update-binary` and `updater-script` are small text files that TWRP has to load entirely into memory before executing anyway (it doesn't stream them onto any partition) - compression here does no harm, and there's no reason to disable it the way we did for `rootfs.img`.

---

**The zip is now built. Before flashing it onto the phone, let's verify its contents - in particular, that `rootfs.img.gz` really made it into the archive without additional compression.**
