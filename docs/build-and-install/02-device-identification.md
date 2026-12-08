# 2. Device Identification

## 2.1. Important Warnings Before You Begin!

> 🚫 **WARNING! Irreversible Data Loss!**
>
> Before performing **any** of the actions described in this and the following parts of the documentation, **make sure to create a full backup** of all data on the device (photos, contacts, messages, files, app data). The entire process described in this project - unlocking the bootloader, installing custom software, formatting partitions - will result in the **complete and irreversible deletion of all data** on the device. There is no way to recover it afterward!

> 🚫 **WARNING! Disclaimer!**
>
> The author of this project **bears no responsibility** for any damage to the device, data loss, warranty voiding, or any other negative consequences resulting from following this documentation. All actions described in this project - including unlocking the bootloader, installing custom software, and any further modifications - are performed **entirely at your own risk**. If you do not fully understand the consequences of the described actions, **do not proceed further**.

> 🚫 **WARNING! Immediate Warranty Loss!**
>
> Unlocking the bootloader and installing any custom software **immediately and irreversibly voids the manufacturer's warranty** on this device. Samsung uses a hardware mechanism called **Knox eFuse** - a physical fuse on the motherboard that gets irreversibly "burned" once custom software is detected. There is no way to reverse this state - even returning to fully stock software **will not restore** warranty validity or reset the Knox counter.

---

## 2.2. Introduction

Before preparing your device for flashing, it's worth first confirming the exact model and software version. This information will be needed later in the documentation - among other things, to verify whether your specific device variant is compatible with this project, and as a reference point should you ever need to restore the original, factory software.

> 💡 **Recommendation!**
>
> Save all the information gathered in this chapter (phone model, software version, build number, CSC code) and keep it somewhere safe - preferably off the device itself (e.g. in a notepad on your computer). Should any problems arise later in the process, having this information on hand will make it much easier to find the right factory software and speed up any troubleshooting.

---

## 2.3. Checking the Device Model

1. Open the **Settings** app.
2. Go to the **About phone** section.
3. Find the **Model number** entry.

<div class="img-row">
  <img src="../assets/bottom_settings.jpg" alt="The About phone entry at the bottom of the Settings list" width="380">
  <img src="../assets/model_number_in_about_phone.jpg" alt="The Model number entry in the About phone section" width="380">
</div>

This project is developed and tested on a Samsung Galaxy A6 2018 with model number **`SM-A600FN`**. If your model number differs (e.g. `SM-A600F`, `SM-A600G`, `SM-A600T`, `SM-A600A`, etc.), read the note below before continuing!

> ⚠️ **WARNING!**
>
> Regional variants of the Samsung Galaxy A6 (2018) may differ in supported modem bands, number of SIM slots (single-SIM vs dual-SIM variant), and in some cases even the specific modem chip. This project is developed and tested exclusively on the **SM-A600FN** model - compatibility with other variants **is not guaranteed**, even though in many cases the rest of the hardware platform (Samsung Exynos 7870 SoC, memory, display) remains identical.

---

## 2.4. Checking the Software Version

In the same **About phone** section, go to **Software information**, where you'll find:

| Item                                        | Description                                                                 |
| --------------------------------------------| ----------------------------------------------------------------------------|
| **Android version**                        | The Android system version currently installed on the device               |
| **One UI version** (or Samsung Experience) | The manufacturer's UI overlay version                                       |
| **Build number**                           | The full firmware build identifier, including the PDA and CSC numbers      |
| **Security patch level**                   | The date of the last security update                                       |

<div class="img-row">
  <img src="../assets/software_information_in_about_phone.jpg" alt="The Software information entry in the About phone section" width="300">
  <img src="../assets/one_ui_android_version_and_build_number_in_software_information.jpg" alt="The One UI version, Android version, and Build number entries in Software information" width="300">
  <img src="../assets/android_security_patch_level_in_software_information.jpg" alt="The Android security patch level entry in Software information" width="300">
</div>

> 💡 **Important!**
>
> The build number (e.g. `A600FNXXU9CVB1`) contains an encoded PDA version (`XXU9CVB1` in this example)! The exact same format appears in the filenames of Samsung's factory software (`AP_A600FNXXU9CVB1_...`). It's worth noting this number down **before** making any modifications to the device - it may come in handy later if you need to restore exactly this same version of the original software.

---

## 2.5. Checking the CSC (Consumer Software Customization)

The CSC determines the regional/carrier variant of the software (e.g. the open European version - OXM) and matters when choosing the right CSC file should you ever need to return to stock. To check the current CSC:

1. Open the **Phone** app (Dialer).
2. Enter the code: `*#1234#`
3. The screen will display information about the PDA, CSC, and MODEM versions.

<p align="center">
  <img src="../assets/csc_information.jpg" alt="The PDA, CSC, and MODEM version information screen" width="480">
</p>

> 💡 **Important!** The CSC value (shown as the middle segment, e.g. `OXM` for the open European market variant) should match what you saw when downloading the stock firmware (`CSC_OMC_OXM_A600FNOXM9CVB1_...`) - if you ever plan to return to full stock, it's worth downloading firmware with **exactly the same CSC**, to avoid potential network or carrier branding issues!

---

**Having collected and safely saved all the above information, before moving on to actually preparing your device - first secure the factory software, using the information gathered in this chapter.**
