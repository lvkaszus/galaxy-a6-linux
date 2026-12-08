# 1. Working Around a KG State Lock When OEM Unlocking Is Unavailable

## 1.1. Introduction

**KG State** (Knox Guard State) is a Samsung security mechanism that verifies whether a device has been properly registered and activated on the manufacturer's servers. If the phone hasn't gone through this registration - most commonly on devices bought secondhand, imported from abroad, or ones that had a factory reset performed too quickly without an internet connection beforehand - the **KG STATE** variable visible in Download Mode shows **Prenormal** instead of the expected **Checking**.

The result of this state is a **complete disappearance (or graying out) of the OEM unlocking switch** in Developer options - and without that switch, the device's bootloader can't be unlocked, which makes any further flashing of custom software, described later in this documentation, impossible!

Under normal conditions, this mechanism relies on a **local time counter**, tracking how many days have passed since the last event that triggered it. Events that reset this counter include, among others:

- restoring the device to factory settings (factory reset),
- installing official Samsung software (e.g. through Heimdall),
- locking and then unlocking the OEM option again.

Until **exactly 7 days (168 hours)** of continuous device operation with an active network connection have passed since such an event, without a restart in between - the device stays in the **Prenormal** state. Regardless of whether the bootloader was previously unlocked, entering this state causes the **OEM unlocking** switch to become hidden or grayed out in Developer options.

In addition, if **OEM unlocking was already enabled before** (i.e. the bootloader was actually unlocked before the counter got reset) - **the device imposes one additional restriction: it will only accept official images released by Samsung!** Trying to flash a custom image (e.g. through Heimdall) will fail with an error along the lines of **`Only official released binaries are allowed to be flashed (PARTITION_NAME)`**, e.g. `(RECOVERY)` or `(BOOT)`.

Waiting out the full 7 days is impractical for most users. The procedure below lets you avoid having to wait out that period, by exploiting the way the device locally refreshes its verification state based on the system clock. The **order of operations** here is critical:

1. **First**, we force the device to contact Samsung's server at the current, correct system date (by checking for update availability) - the device then saves a fresh timestamp of this verification locally.
2. **Only after that**, we turn the system date back 7 days. On the next security state check (e.g. after a restart), the device compares the previously saved timestamp against the new, rolled-back system date - which, in practice, for many older Samsung models, is enough for the local counter to consider the required period satisfied, even though only minutes have actually passed - not days.

> 💡 **Important!**
>
> Samsung has never officially confirmed or documented the exact mechanism behind this workaround - the explanation above is based on years of empirical observations from the XDA Developers community, not on official manufacturer documentation. The effectiveness of this method has varied depending on the Android version and may have changed over time as things changed on Samsung's end - if the procedure below doesn't produce the expected result the first time, it's worth waiting a few hours and trying again.

---

## 1.2. Connecting the Device to the Internet

The entire procedure relies on the phone communicating with Samsung's servers, so the first step has to be giving the device an active network connection.

1. Open the **Settings** app.
2. Go to the **Connections** section.
3. Go to the **Wi-Fi** section.
4. Select the Wi-Fi network you want to connect the phone to, and return to the main screen of the **Settings** app.

---

## 1.3. Enabling Developer Options

To be able to disable automatic system updates in the next steps (necessary to prevent a new Android version from accidentally installing during this procedure), we first need to unlock the hidden **Developer options** menu.

1. From the main screen of the **Settings** app, go to the **About phone** section.
2. Go to the **Software information** section.
3. Find the **Build number** entry.
4. Tap the **Build number** entry **7 times in a row**. After a few taps, a counter should appear showing the remaining taps needed to unlock it.
5. After the seventh tap, if you have a screen lock enabled, you'll be asked for your screen lock code. Enter it to confirm the action.
6. A message will appear confirming that **Developer mode has been turned on**. After seeing this message, return to the main screen of the **Settings** app.

---

## 1.4. Disabling Automatic Android System Updates

This step is an important safeguard - later in the procedure we'll deliberately prompt the phone to check for update availability, but our goal is only to trigger the server registration process, not to actually download and install new software. Disabling automatic updates prevents a situation where the phone starts installing something in the background on its own before we manage to interrupt the process manually.

1. From the main screen of the **Settings** app, go to the **Developer options** section.
2. Find the **Auto update system** option and tap it to disable automatic system updates.

---

## 1.5. Checking for Available Updates to Register the Phone on Samsung's Servers

This is the **most important step of the entire procedure** - it's precisely this query to the update server (regardless of whether any update is actually available) that refreshes the local timestamp of the device's last verification, which we'll use in the next step to trick the KG State counter.

