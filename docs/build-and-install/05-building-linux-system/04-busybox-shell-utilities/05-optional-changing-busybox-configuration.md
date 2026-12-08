# 5. [OPTIONAL] Changing the BusyBox Configuration

## 5.1. Introduction

The BusyBox configuration shipped with this project (`src/configs/busybox.config`) is fully sufficient to build a working package, so you can **skip** this chapter. It's useful if you want to add or remove an applet, enable or disable a feature of some applet, or deliberately answer the questions about new options after a BusyBox version change (the package answers them for you with default values, see section 3.3).

You change the configuration in a **separate, private copy of the sources** (outside the `external/packages/busybox` submodule, which stays untouched), and save the finished file back to `src/configs/busybox.config`. The next package build (chapter 4) will automatically use it.

---

## 5.2. A Private Copy of the Sources with the Configuration

From the project's root directory:

```bash
mkdir -p build/busybox-config
cp -a external/packages/busybox/. build/busybox-config/
rm -f build/busybox-config/.git
cd build/busybox-config
make mrproper
cp ../../src/configs/busybox.config .config
```

`cp -a` copies the whole source tree (including hidden files), `rm -f .git` removes the pointer to the parent repository, and `make mrproper` cleans the tree back to its initial state, the same way the `PKGBUILD` does.

---

## 5.3. [OPTIONAL] Fixing `menuconfig` on GCC 14 or Newer

If `make menuconfig` (section 5.4) returns an `Unable to find the ncurses libraries` error, even though the `ncurses` library is installed, apply the provided patch. From inside the private copy (`build/busybox-config`), first check that it applies cleanly, without actually applying it (a "dry run"):

```bash
git apply --check ../../src/patches/busybox/1_36_stable/0001-kconfig-lxdialog-fix-check-lxdialog.sh-for-GCC-14.patch
```

If the command returns no message, apply the patch:

```bash
git apply ../../src/patches/busybox/1_36_stable/0001-kconfig-lxdialog-fix-check-lxdialog.sh-for-GCC-14.patch
```

> 💡 **Important!** Instead of `git apply` you can use the classic `patch` tool:
>
> ```bash
> patch -p1 --dry-run < ../../src/patches/busybox/1_36_stable/0001-kconfig-lxdialog-fix-check-lxdialog.sh-for-GCC-14.patch
> patch -p1 < ../../src/patches/busybox/1_36_stable/0001-kconfig-lxdialog-fix-check-lxdialog.sh-for-GCC-14.patch
> ```

**Description of the patch.** It fixes a known, reported BusyBox bug ([Bug #16186 - "make menuconfig exiting because of ncurses error"](https://web.archive.org/web/20241009202342/https://bugs.busybox.net/show_bug.cgi?id=16186)), which shows up on build machines with **GCC version 14 or newer**. Without the patch, `make menuconfig` fails with a misleading message, even though `ncurses` is correctly installed:

```
*** Unable to find the ncurses libraries or the
*** required header files.
*** 'make menuconfig' requires the ncurses libraries.
***
*** Install ncurses (ncurses-devel) and try again.
***
make[3]: *** [.../scripts/kconfig/lxdialog/Makefile:15: scripts/kconfig/lxdialog/dochecklxdialog] Error 1
```

The real cause is the `check-lxdialog.sh` script, which tries to compile a minimal test program written as `main() {}`. The missing explicit return type (`int`) was, for decades, only a compiler warning, and GCC 14 raised it to an error (`-Wimplicit-int`). The compilation test fails, and the script incorrectly interprets this as a missing `ncurses` library. The patch adds an explicit return type and removes the `2>/dev/null` redirection, so that any other, genuine ncurses-related error will show its real content:

```diff
diff --git a/scripts/kconfig/lxdialog/check-lxdialog.sh b/scripts/kconfig/lxdialog/check-lxdialog.sh
index 5075ebf2d..c644d1d48 100755
--- a/scripts/kconfig/lxdialog/check-lxdialog.sh
+++ b/scripts/kconfig/lxdialog/check-lxdialog.sh
@@ -45,9 +45,9 @@ trap "rm -f $tmp" 0 1 2 3 15

 # Check if we can link to ncurses
 check() {
-        $cc -x c - -o $tmp 2>/dev/null <<'EOF'
+        $cc -x c - -o $tmp <<'EOF'
 #include CURSES_LOC
-main() {}
+int main() { return 0; }
 EOF
 	if [ $? != 0 ]; then
 	    echo " *** Unable to find the ncurses libraries or the"       1>&2
```

---

## 5.4. Changing the Configuration (`make oldconfig` and `make menuconfig`)

First update the configuration with the options that appeared in this BusyBox version. **`make oldconfig`** is an interactive command: for every new option it asks whether to enable it (you confirm the suggested answer with the **Enter** key):

```bash
make oldconfig
```

Then, if you want to manually review or change options (add or remove an applet, enable or disable an applet's feature), run the configuration interface, the same one used for the Linux kernel:

```bash
make menuconfig
```

After saving the changes in `menuconfig`, copy the finished file back into the project:

```bash
cp .config ../../src/configs/busybox.config
cd ../..
```

> ⚠️ **WARNING!** The changed configuration must still contain `CONFIG_STATIC=y`. BusyBox in the initramfs runs without any libraries, so a dynamically linked build will not run on the phone. You can check this with the command `grep CONFIG_STATIC= src/configs/busybox.config`.

---

## 5.5. Rebuilding the Package

After changing `src/configs/busybox.config`, build the package again, the same way as in section 4.2 (`CARCH=aarch64 makepkg -f -d` in `packages/galaxy-a6-busybox`). If the changed configuration is meant to reach a device that already has `galaxy-a6-busybox` installed, bump `pkgrel` in the `PKGBUILD` (e.g. from `1` to `2`), since `pacman` only updates packages when the release number is higher.

---

**The BusyBox part is complete. The `galaxy-a6-busybox` package is ready in `out/pacman/`.**
