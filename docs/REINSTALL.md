# Reinstall cheat sheet (laptop `corava`)

Encrypted btrfs (~343G) + 2G ESP for Limine + tmpfs `/`. Windows, its ESP (p1) and WinRE (p4) are untouched.
Keep this file and the BitLocker recovery keys on the USB stick.
Secure Boot keys are also saved alone in `reinstall/sbctl-keys.tar.zst` (PK, KEK, db): keep the stick safe.

## 1. Backup (already done)

Fresh home: Nix rebuilds the configuration, app data is not kept. Already on the stick:
- `reinstall/sbctl-keys.tar.zst`: Secure Boot keys
- `sops/age/keys.txt`: age key, sops recreates the SSH keys from it
- `corava/`: personal files, Claude config, config-secrets

Then reboot, BIOS (F1): **disable Secure Boot**, boot the NixOS ISO.

ISO: official NixOS graphical (GNOME) ISO, written to a **second** USB stick (never the `corava` one).
Boot menu: F12. Connect to Wi-Fi first (internet is required).
**Close the graphical installer window** if it opens: everything is done in a terminal.

## 2. Partition (ISO)

```sh
sudo -i
nix --experimental-features 'nix-command flakes' shell nixpkgs#gptfdisk nixpkgs#zstd nixpkgs#mkpasswd nixpkgs#parted nixpkgs#git
sgdisk -p /dev/nvme0n1
```

Expected: p3 ends at `1272127487`, p5 starts at `1681727488`, p4 starts at `1996312576`. **Stop if not.**

```sh
sgdisk --delete=5 /dev/nvme0n1
sgdisk --new=5:1272127488:1276321791 --typecode=5:ef00 --change-name=5:nixboot \
       --new=6:1276321792:1996312575 --typecode=6:8309 --change-name=6:root /dev/nvme0n1
partprobe /dev/nvme0n1 && udevadm settle
ls -l /dev/disk/by-partlabel/   # nixboot -> nvme0n1p5, root -> nvme0n1p6
```

## 3. Format and mount (ISO)

```sh
S=/run/media/nixos/corava   # stick root, adjust: lsblk -o NAME,LABEL,MOUNTPOINTS
git clone -b feat/impermanence-reinstall https://github.com/Chiloute/nixy.git /tmp/nixos
cd /tmp/nixos
nix --experimental-features 'nix-command flakes' run github:nix-community/disko -- \
  --mode destroy,format,mount hosts/laptop/disko.nix
```

LUKS passphrase: your choice. Check the keyboard layout first (`loadkeys fr`): the ISO may be QWERTY.

## 4. Restore keys (ISO)

```sh
# Secure Boot keys: persistent copy + copy used by nixos-install to sign Limine
tar --numeric-owner -I zstd -xpf "$S/reinstall/sbctl-keys.tar.zst" -C /mnt/persist
tar --numeric-owner -I zstd -xpf "$S/reinstall/sbctl-keys.tar.zst" -C /mnt
ls /mnt/persist/var/lib/sbctl/keys/db   # db.key db.pem

# age key: without it sops cannot recreate ~/.ssh
mkdir -p /mnt/home/chiloute/.config/sops/age
cp "$S/sops/age/keys.txt" /mnt/home/chiloute/.config/sops/age/keys.txt
chmod 600 /mnt/home/chiloute/.config/sops/age/keys.txt
chown -R 1000:100 /mnt/home/chiloute   # chiloute:users on the new system

mkdir -p /mnt/persist/secrets
mkpasswd -m yescrypt > /mnt/persist/secrets/chiloute.hash   # your login/sudo password
chmod 600 /mnt/persist/secrets/chiloute.hash
```

## 5. Install (ISO)

```sh
cd /tmp/nixos
nixos-install --flake .#corava --no-root-passwd
reboot
```

BIOS: **re-enable Secure Boot**. If BitLocker asks for a recovery key, it is on the stick.

## 6. Checks (new system)

```sh
findmnt /                 # tmpfs
findmnt /boot             # nvme0n1p5, 2G
sudo sbctl verify         # everything signed
findmnt /var/lib/sbctl    # mounted from /persist (keys survive reboots)
sudo efibootmgr           # Limine first; delete a stale entry: sudo efibootmgr -b XXXX -B
systemctl --user status sops-nix
```

Also: Windows boots from the Limine menu, `ls ~/.ssh` shows the sops keys.
To redo by hand: Wi-Fi, Bluetooth pairing, `fprintd-enroll`, vpn-tui profiles, Signal link.
Then copy back your files from `corava/fichiers` and the Claude config.
Reboot once more: a file created in `/root` must be gone, `/home` intact.

Once all good, clean the old Limine from the Windows ESP:

```sh
sudo mount /dev/nvme0n1p1 /mnt && sudo rm -rf /mnt/EFI/limine /mnt/limine && sudo umount /mnt
```
