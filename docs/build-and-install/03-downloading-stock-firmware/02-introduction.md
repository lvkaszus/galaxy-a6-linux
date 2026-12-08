# 2. Introduction

## 2.1. Why We're Doing This Now

You've already completed Part [2. Device Identification](../02-device-identification.md), but you **haven't yet** moved on to preparing the device for flashing (chapter [1. Preparing the Device for Flashing](../06-flashing-the-system/01-preparing-device-for-flashing.md) of Part 6) - and that's intentional. The factory firmware file itself can be downloaded essentially at any time (it's a purely host-side download based on the model, CSC, and build number, independent of the phone's current state) - but that chapter starts with signing out of accounts and ends with unlocking OEM, which **irreversibly wipes all data on the device**. Before that happens, it's better to already have this file safely saved - fewer things to remember/worry about later if something goes wrong during the actual flashing.

The factory firmware you'll download in this part serves two purposes:

1. **A restore point.** If anything goes wrong at any point during further work with this project, it lets you restore the device to a fully working, original state via Heimdall, after unpacking the downloaded `.tar.md5` files into `.img` images and a PIT file - this is described later in this documentation.
2. **A source of WiFi and Bluetooth blobs.** This project doesn't include its own drivers/firmware for WiFi and Bluetooth - later in the documentation we'll extract these files from the factory Android image and load them into `rootfs.img`. Without this step, WiFi and Bluetooth under Arch Linux ARM simply won't work.

> ⚠️ **WARNING!** This part **only downloads and secures** the firmware - actually extracting the WiFi/Bluetooth blobs and loading them into `rootfs.img` is described in separate, later parts of this documentation.

## 2.2. What You Need from Part 2

From Part [2. Device Identification](../02-device-identification.md) you will need:

- the **model number** (e.g. `SM-A600FN`),
- the **build number** (e.g. `A600FNXXU9CVB1`) - and from it, the **PDA** version (`XXU9CVB1`),
- the **CSC code** (e.g. `OXM`).

If you didn't save this information in that chapter, go back to it now - you simply won't be able to identify the firmware without it.

## 2.3. Two Methods, One Is Enough

The following sections of this part describe two independent methods of downloading the same factory firmware - **pick one**, you don't need to do both:

| Method | Tool | Platform | Section |
| --- | --- | --- | --- |
| 1 | [samloader-rs](https://github.com/topjohnwu/samloader-rs) | Linux / macOS / Windows (CLI) | 4 |
| 2 | [samfw.com](https://samfw.com/) | Browser (any system) | 5 |

> 💡 This project is developed on Linux, so samloader-rs (method 1) is described most thoroughly in this documentation and fits best with the rest of it (just a terminal, a ready-made binary, no GUI, no browser). samfw.com is here purely as an alternative, e.g. for readers who'd rather use a browser than a CLI tool. samloader-rs is an actively developed project by Magisk's author (topjohnwu), unrelated to the original, Python-based `samloader` (the latter is no longer maintained).
>
> Method 1 (samloader-rs) downloads firmware directly from Samsung's servers - samfw.com is a third party that merely hosts/provides it. If you prefer downloading directly from Samsung, choose method 1.
>
> The `.tar.md5` file has a checksum embedded inside itself, but Heimdall doesn't check it during flashing (see the note in section 4.3), so it's worth verifying it yourself. Samsung doesn't publish these checksums separately, but `samloader-rs` can verify this internal checksum on its own (`verify-md5`, section 6) - regardless of which of the two methods you used to download the file.

---

**With a clear idea of what you need and what options you have, let's start by identifying the specific firmware version to download.**
