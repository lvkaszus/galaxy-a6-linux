# 3. Identifying the Required Firmware Version

## 3.1. The Exact Version or the Latest Available?

You already have the model, build number, and CSC from Part [2. Device Identification](../02-device-identification.md) - but which specific firmware should you download?

- For a **restore point**, firmware **identical to what's currently on the phone** fits best - exactly the build number you already noted down.
- For **WiFi/Bluetooth blobs** (later in the documentation), essentially any firmware version for your model and region will work - these drivers rarely change between updates.

> ⚠️ **WARNING!** Samsung's servers usually only keep the **latest** available firmware version for a given model and CSC - older versions (including the one that might currently be on your phone) are often no longer available for download. If the latest available version differs from your build number - that's normal, not an error. Download the latest available one - it will still come from the correct model/CSC and will work as a restore point and blob source, just won't be bit-identical to what you currently have installed.

## 3.2. Checking the Available Version

Each of the two methods in the following sections has its own way of checking which version is currently available for download for your model and CSC - samloader-rs has a dedicated command for this (`check-update`, section 4), while samfw.com shows it directly on the site. You don't need to determine this separately here - you'll do it as the first step in the section corresponding to your chosen method.

---

**Now that you know what you're looking for, continue with the two download methods. Method 1 (samloader-rs) is the next section, and Method 2 (samfw.com) follows it. Use only the one you prefer and skip the other.**
