{
  config,
  pkgs,
  ...
}:
{
  programs.virt-manager.enable = true;

  virtualisation = {
    libvirtd = {
      enable = true;
      # Shut VMs down cleanly instead of dumping their RAM to disk on host shutdown
      onBoot = "ignore";
      onShutdown = "shutdown";
      qemu = {
        package = pkgs.qemu_kvm; # x86 host only; use pkgs.qemu to emulate other arches (ARM...)
        runAsRoot = false;
        swtpm.enable = true; # TPM 2.0, required by Windows 11
        vhostUserPackages = [ pkgs.virtiofsd ]; # virtiofs shared folders
      };
      # Resolve guests on the default NAT network by hostname (ssh myvm)
      nss.enableGuest = true;
    };
    spiceUSBRedirection.enable = true;
  };

  # Nested virtualisation (Docker/KVM inside a VM)
  boot.extraModprobeConfig = "options kvm_intel nested=1";

  # Merge identical memory pages between VMs
  hardware.ksm.enable = true;

  # Guests on the default NAT network only reach DHCP/DNS on the host, never other host services
  networking.firewall.interfaces.virbr0 = {
    allowedUDPPorts = [
      53
      67
    ];
    allowedTCPPorts = [ 53 ];
  };

  environment.systemPackages = [ pkgs.virt-viewer ];

  users.users."${config.var.username}".extraGroups = [
    "libvirtd"
    "kvm"
  ];
}
