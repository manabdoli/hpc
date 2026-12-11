---
title: Stuff Gemini suggested but not being evaluated
date: December 12, 2026
---

# New `hpc()`

Here are the updated smart hpc() functions (and one-line installers) that automatically detect whether Docker or Podman is installed on your teammate's machine and run whichever one is available.

1. macOS & Linux (Bash / Zsh)


Smart hpc() Function

bash
hpc() {
  local ENGINE
  if command -v docker >/dev/null 2>&1; then
    ENGINE="docker"
  elif command -v podman >/dev/null 2>&1; then
    ENGINE="podman"
  else
    echo "Error: Neither Docker nor Podman is installed." >&2
    return 1
  fi

  local ENV_ARG=()
  [ -f .env ] && ENV_ARG=(--env-file .env)

  "$ENGINE" run -it --rm \
    -v "${HOME}/.ssh:/tmp/.ssh-mount:ro" \
    -v "$(pwd):/workspace" \
    "${ENV_ARG[@]}" \
    hpc-client:latest "$@"
}
Use code with caution.
(Bonus improvement: Using an ENV_ARG array instead of process substitution <(...) also makes this function compatible with strict POSIX shells and avoids any edge cases with Podman.)

One-Line Installer (macOS / Linux)

bash
RC_FILE=$([ -n "$ZSH_VERSION" ] || [[ "$SHELL" == *"zsh"* ]] && echo "$HOME/.zshrc" || echo "$HOME/.bashrc"); grep -q "hpc()" "$RC_FILE" 2>/dev/null || cat << 'EOF' >> "$RC_FILE"

hpc() {
  local ENGINE
  if command -v docker >/dev/null 2>&1; then
    ENGINE="docker"
  elif command -v podman >/dev/null 2>&1; then
    ENGINE="podman"
  else
    echo "Error: Neither Docker nor Podman is installed." >&2
    return 1
  fi

  local ENV_ARG=()
  [ -f .env ] && ENV_ARG=(--env-file .env)

  "$ENGINE" run -it --rm \
    -v "${HOME}/.ssh:/tmp/.ssh-mount:ro" \
    -v "$(pwd):/workspace" \
    "${ENV_ARG[@]}" \
    hpc-client:latest "$@"
}
EOF
source "$RC_FILE" && echo "Installed smart 'hpc' command into $RC_FILE!"
Use code with caution.

2. Windows (PowerShell)


Smart hpc Function

powershell
function hpc {
    $engine = if (Get-Command docker -ErrorAction SilentlyContinue) { "docker" }
              elseif (Get-Command podman -ErrorAction SilentlyContinue) { "podman" }
              else { Write-Error "Neither Docker nor Podman is installed."; return }

    $envArg = if (Test-Path ".env") { "--env-file", ".env" } else { @() }

    & $engine run -it --rm `
        -v "${env:USERPROFILE}\.ssh:/tmp/.ssh-mount:ro" `
        -v "${PWD}:/workspace" `
        @envArg `
        hpc-client:latest $args
}
Use code with caution.

One-Line Installer (Windows PowerShell)

powershell
if (!(Test-Path $PROFILE)) { New-Item -ItemType File -Path $PROFILE -Force | Out-Null }; if (!(Select-String -Path $PROFILE -Pattern "function hpc" -Quiet)) { Add-Content -Path $PROFILE -Value "`nfunction hpc {`n    `$engine = if (Get-Command docker -ErrorAction SilentlyContinue) { `"docker`" } elseif (Get-Command podman -ErrorAction SilentlyContinue) { `"podman`" } else { Write-Error `"Neither Docker nor Podman is installed.`"; return }`n    `$envArg = if (Test-Path `".env`") { `"--env-file`", `".env`" } else { @() }`n    & `$engine run -it --rm -v `"`${env:USERPROFILE}\.ssh:/tmp/.ssh-mount:ro`" -v `"`${PWD}:/workspace`" @envArg hpc-client:latest `$args`n}" }; . $PROFILE; Write-Host "Installed smart 'hpc' command into $PROFILE!"
Use code with caution.

Note for Linux Users with SELinux (Fedora / RHEL / Rocky)

If anyone on your team runs native Linux with SELinux enforcing alongside Podman, add :Z to the volume mounts (-v "${HOME}/.ssh:/tmp/.ssh-mount:ro,Z" and -v "$(pwd):/workspace:Z"). On macOS, Windows, and Ubuntu/Debian, the exact commands above work without modification.
If you'd like to drop this directly into your README.md, let me know and I can give you the exact replacement snippet for the One-Time Setup section.



# `hpc()` function for single call

You can create an hpc alias or function in your shell profile so typing hpc from any folder automatically mounts your current directory and .ssh keys into your saved container.
First, build your image once (docker compose build) so hpc-client:latest is stored locally on your machine.

1. macOS and Linux (Bash / Zsh)

