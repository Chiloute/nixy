{pkgs, ...}: {
  # TODO:
  # Before add this file to your home.nix you need to follow this step
  # sudo sbctl create-keys
  # After this step you need to enroll your key
  # Your need to restart and go to your BIOS and enter to secure boot setup mode
  # Check the doc before use this command : sudo sbctl enroll-keys --microsoft
  # https://wiki.nixos.org/wiki/Limine#Enable_UEFI_Secure_Boot_Setup_Mode

  boot = {
    loader = {
      efi.canTouchEfiVariables = true;
      timeout = 2; # enough to pick Windows

      limine = {
        enable = true;
        # Before enable secure boot option you need
        secureBoot.enable = true;
        maxGenerations = 5; # ~61M each (kernel + initrd) on the 2G ESP
        secureBoot.sbctl = pkgs.sbctl;
        # Windows lives on the original ESP (nvme0n1p1 PARTUUID), not on Limine's own /boot.
        extraEntries = ''
          /Windows
            protocol: efi
            path: guid(9541b780-62f8-45e9-882d-b1a5bd498e19):/EFI/Microsoft/Boot/bootmgfw.efi
        '';
      };
    };

    tmp = {
      cleanOnBoot = true;
      useTmpfs = true;
      tmpfsSize = "50%";
    };

    kernelPackages = pkgs.linuxPackages_latest;

    # Silent boot
    kernelParams = [
      "quiet"
      "splash"
      "rd.systemd.show_status=false"
      "rd.udev.log_level=3"
      "udev.log_priority=3"
      "boot.shell_on_fail"
    ];

    consoleLogLevel = 0;
    initrd.verbose = false;
  };

  environment.systemPackages = with pkgs; [
    sbctl
  ];

  hardware.deviceTree.enable = false; # x86_64 doesn't use device trees; avoids missing `buildDTBs` attr on stable kernel

  systemd.settings.Manager.DefaultTimeoutStopSec = "10s";
}
