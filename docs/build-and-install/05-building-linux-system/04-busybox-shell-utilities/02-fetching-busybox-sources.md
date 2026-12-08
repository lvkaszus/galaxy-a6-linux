# 2. Fetching the BusyBox Sources

## 2.1. Introduction

The BusyBox sources are tracked in this project as a **git submodule**, pointing to the `1_36_stable` branch of the widely used mirror `https://github.com/mirror/busybox.git`, placed at the path `external/packages/busybox`.

> 💡 **Important!**
>
> If you cloned this project's repository with the `--recurse-submodules` option (or an equivalent command initializing the submodules right after cloning), the BusyBox sources are **already present** in the `external/packages/busybox` directory and you don't need to perform any additional steps - you can go straight to section [2.2. Verifying Whether the Sources Have Already Been Fetched](#22-verifying-whether-the-sources-have-already-been-fetched) to verify this.
>
> If instead you cloned the repository with a plain `git clone`, without initializing the submodules, the `external/packages/busybox` directory will be **empty** - in that case, go to section [2.3. Manually Fetching the Submodule Sources](#23-manually-fetching-the-submodule-sources), which describes how to fetch the missing sources.

---

## 2.2. Verifying Whether the Sources Have Already Been Fetched

From the project's root directory, we check the state of all registered submodules with the command:

```bash
git submodule status
```

Example output if the BusyBox sources **have already been fetched correctly**:

```
galaxy-a6-linux@builder:~/galaxy-a6-linux$ git submodule status
[...]
 1a64f6a20aaf6ea4dbba68bbfa8cc1ab7e5c57c4 external/packages/busybox (1_12_0-8278-g1a64f6a20)
[...]

galaxy-a6-linux@builder:~/galaxy-a6-linux$
```

> ⚠️ **WARNING! The fragment in parentheses is NOT the name of the fetched branch!**
>
> The text in parentheses (e.g. `1_12_0-8278-g1a64f6a20`) is the result of running `git describe` inside the submodule - that is, the **nearest tag reachable backward** in the commit history, together with the number of commits separating it from the currently fetched state. **This is not information about which branch you actually fetched.**
>
> In BusyBox's case this can be especially misleading - the `1_36_stable` branch, which we actually fetch in this project, might not contain any of the newer tags (e.g. `1_36_0`, `1_36_1`) in its history, if those tags were created on a different line of development (e.g. on `master`) that was never merged back into this specific stable branch. As a result, `git describe` "falls back" all the way to a much older tag (in the example above: `1_12_0`), even though the actually fetched version of the code is much newer (as shown by the large number of commits separating it from that tag - `8278` in the example above).
>
> **This is exactly why, in section 2.4, we verify the real version directly from the `Makefile` file, instead of relying on this description** - it's the only fully trustworthy source of information about the actually fetched BusyBox version.

Example output if the BusyBox sources **have not been fetched yet**:

```
galaxy-a6-linux@builder:~/galaxy-a6-linux$ git submodule status
[...]
-1a64f6a20aaf6ea4dbba68bbfa8cc1ab7e5c57c4 external/packages/busybox
[...]

galaxy-a6-linux@builder:~/galaxy-a6-linux$
```

> 💡 **Important!**
>
> The key thing is the character at the very start of the line for `external/packages/busybox`:
> - A **space** before the commit hash means the submodule is initialized, and its sources have been fetched and match the version registered in this project.
> - A **`-` character** before the hash means the submodule **has not yet been initialized** - the `external/packages/busybox` directory exists (as an empty entry in the repository tree), but contains no source files.
>
> You can additionally confirm this by checking the contents of the directory itself:
>
> ```bash
> ls external/packages/busybox
> ```
>
> An empty result from this command (no files at all) confirms that the sources haven't been fetched.

**If the verification above confirmed that the sources have already been fetched (a space before the commit hash) - you can skip the next section and go straight to [2.4. Verifying the Fetched Version](#24-verifying-the-fetched-version).**

---

## 2.3. Manually Fetching the Submodule Sources

If the previous section showed that the BusyBox sources haven't been fetched yet, we initialize and fetch them manually, pointing specifically at this one submodule:

```bash
git submodule update --init external/packages/busybox
```

Example, correct output of the command above:

```
galaxy-a6-linux@builder:~/galaxy-a6-linux$ git submodule update --init external/packages/busybox
Cloning into '/home/galaxy-a6-linux/galaxy-a6-linux/external/packages/busybox'...
Submodule path 'external/packages/busybox': checked out '1a64f6a20aaf6ea4dbba68bbfa8cc1ab7e5c57c4'

galaxy-a6-linux@builder:~/galaxy-a6-linux$
```

> 💡 **Important!**
>
> The `--init` flag initializes the submodule based on the entry in the `.gitmodules` file (the repository's URL and the target path `external/packages/busybox` are already recorded in this project - you don't need to provide them manually), and then fetches exactly the commit of the `1_36_stable` branch that was registered in this project at the time the submodule was added.
>
> If you'd rather initialize **all** of this project's submodules right away (not just BusyBox, if you're also planning to move on to the e2fsprogs and `mkbootimg-osm0sis` / `dtbTool-exynos` tools parts in the meantime), you can use this instead:
>
> ```bash
> git submodule update --init --recursive --depth 1
> ```

> ⚠️ **WARNING!**
>
> As with cloning specific Linux kernel tags (see chapter [2. Choosing a Version and Fetching the Linux Kernel Sources](../02-linux-kernel/02-choosing-version-and-fetching-kernel-sources.md)), the submodule is checked out in a **"detached HEAD"** state - it points directly to the specific, registered commit, not to the active `1_36_stable` branch. This is completely normal and expected behavior - you don't need to worry about it, as long as you're not planning to commit your own changes directly inside the BusyBox sources.

---

## 2.4. Verifying the Fetched Version

Regardless of which path brought you here (the submodule fetched automatically while cloning, or manually in the previous section), it's worth confirming that the fetched version of the BusyBox sources matches the expected `1_36_stable` branch. The version number is recorded right at the start of the `Makefile` file in the source directory:

> 💡 Reminder: make sure you're in the project's root directory - otherwise the command below will return a `No such file or directory` error.

```bash
head -n 5 external/packages/busybox/Makefile
```

Example, correct output of the above command:

```
galaxy-a6-linux@builder:~/galaxy-a6-linux$ head -n 5 external/packages/busybox/Makefile
VERSION = 1
PATCHLEVEL = 36
SUBLEVEL = 1
EXTRAVERSION =
NAME = Unnamed

galaxy-a6-linux@builder:~/galaxy-a6-linux$
```

**If the output above confirms version `1.36.x` (matching the `1_36_stable` branch), the BusyBox sources are correctly fetched and ready for further configuration and compilation.**
