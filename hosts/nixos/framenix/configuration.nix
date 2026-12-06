{
  lib,
  pkgs,
  inputs,
  ...
}:

{
  imports = [
    ./hardware-configuration.nix
    ../features/common.nix
    ../features/gaming.nix
    ../features/kanata.nix
    ../features/hyprland.nix
    ../features/plasma.nix
    ../features/fonts.nix
    ../features/remote-builders.nix
    ../features/secure-boot.nix
  ];

  # Keep nixi's key mappings, using the Framework internal keyboard.
  services.kanata.keyboards.internalKeyboard.devices = lib.mkForce [
    "/dev/input/by-path/platform-i8042-serio-0-event-kbd"
  ];

  nix.settings.warn-dirty = false;

  virtualisation.libvirtd = {
    enable = true;
    qemu.swtpm.enable = true;
  };
  programs.virt-manager.enable = true;
  programs.droidcam.enable = true;

  services.fwupd.enable = true;

  # Fingerprint Scanner
  services.fprintd.enable = true;
  security.pam.services.login.fprintAuth = false;
  security.polkit.enable = true;
  environment.pathsToLink = [
    "/share/polkit-1"
  ];

  services.teamviewer.enable = true;
  hardware.graphics = {
    enable = true;
    enable32Bit = true;
    extraPackages = with pkgs; [
      intel-media-driver # VA-API (iHD) userspace
      vpl-gpu-rt # oneVPL (QSV) runtime
      intel-compute-runtime
    ];

  };
  services.logind.settings.Login = {
    HandlePowerKey = "ignore";
    # Lid: suspend on battery, stay awake on AC or with an external monitor.
    HandleLidSwitch = "suspend";
    HandleLidSwitchExternalPower = "ignore";
    HandleLidSwitchDocked = "ignore";
  };

  hardware.bluetooth = {
    enable = true;
    powerOnBoot = true;
  };
  services.blueman.enable = true;
  services.libinput.enable = true;
  services.tailscale = {
    enable = true;
    useRoutingFeatures = "client";
  };
  services.openssh = {
    enable = true;
    openFirewall = true;
  };
  networking.firewall.enable = true;

  programs.zsh.enable = true;
  security.sudo.wheelNeedsPassword = false;
  programs.kdeconnect.enable = true;
  programs.appimage = {
    enable = true;
    binfmt = true;
  };

  # Bootloader comes from features/secure-boot.nix.
  boot.loader.limine.secureBoot.enable = true;
  # Unlock cryptroot from the TPM once enrolled; the passphrase still works.
  boot.initrd.luks.devices."cryptroot".crypttabExtraOpts = [
    "tpm2-device=auto"
    "tpm2-measure-pcr=yes"
  ];
  boot.kernelPackages = pkgs.linuxPackages_latest;

  networking.hostName = "framenix";
  networking.networkmanager.enable = true;

  console.keyMap = "us";

  services.xserver.enable = true;
  services.xserver.xkb.layout = "us";

  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
  };

  users.users.brad = {
    isNormalUser = true;
    description = "Brad";
    extraGroups = [
      "wheel"
      "networkmanager"
      "video"
      "render"
      "libvirtd"
    ];
    shell = pkgs.zsh;
  };

  programs.neovim = {
    enable = true;
    defaultEditor = true;
    viAlias = true;
    vimAlias = true;
  };

  # User applications live in home-manager/framenix.nix.
  environment.systemPackages = with pkgs; [
    git
    gcc
    dnsutils
    wireguard-tools
    cargo
    ffmpeg
  ];

  # The swapfile is encrypted by the underlying LUKS container.
  swapDevices = [
    {
      device = "/var/lib/swapfile";
      size = 16 * 1024; # MiB
    }
  ];

  zramSwap.enable = false;
  boot.zswap = {
    enable = true;
    compressor = "zstd";
    maxPoolPercent = 20;
  };

  # Keep ordinary suspend available; disable hibernation.
  boot.kernelParams = [ "nohibernate" ];

  system.stateVersion = "26.05";
}