Add a shell function to your ~/.zshrc (macOS default) or ~/.bashrc (Linux default):
bash
# Open your shell config file
nano ~/.zshrc   # or nano ~/.bashrc
Use code with caution.
Paste this at the bottom of the file:
bash
hpc() {
  docker run -it --rm \
    -v "${HOME}/.ssh:/tmp/.ssh-mount:ro" \
    -v "$(pwd):/workspace" \
    --env-file <(test -f .env && cat .env || true) \
    hpc-client:latest "$@"
}
Use code with caution.
(Note: Using a function instead of a simple alias lets you pass one-off commands directly, like typing hpc hpc-submit job.slurm without even entering the container shell.)
Save and reload your terminal:
bash
source ~/.zshrc   # or source ~/.bashrc
Use code with caution.

2. Windows (PowerShell)

Add a PowerShell function to your $PROFILE file:
powershell
# Create the profile file if it doesn't exist and open it in Notepad
if (!(Test-Path -Path $PROFILE)) { New-Item -ItemType File -Path $PROFILE -Force }
notepad $PROFILE
Use code with caution.
Paste this into Notepad and save:
powershell
function hpc {
    $envArg = if (Test-Path ".env") { "--env-file", ".env" } else { @() }
    docker run -it --rm `
        -v "${env:USERPROFILE}\.ssh:/tmp/.ssh-mount:ro" `
        -v "${PWD}:/workspace" `
        @envArg `
        hpc-client:latest $args
}
Use code with caution.
Reload your PowerShell session:
powershell
. $PROFILE
Use code with caution.

How to Use It Anywhere

Navigate to any project folder on your computer and type:
• hpc — Opens the container terminal with your current folder mounted as /workspace (and automatically loads a .env file if one exists in that folder).
• hpc hpc-sync — Syncs your current folder to the HPC and exits immediately without opening an interactive shell.
• hpc hpc-submit job.slurm — Syncs your current folder, submits the Slurm job, and returns you to your host prompt.

# One-line `hpc()` installer
Teammates can copy and paste the command for their operating system below to automatically append the hpc function to their shell profile (and prevent duplicate entries if they run it twice).

1. macOS & Linux (One-Line Terminal Command)

This detects whether the user runs Zsh or Bash, appends the hpc() function to ~/.zshrc or ~/.bashrc if it isn't already there, and reloads their shell:
bash
RC_FILE=$([ -n "$ZSH_VERSION" ] || [[ "$SHELL" == *"zsh"* ]] && echo "$HOME/.zshrc" || echo "$HOME/.bashrc"); grep -q "hpc()" "$RC_FILE" 2>/dev/null || cat << 'EOF' >> "$RC_FILE"

hpc() {
  docker run -it --rm \
    -v "${HOME}/.ssh:/tmp/.ssh-mount:ro" \
    -v "$(pwd):/workspace" \
    --env-file <(test -f .env && cat .env || true) \
    hpc-client:latest "$@"
}
EOF
source "$RC_FILE" && echo "Installed 'hpc' command into $RC_FILE!"
Use code with caution.

2. Windows (One-Line PowerShell Command)

This creates the PowerShell $PROFILE file if missing, appends the hpc function if it isn't already present, and reloads the session:
powershell
if (!(Test-Path $PROFILE)) { New-Item -ItemType File -Path $PROFILE -Force | Out-Null }; if (!(Select-String -Path $PROFILE -Pattern "function hpc" -Quiet)) { Add-Content -Path $PROFILE -Value "`nfunction hpc {`n    `$envArg = if (Test-Path `".env`") { `"--env-file`", `".env`" } else { @() }`n    docker run -it --rm -v `"`${env:USERPROFILE}\.ssh:/tmp/.ssh-mount:ro`" -v `"`${PWD}:/workspace`" @envArg hpc-client:latest `$args`n}" }; . $PROFILE; Write-Host "Installed 'hpc' command into $PROFILE!"
Use code with caution.

Optional: Bundle as a Repo Script (install.sh / install.ps1)

If you prefer putting installer files directly in your Git repository so teammates only type ./install.sh or .\install.ps1 after cloning:
• install.sh (macOS/Linux): Paste the exact Bash block above (with #!/bin/bash at line 1) and run chmod +x install.sh.
• install.ps1 (Windows): Paste the exact PowerShell block above.
(Note: Remind teammates to run docker compose build once inside the repo—or docker pull <your-org>/hpc-client:latest if you publish the image—before running hpc for the first time.)


# Controlling SSH Connection
To close or reset a shared SSH ControlPath session early, use OpenSSH's built-in -O exit control flag (or delete the socket file if the connection froze).

1. Cleanly Close the Active Session (Recommended)

Run this command from your terminal (on Mac, Linux, or inside your container):
bash
ssh -O exit myhpc
Use code with caution.
• -O exit: Sends a clean shutdown signal to the background master connection and automatically removes the cm-... socket file.
• To check if a session is currently active without closing it, run:bash
ssh -O check myhpc
Use code with caution.

2. Force-Reset a Stuck or Frozen Connection

If your Wi-Fi dropped or the HPC restarted and ssh myhpc hangs without responding, the old socket file may still be sitting in ~/.ssh/. Delete it manually so SSH opens a fresh connection on your next try:
bash
rm -f ~/.ssh/cm-*
Use code with caution.
(In your Docker setup, exiting the container with exit also wipes the container's /root/.ssh/cm-* socket automatically since --rm destroys the temporary container.)
