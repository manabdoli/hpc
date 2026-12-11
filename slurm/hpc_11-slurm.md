---
title: "SLURM"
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
  eval: true
  echo: true
params:
  footerMsg: "*Tutorial last updated: `r Sys.Date()`*"

---

## Overview

**SLURM** (Simple Linux Utility for Resource Management) is a system tool that seats between users and a cluster and make a fair, secure, and efficient use of the cluster nodes possible.

A **HPC** consists of:

- **Login Node(s)**: a device where users get connected using `ssh`.
- **Computation Nodes**: the set of powerful CPU and GPUs that user can use through SLURM.
- **SLURM**: that accepts requests from users and use the HPC resources to respond to those requests.

User's request could include running a computational job, checking its status, or canceling it. The results of these requests are either shown on login node's terminal or saved on its filesystem. User can use `scp` to download those files produced through the process.


The following image from [The University of Bonn](https://www.uni-bonn.de/en)'s [HPC Wiki](https://wiki.hpc.uni-bonn.de/) shows the relationship between the user and the cluster, including SLURM.

![](https://wiki.hpc.uni-bonn.de/cluster-structure.png)


## SLURM Partitions
HPC nodes are usually divided into smaller groups of similar items (CPU or GPU) and capabilities (speed and memory size). These groups are called **Partitions** and are used to controll user access so no one heavy user gets the benefit of powerful nodes and stalling other users. 

:::{.callout-tip}
Use `sinfo` to get a list of partitions and their status:

```bash
sinfo
```
:::


## SLURM QOS (Quality of Service)
To manage partition allocation based on different needs, access to a group of partitions is defined as Quality of Service (QOS). Users are assigned to one or more QOS's, based on their needs; for example, students are typically assigned to groups that include partitions with more limited resources. 

QOS also controlls the priority of the users for using the same resource.


:::{.callout-tip}
QOS information can be extracted using `acctmgr`:


```bash
# List available QOS:
sacctmgr show qos

#Your account’s QOS:
sacctmgr show user $USER withassoc format=user,account,qos
```
:::


```{mermaid}
flowchart LR
    subgraph USER["User Assignment"]
        Student["Student User"]
        Faculty["Faculty User"]
    end

    subgraph QOS["QOS Definitions"]
        Q_STUD["q_student<br/>⏰ Max: 2hr<br/>🔄 Priority: 10<br/>💻 MaxJobs: 2"]
        Q_FAC["q_faculty<br/>⏰ Max: 48hr<br/>🔄 Priority: 100<br/>💻 MaxJobs: 20"]
    end

    subgraph PART["Partitions"]
        DEBUG["debug<br/>AllowQos: q_student, q_faculty<br/>⏰ Limit: 1hr"]
        GPU["gpu<br/>AllowQos: q_faculty only<br/>🎮 4x GPU"]
        LONG["long<br/>AllowQos: q_faculty only<br/>⏰ Limit: 7 days"]
    end

    Student -->|Assigned| Q_STUD
    Faculty -->|Assigned| Q_FAC
    
    Q_STUD -->|Can use| DEBUG
    Q_FAC -->|Can use| DEBUG
    Q_FAC -->|Can use| GPU
    Q_FAC -->|Can use| LONG
    
    Q_STUD -.-x|❌ Not allowed| GPU
    Q_STUD -.-x|❌ Not allowed| LONG

    style Q_STUD fill:#ffccbc,stroke:#bf360c
    style Q_FAC fill:#c8e6c9,stroke:#1b5e20
    style DEBUG fill:#fff9c4,stroke:#f57f17
    style GPU fill:#e1bee7,stroke:#4a148c
    style LONG fill:#bbdefb,stroke:#0d47a1
```

## SLURM Queue
SLURM's controller places users jobs in queues and based on their QOS and availability of resources assigns the jobs to proper partitions. 

:::{.callout-tip}
Use `squeue` to see jobs in the queue:

```bash
squeue

# To see a specific user's job:
squeue -u <user-account>

# To see your own queue
squeue -u $USER

```
:::

squeue -u $USER