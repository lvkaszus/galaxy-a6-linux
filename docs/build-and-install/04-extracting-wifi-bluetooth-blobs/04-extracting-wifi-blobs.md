# 4. Extracting the WiFi Blobs

## 4.1. Browsing the /etc/wifi directory

The WiFi files on the `vendor` partition are located in the `/etc/wifi` directory. Instead of mounting the entire image (which would require root privileges), we browse it directly using `debugfs`.

> ⚠️ **WARNING!** On Debian, `debugfs` lives in `/usr/sbin` (also reachable as `/sbin`), and these directories aren't in the `PATH` of a regular user, so the commands below fail with `bash: debugfs: command not found`. Don't put `sudo` in front of them, because `dump` would then create root-owned files in `extracted/`. Add the directories to `PATH` in the current terminal instead:
>
> ```bash
> export PATH="$PATH:/usr/sbin:/sbin"
> ```
>
> This was seen on Debian. If `debugfs --version` already works for you, you don't need this. The setting lasts only for the terminal you ran it in, so repeat it if you open a new one.

```bash
debugfs -R "ls -l /etc/wifi" vendor_raw.img
```

Example, correct output:

```
galaxy-a6-linux@builder:~/galaxy-a6-linux/build/proprietary-blobs$ debugfs -R "ls -l /etc/wifi" vendor_raw.img
debugfs 1.47.4 (6-Mar-2025)
    671   40755 (2)      0   2000    4096 31-Dec-2008 16:00 .
    283   40755 (2)      0   2000    4096 31-Dec-2008 16:00 ..
    672  100644 (1)      0      0    1526 31-Dec-2008 16:00 .clminfo
    673  100644 (1)      0      0   438748 31-Dec-2008 16:00 bcmdhd_apsta.bin_c5
    674  100644 (1)      0      0   442284 31-Dec-2008 16:00 bcmdhd_apsta.bin_c5_blob
    675  100644 (1)      0      0    6508 31-Dec-2008 16:00 bcmdhd_clm.blob
    676  100644 (1)      0      0   476833 31-Dec-2008 16:00 bcmdhd_mfg.bin_c5
    677  100644 (1)      0      0   489884 31-Dec-2008 16:00 bcmdhd_mfg.bin_c5_blob
    678  100644 (1)      0      0   572844 31-Dec-2008 16:00 bcmdhd_sta.bin_c5
    679  100644 (1)      0      0   588999 31-Dec-2008 16:00 bcmdhd_sta.bin_c5_blob
    680  100644 (1)      0      0    14325 31-Dec-2008 16:00 indoorchannel.info
    681  100644 (1)      0      0    2578 31-Dec-2008 16:00 nvram.txt_c5
    682  100644 (1)      0      0     369 31-Dec-2008 16:00 p2p_supplicant_overlay.conf
    683  100644 (1)      0      0      75 31-Dec-2008 16:00 wpa_supplicant.conf
    684  100644 (1)      0      0      30 31-Dec-2008 16:00 wpa_supplicant_overlay.conf

galaxy-a6-linux@builder:~/galaxy-a6-linux/build/proprietary-blobs$
```

> 💡 **Important!** You can also see the files `bcmdhd_apsta.bin_c5` and `bcmdhd_mfg.bin_c5` here (and their `_blob` variants) - these are, respectively, the AP+STA mode firmware and the factory/test mode firmware, described in section 2.3. We don't extract them - we're only interested in the `sta` variant.
>
> The variants with the `_blob` suffix (e.g. `bcmdhd_sta.bin_c5_blob`) are firmware with CLM data already built in - we don't need them, because we'll extract the CLM data from a separate `bcmdhd_clm.blob` file (see section 4.3), following the convention used for other chips in this family within `brcmfmac`, where the firmware file and the CLM file are kept separate.

## 4.2. Extracting the firmware file (sta variant)

```bash
mkdir -p extracted

debugfs -R "dump /etc/wifi/bcmdhd_sta.bin_c5 extracted/bcmdhd_sta.bin_c5" vendor_raw.img
```

Example, correct output:

