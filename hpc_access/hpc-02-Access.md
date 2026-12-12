---
title: "HPC: Getting Connected"
author: "Mansour Abdoli"
date: "2026-03-13"
status: "Active"
ai_disclaimer: "Drafted with AI assistance (Claude) and verified by the author."
---

## Terminal-Based Access

### Mac / Linux

Mac and Linux have a built-in SSH client in the **Terminal** app (or iTerm2, Alacritty, etc.).

```bash
ssh <your_username>@<hpc.university.edu>
```

**Optional: Create an SSH config alias** so you can just type `ssh hpc`:

```bash
# Add to ~/.ssh/config (create the file if it doesn't exist)
Host hpc
    HostName <hpc.university.edu>
    User <your_username>
    IdentityFile ~/.ssh/id_ed25519
    ServerAliveInterval 60
```

Then connect with simply:

```bash
ssh hpc
```

### Windows

**Option 1 — Built-in OpenSSH (Windows 10/11, recommended):**

Open PowerShell or Command Prompt:

```powershell
ssh <your_username>@<hpc.university.edu>
```

**Option 2 — PuTTY:**

1. Download PuTTY from [putty.org](https://www.putty.org)
2. In the PuTTY configuration:
   - **Host Name**: `<hpc.university.edu>`
   - **Connection → SSH → Auth → Credentials**: Browse to your `.ppk` private key  
     *(Use PuTTYgen to convert your `id_ed25519` file to `.ppk` format)*
3. Click **Open**

::: {.callout-tip}
Save your PuTTY session so you don't have to re-enter settings each time.
:::


