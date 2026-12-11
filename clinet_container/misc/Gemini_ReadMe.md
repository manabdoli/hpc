# Portable HPC Client Container

A lightweight, cross-platform Docker environment for connecting to our remote HPC cluster via SSH, transferring data with `rsync`, and managing single or multi-stage Slurm jobs.

* **Zero baked-in credentials:** Safe to share publicly—your local `~/.ssh` keys are mounted at runtime as read-only.
* **Cross-OS compatible:** Automatically resolves Windows, macOS, and Linux SSH key permission issues and strips incompatible macOS-specific SSH config options on startup.
* **Global `hpc` shortcut:** Launch the container, sync files, or manage Slurm pipelines from any project folder with a single command.

---

## Prerequisites

1. **Docker Desktop** (Windows/macOS) or **Docker Engine** (Linux) installed and running.
2. **HPC SSH Access:** An OpenSSH-compatible private key in `~/.ssh` (`id_ed25519` or `id_rsa`) registered with the HPC cluster. *(Note: PuTTY `.ppk` files must be exported to OpenSSH format first.)*

---

## One-Time Setup

### 1. Clone and Build the Image
Clone this repository into a dedicated build folder (separate from your SLURM project folders) and build `hpc-client:latest` once:

```bash
git clone <your-repo-url>
cd <your-repo-folder>
docker compose build
```

### 2. Install the Global `hpc` Command
Run the one-line installer for your operating system so you can type `hpc` from any project directory on your machine.

**macOS & Linux (Bash / Zsh):**
```bash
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
```

**Windows (PowerShell):**
```powershell
if (!(Test-Path $PROFILE)) { New-Item -ItemType File -Path $PROFILE -Force | Out-Null }; if (!(Select-String -Path $PROFILE -Pattern "function hpc" -Quiet)) { Add-Content -Path $PROFILE -Value "`nfunction hpc {`n    `$envArg = if (Test-Path `".env`") { `"--env-file`", `".env`" } else { @() }`n    docker run -it --rm -v `"`${env:USERPROFILE}\.ssh:/tmp/.ssh-mount:ro`" -v `"`${PWD}:/workspace`" @envArg hpc-client:latest `$args`n}" }; . $PROFILE; Write-Host "Installed 'hpc' command into $PROFILE!"
```

---

## Project Configuration (`.env`)

Keep your simulation/SLURM projects in their own directories (separate from this Docker repository). Inside each project folder, create a **`.env`** file (add `.env` to your project's `.gitignore`):

```env
HPC_USER=your_username
HPC_HOST=hpc.cluster.edu
HPC_DIR=/scratch/your_username/my_project
```

Whenever you run `hpc` from that folder, your project files are mounted to `/workspace` and these environment variables are loaded automatically.

---

## Command Reference

You can run any command below either **inside** the interactive container (`hpc`) or **directly from your host terminal** by prefixing it with `hpc` (e.g., `hpc hpc-sync`).

### File Synchronization

| Command | Description |
| :--- | :--- |
| `hpc-sync` | Creates `$HPC_DIR` on the cluster if needed and uploads your local project folder via `rsync`. |
| `hpc-pull` | Downloads all files from `$HPC_DIR` back into your local project folder. |
| `hpc-pull <path>` | Downloads a specific file or subdirectory (e.g., `hpc-pull results/` or `hpc-pull slurm-12345.out`). |

### Job Submission & Management

| Command | Description |
| :--- | :--- |
| `hpc-submit <script.slurm> [flags]` | Syncs files, submits `<script.slurm>` via `sbatch`, and prints the assigned **Job ID**. |
| `hpc-status` | Lists your currently active and pending jobs (`squeue`). |
| `hpc-status -w` | Opens an auto-refreshing live queue monitor every 5 seconds (`Ctrl+C` to exit). |
| `hpc-status -l <log_file>` | Streams live console output from a remote Slurm log file (`tail -f`). |
| `hpc-status -h` | Lists your job history from the last 24 hours with states, exit codes, and RAM usage (`sacct`). |
| `hpc-status -h <job_id>` | Displays detailed step-by-step exit codes and peak RAM (`MaxRSS` vs. `ReqMem`) for a specific job. |
| `hpc-cancel <job_id>` | Cancels a pending or running Slurm job (`scancel`). |

---

## Multi-Stage Slurm Pipelines

Because `hpc-submit` prints the Slurm Job ID and forwards extra `sbatch` flags, you can chain dependent jobs together from your local terminal:

1. **Submit Stage 1 (e.g., data preparation):**
   ```bash
   hpc hpc-submit preprocess.slurm
   # Output: Submitted preprocess.slurm -> Job ID: 849101
   ```

2. **Chain Stage 2 to run only after Stage 1 succeeds (`afterok`):**
   ```bash
   hpc hpc-submit train.slurm --dependency=afterok:849101
   # Output: Submitted train.slurm -> Job ID: 849102
   ```

3. **Monitor progress and inspect memory/exit codes once finished:**
   ```bash
   hpc hpc-status -w
   hpc hpc-status -h 849102
   ```

4. **Pull results back to your local machine:**
   ```bash
   hpc hpc-pull results/
   ```

---

## Optional: 2FA Multiplexing & Legacy Encryption Compatibility

Add the following block to your local `~/.ssh/config` file on your host machine to:
1. Avoid repeated 2FA prompts across `rsync` and `ssh` commands (`ControlMaster`).
2. Ensure compatibility if your local OpenSSH client defaults to post-quantum key exchange algorithms not yet supported by the cluster (`KexAlgorithms`).

```text
Host myhpc hpc.cluster.edu
    HostName hpc.cluster.edu
    User your_username
    IdentityFile ~/.ssh/id_ed25519
    KexAlgorithms curve25519-sha256,curve25519-sha256@libssh.org,ecdh-sha2-nistp256,ecdh-sha2-nistp384,ecdh-sha2-nistp521
    ControlMaster auto
    ControlPath ~/.ssh/cm-%r@%h:%p
    ControlPersist 4h
```

**Workflow with 2FA:**
1. Open the container shell: `hpc`
2. Establish a persistent background session and approve 2FA once: `ssh -fN myhpc`
3. Run `hpc-submit`, `hpc-status`, and `hpc-pull` freely without extra 2FA prompts. *(If a session ever stalls, reset it with `ssh -O exit myhpc`.)*

---

## Repository Structure

* `Dockerfile` — Lightweight Alpine Linux image bundling `openssh-client`, `rsync`, `bash`, and `sshpass`.
* `entrypoint.sh` — Copies mounted keys from `/tmp/.ssh-mount` to `/root/.ssh`, strips macOS-only SSH options, and enforces `chmod 600` key permissions.
* `docker-compose.yml` — Defines the container build and default volume mounts.
* `hpc-sync` / `hpc-pull` — Wrapper scripts for uploading and downloading project files.
* `hpc-submit` / `hpc-status` / `hpc-cancel` — Wrapper scripts for remote Slurm job submission, monitoring, history inspection, and cancellation.
