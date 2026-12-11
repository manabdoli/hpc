#!/bin/bash
set -e

# Copy mounted keys from a temporary staging folder to ~/.ssh with strict permissions
if [ -d "/tmp/.ssh-mount" ]; then
    mkdir -p /root/.ssh
    cp -r /tmp/.ssh-mount/* /root/.ssh/ 2>/dev/null || true
    
    # Strip macOS-only / unsupported SSH config options inside the container
    if [ -f "/root/.ssh/config" ]; then
        # Not supported in Alpine
        grep -ivE '^[[:space:]]*(UseKeychain|WarnWeakCrypto)\b' /root/.ssh/config > /root/.ssh/config.tmp || true
        mv /root/.ssh/config.tmp /root/.ssh/config
    fi
    
    chmod 700 /root/.ssh
    chmod 600 /root/.ssh/* 2>/dev/null || true
    chmod 644 /root/.ssh/*.pub /root/.ssh/config /root/.ssh/known_hosts 2>/dev/null || true
fi

exec "$@"
