# 4. Method 1: samloader-rs

> 💡 If you chose method 2 (samfw.com) instead, skip ahead to the corresponding section - this one only covers the `samloader-rs` method.

## 4.1. Installation

From the project's root directory, create a working directory and move into it:

```bash
mkdir -p build/stock-firmware
cd build/stock-firmware
```

[samloader-rs](https://github.com/topjohnwu/samloader-rs) provides ready-made binaries on its [Releases](https://github.com/topjohnwu/samloader-rs/releases) page - for Linux (x86_64 and aarch64), macOS, and Windows. The filename includes the version number (e.g. `samloader-v2.2.0-linux-x86_64.zip`), so instead of hardcoding it (and having to update this command with every new release), we ask the GitHub API for the URL of the latest release for your architecture:

```bash
URL=$(curl -s https://api.github.com/repos/topjohnwu/samloader-rs/releases/latest | grep -o '"browser_download_url": *"[^"]*linux-x86_64[^"]*"' | grep -o 'https://[^"]*')
curl -sLO "$URL"
unzip "$(basename "$URL")"
chmod +x samloader
./samloader --version
```

> 💡 The command above assumes the `linux-x86_64` architecture - if you're using a different platform (e.g. `linux-aarch64`, `macos-universal`), swap that part in the first line.

Example, correct output:

```
[galaxy-a6-linux@builder build/stock-firmware]$ URL=$(curl -s https://api.github.com/repos/topjohnwu/samloader-rs/releases/latest | grep -o '"browser_download_url": *"[^"]*linux-x86_64[^"]*"' | grep -o 'https://[^"]*')

[galaxy-a6-linux@builder build/stock-firmware]$ curl -sLO "$URL"

[galaxy-a6-linux@builder build/stock-firmware]$ unzip "$(basename "$URL")"
Archive:  samloader-v2.2.0-linux-x86_64.zip
  inflating: samloader

[galaxy-a6-linux@builder build/stock-firmware]$ chmod +x samloader

[galaxy-a6-linux@builder build/stock-firmware]$ ./samloader --version
samloader 2.2.0

[galaxy-a6-linux@builder build/stock-firmware]$
```

> 💡 **Important!** Unlike the original, Python-based `samloader`, this version **doesn't require providing an IMEI or serial number** - Samsung's servers identify the request solely by model and region.

## 4.2. Checking the Available Version

With the model and CSC from Part [2. Device Identification](../02-device-identification.md), check which firmware version is currently available:

```bash
./samloader check-update -m SM-A600FN -r <YOUR_CSC>
```

Example, correct output (CSC `XEO`, Poland):

```
[galaxy-a6-linux@builder build/stock-firmware]$ ./samloader check-update -m SM-A600FN -r XEO
A600FNXXU9CVB1/A600FNOXM9CVB1/A600FNXXU9CVB1/A600FNXXU9CVB1

[galaxy-a6-linux@builder build/stock-firmware]$
```

The four fields separated by `/` are, in order: PDA version, CSC version, PDA version (again), PDA version (again) - this is the exact same string you'll provide in the download step (section 4.3).

> ⚠️ **WARNING! What if you get a `Failed to parse history.xml` error?**
>
> ```
> thread 'main' (...) panicked at fus/src/fusclient.rs:...:
> Failed to parse history.xml
> ```
>
> This isn't a bug in the tool itself - it means Samsung's servers no longer have any firmware history for **this specific combination** of model and CSC. The Samsung Galaxy A6 (2018) is already an old, discontinued device - some regional, "open" CSC codes (e.g. `OXM`, used as an example in Part 2. Device Identification) tend to get removed from the FUS servers over time, while codes assigned to specific countries remain. In testing for this documentation, for the `SM-A600FN` model, the codes `OXM`, `EUX`, and `XSK` returned this error, while `DBT` (Germany), `XEU`, `XEO` (Poland), `ATO` (Austria), and `SER` (Serbia) worked correctly.
>
> If your own CSC from Part 2 returns this error, try a different, geographically close CSC code - for the purposes of this project (restore point, WiFi/Bluetooth blobs) it **doesn't have to** be exactly your own, original CSC. The CSC affects carrier branding and some regional settings, not hardware drivers - a file with a different, working CSC for the same model is equally good for our purposes.
>
> In testing for this documentation, `XEO` returned firmware still labeled internally as `A600FNOXM9CVB1` (see section 4.3) - this isn't a coincidence. `OXM` is a known, documented **multi-CSC** - a single firmware package covering multiple national CSC codes at once (e.g. `XEO`, `DBT`, `ATO`, `SER` most likely belong to the same group). After flashing such a package, the phone usually sets the correct, national CSC on its own based on the SIM card/region - but this behavior is based on user reports, not official Samsung documentation, so don't treat it as a guarantee.

## 4.3. Downloading the Firmware

```bash
./samloader download -m SM-A600FN -r <YOUR_CSC> -d .
```

> 💡 Omitting the `-v` flag, `samloader-rs` will download the latest available version on its own (the same one returned by `check-update` in the previous section) - you don't need to type it in manually. `-d .` saves the file in the current directory (`build/stock-firmware/`, where you've already been since section 4.1).

