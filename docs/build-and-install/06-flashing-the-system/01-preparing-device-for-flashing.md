# 1. Preparing the Device for Flashing

## 1.1. Introduction

Before we do anything related to unlocking the bootloader or flashing, the device needs to be properly prepared. Skipping or reordering the steps below can lead to the phone being locked by the **FRP (Factory Reset Protection)** mechanism - which in the worst case requires a service visit or recovering access to the original Google account the device was secured with.

> ⚠️ **WARNING!**
>
> The steps below assume normal, everyday use of the phone - a stock Android, signed into your own Google and Samsung accounts, as is the case on most devices in daily use. If your device is in a different state (for example, you already tried flashing something on your own before, or it isn't signed into any account), some of the steps below may be unnecessary - exercise extra caution.

---

## 1.2. Signing Out of the Google Account (Preventing an FRP Lock)

This is the **single most important and critical step** in this entire chapter - it must be done first, before any other changes to the device's settings.

**Factory Reset Protection (FRP)** is an Android security mechanism that, after a factory reset (which will happen later in this process), requires the login credentials of the **Google account that was last signed in on the device before the full reset**. If you don't sign out of the account before flashing, once the whole process is finished the phone can get stuck on the Google account verification screen, preventing further use of the device - even if you have access to a new, correctly working system!

To sign out of the Google account:

1. Open the **Settings** app.
2. Go to the **Accounts and backup** section (or **Accounts**, depending on the overlay version).
3. Tap **Accounts**.
4. Select your **Google** account.
5. Select the signed-in Google account.
6. Choose **Remove account** (or the three dots in the top right corner, then **Remove account**).
7. Confirm the operation, entering the account password if prompted.

> 💡 **Important!**
>
> After completing this step, make sure **no other Google account remains** on the device - some devices allow adding multiple accounts at once. Check the account list in the same settings section again to confirm it's empty.

<div class="img-row">
  <img src="../assets/accounts_logged_in_on_this_device.jpg" alt="The list of accounts logged in on this device" width="350">
  <img src="../assets/remove_google_account_from_this_device.jpg" alt="The Remove account button, circled, in the Google account settings screen" width="350">
</div>

---

## 1.3. Signing Out of the Samsung Account

Samsung has its own protection mechanism, analogous to FRP, tied to the Samsung account and the **Find My Mobile** feature - similar to the Google account, an active Samsung account can block access to the device after a factory reset.

> ⚠️ **WARNING!**
>
> Before signing out of the Samsung account, make sure **Find My Mobile** is turned off (Settings → Biometrics and security → Find My Mobile → turn off the toggle) - an active location feature can in some cases further complicate the sign-out process or later lock the device after the reset.

To sign out of the Samsung account:

1. Open the **Settings** app.
2. Go to the **Accounts and backup** section.
3. Tap **Accounts**.
4. Select the **Samsung Account**.
5. Scroll all the way to the bottom of the screen and choose **Sign out**.
6. Confirm the operation, entering the account password if prompted.

<div class="img-row">
  <img src="../assets/accounts_logged_in_on_this_device.jpg" alt="The list of accounts logged in on this device" width="350">
  <img src="../assets/remove_samsung_account_from_this_device.jpg" alt="The Sign out button, circled, in the Samsung account settings screen" width="350">
</div>

---

## 1.4. Enabling Developer Options

Developer options is a hidden Android menu that includes, among other things, the toggle needed to unlock the bootloader.

1. Open the **Settings** app.
2. Go to the **About phone** section.
3. Go to the **Software information** section.
4. Find the **Build number** entry.
5. Tap the **Build number** entry **7 times in a row**. After a few taps a counter should appear, counting down the remaining taps needed to unlock it.
6. After the seventh tap, if you have a screen lock enabled, you'll be asked for your screen lock code - enter it to confirm the operation.
7. A confirmation message will appear stating that **Developer mode has been turned on**.

A new **Developer options** entry will now appear in the main **Settings** menu, usually in the **About phone** section or as a separate entry at the end of the main settings list.

<div class="img-row">
  <img src="../assets/about_phone.jpg" alt="The Build number entry in the About phone section" width="350">
  <img src="../assets/developer_mode_notification.jpg" alt="The Developer mode has been turned on confirmation message" width="350">
</div>

---

## 1.5. Unlocking OEM (the Bootloader)

With Developer options enabled, we can now unlock the bootloader - this is a required condition for flashing custom software onto the device later in this documentation.

1. Open the **Settings** app.
2. Go to the **Developer options** section (unlocked in the previous step).
3. Find and enable the **OEM unlocking** toggle.
4. Confirm the warning message that appears.
5. Confirm the factory reset message by tapping **Delete all**.
6. The phone will automatically restart and wipe all data on the device.

> ⚠️ **WARNING!**
>
> Because of the wipe, the first start after unlocking can take much longer than usual, up to about 10 minutes. Don't interrupt it and don't turn the phone off in the middle. If it still hasn't started after 15 to 20 minutes, boot into the stock Android Recovery (hold **Volume Up (+) + Power**, TWRP isn't installed at this stage yet) and do a factory reset there.

