---
title: Additional Description
author: Mansour Abdoli
date: 2025-12-10
---

# Dockerfile Commands

- `FROM alpine:3.20`: Starts with Alpine Linux, an ultra-lightweight (\~7 MB) base operating system.
- `RUN apk add --no-cache bash openssh-client rsync sshpass`: Installs Bash, SSH (ssh, scp, sftp), rsync (fast file transfer), and sshpass. --no-cache avoids storing package index files so the image stays tiny.
- `COPY <src> <dest>`: Copies your local scripts into /usr/local/bin/ inside the container so they can be run as global commands from any directory.
- `RUN chmod +x ...`: Marks all three scripts as executable (+x).
- `WORKDIR /workspace`: Sets /workspace as the default folder when the container opens.
- `ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]`: Forces the container to run entrypoint.sh first every single time it starts.
- `CMD ["/bin/bash"]`: Passes /bin/bash to the entrypoint script so you land in an interactive Bash terminal.

# entrypoint.sh Commands

- `#!/bin/bash`: Tells Linux to run this file using the Bash shell.
- `set -e`: Immediately stops the script if any command fails.
- `if [ -d "/tmp/.ssh-mount" ]; then`: Checks whether the user mounted their .ssh folder at runtime.
- `mkdir -p /root/.ssh`: Creates the real SSH folder inside the container (-p prevents errors if it already exists).
- `cp -r /tmp/.ssh-mount/\* /root/.ssh/ 2\>/dev/null \|\| true`: Copies the user's keys out of the read-only mount into /root/.ssh/. 2\>/dev/null \|\| true suppresses errors if the folder is empty.
- `chmod 700 /root/.ssh`: Restricts the .ssh folder so only the owner can read, write, or open it (required by OpenSSH).
- `chmod 600 /root/.ssh/\* ...`: Locks down all private keys to read/write for the owner only (600), preventing the "UNPROTECTED PRIVATE KEY FILE" error on Windows/macOS.
- `chmod 644 /root/.ssh/\*.pub ...`: Sets slightly looser read permissions (644) for public keys, config, and known_hosts.
- `exec "\$\@"`: Replaces the setup script with whatever command was passed to the container (by default, CMD ["/bin/bash"]), dropping you into the terminal.

# docker run / docker compose Flags

- `docker compose run --rm hpc`: Builds the image (if not already built), starts the hpc service, and deletes the temporary container (--rm) as soon as you type exit.
- `-v ${HOME}/.ssh:/tmp/.ssh-mount:ro`: Maps your host .ssh folder (-v = volume) to /tmp/.ssh-mount inside the container. :ro stands for read-only, guaranteeing the container can never modify or corrupt keys on your host computer.
- `-v .:/workspace`: Maps your current project directory (.) to /workspace inside the container so edits made on your laptop appear immediately inside the container.
- `-it (or stdin_open: true + tty`: true in Compose): Allocates an interactive terminal so you can type commands and see colors/prompts properly.
