# 2. Fetching the mkbootimg-osm0sis Sources

## 2.1. Introduction

The mkbootimg-osm0sis sources are tracked in this project as a **git submodule**, pointing at the repository `https://github.com/osm0sis/mkbootimg`, placed at the path `external/tools/mkbootimg-osm0sis`, pinned to the release tag **`2022.11.09`**.

> 💡 **Important!**
>
> **A third, yet different tag naming convention!**
>
> We've already seen two different conventions in this project - semantic version numbers with a `v` prefix for e2fsprogs (`v1.47.4`) and without a prefix for dtbtool-exynos (`1.1.0`). The mkbootimg-osm0sis repository uses **yet another** convention - tags in **date** format (`YYYY.MM.DD`, e.g. `2022.11.09`), instead of a version number at all. This isn't a mistake or an oversight - it's simply a different, fully valid way of marking releases, adopted by this particular author.

> ⚠️ **WARNING!**
>
> **This repository has a much bigger history than its file contents might suggest!**
>
> mkbootimg-osm0sis is a fork of the historical `CyanogenMod/android_system_core` - the **entire**, enormous `system/core` monorepo from the AOSP tree, not just the `mkbootimg.c` file itself. Even though only four source files are visible in the repository today (`mkbootimg.c`, `unpackbootimg.c`, `bootimg.h`, the `libmincrypt/` directory), the **entire history** of this huge, original monorepo trails behind it - at the time of writing this documentation, that's over **5600 commits**. Unlike dtbtool-exynos (where shallow cloning was a nice bonus, but changed little in practice), here **`--depth 1` really matters** - a full clone would mean fetching a multi-gigabyte history practically unrelated to what you actually need.

