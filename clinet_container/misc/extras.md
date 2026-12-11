---
title: Additional Features
author: Mansour Abdoli
date: December 12, 2026
---

# Using `filezilla`

By updating the `docker-compose.yml` file, as shown below, we can add a second service that allow us to use `filezilla` for file transfer

```
services:
  hpc:
    # ... (your CLI service above) ...

  filezilla:
    image: lscr.io/linuxserver/filezilla:latest
    ports:
      - "3000:3000"
    volumes:
      - ${HOME}/.ssh:/config/.ssh:ro
      - .:/workspace
    restart: unless-stopped
    
```

## How to use it:
Run the following command

```bash
docker compose up -d filezilla
```

Then open [http://localhost:3000](http://localhost:3000) in any browser on Windows, macOS, or Linux, and connect via SFTP (sftp://hpc.cluster.edu) to drag and drop files between `/workspace` and your HPC.

# Using **Midnight Commander**
Midnight Commander (`mc`) is a CLI alternative with a text-based, two-pane file manager and can be added to the Alpine container by updating the `RUN apk add` line in `Dockerfile:

```bash
# Change
# RUN apk add --no-cache bash openssh-client rsync sshpass
# to
RUN apk add --no-cache bash openssh-client rsync sshpass mc
```

When connected, use `cd sftp://user@host` to change to remote user folder and use keyboard/mouse navigation, right inside the terminal.




# About Using Docker in Project folder

Yes, you should run the container from your actual SLURM project folder on your computer—not from the folder containing the Dockerfile and docker-compose.yml.
Also, your observation about where commands run is spot-on: hpc-sync and hpc-submit are meant to run inside your local Alpine container, because their job is to push files from your computer to the HPC and trigger sbatch remotely. Once you ssh into the HPC itself, you are already on the cluster and would just run sbatch directly.

How to Keep Your Container Setup Separate from Your SLURM Work

Keep two separate folders on your computer:
1. ~/hpc-docker/ (Build Folder): Contains Dockerfile, docker-compose.yml, entrypoint.sh, hpc-sync, and hpc-submit. You only ever visit this folder once to run docker compose build.
2. ~/projects/my-simulation/ (SLURM Working Folder): Contains only your simulation code, data, job.slurm, and a .env file.

How to Launch from Your SLURM Working Folder

Instead of running docker compose run (which looks for docker-compose.yml in the current directory), use the global hpc function you added earlier while standing inside ~/projects/my-simulation/:
bash
cd ~/projects/my-simulation
hpc
Use code with caution.
• Because you are in ~/projects/my-simulation/, $(pwd) mounts only your simulation files into /workspace—none of the Dockerfile or container build scripts get uploaded to the HPC.
• It also automatically loads the .env file from ~/projects/my-simulation/, so each project can point to a different HPC_DIR on the cluster.

Extra Safety Net: Exclude Docker/Git Files in hpc-sync

Even if someone accidentally runs hpc-sync from the repo folder, you can add --exclude flags to hpc-sync and hpc-submit so container build files and .env secrets are never copied to the HPC:
bash
rsync -avz --progress \
  --exclude='.git' \
  --exclude='.env' \
  --exclude='Dockerfile' \
  --exclude='docker-compose.yml' \
  --exclude='entrypoint.sh' \
  /workspace/ "$TARGET:$DEST"
Use code with caution.


