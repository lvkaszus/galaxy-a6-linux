# 7. Preparing the Output Files

## 7.1. Copying the Files to out/

As with all other parts of this documentation, the verified output files go into the `out/` directory - in this case, into a new `out/stock-firmware/` subdirectory. Still in `build/stock-firmware/` (from the previous chapter):

```bash
mkdir -p ../../out/stock-firmware
cp -p *.tar.md5 ../../out/stock-firmware/
```

> 💡 We copy only the `.tar.md5` files (saved by samloader-rs in section 4.3, or unpacked in section 6.1 with method 2), not any `.zip` - these files are what you actually need (for Heimdall after unpacking, or as the source of the WiFi/Bluetooth blobs later in the documentation).

## 7.2. Verification

```bash
ls -lh ../../out/stock-firmware/
```

Check that you see all five `.tar.md5` files (BL, AP, CP, CSC, HOME_CSC - see section 4.3) at reasonable sizes, matching what you saw in section 6.1/6.4.

---

**The factory software is now safely saved in `out/stock-firmware/` - you have a restore point and a source of WiFi/Bluetooth blobs for later. You can now move on to extracting the blobs.**
