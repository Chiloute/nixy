# Impermanence layout for the NixOS partitions ONLY (partlabels "nixboot" and "root").
# The disk is shared with Windows: never point disko at the whole disk.
# Partitions are created by hand with sgdisk (see docs/IMPERMANENCE.md); disko only formats them.
# "/" is a tmpfs; only /nix, /persist and /home survive a reboot.
{
  disko.devices = {
    nodev."/" = {
      fsType = "tmpfs";
      mountOptions = ["defaults" "size=4G" "mode=755"];
    };

    # Dedicated 2G ESP for Limine + kernels. The original 260M ESP (nvme0n1p1) stays
    # untouched for the Windows Boot Manager; Limine chainloads it by partition GUID.
    disk.boot = {
      type = "disk";
      device = "/dev/disk/by-partlabel/nixboot";
      content = {
        type = "filesystem";
        format = "vfat";
        extraArgs = ["-F" "32" "-n" "NIXBOOT"];
        mountpoint = "/boot";
        mountOptions = ["fmask=0077" "dmask=0077"];
      };
    };

    disk.nixos = {
      type = "disk";
      device = "/dev/disk/by-partlabel/root";
      content = {
        type = "luks";
        name = "crypted";
        settings = {
          allowDiscards = true;
          bypassWorkqueues = true;
        };
        content = {
          type = "btrfs";
          extraArgs = ["-f"];
          subvolumes = {
            "/nix" = {
              mountpoint = "/nix";
              mountOptions = ["compress=zstd" "noatime"];
            };
            "/persist" = {
              mountpoint = "/persist";
              mountOptions = ["compress=zstd" "noatime"];
            };
            "/home" = {
              mountpoint = "/home";
              mountOptions = ["compress=zstd" "noatime"];
            };
          };
        };
      };
    };
  };
}
