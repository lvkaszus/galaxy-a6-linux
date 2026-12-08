# 2. Fetching the e2fsprogs Sources

## 2.1. Introduction

The e2fsprogs sources are tracked in this project as a **git submodule**, pointing at the canonical repository `https://git.kernel.org/pub/scm/fs/ext2/e2fsprogs.git`, placed at the path `external/packages/e2fsprogs`.

> ⚠️ **WARNING! A key difference from the BusyBox submodule!**
>
> In chapter [4. BusyBox Shell Utilities](../04-busybox-shell-utilities/01-busybox-build-dependencies.md) (see chapter [2. Fetching the BusyBox Sources](../04-busybox-shell-utilities/02-fetching-busybox-sources.md)) the submodule was pinned to the stable **branch** `1_36_stable` - i.e. a moving line of commits still being developed.
>
> The e2fsprogs submodule in this project is pinned differently - to a **specific, frozen release tag: `v1.47.4`**. e2fsprogs has no dedicated, versioned stable branches (unlike the Linux kernel or BusyBox) - the only branches in this repository are `master`, `next`, `maint` and a few branches related to distribution packaging, while individual releases are marked exclusively with tags (`v1.47.4`, `v1.47.3`, etc.) sitting on the `master` branch.
>
> This difference has a direct, positive effect on the rest of this chapter - **the e2fsprogs submodule does not suffer from the misleading `git describe` problem**, described in the analogous warning for BusyBox (see section 2.2 of that chapter). Since we are standing exactly on a tag, not somewhere in the middle of branch history, `git describe` will always return a fully reliable, exact result here.

