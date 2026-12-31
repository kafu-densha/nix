{
  pkgs,
  lib,
  ...
}:

{
  imports = [
    ./hardware.nix
    ./trackpad.nix
  ];

  hardware.asahi = {
    enable = true;
    peripheralFirmwareDirectory = null; # use firmware from /boot/vendorfw
    avd = {
      enable = true;
      codecs = [ "all" ];
      vaapi-support = true;
    };
  };

  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = false;

  boot.kernelParams = [ "appledrm.show_notch=1" ]; # show notch

  boot.supportedFilesystems = [ "zfs" ]; # enable zfs support

  zramSwap.enable = true;

  networking.hostName = "hikari";

  networking = {
    wireless.enable = true;
    hostId = "a1f88db0";
  };

  services.niks3-auto-upload.enable = lib.mkForce false;

  nixpkgs.config.allowUnsupportedSystem = true;

  stats.enable = false;

  graphical = {
    enable = true;
    cosmic.enable = true;
  };

  programs.cosmic-ext-nightlight.enable = true;

  # mount nfs
  fileSystems = {
    "/data" = {
      device = "ito:/";
      fsType = "nfs";
      options = [
        "nfsvers=4.2"
        "x-systemd.automount"
        "x-systemd.idle-timeout=60" # unmount after 60 seconds of inactivity
        "x-systemd.mount-timeout=10" # fail after 10 seconds
        "noatime"
        "noauto"
        "_netdev"
        "fsc=ito-data" # enable caching
        "actimeo=120"
        "nocto"
        "lookupcache=all"
      ];
    };
  };
  services.cachefilesd.enable = true;

  services.fail2ban.enable = lib.mkForce false;

  programs.steam-asahi = {
    enable = true;
    users = [ "elenah" ];
  };
  nixpkgs.config = {
    problems.handlers = {
      "gtk+".broken = "warn";
    };
  };

  boot.plymouth.extraConfig = ''
    [Daemon]
    DeviceScale=2
  '';

  # allow user access to network settings
  users.users.elenah.extraGroups = [ "networkmanager" ];

  systemd.services.brcmfmac-fix = {
    description = "Reload brcmfmac driver after startup";
    wantedBy = [ "multi-user.target" ];
    after = [ "systemd-modules-load.service" ];
    path = [ pkgs.kmod ];
    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = true;
    };
    script = ''
      rmmod brcmfmac_wcc || true
      rmmod brcmfmac || true
      modprobe brcmfmac
    '';
  };

  system.stateVersion = "26.11";
}
