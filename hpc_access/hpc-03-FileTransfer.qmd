---
title: "Transferring Files"
subtitle: "HPC: Getting Started Guide"
subsubtitle: "A Trial-Born Tutorial for New Users"
author: "Mansour Abdoli"
ai.disclousure: "Claude is used to generate the inisital draft"
date: "March 13, 2026"
format:
  html:
    toc: true
    toc-depth: 3
    toc-title: "Contents"
    theme: cosmo
    code-copy: true
    code-fold: false
    highlight-style: github
    number-sections: true
    include-in-header: _header.html
    include-after-body: _footer.html
  pdf:
    geometry:
      - margin=0.75in
      - bottom=1in
    include-in-header: _pdf-header.tex
    
execute:
  eval: false
  echo: true
---


## Command-Line File Transfer

::: {.panel-tabset}

### Mac / Linux

#### Using `scp`

:::{.calout-note}
The following commands are initiated from your the terminal of your device.
:::

**Upload:**

- Copy a single file **to** the cluster:

```bash
scp /path/to/local/file.txt <your_username>@<hpc.university.edu>:~/data/
```

- Copy a directory **to** the cluster (recursive):

```bash
scp -r /path/to/local/folder/ <your_username>@<hpc.university.edu>:~/data/
```

**Download:**

- Copy a file **from** the cluster to your local machine:

```bash
scp <your_username>@<hpc.university.edu>:~/results/output.csv ~/Downloads/
```

#### Syncing Using `rsync` (recommended for large transfers)

`rsync` is faster than `scp` for large or repeated transfers — it only copies changed files.

**Upload:**

```bash
# Sync local folder to cluster
rsync -avz --progress /path/to/local/folder/ <your_username>@<hpc.university.edu>:~/data/
```

**Download:**

```bash
# Sync cluster results back to local machine
rsync -avz --progress <your_username>@<hpc.university.edu>:~/results/ ~/local_results/
```

| Flag | Meaning |
|---|---|
| `-a` | Archive mode (preserves permissions, time-stamps) |
| `-v` | Verbose output |
| `-z` | Compress during transfer |
| `--progress` | Show transfer progress |

### Windows

#### Using `scp` (PowerShell)

```powershell
# Upload a file
scp C:\Users\<you>\data\file.txt <your_username>@<hpc.university.edu>:~/data/

# Download a file
scp <your_username>@<hpc.university.edu>:~/results/output.csv C:\Users\<you>\Downloads\
```

#### Syncing Using `rsync` (recommended for large transfers)

:::{.callout-important}
Unlike `scp`, `rsync` is not natively available on Windows; but you can use it through UNIX-Like environments that IDEs like RStudio and VSCode/VSCodium provide.
:::

`rsync` is faster than `scp` for large or repeated transfers — it only copies changed files.

**Upload:**

```bash
# Sync local folder to cluster
rsync -avz --progress /path/to/local/folder/ <your_username>@<hpc.university.edu>:~/data/
```

**Download:**

```bash
# Sync cluster results back to local machine
rsync -avz --progress <your_username>@<hpc.university.edu>:~/results/ ~/local_results/
```

| Flag | Meaning |
|---|---|
| `-a` | Archive mode (preserves permissions, time-stamps) |
| `-v` | Verbose output |
| `-z` | Compress during transfer |
| `--progress` | Show transfer progress |

:::

## Interactive File Transfer

### Command Line: `sftp`
UNIX-Like environment (Linux and Mac OS, or emulated on Windows) can use `sftp` to get a `ssh` connection to HPC and then interactively list files and upload/download them.

- Getting connected:

```bash
sftp <your_username>@<hpc.university.edu>

```

- Common Commands:
  - `ls`: lists files/folders in the current directory.
  - `cd`: changes the current directory
  - `get`: downloads file(s)
  - `put`: upload file(s)

### GUI File Transfer
Some of the common, free software that can be used to transfer files using a graphic user interface are:

- [FileZila Client](https://filezilla-project.org/)
- [WinSCP](https://winscp.net/eng/index.php)
- [Cyberduck](https://cyberduck.io/)

