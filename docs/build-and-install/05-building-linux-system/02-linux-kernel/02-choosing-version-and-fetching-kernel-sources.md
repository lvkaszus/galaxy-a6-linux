# 2. Fetching the Linux Kernel Sources

## 2.1. Introduction

The Linux kernel sources are tracked in this project as a **git submodule**, placed at the path `external/kernel`, pointing to our own fork of the kernel - `https://github.com/lvkaszus/linux-exynos7870.git` - pinned to a specific, frozen commit.

> 💡 **Important! Why our own fork, and not the canonical kernel.org repository?**
>
> The fork already contains integrated, committed support for this specific device - a default configuration (`exynos7870_defconfig`), a Device Tree description (`exynos7870-a6lte.dts`), and the drivers required by the Samsung Exynos 7870 chip, which you won't find in any official kernel release (not even the latest mainline). By fetching this submodule, you therefore get sources that are immediately fully ready to compile - with no need to manually add, copy, or patch anything afterward.
>
> The submodule is pinned to a specific **commit**, not to a branch name - this guarantees that the fetched version remains stable and identical for everyone, regardless of what has happened on the fork's branches in the meantime.

> ⚠️ **WARNING!**
>
> **Important information regarding the minimum Linux kernel version for the Samsung Galaxy A6 (2018)**
>
> The version registered by default in this project is already fully tested and ready to use - you don't need to choose anything. The information below only matters if you deliberately decide to locally change the version (see section 2.4): choosing a base release that's too old results in a lack of support for key components of the Samsung Exynos 7870 SoC (including the eMMC memory controllers, PMIC power management, I2C buses, GPIO lines, and other critical subsystems), which makes it completely impossible to properly initialize and boot the operating system.

| Release type                 | Minimum base kernel version        | Support status in the project | Notes                                                                                  |
| :------------------------------| :------------------------------------| :--------------------------------| :---------------------------------------------------------------------------------------|
| **Mainline**                  | `v7.2` or newer                     | Supported | Available as a separate branch of the fork, provided such a branch currently exists.        |
| **Stable**                    | `v7.2.12` or newer                  | 🔥 **Recommended, committed by default in this project** | The best compromise between stability and ready-made SoC support. |
| **LTS (Long-Term Support)**   | depends on the current LTS series   | Supported | Available as a separate branch of the fork, provided such a branch currently exists.        |

> ⚠️ **WARNING!**
>
> The information below covers only preparing the kernel sources for a one-off compilation and build of the project in its default, committed configuration. If you're interested in developing the project (e.g. working on your own kernel patches, testing newer kernel versions, submitting changes upstream) - the kernel fork itself has a dedicated [`KERNEL_WORKFLOW.md`](https://github.com/lvkaszus/linux-exynos7870/blob/HEAD/KERNEL_WORKFLOW.md), describing the branch/version conventions this project's kernel fork follows (branch naming, when to rebase versus merge, porting patches between version lines, archiving old versions).

