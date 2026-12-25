# 5. Method 2: samfw.com

> 💡 If you chose method 1 (samloader-rs) instead, skip ahead to the corresponding section - this one only covers the samfw.com method.

## 5.1. Searching for the Model

Go to [samfw.com](https://samfw.com/) and type the model number from Part [2. Device Identification](../02-device-identification.md) (e.g. `SM-A600FN`) into the search field (**Enter device name or model code**). The site suggests matches as you type - pick the right model from the list.

> 💡 Browsing and searching for the model **doesn't require an account** - registration on the site exists, but is only used to subscribe to notifications about new firmware versions, it's not required for searching or downloading itself.

<p align="center">
  <img src="../assets/samfw_search_model.jpg" alt="Typing the model number into samfw.com's search field" width="900">
</p>

## 5.2. Choosing the CSC

After picking the model, the device's page opens, with a **Filter CSC** field. Enter your CSC from Part [2. Device Identification](../02-device-identification.md) (e.g. `OXM`).

> ⚠️ **WARNING!** Just like with method 1 (see the note in section 4.2), not every CSC code has firmware available - the site will tell you plainly (**No CSC code or country found!**) if that's the case for yours. If this happens, try a different, geographically close CSC code instead - it doesn't have to be exactly your original one (see section 4.2 for why).

<div class="img-row">
  <img src="../assets/samfw_csc_not_found.jpg" alt="The CSC filter reporting no results for the code OXM" width="650">
  <img src="../assets/samfw_csc_found.jpg" alt="The CSC filter showing a matching result for the code XEO, Poland" width="330">
</div>

## 5.3. Choosing the Firmware Version

Once the CSC is accepted, the site shows a list of available firmware versions for it, newest first. Pick the one at the top of the list, unless you specifically need an older build.

<p align="center">
  <img src="../assets/samfw_firmware_version_list.jpg" alt="The list of available firmware versions for the chosen model and CSC" width="1000">
</p>

<p align="center">
  <img src="../assets/samfw_firmware_version_list_zoom.jpg" alt="A closer look at the topmost, newest firmware version row in the list" width="1000">
</p>

## 5.4. Downloading

Clicking a version opens its download page, showing the firmware's details (AP/CSC version, Android version, file size, MD5) and the download buttons. Here too you may notice the same **multi-CSC** behavior as with method 1 (section 4.2): the page's **CSC VERSION** field can show a different code than the one you searched for (e.g. you searched for `XEO`, but **CSC VERSION** reads `A600FNOXM9CVB1`) - this is normal, not a mistake on your or the site's part, it just means this CSC is part of a larger multi-CSC group sharing the same package.

<p align="center">
  <img src="../assets/samfw_multi_csc_details.jpg" alt="The firmware download page, with the CSC VERSION field showing a different underlying code than the searched-for CSC, and the download buttons below it" width="1000">
</p>

Click one of the download buttons (e.g. **Download on Browser**) to start the download. The file downloads as a ready-made `.zip` archive, containing the `.tar.md5` files (AP, BL, CP, CSC/HOME_CSC), the same five files that method 1 saves directly (section 4.3). Unlike in method 1, you unpack the zip yourself, in section 6.1. Wait for it to finish completely before moving on.

<p align="center">
  <img src="../assets/samfw_download_progress.jpg" alt="The firmware download in progress, showing its percentage and transfer speed" width="1000">
</p>

## 5.5. Moving the File to the Working Directory

On the build machine, in the project's root directory, create a working directory:

```bash
mkdir -p build/stock-firmware
```

Move the downloaded `.zip` file into it (e.g. from the browser's `Downloaded`/`Downloads` folder, if you downloaded it on the same machine).

---

**The firmware is now on disk. Regardless of which method you used to download it, move on now to verifying the downloaded file.**
