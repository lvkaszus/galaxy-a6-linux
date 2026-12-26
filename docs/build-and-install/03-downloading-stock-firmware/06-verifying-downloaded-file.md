# 6. Verifying the Downloaded File

## 6.1. Unpacking the Zip (Method 2 Only)

From the project's root directory, go to the working directory (if you used method 1, you're already there from the previous chapter):

```bash
cd build/stock-firmware
```

> 💡 **If you used method 1 (samloader-rs),** there is nothing to unpack. `samloader download` has already saved the five `.tar.md5` archives (BL, AP, CP, CSC, HOME_CSC - see section 4.3), so go straight to section 6.2.

Method 2 (samfw.com) gives you a zip containing the same five `.tar.md5` archives. Check its actual name:

```bash
ls
```

> ⚠️ **WARNING!** If you see more than one `.zip` file (e.g. leftovers from an earlier, interrupted download attempt) - remove the unneeded ones before continuing. `unzip` doesn't merge multiple `*.zip` wildcard matches into a list of archives - the second and every subsequent matched file would be interpreted as a filename filter **inside** the first archive, not as another archive to open.

Example, correct output:

```
galaxy-a6-linux@builder:~/galaxy-a6-linux/build/stock-firmware$ ls
SAMFW.COM_SM-A600FN_XEO_A600FNXXU9CVB1_fac.zip

galaxy-a6-linux@builder:~/galaxy-a6-linux/build/stock-firmware$
```

Unpack it, substituting the real name for `<FILENAME>`:

```bash
unzip <FILENAME>.zip
```

Example, correct output:

```
galaxy-a6-linux@builder:~/galaxy-a6-linux/build/stock-firmware$ unzip SAMFW.COM_SM-A600FN_XEO_A600FNXXU9CVB1_fac.zip
Archive:  SAMFW.COM_SM-A600FN_XEO_A600FNXXU9CVB1_fac.zip
  inflating: BL_A600FNXXU9CVB1_CL20847361_QB49025693_REV00_user_low_ship.tar.md5
  inflating: AP_A600FNXXU9CVB1_CL20847361_QB49025693_REV00_user_low_ship_meta_OS10.tar.md5
  inflating: CP_A600FNXXU9CVB1_CP21644140_CL20847361_QB49025693_REV00_user_low_ship.tar.md5
  inflating: HOME_CSC_OMC_OXM_A600FNOXM9CVB1_CL20847361_QB49025693_REV00_user_low_ship.tar.md5
  inflating: CSC_OMC_OXM_A600FNOXM9CVB1_CL20847361_QB49025693_REV00_user_low_ship.tar.md5

galaxy-a6-linux@builder:~/galaxy-a6-linux/build/stock-firmware$
```

## 6.2. Installing samloader-rs (if You Don't Already Have It)