> 💡 **Important!**
>
> If you cloned this project's repository with the `--recurse-submodules` option (or an equivalent command initializing the submodules right after cloning), the kernel sources are **already present** in the `external/kernel` directory and you don't need to perform any additional steps - you can go straight to section [2.2. Verifying Whether the Sources Have Already Been Fetched](#22-verifying-whether-the-sources-have-already-been-fetched) to verify this.
>
> If instead you cloned the repository with a plain `git clone`, without initializing the submodules, the `external/kernel` directory will be **empty** - in that case, go to section [2.3. Manually Fetching the Submodule Sources](#23-manually-fetching-the-submodule-sources), which describes how to fetch the missing sources.

---

## 2.2. Verifying Whether the Sources Have Already Been Fetched

From the project's root directory, we check the state of all registered submodules with the command:

```bash
git submodule status
```

Example output if the kernel sources **have already been fetched correctly**:

```
galaxy-a6-linux@builder:~/galaxy-a6-linux$ git submodule status
[...]
 <commit_hash> external/kernel (v7.2.12-7-g<commit_hash>)
[...]

galaxy-a6-linux@builder:~/galaxy-a6-linux$
```

> 💡 **Important!**
>
> Unlike the e2fsprogs or BusyBox submodules (pinned to a tag), the kernel submodule is pinned to a specific **commit** on the fork, lying a few commits past the nearest base tag (here: `v7.2.12`). The fragment in parentheses (`v7.2.12-7-g<commit_hash>`) is the result of `git describe` - meaning "7 commits past tag v7.2.12, on the commit whose hash starts with `<commit_hash>`". This is entirely normal and expected - these extra commits are exactly the support for this device, added on the fork on top of the base stable release.

Example output if the kernel sources **have not been fetched yet**:

```
galaxy-a6-linux@builder:~/galaxy-a6-linux$ git submodule status
[...]
-<commit_hash> external/kernel
[...]

galaxy-a6-linux@builder:~/galaxy-a6-linux$
```

The key thing is the character at the very start of the line for `external/kernel`:

- A **space** before the commit hash means the submodule is initialized, and its sources have been fetched and match the version registered in this project.
- A **`-` character** before the hash means the submodule **has not yet been initialized** - the `external/kernel` directory exists (as an empty entry in the repository tree), but contains no source files.

**If the verification above confirmed that the sources have already been fetched (a space before the commit hash) - you can skip the next section and go straight to [2.4. Switching the Local Kernel Source to a Different Variant](#24-optional-switching-the-local-kernel-source-to-a-different-variant) (if you want a different version than the default one) or directly to [2.5. Verifying the Fetched Version](#25-verifying-the-fetched-version).**

---

## 2.3. Manually Fetching the Submodule Sources

If the previous section showed that the kernel sources haven't been fetched yet, we initialize and fetch them manually.

> ⚠️ **WARNING! The Linux kernel is a very large repository - always use `--depth 1`!**
>
> Unlike BusyBox or e2fsprogs, the full history of the Linux kernel spans more than thirty years and weighs **many gigabytes**. A plain `git submodule update --init` (without extra flags) would fetch all of that history - in the vast majority of cases completely unnecessarily, since building the project only requires one specific state of the files. Always add `--depth 1`:
>
> ```bash
> git submodule update --init --depth 1 external/kernel
> ```

Example, correct output of the command above:

```
galaxy-a6-linux@builder:~/galaxy-a6-linux$ git submodule update --init --depth 1 external/kernel
Cloning into '/home/galaxy-a6-linux/galaxy-a6-linux/external/kernel'...
Submodule path 'external/kernel': checked out '<commit_hash>'

galaxy-a6-linux@builder:~/galaxy-a6-linux$
```

> 💡 **Important! Why do you have to remember `--depth 1` specifically here?**
>
> The kernel submodule registered by default in this project is already prepared as a shallow one. However, this alone doesn't guarantee that **every subsequent** fetch of this submodule (e.g. by someone else cloning your project from scratch) will also automatically be shallow. `git submodule update --init` without an explicit `--depth` will by default reach for the full history. That's why we **always** explicitly add `--depth 1` to this particular command - it's the only fully reliable way to guarantee a shallow fetch every time, for everyone using this project.
>
> There is also an option to permanently save this preference directly in `.gitmodules` (`git config -f .gitmodules submodule.external/kernel.shallow true`), so that even a "bare" `git submodule update --init` (without a manual `--depth`) would by default also be shallow. In this documentation, however, we rely on an explicit `--depth 1` in the command - it is more readable and predictable for the reader than an invisible setting hidden in a configuration file.

> 💡 **Important!**
>
> If you'd rather initialize **all** of this project's submodules right away (not just the kernel, if you're also planning to move on to the BusyBox, e2fsprogs and `mkbootimg-osm0sis` / `dtbTool-exynos` tools parts in the meantime), you can use this instead:
>
> ```bash
> git submodule update --init --recursive --depth 1
> ```

> ⚠️ **WARNING!**
>
> As with the other submodules of this project, the submodule is checked out in a **"detached HEAD"** state - it points directly to the specific, registered commit, not to an active branch. This is completely normal and expected behavior - you don't need to worry about it, as long as you're not planning to commit your own changes directly inside the kernel sources (and if you are - check `KERNEL_WORKFLOW.md` in the kernel fork, linked in section 2.1).

---

## 2.4. [OPTIONAL] Switching the Local Kernel Source to a Different Variant

The version registered by default in this project is the one the rest of this installation documentation was prepared and tested against. If you'd nonetheless prefer to build the project on a different release line (e.g. the latest mainline for drivers not yet present in stable, or a specific LTS series) - you can **locally** switch the submodule to a different branch of the same fork, before moving on to the verification in section 2.5.

If you're sticking with the default version fetched in section 2.3 - feel free to skip this section and go straight to [2.5. Verifying the Fetched Version](#25-verifying-the-fetched-version).

> 💡 **Important! This is a change only in your local working copy**
>
> The commands below only modify the state of the submodule on your disk - there's no `git add`, `git commit` or `git push` in the project's main repository involved. If in the future you run `git status` and see that the submodule entry is "modified" relative to what's registered in the project - this is fully expected, and you can safely leave it uncommitted, as long as you're building the project only for your own use.

First check which branches are currently available on the fork:

```bash
git ls-remote --heads https://github.com/lvkaszus/linux-exynos7870.git
```

Branches with this support are named following the pattern `a6lte/<version>-devel` (actively developed) or `a6lte/<version>-release` (frozen, used for actual builds). If a branch matching the version you're interested in exists, switch the submodule to it:

```bash
git -C external/kernel fetch origin a6lte/<version>-devel
git -C external/kernel checkout FETCH_HEAD
```

> ⚠️ **WARNING!** If no branch matches the version you want to build on, it means support for this device hasn't yet been ported to that version. Porting it to another version yourself (e.g. by cherry-picking commits between the fork's branches) is already development work, not the topic of this chapter - check `KERNEL_WORKFLOW.md` in the kernel fork, linked in section 2.1.

---

## 2.5. Verifying the Fetched Version

Regardless of whether you stuck with the default version fetched in section 2.3, or switched branches in section 2.4 - it's worth confirming at the end that the local copy in `external/kernel` actually contains what you expect. The base version number is recorded right at the start of the `Makefile` file, in the main source directory:

```bash
head -n 5 external/kernel/Makefile
```

Example, correct output of the command above:

```
galaxy-a6-linux@builder:~/galaxy-a6-linux$ head -n 5 external/kernel/Makefile
# SPDX-License-Identifier: GPL-2.0
VERSION = 7
PATCHLEVEL = 2
SUBLEVEL = 12
EXTRAVERSION =

galaxy-a6-linux@builder:~/galaxy-a6-linux$
```

Additionally, since the submodule is pinned to a specific commit lying slightly past the base release tag (see section 2.2), it's worth checking how many, and which, commits past that base it is pinned to:

```bash
git -C external/kernel describe --tags
```

> 💡 **Important!** Unlike e2fsprogs or BusyBox, we don't use `--exact-match` here - the kernel submodule is, by design, NOT pinned directly to a tag, but to a commit lying a few (or a few dozen) commits past it, containing support for this device. `git describe` without `--exact-match` will therefore give a result in the format `<tag>-<commit_count>-g<hash>` (e.g. `v7.2.12-7-g9cd8855`), which is the expected, correct result here.

**If the outputs above confirm the expected version, the kernel sources are correctly fetched and ready for further preparation and compilation.**

---

**Once the Linux kernel sources have been fetched correctly (in the default configuration, or after a local variant change), you can move on to the next step, which is preparing the Linux kernel sources for configuration and compilation.**
