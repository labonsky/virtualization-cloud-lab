# virtualization-cloud-lab

Prepare the Debian 13 host for [OpenStack](https://github.com/labonsky/cloud-lab) with KVM and system libvirt.

- Install the headless virtualization packages without APT recommendations.
- Add the login user to `libvirt` for system VM management.
- Create `~/.ssh/id_ed25519` without a passphrase for unattended guest access only if both key files are absent. Keep existing keys and compare their fingerprints. Restore an incomplete or mismatched pair from backup before retrying.
- Leave lab networks and VM creation to `cloud-lab`.

## Install

Check [SVM and nested KVM](https://github.com/labonsky/bios-cloud-lab) first. Run from this repository as the regular user in Fish.

```fish
bash virtualization-cloud-lab-setup.sh
```

## Verify

After a group change, reconnect via Tailscale SSH and start a fresh Zellij session. Reattaching can retain old groups.

```fish
id -nG
and virsh -c qemu:///system list --all
and bash ~/projects/cloud-lab/host/lab.sh check
```

Expect `libvirt` in the group list, a successful VM listing (possibly empty) and no failed checks.

## Undo

- If setup added membership, run `sudo gpasswd -d (id -un) libvirt` and start a fresh login.
- Review `/var/log/apt/history.log` and remove only newly installed packages after checking for dependent VMs.
- Keep the SSH key unless setup created it and no guests or other systems rely on it.
