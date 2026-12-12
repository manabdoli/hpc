---
title: "HPC: Transferring Files"
author: "Mansour Abdoli"
date: "2026-03-13"
status: "Active"
ai_disclaimer: "Drafted with AI assistance (Claude) and verified by the author."
---

## Command-Line File Transfer

### Mac / Linux

#### Using `scp`

> [!Note]
> The following commands are initiated from your the terminal of your device.


**Upload:**

- Copy a single file **to** the cluster:

``` bash
scp /path/to/local/file.txt <your_username>@<hpc.university.edu>:~/data/
```

- Copy a directory **to** the cluster (recursive):

``` bash
scp -r /path/to/local/folder/ <your_username>@<hpc.university.edu>:~/data/
```

**Download:**

- Copy a file **from** the cluster to your local machine:

``` bash
scp <your_username>@<hpc.university.edu>:~/results/output.csv ~/Downloads/
```

#### Syncing Using `rsync` (recommended for large transfers)

`rsync` is faster than `scp` for large or repeated transfers — it only copies changed files.

**Upload:**

``` bash
# Sync local folder to cluster
rsync -avz --progress /path/to/local/folder/ <your_username>@<hpc.university.edu>:~/data/
```

**Download:**

``` bash
# Sync cluster results back to local machine
rsync -avz --progress <your_username>@<hpc.university.edu>:~/results/ ~/local_results/
```

| Flag         | Meaning                                           |
|--------------|---------------------------------------------------|
| `-a`         | Archive mode (preserves permissions, time-stamps) |
| `-v`         | Verbose output                                    |
| `-z`         | Compress during transfer                          |
| `--progress` | Show transfer progress                            |

### Windows

#### Using `scp` (PowerShell)

``` powershell
# Upload a file
scp C:\Users\<you>\data\file.txt <your_username>@<hpc.university.edu>:~/data/

# Download a file
scp <your_username>@<hpc.university.edu>:~/results/output.csv C:\Users\<you>\Downloads\
```

#### Syncing Using `rsync` (recommended for large transfers)

> [!Important]
> Unlike `scp`, `rsync` is not natively available on Windows; but you can use it through UNIX-Like environments that IDEs like RStudio and VSCode/VSCodium provide.


`rsync` is faster than `scp` for large or repeated transfers — it only copies changed files.

**Upload:**

``` bash
# Sync local folder to cluster
rsync -avz --progress /path/to/local/folder/ <your_username>@<hpc.university.edu>:~/data/
```

**Download:**

``` bash
# Sync cluster results back to local machine
rsync -avz --progress <your_username>@<hpc.university.edu>:~/results/ ~/local_results/
```

| Flag         | Meaning                                           |
|--------------|---------------------------------------------------|
| `-a`         | Archive mode (preserves permissions, time-stamps) |
| `-v`         | Verbose output                                    |
| `-z`         | Compress during transfer                          |
| `--progress` | Show transfer progress                            |

---

## Interactive File Transfer

### Command Line: `sftp`

UNIX-Like environment (Linux and Mac OS, or emulated on Windows) can use `sftp` to get a `ssh` connection to HPC and then interactively list files and upload/download them.

- Getting connected:

``` bash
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

### Container-based Tool
A Docker/Podman container is prepared with a set of tools to provide a cross-platform alternative. See [Client Container](../client_container/README.md) for more details.

