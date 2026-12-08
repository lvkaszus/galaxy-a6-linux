# 2. Fetching the dtbtool-exynos Sources

## 2.1. Introduction

The dtbtool-exynos sources are tracked in this project as a **git submodule**, pointing at the repository `https://github.com/dsankouski/dtbtool-exynos`, placed at the path `external/tools/dtbtool-exynos`, pinned to the release tag **`1.1.0`**.

> 💡 **Important!**
>
> **Yet another variant of the tag naming convention!**
>
> In the BusyBox part the submodule was pinned to a **branch** (`1_36_stable`), and in the e2fsprogs part to a **specific release tag** with the standard `v` prefix (`v1.47.4`). dtbtool-exynos, even though it's a small, informally maintained community tool, **also tags its releases** - with the difference that the tags in this repository **have no `v` prefix** (`1.1.0`, not `v1.1.0`). The mechanism is therefore identical to e2fsprogs (the submodule pinned to a frozen, named tag, not to a moving branch) - it only differs in the tag's own naming convention, which is worth remembering so that, when manually operating on tags (`git checkout`, `git ls-remote`), you don't mix things up and look for a nonexistent `v1.1.0`.

> 💡 **Important!**
>
> If you cloned this project's repository with the `--recurse-submodules` option (or an equivalent command initializing submodules right after cloning), the dtbtool-exynos sources **are already** in the `external/tools/dtbtool-exynos` directory and you don't need to take any additional steps - you can go straight to section [2.2. Verifying Whether the Sources Have Already Been Fetched](#22-verifying-whether-the-sources-have-already-been-fetched) to verify this.
>
> If instead you cloned the repository with plain `git clone`, without initializing submodules, the `external/tools/dtbtool-exynos` directory will be **empty** - in that case go to section [2.3. Manually Fetching the Submodule Sources](#23-manually-fetching-the-submodule-sources), which describes how to fetch the missing sources.

---

## 2.2. Verifying Whether the Sources Have Already Been Fetched

From the project's root directory, check the status of all registered submodules with:

```bash
git submodule status
```

Example output if the dtbtool-exynos sources **have already been fetched correctly**:

```
galaxy-a6-linux@builder:~/galaxy-a6-linux$ git submodule status
[...]
 ccfd4c628818745c72835bb02f324143ee9dff48 external/tools/dtbtool-exynos (1.1.0)
[...]

galaxy-a6-linux@builder:~/galaxy-a6-linux$
```

> 💡 **Important!**
>
> Exactly as with e2fsprogs, the fragment in parentheses (`1.1.0`) is **fully reliable information** about the fetched version here - it exactly matches the release tag registered in this project. The submodule sits exactly on the commit marked with this tag, not somewhere deep in the development branch's history - `git describe` (used internally by `git submodule status`) therefore always returns a fully reliable result here, with no risk of the misleading behavior we discussed in connection with BusyBox.

Example output if the dtbtool-exynos sources **have not been fetched yet**:

```
galaxy-a6-linux@builder:~/galaxy-a6-linux$ git submodule status
[...]
-ccfd4c628818745c72835bb02f324143ee9dff48 external/tools/dtbtool-exynos
[...]

galaxy-a6-linux@builder:~/galaxy-a6-linux$
```

> 💡 **Important!**
>
> The key thing is the character right at the start of the line for `external/tools/dtbtool-exynos`:
> - A **space** before the commit hash means the submodule is initialized, and its sources are fetched and match the version registered in this project.
> - A **`-` character** before the hash means the submodule **has not been initialized yet** - the `external/tools/dtbtool-exynos` directory exists (as an empty entry in the repository tree), but contains no source files.
>
> You can further confirm this by checking the contents of the directory itself:
>
> ```bash
> ls external/tools/dtbtool-exynos
> ```
>
> An empty result from this command (no files at all) confirms that the sources have not been fetched.

**If the above check confirmed that the sources have already been fetched (a space before the commit hash) - you can skip the next section and go straight to [2.4. Verifying the Fetched Version](#24-verifying-the-fetched-version).**

---

## 2.3. Manually Fetching the Submodule Sources

If the previous section showed that the dtbtool-exynos sources have not been fetched yet, we initialize and fetch them manually, pointing specifically at this one submodule:

```bash
git submodule update --init external/tools/dtbtool-exynos
```

Example, correct output of the above command:

```
galaxy-a6-linux@builder:~/galaxy-a6-linux$ git submodule update --init external/tools/dtbtool-exynos
Cloning into '/home/galaxy-a6-linux/galaxy-a6-linux/external/tools/dtbtool-exynos'...
Submodule path 'external/tools/dtbtool-exynos': checked out 'ccfd4c628818745c72835bb02f324143ee9dff48'

galaxy-a6-linux@builder:~/galaxy-a6-linux$
```

> 💡 **Important!**
>
> The `--init` flag initializes the submodule based on the entry from the `.gitmodules` file (the repository URL and the target path `external/tools/dtbtool-exynos` are already recorded in this project - you don't need to provide them manually), and then fetches exactly the commit marked with the `1.1.0` tag that was registered in this project at the time the submodule was added.
>
> If you'd rather initialize **all** submodules of this project right away (not just dtbtool-exynos, in case you're also planning to move on to the parts on BusyBox, e2fsprogs and the `mkbootimg-osm0sis` tool), you can use this instead:
>
> ```bash
> git submodule update --init --recursive --depth 1
> ```

> ⚠️ **WARNING!**
>
> Just as with the other submodules of this project, the submodule ends up checked out in a **"detached HEAD"** state - pointing directly at a specific, registered commit marked with the `1.1.0` tag, not at an active branch. Unlike a manual `git checkout <tag>` (which prints an extensive warning message with advice like `git switch -c`), `git submodule update --init` **does not display any such warning** - it simply quietly reports `checked out '<hash>'`, as you saw in the example output above. The absence of a message doesn't mean something went wrong - it's simply a different way of reporting the same, completely normal and expected situation. You don't need to worry about this, as long as you don't plan to commit your own changes directly inside the dtbtool-exynos sources.

---

## 2.4. Verifying the Fetched Version

Unlike e2fsprogs (the `version.h` file) or the kernel/BusyBox (the version number at the start of the `Makefile`), dtbtool-exynos **has no internal file with a version number**, independent of git itself - it's too small and too informally maintained a tool to have grown such a mechanism. However, since the submodule is pinned to a tag (see section 2.1), we can use the same verification mechanism we used for e2fsprogs:

```bash
git -C external/tools/dtbtool-exynos describe --tags --exact-match
```

Example, correct output of the above command:

```
galaxy-a6-linux@builder:~/galaxy-a6-linux$ git -C external/tools/dtbtool-exynos describe --tags --exact-match
1.1.0

galaxy-a6-linux@builder:~/galaxy-a6-linux$
```

> 💡 **Important!**
>
> Since dtbtool-exynos has no file analogous to `version.h`, this verification - unlike with e2fsprogs, where it served as an **additional confirmation independent of git** - relies **exclusively** on git's own metadata here. This isn't a problem (the `1.1.0` tag is just as reliable as everywhere else in this project), but if you want confirmation from a completely different source than git, the only available way is to manually compare the contents of the source file (e.g. `cat external/tools/dtbtool-exynos/dtbtool.c`) with what's visible in the repository on GitHub under the `1.1.0` tag.

**If the above output confirms the `1.1.0` tag, the dtbtool-exynos sources are correctly fetched and ready for further compilation.**