> 💡 **Important!**
>
> If you cloned this project's repository with the `--recurse-submodules` option (or an equivalent command initializing submodules right after cloning), the mkbootimg-osm0sis sources **are already** in the `external/tools/mkbootimg-osm0sis` directory and you don't need to take any additional steps - you can go straight to section [2.2. Verifying Whether the Sources Have Already Been Fetched](#22-verifying-whether-the-sources-have-already-been-fetched) to verify this.
>
> If instead you cloned the repository with plain `git clone`, without initializing submodules, the `external/tools/mkbootimg-osm0sis` directory will be **empty** - in that case go to section [2.3. Manually Fetching the Submodule Sources](#23-manually-fetching-the-submodule-sources), which describes how to fetch the missing sources.

---

## 2.2. Verifying Whether the Sources Have Already Been Fetched

From the project's root directory, check the status of all registered submodules with:

```bash
git submodule status
```

Example output if the mkbootimg-osm0sis sources **have already been fetched correctly**:

```
galaxy-a6-linux@builder:~/galaxy-a6-linux$ git submodule status
[...]
 2375c167cbcb10d1ea2c357b7f0a90625462f9be external/tools/mkbootimg-osm0sis (2022.11.09)
[...]

galaxy-a6-linux@builder:~/galaxy-a6-linux$
```

> 💡 **Important!**
>
> Exactly as with e2fsprogs and dtbtool-exynos, the fragment in parentheses (`2022.11.09`) is **fully reliable information** about the fetched version here - it exactly matches the release tag registered in this project. The submodule sits exactly on the commit marked with this tag, not somewhere deep in the development branch's history - `git describe` (used internally by `git submodule status`) therefore always returns a fully reliable result here, despite the enormous repository history described in section 2.1.

Example output if the mkbootimg-osm0sis sources **have not been fetched yet**:

```
galaxy-a6-linux@builder:~/galaxy-a6-linux$ git submodule status
[...]
-2375c167cbcb10d1ea2c357b7f0a90625462f9be external/tools/mkbootimg-osm0sis
[...]

galaxy-a6-linux@builder:~/galaxy-a6-linux$
```

> 💡 **Important!**
>
> The key thing is the character right at the start of the line for `external/tools/mkbootimg-osm0sis`:
> - A **space** before the commit hash means the submodule is initialized, and its sources are fetched and match the version registered in this project.
> - A **`-` character** before the hash means the submodule **has not been initialized yet** - the `external/tools/mkbootimg-osm0sis` directory exists (as an empty entry in the repository tree), but contains no source files.
>
> You can further confirm this by checking the contents of the directory itself:
>
> ```bash
> ls external/tools/mkbootimg-osm0sis
> ```
>
> An empty result from this command (no files at all) confirms that the sources have not been fetched.

**If the above check confirmed that the sources have already been fetched (a space before the commit hash) - you can skip the next section and go straight to [2.4. Verifying the Fetched Version](#24-verifying-the-fetched-version).**

---

## 2.3. Manually Fetching the Submodule Sources

If the previous section showed that the mkbootimg-osm0sis sources have not been fetched yet, we initialize and fetch them manually, pointing specifically at this one submodule:

> ⚠️ **WARNING!**
>
> **Always use `--depth 1` with this particular submodule!**
>
> As explained in section 2.1, this repository carries over 5600 commits inherited from the original AOSP `system/core` monorepo. Omitting `--depth 1` will result in fetching **all** of that history - unnecessarily, taking multiple gigabytes, and noticeably longer than for the other submodules of this project.

```bash
git submodule update --init --depth 1 external/tools/mkbootimg-osm0sis
```

Example, correct output of the above command:

```
galaxy-a6-linux@builder:~/galaxy-a6-linux$ git submodule update --init --depth 1 external/tools/mkbootimg-osm0sis
Cloning into '/home/galaxy-a6-linux/galaxy-a6-linux/external/tools/mkbootimg-osm0sis'...
Submodule path 'external/tools/mkbootimg-osm0sis': checked out '2375c167cbcb10d1ea2c357b7f0a90625462f9be'

galaxy-a6-linux@builder:~/galaxy-a6-linux$
```

> 💡 **Important!**
>
> The `--init` flag initializes the submodule based on the entry from the `.gitmodules` file (the repository URL and the target path `external/tools/mkbootimg-osm0sis` are already recorded in this project - you don't need to provide them manually), and then fetches exactly the commit marked with the `2022.11.09` tag that was registered in this project at the time the submodule was added.
>
> If you'd rather initialize **all** submodules of this project right away (not just mkbootimg-osm0sis, in case you're also planning to move on to the parts on BusyBox, e2fsprogs and dtbtool-exynos), you can use this instead:
>
> ```bash
> git submodule update --init --recursive --depth 1
> ```

> ⚠️ **WARNING!**
>
> Just as with the other submodules of this project, the submodule ends up checked out in a **"detached HEAD"** state - pointing directly at a specific, registered commit marked with the `2022.11.09` tag, not at an active branch. As with dtbtool-exynos, `git submodule update --init` **does not display** any extensive detached HEAD warning message - it simply quietly reports `checked out '<hash>'`, as you saw in the example output above. You don't need to worry about this, as long as you don't plan to commit your own changes directly inside the mkbootimg-osm0sis sources.

---

## 2.4. Verifying the Fetched Version

Like dtbtool-exynos, mkbootimg-osm0sis **has no internal file with a version number**, independent of git itself - it's a small, historical tool, with no formal versioning mechanism beyond git's own tags. Since the submodule is pinned to a tag (see section 2.1), we can use the same verification mechanism we used for e2fsprogs and dtbtool-exynos:

```bash
git -C external/tools/mkbootimg-osm0sis describe --tags --exact-match
```

Example, correct output of the above command:

```
galaxy-a6-linux@builder:~/galaxy-a6-linux$ git -C external/tools/mkbootimg-osm0sis describe --tags --exact-match
2022.11.09

galaxy-a6-linux@builder:~/galaxy-a6-linux$
```

> 💡 **Important!**
>
> Just as with dtbtool-exynos, this verification relies **exclusively** on git's own metadata - there's no file analogous to e2fsprogs's `version.h` here, serving as an additional, independent confirmation. This isn't a problem (the `2022.11.09` tag is just as reliable as everywhere else in this project), but if you want confirmation from a completely different source than git, the only available way is to manually compare the contents of the source files (e.g. `cat external/tools/mkbootimg-osm0sis/mkbootimg.c`) with what's visible in the repository on GitHub under the `2022.11.09` tag.

**If the above output confirms the `2022.11.09` tag, the mkbootimg-osm0sis sources are correctly fetched and ready for further compilation.**
