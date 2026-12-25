# 1. Dependencies

## 1.1. Introduction

This part doesn't require any compiler or cross-toolchain (those show up later in the documentation, when building the Linux system itself) - all you need are two command-line tools for downloading and unpacking files, almost always already present on Linux.

## 1.2. Overview of the Individual Dependencies

| Package / Dependency | What it's used for |
| --- | --- |
| `curl` | Downloading files over HTTP/HTTPS (the samloader-rs binary, GitHub API requests, downloading firmware) |
| `unzip` | Unpacking `.zip` archives (the samloader-rs binary, and the firmware zip if you download it with method 2) |

> 💡 **Important!** `grep`, `basename`, and `chmod`, used in the following chapters, are standard GNU coreutils tools - present on every Linux system without a separate install, so they haven't been listed in the table above.

## 1.3. Installing the Dependencies

<details markdown="1" open>
<summary><strong>Debian</strong></summary>

```bash
sudo apt update

sudo apt install -y curl unzip
```

</details>

<details markdown="1">
<summary><strong>Ubuntu</strong></summary>

```bash
sudo apt update

sudo apt install -y curl unzip
```

</details>

<details markdown="1">
<summary><strong>Fedora</strong></summary>

```bash
sudo dnf install -y curl unzip
```

</details>

<details markdown="1">
<summary><strong>Arch Linux</strong></summary>

```bash
sudo pacman -Syu --needed curl unzip
```

</details>

---

**With both dependencies installed, let's move on to explaining what we're doing in this part and why.**