> ⚠️ **WARNING!**
>
> If the **OEM Unlocking** option is hidden or grayed out - go to this documentation page: [Working Around a KG State Lock When OEM Unlocking Is Unavailable](../../troubleshooting/01-kg-state-oem-unlock-bypass.md)!

<div class="img-row">
  <img src="../assets/oem_unlocking_toggle.jpg" alt="The OEM unlocking toggle in Developer options" width="350">
  <img src="../assets/turn_on_oem_unlock.jpg" alt="The OEM unlocking toggle turned on, with its warning message" width="350">
</div>

---

## 1.6. Verifying the Device State in Download Mode

Finally, it's worth verifying that the steps above were performed correctly, by checking the device state directly in Download Mode.

1. Turn the device off completely.
2. Enter **Download Mode** by connecting the phone to the computer with a USB cable while simultaneously holding the **Volume Up (+)** and **Volume Down (-)** button combination.

<p align="center">
  <img src="../assets/download_mode_warning.jpg" alt="The Download Mode warning screen" width="350">
</p>

3. When the warning screen `Warning - A custom OS can cause critical problems in phone [...]` appears, press the **Volume Up (+)** button to continue booting into Download Mode (pressing **Volume Down (-)** instead cancels and reboots the device normally).

<p align="center">
  <img src="../assets/download_mode_device_state.jpg" alt="The Download Mode screen showing the device's KG STATE, FRP LOCK, OEM LOCK, and WARRANTY VOID values" width="550">
</p>

4. On the Download Mode screen, find the **KG STATE** entry and make sure it shows the value **Checking**. If its value shows as **Prenormal** or anything else - go to this documentation page: [Working Around a KG State Lock When OEM Unlocking Is Unavailable](../../troubleshooting/01-kg-state-oem-unlock-bypass.md)!
5. Below the **KG STATE** entry is the **FRP LOCK** entry, regarding the FRP protection state. Make sure the value is set to **OFF** - if it still shows **ON**, go back to steps 1.2 and 1.3 and make sure the Google account and Samsung account were correctly signed out on the device.
6. Next, find the **OEM LOCK** line. It should show the value **OFF** (unlocked) - if it still shows **ON**, go back to step 1.5 and make sure OEM unlocking was saved correctly.
7. Also check the **WARRANTY VOID** line. At this stage (before any flashing) it should show the value **0x0** (or **0x1** if any changes have already been made to the device over its lifetime).

> 💡 **Important!**
>
> The value **WARRANTY VOID: 0x1** will appear **automatically and irreversibly** after the first flash of custom software (which happens in the next chapter) - this is expected and not an error. Still, it's worth checking it now, before flashing, to be sure of the device's starting state. Changing this value is completely irreversible and voids the manufacturer's warranty on the device.

---

Once you've confirmed that the **KG STATE** variable shows **Checking**, **FRP LOCK** shows **OFF**, and **OEM LOCK** shows **OFF** - your device is fully prepared to have the Linux system flashed onto it!
