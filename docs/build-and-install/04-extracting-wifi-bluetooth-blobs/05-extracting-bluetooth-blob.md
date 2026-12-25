# 5. Extracting the Bluetooth Blob

## 5.1. Browsing the /firmware directory

The Bluetooth firmware is located in a completely different place than the WiFi files - not in `/etc/wifi`, but in the `/firmware` directory, together with the firmware for other device components (camera, modem, speaker DSP, etc.):

> 💡 If `debugfs` is not found, or you opened a new terminal since the previous chapter, run the `export PATH=...` command from section 4.1 of the previous chapter first.

```bash
debugfs -R "ls -l /firmware" vendor_raw.img
```

Example, correct output:

```
galaxy-a6-linux@builder:~/galaxy-a6-linux/build/proprietary-blobs$ debugfs -R "ls -l /firmware" vendor_raw.img
debugfs 1.47.4 (6-Mar-2025)
    688   40755 (2)      0   2000    4096 31-Dec-2008 16:00 .
      2   40755 (2)      0   2000    4096 31-Dec-2008 16:00 ..
    689  100644 (1)      0      0    41681 31-Dec-2008 16:00 bcm4345C5_V0069.0172.hcd
    690  100644 (1)      0      0      956 31-Dec-2008 16:00 cs35l40-dsp1-spk-prot-calib.bin
    691  100644 (1)      0      0     2672 31-Dec-2008 16:00 cs35l40-dsp1-spk-prot.bin
    692  100644 (1)      0      0    29908 31-Dec-2008 16:00 cs35l40-dsp1-spk-prot.wmfw
    693  100644 (1)      0      0  3209366 31-Dec-2008 16:00 fimc_is_lib.bin
    694  100644 (1)      0      0   778268 31-Dec-2008 16:00 mfc_fw.bin
    695   40755 (2)      0   2000     4096 31-Dec-2008 16:00 nfc
    697  100644 (1)      0      0   334768 31-Dec-2008 16:00 setfile_2p6.bin
    698  100644 (1)      0      0   417320 31-Dec-2008 16:00 setfile_2p6_front.bin

galaxy-a6-linux@builder:~/galaxy-a6-linux/build/proprietary-blobs$
```

We're only interested in `bcm4345C5_V0069.0172.hcd` - the remaining files are firmware for the camera, speakers (Cirrus Logic CS35L40), and NFC, unrelated to Bluetooth.

> 💡 **Important!** The number `V0069.0172` in the file name is the firmware version for this particular chip and revision - it's not something specific to your particular device unit (see section 2.3, table), but rather an identical file for every phone with the same WiFi/Bluetooth module.

## 5.2. Extracting the file

```bash
debugfs -R "dump /firmware/bcm4345C5_V0069.0172.hcd extracted/bcm4345C5_V0069.0172.hcd" vendor_raw.img
```

Example, correct output:

```
galaxy-a6-linux@builder:~/galaxy-a6-linux/build/proprietary-blobs$ debugfs -R "dump /firmware/bcm4345C5_V0069.0172.hcd extracted/bcm4345C5_V0069.0172.hcd" vendor_raw.img
debugfs 1.47.4 (6-Mar-2025)

galaxy-a6-linux@builder:~/galaxy-a6-linux/build/proprietary-blobs$
```

## 5.3. Renaming the file to the btbcm convention

The `btbcm` driver expects a file name matching the chip identifier (`BCM4345C5.hcd`), without the firmware version number:

```bash
cp extracted/bcm4345C5_V0069.0172.hcd extracted/BCM4345C5.hcd
```

> 💡 This command produces no output when executed successfully.

> 💡 **Important!** The firmware alone isn't everything Bluetooth needs. Unlike WiFi (where the real address resides on the `efs` partition, but the template can be swapped out in the NVRAM file), the Bluetooth chip has no address of its own at all and reports the same template address, `43:45:c5:00:1f:ac`, every time it's turned on. The kernel then considers the controller unconfigured. That's why none of the files in this part contain a Bluetooth address: it's set at every startup by a separate service, described in section 6.9 of part [5. Building the Linux System](../05-building-linux-system/01-build-environment-setup/01-build-tools-and-variables.md).

---

**Now that all the blobs - WiFi and Bluetooth - have been extracted and renamed, let's move on to preparing the output files.**