1. From the main screen of the **Settings** app, go to the **Software update** section.
2. Tap the **Download and install** option.
3. A **Connecting to server** message will appear at the bottom of the screen - this is the moment the phone actually contacts Samsung's servers and refreshes its local verification timestamp, which is the important part right now. Only after this process finishes will the device start checking for available updates.
4. After a moment, a screen describing the state of available updates will appear. If any updates are available - **CANCEL THE DOWNLOAD AND DO NOT INSTALL ANY NEW UPDATES!** The timestamp refresh we need has already happened - further downloading and installing isn't necessary, and could only needlessly complicate the later steps of this documentation (installing official software resets the counter from scratch).
5. Return to the main screen of the **Settings** app.

---

## 1.6. Turning the Device's Current Date Back 7 Days

Rolling back the system clock at this point is meant to trick the local time counter the device uses to check whether the required grace period has passed since the last verification (refreshed in the previous step). By turning the date back 7 days relative to the freshly saved timestamp, on the next security state check the device incorrectly calculates that the full required period has already elapsed.

1. From the main screen of the **Settings** app, go to the **General management** section.
2. Go to the **Date and time** section.
3. Uncheck the **Automatic date and time** option.
4. Tap the **Set date** field and change the date **EXACTLY 7 DAYS BACK**.
5. After selecting the correct date, tap the **Done** button to confirm the changes.
6. Fully exit the **Settings** app.

> ⚠️ **WARNING!**
>
> Precision matters for this step - rolling back the date by a number of days other than 7 may not produce the expected result. Make sure the date is set exactly!

---

## 1.7. Restarting the Phone

For the system date change and the registration state to be fully applied by the system, the device needs to be restarted.

1. Hold down the **Power** button.
2. When the power options appear, tap **Restart** and confirm by tapping again.
3. Wait for the phone to restart.

---

## 1.8. Checking in Settings Whether the KG State Lock Has Been Disabled

After the restart, we can quickly verify within Android itself whether the procedure worked - without needing to go into Download Mode yet.

1. After the phone restarts, open the **Settings** app and go to the **Developer options** section.
2. The previously missing **OEM unlocking** option should now appear. If you see this option - it means the KG State lock has been disabled!

> ⚠️ **WARNING!**
>
> If, after performing all the steps above, the **OEM unlocking** option still isn't visible - try repeating the procedure starting from step 1.5, checking for update availability again at the current date, then rolling the clock back 7 days again. In some cases, this method requires several repetitions before the device's local counter is successfully tricked!

---

## 1.9. Checking in Download Mode Whether the KG State Lock Has Been Disabled

The final and most reliable confirmation of the state change is direct verification in Download Mode, where the actual value of the **KG STATE** variable, read straight from the device's bootloader, is visible.

1. Hold down the **Power** button.
2. When the power options appear, tap **Power off** and confirm by tapping again.
3. Wait for the phone to turn off.
4. Once the device is off, hold down both the **Volume Up (+)** and **Volume Down (-)** buttons together and simultaneously connect the phone to a computer with a USB cable to enter Download Mode.
5. When the warning screen `Warning - A custom OS can cause critical problems in phone [...]` appears, press the **Volume Up (+)** button to continue booting into Download Mode.
6. Check the value of the **KG STATE** variable - it should now correctly show **Checking** instead of **Prenormal** or anything else.
7. After checking the KG STATE value, hold down the **Volume Down (-)** and **Power** buttons together to exit Download Mode and restart the device.

> ⚠️ **WARNING!**
>
> If, after performing all the steps above, the KG STATE variable still shows **Prenormal** - try repeating the procedure starting from step 1.5, checking for update availability again at the current date, then rolling the clock back 7 days again. In some cases, this method requires several repetitions before the device's local counter is successfully tricked!

---

## 1.10. Restoring the Previous Date, Time, and Automatic System Update Settings

After successfully confirming the KG State change, it's worth restoring the device to its normal configuration before moving on to the rest of the documentation.

1. From the main screen of the **Settings** app, go to the **Developer options** section.
2. Find the previously unchecked **Auto update system** option and tap it to re-enable automatic system updates.
3. Return to the main screen of the **Settings** app, then go to the **General management** section.
4. Go to the **Date and time** section.
5. Check the previously unchecked **Automatic date and time** option.
6. Fully exit the **Settings** app.

---

**The KG State lock has been successfully disabled, and the OEM unlocking option is now visible and available in Developer options - the device is ready to continue the flashing preparation process!**

Go back to [1. Preparing the Device for Flashing](../build-and-install/06-flashing-the-system/01-preparing-device-for-flashing.md) to continue with the next steps.
