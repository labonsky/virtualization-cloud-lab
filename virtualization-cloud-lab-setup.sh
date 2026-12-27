#!/usr/bin/env bash
# Run as the Debian 13 login user, including when called by bootstrap.sh.
set -euo pipefail

if (( EUID == 0 )); then
    echo 'Run as your regular sudo-enabled user.' >&2
    exit 1
fi

user=$(id -un)
key="$HOME/.ssh/id_ed25519"
if [[ -e "$key" || -L "$key" || -e "$key.pub" || -L "$key.pub" ]] &&
   [[ ! -f "$key" || ! -s "$key" || ! -f "$key.pub" || ! -s "$key.pub" ]]; then
    echo "Incomplete SSH key pair at $key. Restore the missing or empty file before retrying." >&2
    exit 1
fi

sudo apt-get update
sudo apt-get install -y --no-install-recommends --no-remove \
    qemu-system-x86 qemu-utils ovmf \
    libvirt-daemon-system libvirt-daemon-driver-qemu libvirt-daemon-driver-network \
    libvirt-clients dnsmasq-base virt-install cloud-image-utils openssh-client python3-venv

# cloud-lab injects this public key into the Debian guests.
if [[ ! -s "$key" ]]; then
    mkdir -p -m 700 "$HOME/.ssh"
    ssh-keygen -q -t ed25519 -N '' -f "$key" -C "$user@$(hostname)"
else
    # Reading by filename can make ssh-keygen use the adjacent .pub for both fingerprints.
    if [[ $(stat -Lc %a "$key") != *00 || $(head -n1 "$key") != '-----BEGIN OPENSSH PRIVATE KEY-----' ]] ||
       ! awk 'NR != 1 || $1 != "ssh-ed25519" {exit 1}' "$key.pub" ||
       ! private=$(ssh-keygen -lf /dev/stdin < "$key" | awk '{print $2}') ||
       ! public=$(ssh-keygen -lf - < "$key.pub" | awk '{print $2}') ||
       [[ -z "$private" || "$private" != "$public" ]]; then
        echo "Check private key permissions (0600) and restore a matching pair at $key and $key.pub." >&2
        exit 1
    fi
    echo 'Keeping matching SSH key pair.'
fi

sudo usermod -aG libvirt "$user"
echo 'Use a fresh login and a new Zellij session for libvirt group changes.'
