#!/usr/bin/env bash
# Run as the Debian 13 login user, including when called by bootstrap.sh.
set -euo pipefail

if (( EUID == 0 )); then
    echo 'Run as your regular sudo-enabled user.' >&2
    exit 1
fi

user=$(id -un)
key="$HOME/.ssh/id_ed25519"
if [[ -s "$key" && -s "$key.pub" ]]; then
    echo 'Keeping existing SSH key pair.'
elif [[ -e "$key" || -L "$key" || -e "$key.pub" || -L "$key.pub" ]]; then
    echo "Incomplete SSH key pair at $key. Restore the missing or empty file before retrying." >&2
    exit 1
fi

sudo apt-get update
sudo apt-get install -y --no-install-recommends --no-remove \
    qemu-system-x86 qemu-utils ovmf \
    libvirt-daemon-system libvirt-daemon-driver-qemu libvirt-daemon-driver-network \
    libvirt-clients dnsmasq-base virtinst cloud-image-utils openssh-client python3-venv

sudo usermod -aG libvirt "$user"

# cloud-lab injects this public key into the Debian guests.
if [[ ! -s "$key" ]]; then
    mkdir -p -m 700 "$HOME/.ssh"
    ssh-keygen -q -t ed25519 -N '' -f "$key" -C "$user@$(hostname)"
fi

echo 'Use a fresh login and a new Zellij session for libvirt group changes.'