> 💡 **Important!**
>
> If you cloned this project's repository with the `--recurse-submodules` option (or an equivalent command initializing submodules right after cloning), the e2fsprogs sources **are already** in the `external/packages/e2fsprogs` directory and you don't need to take any additional steps - you can go straight to section [2.2. Verifying Whether the Sources Have Already Been Fetched](#22-verifying-whether-the-sources-have-already-been-fetched) to verify this.
>
> If instead you cloned the repository with plain `git clone`, without initializing submodules, the `external/packages/e2fsprogs` directory will be **empty** - in that case go to section [2.3. Manually Fetching the Submodule Sources](#23-manually-fetching-the-submodule-sources), which describes how to fetch the missing sources.

---

## 2.2. Verifying Whether the Sources Have Already Been Fetched

From the project's root directory, check the status of all registered submodules with:

```bash
git submodule status
```

Example output if the e2fsprogs sources **have already been fetched correctly**:

```
galaxy-a6-linux@builder:~/galaxy-a6-linux$ git submodule status
[...]
 7ee1d505ef3b37831215f490411f346fe57e9053 external/packages/e2fsprogs (v1.47.4)
[...]

galaxy-a6-linux@builder:~/galaxy-a6-linux$
```

> 💡 **Important!**
>
> Unlike the analogous output for BusyBox, the fragment in parentheses (`v1.47.4`) **is fully reliable information** about the fetched version here - it exactly matches the release tag registered in this project. This follows from the difference described in section 2.1: the submodule sits exactly on the commit marked by the tag, not somewhere deep in the development branch's history.

Example output if the e2fsprogs sources **have not been fetched yet**:

```
galaxy-a6-linux@builder:~/galaxy-a6-linux$ git submodule status
[...]
-7ee1d505ef3b37831215f490411f346fe57e9053 external/packages/e2fsprogs
[...]

galaxy-a6-linux@builder:~/galaxy-a6-linux$
```

> 💡 **Important!**
>
> The key thing is the character right at the start of the line for `external/packages/e2fsprogs`:
> - A **space** before the commit hash means the submodule is initialized, and its sources are fetched and match the version registered in this project.
> - A **`-` character** before the hash means the submodule **has not been initialized yet** - the `external/packages/e2fsprogs` directory exists (as an empty entry in the repository tree), but contains no source files.
>
> You can further confirm this by checking the contents of the directory itself:
>
> ```bash
> ls external/packages/e2fsprogs
> ```
>
> An empty result from this command (no files at all) confirms that the sources have not been fetched.

**If the above check confirmed that the sources have already been fetched (a space before the commit hash) - you can skip the next section and go straight to [2.4. Verifying the Fetched Version](#24-verifying-the-fetched-version).**

---

## 2.3. Manually Fetching the Submodule Sources

If the previous section showed that the e2fsprogs sources have not been fetched yet, we initialize and fetch them manually, pointing specifically at this one submodule:

```bash
git submodule update --init external/packages/e2fsprogs
```

Example, correct output of the above command:

```
galaxy-a6-linux@builder:~/galaxy-a6-linux$ git submodule update --init external/packages/e2fsprogs
Cloning into '/home/galaxy-a6-linux/galaxy-a6-linux/external/packages/e2fsprogs'...
Submodule path 'external/packages/e2fsprogs': checked out '7ee1d505ef3b37831215f490411f346fe57e9053'

galaxy-a6-linux@builder:~/galaxy-a6-linux$
```

> 💡 **Important!**
>
> The `--init` flag initializes the submodule based on the entry from the `.gitmodules` file (the repository URL and the target path `external/packages/e2fsprogs` are already recorded in this project - you don't need to provide them manually), and then fetches exactly the commit marked with the `v1.47.4` tag that was registered in this project at the time the submodule was added.
>
> If you'd rather initialize **all** submodules of this project right away (not just e2fsprogs, in case you're also planning to move on to the parts on BusyBox and the `mkbootimg-osm0sis` / `dtbTool-exynos` tools), you can use this instead:
>
> ```bash
> git submodule update --init --recursive --depth 1
> ```

> ⚠️ **WARNING!**
>
> Just as with cloning specific tags of the Linux kernel and the BusyBox submodule (see chapters [2. Choosing the Version and Fetching the Linux Kernel Sources](../02-linux-kernel/02-choosing-version-and-fetching-kernel-sources.md) and [2. Fetching the BusyBox Sources](../04-busybox-shell-utilities/02-fetching-busybox-sources.md) respectively), the submodule ends up checked out in a **"detached HEAD"** state - pointing directly at a specific, registered commit. This is completely normal and expected behavior - and in the case of e2fsprogs it is in fact the **only possible** state, since the submodule is pinned to a tag, not to a branch (which we could theoretically "actively track"). You don't need to worry about this, as long as you don't plan to commit your own changes directly inside the e2fsprogs sources.

---

## 2.4. Verifying the Fetched Version

Regardless of which path you took to get here (submodule fetched automatically when cloning, or manually in the previous section), it's worth confirming that the fetched version of the e2fsprogs sources matches the expected `v1.47.4` tag. The version number is stored in the `version.h` file, in the main source directory:

> 💡 Reminder: make sure you're in the project's root directory - otherwise the command below will return a `No such file or directory` error.

```bash
cat external/packages/e2fsprogs/version.h
```

Example, correct output of the above command:

```
galaxy-a6-linux@builder:~/galaxy-a6-linux$ cat external/packages/e2fsprogs/version.h
/*
 * version.h --- controls the version number printed by the e2fs
 * programs.
 *
 * Copyright 1995, 1996, 1997, 1998, 1999, 2000, 2001, 2002, 2003,
 * 2004, 2005, 2006, 2007, 2008, 2009, 2010, 2011, 2012, 2013, 2014,
 * 2015, 2016, 2017, 2018, 2019, 2020, 2021, 2022, 2023, 2024, 2025 by
 * Theodore Ts'o.  This file may be redistributed under the GNU
 * General Public License v2.
 */

#define E2FSPROGS_VERSION "1.47.4"
#define E2FSPROGS_DATE "6-Mar-2025"

galaxy-a6-linux@builder:~/galaxy-a6-linux$
```

> 💡 **Important!**
>
> Since the e2fsprogs submodule is pinned to a tag, not a branch, the verification described in this section has a somewhat different character here than the analogous step for BusyBox - it serves rather as an **additional confirmation, independent of git** (e.g. in case of a mistake when manually adding the submodule in the future, or as clear evidence straight from the source code), rather than as a way to work around the misleading `git describe` - as already established in section 2.1, this problem doesn't occur here at all. You can rely equally well on the plain `git submodule status` output from section 2.2.

**If the above output confirms version `1.47.4` (matching the registered `v1.47.4` tag), the e2fsprogs sources are correctly fetched and ready for further configuration and compilation.**