```
galaxy-a6-linux@builder:~/galaxy-a6-linux/build/proprietary-blobs$ mkdir -p extracted
galaxy-a6-linux@builder:~/galaxy-a6-linux/build/proprietary-blobs$ debugfs -R "dump /etc/wifi/bcmdhd_sta.bin_c5 extracted/bcmdhd_sta.bin_c5" vendor_raw.img
debugfs 1.47.4 (6-Mar-2025)

galaxy-a6-linux@builder:~/galaxy-a6-linux/build/proprietary-blobs$
```

## 4.3. Extracting the CLM file

```bash
debugfs -R "dump /etc/wifi/bcmdhd_clm.blob extracted/bcmdhd_clm.blob" vendor_raw.img
```

Example, correct output:

```
galaxy-a6-linux@builder:~/galaxy-a6-linux/build/proprietary-blobs$ debugfs -R "dump /etc/wifi/bcmdhd_clm.blob extracted/bcmdhd_clm.blob" vendor_raw.img
debugfs 1.47.4 (6-Mar-2025)

galaxy-a6-linux@builder:~/galaxy-a6-linux/build/proprietary-blobs$
```

## 4.4. Extracting the NVRAM file

```bash
debugfs -R "dump /etc/wifi/nvram.txt_c5 extracted/nvram.txt_c5" vendor_raw.img
```

Example, correct output:

```
galaxy-a6-linux@builder:~/galaxy-a6-linux/build/proprietary-blobs$ debugfs -R "dump /etc/wifi/nvram.txt_c5 extracted/nvram.txt_c5" vendor_raw.img
debugfs 1.47.4 (6-Mar-2025)

galaxy-a6-linux@builder:~/galaxy-a6-linux/build/proprietary-blobs$
```

This file contains calibration specific to this board (see section 2.3):

```bash
head -c 500 extracted/nvram.txt_c5
```

Example, correct output:

```
galaxy-a6-linux@builder:~/galaxy-a6-linux/build/proprietary-blobs$ head -c 500 extracted/nvram.txt_c5
# 43456 J8_EU_REV05 Released on 20180306 _ updated 2G Target power/SAR Backoff 5G=13dBm

NVRAMRev=$Rev: 498373 $
sromrev=11
ccode=GB
vendid=0x14e4
devid=0x43ab
manfid=0x2d0
prodid=0x06e4
macaddr=00:90:4c:c5:12:38
nocrc=1
boardtype=0x6e4
boardrev=0x1304

#XTAL 37.4MHz
xtalfreq=37400
#boardflags: 5GHz eTR switch by default
#            2.4GHz eTR switch by default
#            bit1 for btcoex
#boardflags=0x00080201
boardflags=0x00080001
boardflags2=0x40000000
boardflags3=0x48200100

phycal_tempdelgalaxy-a6-linux@builder:~/galaxy-a6-linux/build/proprietary-blobs$
```

> 💡 **Important!** The output is cut off mid-word (`phycal_tempdel`), without a newline before the next prompt - this is normal, `head -c` cuts the file off at exactly the given number of bytes, without regard for word or line boundaries.

> 💡 **Important!** This file is publicly distributed by Samsung, inside the stock firmware, so there's no reason to anonymize it in this documentation.

> ⚠️ **WARNING!** The `macaddr=00:90:4c:c5:12:38` field **is not the unique address of your particular WiFi card** - it's a shared, template address, repeated across many different NVRAM files of this type (confirmed in practice on a live system - `brcmfmac` recognized it as a known template and automatically replaced it with a random address at startup, with the message `Default MAC is used, replacing with random MAC to avoid conflicts` in `dmesg`). This is documented, intended behavior of the mainline driver (a patch by Hans de Goede from 2022, `wireless-next`), not a bug. The real, unique MAC address of your card most likely resides on the device's `efs` partition, not covered in this part - if you want to use it later, it needs to be extracted separately.

## 4.5. Renaming the files to the brcmfmac convention

The `brcmfmac` driver expects specific file names, matching the chip name (`brcmfmac43456-sdio.*`), not `bcmdhd_*`:

```bash
cp extracted/bcmdhd_sta.bin_c5 extracted/brcmfmac43456-sdio.bin
cp extracted/bcmdhd_clm.blob extracted/brcmfmac43456-sdio.clm_blob
cp extracted/nvram.txt_c5 extracted/brcmfmac43456-sdio.txt
```

> 💡 These three commands produce no output when executed successfully.

---

**Now that the WiFi blobs have been extracted and renamed, let's move on to extracting the Bluetooth blob.**
