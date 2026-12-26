# 4. Method 1: samloader-rs

> 💡 If you chose method 2 (samfw.com) instead, skip ahead to the corresponding section - this one only covers the `samloader-rs` method.

## 4.1. Installation

From the project's root directory, create a working directory and move into it:

```bash
mkdir -p build/stock-firmware
cd build/stock-firmware
```

[samloader-rs](https://github.com/topjohnwu/samloader-rs) provides ready-made binaries on its [Releases](https://github.com/topjohnwu/samloader-rs/releases) page - for Linux (x86_64 and aarch64), macOS, and Windows. The filename includes the version number (e.g. `samloader-v3.0.0-linux-x86_64.zip`), so instead of hardcoding it (and having to update this command with every new release), we ask the GitHub API for the URL of the latest release for your architecture:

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
galaxy-a6-linux@builder:~/galaxy-a6-linux/build/stock-firmware$ URL=$(curl -s https://api.github.com/repos/topjohnwu/samloader-rs/releases/latest | grep -o '"browser_download_url": *"[^"]*linux-x86_64[^"]*"' | grep -o 'https://[^"]*')

galaxy-a6-linux@builder:~/galaxy-a6-linux/build/stock-firmware$ curl -sLO "$URL"

galaxy-a6-linux@builder:~/galaxy-a6-linux/build/stock-firmware$ unzip "$(basename "$URL")"
Archive:  samloader-v3.0.0-linux-x86_64.zip
  inflating: samloader

galaxy-a6-linux@builder:~/galaxy-a6-linux/build/stock-firmware$ chmod +x samloader

galaxy-a6-linux@builder:~/galaxy-a6-linux/build/stock-firmware$ ./samloader --version
samloader 3.0.0

galaxy-a6-linux@builder:~/galaxy-a6-linux/build/stock-firmware$
```

> 💡 **Important!** Unlike the original, Python-based `samloader`, this version **doesn't require providing an IMEI or serial number** - Samsung's servers identify the request solely by model and region.

## 4.2. Checking the Available Version

With the model and CSC from Part [2. Device Identification](../02-device-identification.md), check which firmware version is currently available:

```bash
./samloader check-update -m SM-A600FN -r <YOUR_CSC>
```

Example, correct output (CSC `XEO`, Poland):

```
galaxy-a6-linux@builder:~/galaxy-a6-linux/build/stock-firmware$ ./samloader check-update -m SM-A600FN -r XEO
A600FNXXU9CVB1/A600FNOXM9CVB1/A600FNXXU9CVB1/A600FNXXU9CVB1

galaxy-a6-linux@builder:~/galaxy-a6-linux/build/stock-firmware$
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
> If your own CSC from Part 2 returns this error, try a different, geographically close CSC code - for the purposes of this project (restore point, WiFi/Bluetooth blobs) it **doesn't have to** be exactly your own, original CSC. The CSC affects carrier branding and some regional settings, not hardware drivers - a file with a different, working CSC for the same model is equally good for this project's purposes.
>
> In testing for this documentation, `XEO` returned firmware still labeled internally as `A600FNOXM9CVB1` (see section 4.3) - this isn't a coincidence. `OXM` is a known, documented **multi-CSC** - a single firmware package covering multiple national CSC codes at once (e.g. `XEO`, `DBT`, `ATO`, `SER` most likely belong to the same group). After flashing such a package, the phone usually sets the correct, national CSC on its own based on the SIM card/region - but this behavior is based on user reports, not official Samsung documentation, so don't treat it as a guarantee.

## 4.3. Downloading the Firmware

```bash
./samloader download -m SM-A600FN -r <YOUR_CSC> -d .
```

> 💡 Omitting the `-v` flag, `samloader-rs` will download the latest available version on its own (the same one returned by `check-update` in the previous section) - you don't need to type it in manually. `-d .` saves the files in the current directory (`build/stock-firmware/`, where you've already been since section 4.1).

Example, correct output (the files add up to about 4 GiB, so the download takes a few minutes):

```
galaxy-a6-linux@builder:~/galaxy-a6-linux/build/stock-firmware$ ./samloader download -m SM-A600FN -r XEO -d .
Firmware Version: A600FNXXU9CVB1/A600FNOXM9CVB1/A600FNXXU9CVB1/A600FNXXU9CVB1
Downloading SM-A600FN_2_20220226092401_5w7ep7of4j_fac.zip.enc4 (5 file(s)) to .

[1/5] Extracted BL_A600FNXXU9CVB1_CL20847361_QB49025693_REV00_user_low_ship.tar.md5
[00:00:00] [████████████████████████████████████████] 1.32 MiB/1.32 MiB (1.68 MiB/s) [00:00:00]
[2/5] Extracted AP_A600FNXXU9CVB1_CL20847361_QB49025693_REV00_user_low_ship_meta_OS10.tar.md5
[00:02:04] [████████████████████████████████████████] 3.29 GiB/3.29 GiB (22.97 MiB/s) [00:00:00]
[3/5] Extracted CP_A600FNXXU9CVB1_CP21644140_CL20847361_QB49025693_REV00_user_low_ship.tar.md5
[00:00:04] [████████████████████████████████████████] 24.41 MiB/24.41 MiB (4.91 MiB/s) [00:00:00]
[4/5] Extracted HOME_CSC_OMC_OXM_A600FNOXM9CVB1_CL20847361_QB49025693_REV00_user_low_ship.tar.md5
[00:00:19] [████████████████████████████████████████] 411.14 MiB/411.14 MiB (17.89 MiB/s) [00:00:00]
[5/5] Extracted CSC_OMC_OXM_A600FNOXM9CVB1_CL20847361_QB49025693_REV00_user_low_ship.tar.md5
[00:00:22] [████████████████████████████████████████] 411.16 MiB/411.16 MiB (15.91 MiB/s) [00:00:00]

galaxy-a6-linux@builder:~/galaxy-a6-linux/build/stock-firmware$
```

> 💡 **Important!** `samloader-rs` decrypts the downloaded `.enc4` file on its own and unpacks the five `.tar.md5` archives straight into the target directory (hence the `Extracted` lines above). There is no zip file to unpack with `unzip`. If the download gets interrupted partway through, use the `-f`/`--force` flag to start over, instead of continuing a corrupted, partial file.

For Heimdall, these `.tar.md5` files first need to be unpacked into individual `.img` images and a PIT file - this process is described later in the documentation. Check that all five files are in the directory:

```bash
ls
```

Example, correct output:

```
galaxy-a6-linux@builder:~/galaxy-a6-linux/build/stock-firmware$ ls
AP_A600FNXXU9CVB1_CL20847361_QB49025693_REV00_user_low_ship_meta_OS10.tar.md5   HOME_CSC_OMC_OXM_A600FNOXM9CVB1_CL20847361_QB49025693_REV00_user_low_ship.tar.md5
BL_A600FNXXU9CVB1_CL20847361_QB49025693_REV00_user_low_ship.tar.md5             samloader
CP_A600FNXXU9CVB1_CP21644140_CL20847361_QB49025693_REV00_user_low_ship.tar.md5  samloader-v3.0.0-linux-x86_64.zip
CSC_OMC_OXM_A600FNOXM9CVB1_CL20847361_QB49025693_REV00_user_low_ship.tar.md5

galaxy-a6-linux@builder:~/galaxy-a6-linux/build/stock-firmware$
```

> 💡 You'll also see `samloader` (the binary) and `samloader-v3.0.0-linux-x86_64.zip` (the archive from section 4.1) in the directory - both were left in `build/stock-firmware/` from the earlier steps of this section.

> 💡 Five files is the standard layout of a Samsung package - **BL** (bootloader), **AP** (Android, the largest - kernel, system, recovery), **CP** (modem/baseband), and two **CSC** variants (regional configuration - `CSC_...` wipes `/data` when flashed, `HOME_CSC_...` doesn't). Notice that the CSC/AP filenames still contain `OXM` (`CSC_OMC_OXM_...`) - this is the original CSC of this specific firmware on Samsung's servers, regardless of which CSC code you provided in the command (here `XEO`, but the same applies to any other code from the same multi-CSC group). The AP/BL/CP files are identical regardless of CSC - only the CSC file itself differs.

---

**The firmware is now on disk. Skip Method 2 (the next section) and move on to [6. Verifying the Downloaded File](06-verifying-downloaded-file.md).**