The `verify-md5` tool from [samloader-rs](https://github.com/topjohnwu/samloader-rs) **works regardless of which of the two methods you used to download the file** - the checksum is embedded in the `.tar.md5` file itself, not in how it was downloaded. If you used method 1, you already have this binary and can skip this section. If you used method 2 (samfw.com), download just the binary:

```bash
URL=$(curl -s https://api.github.com/repos/topjohnwu/samloader-rs/releases/latest | grep -o '"browser_download_url": *"[^"]*linux-x86_64[^"]*"' | grep -o 'https://[^"]*')
curl -sLO "$URL"
unzip "$(basename "$URL")"
chmod +x samloader
```

> 💡 The command above assumes the `linux-x86_64` architecture - if you're using a different platform, swap that part in the first line (see section 4.1).

## 6.3. Checksum Verification

```bash
./samloader verify-md5 *.tar.md5
```

> 💡 Each correct file prints its own `MD5 verification successful` line along with a progress bar - the tool checks the file's actual checksum, not just its stored record, so for larger files (`AP_...`) this genuinely takes a moment.

Example, correct output (all five files):

```
galaxy-a6-linux@builder:~/galaxy-a6-linux/build/stock-firmware$ ./samloader verify-md5 *.tar.md5
AP_A600FNXXU9CVB1_CL20847361_QB49025693_REV00_user_low_ship_meta_OS10.tar.md5 MD5 verification successful
[00:00:03] [████████████████████████████████████████] 3.29 GiB/3.29 GiB (939.72 MiB/s) [00:00:00]
BL_A600FNXXU9CVB1_CL20847361_QB49025693_REV00_user_low_ship.tar.md5 MD5 verification successful
[00:00:00] [████████████████████████████████████████] 1.32 MiB/1.32 MiB (728.24 MiB/s) [00:00:00]
CP_A600FNXXU9CVB1_CP21644140_CL20847361_QB49025693_REV00_user_low_ship.tar.md5 MD5 verification successful
[00:00:00] [████████████████████████████████████████] 24.41 MiB/24.41 MiB (845.25 MiB/s) [00:00:00]
CSC_OMC_OXM_A600FNOXM9CVB1_CL20847361_QB49025693_REV00_user_low_ship.tar.md5 MD5 verification successful
[00:00:00] [████████████████████████████████████████] 411.16 MiB/411.16 MiB (980.53 MiB/s) [00:00:00]
HOME_CSC_OMC_OXM_A600FNOXM9CVB1_CL20847361_QB49025693_REV00_user_low_ship.tar.md5 MD5 verification successful
[00:00:00] [████████████████████████████████████████] 411.14 MiB/411.14 MiB (983.17 MiB/s) [00:00:00]

galaxy-a6-linux@builder:~/galaxy-a6-linux/build/stock-firmware$ echo $?
0
```

And here's what an error looks like, for a file corrupted by a single byte:

```
galaxy-a6-linux@builder:~/galaxy-a6-linux/build/stock-firmware$ ./samloader verify-md5 /tmp/corrupt-test.tar.md5
/tmp/corrupt-test.tar.md5 MD5 verification failed
[00:00:00] [████████████████████████████████████████] 1.32 MiB/1.32 MiB (629.88 MiB/s) [00:00:00]
ERROR: MD5 verification failed for "/tmp/corrupt-test.tar.md5": MD5 verification failed! File is corrupted or modified.

galaxy-a6-linux@builder:~/galaxy-a6-linux/build/stock-firmware$ echo $?
1
```

> ⚠️ **WARNING!** If `verify-md5` reports an error for **any** file - delete the downloaded files (in method 2, the zip as well) and download them again from scratch (in method 1, with the `-f`/`--force` flag). A corrupted `.tar.md5` file won't work for flashing via Heimdall.

## 6.4. Sanity-Checking the Filenames

Finally, a quick glance at the filenames and sizes themselves - do they match what you noted down in Part [2. Device Identification](../02-device-identification.md):

```bash
ls -lh *.tar.md5
```

Example, correct output:

```
galaxy-a6-linux@builder:~/galaxy-a6-linux/build/stock-firmware$ ls -lh *.tar.md5
-rw-r--r-- 1 galaxy-a6-linux galaxy-a6-linux 3.3G Feb 26  2022 AP_A600FNXXU9CVB1_CL20847361_QB49025693_REV00_user_low_ship_meta_OS10.tar.md5
-rw-r--r-- 1 galaxy-a6-linux galaxy-a6-linux 1.4M Feb 26  2022 BL_A600FNXXU9CVB1_CL20847361_QB49025693_REV00_user_low_ship.tar.md5
-rw-r--r-- 1 galaxy-a6-linux galaxy-a6-linux  25M Feb 26  2022 CP_A600FNXXU9CVB1_CP21644140_CL20847361_QB49025693_REV00_user_low_ship.tar.md5
-rw-r--r-- 1 galaxy-a6-linux galaxy-a6-linux 412M Feb 26  2022 CSC_OMC_OXM_A600FNOXM9CVB1_CL20847361_QB49025693_REV00_user_low_ship.tar.md5
-rw-r--r-- 1 galaxy-a6-linux galaxy-a6-linux 412M Feb 26  2022 HOME_CSC_OMC_OXM_A600FNOXM9CVB1_CL20847361_QB49025693_REV00_user_low_ship.tar.md5

galaxy-a6-linux@builder:~/galaxy-a6-linux/build/stock-firmware$
```

> 💡 The date shows only year-month-day, without a time - this is standard `ls -l` behavior for files older than about half a year (and this firmware is already a few years old). This doesn't mean anything is wrong, `ls` just switches format for older files.

Check that:

- each name contains your model number (e.g. `A600FN`),
- the `AP_...` and `BL_...` files have a PDA number matching what `check-update` returned, or what was visible on samfw.com,
- the `CSC_...`/`HOME_CSC_...` file exists and has a reasonable size (hundreds of MB, not a few KB - a file that's too small means an interrupted/corrupted download).

---

**The firmware is downloaded and verified. The last step - let's secure it together with the rest of this project's output files.**
