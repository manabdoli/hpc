---
title: "HPC: Creating an Account"
author: "Mansour Abdoli"
date: "2026-03-13"
status: "Active"
ai_disclaimer: "Drafted with AI assistance (Claude) and verified by the author."
---

At the moment, our system does not allow self-register for an account. A request should be sent to IT. 

**Steps:**

1. Email the HPC support helpdesk, for example, at `<hpc-support@university.edu>`
2. Include in your request required information, for example:
   - Your full name and university CWID
   - Your department and PI (supervisor) name
   - A brief description of your intended use (e.g., "running Python ML jobs for my thesis")
   - Estimated storage needs (if known)
3. IT will provide you with account information, such as:
   - Your cluster hostname (e.g., `<hpc.university.edu>`),
   - Your default storage quota,
   - Instructions to get connected and use the cluster, and possibly
   - A cluster usage policy (to be read!)

> [!Important]
> Your HPC account usually is separate from your regular university login account. You will authenticate using SSH keys (see next section) rather than a password.

# Setting Up SSH Keys

SSH keys replace passwords with a cryptographic key pair: a **private key** (stays on your computer, never share it) and a **public key** (uploaded to the cluster).

## Generate an SSH Key Pair

The instructions that follow creates two files; a public key which will be shared with HPC admin and the other that stays on your device:


### Mac / Linux

Open Terminal and run:

```bash
ssh-keygen -t ed25519 -C "<your_email@university.edu>"
```

When prompted:

- **File location**: Press `Enter` to accept the default (`~/.ssh/id_ed25519`)
- **Passphrase** (Optional but recommended): Enter a strong passphrase — this protects your private key


### Windows (PowerShell)

Open PowerShell and run:

```powershell
ssh-keygen -t ed25519 -C "<your_email@university.edu>"
```

- **File location**: Press `Enter` to accept the default (`C:\Users\<you>\.ssh\id_ed25519`)
- **Passphrase** (Optional but recommended): Enter a strong passphrase — this protects your private key

> [!Tip]
> If `ssh-keygen` is not found, enable the OpenSSH client:  
> **Settings → Apps → Optional Features → Add a feature → OpenSSH Client**

---


**A sample of pair key-files generated**
| File | Description |
|---|---|
| `~/.ssh/id_ed25519` | Your **private** key — keep this secret |
| `~/.ssh/id_ed25519.pub` | Your **public** key — this gets shared |


## Copy Your Public Key to the Cluster

Most likely, you have to send the public key via email to IT (the HPC admin). 

> [!Warning]
> Here are commands that are suppose to help you directly copy your public key to your account, but 

1. this may not work for the first time, as you may not have access.
2. your system admin may have limited your ability to do so.

This is just for information only.

::: {.panel-tabset}

### Mac / Linux

```bash
ssh-copy-id -i ~/.ssh/id_ed25519.pub <your_username>@<hpc.university.edu>
```

If `ssh-copy-id` is unavailable, do it manually:

```bash
cat ~/.ssh/id_ed25519.pub | ssh <your_username>@<hpc.university.edu> \
  "mkdir -p ~/.ssh && cat >> ~/.ssh/authorized_keys && chmod 600 ~/.ssh/authorized_keys"
```

### Windows (PowerShell)

```powershell
type $env:USERPROFILE\.ssh\id_ed25519.pub | ssh <your_username>@<hpc.university.edu> `
  "mkdir -p ~/.ssh && cat >> ~/.ssh/authorized_keys && chmod 600 ~/.ssh/authorized_keys"
```

:::
:::

## Test Your Connection

```bash
ssh <your_username>@<hpc.university.edu>
```

If successful, you will see the cluster's welcome banner and a shell prompt like:

```
[<your_username>@login01 ~]$
```
