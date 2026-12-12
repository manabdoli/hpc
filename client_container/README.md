---
title: Container-based HPC Access
author: Mansour Abdoli
ai-disclaimer: Gemini was used to create the commands and steps.
date: 2025-12-10
---

# Introduction

The goal of this project is to create a cross-platform tool to create a seamless experience for accessing a HPC.

It is based on creating a customized Docker container on your device(s) and use it as the main connectivity tool.

# How Does in Work

This repo provides the necessary files and instructions to create a Docker Image. You will create a container by incorporating your private keys during the process.

> [!CAUTION]
> The container can be reused on other devices; but it should not be shared with others.

## Files

Here are the files included in this repo:

- `.env`: A local file, ignored in `.gitignore`, includes personal HPC information (username, address, and working directory). 
- `Dockerfile`: This file includes instructions for using `alpine` linux, and setting the remote server for using helper functions.
- `entrypoint.sh`:
- `docker-compose.yml`: This file automates `docker` call (Step 2).
- Helper functions:
  - `hpc-sync`: Transfers local /workspace files to the HPC
  - `hpc-submit`: Syncs files and submits a Slurm job in one step.
  - `hpc-pull`: Downloads files/results from the remote HPC folder back to `/workspace`.
  - `hpc-status`: Check Queue & Live Logs
  - `hpc-cancel': Aborts a job.
- `misc/config`: SSH Config to be copied to your `~/.ssh` folder.


See [Descptions](Descriptions.md) for details information about commands used in different files.

# Docker Container
Place `Dockerfile`, `entrypoint.sh`, `hpc-sync`, `hpc-submit`, and `docker-compose.yml` (five files) in a folder on your device, then follow the following steps.

## Build

```bash
docker compose build
```

> `docker-compose.yml` is only needed for this step.  
> This step is only needed once, or after any changes to the `Dockerfile` or script files.

## Compose and Run

```bash
docker compose run --rm hpc
```

### Test

```bash
ls -la ~/.ssh
```

### Test Connection

```bash
ssh your_username@your.hpc.address
```

### Test Transfer of a file
```bash
touch test.txt
hpc-sync your_username@your.hpc.address /path/to/your/hpc/folder
```

# Daily Workflow with 2FA

1. Start the container: 

```bash
docker compose run --rm hpc
```

2. Open one background connection and approve your 2FA prompt once:

```bash
ssh -fN myhpc
```

> The -fN flags put SSH quietly in the background without opening a shell.

3. Run as many transfers and SLURM submissions as you want with zero extra 2FA prompts:

```bash
hpc-submit myhpc /scratch/user/project job.slurm
```


## How to Use hpc-pull

From inside your container (or prefixed with hpc from your Mac/Windows/Linux project folder):

- Download everything from $HPC_DIR:
```bash
hpc-pull
```

- Download a specific output file or results folder only:
```bash
hpc-pull slurm-12345.out
hpc-pull results/

```

## End-to-End Multi-Stage Workflow in Practice

From your local SLURM project folder on Mac, Windows, or Linux (using your global hpc shortcut):

### 1. Submit Stage 1 (e.g., preprocessing):
```bash
hpc hpc-submit preprocess.slurm
# Output: Submitted preprocess.slurm -> Job ID: 849101
```

### 2. Chain Stage 2 to start only after Stage 1 succeeds (afterok):
```bash
hpc hpc-submit train.slurm --dependency=afterok:849101
# Output: Submitted train.slurm -> Job ID: 849102
```
### 3. Monitor the pipeline & live output:
```bash
hpc hpc-status           # One-time status check (shows Reason: Dependency for Job 849102)
hpc hpc-status -w        # Auto-refreshing dashboard every 5 seconds
hpc hpc-status -l slurm-849101.out   # Stream live console output
```

### 4. Download finished results back to your machine:
```bash
hpc hpc-pull results/
```


### What -h / --history Shows You

- `hpc hpc-status -h` (no Job ID): Lists all your jobs from the last 24 hours (-S now-24hours), condensed to one clean line per job (-X hides noisy .batch and .extern sub-steps).
- `hpc hpc-status -h 849101` (with a specific Job ID): Shows the detailed breakdown including sub-steps so you can see exact peak RAM usage (MaxRSS) alongside your requested RAM (ReqMem).

#### Key Columns Explained

- State: Tells you why a job ended (COMPLETED, FAILED, TIMEOUT, OUT_OF_MEMORY, or CANCELLED).
- ExitCode: 0:0 means clean success; anything else (e.g., 1:0 or 0:9 for OOM kill) pinpoints script errors vs. Slurm kills.
- MaxRSS vs. ReqMem: Shows peak actual memory used (MaxRSS) vs. what your .slurm script requested (ReqMem), making it easy to tune memory requests for future runs.


#