Example, correct output (downloading the real firmware for this documentation took a few minutes - the file is about 3.5 GB):

```
[galaxy-a6-linux@builder build/stock-firmware]$ ./samloader download -m SM-A600FN -r XEO -d .
Firmware Version: A600FNXXU9CVB1/A600FNOXM9CVB1/A600FNXXU9CVB1/A600FNXXU9CVB1
Downloading SM-A600FN_2_20220226092401_5w7ep7of4j_fac.zip.enc4 to ./SM-A600FN_2_20220226092401_5w7ep7of4j_fac.zip
[00:03:10] [████████████████████████████████████████] 3.51 GiB/3.51 GiB (18.81 MiB/s) [00:00:00]

[galaxy-a6-linux@builder build/stock-firmware]$
```

> ⚠️ **WARNING!** The downloaded file is encrypted (`.enc4`) - `samloader-rs` **automatically decrypts it** once the download finishes, saving the ready, decrypted `.zip` file under a name without the `.enc4` extension (visible above - the target name in the `Downloading ...` message differs from the file actually saved to disk). If the download gets interrupted partway through, use the `-f`/`--force` flag to start over, instead of continuing a corrupted, partial file.

The downloaded, decrypted `.zip` file contains the real `.tar.md5` archives. For Heimdall, these files first need to be unpacked into individual `.img` images and a PIT file - this process is described later in the documentation. First check the actual name of the downloaded file:

```bash
ls
```

> ⚠️ **WARNING!** If you see more than one `.zip` file (e.g. leftovers from an earlier, interrupted download attempt) - remove the unneeded ones before continuing. `unzip` doesn't merge multiple `*.zip` patterns into a list of archives - the second and every subsequent matched file would be interpreted as a filename filter **inside** the first archive, not as another archive to open.

With the filename in hand, check its contents (substitute the real name for `<FILENAME>`):

```bash
unzip -l <FILENAME>.zip
```

Example, correct output:

```
[galaxy-a6-linux@builder build/stock-firmware]$ ls
samloader  SM-A600FN_2_20220226092401_5w7ep7of4j_fac.zip  samloader-v2.2.0-linux-x86_64.zip

[galaxy-a6-linux@builder build/stock-firmware]$ unzip -l SM-A600FN_2_20220226092401_5w7ep7of4j_fac.zip
Archive:  SM-A600FN_2_20220226092401_5w7ep7of4j_fac.zip
  Length      Date    Time    Name
---------  ---------- -----   ----
  1382578  2022-02-26 09:53   BL_A600FNXXU9CVB1_CL20847361_QB49025693_REV00_user_low_ship.tar.md5
3529922751  2022-02-26 09:53   AP_A600FNXXU9CVB1_CL20847361_QB49025693_REV00_user_low_ship_meta_OS10.tar.md5
 25600190  2022-02-26 09:57   CP_A600FNXXU9CVB1_CP21644140_CL20847361_QB49025693_REV00_user_low_ship.tar.md5
 431114434  2022-02-26 09:57   HOME_CSC_OMC_OXM_A600FNOXM9CVB1_CL20847361_QB49025693_REV00_user_low_ship.tar.md5
 431134909  2022-02-26 09:57   CSC_OMC_OXM_A600FNOXM9CVB1_CL20847361_QB49025693_REV00_user_low_ship.tar.md5
---------                     -------
4419154862                     5 files

[galaxy-a6-linux@builder build/stock-firmware]$
```

> 💡 You'll also see `samloader` (the binary) and `samloader-v2.2.0-linux-x86_64.zip` (the archive from section 4.1) in the directory - both were left in `build/stock-firmware/` from the earlier steps of this section.

> 💡 Five files is the standard layout of a Samsung package - **BL** (bootloader), **AP** (Android, the largest - kernel, system, recovery), **CP** (modem/baseband), and two **CSC** variants (regional configuration - `CSC_...` wipes `/data` when flashed, `HOME_CSC_...` doesn't). Notice that the CSC/AP filenames still contain `OXM` (`CSC_OMC_OXM_...`) - this is the original CSC of this specific firmware on Samsung's servers, regardless of which CSC code you provided in the command (here `XEO`, but the same applies to any other code from the same multi-CSC group). The AP/BL/CP files are identical regardless of CSC - only the CSC file itself differs.

---

**The firmware is now on disk. Regardless of which method you used to download it, move on now to verifying the downloaded file.**
