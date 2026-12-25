# 2. Introduction

## 2.1. Why this is needed

WiFi and Bluetooth chips in Android phones (the Galaxy A6 is no exception) don't have their own firmware stored permanently in the chip's memory - the firmware is loaded into the chip by the driver, at every system boot, from files located on the `vendor` partition. Without these files, the WiFi/Bluetooth chip simply won't come up, no matter how correctly the rest of the system or kernel works.

They are also, at least partially, specific to the particular device unit (see section 2.3) - so they can't simply be taken from the internet or from another phone. They have to be extracted from the stock firmware of your own Galaxy A6, downloaded in part [3. Downloading the Stock Firmware](../03-downloading-stock-firmware/01-dependencies.md).

## 2.2. Identifying the chip

The project's kernel (part [5. Building the Linux System](../05-building-linux-system/01-build-environment-setup/01-build-tools-and-variables.md)) contains the following node in the Device Tree:

```dts
wifi@1 {
    compatible = "brcm,bcm43456-fmac", "brcm,bcm4329-fmac";
    ...
};
```

The WiFi chip is therefore a **Broadcom BCM43456**, supported by the mainline **`brcmfmac`** driver. The same WiFi/Bluetooth module (known as AP6526) also contains a Broadcom **BCM4345C5** Bluetooth chip, supported by the **`btbcm`** driver.

> 💡 **Important!** Samsung, in its stock Android, uses a closed, proprietary `bcmdhd` driver instead of `brcmfmac` - which is why the files on the `vendor` partition are named `bcmdhd_*`, not `brcmfmac*`. The format of the firmware itself (the binary image loaded into the chip), however, is the same regardless of the driver - only the file naming convention expected by each driver differs. In this part, we'll extract the `bcmdhd_*` files and rename them to the names expected by `brcmfmac`/`btbcm`.

## 2.3. What exactly we need

The `vendor` partition of the stock Android contains significantly more WiFi-related files than we actually need. The Broadcom chip has three firmware variants depending on the card's operating mode - `sta` (client mode, standard connection to a network), `apsta` (simultaneous client+access point mode, used e.g. for a hotspot), and `mfg` (factory/test firmware, used only during device manufacturing and servicing). We only need the **`sta`** variant - this is the one that supports normal connection to a WiFi network, which is what we want at this stage.

> 💡 **Important!** The mainline `brcmfmac` driver has no mechanism for selecting the firmware file depending on the card's operating mode - it always loads one, specific file with a fixed name. The possible `apsta` mode (concurrent AP+STA, needed for a hotspot) is not a separate file in mainline, but a setting within the already-loaded firmware - and it's not guaranteed to work with the `sta` variant. At this stage only the plain client mode is needed, so this has no bearing here.

In addition to the binary firmware itself (`sta`), the WiFi chip also needs a **CLM** file (Compliance Local Matrix - regulatory data, transmit power limits for individual channels/countries) and an **NVRAM** file (hardware calibration - crystal frequency, board layout, power limits, etc.). It's this NVRAM file that is specific to this particular board/model, mentioned in section 2.1 - not for each physical unit individually, but for this particular hardware variant (see the note below about the MAC address).

> 💡 **Important!** The CLM file, like the binary firmware itself, also doesn't exist in mainline `linux-firmware` for this particular chip (43456) - this isn't a choice between the stock version and the mainline version, but rather the same lack of support for the 43456 described in section 2.2. Neighboring chips from this family (e.g. 43455) have a full set of files in mainline, including their own `.clm_blob` - for the 43456 there simply isn't one, so we take it from stock along with the rest. The NVRAM file doesn't exist in mainline for a completely different reason - it's specific to this board, so it couldn't be there even if this chip were fully supported there.

> ⚠️ **WARNING!** The `macaddr` field in the NVRAM file **is not the unique address of your particular card** - it's a shared, template address, identical across many copies of the same NVRAM file (confirmed in practice - see section 4.4). The mainline `brcmfmac` driver recognizes these known templates and automatically replaces them with a random address, to avoid network collisions. The rest of the file (crystal frequency, board layout, power limits) is still genuine calibration for this board - just not the MAC address itself.

For Bluetooth we only need one file - a ready-made firmware "patch" for the BCM4345C5 chip (`.hcd` format), loaded by the `btbcm` driver every time the Bluetooth controller starts. Unlike the WiFi files, this file contains no calibration specific to the particular device unit - it's simply the firmware for a given chip revision, identical for every phone with the same module.

To summarize, we'll extract four files from the `vendor` partition:

| Source file (on the `vendor` partition) | Purpose | Specific to this board/model? |
| --- | --- | --- |
| `bcmdhd_sta.bin_c5` | WiFi firmware, client mode | No |
| `bcmdhd_clm.blob` | WiFi regulatory data (CLM) | No |
| `nvram.txt_c5` | WiFi hardware calibration | **Yes** (the MAC address inside - no) |
| `bcm4345C5_V0069.0172.hcd` | Bluetooth firmware | No |

---

**Now that it's clear what we're extracting and why, let's move on to unpacking the `vendor` partition itself.**
